#!/usr/bin/env bash
echo "=== System Asset Inventory (NIST Identify) ==="
uname -a
ip -br address
echo ""
echo "=== Active Listening Sockets & Owning Processes ==="
ss -lntup
echo ""
echo "=== Process Tree ==="
pstree -p | head -n 40
