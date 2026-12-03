.syntax unified
.arch armv7-a
.arm

.section .text.start, "ax"
.global _start
.type _start, %function

_start:
    mov r0, #7
    mov r1, #5

    bl add

.global halt
halt:
    b halt

.size _start, .-_start