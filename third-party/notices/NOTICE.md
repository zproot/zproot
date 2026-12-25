# Third-party notices

zproot's tracer, loader, scripts, and tooling are written from scratch under the
MIT license (`third-party/licenses/MIT.txt`). No GPL code is incorporated.

## Build and test tooling (not linked into shipped binaries)

| Tool | Version | License | Use |
|------|---------|---------|-----|
| Zig toolchain | 0.16.0 | MIT / Apache-2.0 | Compiler, cross-target sysroots, `zig fmt` |
| Python 3 | 3.x | PSF License | Fuzzing, snapshots, developer tools |
| GNU coreutils / binutils | system | GPL | `sha256sum`, `readelf`, `file` in CI only |

## Clean-room boundary

Per `docs/clean-room/clean-room.md`, no source from proot, termux-proot,
proot-distro, or oonid/pr was consulted. Runtime Linux behavior is derived from
public kernel syscall tables and man pages; Android constraints from public
NDK/W^X documentation.

## Optional GUI/protocol modules

The modules under `third-party/zig-android`, `third-party/zig-wayland`, and
`third-party/zig-wlroots` are clean-room Zig interface definitions for public
ABI specifications, provided for a future app shell. They are not linked into
the `zproot` or `zproot-loader` executables.
