# MPK Wrocław GTFS proxy

One GTFS feed for public transport in Wrocław, built from the archives on the city's
[open data portal](https://open-data.cui.wroclaw.pl/hdb/ft/6/).

[Download the latest feed](https://github.com/gtfs-proxies/02-MPK-Wroclaw/releases/latest/download/02-MPK-Wroclaw.zip)

### Experimental feed with shapes from OpenStreetMap

[02-MPK-Wroclaw-osm-experimental.zip](https://github.com/gtfs-proxies/02-MPK-Wroclaw/releases/latest/download/02-MPK-Wroclaw-osm-experimental.zip)
has the same trips, times and stops as the normal feed, but its shapes follow the roads and
tram tracks of [OpenStreetMap](https://www.openstreetmap.org/copyright). The city's own shapes
are often a few metres beside the road.

- It is an experiment: some shapes may take the wrong road, and it may change or disappear.
- It is added to a release a few minutes after the normal feed. If it could not be built, the
  link above does not work until a later run adds it.
- Its shapes are data from OpenStreetMap contributors under the
  [ODbL](https://opendatacommons.org/licenses/odbl/1-0/). The normal feed has no data from
  OpenStreetMap.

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
5. If the latest release has no experimental feed yet, `compare-feeds.py` compares the normal feed
   with the archives, trip by trip. Then the feed is built again with `--osm` and today's extract
   from [Geofabrik](https://download.geofabrik.de/europe/poland/dolnoslaskie.html), compared in
   the same way, and added to the release.

The builder is pinned by version and checksum in the workflow. To update it, change both.

`archives.tsv` shows when each archive was first seen here (`first_seen`) and which dates it
covers. The 15 archives first seen on 2026-12-25 were already on the portal when the log started.
