# Android compatibility

zproot targets all four Android ABIs:

| ABI | Zig target | Status |
|-----|------------|--------|
| `arm64-v8a` | `aarch64-linux-android` | supported, primary target |
| `armeabi-v7a` | `arm-linux-androideabi` | supported (32-bit ARM, EABI) |
| `x86_64` | `x86_64-linux-android` | supported |
| `x86` | `x86-linux-android` | supported (32-bit x86) |

The tracer handles ELF32 and ELF64 binaries for `PT_INTERP` patching, register
access for all four register layouts, and 32-bit `mmap2` in the loader.
Device verification exists for arm64; the other three ABIs compile in CI and
need device checks.

Android limits app processes in ways a tracer must handle:

| Restriction | Effect | zproot approach |
|-------------|--------|-----------------|
| W^X | Files in app-writable dirs cannot be executed | Stage `zproot-loader` in `nativeLibraryDir` (`src/sandbox/loader.zig`) |
| SELinux | Some path operations are denied | Rewrite paths to the app-private rootfs |
| Zygote seccomp | Some syscalls return `SIGSYS` | Catch `SIGSYS` and return `-ENOSYS` (`src/seccomp/sigsys.zig`) |

Planned but not implemented yet: fake root (`--change-id=0:0`) and
`CLONE_VM` / `CLONE_VFORK` flag stripping for Rust builds.

The helper `src/compat/android.zig` detects app-private paths and passthrough
roots at compile time through `builtin.abi == .android`.

## Scripts for Android

| Task | Command |
|------|---------|
| Build arm64 Android binaries | `bash scripts/build/build.sh` (default: `arm64-v8a`, `ReleaseSafe`) |
| Build one ABI | `bash scripts/build/build.sh armeabi-v7a` (or `x86_64`, `x86`) |
| Build all four ABIs into `dist/android/<abi>/` | `bash scripts/build/build.sh all` |
| Install on a connected device | `bash scripts/install/install.sh` (reads device ABI, builds it, uses `adb` and `run-as`) |
| Device end-to-end check | `bash test/e2e/run.sh alpine` (skips when no device is connected) |
| Unit tests | `zig build test` |

Host builds (`bash scripts/build/build.sh host`) are for tests and debugging
only. The shipped artifacts are the four Android ABI binaries, which the
`zproot-android` app packages in its APK.
