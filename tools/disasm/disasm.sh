#!/usr/bin/env bash
# Disassemble a function from an aarch64 guest binary.
# Usage: bash tools/disasm/disasm.sh <file> [symbol-or-address]
set -euo pipefail

FILE="${1:?usage: disasm.sh <file> [symbol]}"
SYMBOL="${2:-}"
TOOL=""
for candidate in llvm-objdump aarch64-linux-gnu-objdump objdump; do
    if command -v "$candidate" >/dev/null 2>&1; then TOOL="$candidate"; break; fi
done
if [[ -z "$TOOL" ]]; then
    echo "no objdump found" >&2
    exit 1
fi
if [[ -n "$SYMBOL" ]]; then
    "$TOOL" -d --disassemble="$SYMBOL" "$FILE"
else
    "$TOOL" -d "$FILE"
fi
