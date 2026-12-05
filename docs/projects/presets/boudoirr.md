---
title: Boudoirr
description: Configure Whisparr, Velvarr or Cruisarr requests, Jellyfin playback, and Stash cataloging.
icon: material/heart
status: updated
---

# Boudoirr preset 🔞

Boudoirr combines required Privateerr, Gluetun, FlareSolverr, Prowlarr, and Whisparr services. qBittorrent, Velvarr, Jellyfin, Stash, Cleanuparr, and Watchtower are removable defaults. Maraudarr writes the project under `dist/boudoirr/`.

## Before you start

Choose **Boudoirr** in the [interactive generator](../plundarr/quick-start.md#1-open-the-interactive-generator). Review the requirements below before launch. The Make examples on this page are optional [repository helpers](../plundarr/quick-start.md#use-repository-helpers-later). To use Velvarr or Cruisarr, prepare:

- An amd64 or arm64 host for the request app.
- For Velvarr or Cruisarr with Jellyfin sign-in, a Jellyfin server, API key, and account with access to the intended libraries. For Stash-only Cruisarr, a Stash server and its API key.
- A Whisparr instance and its API key. Velvarr uses ThePornDB (TPDB) for movies and StashDB for scenes. For TMDB movie discovery in Cruisarr, prepare a TMDB API read access token.

Both request apps reach Whisparr over the network. Whisparr and the media server can run on another reachable host. Velvarr's image is public. If you select Cruisarr, prepare [private registry access](#prepare-cruisarr-storage-and-image-access) on the deployment host before launch.

## Generate and review the preset

The picker starts with Velvarr selected. Choose either request app, both, or neither. Jellyfin and Stash each have their own selection. From a Plundarr checkout, generate the default stack with:

```sh
make generate PRESET=boudoirr
```

To run both request apps, add `ADD_SERVICES=cruisarr` to the generation command. To use Cruisarr alone, also add `REMOVE_SERVICES=velvarr`.

To use an external Jellyfin server, omit the local playback service:

```sh
make generate PRESET=boudoirr REMOVE_SERVICES=jellyfin
```

Use `REMOVE_SERVICES=velvarr,jellyfin` to omit requests and the local Jellyfin server while retaining Stash. For a Usenet-only downloader lane:

```sh
make generate PRESET=boudoirr REMOVE_SERVICES=qbittorrent,cleanuparr ADD_SERVICES=sabnzbd
```

Repeat the complete service selection on regeneration. Review PIA credentials, host paths, user/group IDs, ports, generated secrets, and [recovery settings](../privateerr/automatic-recovery.md) in `dist/boudoirr/.env`, then validate:

```sh
docker compose --project-directory dist/boudoirr config --quiet
```

## Configure Whisparr libraries

Whisparr mounts persistent child directories below `/data`; the writable parent is temporary. Set `/data` as the root folder, use `movies/` and `scenes/` naming prefixes, set **Scene Import Folder Format** to `import`, and set **Recycling Bin** to `/data/recycle`. Keep durable files in the mounted children, not directly in the temporary parent.

Main and Alt default to `ghcr.io/whisparr/whisparr:v5-develop`. On first setup, finish authentication and use **Choose Metadata Sources** before importing. For Velvarr, select **StashDB** for scenes and **ThePornDB** for movies. For Cruisarr, match the movie source to the provider you plan to use for that connection. Whisparr locks these choices when you save them.

To select stable v3, set `WHISPARR_IMAGE=ghcr.io/hotio/whisparr` and `WHISPARR_TAG=v3` in the generated `.env`. Alt uses `WHISPARR_ALT_IMAGE` and `WHISPARR_ALT_TAG` independently.

For an independent second instance:

```sh
make generate PRESET=boudoirr ADD_SERVICES=whisparr-alt
```

Whisparr Alt uses its own config, API key, libraries, recycle directory, download category, and host port (`16970` by default). Add it separately in Prowlarr at `http://whisparr-alt:6969`; the primary instance uses `http://whisparr:6969`. Process shared import staging through one instance at a time. Follow the [Whisparr Alt setup](https://github.com/scottgigawatt/plundarr/blob/main/docker/services/whisparr-alt/README.md) for provider and mount details.

## Set up Velvarr

Before launching, give the configured host user and group write access to `VELVARR_CONFIG_PATH` (default `./config/velvarr`). If using a reverse proxy, set `VELVARR_ORIGIN` to the public browser origin. When running both request apps, keep their data directories and keys separate and prepare Cruisarr's registry access first.

1. Start the reviewed project and check Velvarr's health:

    ```sh
    docker compose --project-directory dist/boudoirr up --detach --pull always
    docker compose --project-directory dist/boudoirr ps velvarr
    ```

2. Open your host on port `16700`, or the configured `VELVARR_WEBUI_PORT`. Read `VELVARR_SETUP_SECRET` from the private `.env` to complete owner setup.
3. Connect Jellyfin and Whisparr. Within this project their addresses are `http://jellyfin:8096` and `http://whisparr:6969`. Use a browser-reachable Jellyfin address for playback.
4. Save the TPDB and StashDB credentials in Velvarr. Test the connections and sign in with an admitted Jellyfin account. Confirm an approved request reaches the intended Whisparr library.

## Prepare Cruisarr storage and image access

If you select Cruisarr, obtain access to its private GitHub Container Registry package and a personal access token (classic) with `read:packages`.

Maraudarr generates `CRUISARR_SETUP_SECRET` and `CRUISARR_SECRET_KEY` in the private `.env` and preserves them on regeneration. Keep both private. `CRUISARR_CONFIG_PATH` defaults to `./config/cruisarr`, mounted at `/data` for SQLite state and encrypted settings. Cruisarr needs no media or download mounts.

The container runs as `DEFAULT_PUID:DEFAULT_PGID` with `DEFAULT_GROUP`. Give that host identity write access to the configured data directory before launch. Startup does not change existing ownership. Runtime `CRUISARR_UID` or `CRUISARR_GID` variables do not change the process identity.

On the deployment host, authenticate before pulling the private image:

```sh
docker login ghcr.io
```

Enter your GitHub username and use the token as the password. Confirm `Login Succeeded`. Keep the token out of `.env`, Compose files, commands, and logs. Synology Container Manager also needs authenticated registry access on the NAS; a workstation login does not authenticate it.

Keep `CRUISARR_IMAGE` as the repository and `CRUISARR_TAG` as the separate image tag. The defaults select `ghcr.io/scottgigawatt/cruisarr:latest`. Choose a tag using [Plundarr’s Cruisarr image guide](https://scottgigawatt.github.io/plundarr/project-guides/cruisarr/#authenticate-and-select-the-image). See [private-image access](https://github.com/scottgigawatt/cruisarr/blob/main/docs/operations/private-images.md) for package permissions.

For an HTTPS reverse proxy, set `CRUISARR_ORIGIN` to the exact browser origin, without a path or trailing slash, and forward the HTTPS scheme. For example:

```sh
CRUISARR_ORIGIN="https://cruisarr.example.com"
```

Keep `CRUISARR_ALLOW_HTTP=1` when Stash, Jellyfin, or Whisparr uses private HTTP. Cruisarr's saved **Allow private HTTP** setting overrides this fallback. Recreate the container after changing environment values; a restart does not reload them.

## Complete Cruisarr owner setup

1. Launch the reviewed project and check status:

    ```sh
    docker compose --project-directory dist/boudoirr up --detach --pull always
    docker compose --project-directory dist/boudoirr ps
    ```

2. Confirm the VPN is healthy in local Privateerr/Gluetun logs, then open Cruisarr at the configured browser address. Boudoirr defaults to host port `16699`; the internal port is `6699`. Read `CRUISARR_SETUP_SECRET` locally from `.env` for first-run setup.
3. Choose your library. Use a server URL reachable from Cruisarr and a playback URL reachable from your browser.

    - **Stash only** — Enter a local owner username and a password of at least 15 characters, plus the Stash URLs and Stash API key. The local service address is `http://stash:9999`.
    - **Jellyfin** — Enter your owner account, Jellyfin URLs, and API key. The local service address is `http://jellyfin:8096`. Choose **Inspect connection**, select the owner's libraries, and confirm ownership.

4. Choose **Create owner account**.
5. Connect Whisparr at `http://whisparr:6969` with its API key. Add an optional Alt instance at `http://whisparr-alt:6969` with its own key.
6. Match each connection's movie provider to that Whisparr instance. Cruisarr supports TPDB and TMDB movies, StashDB scenes, and multiple Whisparr connections. Choose the default scene instance and configure provider credentials, root folders, quality profiles, and path mappings.
7. Test local owner sign-in for Stash-only setup, or admit and test the intended Jellyfin users. Submit representative movie and scene requests, confirm the intended Whisparr receives them, and verify playback after fulfillment.

With default mounts, primary Whisparr's `/data/movies` corresponds to Jellyfin's `/data/movies/main`; Alt's corresponds to `/data/movies/alt`. Scene paths follow `/data/scenes/main` and `/data/scenes/alt`. Adjust mappings when host paths change; do not expose staging or recycle folders as playback libraries.

A healthy Cruisarr container confirms application storage access. It does not verify owner setup, sign-in, provider connections, or fulfillment. If it stays unhealthy, check data-directory permissions and inspect logs locally. For `unauthorized` or `denied` pulls, check package access and registry authentication on the deployment host. A missing matching manifest requires checking the architecture and selected tag. Redact secrets before sharing diagnostics.

When Homepage is selected, Maraudarr adds a Cruisarr link card. Set `HOMEPAGE_VAR_CRUISARR_HREF` to the browser address; the internal service address is not a browser URL.

## Add Stash cataloging

Stash is independently removable in the interactive picker. It uses the same media root as Jellyfin, mounted read-only at `/data`. Only the creators directory at `/data/scenes/creators` and the recycle directory at `/data/recycle/stash` are writable; Whisparr-managed media stays protected.

Before launch, set `STASH_DATA_PATH` to your media root, `STASH_CREATORS_PATH` to that root's existing `scenes/creators` child, and `STASH_RECYCLE_PATH` to its `recycle/stash` directory. Grant the configured user/group the intended access. Docker can create the recycle directory, but its host ownership still needs to permit writes. Stash's separate config/database, metadata, images, cache, and previews live under `config/stash/` by default.

Open `http://YOUR-HOST:19999` for Boudoirr's default Stash port. Create an account, scan only your intended video libraries, and set the recycle-bin directory to `/data/recycle/stash`, outside scanned libraries. Try a small scan and playback sample before bulk preview generation. Identification through StashDB needs a separate account/API key; simply enabling Stash does not import existing NFO metadata.

Jellyfin integrations can use `http://stash:9999` in this project. Both applications see the same `/data` paths. Whisparr sees different child paths; do not enable scan/cleanup notifications with an unverified mapping. Scan Stash again after Whisparr moves or renames files.

Use [Stash setup and backup](https://scottgigawatt.github.io/plundarr/project-guides/stash/) for optional integrations and recovery. Export a Stash database backup before archiving its surrounding stopped application state; media, external paths, and `.env` need separate backups. Cache and previews can be regenerated.

## Choose the Jellyfin client

Jellyfin playback is selected by default. Its Web client supports preserved host-side JSON and local CSS; the separate Vue client is opt-in:

```sh
make generate PRESET=boudoirr ADD_SERVICES=jellyfin-vue
```

See [Jellyfin clients and customization](media-servers-and-books.md#customize-jellyfin-web-and-vue) for browser URLs, theme activation, privacy configuration, and client-specific limits. Plex is an optional additional service with host networking.

## Back up requests and libraries

> [!IMPORTANT]
> For each selected request app, back up its complete stopped data directory, including SQLite journal files. Keep the matching `VELVARR_SECRET_KEY` or `CRUISARR_SECRET_KEY` from `.env` separately. Restoring encrypted credentials requires that app's matching key. `make backup` does not include `.env` or data outside the selected config tree.

Follow the [Velvarr backup and restore procedure](https://scottgigawatt.github.io/plundarr/project-guides/velvarr/#back-up-request-data) for its storage and key.

Cruisarr is excluded from Watchtower because the watcher has no private-registry credentials. Before an intentional update, stop Cruisarr, copy its complete data directory and matching key, then start it again. With an authenticated deployment account, pull and recreate Cruisarr:

```sh
docker compose --project-directory dist/boudoirr pull cruisarr
docker compose --project-directory dist/boudoirr up -d cruisarr
```

Repeat the sign-in, connection, and request checks after updating. To recover, stop Cruisarr, restore into fresh storage, point `CRUISARR_CONFIG_PATH` at it, restore the matching key and permissions, then recreate and verify the service. Keep the original data until recovery is verified. See [Cruisarr backup and recovery](https://github.com/scottgigawatt/cruisarr/blob/main/docs/operations/maintenance.md#backup-and-recovery) for application details.

Keep recovery copies off-host and outside the config tree. Export each Whisparr instance's backup separately; stop it before raw file copies. Regeneration preserves state and secrets but does not stop omitted containers. Review [update and backup checks](../plundarr/upgrading.md) before pulling images or deleting host configuration.

[Open the shared configuration guide](../plundarr/configuration.md){ .md-button } [Troubleshoot the generated stack](../plundarr/troubleshooting.md){ .md-button .md-button--primary }
