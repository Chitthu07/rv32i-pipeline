#!/bin/bash
# usage: ./build.sh <path-to-riscv-tests>   -> out/<test>.elf, .dump, _imem.hex, _dmem.hex
RT=${1:?path to riscv-tests}; ENV=$(cd "$(dirname "$0")" && pwd)
mkdir -p out; P=riscv64-unknown-elf
for src in "$RT"/isa/rv32ui/*.S; do
  t=$(basename "$src" .S)
  case $t in fence_i|ma_data) continue;; esac   # need Zifencei / misaligned traps
  $P-gcc -march=rv32i -mabi=ilp32 -static -nostdlib -nostartfiles \
     -I"$ENV" -I"$RT/isa/macros/scalar" -T"$ENV/link.ld" "$src" -o out/$t.elf || { echo "FAIL build $t"; continue; }
  $P-objdump -d out/$t.elf > out/$t.dump
  $P-objcopy -O verilog --verilog-data-width=4 -j .text out/$t.elf out/${t}_imem.hex
  $P-objcopy -O verilog --verilog-data-width=4 --adjust-vma=-0x2000 -j .data out/$t.elf out/${t}_dmem.hex
done
ls out/*.elf | wc -l
