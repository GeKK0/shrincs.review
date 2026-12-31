#!/bin/sh
# Beyond check, then the whole unit suite (suite by suite, this lease's own suites left out)
# on the pin, on mutant M1 and on mutant M2.
cd /work
export ASAN_OPTIONS=detect_leaks=0 UBSAN_OPTIONS=print_stacktrace=0
SIGN=pin/src/script/sign.cpp; SOLV=pin/src/script/solver.cpp
cp $SIGN /tmp/sign.orig; cp $SOLV /tmp/solver.orig
cmake --build build-asan --target test_bitcoin -j 3 > /tmp/b0.out 2>&1 || { echo "build failed"; grep error: /tmp/b0.out | head; exit 1; }
echo "== beyond (pinned code, ASan/UBSan)"
timeout 1200 build-asan/bin/test_bitcoin --run_test=review_beyond_tests --log_level=message --color_output=false > /work/repro/beyond.out 2>&1; echo "exit=$?" >> /work/repro/beyond.out
grep "^Z \|exit=\|runtime error\|AddressSanitizer" /work/repro/beyond.out
SUITES=$(build-asan/bin/test_bitcoin --list_content 2>&1 | grep -E '^[A-Za-z0-9_]+\*?$' | tr -d '*' | grep -v '^review_')
echo "suites: $(echo $SUITES | wc -w)"
full() {
  label=$1; out=/work/repro/fullsuite_$label.out; : > $out
  for s in $SUITES; do
    timeout 900 build-asan/bin/test_bitcoin --run_test=$s --color_output=false > /tmp/s.out 2>&1; rc=$?
    [ $rc -ne 0 ] && echo "$s exit=$rc $(grep -o '\*\*\* [0-9]* failure[s]* [a-z ]*' /tmp/s.out | head -1)$(grep -m1 -o 'Assertion.*failed' /tmp/s.out)" >> $out
  done
  echo "== $label: $(echo $SUITES | wc -w) suites run, $(wc -l < $out) failed:"; cat $out
}
full pin
cp /tmp/sign.orig $SIGN; sed -i '/case TxoutType::WITNESS_V2_P2MR:/d' $SIGN
cmake --build build-asan --target test_bitcoin -j 3 > /tmp/b1.out 2>&1 && full M1
echo "-- M1 against one harness case (no threads):"; timeout 300 build-asan/bin/test_bitcoin --run_test=review_p2mr_sign_tests/question_wrapped_vs_native --color_output=false 2>&1 | grep -m2 "Assertion\|error\|No errors"
cp /tmp/sign.orig $SIGN; sed -i 's/witnessprogram.size() == WITNESS_V2_P2MR_SIZE/witnessprogram.size() >= WITNESS_V2_P2MR_SIZE/' $SOLV
cmake --build build-asan --target test_bitcoin -j 3 > /tmp/b2.out 2>&1 && full M2
cp /tmp/sign.orig $SIGN; cp /tmp/solver.orig $SOLV
cmake --build build-asan --target test_bitcoin -j 3 > /tmp/b3.out 2>&1 && echo "== restored and rebuilt"
