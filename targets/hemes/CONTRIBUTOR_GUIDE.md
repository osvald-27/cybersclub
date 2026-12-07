# Hemes Contributor Guide & Architecture Blueprint

Welcome to **Hemes**. This repository is a **contract-first, three-tier LAN messaging application** built for **CybersClub** at FET UB to practice systems security engineering: *Understand -> Observe -> Identify -> Exploit -> Fix -> Verify*.

---

## 1. How We Build Things (Core Rules)

### Environment Configuration (`.env` vs `.env.example`)
* **Never hardcode IP addresses, passwords, or JWT secrets** in source code, scripts, or documentation.
* All environment-specific values live in **`targets/hemes/.env`** (ignored by Git).
* **`targets/hemes/.env.example`** is committed to GitHub as a template for contributors. Copy it to `.env` before running setup or tests.

### Contract-First Development (`contracts/`)
* **Define shapes first:** Put OpenAPI specs, JSON schemas, enums, and WebSocket event protocols in `contracts/` before writing implementation code.
* **No magic strings or duplicated schemas:** Keep `apps/backend/` and `apps/web-client/` aligned with `contracts/`.

### Three-Tier Separation of Concerns
* **Data Tier (`database/` — Port `5432`):** PostgreSQL stores **only** registered user accounts (`id`, `username`, `password_hash`, `created_at`). It binds strictly to `127.0.0.1` and never stores chat messages.
* **Application Tier (`apps/backend/` — Port `8000`):** Node.js enforces Clean Architecture (`domain/`, `application/`, `infrastructure/`, `interfaces/`).
* **Presentation & Local Storage Tier (`apps/web-client/` — Port `3000` / Reverse-Proxied to Port `80`):** React handles authentication, LAN friend discovery, and **client-side chat persistence** inside the user's browser (`src/storage/chat-db.js`).

### Continuous Security Engineering Lifecycle
1. **Design** (interfaces, trust boundaries, threat model)
2. **Implement** (documented code in the proper Clean Architecture layer)
3. **Observe** (inspect processes, sockets, and traffic with `ss`, `strace`, `tcpdump`)
4. **Attack** (test within isolated club lab scope defined in `.env`)
5. **Diagnose** (trace root cause to code or configuration)
6. **Remediate** (patch vulnerability cleanly)
7. **Verify** (re-run attack test to confirm rejection)
