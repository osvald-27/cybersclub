import { Router } from "express";
import { validateCredentials } from "../../domain/user.js";
import { createUser, findUserByUsername, searchUsersByPrefix } from "../../infrastructure/persistence/user-repo.js";
import { getConversation } from "../../infrastructure/persistence/message-repo.js";
import { hashPassword, verifyPassword, signToken, verifyToken } from "../../infrastructure/security/auth-crypto.js";
import { isUserOnline } from "../../infrastructure/messaging/socket-registry.js";

export const router = Router();

function requireAuth(req, res, next) {
  const header = req.headers.authorization || "";
  const token = header.startsWith("Bearer ") ? header.slice(7) : null;
  if (!token) return res.status(401).json({ error: "Missing token" });
  try { req.user = verifyToken(token); next(); } catch { res.status(401).json({ error: "Invalid token" }); }
}

router.get("/health", (_req, res) => res.json({ status: "ok", service: "hemes-backend", port: 8000 }));

router.post("/auth/register", async (req, res) => {
  try {
    const cleanUser = validateCredentials(req.body.username, req.body.password);
    const hash = await hashPassword(req.body.password);
    const user = await createUser(cleanUser, hash);
    res.status(201).json({ user, token: signToken(user) });
  } catch (err) {
    res.status(400).json({ error: err.code === "23505" ? "Username already taken" : err.message });
  }
});

router.post("/auth/login", async (req, res) => {
  try {
    const cleanUser = validateCredentials(req.body.username, req.body.password);
    const user = await findUserByUsername(cleanUser);
    if (!user || !(await verifyPassword(req.body.password, user.password_hash))) {
      return res.status(401).json({ error: "Invalid username or password" });
    }
    res.json({ user: { id: user.id, username: user.username }, token: signToken(user) });
  } catch (err) {
    res.status(400).json({ error: err.message });
  }
});

router.get("/users/search", requireAuth, async (req, res) => {
  const q = String(req.query.q || "").trim();
  const users = await searchUsersByPrefix(q, req.user.username);
  res.json(users.map((u) => ({ ...u, online: isUserOnline(u.username) })));
});

router.get("/messages/:peer", requireAuth, async (req, res) => {
  const peer = String(req.params.peer || "").trim().toLowerCase();
  if (!peer) return res.status(400).json({ error: "Peer username required" });
  res.json(await getConversation(req.user.username, peer));
});
