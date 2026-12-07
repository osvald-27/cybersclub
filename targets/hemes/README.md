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

On the isolated CybersClub LAN, a local DNS responder (`dnsmasq`) and reverse proxy (`nginx`) map `www.hemes.com` directly to the host VM's bridged LAN IP address so students on laptops and phones do not need to type IP addresses or port numbers:

1. Connect your laptop or phone to the **CybersClub Wi-Fi / LAN**.
2. Open any browser and navigate to **`http://hemes.com`**.
3. Create an account with a unique username and password.
4. Search for a friend's username in the left sidebar and start chatting.

---

## Quick Start (Local Development)

```bash
cd targets/hemes

# 1. Install backend and frontend dependencies
make install

# 2. Create the 'hemes' PostgreSQL database and users table
make db-init

# 3. Start the backend (Terminal 1) and frontend (Terminal 2)
make backend
make frontend
```

---

## Repository Documentation
* **`CONTRIBUTOR_GUIDE.md`** — Clean Architecture rules, directory map, and CybersClub engineering lifecycle.
* **`docs/operations-manual.md`** — End-to-end guide for running the Ubuntu host VM, configuring DNS (`dnsmasq`) + reverse proxy (`nginx`), and managing services.
