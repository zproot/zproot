# Troubleshooting

## `error: no step named 'build-...'`

`build.zig` generates cross-target steps from `build/ci/matrix.json`. List
available steps with `zig build --help`, or build directly with
`zig build -Dtarget=<triple>`.

## `loader not executable`

`--loader` must point to a file with execute permission for the current user.
On Android, stage `zproot-loader` in `nativeLibraryDir` to satisfy W^X.

## Guest prints `No such file or directory` for dynamic binaries

The guest's `PT_INTERP` path does not exist inside the rootfs or the staged
loader was not supplied. Pass `--loader <path>` (or `--patched <path>` with a
pre-patched executable) and check the `execve: patched ...` log line.

## `SIGSYS` warnings

Android's Zygote seccomp filter blocks some syscalls. `src/seccomp/sigsys.zig`
emulates `-ENOSYS` for blocked calls; noisy warnings can be reduced by omitting
`--verbose`. If a required syscall fails, capture `--verbose --stats` output and
include the syscall number in a bug report.

## Integration tests report `<read failed>` or wrong paths

`process_vm_readv` may be blocked by a restrictive seccomp policy; the fallback
uses `PTRACE_PEEKDATA` word reads sized to the target ABI's pointer width.
Verify the target ABI matches the built `zproot` binary.

## Wrong checksums after rebuilding

Regenerate `dist/checksums/SHA256SUMS` with
`bash dist/checksums/generate.sh` after building distribution artifacts.
