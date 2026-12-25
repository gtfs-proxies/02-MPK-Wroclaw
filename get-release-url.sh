#!/bin/bash
set -euo pipefail

#
# get URLs to download the newest GTFS archives, one per line
#
# Every archive has the whole network, but only for some dates. gtfs-feed-builder puts them
# together. The 15 newest go back about six weeks.
#

API="https://api.open-data.cui.wroclaw.pl"

curl --fail --silent --show-error --connect-timeout 30 --max-time 120 \
    --retry 5 --retry-all-errors "$API/od2/6/" |
    jq -er --arg api "$API" '
        [.pliki[] | numbers] | unique | reverse | .[:15]
        | if length == 0 then error("No archives in the upstream list") else .[] end
        | "\($api)/od2-files/\(.)/download/"
    '
