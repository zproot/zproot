#!/usr/bin/env bash
# Build static musl Linux tracer/loader bundles for aarch64 and x86_64.
set -euo pipefail
# shellcheck source=../../build/scripts/common.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../../build/scripts/common.sh"

cd "$ZPROOT_ROOT"
require_zig
require_zig_version

out="$ZPROOT_ROOT/dist/musl"
mkdir -p "$out"

for target in aarch64-linux-musl x86_64-linux-musl; do
    run "$ZIG" build -Dtarget="$target" -Doptimize=ReleaseSafe
    stage="$(mktemp -d)"
    trap 'rm -rf "$stage"' EXIT
    cp zig-out/bin/zproot zig-out/bin/zproot-loader "$stage/"
    cp assets/shell-init/profile.sh "$stage/"
    cp assets/motd/zproot.motd "$stage/"
    archive="$out/zproot-musl-$target.tar.gz"
    run tar -czf "$archive" -C "$stage" .
    info "[$target] wrote $archive"
done

bash dist/checksums/generate.sh
