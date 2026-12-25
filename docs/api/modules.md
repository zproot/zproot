# Core module API

Modules are imported as plain Zig files from `src/` and as named modules from
`build.zig` for tests and developer tools.

| Module | Responsibility |
|--------|----------------|
| `src/main.zig` | CLI entry, fork, ptrace syscall loop, exit status |
| `src/cli/args.zig` | `parse([]const []const u8) !Options` |
| `src/common/status.zig` | `WIFEXITED`, `WEXITSTATUS`, `WIFSTOPPED`, `WSTOPSIG`, `WIFSIGNALED`, `WTERMSIG` |
| `src/common/types.zig` | `pid_t`, `iovec`, ABI ptrace register layouts |
| `src/regs/regs.zig` | `Regs`, `get(pid)`, `setArg(pid, i, value)` |
| `src/memory/read.zig` | `cstring(pid, addr, buf)`, `word(pid, addr)` |
| `src/memory/write.zig` | `cstring(pid, addr, str)`, `word(pid, addr, data)` |
| `src/path/prefix.zig` | `setRootfs`, `rootfs`, `shouldPrefix`, `build` |
| `src/syscall/numbers.zig` | `NUMBERS`, `isPath`, `pathArgIndex`, `envpArgIndex`, `isExec` |
| `src/exec/fork.zig` | `doFork()` |
| `src/exec/execve.zig` | `execvpZ(name, argv)` |
| `src/exec/interp.zig` | `locate`, `patch`, `readInterp` |
| `src/loader/main.zig` | standalone PT_INTERP loader (`_start`, `loaderMain`) |
| `src/seccomp/sigsys.zig` | `handle(pid)` for SIGSYS emulation |
| `src/tracing/stats.zig` | counters and `dump()` |
| `src/diagnostics/log.zig` | `setVerbose`, `trace`, `warn`, `err` |
| `src/compat/android.zig` | Android path classification |
| `src/sandbox/loader.zig` | `exists`, `isExecutable`, `size` |
| `src/rootfs/osrelease.zig` | `/etc/os-release` reader |

## Build graph helpers

`build/zig/flags.zig` creates freestanding PIC/PIE modules and host modules
with explicit imports; `build/targets/targets.zig` parses and validates
`build/ci/matrix.json`.
