#!/bin/sh

#
# Copyright 2026-2027 Scott Gigawatt
#
# SPDX-License-Identifier: Apache-2.0
#
# test-runtime.sh: Exercise the static runtime in a disposable container.
#

set -eu

image=${1:?Specify a locally built image.}
project=${2:?Specify the site project path.}

container=$(docker run --rm --detach --read-only --tmpfs /tmp \
    --cap-drop ALL --security-opt no-new-privileges \
    --publish 127.0.0.1::8080 "$image")
trap 'docker stop "$container" >/dev/null 2>&1 || :' EXIT
address=$(docker port "$container" 8080/tcp)
site="http://$address"

#
# Wait for the published socket, then check public content and common headers.
#
attempt=0
until curl --fail --silent "$site/healthz" >/dev/null; do
    attempt=$((attempt + 1))
    if [ "$attempt" -ge 15 ]; then
        docker logs "$container"
        exit 1
    fi
    sleep 1
done

curl --fail --silent "$site/" > /dev/null
curl --fail --silent "$site/$project/" > /dev/null
headers=$(curl --fail --silent --head "$site/assets/stylesheets/extra.css")
printf '%s\n' "$headers" | grep -qi 'content-security-policy:'
printf '%s\n' "$headers" | grep -qi 'cache-control: no-cache'
[ "$(curl --silent --output /dev/null --write-out '%{http_code}' "$site/not-a-page/")" = 404 ]
docker exec "$container" sh -ec '[ "$(id -u)" = 101 ] && ! command -v python && ! command -v git'
