#!/bin/sh
# Paths: SRC is the pinned tree (src/ in it is upstream libsecp256k1 at the port's base 813a75e), FRESH a second copy of it made anew for run 2, OUT the output directory, TMP scratch.
# Confirm: confirm.c against the pinned group code, in a normal and a VERIFY build (the library's own two kinds).
SRC=${SRC:-$SRC}; OUT=${OUT:-$OUT}; T=${TMP:-$TMP/cf}; mkdir -p "$T"
INC="-I$SRC/p521/include -I$SRC/p521/src -I$SRC/src"
for v in normal VERIFY; do
  F=""; [ $v = VERIFY ] && F="-DVERIFY"
  gcc -std=c99 -O2 -Wno-unused-function $F $INC "$OUT/confirm.c" -o "$T/c-$v" 2> "$T/c-$v.log" || { echo "$v: BUILD FAILED"; head -5 "$T/c-$v.log"; continue; }
  "$T/c-$v" zinv; echo "  exit $?"
  "$T/c-$v" inf 2>&1 | sed -E "s#$SRC#SRC#g"; echo "  exit $?"
done
