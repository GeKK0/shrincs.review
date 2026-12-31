#!/bin/bash
# m68k-linux-gnu-gcc and p521_fe_normalizes_to_zero. Usage: m68k.sh <pinned tree> <output file>
# 1. code: the probe compiled at -O1, -O2, -O3, -Os for 9x58 (-DUSE_FORCE_WIDEMUL_INT128_STRUCT) and 21x25 (default),
#    the probe's conditional branches listed with the instructions around them;
# 2. run: the -O2 builds linked statically and run under qemu-m68k with one instruction per translation block and
#    the exec trace limited to the probe's address range, so each trace line is one executed instruction of the
#    probe; one run per input class (m68k_probe.c), the instruction count printed with the verdict.
PIN=$1; OUT=$2; R=/work/repro; T=/tmp/m68k-$$; mkdir -p $T
CC=m68k-linux-gnu-gcc; Q=qemu-m68k-static
INC="-I$PIN/p521/src -I$PIN/src"
{
echo "# $($CC --version | head -1); $($Q --version | head -1)"
echo "# tree: $PIN (p521/src/field_9x58_impl.h blob $(git hash-object $PIN/p521/src/field_9x58_impl.h), field_21x25_impl.h $(git hash-object $PIN/p521/src/field_21x25_impl.h), field_impl.h $(git hash-object $PIN/p521/src/field_impl.h), field.h $(git hash-object $PIN/p521/src/field.h))"
echo "## 1. conditional branches in nz_probe (m68k: jCC / bCC / dbCC; jmp, jsr, bra, rts excluded)"
for be in 9x58 21x25; do B=""; [ $be = 9x58 ] && B="-DUSE_FORCE_WIDEMUL_INT128_STRUCT"
  for o in -O1 -O2 -O3 -Os; do
    $CC $o -w $B $INC -S -o $T/p.s $R/m68k_probe.c || { echo "$be $o: compile failed"; continue; }
    awk '/^nz_probe:/{f=1} f&&/\.size\s+nz_probe/{exit} f' $T/p.s > $T/f.s
    n=$(grep -cP '^\s+(j(eq|ne|cc|cs|hi|ls|ge|lt|gt|le|pl|mi|vc|vs)|b(eq|ne|cc|cs|hi|ls|ge|lt|gt|le|pl|mi|vc|vs)(\.[bswl])?|db[a-z]+)\s' $T/f.s)
    echo "$be $o: $(grep -cP '^\s+[a-z]' $T/f.s) instructions, $n conditional branches"
    [ $o = -O2 ] && [ $n -gt 0 ] && grep -nP -B3 -A2 '^\s+(j(eq|ne|cc|cs|hi|ls|ge|lt|gt|le|pl|mi|vc|vs)|b(eq|ne|cc|cs|hi|ls|ge|lt|gt|le|pl|mi|vc|vs)(\.[bswl])?)\s' $T/f.s | sed 's/^/    /'
  done
done
echo "## 2. executed instructions of nz_probe under $Q, -O2, one run per input class"
for be in 9x58 21x25; do B=""; [ $be = 9x58 ] && B="-DUSE_FORCE_WIDEMUL_INT128_STRUCT"
  $CC -O2 -w -static $B $INC -o $T/p-$be $R/m68k_probe.c || { echo "$be: link failed"; continue; }
  read start size <<< "$(m68k-linux-gnu-nm -S $T/p-$be | awk '$4=="nz_probe"{print $1, $2}')"
  lo=$((16#$start)); hi=$((lo + 16#$size - 1))
  for c in rand rand2 rand3 small zero z1hi t8hi p; do
    arg=$c; extra=""; case $c in rand2) arg=rand; extra=b;; rand3) arg=rand; extra=z;; esac
    v=$($Q -one-insn-per-tb -d exec,nochain -dfilter 0x$(printf %x $lo)..0x$(printf %x $hi) -D $T/trace.txt $T/p-$be $arg $extra)
    n=$(grep -c '^Trace' $T/trace.txt)
    echo "$be $c: $n instructions executed in nz_probe; $v"
  done
done
} > $OUT 2>&1
rm -rf $T
cat $OUT
