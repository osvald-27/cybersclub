# Hemes — LAN Encrypted & Client-Persisted Messaging System

**Hemes** is a three-tier, LAN-hosted messaging platform developed for **CybersClub (FET UB)**. Users register a unique username and password on the central server, discover friends connected to the same local network, and exchange real-time messages whose history is persisted exclusively on each user's local device.

---

## System Architecture

Hemes separates identity discovery from message storage:

| Tier | Technology | Internal Port | Public LAN Entry | Responsibility |
| :--- | :--- | :--- | :--- | :--- |
| **Presentation & Storage** | React + Vite + Browser `localStorage` | `3000` | `http://hemes.com` (Port `80`) | Login/Register UI, friend search, and local chat persistence |
| **Application & Relay** | Node.js + Express + `ws` | `8000` | `http://hemes.com` & `/ws` | Authentication, JWT sessions, directory search, transient WS relay |
| **Data Directory** | PostgreSQL | `5432` | `127.0.0.1` (Internal only) | Stores `users` table (`id`, `username`, `password_hash`) |

---

## Configuration (`.env`)

All host-specific IP addresses, database credentials, and secrets are stored in `.env` (excluded from Git). Before running the system:

```bash
cd targets/hemes
cp .env.example .env
# Edit .env and set HOST_LAN_IP, VM_GUEST_IP, LAB_SUBNET, and JWT_SECRET
```

---

## LAN Access via DNS (`http://hemes.com`)

On the isolated CybersClub LAN, a local DNS responder (`dnsmasq`) and reverse proxy (`nginx`) map `https://hemes.com` directly to your configured `HOST_LAN_IP` so students on laptops and phones do not need to type IP addresses or port numbers:

1. Connect your laptop or phone to the **CybersClub Wi-Fi / LAN**.
2. Open any browser and navigate to **`http://hemes.com`**.
3. Create an account with a unique username and password.
4. Search for a friend's username in the left sidebar and start chatting.

---

## Quick Start & Verification

```bash
cd targets/hemes

# 1. Run the automated end-to-end integration test
#    (Installs dependencies, repairs PostgreSQL collation/DB if needed,
#     tests DB + Backend + WebSocket + Frontend, and cleans up)
make test

# 2. Start the backend (Terminal 1) and frontend (Terminal 2)
make backend
make frontend
```

---

## Repository Documentation
* **`CONTRIBUTOR_GUIDE.md`** — Clean Architecture rules, `.env` policy, and CybersClub engineering lifecycle.
* **`docs/operations-manual.md`** — End-to-end guide for running the Ubuntu host VM, configuring DNS (`dnsmasq`) + reverse proxy (`nginx`), and managing services.


---

## Deployment & Service Automation

After configuring `.env` (`cp .env.example .env`), bring local DNS (`https://hemes.com`), Nginx reverse proxy (Port `80`), and auto-starting `systemd` services live on your Ubuntu VM:

```bash
cd targets/hemes
sudo ./tools/development/setup-vm-dns.sh
sudo ./tools/development/install-services.sh
```

---

## Development & Security Roadmap

Following the CybersClub continuous engineering lifecycle (*Design -> Implement -> Observe -> Attack -> Diagnose -> Remediate -> Verify*), upcoming milestones include:

1. **Session 04 Lab Remediation (`emes_peer`):** Implement HMAC challenge-response peer authentication in C to patch the unauthenticated handshake vulnerability.
2. **End-to-End Encrypted Web Messaging:** Add client-side cryptographic key exchange and message encryption in `apps/web-client/` so even LAN packet sniffing or server relay inspection cannot read chat contents.
3. **User Profiles & Presence:** Expand the PostgreSQL schema and React UI with profile bios, status indicators, and public key fingerprints.
4. **Group Conversations:** Extend the WebSocket relay protocol (`contracts/protocols/ws-events.json`) and local browser chat vault to support multi-user LAN rooms.
