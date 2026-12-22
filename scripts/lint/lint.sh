#!/usr/bin/env bash
# Format check, shell syntax check and unit tests.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

zig fmt --check src build.zig

status=0
while IFS= read -r -d '' f; do
    if ! bash -n "$f"; then
        echo "syntax error: $f" >&2
        status=1
    fi
done < <(find examples scripts test configs -type f \( -name '*.sh' -o -name 'pre-commit' \) -print0 2>/dev/null)

zig build test
exit "$status"
