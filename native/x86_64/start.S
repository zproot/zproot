// x86_64 entry point for freestanding zproot builds.
// Linux passes argc at (%rsp), argv at 8(%rsp), envp after argv.
.section .text
.global _start
.type _start, @function

_start:
    xorl %ebp, %ebp          // clear frame pointer for unwinding
    andq $-16, %rsp          // System V ABI: 16-byte stack alignment
    movq %rsp, %rdi          // arg1 = initial stack (argc/argv/envp)
    call main

    movq %rax, %rdi          // exit code from main
    movq $60, %rax           // __NR_exit
    syscall
1:  hlt
    jmp 1b

.size _start, .-_start
