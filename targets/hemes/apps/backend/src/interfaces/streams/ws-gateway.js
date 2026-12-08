import { WebSocketServer } from "ws";
import { verifyToken } from "../../infrastructure/security/auth-crypto.js";
import { registerSocket, removeSocket, relayToUser, isUserOnline } from "../../infrastructure/messaging/socket-registry.js";
import { saveMessage } from "../../infrastructure/persistence/message-repo.js";

export function attachWebSocketServer(httpServer) {
  const wss = new WebSocketServer({ server: httpServer, path: "/ws" });
  wss.on("connection", (ws, req) => {
    const url = new URL(req.url, `http://${req.headers.host}`);
    const token = url.searchParams.get("token");
    let user;
    try { user = verifyToken(token); } catch { ws.close(4001, "Unauthorized"); return; }
    registerSocket(user.username, ws);
    ws.on("message", async (raw) => {
      try {
        const msg = JSON.parse(raw.toString());
        if (msg.type === "MSG_SEND" && msg.to && msg.text) {
          const recipient = String(msg.to).toLowerCase();
          const cleanText = String(msg.text);
          const online = isUserOnline(recipient);
          const saved = await saveMessage(user.username, recipient, cleanText, online);
          const packet = { type: "MSG_DELIVER", id: saved.id, from: saved.from, to: saved.to, text: saved.text, timestamp: saved.timestamp };
          const delivered = relayToUser(recipient, packet);
          ws.send(JSON.stringify({ type: "MSG_ACK", id: saved.id, to: recipient, delivered, timestamp: saved.timestamp }));
        }
      } catch (err) {
        ws.send(JSON.stringify({ type: "ERROR", error: err.message }));
      }
    });
    ws.on("close", () => removeSocket(user.username));
  });
}
