---
title: Start here
description: Run a working VPN download stack, then generate and expand your media stack.
icon: material/map
landing: true
hide:
  - navigation
  - toc
  - path
---

<div class="landing-copy" markdown="1">

Plundarrpedia
{ .landing-name }

# Your guide to *self-hosting.* { #start-your-media-stack }

Set up a VPN download stack with Privateerr or build a full media stack with Plundarr. Follow the guides for Docker, Synology, or TrueNAS.

[Start with Privateerr](projects/privateerr/quick-start.md){ .landing-primary }
[Explore Plundarr](projects/plundarr/quick-start.md){ .landing-secondary }

</div>

<div class="landing-guides" markdown="1">

## Choose your starting point

Both quick starts use published images. You can generate the larger stack through Maraudarr’s interactive terminal.

<div class="grid cards" markdown>

-   :material-shield-key:{ .lg .middle } **Start with Privateerr**

    ---

    Run three containers: Privateerr generates the PIA WireGuard configuration file, Gluetun runs the tunnel, and qBittorrent downloads through it.

    [:octicons-arrow-right-24: Start the VPN download stack](projects/privateerr/quick-start.md)

-   :material-ship-wheel:{ .lg .middle } **Generate Plundarr**

    ---

    Choose your services interactively, edit the generated settings, and start a complete media automation stack.

    [:octicons-arrow-right-24: Generate and launch Plundarr](projects/plundarr/quick-start.md)

</div>

Already running? [Connect your applications](projects/plundarr/connect-applications.md), [add a preset](projects/presets/index.md), or [update and back up your deployment](projects/plundarr/upgrading.md).

## What you need

Use Docker with Compose v2, private storage for settings, and an active Private Internet Access (PIA) subscription for the VPN-enabled routes. The default three-container and Plundarr stacks need an amd64 or arm64 host. Know where your media and downloads should live; each quick start identifies the values to change.

For NAS deployment, use the [Synology or TrueNAS guide](guides/index.md) at the deployment step. You can generate a stack on a workstation and transfer it to the NAS.

[See how the containers connect](start-here/architecture.md). The Privateerr container generates the PIA WireGuard configuration file and can recover stale VPN connections; Gluetun carries VPN traffic.

</div>
