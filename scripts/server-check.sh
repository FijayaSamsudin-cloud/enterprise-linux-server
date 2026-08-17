#!/bin/bash

echo "======================================"
echo " Enterprise Linux Server Check"
echo "======================================"

echo
echo "=== HOSTNAME ==="
hostname

echo
echo "=== OS ==="
. /etc/os-release
echo "$PRETTY_NAME"

echo
echo "=== KERNEL ==="
uname -r

echo
echo "=== CPU ==="
nproc

echo
echo "=== MEMORY ==="
free -h

echo
echo "=== DISK ==="
df -h /

echo
echo "=== FAILED SERVICES ==="
systemctl --failed --no-pager

echo
echo "=== LISTENING PORTS ==="
sudo ss -tulpn

echo
echo "======================================"
echo " Server check completed"
echo "======================================"
