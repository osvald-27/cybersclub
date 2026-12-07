# Hemes — Complete LAN Hosting, DNS & Operations Manual

This manual provides the end-to-end procedure for hosting **Hemes** inside an **Ubuntu NAT Virtual Machine**, exposing it via local DNS at **`http://hemes.com`** for student laptops and smartphones on the CybersClub LAN, and managing all services during and after a session.

---

## 1. Environment Variables Setup (`.env`)

All network-specific IP addresses and secrets are configured in `targets/hemes/.env` rather than hardcoded in scripts or docs:

```bash
cd targets/hemes
cp .env.example .env
```

Fill in your environment values inside `.env`:
* **`HOST_LAN_IP`:** The Wi-Fi or Ethernet IP address of your physical host machine on the isolated lab network (this is the IP students' devices will reach).
* **`VM_GUEST_IP`:** The internal NAT IP address assigned to your Ubuntu VM (check inside the VM with `ip -br address`).
* **`LAB_SUBNET`:** The CIDR range of your isolated lab network.
* **`JWT_SECRET`:** A strong random string for signing session tokens.

---

## 2. End-to-End Traffic Architecture (NAT + DNS + Reverse Proxy)

Because the Ubuntu VM sits behind a **NAT** interface (`<VM_GUEST_IP>`), devices on the physical LAN (`<LAB_SUBNET>`) cannot reach the VM directly. Instead, traffic flows through your **Host Machine's LAN IP** (`<HOST_LAN_IP>`) using port forwarding:

```text
[Student Laptop / Phone]
   │
   ├── 1. DNS Query (UDP/TCP 53): "What is the IP of https://hemes.com?"
   │      └──> Host Machine (<HOST_LAN_IP>:53) ──[NAT Forward]──> VM dnsmasq (<VM_GUEST_IP>:53)
   │      <── Replies: "https://hemes.com = <HOST_LAN_IP>"
   │
   └── 2. HTTP / WebSocket Traffic (TCP 80): "GET http://hemes.com"
          └──> Host Machine (<HOST_LAN_IP>:80) ──[NAT Forward]──> VM Nginx (<VM_GUEST_IP>:80)
                 ├── /api/*  ──> Node.js REST API (127.0.0.1:8000) ──> PostgreSQL (127.0.0.1:5432)
                 ├── /ws     ──> Node.js WebSocket Relay (127.0.0.1:8000)
                 └── /*      ──> React Frontend (127.0.0.1:3000)
```

---

## 3. Step-by-Step Network & VM Connectivity Setup

### Step A: Discover Your Host & VM IP Addresses
1. **On your Host Machine**, check your LAN interface IP (`ip -br address` on Linux, `ipconfig` on Windows) and save it as `HOST_LAN_IP` in `.env`.
2. **Inside your Ubuntu VM**, check your NAT interface IP (`ip -br address`) and save it as `VM_GUEST_IP` in `.env`.

### Step B: Configure Hypervisor NAT Port Forwarding
Forward **Port 80 (HTTP)** and **Port 53 (DNS)** from your host machine (`0.0.0.0`) into the Ubuntu VM (`<VM_GUEST_IP>`):

| Name | Protocol | Host IP | Host Port | Guest IP | Guest Port |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `Hemes-HTTP` | `TCP` | `0.0.0.0` | `80` | `<VM_GUEST_IP>` | `80` |
| `Hemes-DNS-UDP` | `UDP` | `0.0.0.0` | `53` | `<VM_GUEST_IP>` | `53` |
| `Hemes-DNS-TCP` | `TCP` | `0.0.0.0` | `53` | `<VM_GUEST_IP>` | `53` |

*(Note: On Linux hosts, binding ports below `1024` requires running your hypervisor with elevated port-binding capabilities or forwarding high host ports via `iptables`.)*

### Step C: Allow Ports 80 & 53 Through Host & VM Firewalls
* **If Host is Windows (PowerShell as Administrator):**
  ```powershell
  New-NetFirewallRule -DisplayName "Hemes HTTP" -Direction Inbound -LocalPort 80 -Protocol TCP -Action Allow
  New-NetFirewallRule -DisplayName "Hemes DNS UDP" -Direction Inbound -LocalPort 53 -Protocol UDP -Action Allow
  New-NetFirewallRule -DisplayName "Hemes DNS TCP" -Direction Inbound -LocalPort 53 -Protocol TCP -Action Allow
  ```
* **Inside the Ubuntu VM (if `ufw` is active):**
  ```bash
  sudo ufw allow 80/tcp
  sudo ufw allow 53/tcp
  sudo ufw allow 53/udp
  sudo ufw reload
  ```

### Step D: Run the Automated VM Setup Script
Inside the Ubuntu VM, `setup-vm-dns.sh` automatically reads `HOST_LAN_IP` and `HEMES_DOMAIN` from your `.env` file:

```bash
cd targets/hemes
sudo ./tools/development/setup-vm-dns.sh
```

Verify local DNS resolution inside the VM:
```bash
dig @127.0.0.1 https://hemes.com +short
# Expected output: your <HOST_LAN_IP>
```

---

## 4. Configuring LAN DNS for Student Laptops & Phones

### Method 1: Router DHCP Configuration (Automatic for All Devices — Recommended)
1. Log in to the CybersClub Wi-Fi router admin panel.
2. Navigate to **LAN Settings** -> **DHCP Server**.
3. Set **Primary DNS Server** to your **`<HOST_LAN_IP>`**.
4. Leave **Secondary DNS Server** blank (or set to `<HOST_LAN_IP>`) so phones do not fall back to external DNS.

### Method 2: Manual Device DNS (Fallback)
* **Android:** Wi-Fi Settings -> Modify Network -> IP settings: **Static** -> Set DNS 1 to `<HOST_LAN_IP>` (disable "Private DNS").
* **iPhone (iOS):** Wi-Fi Settings -> Tap `(i)` -> **Configure DNS** -> **Manual** -> Set server to `<HOST_LAN_IP>`.
* **Windows / Linux Laptop:** Set the Wi-Fi adapter's DNS server to `<HOST_LAN_IP>`.

---

## 5. Starting, Testing & Managing Services

1. **Run the automated integration test:**
   ```bash
   cd targets/hemes
   make test
   ```
2. **Start the backend (Terminal 1) and frontend (Terminal 2):**
   ```bash
   make backend
   make frontend
   ```
3. **Verify live routing:**
   ```bash
   ss -lntp | grep -E '80|3000|5432|8000'
   curl -i -H "Host: www.hemes.com" http://127.0.0.1
   ```

---

## 6. Post-Session Cleanup & Reset

1. Stop `make backend` and `make frontend` (`Ctrl+C`).
2. Wipe dummy test accounts from PostgreSQL:
   ```bash
   sudo -u postgres psql -d hemes -c "TRUNCATE TABLE users RESTART IDENTITY;"
   ```


---

## 7. Automated Background Services (`systemd`)

Instead of keeping two terminal windows open manually, register **Hemes** as persistent background services that start automatically on VM boot:

```bash
cd targets/hemes
sudo ./tools/development/install-services.sh
```

### Managing Background Services
* **Check live status:**
  ```bash
  sudo systemctl status hemes-backend hemes-frontend --no-pager
  ```
* **View live logs:**
  ```bash
  sudo journalctl -u hemes-backend -u hemes-frontend -f
  ```
* **Before running `make test`:** Stop the background services first so Ports `8000` and `3000` are free for the integration test runner, then start them back up afterward:
  ```bash
  sudo systemctl stop hemes-backend hemes-frontend
  make test
  sudo systemctl start hemes-backend hemes-frontend
  ```
