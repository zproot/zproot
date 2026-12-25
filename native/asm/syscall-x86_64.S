// x86_64 raw syscall wrappers for freestanding zproot builds.
// Arguments: %rdi = syscall number, %rsi..%r9 = up to 5 syscall arguments.
// 6th syscall argument is passed on the stack by the caller.
.section .text

.macro SYSCALL_N N
.global syscall\N
.type syscall\N, @function
syscall\N:
    movq %rdi, %rax
    .if \N >= 1
    movq %rsi, %rdi
    .endif
    .if \N >= 2
    movq %rdx, %rsi
    .endif
    .if \N >= 3
    movq %rcx, %rdx
    .endif
    .if \N >= 4
    movq %r8, %r10
    .endif
    .if \N >= 5
    movq %r9, %r8
    .endif
    syscall
    ret
.size syscall\N, .-syscall\N
.endm

SYSCALL_N 0
SYSCALL_N 1
SYSCALL_N 2
SYSCALL_N 3
SYSCALL_N 4
SYSCALL_N 5

// ptrace(request, pid, addr, data)
.global ptrace
.type ptrace, @function
ptrace:
    movq $101, %rax          // __NR_ptrace
    syscall
    ret
.size ptrace, .-ptrace
