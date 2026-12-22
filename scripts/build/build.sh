#!/usr/bin/env bash
# Build the tracer and loader.
# Usage: bash scripts/build/build.sh [abi|target] [optimize]
#
# ABIs:  arm64-v8a (default), armeabi-v7a, x86_64, x86, all
# Targets: aarch64-linux-android, arm-linux-androideabi,
#          x86_64-linux-android, x86-linux-android, host
#
# "all" builds the four Android ABIs and copies each pair to
# dist/android/<abi>/. Default optimize is ReleaseSafe.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

TARGET="${1:-arm64-v8a}"
OPTIMIZE="${2:-ReleaseSafe}"

zig_target() {
    case "$1" in
        arm64-v8a|aarch64-linux-android) echo "aarch64-linux-android" ;;
        armeabi-v7a|arm-linux-androideabi) echo "arm-linux-androideabi" ;;
        x86_64|x86_64-linux-android) echo "x86_64-linux-android" ;;
        x86|x86-linux-android) echo "x86-linux-android" ;;
        *-linux-*) echo "$1" ;;
        *) echo "unknown target: $1" >&2; exit 2 ;;
    esac
}

if [[ "$TARGET" == "all" ]]; then
    for abi in arm64-v8a armeabi-v7a x86_64 x86; do
        zt="$(zig_target "$abi")"
        echo "== $abi ($zt) =="
        zig build "-Dtarget=$zt" "-Doptimize=$OPTIMIZE"
        mkdir -p "dist/android/$abi"
        cp zig-out/bin/zproot zig-out/bin/zproot-loader "dist/android/$abi/"
    done
    exit 0
fi

if [[ "$TARGET" == "host" ]]; then
    zig build "-Doptimize=$OPTIMIZE"
else
    zig build "-Dtarget=$(zig_target "$TARGET")" "-Doptimize=$OPTIMIZE"
fi
