#!/usr/bin/env bash
# Run all unit and integration tests.
set -euo pipefail
# shellcheck source=../../build/scripts/common.sh
source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/../../build/scripts/common.sh"

cd "$ZPROOT_ROOT"
require_zig
require_zig_version

run "$ZIG" build test
run bash test/integration/run.sh

if command -v python3 >/dev/null 2>&1; then
    run python3 test/fuzz/fuzz_paths.py
fi
