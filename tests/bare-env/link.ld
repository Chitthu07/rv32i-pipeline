OUTPUT_ARCH("riscv")
ENTRY(_start)
SECTIONS
{
  . = 0x00000000;                 /* instruction memory starts here */
  .text : { *(.text.init) *(.text) }
  . = 0x00002000;                 /* data memory base: match your core */
  .data : { *(.data) *(.sdata) }
  .bss  : { *(.bss) *(.sbss) }
}
