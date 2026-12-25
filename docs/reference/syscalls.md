# Syscall tables by ABI

`src/syscall/numbers.zig` defines the path-bearing syscall numbers for the four
supported Linux ABIs. Registers come from `src/regs/regs.zig`; syscall entry
stops report the number in the ABI's standard register.

| Syscall | x86_64 | aarch64 | arm (EABI) | x86 (i386) |
|---------|--------|---------|------------|------------|
| openat | 257 | 56 | 322 | 295 |
| openat2 | 437 | 437 | 437 | 437 |
| statx | 332 | 291 | 397 | 383 |
| newfstatat / fstatat64 | 262 | 79 | 327 | 300 |
| readlinkat | 267 | 78 | 332 | 305 |
| faccessat | 269 | 48 | 334 | 307 |
| execve | 59 | 221 | 11 | 11 |
| execveat | 322 | 281 | 387 | 358 |

Path argument index is 0 for `execve` and 1 for the `*at` syscalls. The envp
argument index is 2 for `execve` and 3 for `execveat`.

## Register ABI

| ABI | Syscall nr | arg0..arg5 | sp | Trap skip |
|-----|------------|------------|----|-----------|
| x86_64 | `orig_rax` | rdi, rsi, rdx, r10, r8, r9 | rsp | `rip += 2` |
| aarch64 | `x8` | x0..x5 | sp | `pc += 4` |
| arm | `r7` | r0..r5 | r13 | `r15 += 4` |
| x86 | `orig_eax` | ebx, ecx, edx, esi, edi, ebp | esp | `eip += 2` |

Regenerate constants from kernel tables with
`python3 tools/syscall-table-gen/syscall_table_gen.py <syscall_64.tbl|unistd.h>`.
