# Supported targets

| Target | ABI | Use |
|--------|-----|-----|
| `x86_64-linux-gnu` | host | Host build and unit tests |
| `aarch64-linux-gnu` | host | Host build on 64-bit ARM Linux |
| `aarch64-linux-android` | `arm64-v8a` | Android app (primary target, `targetSdk` 35) |
| `arm-linux-androideabi` | `armeabi-v7a` | 32-bit Android ARM |
| `x86_64-linux-android` | `x86_64` | Android x86_64 emulator and devices |
| `x86-linux-android` | `x86` | 32-bit Android x86 |
| `aarch64-linux-musl` | static | Static Linux guest |

Register layouts, syscall numbers, fork and the `PT_INTERP` loader cover all
four Android ABIs. Other architectures stop at compile time with an explicit
error.
