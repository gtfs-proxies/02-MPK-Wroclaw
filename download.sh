#!/bin/bash
set -euo pipefail

# Any failure stops the script, so that no feed is published without the newest archives.
urls=$(./get-release-url.sh)
root="/tmp/${FEED_NAME:?Set FEED_NAME}"
mkdir -p "$root/original"
stage=$(mktemp -d "$root/download.XXXXXX")
trap 'rm -rf -- "$stage"' EXIT
shopt -s nullglob
fetch=(curl --fail --silent --show-error --connect-timeout 30 --max-time 300 --retry 5 --retry-all-errors)

mkdir "$stage/original"
for url in $urls; do
    id=${url%/download/}
    id=$(printf '%05d' "${id##*/}")
    # The portal can replace a file and keep its ID. It sends no date or checksum, only the size.
    size=$("${fetch[@]}" --head "$url" | tr -d '\r' | awk 'tolower($1) == "content-length:" { print $2 }')
    cached=("$root/original/"*"_$id.zip")
    if [[ "${#cached[@]}" == 1 && -n "$size" && "$(stat -c %s "${cached[0]}")" == "$size" ]]; then
        echo "Using cached ${cached[0]##*/}"
        mv -- "${cached[0]}" "$stage/original/"
        continue
    fi
    "${fetch[@]}" --output "$stage/new.zip" "$url"
    unzip -tq "$stage/new.zip" > /dev/null
    # gtfs-feed-builder takes each date from the archive with the highest name, so the name
    # starts with the UTC time when the archive was built. IDs and file names do not sort by age.
    built=$(TZ=UTC unzip -Z -T "$stage/new.zip" | grep -oE '\b[0-9]{8}\.[0-9]{6}\b' | sort | tail -1)
    name="${built:0:8}T${built:9:4}_$id.zip"
    echo "Downloaded $name"
    mv -- "$stage/new.zip" "$stage/original/$name"
done

# Only what the portal lists now stays in the cache.
rm -rf -- "$root/original"
mv -- "$stage/original" "$root/original"
