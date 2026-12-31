#!/bin/sh
# Move 4, mutation. The question has three parts -- are the excess bits masked, reduced or
# checked, and is there an off-by-one -- so each mutant is a different wrong answer to one of
# them, judged by the project's own tests. A mutant the tests let through marks a line the
# project does not guard.
set -u
exec > /work/repro/move4_mutation.out 2>&1
M=/work/mut
mkdir -p $M

run() { # dir, name
  dir=$1; name=$2
  for mode in plain; do
    DV=
    if ! (cd $dir/p521 && make B=$M/$name.$mode.b CC=clang CFLAGS="-O2 -g $DV" -j8 \
          $M/$name.$mode.b/test_core $M/$name.$mode.b/test_verify) > $M/$name.$mode.build 2>&1; then
      printf '    %-7s build : FAILED -- %s\n' "$mode" \
        "$(grep -m1 -i error $M/$name.$mode.build | cut -c1-80)"
      continue
    fi
    $M/$name.$mode.b/test_core 32 > $M/$name.$mode.tc 2>&1 && tc=PASSED \
      || tc="failed -- $(grep -m1 -i 'test condition failed\|CHECK FAILED\|Assertion' $M/$name.$mode.tc | cut -c1-80)"
    $M/$name.$mode.b/test_verify > $M/$name.$mode.tv 2>&1 && tv=PASSED \
      || tv="failed -- $(grep -m1 -i 'test condition failed\|CHECK FAILED\|Assertion' $M/$name.$mode.tv | cut -c1-80)"
    printf '    %-7s test_core   : %s\n' "$mode" "$tc"
    printf '    %-7s test_verify : %s\n' "$mode" "$tv"
  done
}

mutate() { # name, description, file, sed program
  name=$1; desc=$2; file=$3; prog=$4
  echo
  echo "--- $name: $desc"
  rm -rf $M/$name.d; cp -a /work/pin $M/$name.d
  sed -i "$prog" $M/$name.d/$file
  if diff -q /work/pin/$file $M/$name.d/$file > /dev/null; then
    echo "      NOT APPLIED: the change did not match the pinned text, so this mutant says"
    echo "      nothing and is not counted"
    return
  fi
  diff /work/pin/$file $M/$name.d/$file | sed 's/^/      /' | head -8
  run $M/$name.d "$name"
}

echo "=== control: the pinned tree, unchanged"
rm -rf $M/control.d; cp -a /work/pin $M/control.d
run $M/control.d control

# --- the 'reduced' answer: the fold of the excess bits in the wide reduction
mutate R1 "the excess bits are taken from the wrong place (>> 8 instead of >> 9, so bit 520 is swept in with them)" \
  "p521/src/scalar_impl.h" '184s/hi = w\[8\] >> 9;/hi = w[8] >> 8;/'
mutate R2 "the excess bits are dropped instead of folded, which is the masking answer" \
  "p521/src/scalar_impl.h" '184s/hi = w\[8\] >> 9;/hi = 0;/'
mutate R3 "the excess bits are folded but not cleared, so they are counted twice" \
  "p521/src/scalar_impl.h" '185s/w\[8\] \&= 0x1ffULL;/;/'
mutate R4 "the fold runs over four of the five words of the constant" \
  "p521/src/scalar_impl.h" '189s/for (i = 0; i < 5; i++)/for (i = 0; i < 4; i++)/'

# --- the 'masked' answer: the three Silent Payments callers
mutate M1 "the first Silent Payments caller keeps one excess bit too many (0x03)" \
  "p521/src/modules/silentpayments/main_impl.h" '61s/input_hash\[0\] \&= 0x01;/input_hash[0] \&= 0x03;/'
mutate M2 "the first Silent Payments caller masks nothing at all" \
  "p521/src/modules/silentpayments/main_impl.h" '61s/input_hash\[0\] \&= 0x01;/input_hash[0] \&= 0xff;/'
mutate M3 "the second Silent Payments caller clears bit 520 as well (0x00)" \
  "p521/src/modules/silentpayments/main_impl.h" '101s/hash_ser\[0\] \&= 0x01;/hash_ser[0] \&= 0x00;/'
mutate M4 "the third Silent Payments caller keeps the excess bits (0xff)" \
  "p521/src/modules/silentpayments/main_impl.h" '363s/label_tweak66\[0\] \&= 0x01;/label_tweak66[0] \&= 0xff;/'

# --- the off-by-one answer, on the 66-byte buffers themselves
mutate O1 "the Schnorr challenge squeezes 65 bytes into its 66-byte buffer" \
  "p521/src/p521_impl.h" '851s/v4_finish(&st, buf, 66);/v4_finish(\&st, buf, 65);/'
mutate O2 "the Schnorr nonce reads its scalar one byte into the buffer" \
  "p521/src/modules/schnorrsig/main_impl.h" '57s/set_b66_wide(&k, nonce_buf);/set_b66_wide(\&k, nonce_buf + 1);/'
mutate O3 "the wide reduction reads its eight words one byte early" \
  "p521/src/scalar_impl.h" '181s/bin + 2 + 8 \* (7 - i)/bin + 1 + 8 * (7 - i)/'
mutate O4 "the declared length framed by the hash no longer matches what is squeezed" \
  "p521/src/p521_impl.h" '847s/v4_init(&st, "schnorr\/challenge", 17, 66)/v4_init(\&st, "schnorr\/challenge", 17, 65)/'

echo
echo "=== what the two targets are"
echo "    test_core carries the scalar boundary checks that pin the reduction itself, and"
echo "    test_verify carries the vendored Roasbeef libp521/v4 vectors that pin every hash"
echo "    stream against a committed value. Each mutant is built and run against both, in the"
echo "    project's ordinary configuration; the checked configuration (-DVERIFY) is covered"
echo "    separately by the driver of move9_bounded.out, which runs the fold's own"
echo "    VERIFY_CHECK on every one of its cases."
echo
echo "=== what this says"
echo "    A mutant that the project's own tests let through marks a line no test guards."
echo "    The tests that matter here are the scalar boundary checks of src/tests.c, which"
echo "    pin the fold against masking, and the Roasbeef vector checks of src/test_verify.c,"
echo "    which pin every hash stream against a committed value."
echo "=== done"
