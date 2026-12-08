#!/usr/bin/env bash
# ==============================================================================
# Hemes Client LAN Discovery Script
# Waits for LAN DNS resolution of www.hemes.cm, builds local .env, and exits.
# ==============================================================================

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
HEMES_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
DOMAIN="www.hemes.cm"

echo "[*] Listening for Hemes LAN DNS broadcast ($DOMAIN)..."

RESOLVED_IP=""
while [ -z "$RESOLVED_IP" ]; do
    # Try standard system resolver first (DHCP-assigned LAN DNS)
    RESOLVED_IP=$(getent ahostsv4 "$DOMAIN" 2>/dev/null | awk '{print $1; exit}')

    # Fallback: probe local subnet gateway (.1) if system DNS hasn't refreshed yet
    if [ -z "$RESOLVED_IP" ]; then
        GW_IP=$(ip route | awk '/default/ {print $3; exit}')
        if [ -n "$GW_IP" ] && command -v dig >/dev/null 2>&1; then
            RESOLVED_IP=$(dig @"$GW_IP" "$DOMAIN" +short +time=1 +tries=1 2>/dev/null | grep -E '^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$' | head -n 1)
        fi
    fi

    [ -z "$RESOLVED_IP" ] && sleep 2
done

SUBNET="$(echo "$RESOLVED_IP" | awk -F. '{print $1"."$2"."$3".0/24"}')"
CLIENT_IP=$(ip -br a | awk '$1!="lo" && $3!="" {split($3,a,"/"); print a[1]; exit}')
SECRET=$(head -c 32 /dev/urandom | od -An -tx1 | tr -d ' 
')

sed -e "s|^HOST_LAN_IP=.*|HOST_LAN_IP=${RESOLVED_IP}|" \
    -e "s|^VM_GUEST_IP=.*|VM_GUEST_IP=${CLIENT_IP}|" \
    -e "s|^LAB_SUBNET=.*|LAB_SUBNET=${SUBNET}|" \
    -e "s|^HEMES_DOMAIN=.*|HEMES_DOMAIN=${DOMAIN}|" \
    -e "s|^JWT_SECRET=.*|JWT_SECRET=${SECRET}|" \
    "$HEMES_ROOT/.env.example" > "$HEMES_ROOT/.env"

echo "[+] Received DNS broadcast: $DOMAIN -> $RESOLVED_IP"
echo "[+] Built local $HEMES_ROOT/.env successfully."
echo ""
echo "============================================================"
echo "  You are connected! Open your browser and go to:"
echo "  http://hemes.cm"
echo "============================================================"
