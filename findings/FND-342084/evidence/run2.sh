#!/bin/sh
# Paths: SRC is the pinned libsecp521r1 tree, OUT the output directory, TMP scratch.
# Second run on a tree copied anew from the pinned commit's export: the lead cases again, the in-tree exhaustive
# tests on the pin (tests_exhaustive.c built here with the Makefile's WARN flags, -DVERIFY and
# -DECMULT_WINDOW_SIZE=15 for orders 7, 17 and 61, then run), and the antipa probe (limits, fuzz 3000, misuse) in a normal and a VERIFY build. SRC is the tree, TMP scratch.
set -u
SRC=${SRC:-$SRC}; T=${TMP:-$TMP/run2}; mkdir -p $T
SRC=$SRC TMP=$T/lead CC32="i686-linux-gnu-gcc arm-linux-gnueabihf-gcc" sh $OUT/lead.sh > $OUT/lead_run2.out 2>&1; echo "lead.sh exit $?"
cd $SRC/p521
WARN="-std=c89 -pedantic -Wall -Wextra -Wno-long-long -Wno-unused-function"
DEFS="-DECMULT_WINDOW_SIZE=15"
for o in 7 17 61; do
  gcc -O2 $WARN $DEFS -DVERIFY -DEXHAUSTIVE_TEST_ORDER=$o -Iinclude -Isrc -I../src src/tests_exhaustive.c src/precomputed_ecmult.c src/precomputed_ecmult_gen.c -o $T/ex$o > $T/ex$o.log 2>&1; b=$?
  if [ $b -eq 0 ]; then timeout -k 10 1200 $T/ex$o > $T/ex$o.run 2>&1; echo "tests_exhaustive order $o (VERIFY): build 0, run exit $? ($(tail -1 $T/ex$o.run | cut -c1-80))"; else echo "tests_exhaustive order $o: build exit $b: $(grep error: $T/ex$o.log | head -2 | tr '\n' ' ' | cut -c1-200)"; fi
done
for v in "" "-DVERIFY"; do
  gcc -O1 $WARN -Wno-unused-parameter $v -Iinclude -Isrc -I../src $OUT/antipa.c src/precomputed_ecmult.c -o $T/antipa > $T/antipa.log 2>&1 || { echo "antipa $v: BUILD FAILED: $(grep error: $T/antipa.log | head -3 | tr '\n' ' ' | cut -c1-300)"; continue; }
  for m in limits "fuzz 3000" misuse; do timeout -k 10 1200 $T/antipa $m > $T/a.out 2>&1; echo "antipa ${v:-normal} $m exit $?:"; cat $T/a.out; done
done
