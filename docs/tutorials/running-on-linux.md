# Running on Linux

Zig 0.16.0 can build native Linux binaries and cross-compile every supported
Android/musl ABI from any host.

## Build and test

```bash
zig build
zig build test
bash scripts/ci/check.sh           # all matrix targets
bash test/integration/run.sh       # real ptrace run against a synthetic rootfs
python3 test/fuzz/fuzz_paths.py
python3 test/snapshots/check.py
zig build path-bench && ./zig-out/bin/path_bench
```

## Try a guest rootfs

`test/helpers/mkrootfs.sh` builds a small static rootfs with busybox-style C
fixtures. To run a real distribution rootfs (for example an Alpine minirootfs):

```bash
mkdir -p /tmp/alpine-rootfs
tar -xzf alpine-minirootfs-*.tar.gz -C /tmp/alpine-rootfs
./zig-out/bin/zproot --rootfs /tmp/alpine-rootfs --stats /bin/sh
```

Static binaries run directly. For dynamically linked guests, pass a staged
executable loader built from this repo:

```bash
zig build -Dtarget=x86_64-linux-musl
./zig-out/bin/zproot --rootfs /tmp/alpine-rootfs \
  --loader /abs/path/to/zig-out/bin/zproot-loader /bin/sh
```

## Cross-compiling the four ABIs

```bash
for abi in android-aarch64 android-arm android-x86_64 android-x86; do
  zig build "build-$abi"
done
```

Artifacts land in `zig-out/<abi>/zproot` and `zig-out/<abi>/zproot-loader`.
Verify with `file` or `tools/binary-inspector/binary_inspector.py`.
