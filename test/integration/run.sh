#!/usr/bin/env bash
# Host smoke test: run static guest programs inside a temporary rootfs.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

ZPROOT="${ZPROOT:-./zig-out/bin/zproot}"
if [[ ! -x "$ZPROOT" ]]; then
    echo "missing $ZPROOT, run: bash scripts/build/build.sh" >&2
    exit 1
fi
if ! command -v zig >/dev/null 2>&1; then
    echo "integration: zig not found, cannot build fixture" >&2
    exit 1
fi

ROOTFS="$(mktemp -d)"
trap 'rm -rf "$ROOTFS"' EXIT
mkdir -p "$ROOTFS/bin" "$ROOTFS/etc"
printf 'NAME="test rootfs"\nID=test\nVERSION_ID=0\n' > "$ROOTFS/etc/os-release"

zig cc -static -o "$ROOTFS/bin/hello" examples/minimal/hello.c
zig cc -static -o "$ROOTFS/bin/open_read" examples/redirect/open_read.c

# The first exec must use the host path: the tracer starts after this exec.
out="$("$ZPROOT" --rootfs "$ROOTFS" "$ROOTFS/bin/hello" 2>/dev/null)"
[[ "$out" == "hello from zproot guest" ]] || { echo "unexpected hello output: $out"; exit 1; }

# A later open() of an absolute guest path is rewritten under the rootfs.
out2="$("$ZPROOT" --rootfs "$ROOTFS" "$ROOTFS/bin/open_read" 2>/dev/null)"
grep -q '^ID=test$' <<< "$out2" || { echo "path rewrite failed: $out2"; exit 1; }

echo "integration: ok"
