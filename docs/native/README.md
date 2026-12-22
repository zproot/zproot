# Native assembly

| Path | Purpose |
|------|---------|
| `native/aarch64/start.S` | Minimal `_start` for an aarch64 tracer build |
| `native/aarch64/syscall.S` | Raw syscall wrappers without libc |
| `native/arch/aarch64.zig` | Syscall, register, ptrace and signal tables |

`build.zig` does not compile the `.S` files today. The tracer uses
`std.os.linux` and `asm` blocks in `src/loader/main.zig` instead. Keep the
tables in `native/arch/aarch64.zig` in sync with the Linux uapi headers when
you add a syscall.
