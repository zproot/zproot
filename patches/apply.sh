#!/usr/bin/env bash
# Apply ordered patch files from patches/custom (or another subdirectory).
# Usage: bash patches/apply.sh [--dry-run] [--reverse] [subdir]
set -euo pipefail
# shellcheck source=../build/scripts/common.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../build/scripts/common.sh"

cd "$ZPROOT_ROOT"
command -v patch >/dev/null 2>&1 || die "patch(1) is required"

mode=()
subdir="custom"
while [ "$#" -gt 0 ]; do
    case "$1" in
        --dry-run) mode+=(--dry-run) ;;
        --reverse) mode+=(--reverse) ;;
        -h|--help)
            info "usage: bash patches/apply.sh [--dry-run] [--reverse] [custom|upstream|archived]"
            exit 0
            ;;
        *) subdir="$1" ;;
    esac
    shift
done

patch_dir="$ZPROOT_ROOT/patches/$subdir"
[ -d "$patch_dir" ] || die "unknown patch directory: $subdir"

count=0
while IFS= read -r -d '' file; do
    info "applying $(basename "$file") from patches/$subdir"
    patch -p1 "${mode[@]}" < "$file"
    count=$((count + 1))
done < <(find "$patch_dir" -maxdepth 1 -type f -name '*.patch' -print0 | sort -z)

info "processed $count patch(es)"
