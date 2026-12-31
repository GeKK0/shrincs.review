#!/bin/sh
# Paths: SRC is the pinned tree (src/ in it is upstream libsecp256k1 at the port's base 813a75e), OUT the output directory, TMP scratch.
# Confirm: sq.c on the 21x25 field (the question's sqr_inner) in a normal and a VERIFY build: the magnitude-m
# bound limbs for m = 1..40, sqr and mul checked against Python integers (ref.py).
SRC=${SRC:-$SRC}; OUT=${OUT:-$OUT}; T=${TMP:-$TMP/sq}; mkdir -p "$T"
INC="-I$SRC/p521/include -I$SRC/p521/src -I$SRC/src"
for v in normal VERIFY; do
  F=""; [ $v = VERIFY ] && F="-DVERIFY"
  gcc -std=c99 -O2 -Wno-unused-function -DUSE_FORCE_WIDEMUL_INT64 $F $INC "$OUT/sq.c" -o "$T/sq-$v" || { echo "$v: BUILD FAILED"; continue; }
  "$T/sq-$v" bounds 40 > "$T/sq-$v.txt" 2> "$T/sq-$v.err"; rc=$?
  echo "== 21x25, $v build: exit $rc, $(grep -c '^sqr' "$T/sq-$v.txt") magnitudes completed"
  python3 "$OUT/ref.py" "$T/sq-$v.txt" | sed 's/^/  /'
  grep -h "VERIFY: calling\|test condition failed" "$T/sq-$v.txt" "$T/sq-$v.err" | sed -E "s#$SRC#SRC#g; s/^/  /" | head -3
done
