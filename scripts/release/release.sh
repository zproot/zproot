#!/usr/bin/env bash
# Build and package every cross-compiled target in build/ci/matrix.json.
# Usage: VERSION=v0.1.0 scripts/release/release.sh
set -euo pipefail
# shellcheck source=../../build/scripts/common.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../../build/scripts/common.sh"

cd "$ZPROOT_ROOT"
require_zig
require_python3
require_zig_version

VERSION="${VERSION:-$(git describe --tags --always --dirty 2>/dev/null || printf 'dev')}"
tarball_dir="$ZPROOT_ROOT/dist/tarballs"
checksum_dir="$ZPROOT_ROOT/dist/checksums"
mkdir -p "$tarball_dir" "$checksum_dir"
: > "$checksum_dir/SHA256SUMS"

count="$(matrix_count)"
for ((i = 0; i < count; i++)); do
    target="$(matrix_field target "$i")"
    opt="$(matrix_field optimize "$i")"
    [ "$target" = "native" ] && continue

    run "$ZIG" build "-Dtarget=$target" "-Doptimize=$opt"
    archive="$tarball_dir/zproot-$VERSION-$target.tar.gz"
    tar -czf "$archive" -C zig-out/bin zproot zproot-loader
    (cd "$tarball_dir" && sha256sum "$(basename "$archive")" >> "$checksum_dir/SHA256SUMS")
done

info "release artifacts written to $tarball_dir (VERSION=$VERSION)"
