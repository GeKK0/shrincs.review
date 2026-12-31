#!/bin/bash
set -euo pipefail
cd /w/medir
C=/w/hazard3/test/sim/common
L=/w/libsecp521r1/p521
riscv64-unknown-elf-gcc -march=rv32imcb -mabi=ilp32 -Wa,-march=rv32imcb_zicsr_zifencei -O2 -Wl,--no-warn-rwx-segments \
  -DUSE_FORCE_WIDEMUL_INT64 -I$L/include -I$L/src -I$L/../src -I$C \
  $C/init.S inv_emenda1.c -T $C/memmap.ld -o inv_emenda1.elf
riscv64-unknown-elf-objcopy -O binary inv_emenda1.elf inv_emenda1.bin
riscv64-unknown-elf-objdump -d inv_emenda1.elf > inv_emenda1.dis
echo "mulh: $(grep -cE '\smulh\s' inv_emenda1.dis)  mulhu: $(grep -cE '\smulhu\s' inv_emenda1.dis)  mulhsu: $(grep -cE '\smulhsu\s' inv_emenda1.dis)"
riscv64-unknown-elf-size inv_emenda1.elf
