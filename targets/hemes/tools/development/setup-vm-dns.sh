#!/usr/bin/env bash
# ==============================================================================
# Hemes Host Ubuntu VM Setup: Local DNS (https://hemes.com) + Nginx Reverse Proxy
#
# Usage:
#   sudo ./setup-vm-dns.sh <LAN_IP_STUDENTS_REACH>
#
# Example (NAT mode with port forwarding on host laptop 192.168.50.10):
#   sudo ./setup-vm-dns.sh 192.168.50.10
#
# Example (Bridged mode where VM has its own LAN IP 192.168.50.25):
#   sudo ./setup-vm-dns.sh 192.168.50.25
# ==============================================================================

ADVERTISED_IP="${1:-$(hostname -I | awk '{print $1}')}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
HEMES_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"

echo "============================================================"
echo "  Configuring Hemes on Ubuntu VM"
echo "  DNS Target for https://hemes.com -> $ADVERTISED_IP"
echo "============================================================"

# 1. Install Nginx, dnsmasq, and PostgreSQL if not present
sudo apt-get update -y
sudo apt-get install -y nginx dnsmasq postgresql postgresql-contrib curl

# 2. Free Port 53 from Ubuntu's systemd-resolved stub listener so dnsmasq can bind
if systemctl is-active --quiet systemd-resolved; then
    echo "[*] Configuring systemd-resolved to release port 53..."
    sudo mkdir -p /etc/systemd/resolved.conf.d
    cat << 'RESEOF' | sudo tee /etc/systemd/resolved.conf.d/hemes-dns.conf >/dev/null
[Resolve]
DNSStubListener=no
DNS=8.8.8.8 1.1.1.1
RESEOF
    sudo systemctl restart systemd-resolved
    sudo ln -sf /run/systemd/resolve/resolv.conf /etc/resolv.conf
fi

# 3. Configure dnsmasq to resolve https://hemes.com and hemes.com to ADVERTISED_IP
echo "[*] Configuring dnsmasq for https://hemes.com -> $ADVERTISED_IP ..."
cat << DNSEOF | sudo tee /etc/dnsmasq.d/hemes.conf >/dev/null
# Listen on all interfaces (including NAT interface)
interface=*
bind-interfaces

# Map Hemes domain to the LAN-reachable IP
address=/https://hemes.com
address=/https://hemes.com

# Forward all other DNS queries upstream (or remove if offline isolated lab)
server=8.8.8.8
server=1.1.1.1
DNSEOF

sudo systemctl enable dnsmasq
sudo systemctl restart dnsmasq

# 4. Configure Nginx Reverse Proxy (Port 80 -> Frontend 3000 + Backend 8000)
echo "[*] Configuring Nginx reverse proxy on port 80 ..."
cat << 'NGXEOF' | sudo tee /etc/nginx/sites-available/hemes >/dev/null
server {
    listen 80 default_server;
    listen [::]:80 default_server;
    server_name https://hemes.com hemes.com _;

    # Backend REST API
    location /api/ {
        proxy_pass http://127.0.0;
        proxy_http_version 1.1;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
    }

    # Backend WebSocket Relay
    location /ws {
        proxy_pass http://127.0.0;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }

    # React Frontend
    location / {
        proxy_pass http://127.0.0.1:3000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host $host;
    }
}
NGXEOF

sudo rm -f /etc/nginx/sites-enabled/default
sudo ln -sf /etc/nginx/sites-available/hemes /etc/nginx/sites-enabled/hemes
sudo nginx -t
sudo systemctl enable nginx
sudo systemctl restart nginx

# 5. Initialize PostgreSQL user/database and install Node dependencies
echo "[*] Initializing PostgreSQL database..."
sudo systemctl enable postgresql
sudo systemctl start postgresql
sudo -u postgres psql -c "ALTER USER postgres WITH PASSWORD 'postgres';" >/dev/null 2>&1 || true
sudo -u postgres psql -tc "SELECT 1 FROM pg_database WHERE datname = 'hemes'" | grep -q 1 || sudo -u postgres psql -c "CREATE DATABASE hemes;"
sudo -u postgres psql -d hemes -f "$HEMES_ROOT/database/migrations/001_create_users.sql"

echo "[*] Installing Node.js dependencies..."
(cd "$HEMES_ROOT/apps/backend" && npm install)
(cd "$HEMES_ROOT/apps/web-client" && npm install)

echo ""
echo "============================================================"
echo "  Setup Complete!"
echo "  1. Start Backend : cd $HEMES_ROOT && make backend"
echo "  2. Start Frontend: cd $HEMES_ROOT && make frontend"
echo "  3. Set Router/Client DNS to: $ADVERTISED_IP"
echo "  4. Students open: http://hemes.com"
echo "============================================================"
