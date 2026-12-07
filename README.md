# CybersClub — Systems Security Engineering (FET UB)

Welcome to the official engineering repository for **CybersClub** at the Faculty of Engineering and Technology (FET), University of Buea.

## Operating Philosophy
Every session and project in this repository follows a continuous security engineering lifecycle:

**Understand a system → Observe its behaviour → Identify its weaknesses → Exploit them in a controlled environment → Fix them → Verify the fix.**

---

## Repository Structure

```text
cybersclub/
├── .gitignore                  # Excludes compiled binaries, dependencies, and local secrets
├── README.md                   # Repository overview and operating philosophy
│
├── session4/                   # Session 04: Systems Security Engineering (120-Minute Workshop)
│   ├── Makefile                # Compiles all C demonstrations into session4/bin/
│   ├── bin/                    # Compiled C binaries (gitignored, built locally via make)
│   ├── slides/                 # Presentation deck (session-04.md), speaker notes, and diagrams
│   ├── demos/                  # Reproducible C, Bash, and Python system demonstrations
│   ├── lab/                    # Isolated subnet attack, remediation, and verification scripts
│   └── docs/                   # Facilitator runbook and technical references
│
└── targets/                    # Evolving Systems Under Test
    └── hemes/                  # Three-Tier LAN Messaging Platform (React + Node.js + PostgreSQL)
        ├── Makefile            # Dependency installation, DB initialization, and service startup
        ├── contracts/          # OpenAPI specs, JSON schemas, and WebSocket event protocols
        ├── database/           # PostgreSQL migrations (users & authentication)
        ├── apps/               # Clean Architecture Node.js backend & React client chat vault
        ├── docs/               # LAN DNS, NAT hosting, and operations manual
        └── tools/              # Automated Ubuntu VM setup (dnsmasq + Nginx reverse proxy)
```

---

## Quick Start

### 1. Build Session 04 C Demonstrations
```bash
cd session4
make
ls -la bin/
```

### 2. Run the Hemes Target System
```bash
cd targets/hemes
make install
make db-init
make backend   # Terminal 1 (Port 8000)
make frontend  # Terminal 2 (Port 3000)
```
For full LAN DNS (`https://hemes.com`) and Ubuntu NAT VM hosting instructions, see `targets/hemes/docs/operations-manual.md`.

---

## Rules of Engagement
* **Authorization Only:** Test exclusively against designated lab targets inside the isolated club subnet (`192.168.50.0/24`) or local VMs/containers.
* **No Unauthorized Scanning:** Never scan university infrastructure or personal devices without explicit permission.
* **No Real Credentials:** Use dummy test accounts only during lab exercises.
