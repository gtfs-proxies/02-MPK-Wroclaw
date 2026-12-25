# MPK Wrocław GTFS proxy

One GTFS feed for public transport in Wrocław, built from the archives on the city's
[open data portal](https://open-data.cui.wroclaw.pl/hdb/ft/6/).

[Download the latest feed](https://github.com/gtfs-proxies/02-MPK-Wroclaw/releases/latest/download/02-MPK-Wroclaw.zip)

## How it works

The city publishes a new archive for every change of the timetable. Each has the whole
network, but only for some dates, from a single day to three weeks, and newer archives
correct older ones. `.github/workflows/download-feeds.yml` runs every night:

1. `download.sh` gets the 15 newest archives and names them by the time they were built.
2. `log-new-archives.sh` adds new ones to `archives.tsv`.
3. [gtfs-feed-builder](https://github.com/gtfs-proxies/gtfs-feed-builder) takes every date from
   the most recently built archive that covers it. Its rules for this feed are in `feed.toml`.
   The build fails if nothing covers today.
4. The feed is published as a release if it uses other archives than the latest one.

`archives.tsv` shows when each archive was first seen here (`first_seen`) and which dates it
covers. The 15 archives first seen on 2026-12-25 were already on the portal when the log started.

The files in `feed/` are from before this pipeline and are no longer updated.
