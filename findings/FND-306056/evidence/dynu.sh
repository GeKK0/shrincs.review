#!/bin/bash
# official esp32 GCC, call0, muluh/mulsh expanded (fix.py) for qemu-xtensa user mode. usage: dynu.sh <tag> <O>
T=$1; O=$2; B=/work/esp/dl/$T/xtensa-esp-elf/bin; G=$B/xtensa-esp32-elf-gcc
D=$(cat /work/vein3/DEFS); I=$(cat /work/vein3/INC); S=/work/vein2/src; cd /work/esp/dynu
F="-$O -mabi=call0 -mlongcalls -std=gnu89 -ffreestanding -I/work/vein3/stub -w -fno-stack-protector -g"
$G $F $I $D -S h.c -o h-$T-$O.s && python3 -I /work/esp/scripts/fix.py h-$T-$O.s h2-$T-$O.s
$G $F -c h2-$T-$O.s -o h2-$T-$O.o; $G $F -c start.S -o start-$T.o
for f in precomputed_ecmult precomputed_ecmult_gen; do [ -f $f-$T.o ] || $G $F $I $D -c $S/p521/src/$f.c -o $f-$T.o; done
$B/xtensa-esp32-elf-ld --gc-sections -e _start -Ttext 0x400000 -o h-$T-$O.elf h2-$T-$O.o start-$T.o precomputed_ecmult-$T.o precomputed_ecmult_gen-$T.o /work/esp/dynu/helpers.o
python3 -I /work/vein3/tools/brmap.py h-$T-$O.s 'bltu' '^p521_(fe_(mul|sqr)_inner|modinv32.*|mul_acc|mul64|u64_.*|scalar_(half|add|negate|mul).*|sc_.*|sha512_transform)$' | cut -c1-160
