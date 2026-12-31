#!/bin/sh
# What the gap costs, shown rather than argued. With the mask at line 101 changed by one bit,
# the library derives a different output tweak and therefore sends to different addresses --
# and the project's own test run still passes. This prints both trees' outputs side by side
# from the same fixed-key send, and runs the project's own check target against the changed
# tree, so the consequence and the silence are in one place.
set -u
exec > /work/repro/impact.out 2>&1
I=/work/imp
rm -rf $I; mkdir -p $I

report() { # name, sed program or empty for the pinned tree
  name=$1; prog=$2
  rm -rf $I/$name; cp -a /work/pin $I/$name
  [ -n "$prog" ] && sed -i "$prog" $I/$name/p521/src/modules/silentpayments/main_impl.h
  python3 -I - "$I/$name/p521/src/test_verify.c" <<'PY'
import pathlib, sys
p = pathlib.Path(sys.argv[1]); t = p.read_text()
anchor = '    CHECK(recs[0] == &r0 && recs[1] == &r1); /* Original order restored */'
assert t.count(anchor) == 1
add = '''    {
        unsigned char s0[67], s1[67];
        size_t l0 = 67, l1 = 67;
        int zz;
        CHECK(secp521r1_ec_pubkey_serialize(ctx, s0, &l0, &out0, SECP521R1_EC_COMPRESSED) == 1);
        CHECK(secp521r1_ec_pubkey_serialize(ctx, s1, &l1, &out1, SECP521R1_EC_COMPRESSED) == 1);
        printf("OUT0 ");
        for (zz = 0; zz < 67; zz++) printf("%02x", s0[zz]);
        printf("\\nOUT1 ");
        for (zz = 0; zz < 67; zz++) printf("%02x", s1[zz]);
        printf("\\n");
    }
'''
p.write_text(t.replace(anchor, anchor + '\n' + add))
PY
  (cd $I/$name/p521 && make B=$I/$name.b CC=clang CFLAGS="-O2 -g" -j8 $I/$name.b/test_verify \
     > $I/$name.build 2>&1) || { echo "    $name did not build"; return; }
  $I/$name.b/test_verify > $I/$name.out 2>&1
  echo "    test_verify exit: $?"
  grep "^OUT" $I/$name.out | sed 's/^/      /'
}

echo "=== the two output public keys of the test's own fixed-key send, as the pinned tree"
echo "    derives them"
report pinned ""

echo
echo "=== and as a tree whose mask at silentpayments/main_impl.h:101 clears bit 520 as well"
echo "    derives them (hash_ser[0] &= 0x00 instead of 0x01)"
report changed '101s/hash_ser\[0\] \&= 0x01;/hash_ser[0] \&= 0x00;/'

echo
echo "=== are they the same bytes"
grep "^OUT" $I/pinned.out > $I/pinned.keys
grep "^OUT" $I/changed.out > $I/changed.keys
if diff $I/pinned.keys $I/changed.keys > /dev/null 2>&1; then
  echo "    yes -- the change made no difference to what is sent"
else
  echo "    no. The change moves both outputs of this send:"
  diff $I/pinned.keys $I/changed.keys | sed 's/^/      /'
  echo "    A sender on the changed tree and a sender on the pinned tree, given the same keys"
  echo "    and the same outpoint, pay to different addresses; a recipient scanning with one"
  echo "    of them does not find the other's output."
fi

echo
echo "=== and what the project's own test run says about the changed tree"
rm -rf $I/changed_plain; cp -a /work/pin $I/changed_plain
sed -i '101s/hash_ser\[0\] \&= 0x01;/hash_ser[0] \&= 0x00;/' \
  $I/changed_plain/p521/src/modules/silentpayments/main_impl.h
if (cd $I/changed_plain/p521 && make B=$I/cp.b CC=clang CFLAGS="-O2 -g" -j8 check \
     > $I/cp.check.log 2>&1); then
  echo "    make check: PASSED -- the change ships green"
  tail -3 $I/cp.check.log | sed 's/^/      /'
else
  echo "    make check: failed --"
  grep -m2 -i "CHECK FAILED\|Error" $I/cp.check.log | sed 's/^/      /'
fi

echo
echo "=== what this is and is not"
echo "    It is the cost of the missing vector: a one-bit change to a documented masking rule"
echo "    moves every address this send produces and the project's own test run does not"
echo "    notice. It is not a defect in the pinned library, which follows the rule its"
echo "    documentation states; nothing here says the pinned outputs are wrong."
echo "=== done"
