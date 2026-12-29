#!/bin/bash
set -euo pipefail

if [ "$#" -ne 2 ]; then
    echo "Usage: $0 <log_dir> <group>" >&2
    exit 1
fi

LOG_DIR="$1"
LOG_GROUP="$2"
LOGROTATE_FILE="/etc/logrotate.d/app"

mkdir -p "$LOG_DIR"
chown root:"$LOG_GROUP" "$LOG_DIR"
chmod 2750 "$LOG_DIR"

find "$LOG_DIR" -maxdepth 1 -type f -exec chown root:"$LOG_GROUP" {} + -exec chmod 0640 {} +

cat << EOF > "$LOGROTATE_FILE"
${LOG_DIR%/}/*.log {
    daily
    missingok
    rotate 14
    compress
    delaycompress
    notifempty
    create 0640 root $LOG_GROUP
}
EOF

chown root:root "$LOGROTATE_FILE"
chmod 644 "$LOGROTATE_FILE"
