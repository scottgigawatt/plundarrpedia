---
title: Advanced Usage
description: Build, publish, customize, and maintain Plundarrpedia beyond the local quick start.
icon: material/map-marker-path
---

# Advanced usage

Use this page to build or host Plundarrpedia and review its publication model. For Markdown authoring, follow [contributing](CONTRIBUTING.md). Work from the repository root with Git, Make, Docker, and Compose available.

## Authoring routes

`make docs-serve` starts the Docker-based live preview at <http://localhost:8000>, using `example.env` if no local `.env` exists. Use `make docs-serve DOCS_AUTHOR_PORT=8001` for a port conflict.

For other build/runtime targets, create `.env` from `example.env` only if absent and review host-specific values. Keep existing assignments. `make docs` exports a strict build to `site/`; `make clean-artifacts` removes the files registered by that export, so inspect any `SITE_OUTPUT_PATH` override first. Edit sources, not generated HTML.

## Zensical features { #material-features }

Use tabs for real alternatives and cards for route choices. Keep required steps and warnings visible. Confirm custom syntax renders under `zensical.toml`; shared GitHub Markdown has fewer supported features. Diagrams need an equivalent explanation and must fit narrow screens.

## Production image builds

Build the checkout after preparing `.env`:

```sh
make build
```

The image serves static files on port `8080` with unprivileged Nginx on the pinned Alpine base. The build overlay produces `plundarrpedia:local` without replacing the published GHCR tag. Published images support amd64, arm64, and arm/v7. Use an amd64 or arm64 builder for local builds and Docker authoring because those platforms have native Zensical wheels. Validate all published platforms when image inputs change:

```sh
make build-platforms
```

This Buildx target is cache-only by default, not publication. The [published-image hosting guide](GHCR_README.md) explains running a published image without rebuilding source.

## Publishing routes

| Destination | Workflow | Output |
| --- | --- | --- |
| GitHub Pages | `pages.yml` | Static website |
| GHCR | `build-and-push.yml` | Multi-platform Nginx image |

Applicable `main` changes publish `edge` and `sha-<commit>`. Stable annotated semantic-version tags publish the exact version, minor version, `latest`, and a SHA tag; prereleases omit `latest`. Tags must reference a commit already on `main` and must never be moved or reused. Manual image publication is restricted to `main`.

Git history supplies page author credits and revision dates for published builds. Local Docker preview and export use only public site sources and omit those details.

GitHub Pages deploys only after a stable GitHub release is published and the exact GHCR manifest matches its source commit. It resolves the latest published stable release, so publishing an older release does not replace the current site. A merge may update the edge image; it does not deploy Pages. Image publication includes Trivy scanning, SBOM/provenance, and a manifest-bound build attestation.

## Build notifications

Maintainers can configure optional Discord publication notices. The [notification guide](https://github.com/scottgigawatt/plundarrpedia/blob/main/.github/discord/README.md) owns destinations, secret names, payload previews, and delivery troubleshooting. Notification failures do not change publication results; never use a rebuild to probe delivery.

## Pinned build inputs

Actions use immutable SHAs and container bases use version/digest pairs. Renovate proposes updates. `requirements.txt` pins the Zensical engine and UI versions; transitive Python dependencies are not fully locked or hash-verified.

For dependency changes, verify matching version comments, strict site/lint checks, read-only/unprivileged runtime behavior, and the affected published architectures.

## Useful maintenance commands

Use `make help` for the complete list. `make config` prints resolved Compose and `make env` prints interpolation values; keep output private. `make logs` follows the production container.

`make up` pulls and starts the configured GHCR image. `make up-build` starts the local image through the build overlay. `make down` stops and removes the running stack. These change container state and are separate from documentation validation.
