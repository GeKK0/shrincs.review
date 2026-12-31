#!/bin/sh
# Paths: SRC is the pinned libsecp521r1 tree, OUT the output directory, TMP scratch.
# Builds antipa.c against the pinned tree (SRC) in a normal and a VERIFY build and runs limits, fuzz 3000, misuse.
SRC=${SRC:-$SRC}; T=${TMP:-$TMP/antipa}; mkdir -p $T; cd $SRC/p521
WARN="-std=c89 -pedantic -Wall -Wextra -Wno-long-long -Wno-unused-function -Wno-unused-parameter"
for v in "" "-DVERIFY"; do
  gcc -O1 $WARN $v -Iinclude -Isrc -I../src $OUT/antipa.c src/precomputed_ecmult.c -o $T/antipa > $T/antipa.log 2>&1 || { echo "antipa $v: BUILD FAILED"; continue; }
  for m in limits "fuzz 3000" misuse; do timeout -k 10 1200 $T/antipa $m > $T/a.out 2>&1; echo "antipa ${v:-normal} $m exit $?:"; cat $T/a.out; done
done
