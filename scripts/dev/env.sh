#!/usr/bin/env bash
# Source this file for convenient zproot development helpers:
#   source scripts/dev/env.sh
#   zbuild, ztest, zfmt, zcheck
set -euo pipefail

ZPROOT_DEV_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
export ZPROOT_ROOT="$ZPROOT_DEV_ROOT"
export ZIG="${ZIG:-zig}"
export ZIG_GLOBAL_CACHE_HOME="${ZIG_GLOBAL_CACHE_HOME:-${HOME:-/tmp}/.cache/zproot-zig-global}"
export ZIG_LOCAL_CACHE_HOME="${ZIG_LOCAL_CACHE_HOME:-${HOME:-/tmp}/.cache/zproot-zig-local}"

zbuild() { (cd "$ZPROOT_ROOT" && "$ZIG" build "$@"); }
ztest() { (cd "$ZPROOT_ROOT" && bash scripts/test/run.sh "$@"); }
zfmt() { (cd "$ZPROOT_ROOT" && bash scripts/format/format.sh "$@"); }
zcheck() { (cd "$ZPROOT_ROOT" && bash scripts/ci/check.sh "$@"); }

if [ "${BASH_SOURCE[0]}" = "$0" ]; then
    printf 'zproot dev environment\n\nSource this file to enable zbuild, ztest, zfmt, zcheck:\n  source %s\n' "${BASH_SOURCE[0]}"
fi
