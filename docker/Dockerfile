#
# Copyright 2026-2027 Scott Gigawatt
#
# SPDX-License-Identifier: Apache-2.0
#
# Dockerfile: Build the Plundarrpedia static site and serve it from an
#             unprivileged Nginx runtime image.
#

#
# Default build-stage image and tag that can be overridden using build args.
#
ARG DOCS_PYTHON_IMAGE=python
ARG DOCS_PYTHON_TAG=3.15.3-slim-trixie@sha256:0f67aa500f18586fe4e9bb124c4431661e28e5254fddab76027fc8b8fc751b8a

#
# Default runtime image and tag that can be overridden using build args.
#
ARG ALPINE_TAG=3.25@sha256:deacde40308b959536d03736c06b3d40e090189155a25fe244ec5c606cf9dc2e

#
# Zensical runs on the builder architecture. The static output works on each
# target architecture, including ARMv7, which has no native Zensical wheel.
#
FROM --platform=$BUILDPLATFORM ${DOCS_PYTHON_IMAGE}:${DOCS_PYTHON_TAG} AS toolchain

#
# Set the Zensical project working directory.
#
WORKDIR /docs

#
# Install Git for published page metadata and the pinned Python toolchain.
# Use the current Debian security update for Git in the builder only.
#
COPY requirements.txt ./requirements.txt
# hadolint ignore=DL3008
RUN apt-get update && \
    apt-get install --no-install-recommends --yes git && \
    rm -rf /var/lib/apt/lists/* && \
    pip install --require-hashes --no-cache-dir --only-binary=:all: --requirement requirements.txt && \
    chmod 1777 /docs

#
# Git history from the build context is trusted public repository metadata.
#
RUN git config --system --add safe.directory /docs
COPY docker/zensical-entrypoint.sh /usr/local/bin/zensical-entrypoint
COPY docker/publish-site.py /usr/local/bin/publish-site.py

#
# Provide an empty Git history context for builds from source archives. CI
# replaces this stage with full, credential-free checkout metadata.
#
FROM scratch AS git-history

#
# Extend the shared toolchain with the source files needed for a production
# static-site build.
#
FROM toolchain AS build

#
# Copy only the configuration, public content, and theme overrides needed to
# render the production site.
#
COPY zensical.toml ./zensical.toml
COPY docs ./docs
COPY overrides ./overrides

#
# Build in strict mode. The optional read-only Git history is available only
# during this command so it never enters a build layer or the final image.
#
RUN --mount=type=bind,from=git-history,target=/docs/.git zensical-entrypoint build --clean

#
# Expose the generated site as a standalone BuildKit output target.
#
FROM scratch AS site

COPY --from=build /docs/site /

#
# Install only the HTTP runtime on the shared Alpine base.
#
FROM alpine:${ALPINE_TAG} AS runtime

#
# Re-declare the pinned base to record it in OCI metadata.
#
ARG ALPINE_TAG

#
# Image metadata that can be overridden using build args.
#
ARG IMAGE_CREATED=unknown
ARG IMAGE_REVISION=unknown
ARG IMAGE_VERSION=latest

#
# Add Open Container Initiative image labels. Container registries use these to
# link the package to its source, documentation, license, and build revision.
#
LABEL org.opencontainers.image.title="Plundarrpedia" \
      org.opencontainers.image.description="A one-stop wiki for Plundarr, Privateerr, and generated self-hosted media deployments." \
      org.opencontainers.image.url="https://scottgigawatt.github.io/plundarrpedia/" \
      org.opencontainers.image.documentation="https://scottgigawatt.github.io/plundarrpedia/" \
      org.opencontainers.image.source="https://github.com/scottgigawatt/plundarrpedia" \
      org.opencontainers.image.vendor="Scott Gigawatt" \
      org.opencontainers.image.licenses="Apache-2.0" \
      org.opencontainers.image.created="${IMAGE_CREATED}" \
      org.opencontainers.image.revision="${IMAGE_REVISION}" \
      org.opencontainers.image.version="${IMAGE_VERSION}" \
      org.opencontainers.image.base.name="docker.io/library/alpine:${ALPINE_TAG}"

#
# Install the patched HTTP server without a language runtime or dynamic modules.
# BusyBox supplies the health probe and remains the only required shell utility.
#
RUN apk upgrade --no-cache && \
    apk add --no-cache "nginx>=1.30.9-r0"

#
# Copy the read-only server configuration and the generated static artifact.
#
COPY docker/nginx.conf /etc/nginx/nginx.conf
COPY --from=build /docs/site /usr/share/nginx/html

#
# Document the unprivileged HTTP port used by the Nginx runtime.
#
EXPOSE 8080

#
# Verify the dedicated health endpoint without requiring additional packages.
#
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
    CMD ["wget", "--quiet", "--spider", "http://127.0.0.1:8080/healthz"]

#
# Run Nginx as the unprivileged numeric user with writable temporary files only in /tmp.
#
USER 101
ENTRYPOINT ["nginx", "-g", "daemon off;"]
