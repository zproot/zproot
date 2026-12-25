#!/usr/bin/env bash
# Build the tracer and loader with optional target/optimize overrides.
# Usage: scripts/build/build.sh [zig build args...]
set -euo pipefail
# shellcheck source=../../build/scripts/common.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../../build/scripts/common.sh"

cd "$ZPROOT_ROOT"
require_zig

if [ "$#" -eq 0 ]; then
    run "$ZIG" build
else
    run "$ZIG" build "$@"
fi

for artifact in zproot zproot-loader; do
    [ -f "zig-out/bin/$artifact" ] || die "missing artifact zig-out/bin/$artifact"
done
info "built zig-out/bin/zproot and zig-out/bin/zproot-loader"
