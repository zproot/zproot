# ADR 0002: Four Linux ABIs from one codebase

- Status: accepted
- Date: 2026-12

## Context

Android devices ship four native ABIs across 64-bit and 32-bit ELF:
`aarch64`, `arm`, `x86_64`, and `x86`. The original tracer only handled 64-bit
`aarch64` and `x86_64` in `src/regs/regs.zig`, `src/exec/fork.zig`, and
`src/loader/main.zig`, causing `build-android-arm` and `build-android-x86` to
fail with compile-time errors.

## Decision

Use comptime ABI selection for:

- pointer-sized ptrace words (`@sizeOf(usize)` in `memory/read.zig`,
  `memory/write.zig`, and `rewriteEnvp`),
- explicit register structs for all four ABIs in `common/types.zig` and
  `regs/regs.zig`,
- a per-ABI syscall number table in `syscall/numbers.zig`,
- ELF32/ELF64 header parsing and `.mmap` vs `.mmap2` in `loader/main.zig`,
- per-ABI `_start` and `transferToInterpreter` assembly.

CI builds and tests all four ABIs from `build/ci/matrix.json`.

## Consequences

- One `zig build` graph and one source tree cover 32-bit and 64-bit Linux.
- 32-bit ELF32 dynamic guests are handled by the same PT_INTERP staging flow as
  ELF64 guests.
