# Troubleshooting

| Symptom | Cause | Fix |
|---------|-------|-----|
| `usage: zproot ...` | No program argument | Pass the guest program after the options |
| `rootfs path too long` or silent exit | Rootfs path is not absolute, has `..`, `//`, `.` or is over 512 bytes | Pass a clean absolute path |
| `execve: dynamic binary, no --loader` | Guest binary needs an interpreter | Add `--loader <path>` |
| `execve: patch failed` | Binary directory is read-only | Copy the binary to a writable rootfs path first |
| `SIGSYS failed` | `PTRACE_GETSIGINFO` or register access failed | Check that only this tracer traces the process |
| Guest exits with `127` | Program not found, or the first program argument is a guest path | Pass the host path of the program, for example `$ROOTFS/bin/sh`, because the tracer starts after the first `execve` |
| Loader exits with `126` | Stack not 16-byte aligned on entry | Do not call the loader manually |

For more detail, build with logs enabled and watch the `syscall nr=` and
`path=` lines.
