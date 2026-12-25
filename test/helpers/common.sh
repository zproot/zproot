#!/usr/bin/env bash
# Shared test helpers for integration, regression and e2e harnesses.
set -euo pipefail

TEST_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
REPO_ROOT="$(cd "$TEST_ROOT/.." && pwd)"

fail() { printf 'FAIL: %s\n' "$*" >&2; exit 1; }
skip() { printf 'SKIP: %s\n' "$*" >&2; exit 0; }
pass() { printf 'PASS: %s\n' "$*"; }

assert_eq() {
    local expected="$1" actual="$2" label="$3"
    [ "$expected" = "$actual" ] || fail "$label: expected '$expected', got '$actual'"
}

assert_contains() {
    local haystack="$1" needle="$2" label="$3"
    case "$haystack" in
        *"$needle"*) ;;
        *) fail "$label: expected output to contain '$needle'" ;;
    esac
}

require_linux() {
    [ "$(uname -s)" = "Linux" ] || skip "ptrace integration tests require Linux (found $(uname -s))"
}

compile_fixture() {
    local src="$1" out="$2"
    local cc="${CC:-}"
    if [ -z "$cc" ]; then
        if command -v cc >/dev/null 2>&1; then cc=cc
        elif command -v gcc >/dev/null 2>&1; then cc=gcc
        elif command -v clang >/dev/null 2>&1; then cc=clang
        else skip "no C compiler found (set CC)"
        fi
    fi
    "$cc" -O2 -static -o "$out" "$src" || \
        "$cc" -O2 -o "$out" "$src" || fail "could not compile $src"
}

make_rootfs() {
    local root="$1"
    mkdir -p "$root/bin" "$root/etc" "$root/lib" "$root/usr/bin" "$root/tmp"
    cat > "$root/etc/os-release" <<'EOF'
NAME="Alpine Linux"
ID=alpine
VERSION_ID=3.21.0
EOF
}
