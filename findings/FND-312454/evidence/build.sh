#!/bin/bash
# usage: bash build.sh   (expects ./msp430-gcc-9.3.1.11_linux64 and ./libsecp521r1 at 5576d1da beside this script's parent)
# Toolchain: TI msp430-gcc-9.3.1.11_linux64.tar.bz2 from dr-download.ti.com, sha256 b60851b61565e3ddd2193298a3fac5120c2402597174106cc5f8482b9e9986e6
T=./msp430-gcc-9.3.1.11_linux64/bin; S=./libsecp521r1
python3 -c "print('static unsigned char KEY[128]={' + ','.join(['0xa5']*128) + '};')" > key.h
for mcu in msp430f5529 msp430fr5994; do for O in O2 Os; do
  $T/msp430-elf-gcc -mmcu=$mcu -mlarge -$O -std=gnu89 -ffreestanding -ffunction-sections -fdata-sections -I$S -I$S/src -I$S/p521/src -w -c harness.c -o h-$mcu-$O.o
  $T/msp430-elf-gcc -mmcu=$mcu -mlarge -$O -c start.S -o start-$mcu.o
  $T/msp430-elf-gcc -mmcu=$mcu -mlarge -$O -std=gnu89 -ffreestanding -ffunction-sections -fdata-sections -I$S -I$S/src -I$S/p521/src -w -c $S/p521/src/precomputed_ecmult_gen.c -o pg-$mcu-$O.o
  $T/msp430-elf-gcc -mmcu=$mcu -mlarge -$O -std=gnu89 -ffreestanding -ffunction-sections -fdata-sections -I$S -I$S/src -I$S/p521/src -w -c $S/p521/src/precomputed_ecmult.c -o pe-$mcu-$O.o
  $T/msp430-elf-gcc -mmcu=$mcu -mlarge -$O -nostartfiles -Wl,--gc-sections -T link.ld -o h-$mcu-$O.elf start-$mcu.o h-$mcu-$O.o pg-$mcu-$O.o pe-$mcu-$O.o
  $T/msp430-elf-gcc -mmcu=$mcu -mlarge -$O -g -std=gnu89 -ffreestanding -ffunction-sections -fdata-sections -I$S -I$S/src -I$S/p521/src -w -S harness.c -o s-$mcu-$O.s
  $T/msp430-elf-objdump -d h-$mcu-$O.elf > h-$mcu-$O.dis
done; done
