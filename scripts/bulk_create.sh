#!/usr/bin/env bash
# Create users from CSV: username,group,comment,shell
# Usage: ./bulk_create.sh users.csv
CSV="${1:?Usage: $0 users.csv}"
DEFAULT_SHELL="${DEFAULT_SHELL:-/bin/bash}"
echo "Creating users from $CSV..."
while IFS=, read -r user group comment shell; do
    [[ "$user" =~ ^#.*$ ]] && continue
    [ -z "$user" ] && continue
    shell="${shell:-$DEFAULT_SHELL}"
    if id "$user" &>/dev/null; then
        echo "  [SKIP] $user already exists"
    else
        useradd -m -s "$shell" -c "${comment:-}" "$user" 2>/dev/null &&             echo "  [OK]   Created: $user (group: ${group:-$user}, shell: $shell)"
        [ -n "$group" ] && usermod -aG "$group" "$user" 2>/dev/null || true
        # Set random password + force change
        PASS=$(openssl rand -base64 12)
        echo "$user:$PASS" | chpasswd
        chage -d 0 "$user"
        echo "         Initial pass: $PASS  (must change on first login)"
    fi
done < <(grep -v '^#\|^$' "$CSV")
