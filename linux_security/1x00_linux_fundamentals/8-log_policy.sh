#!/bin/bash
set -euo pipefail

if [ "$#" -ne 2 ]; then
    echo "Usage: $0 <log_dir> <group>" >&2
    exit 1
fi

LOGROTATE_FILE="/etc/logrotate.d/app"

mkdir -p "$1"
chown root:$2 "$1"
chmod 2750 "$1"

find "$1" -maxdepth 1 -type f -exec chown root:$2 {} + -exec chmod 0640 {} +

cat << EOF > "$LOGROTATE_FILE"
${1%/}/*.log {
    daily
    missingok
    rotate 14
    compress
    delaycompress
    notifempty
    create 0640 root $2
}
EOF

chown root:root "$LOGROTATE_FILE"
chmod 644 "$LOGROTATE_FILE"
