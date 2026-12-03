ENTRY(_start)

SECTIONS
{
    . = 0x60010000;

    .text :
    {
        *(.text.start)
        *(.text)
        *(.text.*)
    }

    .rodata :
    {
        *(.rodata*)
    }

    .data :
    {
        *(.data*)
    }

    .bss :
    {
        *(.bss*)
        *(COMMON)
    }
}