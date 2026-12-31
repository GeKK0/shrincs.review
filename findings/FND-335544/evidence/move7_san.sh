#!/bin/sh
# Move 7, the sanitizers. The off-by-one half of the question is a memory question, so the
# driver and the project's own tests are run under the address, undefined-behaviour and
# memory sanitizers and under Valgrind, with the 66-byte buffers placed on the heap so that
# a write one byte past the end has nowhere to hide. The integer sanitizer is run too and
# reported separately: this tree relies on defined unsigned wraparound, so its diagnostics
# are expected and are not a failure.
set -u
exec > /work/repro/move7_san.out 2>&1
cd /work/pin/p521
mkdir -p /work/b

echo "=== the driver with its buffers on the heap, so a one-byte overrun is a real overrun"
echo "    (the heap driver asks malloc for exactly 66 bytes per buffer; address sanitizer"
echo "     and Valgrind both trap a write at offset 66)"

san() { # name, flags, runner
  name=$1; flags=$2; runner=$3
  echo "--- $name"
  if ! clang -O1 -g -std=c89 -w -DECMULT_WINDOW_SIZE=13 $flags -Iinclude -Isrc -I../src \
       /work/probe/heap_probe.c -o /work/b/h_$name 2> /work/b/h_$name.build; then
    echo "    did not build: $(grep -m1 -i error /work/b/h_$name.build | cut -c1-70)"; return
  fi
  $runner /work/b/h_$name 1000 > /work/b/h_$name.out 2>&1
  e=$?
  echo "    exit: $e"
  echo "    what it reported (empty means it was silent):"
  grep -i "error\|runtime\|overflow\|invalid\|uninitialised\|uninitialized\|SUMMARY" \
    /work/b/h_$name.out | head -4 | sed 's/^/      /'
  tail -3 /work/b/h_$name.out | sed 's/^/      /'
}

san asan    "-fsanitize=address"                      ""
san ubsan   "-fsanitize=undefined -fno-sanitize-recover=all" ""
san msan    "-fsanitize=memory"                       ""
san plain   ""                                        "valgrind --error-exitcode=9 -q"

echo
echo "--- integer sanitizer, reported separately"
if clang -O1 -g -std=c89 -w -DECMULT_WINDOW_SIZE=13 -fsanitize=integer \
     -Iinclude -Isrc -I../src /work/probe/heap_probe.c -o /work/b/h_int 2>/dev/null; then
  /work/b/h_int 1000 > /work/b/h_int.out 2>&1
  echo "    exit: $?"
  echo "    diagnostics it printed: $(grep -c "runtime error" /work/b/h_int.out)"
  grep -m3 "runtime error" /work/b/h_int.out | sed 's/^/      /'
  echo "    whether the run still agreed with the reduction written for this hunt:"
  grep -m1 "HEAP RUN\|disagreements" /work/b/h_int.out | sed 's/^/      /'
  grep -m1 "disagreements with the independent reduction" /work/b/h_int.out | sed 's/^/      /'
fi

echo
echo "=== the project's own tests under the same sanitizers"
for s in address undefined; do
  if make B=/work/b/t_$s CC=clang CFLAGS="-O1 -g -fsanitize=$s" \
       LDFLAGS="-fsanitize=$s" -j8 /work/b/t_$s/test_core /work/b/t_$s/test_verify \
       > /work/b/t_$s.build 2>&1; then
    /work/b/t_$s/test_core 16 > /work/b/t_$s.tc 2>&1 && tc=PASSED || tc="failed"
    /work/b/t_$s/test_verify > /work/b/t_$s.tv 2>&1 && tv=PASSED || tv="failed"
    n=$(cat /work/b/t_$s.tc /work/b/t_$s.tv | grep -c 'runtime error\|ERROR:')
    echo "    $s: test_core $tc, test_verify $tv, sanitizer reports: $n"
  else
    echo "    $s: did not build -- $(grep -m1 -i error /work/b/t_$s.build | cut -c1-70)"
  fi
done

echo
echo "=== the project's own constant-time test under Valgrind, which covers these paths"
if make B=/work/b/ct CC=clang CFLAGS="-O2 -g -DVALGRIND" -j8 /work/b/ct/ctime_tests \
     > /work/b/ct.build 2>&1; then
  valgrind --error-exitcode=9 /work/b/ct/ctime_tests > /work/b/ct.out 2>&1
  echo "    exit: $?"
  grep -m2 "ERROR SUMMARY\|ALL CTIME\|error" /work/b/ct.out | sed 's/^/      /'
else
  echo "    did not build -- $(grep -m1 -i error /work/b/ct.build | cut -c1-70)"
fi
echo "=== done"
