#!/usr/bin/env bash
# Thin entry point for editor/tooling integration: zig fmt --check on one file.
# Usage: configs/formatting/zig-fmt.sh <file.zig>
set -euo pipefail

[ "$#" -eq 1 ] || { printf 'usage: %s <file.zig>\n' "$0" >&2; exit 2; }
ZIG="${ZIG:-zig}"
exec "$ZIG" fmt --check "$1"
