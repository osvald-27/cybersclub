# CybersClub Isolated Lab Topology

## Network Layout
- **Subnet:** `192.168.50.0/24` (Isolated AP / Dedicated Switch — no bridge to university network)
- **Instructor Target Host:** `192.168.50.10`
- **Student Workstations:** `192.168.50.101` – `192.168.50.150`

## Active Services on Target Host (`192.168.50.10`)

| Port | Service | Tier / Role |
| :--- | :--- | :--- |
| `3000` | React Web Client (`vite`) | Presentation Tier (UI & Client Chat Vault) |
| `8000` | Node.js Backend (`server.js`) | Application Tier (REST Auth, Search & WS Relay) |
| `5432` | PostgreSQL (`hemes` DB) | Data Tier (Bound to `127.0.0.1` only) |
| `6000` | C `emes_peer` Binary | Legacy Peer-to-Peer Target (Handshake Lab) |
