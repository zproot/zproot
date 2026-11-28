// aarch64 entry point for zproot tracer
// Minimal _start: set up stack, call main, exit
.section .text
.global _start
.type _start, %function

_start:
    // Align stack to 16 bytes (AAPCS64)
    mov sp, sp
    and sp, sp, #~15

    // Save argc/argv/envp from kernel
    // x0 = argc, x1 = argv, x2 = envp
    mov x19, x0      // argc
    mov x20, x1      // argv
    mov x21, x2      // envp

    // Call main(argc, argv, envp)
    bl main

    // Exit with return value in x0
    mov x8, #93      // sys_exit
    svc #0

.size _start, .-_start