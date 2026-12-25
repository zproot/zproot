#!/usr/bin/env bash
# Stage Android-ready binaries and optionally upload release artifacts.
# Usage: TAG=v0.1.0 scripts/deploy/deploy.sh [--upload]
set -euo pipefail
# shellcheck source=../../build/scripts/common.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../../build/scripts/common.sh"

cd "$ZPROOT_ROOT"
require_zig

stage="$ZPROOT_ROOT/dist/apk"
mkdir -p "$stage"

run "$ZIG" build build-android-aarch64
for artifact in zproot zproot-loader; do
    install -m 0755 "zig-out/android-aarch64/$artifact" "$stage/$artifact"
done
(cd "$stage" && sha256sum zproot zproot-loader > "$ZPROOT_ROOT/dist/checksums/apk.sha256")

if [ "${1:-}" = "--upload" ]; then
    TAG="${TAG:?TAG is required with --upload}"
    command -v gh >/dev/null 2>&1 || die "gh CLI is required for --upload"
    run gh release upload "$TAG" "$stage"/zproot "$stage"/zproot-loader --clobber
fi

info "staged Android binaries in $stage"
