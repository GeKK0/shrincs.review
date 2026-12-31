#!/bin/sh
# Paths: SRC is the pinned tree (src/ in it is upstream libsecp256k1 at the port's base 813a75e), FRESH a second copy of it made anew for run 2, OUT the output directory, TMP scratch.
# The lease's question, run: q.c in a normal and a VERIFY build, on the 64-bit (9x58) and 32-bit (21x25) fields.
SRC=${SRC:-$SRC}; OUT=${OUT:-$OUT}; T=${TMP:-$TMP/q}; mkdir -p "$T"
INC="-I$SRC/p521/include -I$SRC/p521/src -I$SRC/src"
for f in "" "-DUSE_FORCE_WIDEMUL_INT64"; do for v in "" "-DVERIFY"; do
  gcc -std=c99 -O1 -Wno-unused-function $f $v $INC "$OUT/q.c" "$SRC/p521/src/precomputed_ecmult_gen.c" -o "$T/q" 2> "$T/q.log" || { echo "BUILD FAILED $f $v"; grep -m3 error "$T/q.log"; continue; }
  echo "== field ${f:+21x25 (INT64)}${f:-9x58 (default)} ${v:-normal}"; "$T/q"
done; done
