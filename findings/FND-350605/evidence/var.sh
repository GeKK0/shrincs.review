#!/bin/bash
# Variants, run: var_probe.c for m68k (gcc 13.3 -O2, static), each wrapper's executed instructions under qemu-m68k
# (one instruction per block, exec trace limited to the wrapper's address range), per input class.
P=/work/pin; R=/work/repro; T=/tmp/vr-$$; mkdir -p $T; CC=m68k-linux-gnu-gcc; Q=qemu-m68k-static
echo "# $($CC --version | head -1), -O2 -static; $($Q --version | head -1)"
for be in 9x58 21x25; do B=""; [ $be = 9x58 ] && B="-DUSE_FORCE_WIDEMUL_INT128_STRUCT"
  $CC -O2 -w -static $B -I$P/p521/src -I$P/src -o $T/v $R/var_probe.c || { echo "$be: build failed"; continue; }
  for spec in "normalize rand top hi" "is_zero rand small zero" "set_bytes_limit rand small allones" "scalar_is_zero rand small zero" "scalar_eq same diff diffhi"; do
    set -- $spec; fn=$1; shift
    read start size <<< "$(m68k-linux-gnu-nm -S $T/v | awk -v f="w_$fn" '$4==f{print $1, $2}')"
    lo=$((16#$start)); hi=$((lo + 16#$size - 1)); line="$be $fn:"
    for c in "$@"; do
      v=$($Q -one-insn-per-tb -d exec,nochain -dfilter 0x$(printf %x $lo)..0x$(printf %x $hi) -D $T/tr $T/v $fn $c)
      line="$line $c ${v##*returns } -> $(grep -c '^Trace' $T/tr) instructions;"
    done
    echo "$line"
  done
done
rm -rf $T
