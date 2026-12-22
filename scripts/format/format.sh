#!/usr/bin/env bash
# Format Zig sources and list shell scripts.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

zig fmt src build.zig

while IFS= read -r -d '' f; do
    bash -n "$f"
done < <(find examples scripts test configs -type f \( -name '*.sh' -o -name 'pre-commit' \) -print0 2>/dev/null)
