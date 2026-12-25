# Roadmap

## Done

- Clean-room Zig tracer with ptrace syscall loop and exit-status propagation
- Path normalization, passthrough roots, rootfs containment, fuzzing + snapshots
- SIGSYS seccomp handling
- ELF32/ELF64 PT_INTERP loader with `AT_BASE` fixup
- Four Linux/Android ABIs: aarch64, arm, x86_64, x86
- Matrix-driven build graph, CI, developer tools, integration fixtures

## Next

- Fake root (`--change-id=0:0`) for package managers such as `apt`/`dpkg`
- `CLONE_VM` / `CLONE_VFORK` flag stripping for Rust toolchains in the guest
- Additional path-bearing syscall coverage (`statx` relative dirfd resolution)
- Device verification of Alpine and Debian rootfs installation on Android
- Bundled CLI (`install`, `login`, `remove`) in `zproot-cli`

## Non-goals

- Full kernel emulation or container isolation
- GPL-derived code from upstream C projects
