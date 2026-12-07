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

## LAN Access via DNS (`http://hemes.com`)

On the isolated CybersClub LAN, a local DNS responder (`dnsmasq`) and reverse proxy (`nginx`) map `www.hemes.com` directly to the host VM's reachable LAN IP address so students on laptops and phones do not need to type IP addresses or port numbers:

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

> **Note on PostgreSQL `glibc` Collation Mismatches:** On rolling Linux distributions (such as Kali Linux), OS `glibc` upgrades can trigger a `template1 has a collation version mismatch` error when creating the database. `make test` resolves this automatically, or you can refresh it manually via:
> ```bash
> sudo -u postgres psql -d template1 -c "REINDEX DATABASE template1;" -c "ALTER DATABASE template1 REFRESH COLLATION VERSION;"
> ```

---

## Repository Documentation
* **`CONTRIBUTOR_GUIDE.md`** — Clean Architecture rules, directory map, and CybersClub engineering lifecycle.
* **`docs/operations-manual.md`** — End-to-end guide for running the Ubuntu host VM, configuring DNS (`dnsmasq`) + reverse proxy (`nginx`), and managing services.
