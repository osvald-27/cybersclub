# Hemes — Complete LAN Hosting, DNS & Operations Manual

This manual provides the end-to-end procedure for hosting **Hemes** inside an **Ubuntu NAT Virtual Machine**, exposing it via local DNS at **`http://hemes.com`** for student laptops and smartphones on the CybersClub LAN, and managing all services during and after a session.

---

## 1. End-to-End Traffic Architecture (NAT + DNS + Reverse Proxy)

Because the Ubuntu VM sits behind a **NAT** interface (`10.0.2.15`), devices on the physical LAN (`192.168.50.0/24`) cannot reach the VM directly. Instead, traffic flows through your **Host Laptop's LAN IP** (e.g., `192.168.50.10`) using port forwarding:

```text
[Student Laptop / Phone]  (192.168.50.105)
   │
   ├── 1. DNS Query (UDP/TCP 53): "What is the IP of https://hemes.com?"
   │      └──> Host Laptop (192.168.50.10:53) ──[NAT Forward]──> VM dnsmasq (10.0.2.15:53)
   │      <── Replies: "https://hemes.com = 192.168.50.10"
   │
   └── 2. HTTP / WebSocket Traffic (TCP 80): "GET http://hemes.com"
          └──> Host Laptop (192.168.50.10:80) ──[NAT Forward]──> VM Nginx (10.0.2.15:80)
                 ├── /api/*  ──> Node.js REST API (127.0.0.1:8000) ──> PostgreSQL (127.0.0.1:5432)
                 ├── /ws     ──> Node.js WebSocket Relay (127.0.0.1:8000)
                 └── /*      ──> React Frontend (127.0.0.1:3000)
```

---

## 2. Step-by-Step Network & VM Connectivity Setup

### Step A: Find Your Host Laptop's LAN IP
Connect your physical host laptop to the isolated CybersClub Wi-Fi router or switch (`192.168.50.0/24`) and check its assigned IP address:

* **On Linux Host:**
  ```bash
  ip -br address
  ```
* **On Windows Host:**
  ```powershell
  ipconfig
  ```
Record your wireless/ethernet LAN IP (for the examples below, we assume **`192.168.50.10`**).

---

### Step B: Configure Hypervisor NAT Port Forwarding
Forward **Port 80 (HTTP)** and **Port 53 (DNS)** from your host machine (`0.0.0.0`) into the Ubuntu VM (`10.0.2.15`).

#### Option 1: VirtualBox
1. Open **VirtualBox** -> Select your Ubuntu VM -> **Settings** -> **Network** -> **Adapter 1**.
2. Ensure **Attached to** is set to **NAT**.
3. Expand **Advanced** -> Click **Port Forwarding** and add these three rules:

| Name | Protocol | Host IP | Host Port | Guest IP | Guest Port |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `Hemes-HTTP` | `TCP` | `0.0.0.0` | `80` | `10.0.2.15` | `80` |
| `Hemes-DNS-UDP` | `UDP` | `0.0.0.0` | `53` | `10.0.2.15` | `53` |
| `Hemes-DNS-TCP` | `TCP` | `0.0.0.0` | `53` | `10.0.2.15` | `53` |

*(Note: If running Linux on the host, binding ports `< 1024` like `80` and `53` requires either running VirtualBox with elevated capabilities or forwarding host ports `8080 -> 80` and `5353 -> 53` and redirecting via `iptables`.)*

#### Option 2: VMware Workstation / Player
1. Open **Edit** -> **Virtual Network Editor** -> Select **VMnet8 (NAT)** -> **NAT Settings**.
2. Click **Add** under Port Forwarding and map Host Port `80` (TCP) and Host Port `53` (UDP & TCP) to your VM's NAT IP on Guest Ports `80` and `53`.

---

### Step C: Allow Ports 80 & 53 Through Host & VM Firewalls
* **If Host is Windows (Run PowerShell as Administrator):**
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

---

### Step D: Run the Automated VM Setup Script
Inside the Ubuntu VM, run `setup-vm-dns.sh` and pass your **Host Laptop's LAN IP** (`192.168.50.10`) so `dnsmasq` advertises the reachable host IP to all clients:

```bash
cd ~/Projects/School/FET/Level_400/cybersclub/targets/hemes
sudo ./tools/development/setup-vm-dns.sh 192.168.50.10
```

Verify local DNS resolution immediately inside the VM:
```bash
dig @127.0.0.1 https://hemes.com +short
# Expected output: 192.168.50.10
```

---

## 3. Configuring LAN DNS for Student Laptops & Phones

So students on Android, iOS, Windows, and Linux can simply open their browser and type **`http://hemes.com`**, configure DNS at the **Router DHCP level** (recommended) or per device.

