#!/usr/bin/env bash
# ==============================================================================
# Hemes Host Ubuntu VM Setup: Local DNS + Nginx Reverse Proxy
# Reads configuration from targets/hemes/.env (or optional CLI IP argument)
# ==============================================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
HEMES_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"

if [ -f "$HEMES_ROOT/.env" ]; then
    set -a
    source "$HEMES_ROOT/.env"
    set +a
fi

ADVERTISED_IP="${1:-${HOST_LAN_IP:-}}"
DOMAIN="${HEMES_DOMAIN:https://hemes.com}"
BASE_DOMAIN="${DOMAIN#www.}"

if [ -z "$ADVERTISED_IP" ] || [[ "$ADVERTISED_IP" == \<* ]]; then
    echo "[ERROR] HOST_LAN_IP is not set."
    echo "Set HOST_LAN_IP in $HEMES_ROOT/.env or pass it as an argument:"
    echo "  sudo $0 <YOUR_HOST_LAN_IP>"
    exit 1
fi

echo "============================================================"
echo "  Configuring Hemes on Ubuntu VM"
echo "  DNS Target for $DOMAIN ($BASE_DOMAIN) -> $ADVERTISED_IP"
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

# 3. Configure dnsmasq to resolve domain to ADVERTISED_IP
echo "[*] Configuring dnsmasq for $DOMAIN -> $ADVERTISED_IP ..."
cat << DNSEOF | sudo tee /etc/dnsmasq.d/hemes.conf >/dev/null
interface=*
bind-interfaces

address=/${DOMAIN}/${ADVERTISED_IP}
address=/${BASE_DOMAIN}/${ADVERTISED_IP}

server=8.8.8.8
server=1.1.1.1
DNSEOF

sudo systemctl enable dnsmasq
sudo systemctl restart dnsmasq

# 4. Configure Nginx Reverse Proxy (Port 80 -> Frontend + Backend)
echo "[*] Configuring Nginx reverse proxy on port ${HTTP_PORT:-80} ..."
cat << NGXEOF | sudo tee /etc/nginx/sites-available/hemes >/dev/null
server {
    listen ${HTTP_PORT:-80} default_server;
    listen [::]:${HTTP_PORT:-80} default_server;
    server_name ${DOMAIN} ${BASE_DOMAIN} _;

    location /api/ {
        proxy_pass http://127.0.0.1:$\{BACKEND_PORT:-8000\}/api/\;
        proxy_http_version 1.1;
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
    }

    location /ws {
        proxy_pass http://127.0.0.1:$\{BACKEND_PORT:-8000\}/ws\;
        proxy_http_version 1.1;
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
    }

    location / {
        proxy_pass http://127.0.0.1:$\{FRONTEND_PORT:-3000\}\;
        proxy_http_version 1.1;
        proxy_set_header Upgrade \$http_upgrade;
        proxy_set_header Connection "upgrade";
        proxy_set_header Host \$host;
    }
}
NGXEOF

sudo rm -f /etc/nginx/sites-enabled/default
sudo ln -sf /etc/nginx/sites-available/hemes /etc/nginx/sites-enabled/hemes
sudo nginx -t
sudo systemctl enable nginx
sudo systemctl restart nginx

# 5. Initialize PostgreSQL user/database (with collation refresh) and install Node dependencies
echo "[*] Initializing PostgreSQL database..."
sudo systemctl enable postgresql
sudo systemctl start postgresql
sudo -u postgres psql -c "ALTER DATABASE postgres REFRESH COLLATION VERSION;" >/dev/null 2>&1 || true
sudo -u postgres psql -d template1 -c "REINDEX DATABASE template1;" -c "ALTER DATABASE template1 REFRESH COLLATION VERSION;" >/dev/null 2>&1 || true
sudo -u postgres psql -c "ALTER USER ${DB_USER:-postgres} WITH PASSWORD '${DB_PASSWORD:-postgres}';" >/dev/null 2>&1 || true
sudo -u postgres psql -tc "SELECT 1 FROM pg_database WHERE datname = '${DB_NAME:-hemes}'" | grep -q 1 || \
    sudo -u postgres psql -c "CREATE DATABASE ${DB_NAME:-hemes};"
for f in "$HEMES_ROOT"/database/migrations/*.sql; do sudo -u postgres psql -d "${DB_NAME:-hemes}" -f "$f"; done

echo "[*] Installing Node.js dependencies..."
(cd "$HEMES_ROOT/apps/backend" && npm install)
(cd "$HEMES_ROOT/apps/web-client" && npm install)

echo ""
echo "============================================================"
echo "  Setup Complete!"
echo "  1. Start Backend : cd $HEMES_ROOT && make backend"
echo "  2. Start Frontend: cd $HEMES_ROOT && make frontend"
echo "  3. Set Router/Client DNS to: $ADVERTISED_IP"
echo "  4. Students open: http://${DOMAIN}"
echo "============================================================"
