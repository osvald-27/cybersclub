#!/usr/bin/env bash
# ==============================================================================
# Hemes Host Setup: Auto-detects LAN inet IP, builds .env, configures DNS + Nginx
# ==============================================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
HEMES_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"

DETECTED_IP=$(ip -br a | awk '$1!="lo" && $1 !~ /^(docker|br-|virbr)/ && $3!="" {split($3,a,"/"); print a[1]; exit}')
ADVERTISED_IP="${1:-$DETECTED_IP}"

if [ -z "$ADVERTISED_IP" ]; then
    echo "[ERROR] Could not auto-detect active LAN inet IP from ip -br a."
    exit 1
fi

SUBNET="$(echo "$ADVERTISED_IP" | awk -F. '{print $1"."$2"."$3".0/24"}')"
DOMAIN="www.hemes.cm"
BASE_DOMAIN="hemes.cm"
RANDOM_SECRET=$(head -c 32 /dev/urandom | od -An -tx1 | tr -d ' 
')

# Dynamically build .env on the host from .env.example
sed -e "s|^HOST_LAN_IP=.*|HOST_LAN_IP=${ADVERTISED_IP}|" \
    -e "s|^VM_GUEST_IP=.*|VM_GUEST_IP=${ADVERTISED_IP}|" \
    -e "s|^LAB_SUBNET=.*|LAB_SUBNET=${SUBNET}|" \
    -e "s|^HEMES_DOMAIN=.*|HEMES_DOMAIN=${DOMAIN}|" \
    -e "s|^JWT_SECRET=.*|JWT_SECRET=${RANDOM_SECRET}|" \
    "$HEMES_ROOT/.env.example" > "$HEMES_ROOT/.env"

echo "============================================================"
echo "  Hemes Host DNS & Reverse Proxy Setup"
echo "  Auto-detected LAN IP : $ADVERTISED_IP"
echo "  Broadcasting DNS for : $DOMAIN & $BASE_DOMAIN"
echo "============================================================"

sudo apt-get update -y
sudo apt-get install -y nginx dnsmasq postgresql postgresql-contrib curl dnsutils

if systemctl is-active --quiet systemd-resolved; then
    sudo mkdir -p /etc/systemd/resolved.conf.d
    printf '[Resolve]\nDNSStubListener=no\nDNS=8.8.8.8 1.1.1.1\n' | sudo tee /etc/systemd/resolved.conf.d/hemes-dns.conf >/dev/null
    sudo systemctl restart systemd-resolved
    sudo ln -sf /run/systemd/resolve/resolv.conf /etc/resolv.conf
fi

printf "interface=*\nbind-interfaces\naddress=/%s/%s\naddress=/%s/%s\nserver=8.8.8.8\nserver=1.1.1.1\n" \
    "$DOMAIN" "$ADVERTISED_IP" "$BASE_DOMAIN" "$ADVERTISED_IP" | sudo tee /etc/dnsmasq.d/hemes.conf >/dev/null

sudo systemctl enable dnsmasq
sudo systemctl restart dnsmasq

printf "server {\n    listen 80 default_server;\n    listen [::]:80 default_server;\n    server_name %s %s _;\n    location /api/ {\n        proxy_pass http://127.0.0        proxy_http_version 1.1;\n        proxy_set_header Host \$host;\n        proxy_set_header X-Real-IP \$remote_addr;\n    }\n    location /ws {\n        proxy_pass http://127.0.0        proxy_http_version 1.1;\n        proxy_set_header Upgrade \$http_upgrade;\n        proxy_set_header Connection \"upgrade\";\n        proxy_set_header Host \$host;\n    }\n    location / {\n        proxy_pass http://127.0.0.1:3000;\n        proxy_http_version 1.1;\n        proxy_set_header Upgrade \$http_upgrade;\n        proxy_set_header Connection \"upgrade\";\n        proxy_set_header Host \$host;\n    }\n}\n" \
    "$DOMAIN" "$BASE_DOMAIN" | sudo tee /etc/nginx/sites-available/hemes >/dev/null

sudo rm -f /etc/nginx/sites-enabled/default
sudo ln -sf /etc/nginx/sites-available/hemes /etc/nginx/sites-enabled/hemes
sudo nginx -t && sudo systemctl enable nginx && sudo systemctl restart nginx

sudo systemctl enable postgresql && sudo systemctl start postgresql
sudo -u postgres psql -c "ALTER DATABASE postgres REFRESH COLLATION VERSION;" >/dev/null 2>&1 || true
sudo -u postgres psql -d template1 -c "REINDEX DATABASE template1;" -c "ALTER DATABASE template1 REFRESH COLLATION VERSION;" >/dev/null 2>&1 || true
sudo -u postgres psql -c "ALTER USER postgres WITH PASSWORD 'postgres';" >/dev/null 2>&1 || true
sudo -u postgres psql -tc "SELECT 1 FROM pg_database WHERE datname = 'hemes'" | grep -q 1 || sudo -u postgres psql -c "CREATE DATABASE hemes;"
for f in "$HEMES_ROOT"/database/migrations/*.sql; do sudo -u postgres psql -d hemes -f "$f"; done

(cd "$HEMES_ROOT/apps/backend" && npm install)
(cd "$HEMES_ROOT/apps/web-client" && npm install)

echo ""
echo "[OK] Host ready! Broadcasting www.hemes.cm -> $ADVERTISED_IP"
