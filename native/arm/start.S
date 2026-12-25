// arm EABI entry point for freestanding zproot builds.
// Linux passes argc, argv, envp on the stack at entry.
.section .text
.global _start
.type _start, %function

_start:
    mov r0, sp
    bic r0, r0, #15          // 8-byte AAPCS alignment (also 16-byte safe)
    bl main

    mov r0, r0               // exit code from main
    mov r7, #1               // __NR_exit (ARM EABI)
    svc #0
1:  b 1b

.size _start, .-_start
