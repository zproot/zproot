# Architecture

```
zproot (tracer)                      guest process
  fork + PTRACE_TRACEME   -------->   execve(program)
  wait4, PTRACE_SYSCALL
  on syscall entry:
    regs.get -> syscall number
    syscall/numbers.zig: isPath, isExec
    path/prefix.zig: shouldPrefix, build
    memory/read.zig: read guest path string
    memory/write.zig: write new string below sp
    regs.setArg: replace path register
    exec/interp.zig: patch binary PT_INTERP, add ZPROOT_REAL_INTERP
  child runs syscall with host path
  on exit: wait4, repeat until WIFEXITED
```

## Modules

| File | Role |
|------|------|
| `src/main.zig` | Arg parsing, trace loop, envp rewrite |
| `src/trace/ptrace.zig` | ptrace request constants and syscall wrapper |
| `src/regs/regs.zig` | Register read/write for x86_64 and aarch64 |
| `src/syscall/numbers.zig` | Path-related syscall table |
| `src/path/prefix.zig` | Rootfs prefix and passthrough rules |
| `src/seccomp/sigsys.zig` | SIGSYS handler |
| `src/loader/main.zig` | `PT_INTERP` loader (static, no libc) |
| `src/exec/interp.zig` | Locate, copy and patch dynamic binaries |

## Passthrough roots

`/proc`, `/sys`, `/dev`, `/system`, `/apex`, `/vendor` and `/linkerconfig`
keep host paths. All other absolute paths get the rootfs prefix.
