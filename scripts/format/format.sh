#!/usr/bin/env bash
# Format (or verify formatting of) all Zig sources.
# Usage: scripts/format/format.sh [--check]
set -euo pipefail
# shellcheck source=../../build/scripts/common.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../../build/scripts/common.sh"

cd "$ZPROOT_ROOT"
require_zig

check=0
[ "${1:-}" = "--check" ] && check=1

files=()
while IFS= read -r -d '' f; do
    files+=("$f")
done < <(find src build test examples tools -name '*.zig' -type f -print0 2>/dev/null | sort -z)

[ "${#files[@]}" -gt 0 ] || die "no Zig sources found"

if [ "$check" -eq 1 ]; then
    run "$ZIG" fmt --check "${files[@]}"
else
    run "$ZIG" fmt "${files[@]}"
fi
