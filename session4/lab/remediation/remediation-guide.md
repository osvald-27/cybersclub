# Lab Remediation Guide

## 1. Fixing C `emes_peer` Missing Peer Authentication
- **Root Cause:** `handshake_as_responder()` in `peer.c` only checks the 4-byte `EMES_MAGIC_TCP` constant. Anyone who knows the protocol format can connect and inject encrypted/malformed frames.
- **Short-Term Classroom Fix:** Implement a challenge-response handshake using a cryptographic nonce and `HMAC-SHA256(shared_secret, nonce)` before sending `EMES_ACK_OK`.
- **Production Standard:** Replace custom framing and hardcoded keys with TLS mutual authentication (mTLS) so both peers verify X.509 certificates.

## 2. Hardening Full-Stack Hemes (`apps/backend/`)
- **Wildcard User Enumeration:** Require a minimum search query length (e.g., `q.length >= 3`) in `GET /api/users/search` and add rate limiting (`express-rate-limit`) to prevent full user-table scraping.
- **Secret Management:** Remove fallback hardcoded `JWT_SECRET` strings from `auth-crypto.js` and enforce loading strong random secrets via `.env`.
- **Transport Encryption:** Place Nginx/Caddy with TLS (`https://` and `wss://`) in front of Ports `3000` and `8000` so credentials and JWT tokens cannot be sniffed via ARP spoofing on the LAN.
