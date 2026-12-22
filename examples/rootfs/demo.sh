#!/usr/bin/env bash
# Build a tiny rootfs and show that a guest open() is rewritten under it.
set -euo pipefail

ZPROOT="${ZPROOT:-./zig-out/bin/zproot}"
ROOTFS="${1:-/tmp/zproot-demo-rootfs}"
CC="${CC:-zig cc}"

mkdir -p "$ROOTFS/bin" "$ROOTFS/etc"
$CC -static -o "$ROOTFS/bin/open_read" "$(dirname "$0")/../redirect/open_read.c"

cat > "$ROOTFS/etc/os-release" <<'OSR'
NAME="zproot demo"
ID=zproot
VERSION_ID=0.1
OSR

# Use the host path of the binary: the tracer attaches after this first exec.
"$ZPROOT" --rootfs "$ROOTFS" "$ROOTFS/bin/open_read" 2>/dev/null
