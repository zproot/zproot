#!/usr/bin/env bash
# Regenerate dist/checksums/SHA256SUMS for all distribution artifacts.
set -euo pipefail
# shellcheck source=../../build/scripts/common.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../../build/scripts/common.sh"

cd "$ZPROOT_ROOT"
sums="dist/checksums/SHA256SUMS"
: > "$sums"

found=0
while IFS= read -r -d '' file; do
    rel="${file#"$ZPROOT_ROOT"/}"
    (cd "$ZPROOT_ROOT" && sha256sum "$rel") >> "$sums"
    found=$((found + 1))
done < <(find dist/tarballs dist/android dist/musl -type f ! -name 'README.md' ! -name '*.sh' -print0 2>/dev/null | sort -z)

if [ "$found" -eq 0 ]; then
    info "no built artifacts found; wrote empty $sums"
else
    info "wrote $found checksums to $sums"
fi
