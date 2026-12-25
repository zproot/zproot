#!/usr/bin/env bash
# Integration tests for the ptrace tracer against a minimal guest rootfs.
set -euo pipefail
# shellcheck source=../helpers/common.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../helpers/common.sh"

require_linux
cd "$REPO_ROOT"

ZIG="${ZIG:-zig}"
"$ZIG" build

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
bash "$TEST_ROOT/helpers/mkrootfs.sh" "$tmp/rootfs"
tracer="$REPO_ROOT/zig-out/bin/zproot"

printf 'running /bin/hello\n'
out="$("$tracer" --rootfs "$tmp/rootfs" /bin/hello one two)"
assert_contains "$out" "hello argc=3 argv0=/bin/hello" "hello argv0"
assert_contains "$out" "arg[1]=one" "hello arg1"
assert_contains "$out" "arg[2]=two" "hello arg2"
pass "hello argv and execve path rewriting"

printf 'running /bin/open_read /etc/os-release\n'
out="$("$tracer" --rootfs "$tmp/rootfs" /bin/open_read /etc/os-release)"
assert_contains "$out" "NAME=\"Alpine Linux\"" "openat path rewriting"

printf 'running /bin/hello --fail\n'
set +e
"$tracer" --rootfs "$tmp/rootfs" /bin/hello --fail >/dev/null 2>&1
rc=$?
set -e
assert_eq "42" "$rc" "guest exit status propagation"

printf 'running /bin/sigsys_probe\n'
"$tracer" --rootfs "$tmp/rootfs" /bin/sigsys_probe >/dev/null
pass "sigsys probe survived"

printf 'integration tests passed\n'
