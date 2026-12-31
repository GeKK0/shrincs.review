#!/bin/sh
# L6 build: Ubuntu riscv64-unknown-elf-gcc 13.2.0, pinned libsecp521r1 5576d1da, rv32emc (openE902 e902m config), -O2, default INT64 (21x25) backend.
S=${S:-/home/claude/w/libsecp521r1/p521}; M=rv32emc_zicsr_zifencei
CF="--specs=picolibc.specs -march=$M -mabi=ilp32e -O2 -I$S/src -I$S/include -I$S/../src"
set -e
riscv64-unknown-elf-gcc -march=$M -mabi=ilp32e -c crt0.s -o crt0.o
riscv64-unknown-elf-gcc --specs=picolibc.specs -march=$M -mabi=ilp32e -O2 -fno-tree-loop-distribute-patterns -c mem.c -o mem.o
for f in em sm; do
  riscv64-unknown-elf-gcc $CF -c $f.c -o $f.o
  riscv64-unknown-elf-gcc -T linker.lcf -nostartfiles -nostdlib -march=$M -mabi=ilp32e crt0.o $f.o mem.o -lgcc -o $f.elf
done
