#!/usr/bin/env bash
# Source this in a development shell: source scripts/dev/env.sh
zproot_root="$(git rev-parse --show-toplevel)"
export PATH="$zproot_root/zig-out/bin:$PATH"
if ! command -v zig >/dev/null 2>&1; then
    echo "scripts/dev/env.sh: zig 0.16.0 is not in PATH" >&2
fi
export ZPROOT_ROOT="$zproot_root"
unset zproot_root
