.syntax unified
.cpu cortex-a9
.arm

.section .text
.balign 32

.global _start
.type _start, %function

_start:
    @ start function
    
    @ exception vector table
    @ 0x00 - Reset
    @ 0x04 - Undefined Instruction
    @ 0x08 - Supervisor Call
    @ 0x0C - Prefetch Abort
    @ 0x10 - Data Abort
    @ 0x14 - Not used
    @ 0x18 - IRQ interrupt
    @ 0x1C - FIQ interrupt
    b _reset
    b _undefined_instruction
    b _supervisor_call
    b _prefetch_abort
    b _data_abort
    nop
    b _irq
    b _fiq

    @ no reachable
    b .

_reset:
    b .

_undefined_instruction:
    b .

_supervisor_call:
    b .

_prefetch_abort:
    b .

_data_abort:
    b .

_irq:
    b .

_fiq:
    b .

.size _start, . - _start