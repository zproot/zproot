#!/usr/bin/env bash
# Static checks that do not need a guest rootfs.
set -euo pipefail
# shellcheck source=../../build/scripts/common.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../../build/scripts/common.sh"

cd "$ZPROOT_ROOT"

run bash scripts/format/format.sh --check

if command -v shellcheck >/dev/null 2>&1; then
    while IFS= read -r -d '' f; do
        shellcheck "$f"
    done < <(find scripts build test assets configs -name '*.sh' -type f -print0 2>/dev/null)
else
    warn "shellcheck not installed; skipping shell lint"
fi

# Check for trailing whitespace in tracked text sources (excluding generated output).
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    if git grep -n '[[:blank:]]$' -- '*.zig' '*.sh' '*.yml' '*.json' >/dev/null; then
        git grep -n '[[:blank:]]$' -- '*.zig' '*.sh' '*.yml' '*.json'
        die "trailing whitespace found"
    fi
fi

info "lint passed"
