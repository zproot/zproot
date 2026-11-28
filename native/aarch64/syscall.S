// aarch64 syscall wrappers for zproot tracer
// Provides raw syscall interface without libc

.section .text

// long syscall0(long n)
// x0 = syscall number
// returns: x0 = result
.global syscall0
.type syscall0, %function
syscall0:
    mov x8, x0
    svc #0
    ret
.size syscall0, .-syscall0

// long syscall1(long n, long a1)
// x0 = syscall number, x1 = arg1
.global syscall1
.type syscall1, %function
syscall1:
    mov x8, x0
    svc #0
    ret
.size syscall1, .-syscall1

// long syscall2(long n, long a1, long a2)
// x0 = syscall number, x1 = arg1, x2 = arg2
.global syscall2
.type syscall2, %function
syscall2:
    mov x8, x0
    svc #0
    ret
.size syscall2, .-syscall2

// long syscall3(long n, long a1, long a2, long a3)
// x0 = syscall number, x1 = arg1, x2 = arg2, x3 = arg3
.global syscall3
.type syscall3, %function
syscall3:
    mov x8, x0
    svc #0
    ret
.size syscall3, .-syscall3

// long syscall4(long n, long a1, long a2, long a3, long a4)
// x0 = syscall number, x1 = arg1, x2 = arg2, x3 = arg3, x4 = arg4
.global syscall4
.type syscall4, %function
syscall4:
    mov x8, x0
    svc #0
    ret
.size syscall4, .-syscall4

// long syscall5(long n, long a1, long a2, long a3, long a4, long a5)
// x0 = syscall number, x1 = arg1, x2 = arg2, x3 = arg3, x4 = arg4, x5 = arg5
.global syscall5
.type syscall5, %function
syscall5:
    mov x8, x0
    svc #0
    ret
.size syscall5, .-syscall5

// long syscall6(long n, long a1, long a2, long a3, long a4, long a5, long a6)
// x0 = syscall number, x1 = arg1, x2 = arg2, x3 = arg3, x4 = arg4, x5 = arg5, x6 = arg6
.global syscall6
.type syscall6, %function
syscall6:
    mov x8, x0
    mov x6, x6  // x6 already in x6
    svc #0
    ret
.size syscall6, .-syscall6

// ptrace wrapper: long ptrace(request, pid, addr, data)
.global ptrace
.type ptrace, %function
ptrace:
    mov x8, #101   // __NR_ptrace
    svc #0
    ret
.size ptrace, .-ptrace

// waitpid wrapper: pid_t waitpid(pid_t pid, int *wstatus, int options)
.global waitpid
.type waitpid, %function
waitpid:
    mov x8, #61    // __NR_wait4 (waitpid is wait4 with rusage=0)
    mov x3, xzr    // rusage = NULL
    svc #0
    ret
.size waitpid, .-waitpid

// kill wrapper: int kill(pid_t pid, int sig)
.global kill
.type kill, %function
kill:
    mov x8, #62    // __NR_kill
    svc #0
    ret
.size kill, .-kill

// sigaction wrapper
.global sigaction
.type sigaction, %function
sigaction:
    mov x8, #134   // __NR_rt_sigaction
    svc #0
    ret
.size sigaction, .-sigaction

// sigprocmask wrapper
.global sigprocmask
.type sigprocmask, %function
sigprocmask:
    mov x8, #135   // __NR_rt_sigprocmask
    svc #0
    ret
.size sigprocmask, .-sigprocmask

// sigreturn wrapper
.global sigreturn
.type sigreturn, %function
sigreturn:
    mov x8, #139   // __NR_rt_sigreturn
    svc #0
    ret
.size sigreturn, .-sigreturn