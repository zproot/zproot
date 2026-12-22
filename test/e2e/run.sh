#!/usr/bin/env bash
# End-to-end check on a connected Android device or emulator.
# Needs adb, the app installed, and an installed guest rootfs.
# Skips with exit 0 when no device is connected.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

APP_ID="${ZPROOT_APP_ID:-com.zproot}"
DISTRO="${1:-alpine}"

if ! command -v adb >/dev/null 2>&1; then
    echo "skip: adb not found" >&2
    exit 0
fi
if [[ "$(adb get-state 2>/dev/null || true)" != "device" ]]; then
    echo "skip: no Android device or emulator connected" >&2
    exit 0
fi

# The Android app provides zproot-cli in the app files dir. See the README
# section "Integration tests".
out="$(adb shell "run-as $APP_ID files/usr/bin/zproot-cli test $DISTRO" 2>&1)"
rc=$?
echo "$out"
if [[ $rc -ne 0 ]]; then
    echo "e2e failed for $DISTRO on device" >&2
    exit 1
fi
echo "e2e: ok"
