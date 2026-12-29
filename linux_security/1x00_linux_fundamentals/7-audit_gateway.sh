#!/bin/bash
set -euo pipefail

if [ "$#" -ne 1 ]; then
    echo "Usage: $0 <username>" >&2
    exit 1
fi

USER_TARGET="$1"

# İstifadəçi adının etibarlı olmasını yoxla (sudoers injection qarşısı almaq üçün)
if [[ ! "$USER_TARGET" =~ ^[a-z_][a-z0-9_-]*$ ]]; then
    echo "Invalid username: $USER_TARGET" >&2
    exit 1
fi

WRAPPER="/usr/local/bin/audit-read-secret"
SUDOERS_FILE="/etc/sudoers.d/audit-read-secret"

# 1. Sabit (hardcoded) yollu və arqument qəbul etməyən wrapper yarat
cat << 'EOF' > "$WRAPPER"
#!/bin/bash
if [ "$#" -ne 0 ]; then
    echo "No arguments allowed." >&2
    exit 1
fi
exec /bin/cat -- /var/www/html/secret_config.php
EOF

chown root:root "$WRAPPER"
chmod 755 "$WRAPPER"

# 2. sudoers qaydasını təhlükəsiz şəkildə yaz və visudo ilə yoxla
TMP_SUDOERS="$(mktemp)"
echo "$USER_TARGET ALL=(root) NOPASSWD: $WRAPPER" > "$TMP_SUDOERS"
chmod 440 "$TMP_SUDOERS"

visudo -cf "$TMP_SUDOERS"
mv "$TMP_SUDOERS" "$SUDOERS_FILE"
chown root:root "$SUDOERS_FILE"
chmod 440 "$SUDOERS_FILE"
