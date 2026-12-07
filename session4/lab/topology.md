# CybersClub Isolated Lab Topology

## Network Layout
- **Subnet:** `<LAB_SUBNET>` (Isolated AP / Dedicated Switch — no bridge to university network)
- **Instructor Target Host:** `<TARGET_IP>`
- **Student Workstations:** `<TARGET_IP>1` – `192.168.50.150`

## Active Services on Target Host (`<TARGET_IP>`)

| Port | Service | Tier / Role |
| :--- | :--- | :--- |
| `3000` | React Web Client (`vite`) | Presentation Tier (UI & Client Chat Vault) |
| `8000` | Node.js Backend (`server.js`) | Application Tier (REST Auth, Search & WS Relay) |
| `5432` | PostgreSQL (`hemes` DB) | Data Tier (Bound to `127.0.0.1` only) |
| `6000` | C `emes_peer` Binary | Legacy Peer-to-Peer Target (Handshake Lab) |
