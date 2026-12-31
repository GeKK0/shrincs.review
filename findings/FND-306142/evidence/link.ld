ENTRY(_start)
SECTIONS { .bss 0x2000 : { *(.bss*) *(COMMON) *(.data*) *(.lower.data*) *(.either.data*) } . = 0x10000; .text : { *(.text*) *(.lower.text*) *(.upper.text*) *(.rodata*) *(.upper.rodata*) *(.const*) } /DISCARD/ : { *(.comment) *(.debug*) *(.MSP430.attributes) *(.eh_frame*) } }
