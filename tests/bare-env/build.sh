#!/bin/bash
# usage: ./bare-env/build.sh <path-to-riscv-tests>   (run from tests/)
#   builds rv32ui tests + tests/directed/*.S  ->  out/<name>.elf .dump _imem.hex _dmem.hex
#   directed tests get a "dir_" prefix so pytest -k can pick them out
RT=${1:?path to riscv-tests}
ENV=$(cd "$(dirname "$0")" && pwd)          # tests/bare-env
DIRECTED="$ENV/../directed"                  # tests/directed
P=riscv64-unknown-elf
mkdir -p out
ok=0; bad=0

build_one() {   # $1 = source .S, $2 = output name
  local src=$1 t=$2
  if ! $P-gcc -march=rv32i -mabi=ilp32 -static -nostdlib -nostartfiles \
       -I"$ENV" -I"$RT/isa/macros/scalar" -T"$ENV/link.ld" "$src" -o out/$t.elf; then
    echo "FAIL build $t"; bad=$((bad+1)); return
  fi
  $P-objdump -d out/$t.elf > out/$t.dump
  $P-objcopy -O verilog --verilog-data-width=4 -j .text out/$t.elf out/${t}_imem.hex
  $P-objcopy -O verilog --verilog-data-width=4 --adjust-vma=-0x2000 -j .data out/$t.elf out/${t}_dmem.hex
  # a test with no .data gives an empty file; give $readmemh one zero word instead
  [ -s out/${t}_dmem.hex ] || printf '@00000000\n00000000\n' > out/${t}_dmem.hex
  ok=$((ok+1))
}

for src in "$RT"/isa/rv32ui/*.S; do
  t=$(basename "$src" .S)
  case $t in fence_i|ma_data) continue;; esac   # need Zifencei / misaligned traps
  build_one "$src" "$t"
done

shopt -s nullglob                                 # no directed tests yet -> skip quietly
for src in "$DIRECTED"/*.S; do
  build_one "$src" "dir_$(basename "$src" .S)"
done

echo "built $ok, failed $bad"