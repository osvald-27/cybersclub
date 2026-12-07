import { WebSocketServer } from 'ws';
import { verifyToken } from '../../infrastructure/security/auth-crypto.js';
import { registerSocket, removeSocket, relayToUser } from '../../infrastructure/messaging/socket-registry.js';

export function attachWebSocketServer(httpServer) {
  const wss = new WebSocketServer({ server: httpServer, path: '/ws' });

  wss.on('connection', (ws, req) => {
    const url = new URL(req.url, `http://${req.headers.host}`);
    const token = url.searchParams.get('token');

    let user;
    try {
      user = verifyToken(token);
    } catch {
      ws.close(4001, 'Unauthorized');
      return;
    }

    registerSocket(user.username, ws);
    console.log(`[ws] ${user.username} connected`);

    ws.on('message', (raw) => {
      try {
        const msg = JSON.parse(raw.toString());
        if (msg.type === 'MSG_SEND' && msg.to && msg.text) {
          const packet = {
            type: 'MSG_DELIVER',
            from: user.username,
            to: msg.to.toLowerCase(),
            text: String(msg.text),
            timestamp: new Date().toISOString()
          };
          const delivered = relayToUser(packet.to, packet);
          ws.send(JSON.stringify({ type: 'MSG_ACK', to: packet.to, delivered, timestamp: packet.timestamp }));
        }
      } catch {
        ws.send(JSON.stringify({ type: 'ERROR', error: 'Malformed JSON frame' }));
      }
    });

    ws.on('close', () => {
      removeSocket(user.username);
      console.log(`[ws] ${user.username} disconnected`);
    });
  });
}
