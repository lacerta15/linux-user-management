#!/usr/bin/env bash
# Audit privileged access
echo "=== Sudo & Privilege Audit ==="
echo "--- /etc/sudoers ---"
grep -v '^#\|^$' /etc/sudoers 2>/dev/null | grep -v "^Defaults" |     awk '{printf "  %s\n", $0}'
echo ""
echo "--- sudoers.d files ---"
for f in /etc/sudoers.d/*; do
    [ -f "$f" ] || continue
    echo "  [$f]"
    grep -v '^#\|^$' "$f" | awk '{printf "    %s\n", $0}'
done
echo ""
echo "--- Users in wheel/sudo group ---"
getent group wheel sudo 2>/dev/null
echo ""
echo "--- Recent sudo usage (last 50 entries) ---"
grep "sudo" /var/log/secure 2>/dev/null | tail -50 |     awk '{print $1,$2,$3,$6,$9,$10,$11,$12}' | head -20
