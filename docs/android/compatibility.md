# Android compatibility

Android applies three restrictions that a Linux rootfs tracer must handle:

## W^X

Files in app-writable directories cannot be mapped executable. The
`zproot-loader` binary is staged in `nativeLibraryDir` and invoked as the
replaced `PT_INTERP` of dynamic guest executables. See
`docs/architecture/loader.md`. Where app packaging permits, `--patched` selects
a pre-patched guest executable so no runtime writes are needed.

## Zygote seccomp

App processes inherit a seccomp filter that blocks syscalls such as `fork`,
`ptrace`, `setuid`, and `clone` with `CLONE_NEW*` flags. `src/seccomp/sigsys.zig`
handles `SIGSYS` and emulates blocked calls where possible; the tracer's own
`doFork()` uses `clone(SIGCHLD)` on aarch64 and `fork` on the other ABIs.

## SELinux and paths

`/system`, `/apex`, `/vendor`, `/proc`, `/sys`, `/dev`, and `/linkerconfig` are
passthrough roots in `src/path/prefix.zig` so the Android dynamic linker and
Bionic libraries remain visible. App-private paths under `/data/data/` and
`/data/user/` are detected by `src/compat/android.zig`.

## Supported Android ABIs

| Gradle ABI | Zig target | ELF class |
|------------|------------|-----------|
| arm64-v8a | aarch64-linux-android | ELF64 |
| armeabi-v7a | arm-linux-android | ELF32 |
| x86_64 | x86_64-linux-android | ELF64 |
| x86 | x86-linux-android | ELF32 |
