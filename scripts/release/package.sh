#!/usr/bin/env bash
# Build release tarballs for the 4 Android ABIs and the musl target.
# Usage: bash scripts/release/package.sh <version>
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

VERSION="${1:?usage: package.sh <version>}"
OUT="dist/tarballs"
mkdir -p "$OUT"

package() {
    local target="$1" label="$2"
    bash scripts/build/build.sh "$target" ReleaseSafe
    tar -czf "$OUT/zproot-$VERSION-$label.tar.gz" -C zig-out/bin zproot zproot-loader
}

rm -f "$OUT"/zproot-"$VERSION"-*.tar.gz "$OUT/SHA256SUMS"
# Android ABIs
package arm64-v8a arm64-v8a
package armeabi-v7a armeabi-v7a
package x86_64 x86_64
package x86 x86
# Static Linux ARM64
package aarch64-linux-musl aarch64-linux-musl
( cd "$OUT" && sha256sum zproot-"$VERSION"-*.tar.gz > SHA256SUMS )
cat "$OUT/SHA256SUMS"
