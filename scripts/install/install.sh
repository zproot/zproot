#!/usr/bin/env bash
# Install built binaries to PREFIX/bin (default: $HOME/.local/bin).
# Usage: PREFIX=/path scripts/install/install.sh
set -euo pipefail
# shellcheck source=../../build/scripts/common.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../../build/scripts/common.sh"

cd "$ZPROOT_ROOT"
require_zig

PREFIX="${PREFIX:-${HOME:-/tmp}/.local}"
bindir="$PREFIX/bin"
mkdir -p "$bindir"

if [ ! -f zig-out/bin/zproot ] || [ ! -f zig-out/bin/zproot-loader ]; then
    run "$ZIG" build
fi

for artifact in zproot zproot-loader; do
    install -m 0755 "zig-out/bin/$artifact" "$bindir/$artifact"
done

checksum_dir="$ZPROOT_ROOT/dist/checksums"
mkdir -p "$checksum_dir"
(cd "$bindir" && sha256sum zproot zproot-loader > "$checksum_dir/installed.sha256")
info "installed zproot and zproot-loader into $bindir"
