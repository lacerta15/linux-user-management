#!/usr/bin/env bash
# Full user audit: last login, sudo, locked status
echo "=== User Audit — $(hostname) — $(date) ==="
echo ""
printf "%-20s %-10s %-20s %-10s %s\n" "User" "UID" "Last Login" "Shell" "Status"
printf "%-20s %-10s %-20s %-10s %s\n" "----" "---" "----------" "-----" "------"
while IFS=: read -r user pw uid gid comment home shell; do
    [ "$uid" -lt 1000 ] && [ "$user" != "root" ] && continue
    last_login=$(lastlog -u "$user" 2>/dev/null | tail -1 | awk '{if($2=="Never") print "Never"; else print $4,$5,$9}')
    locked=$(passwd -S "$user" 2>/dev/null | awk '{print $2}')
    [ "$locked" = "LK" ] || [ "$locked" = "L" ] && STATUS="LOCKED" || STATUS="active"
    printf "%-20s %-10s %-20s %-10s %s\n" "$user" "$uid" "${last_login:-unknown}" "$(basename $shell)" "$STATUS"
done < /etc/passwd

echo ""
echo "--- Users with sudo ---"
grep -v '^#\|^$' /etc/sudoers 2>/dev/null | grep -v "^Defaults\|^Alias" | head -20
ls /etc/sudoers.d/ 2>/dev/null | while read f; do
    echo "  [sudoers.d/$f]"
    grep -v '^#\|^$' "/etc/sudoers.d/$f" 2>/dev/null | head -5
done
