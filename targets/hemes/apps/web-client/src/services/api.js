const API_BASE = '/api';
const WS_PROTO = window.location.protocol === 'https:' ? 'wss:' : 'ws:';
export const WS_BASE = `${WS_PROTO}//${window.location.host}/ws`;

export async function authRequest(endpoint, username, password) {
  const res = await fetch(`${API_BASE}/auth/${endpoint}`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ username, password })
  });
  const data = await res.json();
  if (!res.ok) throw new Error(data.error || 'Auth failed');
  return data;
}

export async function searchFriends(query, token) {
  const res = await fetch(`${API_BASE}/users/search?q=${encodeURIComponent(query)}`, {
    headers: { Authorization: `Bearer ${token}` }
  });
  if (!res.ok) return [];
  return res.json();
}
