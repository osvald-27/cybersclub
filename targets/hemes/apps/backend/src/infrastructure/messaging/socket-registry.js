const activeSockets = new Map();

export function registerSocket(username, ws) {
  activeSockets.set(username, ws);
}

export function removeSocket(username) {
  activeSockets.delete(username);
}

export function isUserOnline(username) {
  const ws = activeSockets.get(username);
  return Boolean(ws && ws.readyState === 1);
}

export function relayToUser(recipient, packet) {
  const ws = activeSockets.get(recipient);
  if (ws && ws.readyState === 1) {
    ws.send(JSON.stringify(packet));
    return true;
  }
  return false;
}
