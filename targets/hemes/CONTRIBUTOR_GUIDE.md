# Hemes Contributor Guide & Architecture Blueprint

Welcome to **Hemes**. This repository is a **contract-first, three-tier LAN messaging application** built for **CybersClub** at FET UB to practice systems security engineering: *Understand -> Observe -> Identify -> Exploit -> Fix -> Verify*.

This guide explains **why** the repository is organized this way, **where** new code belongs, and **how** to extend features without cluttering Git.

---

## 1. How We Build Things (Core Rules)

### Contract-First Development (`contracts/`)
In a system spanning PostgreSQL schemas, a Node.js REST/WebSocket server, and a React browser client, bugs and vulnerabilities almost always happen at the boundaries.
* **Define shapes first:** Put OpenAPI specs, JSON schemas, enums, and WebSocket event protocols in `contracts/` before writing implementation code.
* **No magic strings or duplicated schemas:** Never hardcode payload formats or event names across `apps/backend/` and `apps/web-client/` without updating `contracts/` first.

### Three-Tier Separation of Concerns
* **Data Tier (`database/` — Port 5432):** PostgreSQL stores **only** registered user accounts (`id`, `username`, `password_hash`, `created_at`). It binds strictly to `127.0.0.1` and never stores chat messages.
* **Application Tier (`apps/backend/` — Port 8000):** Node.js enforces Clean Architecture:
  * `src/domain/`: Pure validation and business rules (zero framework imports).
  * `src/application/`: Use-case orchestration.
  * `src/infrastructure/`: Concrete adapters (`persistence/` for SQL, `security/` for bcrypt/JWT, `messaging/` for in-memory WebSocket presence).
  * `src/interfaces/`: Inbound entry points (`http/` REST controllers and `streams/` WebSocket gateway).
* **Presentation & Local Storage Tier (`apps/web-client/` — Port 3000 / Reverse-Proxied to Port 80):** React handles authentication, LAN friend discovery, and **client-side chat persistence** inside the user's browser (`src/storage/chat-db.js`).

### Continuous Security Engineering Lifecycle
Every new feature added to Hemes must go through seven stages:
1. **Design** (interfaces, trust boundaries, threat model)
2. **Implement** (documented code in the proper Clean Architecture layer)
3. **Observe** (inspect processes, sockets, and traffic with `ss`, `strace`, `tcpdump`)
4. **Attack** (test within isolated club lab scope `192.168.50.0/24`)
5. **Diagnose** (trace root cause to code or configuration)
6. **Remediate** (patch vulnerability cleanly)
7. **Verify** (re-run attack test to confirm rejection)

---

## 2. Keeping Git Clean
* **Never commit build outputs or dependencies:** `node_modules/`, `dist/`, `build/`, and `.env` files are excluded by the root `.gitignore`.
* **Commit `.env.example`, not `.env`:** Keep real secrets and local database passwords out of version control.

---

## 3. Directory Map (Where Your Code Goes)

```text
targets/hemes/
├── Makefile                        # Automates npm install, DB init, and service startup
├── README.md                       # System overview, LAN DNS access, and quick start
├── CONTRIBUTOR_GUIDE.md            # This architecture and workflow reference
│
├── contracts/                      # Single Source of Truth
│   ├── api/openapi.yaml            # REST endpoint contracts
│   ├── schemas/                    # JSON schemas for User and Message packets
│   ├── enums/                      # Shared status constants
│   └── protocols/ws-events.json    # WebSocket frame & relay rules
│
├── database/                       # PostgreSQL (Port 5432)
│   ├── migrations/001_create_users.sql
│   └── scripts/
│
├── apps/
│   ├── backend/                    # Node.js Server (Port 8000)
│   │   └── src/
│   │       ├── domain/
│   │       ├── application/
│   │       ├── infrastructure/
│   │       └── interfaces/
│   └── web-client/                 # React Frontend (Port 3000)
│       └── src/
│           ├── app/
│           ├── components/
│           ├── features/
│           ├── services/
│           ├── storage/            # Client-side browser chat vault
│           └── streams/
│
├── docs/                           # Architecture & operations manuals
├── infra/docker/                   # Container & reverse-proxy configs
└── tools/development/              # LAN IP & DNS helper scripts
```
