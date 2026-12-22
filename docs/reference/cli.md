# CLI reference

```
zproot [--rootfs <path>] [--loader <path>] <program> [args...]
```

| Option | Required | Description |
|--------|----------|-------------|
| `--rootfs <path>` | no | Absolute path of the guest root. Must start with `/`. Must not contain `.`, `..`, `//` or a NUL byte. Maximum 512 bytes. |
| `--loader <path>` | no | Host path of `zproot-loader`. Needed to run dynamically linked guest programs. |
| `<program>` | yes | Program to run. A name without `/` is searched in `/system/bin`, `/system/xbin`, `/usr/bin`, `/bin`. |

## Examples

```bash
# Run a static binary inside a rootfs
zproot --rootfs /data/data/com.zproot/files/rootfs /bin/sh

# Run a dynamic binary through the loader
zproot --rootfs /data/data/com.zproot/files/rootfs \
       --loader /data/app/.../lib/arm64/libzproot-loader.so \
       /bin/sh
```

## Limits

| Item | Limit |
|------|-------|
| Rootfs path | 512 bytes |
| Read path buffer | 4096 bytes |
| `ZPROOT_REAL_INTERP` value | 1024 bytes |
| Environment entries scanned | 256 |
