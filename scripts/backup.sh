#!/bin/bash

set -euo pipefail

PROJECT_DIR="/opt/enterprise-linux-server"
BACKUP_DIR="/opt/enterprise-linux-server/backups"
TIMESTAMP="$(date '+%Y%m%d-%H%M%S')"
BACKUP_FILE="$BACKUP_DIR/enterprise-linux-server-$TIMESTAMP.tar.gz"

mkdir -p "$BACKUP_DIR"

echo "======================================"
echo " Enterprise Linux Server Backup"
echo "======================================"

echo
echo "=== BACKUP DIRECTORY ==="
echo "$BACKUP_DIR"

echo
echo "=== CREATING BACKUP ==="

sudo tar -czf "$BACKUP_FILE" \
    -C "$PROJECT_DIR" \
    README.md \
    .gitignore \
    docs \
    scripts \
    -C / \
    etc/nginx \
    etc/ssh/sshd_config \
    etc/ufw

echo
echo "=== VERIFYING BACKUP ==="

if sudo tar -tzf "$BACKUP_FILE" >/dev/null; then
    echo "Backup archive: VALID"
else
    echo "Backup archive: INVALID"
    exit 1
fi

echo
echo "=== BACKUP INFORMATION ==="
sudo ls -lh "$BACKUP_FILE"

echo
echo "======================================"
echo " Backup completed successfully"
echo "======================================"
