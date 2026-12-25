# CLI reference

```
zproot [options] <program> [args...]
```

| Option | Description |
|--------|-------------|
| `--rootfs <absolute-path>` | Host directory mapped to guest `/`. Normalized; repeated slashes, `.`, and `..` are rejected. |
| `--loader <path>` | Host path to an executable `zproot-loader` used as `PT_INTERP` for dynamic guest binaries. |
| `--patched <path>` | Use a pre-patched guest executable instead of writing a `.zproot` sibling at execve. |
| `--verbose`, `-v` | Enable verbose syscall/path tracing. |
| `--stats` | Dump syscall/path/execve counters at exit. |

Without `--rootfs`, syscalls are traced but paths are not rewritten.

Examples (Linux):

```bash
zig build
./zig-out/bin/zproot /bin/true
./zig-out/bin/zproot --rootfs /tmp/alpine-rootfs --stats /bin/sh
./zig-out/bin/zproot --rootfs /tmp/alpine-rootfs --loader /data/app/.../lib/libzproot-loader.so /bin/sh
```

`src/cli/args.zig` parses options; unknown flags and missing values produce an
error and usage message.
