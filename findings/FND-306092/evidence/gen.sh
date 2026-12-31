#!/bin/bash
# usage: gen.sh <toolchain-dir-tag> <chip>   e.g. t13 esp32
T=$1; C=${2:-esp32}; G=/work/esp/dl/$T/xtensa-esp-elf/bin/xtensa-$C-elf-gcc
D=$(cat /work/vein3/DEFS); I=$(cat /work/vein3/INC); S=/work/vein2/src
O=/work/esp/out/$T-$C; mkdir -p $O; cd $O
$G --version | head -1 > version.txt
for o in O1 O2 O3 Os; do
 $G -$o -mlongcalls -std=gnu89 -g -ffreestanding -I/work/vein3/stub $I $D -w -S $S/p521/src/secp521r1.c -o $C-$o.s || echo FAIL $o
 echo "== $o muluh=$(grep -c muluh $C-$o.s) mulsh=$(grep -c mulsh $C-$o.s) call_muldi3=$(grep -c __muldi3 $C-$o.s)"
 python3 -I /work/vein3/tools/brmap.py $C-$o.s 'b[a-z.0-9]+' '^p521_(fe_(mul|sqr)_inner|modinv32(_update_de_30)?|mul_acc|mul64|u64_.*|scalar_(half|add|negate|cond_negate|set_b66_wide|mul).*|sc_.*|sha512_transform)$' | cut -c1-600
done
