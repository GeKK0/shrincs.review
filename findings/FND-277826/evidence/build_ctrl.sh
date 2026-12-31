#!/bin/bash
set -euo pipefail
cd /w/medir
C=/w/hazard3/test/sim/common
M=rv32imcb
riscv64-unknown-elf-gcc -march=$M -mabi=ilp32 -Wa,-march=rv32imcb_zicsr_zifencei -O2 -Wl,--no-warn-rwx-segments $C/init.S ctrl.c -T $C/memmap.ld -I$C -o ctrl.elf
riscv64-unknown-elf-objcopy -O binary ctrl.elf ctrl.bin
riscv64-unknown-elf-objdump -d ctrl.elf > ctrl.dis
grep -cE "\smulh\s" ctrl.dis || true
