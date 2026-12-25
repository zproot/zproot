#!/usr/bin/env bash
# Build all four Android ABIs and lay out jniLibs for packaging into an APK.
set -euo pipefail
# shellcheck source=../../build/scripts/common.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../../build/scripts/common.sh"

cd "$ZPROOT_ROOT"
require_zig
require_zig_version

out="$ZPROOT_ROOT/dist/android/jniLibs"
rm -rf "$out"
mkdir -p "$out"

declare -A abis=(
    [arm64-v8a]=aarch64-linux-android
    [armeabi-v7a]=arm-linux-android
    [x86_64]=x86_64-linux-android
    [x86]=x86-linux-android
)

for gradle_abi in arm64-v8a armeabi-v7a x86_64 x86; do
    triple="${abis[$gradle_abi]}"
    mkdir -p "$out/$gradle_abi"
    run "$ZIG" build -Dtarget="$triple" -Doptimize=ReleaseSafe
    cp zig-out/bin/zproot "$out/$gradle_abi/libzproot.so"
    cp zig-out/bin/zproot-loader "$out/$gradle_abi/libzproot_loader.so"
    chmod 0755 "$out/$gradle_abi"/*.so
    info "[$gradle_abi] packaged $triple"
done

bash dist/checksums/generate.sh
info "Android native libraries written to $out"
