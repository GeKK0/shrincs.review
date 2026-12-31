# usage: build.sh O2 keyhex
cd /work/vein3/msp; B=/work/vein3/b; X="$B/o-msp430-elf/gcc/xgcc -B$B/o-msp430-elf/gcc/ -B$B/i-msp430-elf/bin/msp430-elf-"; export PATH=$B/i-msp430-elf/bin:$PATH
D=$(cat ../DEFS); I=$(cat ../INC); S=/work/vein2/src; O=$1
M="-mcpu=msp430x -mlarge -mhwmult=f5series"; LG=$($X $M -print-libgcc-file-name)
[ -f key.h ] || echo 'static unsigned char KEY[128]={0};' > key.h
F="$M -$O -std=gnu89 -ffreestanding -ffunction-sections -fdata-sections -isystem $B/o-msp430-elf/gcc/include -I../stub -w"
$X $F $I $D -S h.c -o h-$O.s && msp430-elf-as -mcpu=msp430x -ml -o h-$O.o h-$O.s && msp430-elf-as -mcpu=msp430x -ml -o start.o start.S && msp430-elf-ld --gc-sections -T link.ld -o h-$O.elf start.o h-$O.o $LG
