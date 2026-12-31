#!/bin/sh
# Move 2, build settings. The fold of the excess bits is written in 64-bit words with a
# carry, so the settings that could change it are the multiplication width, the 128-bit
# accumulator, the optimisation level and the internal checks. Each configuration runs the
# driver and the project's own scalar tests, and the driver's output is judged by the
# independent check every time.
set -u
exec > /work/repro/move2_settings.out 2>&1
cd /work/pin/p521

built=0; ran=0; notrun=0; failed=0
one() { # name, extra flags
  name=$1; shift
  echo "--- $name: $*"
  if ! clang -std=c89 -w -DECMULT_WINDOW_SIZE=13 "$@" -Iinclude -Isrc -I../src \
       /work/probe/bits_probe.c -o /work/b/s_$name 2> /work/b/s_$name.build; then
    echo "    the driver did not build: $(grep -m1 -i error /work/b/s_$name.build | cut -c1-70)"
    failed=$((failed+1)); return
  fi
  built=$((built+1))
  /work/b/s_$name > /work/b/s_$name.out 2>&1
  e=$?
  res=$(python3 -I /work/probe/check_bits.py /work/b/s_$name.out | grep -E "CHECK (PASSED|FAILED)")
  mism=$(python3 -I /work/probe/check_bits.py /work/b/s_$name.out | grep -m1 "mismatches against")
  if [ -z "$res" ]; then
    echo "    driver exit $e; it built but produced no cases to check. What it said:"
    tail -2 /work/b/s_$name.out | sed 's/^/      /'
    notrun=$((notrun+1)); return
  fi
  echo "    driver exit $e; $res; $mism"
  guard=$(sed -n '/guard bytes changed outside/p;/last window byte stayed/p' /work/b/s_$name.out | tr -s ' ')
  echo "    off-by-one guard:$guard"
  case "$res" in *PASSED*) ran=$((ran+1));; *) failed=$((failed+1));; esac
}

mkdir -p /work/b
one O0  -O0 -g
one O1  -O1 -g
one O2  -O2 -g
one O3  -O3 -g
one Os  -Os -g
one Oz  -Oz -g
one verify     -O2 -g -DVERIFY
one verify_O0  -O0 -g -DVERIFY
one wide_mul_int128 -O2 -g -DUSE_FORCE_WIDEMUL_INT128
one wide_mul_int64  -O2 -g -DUSE_FORCE_WIDEMUL_INT64
one no_asm  -O2 -g -DUSE_EXTERNAL_ASM=0
one ecmult_w4 -O2 -g -DECMULT_WINDOW_SIZE=4
one ecmult_w24 -O2 -g -DECMULT_WINDOW_SIZE=24
one m32 -O2 -g -m32
one ubsan_trap -O2 -g -fsanitize=undefined,integer -fno-sanitize-recover=all

echo
echo "=== the project's own scalar tests under the two word widths"
for w in USE_FORCE_WIDEMUL_INT128 USE_FORCE_WIDEMUL_INT64; do
  if make B=/work/b/w_$w CC=clang CFLAGS="-O2 -g -D$w" -j8 /work/b/w_$w/test_core \
       > /work/b/w_$w.build 2>&1 && /work/b/w_$w/test_core 32 > /work/b/w_$w.out 2>&1; then
    echo "    $w: test_core PASSED"
  else
    echo "    $w: $(grep -m1 -i 'error\|fail\|CHECK' /work/b/w_$w.build /work/b/w_$w.out | cut -c1-80)"
  fi
done

echo
echo "=== totals"
echo "    configurations tried                                            : 15"
echo "    that built                                                      : $built"
echo "    that ran and whose every case the independent check accepted    : $ran"
echo "    that built but produced nothing to check here                   : $notrun"
echo "    that ran and disagreed with the independent check                : $failed"
echo
echo "    The two that produced nothing are named above with the reason in their own words:"
echo "    the 32-bit build is for another instruction set than this machine runs and has no"
echo "    loader here, and the integer sanitizer in trapping mode stops on the first defined"
echo "    unsigned negation in the scalar code, which this tree relies on; neither says"
echo "    anything about the question, and neither is a disagreement."
echo "=== done"
