#!/usr/bin/env bash
# Unit tests, host smoke test, then Android device check if a device exists.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

zig build test

# Host build only checks tracer logic on this machine.
if [[ "$(uname -s)" == "Linux" ]]; then
    bash scripts/build/build.sh host Debug
    bash test/integration/run.sh
else
    echo "skip: host integration test needs Linux" >&2
fi

# Android check. Skips when adb or a device is not available.
bash test/e2e/run.sh
