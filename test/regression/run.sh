#!/usr/bin/env bash
# Regression cases for path canonicalization and passthrough boundaries.
set -euo pipefail
# shellcheck source=../helpers/common.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../helpers/common.sh"

require_linux
cd "$REPO_ROOT"

ZIG="${ZIG:-zig}"
"$ZIG" build

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
bash "$TEST_ROOT/helpers/mkrootfs.sh" "$tmp/rootfs"
tracer="$REPO_ROOT/zig-out/bin/zproot"

# Repeated separators and '.' must normalize to the same file.
out="$("$tracer" --rootfs "$tmp/rootfs" /bin/open_read ///etc/./os-release)"
assert_contains "$out" "ID=alpine" "normalize separators and dots"

# Parent traversal must be clamped at the rootfs boundary, never escaping it.
out="$("$tracer" --rootfs "$tmp/rootfs" /bin/open_read /../../../etc/os-release)"
assert_contains "$out" "ID=alpine" "clamp traversal at rootfs"

# A literal path under rootfs is already a host path and must not be prefixed twice.
out="$("$tracer" --rootfs "$tmp/rootfs" /bin/open_read "$tmp/rootfs/etc/os-release")"
assert_contains "$out" "ID=alpine" "do not double-prefix host paths"

printf 'regression tests passed\n'
