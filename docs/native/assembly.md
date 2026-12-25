# Native assembly and linker scripts

The `native/` directory holds freestanding entry points, raw syscall wrappers,
and a static linker script for people building `zproot` without `std.start`.

| File | Purpose |
|------|---------|
| `native/aarch64/start.S` | AArch64 `_start`, 16-byte stack alignment, `main` + `exit_group` |
| `native/aarch64/syscall.S` | AArch64 raw `svc #0` syscall wrappers |
| `native/arm/start.S` | ARM EABI `_start`, AAPCS alignment, `main` + `exit_group` |
| `native/x86_64/start.S` | x86_64 `_start`, System V alignment, `main` + `exit_group` |
| `native/asm/syscall-x86_64.S` | x86_64 syscall-N wrappers and `ptrace` |
| `native/arch/aarch64.zig` | AArch64 constants used by freestanding builds |
| `native/linker/zproot.ld` | Static ELF64 layout with RX/RW load segments |

The default `build.zig` uses the Zig compiler's own entry point. The assembly
and linker script are used for bare-metal experiments and for verifying ABI
calling conventions against `src/regs/regs.zig`.