### Method 1: Router DHCP Configuration (Automatic for All Devices — Recommended)
1. Log in to the CybersClub Wi-Fi router admin panel (e.g., `http://192.168.50.1`).
2. Navigate to **LAN Settings** -> **DHCP Server**.
3. Set **Primary DNS Server** to **`192.168.50.10`** (your Host Laptop's LAN IP).
4. Leave **Secondary DNS Server** blank (or set to `192.168.50.10` as well so phones do not bypass your local DNS).
5. Save and apply. Every laptop and smartphone that connects to the Wi-Fi will automatically resolve `https://hemes.com` to `192.168.50.10`.

### Method 2: Manual Device DNS (Fallback if Router Access is Unavailable)
* **Android:** Settings -> Wi-Fi -> Tap gear icon on lab Wi-Fi -> Edit -> IP settings: **Static** -> Set DNS 1 to `192.168.50.10`. *(Disable "Private DNS" if enabled).*
* **iPhone (iOS):** Settings -> Wi-Fi -> Tap `(i)` next to lab Wi-Fi -> **Configure DNS** -> **Manual** -> Delete existing servers and add `192.168.50.10`.
* **Windows / Linux Laptop:** Set Wi-Fi adapter DNS server to `192.168.50.10`.

---

## 4. Starting, Stopping & Managing Services

### Startup Sequence
Start services inside the Ubuntu VM in dependency order:

1. **Verify System Services (PostgreSQL, Nginx, dnsmasq):**
   ```bash
   sudo systemctl status postgresql nginx dnsmasq --no-pager
   ```
2. **Terminal 1 — Start Node.js Backend (Port 8000):**
   ```bash
   cd ~/Projects/School/FET/Level_400/cybersclub/targets/hemes
   make backend
   ```
3. **Terminal 2 — Start React Frontend (Port 3000):**
   ```bash
   cd ~/Projects/School/FET/Level_400/cybersclub/targets/hemes
   make frontend
   ```

*(Optional: Run both in the background using `tmux` or `nohup` so closing a terminal window does not stop the server:)*
```bash
tmux new-session -d -s hemes 'cd ~/Projects/School/FET/Level_400/cybersclub/targets/hemes && make backend'
tmux split-window -h -t hemes 'cd ~/Projects/School/FET/Level_400/cybersclub/targets/hemes && make frontend'
tmux attach -t hemes
```

### Health Checks & Live Verification
Run these checks before students connect:

```bash
# 1. Confirm all internal ports are listening
ss -lntp | grep -E '80|3000|5432|8000'

# 2. Confirm DNS is listening on UDP/TCP 53
ss -lnup | grep ':53'

# 3. Test end-to-end reverse proxy routing through domain name
curl -i -H "Host: https://hemes.com" http://127.0.0
```

---

## 5. Database Administration & Monitoring

### Inspect Registered Users on the LAN
```bash
sudo -u postgres psql -d hemes -c "SELECT id, username, created_at FROM users ORDER BY id;"
```

### Monitor Live HTTP & WebSocket Connections
* **View Nginx access/error logs:**
  ```bash
  sudo tail -f /var/log/nginx/access.log /var/log/nginx/error.log
  ```
* **View live DNS queries from student phones/laptops:**
  ```bash
  sudo journalctl -u dnsmasq -f
  ```

---

## 6. Troubleshooting Guide

| Symptom | Likely Cause | Fix |
| :--- | :--- | :--- |
| Phone says `DNS_PROBE_FINISHED_NXDOMAIN` | Phone is using cellular data or Private DNS (DNS-over-TLS) | Turn off mobile data, disable Private DNS in phone settings, and reconnect to lab Wi-Fi. |
| Browser loads `https://hemes.com` UI, but Login fails (`502 Bad Gateway`) | Nginx is running on Port 80, but Node.js (`8000`) is stopped | Start the backend (`make backend`) and check `curl http://127.0.0`. |
| Browser shows `502 Bad Gateway` immediately | Vite/React dev server (`3000`) is not running | Start the frontend (`make frontend`) and verify `ss -lntp | grep 3000`. |
| Students on LAN time out connecting to `192.168.50.10` | Host OS firewall is blocking incoming Port 80/53 or NAT rule is missing | Re-check VirtualBox/VMware NAT rules (`0.0.0.0:80 -> 10.0.2.15:80`) and Windows/Linux host firewall. |
| Registration fails with database connection error | PostgreSQL service is down or `hemes` DB was not initialized | Run `sudo systemctl restart postgresql && make db-init`. |

---

## 7. Post-Session Cleanup & Reset

After the CybersClub session ends:

1. **Stop the Node.js and React servers:** Press `Ctrl+C` in both terminals (or run `tmux kill-session -t hemes`).
2. **Wipe test user accounts from PostgreSQL:**
   ```bash
   sudo -u postgres psql -d hemes -c "TRUNCATE TABLE users RESTART IDENTITY;"
   ```
3. **Note on Client-Side Chat History:** Because messages are persisted locally in each student's browser (`localStorage`), instruct students to clear site data for `https://hemes.com` if using shared lab computers.
