# zproot $VERSION

Clean-room Zig reimplementation of a Linux userspace rootfs tracer.
Zig toolchain: 0.16.0. License: MIT.

## Supported artifacts

| Target | ELF | Notes |
|--------|-----|-------|
| aarch64-linux-android | ELF64 | arm64-v8a |
| arm-linux-android | ELF32 | armeabi-v7a |
| x86_64-linux-android | ELF64 | x86_64 |
| x86-linux-android | ELF32 | x86 |
| aarch64-linux-musl | ELF64 | static Linux |
| x86_64-linux-musl | ELF64 | static Linux |

## Verification

```bash
sha256sum -c SHA256SUMS
./zproot --rootfs <rootfs> --stats /bin/sh
```

## Changes

- <summarize from releases/changelog/>

## Clean-room statement

No source from proot, termux-proot, proot-distro, or oonid/pr was read or
copied. See `docs/clean-room/clean-room.md`.
