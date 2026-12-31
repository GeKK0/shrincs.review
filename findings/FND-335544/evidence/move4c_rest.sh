#!/bin/sh
# Move 4b. Two mutants came through the first pass: a mask that keeps one excess bit too many
# at the first masked site, and a mask that clears bit 520 as well at the second. This runs
# each of them against every target the project ships -- all seven test binaries, the
# standalone fuzzer, the constant-time tests under Valgrind, and the header, export and
# upstream-sync checks -- so that "no shipped test sees it" is a measurement over the whole
# suite rather than over the two binaries of the first pass.
set -u
exec > /work/repro/move4c_rest.out 2>&1
M=/work/mut3
mkdir -p $M

one() { # name, description, sed program
  name=$1; desc=$2; prog=$3
  echo "================================================================"
  echo "=== $name: $desc"
  rm -rf $M/$name; cp -a /work/pin $M/$name
  sed -i "$prog" $M/$name/p521/src/modules/silentpayments/main_impl.h
  if diff -q /work/pin/p521/src/modules/silentpayments/main_impl.h \
       $M/$name/p521/src/modules/silentpayments/main_impl.h > /dev/null; then
    echo "    NOT APPLIED: the change did not match the pinned text"; return
  fi
  diff /work/pin/p521/src/modules/silentpayments/main_impl.h \
       $M/$name/p521/src/modules/silentpayments/main_impl.h | sed 's/^/      /'
  cd $M/$name/p521

  echo
  printf '    %-26s %s\n' "target" "result"
  printf '    %-26s %s\n' "------" "------"
  for t in test_core test_core_verify test_verify test_verify_verify test_exhaustive \
           test_exhaustive_verify test_link; do
    if ! make B=$M/$name.b CC=clang CFLAGS="-O2 -g" -j8 $M/$name.b/$t > $M/$name.$t.build 2>&1; then
      printf '    %-26s %s\n' "$t" "BUILD FAILED -- $(grep -m1 -i error $M/$name.$t.build | cut -c1-50)"
      continue
    fi
    case $t in test_core|test_core_verify) A=64 ;; *) A= ;; esac
    if $M/$name.b/$t $A > $M/$name.$t.out 2>&1; then
      printf '    %-26s %s\n' "$t" "PASSED  (the mutant went unnoticed)"
    else
      printf '    %-26s %s\n' "$t" "failed -- $(grep -m1 -i 'CHECK FAILED\|test condition failed\|Assertion' $M/$name.$t.out | cut -c1-60)"
    fi
  done

  echo
  echo "    --- the project's standalone fuzzer, its own check-fuzz target"
  if make B=$M/$name.b CC=clang CFLAGS="-O2 -g" $M/$name.b/fuzz_p521 > $M/$name.fz.build 2>&1; then
    if $M/$name.b/fuzz_p521 4000 > $M/$name.fz.out 2>&1; then
      echo "        PASSED (the mutant went unnoticed)"
    else
      echo "        failed -- $(grep -m1 -i 'fail\|abort\|CHECK' $M/$name.fz.out | cut -c1-60)"
    fi
  else
    echo "        did not build -- $(grep -m1 -i error $M/$name.fz.build | cut -c1-60)"
  fi

  echo "    --- the project's constant-time tests under Valgrind, its check-ctime target"
  if make B=$M/$name.ct CC=clang CFLAGS="-O2 -g -DVALGRIND" $M/$name.ct/ctime_tests \
       > $M/$name.ct.build 2>&1; then
    valgrind -q --error-exitcode=9 $M/$name.ct/ctime_tests > $M/$name.ct.out 2>&1
    echo "        exit $?: $(grep -m1 'ERROR SUMMARY' $M/$name.ct.out | cut -c1-70)"
  else
    echo "        did not build -- $(grep -m1 -i error $M/$name.ct.build | cut -c1-60)"
  fi

  echo "    --- the project's header, export and upstream-sync checks"
  for s in tools/check_headers.py tools/check_upstream_sync.py; do
    if [ -f "$s" ]; then
      if python3 -I "$s" > $M/$name.chk.out 2>&1; then
        echo "        $s: PASSED (the mutant went unnoticed)"
      else
        echo "        $s: failed -- $(head -2 $M/$name.chk.out | tr '\n' ' ' | cut -c1-60)"
      fi
    fi
  done
  cd /work
}

one S3 "the first masked site clears bit 520 as well: input_hash[0] &= 0x00" \
    '61s/input_hash\[0\] \&= 0x01;/input_hash[0] \&= 0x00;/'
one S4 "the third masked site keeps one excess bit too many: label_tweak66[0] &= 0x03" \
    '363s/label_tweak66\[0\] \&= 0x01;/label_tweak66[0] \&= 0x03;/'
one S5 "the third masked site clears bit 520 as well: label_tweak66[0] &= 0x00" \
    '363s/label_tweak66\[0\] \&= 0x01;/label_tweak66[0] \&= 0x00;/'

echo
echo "=== what this measures"
echo "    Each of these is a one-bit change to how a 66-byte hash output is cut down to a"
echo "    521-bit scalar. A target that still passes with the change in place is a target"
echo "    that never observes the bit in question."
echo "=== done"
