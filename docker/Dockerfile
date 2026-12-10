#
# Copyright 2026 Scott Gigawatt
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
ARG DOCS_PYTHON_TAG=3.15.3-slim-trixie@sha256:3d798c82cc312c95993cb79b1b22b02c838fc5fa6f43beb5cffe75d067cadc4e

#
# Default runtime image and tag that can be overridden using build args.
#
ARG NGINX_UNPRIVILEGED_IMAGE=nginxinc/nginx-unprivileged
ARG NGINX_UNPRIVILEGED_TAG=1.31.7-alpine3.24@sha256:b5047b9b76845eac124358373c6852377c52e4b05834a47647e955dd91cb8f1e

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
    pip install --no-cache-dir --only-binary=:all: --requirement requirements.txt

#
# Git history from the build context is trusted public repository metadata.
#
RUN git config --system --add safe.directory /docs
COPY docker/zensical-entrypoint.sh /usr/local/bin/zensical-entrypoint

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
# Use the specified unprivileged Nginx image for the production runtime.
#
FROM ${NGINX_UNPRIVILEGED_IMAGE}:${NGINX_UNPRIVILEGED_TAG} AS runtime

#
# Re-declare the runtime base values so labels can record the exact base image.
#
ARG NGINX_UNPRIVILEGED_IMAGE
ARG NGINX_UNPRIVILEGED_TAG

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
      org.opencontainers.image.base.name="docker.io/${NGINX_UNPRIVILEGED_IMAGE}:${NGINX_UNPRIVILEGED_TAG}"

#
# Remove unused curl, dynamic modules, and their transitive libraries.
# This static site needs only Nginx's built-in HTTP features; no module is loaded.
# The healthcheck uses BusyBox wget rather than curl.
# Require stable Alpine releases containing the BusyBox, PCRE2, zlib, and OpenSSL fixes.
#
USER 0
RUN apk del --no-cache \
        curl \
        nginx-module-geoip \
        nginx-module-image-filter \
        nginx-module-njs \
        nginx-module-xslt && \
    apk upgrade --no-cache && \
    apk add --no-cache \
        "busybox>=1.37.0-r32" \
        "pcre2>=10.49-r0" \
        "zlib>=1.3.2-r1" \
        "libcrypto3>=3.5.10-r0" \
        "libssl3>=3.5.10-r0"

#
# Copy the hardened server configuration and generated static site.
#
COPY docker/nginx.conf /etc/nginx/conf.d/default.conf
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
# Run Nginx as the unprivileged user supplied by the runtime base image.
#
USER 101
