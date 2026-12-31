#!/bin/sh
# Every mask change against the two Makefile targets that the first passes did not cover for
# all of them: check-exhaustive-orders and check, the whole of what the project calls its
# test run. The constant-time target is run again here as well, with whatever it says
# captured in full rather than summarised, since one of these changes aborts it and the
# message matters.
set -u
exec > /work/repro/move4d_targets.out 2>&1
T=/work/tgt
rm -rf $T; mkdir -p $T

one() { # name, description, sed program
  name=$1; desc=$2; prog=$3
  echo "================================================================"
  echo "=== $name: $desc"
  rm -rf $T/$name; cp -a /work/pin $T/$name
  sed -i "$prog" $T/$name/p521/src/modules/silentpayments/main_impl.h
  if diff -q /work/pin/p521/src/modules/silentpayments/main_impl.h \
       $T/$name/p521/src/modules/silentpayments/main_impl.h > /dev/null; then
    echo "    NOT APPLIED: the pinned text did not match"; return
  fi
  cd $T/$name/p521

  echo "--- make check (check-tests plus the header and export checks)"
  if make B=$T/$name.c CC=clang CFLAGS="-O2 -g" -j8 check > $T/$name.check.log 2>&1; then
    echo "    PASSED (the change went unnoticed)"
  else
    echo "    failed:"
    grep -i -m3 "CHECK FAILED\|test condition failed\|Assertion\|Error" $T/$name.check.log \
      | sed 's/^/      /'
  fi

  echo "--- make check-ctime (the constant-time tests under Valgrind)"
  make B=$T/$name.ct CC=clang CFLAGS="-O2 -g -DVALGRIND" -j8 $T/$name.ct/ctime_tests \
    > $T/$name.ctbuild.log 2>&1
  valgrind --error-exitcode=42 -q $T/$name.ct/ctime_tests > $T/$name.ct.log 2>&1
  e=$?
  if [ $e -eq 0 ]; then
    echo "    PASSED (exit 0): $(grep -m1 'ALL CTIME' $T/$name.ct.log)"
  else
    echo "    exit $e, and what it printed, in full:"
    tail -4 $T/$name.ct.log | sed 's/^/      /'
    echo "      (exit 134 is an abort from the test's own CHECK, not a timing report; exit 42"
    echo "       would be a Valgrind finding)"
  fi

  echo "--- make check-exhaustive-orders (three builds at small group orders)"
  if make B=$T/$name.eo CC=clang check-exhaustive-orders > $T/$name.eo.log 2>&1; then
    echo "    PASSED (the change went unnoticed)"
  else
    echo "    failed -- $(grep -m1 -i 'fail\|error\|CHECK' $T/$name.eo.log | cut -c1-80)"
  fi
  cd /work
}

echo "=== first, the pinned tree itself against all three, as the control"
rm -rf $T/pinned; cp -a /work/pin $T/pinned
cd $T/pinned/p521
make B=$T/pinned.c CC=clang CFLAGS="-O2 -g" -j8 check > $T/pinned.check.log 2>&1 \
  && echo "    make check: PASSED" || echo "    make check: FAILED"
make B=$T/pinned.ct CC=clang CFLAGS="-O2 -g -DVALGRIND" -j8 $T/pinned.ct/ctime_tests \
  > $T/pinned.ctbuild.log 2>&1
valgrind --error-exitcode=42 -q $T/pinned.ct/ctime_tests > $T/pinned.ct.log 2>&1 \
  && echo "    make check-ctime: PASSED -- $(grep -m1 'ALL CTIME' $T/pinned.ct.log)" \
  || echo "    make check-ctime: exit $?"
make B=$T/pinned.eo CC=clang check-exhaustive-orders > $T/pinned.eo.log 2>&1 \
  && echo "    make check-exhaustive-orders: PASSED" || echo "    make check-exhaustive-orders: FAILED"
cd /work

one S1 "silentpayments:61  sp/inputs, mask 0x03 instead of 0x01" \
  '61s/input_hash\[0\] \&= 0x01;/input_hash[0] \&= 0x03;/'
one S3 "silentpayments:61  sp/inputs, mask 0x00 instead of 0x01" \
  '61s/input_hash\[0\] \&= 0x01;/input_hash[0] \&= 0x00;/'
one S2 "silentpayments:101 sp/sharedsecret, mask 0x00 instead of 0x01" \
  '101s/hash_ser\[0\] \&= 0x01;/hash_ser[0] \&= 0x00;/'
one S4 "silentpayments:363 sp/label, mask 0x03 instead of 0x01" \
  '363s/label_tweak66\[0\] \&= 0x01;/label_tweak66[0] \&= 0x03;/'
one S5 "silentpayments:363 sp/label, mask 0x00 instead of 0x01" \
  '363s/label_tweak66\[0\] \&= 0x01;/label_tweak66[0] \&= 0x00;/'
one S6 "silentpayments:101 sp/sharedsecret, mask 0x03 instead of 0x01 (the one the suite catches)" \
  '101s/hash_ser\[0\] \&= 0x01;/hash_ser[0] \&= 0x03;/'

echo
echo "=== how to read this"
echo "    make check is the project's own definition of its test run. A change that passes it"
echo "    ships green. Where a change is caught, the line above says by what: a comparison of"
echo "    an output, or a check of a return value."
echo "=== done"
