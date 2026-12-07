import React, { useState, useEffect, useRef } from 'react';
import { authRequest, searchFriends, WS_BASE } from './services/api.js';
import { loadChats, saveMessageLocally } from './storage/chat-db.js';

export default function App() {
  const [session, setSession] = useState(null);
  const [mode, setMode] = useState('login');
  const [username, setUsername] = useState('');
  const [password, setPassword] = useState('');
  const [error, setError] = useState('');

  const [query, setQuery] = useState('');
  const [results, setResults] = useState([]);
  const [activePeer, setActivePeer] = useState('');
  const [vault, setVault] = useState({});
  const [draft, setDraft] = useState('');
  const wsRef = useRef(null);

  useEffect(() => {
    if (!session) return;
    setVault(loadChats(session.user.username));

    const ws = new WebSocket(`${WS_BASE}?token=${session.token}`);
    wsRef.current = ws;

    ws.onmessage = (event) => {
      const pkt = JSON.parse(event.data);
      if (pkt.type === 'MSG_DELIVER') {
        setVault(() => {
          const updated = saveMessageLocally(session.user.username, pkt.from, {
            from: pkt.from,
            text: pkt.text,
            timestamp: pkt.timestamp
          });
          return { ...updated };
        });
      }
    };

    return () => ws.close();
  }, [session]);

  useEffect(() => {
    if (!session) return;
    searchFriends(query, session.token).then(setResults);
  }, [query, session]);

  async function handleAuth(e) {
    e.preventDefault();
    setError('');
    try {
      const data = await authRequest(mode, username, password);
      setSession(data);
    } catch (err) {
      setError(err.message);
    }
  }

  function sendMessage(e) {
    e.preventDefault();
    if (!draft.trim() || !activePeer || !wsRef.current) return;
    const timestamp = new Date().toISOString();

    wsRef.current.send(JSON.stringify({ type: 'MSG_SEND', to: activePeer, text: draft }));
    const updated = saveMessageLocally(session.user.username, activePeer, {
      from: session.user.username,
      text: draft,
      timestamp
    });
    setVault({ ...updated });
    setDraft('');
  }

  if (!session) {
    return (
      <div style={{ maxWidth: 380, margin: '80px auto', padding: 24, border: '1px solid #30363d', borderRadius: 8 }}>
        <h2>Hemes LAN Messenger</h2>
        <form onSubmit={handleAuth} style={{ display: 'flex', flexDirection: 'column', gap: 12 }}>
          <input
            placeholder="Unique Username"
            value={username}
            onChange={(e) => setUsername(e.target.value)}
            style={{ padding: 8, background: '#161b22', color: '#e6edf3', border: '1px solid #30363d' }}
          />
          <input
            type="password"
            placeholder="Password"
            value={password}
            onChange={(e) => setPassword(e.target.value)}
            style={{ padding: 8, background: '#161b22', color: '#e6edf3', border: '1px solid #30363d' }}
          />
          {error && <div style={{ color: '#f85149' }}>{error}</div>}
          <button type="submit" style={{ padding: 10, cursor: 'pointer', background: '#238636', color: '#fff', border: 'none' }}>
            {mode === 'login' ? 'Login' : 'Create Account'}
          </button>
        </form>
        <button
          onClick={() => setMode(mode === 'login' ? 'register' : 'login')}
          style={{ marginTop: 12, background: 'none', color: '#58a6ff', border: 'none', cursor: 'pointer' }}
        >
          {mode === 'login' ? 'Need an account? Register' : 'Already have an account? Login'}
        </button>
      </div>
    );
  }

  const messages = vault[activePeer] || [];

  return (
    <div style={{ display: 'flex', height: '100vh' }}>
      <div style={{ width: 280, borderRight: '1px solid #30363d', padding: 16 }}>
        <div>Logged in as: <strong>@{session.user.username}</strong></div>
        <div style={{ fontSize: 12, color: '#8b949e', marginBottom: 12 }}>Chats saved locally in browser</div>
        <input
          placeholder="Search friends on LAN..."
          value={query}
          onChange={(e) => setQuery(e.target.value)}
          style={{ width: '100%', padding: 8, boxSizing: 'border-box', marginBottom: 12, background: '#161b22', color: '#e6edf3', border: '1px solid #30363d' }}
        />
        <div style={{ fontSize: 12, color: '#8b949e', marginBottom: 6 }}>DIRECTORY RESULTS</div>
        {results.map((u) => (
          <div
            key={u.id}
            onClick={() => setActivePeer(u.username)}
            style={{ padding: 8, cursor: 'pointer', background: activePeer === u.username ? '#1f6feb33' : 'transparent' }}
          >
            @{u.username} {u.online ? '[online]' : '[offline]'}
          </div>
        ))}
      </div>

      <div style={{ flex: 1, display: 'flex', flexDirection: 'column', padding: 16 }}>
        {activePeer ? (
          <>
            <h3 style={{ marginTop: 0 }}>Chat with @{activePeer}</h3>
            <div style={{ flex: 1, overflowY: 'auto', border: '1px solid #30363d', padding: 12, marginBottom: 12 }}>
              {messages.map((m, idx) => (
                <div key={idx} style={{ marginBottom: 8 }}>
                  <strong>@{m.from}:</strong> {m.text}
                </div>
              ))}
            </div>
            <form onSubmit={sendMessage} style={{ display: 'flex', gap: 8 }}>
              <input
                value={draft}
                onChange={(e) => setDraft(e.target.value)}
                placeholder="Type a message..."
                style={{ flex: 1, padding: 10, background: '#161b22', color: '#e6edf3', border: '1px solid #30363d' }}
              />
              <button type="submit" style={{ padding: '10px 20px', background: '#238636', color: '#fff', border: 'none', cursor: 'pointer' }}>
                Send
              </button>
            </form>
          </>
        ) : (
          <div style={{ margin: 'auto', color: '#8b949e' }}>Search a friend on your LAN to start chatting.</div>
        )}
      </div>
    </div>
  );
}
