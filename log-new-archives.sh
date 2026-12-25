#!/bin/bash
set -euo pipefail

# Add downloaded archives that are not in archives.tsv yet. The log shows how long before or
# after their first date the portal publishes them, which its own timestamps do not.
API="https://api.open-data.cui.wroclaw.pl"
LOG=archives.tsv

for path in "/tmp/${FEED_NAME:?Set FEED_NAME}/original/"*.zip; do
    archive=$(basename "$path" .zip)
    if awk -F '\t' -v archive="$archive" '$2 == archive { found = 1 } END { exit !found }' "$LOG"; then
        continue
    fi
    id=$((10#${archive##*_}))
    portal=$(curl --fail --silent --show-error --connect-timeout 30 --max-time 60 \
        --retry 5 --retry-all-errors "$API/od2-files/$id/" |
        jq -er '[.nazwa_pliku_bez_rozszerzenia, .harvested_at] | @tsv')
    dates=$(unzip -p "$path" feed_info.txt | grep -oE '\b[0-9]{8}\b' | paste -s)
    printf '%s\t%s\t%s\t%s\n' "$(date -u +'%Y-%m-%dT%H:%MZ')" "$archive" "$dates" "$portal" >> "$LOG"
    echo "New: $archive"
done
