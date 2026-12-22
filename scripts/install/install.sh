#!/usr/bin/env bash
# Install zproot binaries on an Android device over adb.
# Usage: bash scripts/install/install.sh
# Env:   ZPROOT_APP_ID (default com.zproot)
# The script reads ro.product.cpu.abi, builds that ABI, then pushes both
# binaries into the app private dir with run-as.
# Host install for debugging: bash scripts/install/install.sh --host [prefix]
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

if [[ "${1:-}" == "--host" ]]; then
    PREFIX="${2:-$HOME/.local}"
    mkdir -p "$PREFIX/bin"
    for bin in zproot zproot-loader; do
        if [[ ! -x "zig-out/bin/$bin" ]]; then
            echo "missing zig-out/bin/$bin, run: bash scripts/build/build.sh host" >&2
            exit 1
        fi
        install -m 0755 "zig-out/bin/$bin" "$PREFIX/bin/$bin"
    done
    echo "installed host binaries to $PREFIX/bin"
    exit 0
fi

APP_ID="${ZPROOT_APP_ID:-com.zproot}"
REMOTE="files/bin"

if ! command -v adb >/dev/null 2>&1; then
    echo "adb not found; install Android platform-tools" >&2
    exit 1
fi
if [[ "$(adb get-state 2>/dev/null || true)" != "device" ]]; then
    echo "no Android device or emulator connected" >&2
    exit 1
fi

DEVICE_ABI="$(adb shell getprop ro.product.cpu.abi 2>/dev/null | tr -d '\r')"
case "$DEVICE_ABI" in
    arm64-v8a|armeabi-v7a|x86_64|x86) ;;
    arm64-v8a.*) DEVICE_ABI="arm64-v8a" ;;
    *) echo "unsupported device ABI: $DEVICE_ABI" >&2; exit 1 ;;
esac
echo "device ABI: $DEVICE_ABI"

bash scripts/build/build.sh "$DEVICE_ABI" ReleaseSafe

for bin in zproot zproot-loader; do
    # Staging in the app private dir needs run-as. The loader is copied to
    # nativeLibraryDir by the Android app to satisfy W^X.
    adb shell "run-as $APP_ID mkdir -p $REMOTE"
    adb shell "run-as $APP_ID sh -c 'cat > $REMOTE/$bin && chmod 755 $REMOTE/$bin'" < "zig-out/bin/$bin"
done

echo "installed zproot and zproot-loader ($DEVICE_ABI) on device for $APP_ID"
