#!/bin/sh
# Paths: SRC is the pinned tree (src/ in it is upstream libsecp256k1 at the port's base 813a75e), OUT the output directory, TMP scratch.
# Variants: the same unstated bound on the other field layout, 9x58 (the default 64-bit build, 128-bit
# accumulators), normal build; and random limbs within the magnitude-8 bound on both layouts (the contract kept).
SRC=${SRC:-$SRC}; OUT=${OUT:-$OUT}; T=${TMP:-$TMP/sqv}; mkdir -p "$T"
INC="-I$SRC/p521/include -I$SRC/p521/src -I$SRC/src"
gcc -std=c99 -O2 -Wno-unused-function $INC "$OUT/sq.c" -o "$T/sq58" && "$T/sq58" bounds 40 > "$T/b58.txt"; echo "== 9x58, normal build, magnitudes 1..40: exit $?"
python3 "$OUT/ref.py" "$T/b58.txt" | sed 's/^/  /'
gcc -std=c99 -O2 -Wno-unused-function -DUSE_FORCE_WIDEMUL_INT64 $INC "$OUT/sq.c" -o "$T/sq25" || exit 1
for l in "21x25 $T/sq25" "9x58 $T/sq58"; do set -- $l; "$2" rand 3000 > "$T/r.txt"; echo "== $1, random limbs within magnitude 8: $(python3 "$OUT/ref.py" "$T/r.txt")"; done
# The aliasing rule upstream states for mul ("neither may point to the object pointed to by b"), also absent from
# the port's field.h: mul(r, a, a) on the magnitude 1..8 bound limbs, normal and VERIFY builds.
for v in normal VERIFY; do F=""; [ $v = VERIFY ] && F="-DVERIFY"
  gcc -std=c99 -O2 -Wno-unused-function -DUSE_FORCE_WIDEMUL_INT64 $F $INC "$OUT/sq.c" -o "$T/al" && "$T/al" alias > "$T/al.txt" 2> "$T/al.err"
  echo "== 21x25 mul(r, a, a), $v build: exit $?; $(python3 "$OUT/ref.py" "$T/al.txt") $(sed -E "s#$SRC#SRC#g" "$T/al.err" | head -1)"
done
