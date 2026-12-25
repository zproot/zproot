#!/usr/bin/env bash
# End-to-end test on a connected Android device or Linux guest environment.
# Requires: adb, ROOTFS (path to a guest rootfs on the device), and
# ZPROOT_BIN (path to the zproot binary on the device).
set -euo pipefail
# shellcheck source=../helpers/common.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../helpers/common.sh"

command -v adb >/dev/null 2>&1 || skip "adb not installed"
[ -n "${ROOTFS:-}" ] || skip "ROOTFS is not set (guest rootfs path on device)"
[ -n "${ZPROOT_BIN:-}" ] || skip "ZPROOT_BIN is not set (zproot binary path on device)"

adb_opts=()
[ -n "${ADB_SERIAL:-}" ] && adb_opts=(-s "$ADB_SERIAL")

adb "${adb_opts[@]}" shell "test -x '$ZPROOT_BIN'" || fail "$ZPROOT_BIN is not executable on device"
adb "${adb_opts[@]}" shell "test -f '$ROOTFS/etc/os-release'" || fail "$ROOTFS/etc/os-release missing"

out="$(adb "${adb_opts[@]}" shell "'$ZPROOT_BIN' --rootfs '$ROOTFS' /bin/sh -c 'echo zproot-e2e'")"
assert_contains "$out" "zproot-e2e" "device shell execution"

printf 'e2e tests passed\n'
