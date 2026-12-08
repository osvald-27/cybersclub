const API_BASE = "/api";
const WS_PROTO = window.location.protocol === "https:" ? "wss:" : "ws:";
export const WS_BASE = `${WS_PROTO}//${window.location.host}/ws`;

async function parseSafeJson(res) {
  const text = await res.text();
  if (!text) return {};
  try { return JSON.parse(text); } catch { return { error: `HTTP ${res.status}` }; }
}

export async function authRequest(endpoint, username, password) {
  const res = await fetch(`${API_BASE}/auth/${endpoint}`, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ username, password })
  });
  const data = await parseSafeJson(res);
  if (!res.ok) throw new Error(data.error || `Auth failed (${res.status})`);
  return data;
}

export async function searchFriends(query, token) {
  const res = await fetch(`${API_BASE}/users/search?q=${encodeURIComponent(query)}`, { headers: { Authorization: `Bearer ${token}` } });
  if (!res.ok) return [];
  const data = await parseSafeJson(res);
  return Array.isArray(data) ? data : [];
}

export async function fetchConversation(peer, token) {
  const res = await fetch(`${API_BASE}/messages/${encodeURIComponent(peer)}`, { headers: { Authorization: `Bearer ${token}` } });
  if (!res.ok) return [];
  const data = await parseSafeJson(res);
  return Array.isArray(data) ? data : [];
}
