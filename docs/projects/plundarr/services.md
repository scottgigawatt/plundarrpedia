---
title: Plundarr Service Catalog
description: Understand the current selectable Plundarr services, dependencies, and preset boundaries.
icon: material/view-grid-plus
status: updated
---

# Service catalog

Choose services for the tasks you need. `make services` and `make presets` report the catalog packaged in your selected Maraudarr image, including required companions and removable defaults. Use the [preset comparison](../presets/index.md) for deployment shapes.

## VPN and discovery

| Services | Purpose |
| --- | --- |
| Privateerr | Generate the PIA WireGuard configuration file and monitor VPN recovery |
| Gluetun | Run the VPN tunnel used by torrent clients |
| Prowlarr | Share indexers across media managers |
| FlareSolverr | Handle supported challenges when a configured indexer requires it |

## Downloads and automation

| Services | Purpose |
| --- | --- |
| qBittorrent | Torrent downloads; the default downloader in Plundarr and Boudoirr |
| SABnzbd or NZBGet | Optional Usenet lanes; either or both may be selected |
| Radarr, Sonarr, Sonarr Anime, Lidarr | Movie, television, separate anime, or music management |
| Whisparr and Whisparr Alt | Independent adult-media instances with separate providers, state, and categories |
| Bazarr | Subtitles |
| Seerr, Velvarr, or Cruisarr | Media requests. Boudoirr offers public Velvarr with Jellyfin sign-in and private Cruisarr with either Stash-only local sign-in or Jellyfin sign-in. |
| Unpackerr | [Extract downloaded archives](configuration.md#extract-archived-torrents) for import by Radarr or Sonarr |
| Cleanuparr | Policy-driven rejected/stalled download cleanup |
| Recyclarr | Explicit preview/apply of Radarr/Sonarr quality settings |

Lidarr supports amd64/arm64, not arm/v7. Cruisarr requires amd64/arm64 and private-registry access; complete [Boudoirr setup](../presets/boudoirr.md) before use. See [NZBGet settings](configuration.md#nzbget-first-run-settings) and [Recyclarr commands](configuration.md#music-and-quality-synchronization) for application setup.

## Playback and ebooks

| Services | Purpose |
| --- | --- |
| Plex | Host-networked media server with read-only library mounts |
| Jellyfin | Media server with a writable `/data` root |
| Stash | Independent adult-media cataloging and playback with protected shared media |
| Jellyfin Vue | Optional experimental browser client; requires a browser-reachable Jellyfin server |
| Audiobookshelf | [Serve read-only audiobooks](../presets/media-servers-and-books.md#add-audiobookshelf) with optional podcast storage |
| Calibre-Web Automated | Ebook library and automatic ingest |

Velvarr, Cruisarr, and Jellyfin Vue can connect to a Jellyfin server in another project. Stash is a removable Boudoirr default; see [shared-library setup](../presets/boudoirr.md#add-stash-cataloging) before enabling file changes. Vue and Calibre-Web Automated require amd64/arm64. Calibre's ingest directory removes processed files, and its image is excluded from Watchtower because updates can migrate databases. Follow [media-server and ebook setup](../presets/media-servers-and-books.md).

## Media curation utilities

| Services | Purpose |
| --- | --- |
| Kometa, ImageMaid, Themerr | Duplex core: collections/overlays, artwork maintenance, and Plex/Jellyfin theme songs |
| PATTRMM Neo and Notifiarr | Duplex removable defaults: generated collections and notifications |
| Tautulli | Optional Plex activity/history |
| Overlay Reset | Optional `tools`-profile repair, invoked explicitly |

Kometa uses external operator-owned configuration. Themerr requires amd64/arm64 and a separate token key paired with its state. Prepare Neo settings/output and verify every selected settings run. Overlay Reset has no undo; review its dry run and backups first. The [Duplex guide](../presets/duplex.md) covers those requirements.

## Operations

| Services | Purpose |
| --- | --- |
| Tracearr | Media monitoring with TimescaleDB/Redis companions; amd64/arm64 |
| Homepage | Dashboard with generated shared-password login |
| Swatcharr | [Choose a shared palette](configuration.md#apply-a-shared-palette-with-swatcharr) for supported web interfaces |
| Duplicati | Encrypted configuration/host-data backups |
| Portainer | Docker management through the host socket |
| Speedtest Tracker and Apprise | Network history and notifications |
| Watchtower | Automatic updates or a single update pass |

Read [Tracearr setup and database exports](monitoring.md), [Homepage login](homepage.md), and [Portainer access](../presets/portainer.md) before launch.

> [!CAUTION]
> Image updates can introduce incompatible configuration or database migrations. Run only one persistent Watchtower daemon per host and keep coordinated services excluded until their upgrade path is tested.

## Inspect dependency resolution

After [choosing the generator](quick-start.md#use-repository-helpers-later), replace the placeholders with catalog IDs:

```sh
make generate PRESET=YOUR-PRESET ADD_SERVICES=SERVICE-ID
make compose-services PRESET=YOUR-PRESET
```

Keep your complete existing service selection on regeneration. Generator architecture support does not guarantee support for every selected application.
