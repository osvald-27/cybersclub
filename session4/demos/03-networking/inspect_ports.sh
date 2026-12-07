#!/usr/bin/env bash
echo "=== Checking Hemes & Emes Ports (3000, 5432, 6000, 8000) ==="
ss -lntp | grep -E '3000|5432|6000|8000' || echo "No target ports currently listening."
