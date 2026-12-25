#!/usr/bin/env bash
# Build a tiny guest rootfs from the examples/ C programs and run zproot on it.
# Usage: examples/rootfs/demo.sh [rootfs-dir]
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)"
DEST="${1:-$(mktemp -d)}"
CC="${CC:-cc}"

zig build || { printf 'zig build failed\n' >&2; exit 1; }
mkdir -p "$DEST/bin" "$DEST/etc" "$DEST/lib"

cat > "$DEST/etc/os-release" <<'EOF'
NAME="zproot demo"
ID=zproot-demo
VERSION_ID=0.1
EOF

"$CC" -O2 -static -o "$DEST/bin/hello" "$ROOT/examples/minimal/hello.c"
"$CC" -O2 -static -o "$DEST/bin/exec_echo" "$ROOT/examples/execve/exec_echo.c"
"$CC" -O2 -static -o "$DEST/bin/open_read" "$ROOT/examples/redirect/open_read.c"
"$CC" -O2 -static -o "$DEST/bin/sigsys_probe" "$ROOT/examples/seccomp/sigsys_probe.c"

"$ROOT/zig-out/bin/zproot" --rootfs "$DEST" /bin/hello
"$ROOT/zig-out/bin/zproot" --rootfs "$DEST" /bin/open_read /etc/os-release
"$ROOT/zig-out/bin/zproot" --rootfs "$DEST" /bin/exec_echo /bin/hello
"$ROOT/zig-out/bin/zproot" --rootfs "$DEST" /bin/sigsys_probe

printf 'demo rootfs: %s\n' "$DEST"
