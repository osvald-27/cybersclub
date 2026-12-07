#!/usr/bin/env bash
echo "=== USB Devices (Bus, Device Address, VID:PID) ==="
lsusb
echo ""
echo "=== USB Driver Tree (Kernel Driver Bindings) ==="
lsusb -t
echo ""
echo "=== Linux Input Device Nodes ==="
ls -l /dev/input/
echo ""
echo "=== Input Devices By Hardware ID ==="
ls -l /dev/input/by-id/ 2>/dev/null || echo "No /dev/input/by-id entries found"
