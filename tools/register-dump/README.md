# Register dump

Print the traced process registers in GDB.

1. Attach to the tracer or let the guest stop on a breakpoint:

```bash
gdb -q --args zig-out/bin/zproot --rootfs /path/rootfs /bin/sh
```

2. Load the helper:

```
(gdb) source tools/register-dump/regs.gdb
(gdb) zregs
```

`zregs` prints the syscall number, argument registers and `pc` / `sp` for
x86_64 or aarch64. It maps to the fields of `src/common/types.zig`:

| ABI | Syscall nr | Args | Stack |
|-----|------------|------|-------|
| aarch64 | `x8` | `x0`..`x5` | `sp`, `pc` |
| x86_64 | `orig_rax` | `rdi`, `rsi`, `rdx`, `r10`, `r8`, `r9` | `rsp`, `rip` |
