import React, { useState, useEffect, useRef } from "react";
import { authRequest, searchFriends, fetchConversation, WS_BASE } from "./services/api.js";
import { loadChats, saveMessageLocally } from "./storage/chat-db.js";

const SESSION_KEY = "hemes_auth_session";

function loadSavedSession() {
  try {
    return JSON.parse(localStorage.getItem(SESSION_KEY) || "null");
  } catch {
    return null;
  }
}

export default function App() {
  const [session, setSession] = useState(loadSavedSession);
  const [mode, setMode] = useState("login");
  const [username, setUsername] = useState("");
  const [password, setPassword] = useState("");
  const [error, setError] = useState("");
  const [query, setQuery] = useState("");
  const [results, setResults] = useState([]);
  const [activePeer, setActivePeer] = useState(() => {
    const saved = loadSavedSession();
    return saved ? localStorage.getItem(`hemes_active_peer_${saved.user.username}`) || "" : "";
  });
  const [unread, setUnread] = useState({});
  const [vault, setVault] = useState({});
  const [draft, setDraft] = useState("");
  const wsRef = useRef(null);
  const activePeerRef = useRef(activePeer);

  useEffect(() => {
    activePeerRef.current = activePeer;
    if (activePeer) {
      setUnread((prev) => {
        const copy = { ...prev };
        delete copy[activePeer];
        return copy;
      });
    }
  }, [activePeer]);

  function saveSession(data) {
    localStorage.setItem(SESSION_KEY, JSON.stringify(data));
    setSession(data);
    setActivePeer(localStorage.getItem(`hemes_active_peer_${data.user.username}`) || "");
  }

  function handleLogout() {
    localStorage.removeItem(SESSION_KEY);
    setSession(null);
    setActivePeer("");
    setResults([]);
    setVault({});
    setUnread({});
  }

  useEffect(() => {
    if (!session) return;
    setVault(loadChats(session.user.username));
    let cancelled = false;
    let reconnectTimer = null;

    function connectWs() {
      if (cancelled) return;
      const ws = new WebSocket(`${WS_BASE}?token=${session.token}`);
      wsRef.current = ws;

      ws.onmessage = (event) => {
        const pkt = JSON.parse(event.data);
        if (pkt.type === "MSG_DELIVER") {
          setVault(() => ({
            ...saveMessageLocally(session.user.username, pkt.from, {
              id: pkt.id,
              from: pkt.from,
              text: pkt.text,
              timestamp: pkt.timestamp
            })
          }));
          if (activePeerRef.current !== pkt.from) {
            setUnread((prev) => ({ ...prev, [pkt.from]: (prev[pkt.from] || 0) + 1 }));
          }
          searchFriends(query, session.token).then(setResults);
        }
      };

      ws.onclose = (ev) => {
        if (ev.code === 4001) {
          handleLogout();
        } else if (!cancelled) {
          reconnectTimer = setTimeout(connectWs, 1500);
        }
      };
    }

    connectWs();
    return () => {
      cancelled = true;
      if (reconnectTimer) clearTimeout(reconnectTimer);
      if (wsRef.current) wsRef.current.close();
    };
  }, [session?.token]);

  useEffect(() => {
    if (!session) return;
    searchFriends(query, session.token).then(setResults);
  }, [query, session?.token]);

  useEffect(() => {
    if (!session) return;
    if (activePeer) {
      localStorage.setItem(`hemes_active_peer_${session.user.username}`, activePeer);
    } else {
      localStorage.removeItem(`hemes_active_peer_${session.user.username}`);
    }
    if (!activePeer) return;
    fetchConversation(activePeer, session.token).then((serverMsgs) => {
      setVault((prev) => {
        const next = { ...prev, [activePeer]: serverMsgs };
        localStorage.setItem(`hemes_local_vault_${session.user.username}`, JSON.stringify(next));
        return next;
      });
    });
  }, [activePeer, session?.token]);

  async function handleAuth(e) {
    e.preventDefault();
    setError("");
    try {
      const data = await authRequest(mode, username, password);
      saveSession(data);
    } catch (err) {
      setError(err.message);
    }
  }

  function sendMessage(e) {
    e.preventDefault();
    if (!draft.trim() || !activePeer || !wsRef.current || wsRef.current.readyState !== 1) return;
    wsRef.current.send(JSON.stringify({ type: "MSG_SEND", to: activePeer, text: draft }));
    setVault({
      ...saveMessageLocally(session.user.username, activePeer, {
        from: session.user.username,
        text: draft,
        timestamp: new Date().toISOString()
      })
    });
    setDraft("");
  }

  if (!session) {
    return (
      <div style={{ maxWidth: 380, margin: "80px auto", padding: 24, border: "1px solid #30363d", borderRadius: 8 }}>
        <h2>Hemes LAN Messenger</h2>
        <form onSubmit={handleAuth} style={{ display: "flex", flexDirection: "column", gap: 12 }}>
          <input placeholder="Unique Username" value={username} onChange={(e) => setUsername(e.target.value)} style={{ padding: 8, background: "#161b22", color: "#e6edf3", border: "1px solid #30363d" }} />
          <input type="password" placeholder="Password" value={password} onChange={(e) => setPassword(e.target.value)} style={{ padding: 8, background: "#161b22", color: "#e6edf3", border: "1px solid #30363d" }} />
          {error && <div style={{ color: "#f85149" }}>{error}</div>}
          <button type="submit" style={{ padding: 10, cursor: "pointer", background: "#238636", color: "#fff", border: "none" }}>{mode === "login" ? "Login" : "Create Account"}</button>
        </form>
        <button onClick={() => setMode(mode === "login" ? "register" : "login")} style={{ marginTop: 12, background: "none", color: "#58a6ff", border: "none", cursor: "pointer" }}>{mode === "login" ? "Need an account? Register" : "Already have an account? Login"}</button>
      </div>
    );
  }

  const messages = vault[activePeer] || [];
  return (
    <div style={{ display: "flex", height: "100vh" }}>
      <div style={{ width: 280, borderRight: "1px solid #30363d", padding: 16, display: "flex", flexDirection: "column" }}>
        <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center" }}>
          <div>Logged in as: <strong>@{session.user.username}</strong></div>
          <button onClick={handleLogout} style={{ background: "#21262d", color: "#f85149", border: "1px solid #30363d", padding: "4px 8px", cursor: "pointer", borderRadius: 4 }}>Logout</button>
        </div>
        <div style={{ fontSize: 12, color: "#8b949e", marginBottom: 12, marginTop: 4 }}>Real-time WS + PostgreSQL</div>
        <input placeholder="Search friends on LAN..." value={query} onChange={(e) => setQuery(e.target.value)} style={{ width: "100%", padding: 8, boxSizing: "border-box", marginBottom: 12, background: "#161b22", color: "#e6edf3", border: "1px solid #30363d" }} />
        <div style={{ fontSize: 12, color: "#8b949e", marginBottom: 6 }}>DIRECTORY RESULTS</div>
        <div style={{ flex: 1, overflowY: "auto" }}>
          {results.map((u) => (
            <div key={u.id} onClick={() => setActivePeer(u.username)} style={{ padding: 8, cursor: "pointer", background: activePeer === u.username ? "#1f6feb33" : "transparent", display: "flex", justifyContent: "space-between" }}>
              <span>@{u.username} {u.online ? "[online]" : "[offline]"}</span>
              {unread[u.username] ? <span style={{ color: "#3fb950", fontWeight: "bold" }}>+{unread[u.username]}</span> : null}
            </div>
          ))}
        </div>
      </div>
      <div style={{ flex: 1, display: "flex", flexDirection: "column", padding: 16 }}>
        {activePeer ? (
          <>
            <h3 style={{ marginTop: 0 }}>Chat with @{activePeer}</h3>
            <div style={{ flex: 1, overflowY: "auto", border: "1px solid #30363d", padding: 12, marginBottom: 12 }}>
              {messages.map((m, idx) => (<div key={m.id || idx} style={{ marginBottom: 8 }}><strong>@{m.from}:</strong> {m.text}</div>))}
            </div>
            <form onSubmit={sendMessage} style={{ display: "flex", gap: 8 }}>
              <input value={draft} onChange={(e) => setDraft(e.target.value)} placeholder="Type a message..." style={{ flex: 1, padding: 10, background: "#161b22", color: "#e6edf3", border: "1px solid #30363d" }} />
              <button type="submit" style={{ padding: "10px 20px", background: "#238636", color: "#fff", border: "none", cursor: "pointer" }}>Send</button>
            </form>
          </>
        ) : (<div style={{ margin: "auto", color: "#8b949e" }}>Search a friend on your LAN to start chatting.</div>)}
      </div>
    </div>
  );
}
