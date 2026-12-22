# x86_64

The host build runs on x86_64 Linux. Register access uses
`PTRACE_GETREGS` / `PTRACE_SETREGS` with `user_regs_struct` from
`src/common/types.zig`. Fork uses the raw `fork` syscall (57).

Assembly wrappers are not needed on x86_64 because `std.os.linux` provides
the syscall interface. The loader transfers control with inline `asm` in
`src/loader/main.zig`.
