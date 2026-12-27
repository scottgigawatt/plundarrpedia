---
title: Choose your starting point
description: Choose a VPN download stack or a complete generated media stack.
icon: material/map-marker-path
---

# Choose your starting point

Both quick starts use published images. Start with the smallest stack that meets your needs.

<div class="grid cards" markdown>

-   :material-shield-key:{ .lg .middle } **Start with Privateerr**

    ---

    Run Privateerr, Gluetun, and qBittorrent together. Check that Gluetun reports a healthy VPN tunnel and that you can sign in to qBittorrent.

    [:octicons-arrow-right-24: Start the VPN download stack](../projects/privateerr/quick-start.md)

-   :material-ship-wheel:{ .lg .middle } **Generate Plundarr**

    ---

    Choose services in Maraudarr, edit the generated settings, and start your media stack. Open the dashboard to access your services.

    [:octicons-arrow-right-24: Generate and launch Plundarr](../projects/plundarr/quick-start.md)

</div>

For a smaller Jellyfin, Plex, book, or utility deployment, [choose a preset](../projects/presets/index.md). You can [connect your applications](../projects/plundarr/connect-applications.md) or [update and back up your deployment](../projects/plundarr/upgrading.md) once the stack is running.

## What you need

Use Docker with Compose v2, private storage for settings, and an active Private Internet Access (PIA) subscription for the VPN-enabled routes. The default three-container and Plundarr stacks need an amd64 or arm64 host. Know where your media and downloads should live; each quick start identifies the values to change.

For NAS deployment, use the [Synology or TrueNAS guide](../guides/index.md) at the deployment step. You can generate a stack on a workstation and transfer it to the NAS.

[See how the containers connect](architecture.md). The Privateerr container generates the PIA WireGuard configuration file and can recover stale VPN connections; Gluetun carries VPN traffic.
