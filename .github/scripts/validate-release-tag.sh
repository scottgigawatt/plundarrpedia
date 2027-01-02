#!/bin/sh

#
# Copyright 2026-2027 Scott Gigawatt
#
# SPDX-License-Identifier: Apache-2.0
#
# validate-release-tag.sh: Verify an annotated local release tag against main.
#
# Usage: validate-release-tag.sh <tag> <expected-commit>
#

set -eu

tag=${1:?Specify an annotated release tag.}
expected=${2:?Specify the full release commit SHA.}
tag_ref="refs/tags/$tag"
semver='^v(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)\.(0|[1-9][0-9]*)(-((0|[1-9][0-9]*)|([0-9A-Za-z-]*[A-Za-z-][0-9A-Za-z-]*))(\.((0|[1-9][0-9]*)|([0-9A-Za-z-]*[A-Za-z-][0-9A-Za-z-]*)))*)?(\+[0-9A-Za-z-]+(\.[0-9A-Za-z-]+)*)?$'

#
# Trust the peeled tag commit rather than the tag object's own identifier.
#
if ! printf '%s\n' "$tag" | grep -Eq "$semver" ||
   [ "$(git cat-file -t "$tag_ref" 2>/dev/null)" != tag ] ||
   [ "$(git rev-parse --verify "$tag_ref^{commit}")" != "$expected" ]; then
    printf 'Release tag %s must be annotated SemVer and point to %s.\n' "$tag" "$expected" >&2
    exit 1
fi

#
# Use the full history provided by checkout without restoring write credentials.
#
if ! git merge-base --is-ancestor "$expected" refs/remotes/origin/main; then
    printf 'Release tag %s must point to a commit on main.\n' "$tag" >&2
    exit 1
fi
