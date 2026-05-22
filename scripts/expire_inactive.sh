#!/usr/bin/env bash
# Lock users inactive more than N days
MAX_DAYS="${1:-90}"
DRY_RUN="${DRY_RUN:-true}"
echo "=== Expire Inactive Users (inactive > ${MAX_DAYS} days) ==="
[ "$DRY_RUN" = "true" ] && echo "[DRY-RUN] No changes will be made."
while IFS=: read -r user _ uid _; do
    [ "$uid" -lt 1000 ] && continue
    last=$(lastlog -u "$user" 2>/dev/null | tail -1)
    echo "$last" | grep -q "Never logged in" && DAYS=9999 && true
    date_str=$(echo "$last" | awk '{if(NF>=9) print $4,$5,$6,$9}')
    if [ -n "$date_str" ]; then
        last_epoch=$(date -d "$date_str" +%s 2>/dev/null || echo 0)
        now_epoch=$(date +%s)
        DAYS=$(( (now_epoch - last_epoch) / 86400 ))
    fi
    if [ "${DAYS:-0}" -gt "$MAX_DAYS" ]; then
        echo "  ${DAYS}d  $user"
        if [ "$DRY_RUN" != "true" ]; then
            usermod -L "$user" && echo "    → LOCKED"
        fi
    fi
done < /etc/passwd
