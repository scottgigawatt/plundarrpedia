#!/bin/sh

#
# Copyright 2026-2027 Scott Gigawatt
#
# SPDX-License-Identifier: Apache-2.0
#
# zensical-entrypoint.sh: Run the container doc toolchain with Git history when
#                         the build context supplies it.
#
# Usage: zensical-entrypoint.sh build|serve [Zensical options]
#

set -eu

command=$1
shift

#
# Source-only builds omit Git metadata so they can build from archives and
# avoid mounting the operator's checkout and local environment.
#
if ! git rev-parse --verify HEAD >/dev/null 2>&1; then
    sed '/^\[project\.plugins\.git-authors\]$/a\
enabled = false
/^\[project\.plugins\.git-revision-date-localized\]$/a\
enabled = false
' zensical.toml > .zensical-container.toml
    set -- --config-file .zensical-container.toml "$@"
fi

exec zensical "$command" "$@"
