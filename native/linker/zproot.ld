/* Minimal static ELF64 linker script for freestanding zproot builds.
 * Keeps load segments page-aligned with W^X separation so the resulting
 * binary is suitable for staging in an Android nativeLibraryDir. */
ENTRY(_start)

PHDRS {
    text PT_LOAD FLAGS(5);   /* PF_R | PF_X */
    data PT_LOAD FLAGS(6);   /* PF_R | PF_W */
}

SECTIONS {
    . = 0x400000;
    .text : {
        *(.text.startup)
        *(.text .text.*)
        *(.rodata .rodata.*)
    } :text

    . = ALIGN(0x1000);
    .data : {
        *(.data .data.*)
        *(.got .got.*)
    } :data

    .bss (NOLOAD) : {
        *(.bss .bss.*)
        *(COMMON)
    } :data

    /DISCARD/ : {
        *(.comment)
        *(.note.*)
    }
}
