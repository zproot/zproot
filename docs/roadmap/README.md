# Roadmap

Done (see README status table): ptrace loop, argument reading, `openat`
rewriting, stack scratch paths, `openat2`/`statx`, `SIGSYS`, Android and
musl builds, APK path redirect, rootfs prefix, `PT_INTERP` loader.

Next:

1. Verify Alpine install and dynamic guest execution on a device or emulator.
2. Fake root (`--change-id=0:0`) for `dpkg` and `apt-get`.
3. `CLONE_VM` / `CLONE_VFORK` handling so `cargo build` runs in the guest.
4. Emulate seccomp-blocked syscalls instead of returning `-ENOSYS`.
5. Follow traced children (`PTRACE_O_TRACEFORK`, `TRACECLONE`, `TRACEVFORK`).
