#!/usr/bin/env bash
# Reproduce the CI checks from .github/workflows/build.yml locally.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"

zig build test
zig fmt --check src build.zig
for abi in arm64-v8a armeabi-v7a x86_64 x86; do
    bash scripts/build/build.sh "$abi" ReleaseSafe
done
bash scripts/build/build.sh aarch64-linux-musl ReleaseSafe
bash scripts/build/build.sh host Debug
