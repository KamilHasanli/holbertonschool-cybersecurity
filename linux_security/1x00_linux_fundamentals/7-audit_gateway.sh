#!/bin/bash
USER_TARGET="$1"
WRAPPER="/usr/local/bin/audit-read-secret"
TARGET_FILE="/var/www/html/secret_config.php"
SUDOERS_FILE="/etc/sudoers.d/audit-read-secret"


cat << EOF > "$WRAPPER"

cat "$TARGET_FILE"
EOF


chown root:root "$WRAPPER"
chmod 755 "$WRAPPER"


echo "$USER_TARGET ALL=(root) NOPASSWD: $WRAPPER" > "$SUDOERS_FILE"
chmod 440 "$SUDOERS_FILE"
