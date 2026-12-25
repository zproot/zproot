# Tracer architecture

`zproot` is a single-process `ptrace(2)` supervisor. It forks, the child calls
`PTRACE_TRACEME` and `execvp` for the requested program, and the parent loops on
`PTRACE_SYSCALL` + `wait4`.

## Syscall entry/exit loop

`src/main.zig` tracks an `entering` flag toggled on every stop:

- On entry, `regs.get(pid)` reads the ABI-specific register snapshot.
- `syscalls.isPath(nr)` decides whether the syscall carries a guest path.
- `memory_read.cstring` reads the path via `process_vm_readv` with a
  `PTRACE_PEEKDATA` word-at-a-time fallback.
- `path.shouldPrefix(p)` excludes relative paths, literal host-rootfs paths,
  and passthrough roots (`/proc`, `/sys`, `/dev`, `/system`, `/apex`, `/vendor`,
  `/linkerconfig`).
- `path.build` normalizes the guest path and clamps `..` at the rootfs root.
- The new string is written into a scratch region below the child stack pointer
  and the argument register is updated with `regs.setArg`.

On `SIGSYS` (seccomp trap), `src/seccomp/sigsys.zig` reads `siginfo_t`,
verifies `SYS_SECCOMP` (`si_code == 1`), and advances the program counter past
the trap instruction while setting the return register to `-ENOSYS`.

## Exit status propagation

The parent exits with the child's exit status (`WEXITSTATUS`) or `128 + signal`
when the child dies from a signal. Integration tests rely on this to verify
guest exit codes.

## Statistics

`src/tracing/stats.zig` counts syscalls, rewritten paths, execve calls,
PT_INTERP patches, and envp rewrites. Pass `--stats` to dump the counters on exit.
