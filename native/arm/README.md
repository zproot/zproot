# arm (32-bit)

No 32-bit ARM tracer is built today. `src/regs/regs.zig`, `src/exec/fork.zig`
and `src/loader/main.zig` select code with `builtin.cpu.arch` and fail at
compile time for `arm`.

When support is added, put the syscall wrappers in `native/arm/syscall.S` and
the table in `native/arch/arm.zig`. 32-bit Android may also lack
`PTRACE_GETREGSET` support for every register set, so verify that on a device
first.
