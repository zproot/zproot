# Quickstart (host Linux)

```bash
# 1. Get Zig 0.16.0 and check it
zig version

# 2. Build the tracer and loader
git clone https://github.com/zproot/zproot
cd zproot
zig build

# 3. Run a static program with a rootfs prefix (host path first)
mkdir -p /tmp/rootfs/bin
zig cc -static -o /tmp/rootfs/bin/hello examples/minimal/hello.c
./zig-out/bin/zproot --rootfs /tmp/rootfs /tmp/rootfs/bin/hello

# 4. Run the unit tests
zig build test
```

On Android, use the app in `zproot/zproot-android`. Device verification of a
full Alpine install is still pending.
