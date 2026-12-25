#!/usr/bin/env bash
# Shared helpers for scripts/ and build/ automation.
set -euo pipefail

ZPROOT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
ZIG="${ZIG:-zig}"
export ZIG_GLOBAL_CACHE_HOME="${ZIG_GLOBAL_CACHE_HOME:-${HOME:-/tmp}/.cache/zproot-zig-global}"
export ZIG_LOCAL_CACHE_HOME="${ZIG_LOCAL_CACHE_HOME:-${HOME:-/tmp}/.cache/zproot-zig-local}"

info() { printf '[zproot] %s\n' "$*" >&2; }
warn() { printf '[zproot] warn: %s\n' "$*" >&2; }
die() { printf '[zproot] error: %s\n' "$*" >&2; exit 1; }

run() {
    info "+$*"
    "$@"
}

require_zig() {
    command -v "$ZIG" >/dev/null 2>&1 || die "zig not found; install Zig 0.16.0 or set ZIG=/path/to/zig"
}

require_python3() {
    command -v python3 >/dev/null 2>&1 || die "python3 is required to read build/ci/matrix.json"
}

require_zig_version() {
    require_zig
    local expected
    expected="$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["zig_version"])' \
        "$ZPROOT_ROOT/build/ci/matrix.json")" || die "cannot read expected Zig version"
    local actual
    actual="$("$ZIG" version)"
    [ "$actual" = "$expected" ] || die "Zig $expected required, found $actual"
}

matrix_field() {
    # matrix_field <json-field> <matrix-index>
    require_python3
    python3 -c '
import json, sys
data = json.load(open(sys.argv[1]))
print(data["builds"][int(sys.argv[3])][sys.argv[2]])
' "$ZPROOT_ROOT/build/ci/matrix.json" "$1" "$2"
}

matrix_count() {
    require_python3
    python3 -c 'import json,sys; print(len(json.load(open(sys.argv[1]))["builds"]))' \
        "$ZPROOT_ROOT/build/ci/matrix.json"
}
