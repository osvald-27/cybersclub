#!/usr/bin/env bash
# Registers Hemes Backend (8000) and Frontend (3000) as auto-starting systemd services

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
HEMES_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
RUN_USER="${SUDO_USER:-$USER}"
NODE_BIN="$(dirname "$(which node)")"

echo "[*] Creating systemd unit for hemes-backend (Port 8000)..."
cat << EOF | sudo tee /etc/systemd/system/hemes-backend.service >/dev/null
[Unit]
Description=Hemes Node.js Backend (Port 8000)
After=network.target postgresql.service
Requires=postgresql.service

[Service]
Type=simple
User=${RUN_USER}
WorkingDirectory=${HEMES_ROOT}/apps/backend
Environment="PATH=${NODE_BIN}:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"
ExecStart=${NODE_BIN}/npm start
Restart=always
RestartSec=3

[Install]
WantedBy=multi-user.target
EOF

echo "[*] Creating systemd unit for hemes-frontend (Port 3000)..."
cat << EOF | sudo tee /etc/systemd/system/hemes-frontend.service >/dev/null
[Unit]
Description=Hemes React Frontend (Port 3000)
After=network.target hemes-backend.service

[Service]
Type=simple
User=${RUN_USER}
WorkingDirectory=${HEMES_ROOT}/apps/web-client
Environment="PATH=${NODE_BIN}:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"
ExecStart=${NODE_BIN}/npm run dev
Restart=always
RestartSec=3

[Install]
WantedBy=multi-user.target
EOF

sudo systemctl daemon-reload
sudo systemctl enable hemes-backend hemes-frontend
sudo systemctl restart hemes-backend hemes-frontend

echo ""
echo "[OK] Hemes background services enabled and started!"
echo "Check status anytime with: sudo systemctl status hemes-backend hemes-frontend"
