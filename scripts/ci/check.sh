#!/usr/bin/env bash
# Run the same checks as .github/workflows/build.yml locally.
set -euo pipefail
# shellcheck source=../../build/scripts/common.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../../build/scripts/common.sh"

cd "$ZPROOT_ROOT"
require_zig
require_python3
require_zig_version

run "$ZIG" build test

count="$(matrix_count)"
for ((i = 0; i < count; i++)); do
    name="$(matrix_field name "$i")"
    target="$(matrix_field target "$i")"
    opt="$(matrix_field optimize "$i")"
    [ "$target" = "native" ] && continue

    run "$ZIG" build "-Dtarget=$target" "-Doptimize=$opt"
    for artifact in zproot zproot-loader; do
        bin="zig-out/bin/$artifact"
        [ -f "$bin" ] || die "[$name] missing $bin"
        if command -v file >/dev/null 2>&1; then
            info "[$name] $(file -b "$bin")"
        fi
    done
done

info "CI checks passed"
