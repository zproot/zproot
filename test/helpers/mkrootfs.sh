#!/usr/bin/env bash
# Create a minimal guest rootfs populated with compiled test fixtures.
# Usage: test/helpers/mkrootfs.sh <output-dir>
set -euo pipefail
# shellcheck source=common.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/common.sh"

[ "$#" -eq 1 ] || { printf 'usage: %s <output-dir>\n' "$0" >&2; exit 2; }
root="$1"
make_rootfs "$root"

for fixture in hello open_read sigsys_probe; do
    compile_fixture "$TEST_ROOT/fixtures/$fixture.c" "$root/bin/$fixture"
done

printf 'created minimal rootfs at %s\n' "$root"
