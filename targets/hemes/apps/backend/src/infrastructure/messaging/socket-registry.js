const activeSockets = new Map();

export function registerSocket(username, ws) {
  if (!activeSockets.has(username)) activeSockets.set(username, new Set());
  activeSockets.get(username).add(ws);
}

export function removeSocket(username, ws) {
  const set = activeSockets.get(username);
  if (!set) return;
  if (ws) {
    set.delete(ws);
  } else {
    set.clear();
  }
  if (set.size === 0) activeSockets.delete(username);
}

export function isUserOnline(username) {
  const set = activeSockets.get(username);
  if (!set) return false;
  for (const ws of set) {
    if (ws.readyState === 1) return true;
  }
  return false;
}

export function relayToUser(recipient, packet) {
  const set = activeSockets.get(recipient);
  if (!set) return false;
  const payload = JSON.stringify(packet);
  let delivered = false;
  for (const ws of set) {
    if (ws.readyState === 1) {
      ws.send(payload);
      delivered = true;
    }
  }
  return delivered;
}
