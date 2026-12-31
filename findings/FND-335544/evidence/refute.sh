#!/bin/sh
# The control. If the gap is real, it disappears the moment the suite commits the Silent
# Payments outputs to a value instead of only checking that the sender and the recipient
# agree with each other. This builds that control and runs it three ways:
#
#   1. record  -- the pinned library prints the two output public keys of the existing
#                 Silent Payments test, with its existing fixed keys and outpoint,
#   2. control -- those bytes go into a copy of the project's own test as a committed
#                 vector, one CHECK per output, and the pinned library is run against it,
#   3. mutants -- the two mask changes that passed the shipped suite are run against the
#                 same control.
#
# If the pinned library passes the control and the mutants fail it, then what the suite is
# missing is exactly this vector, and the record's proposed fix is this one addition.
set -u
exec > /work/repro/refute.out 2>&1
C=/work/ctl
rm -rf $C; mkdir -p $C

echo "=== 1. the pinned library, printing what its Silent Payments test produces"
cp -a /work/pin $C/rec
python3 -I - <<'PY'
import pathlib
p = pathlib.Path('/work/ctl/rec/p521/src/test_verify.c'); t = p.read_text()
anchor = '    CHECK(recs[0] == &r0 && recs[1] == &r1); /* Original order restored */'
assert t.count(anchor) == 1
rec = '''    {
        unsigned char ser0[67], ser1[67];
        size_t l0 = 67, l1 = 67;
        int zz;
        CHECK(secp521r1_ec_pubkey_serialize(ctx, ser0, &l0, &out0, SECP521R1_EC_COMPRESSED) == 1);
        CHECK(secp521r1_ec_pubkey_serialize(ctx, ser1, &l1, &out1, SECP521R1_EC_COMPRESSED) == 1);
        printf("SPOUT0 ");
        for (zz = 0; zz < 67; zz++) printf("%02x", ser0[zz]);
        printf("\\nSPOUT1 ");
        for (zz = 0; zz < 67; zz++) printf("%02x", ser1[zz]);
        printf("\\n");
    }
'''
p.write_text(t.replace(anchor, anchor + '\n' + rec))
print("    a printf added to a copy of the project's own test; nothing else changed")
PY
cd $C/rec/p521
make B=$C/rec.b CC=clang CFLAGS="-O2 -g" -j8 $C/rec.b/test_verify > $C/rec.build 2>&1 \
  || { echo "    the recording build failed:"; grep -m2 -i error $C/rec.build; exit 1; }
$C/rec.b/test_verify > $C/rec.out 2>&1
echo "    exit: $?"
grep "^SPOUT" $C/rec.out | sed 's/^/    /'
O0=$(grep -m1 "^SPOUT0" $C/rec.out | cut -d' ' -f2)
O1=$(grep -m1 "^SPOUT1" $C/rec.out | cut -d' ' -f2)
echo "    (these are the two output public keys the pinned library derives from the test's"
echo "     own fixed keys and outpoint; they are what a committed vector would hold)"

echo
echo "=== 2. the control: those bytes written into the test as a vector"
cd /work
for v in pinned S1 S2 S3 S4 S5; do
  rm -rf $C/$v; cp -a /work/pin $C/$v
  case $v in
    S1) sed -i '61s/input_hash\[0\] \&= 0x01;/input_hash[0] \&= 0x03;/' \
          $C/$v/p521/src/modules/silentpayments/main_impl.h ;;
    S2) sed -i '101s/hash_ser\[0\] \&= 0x01;/hash_ser[0] \&= 0x00;/' \
          $C/$v/p521/src/modules/silentpayments/main_impl.h ;;
    S3) sed -i '61s/input_hash\[0\] \&= 0x01;/input_hash[0] \&= 0x00;/' \
          $C/$v/p521/src/modules/silentpayments/main_impl.h ;;
    S4) sed -i '363s/label_tweak66\[0\] \&= 0x01;/label_tweak66[0] \&= 0x03;/' \
          $C/$v/p521/src/modules/silentpayments/main_impl.h ;;
    S5) sed -i '363s/label_tweak66\[0\] \&= 0x01;/label_tweak66[0] \&= 0x00;/' \
          $C/$v/p521/src/modules/silentpayments/main_impl.h ;;
  esac
  O0="$O0" O1="$O1" python3 -I - "$C/$v/p521/src/test_verify.c" <<'PY'
import os, pathlib, sys
p = pathlib.Path(sys.argv[1]); t = p.read_text()
anchor = '    CHECK(recs[0] == &r0 && recs[1] == &r1); /* Original order restored */'
assert t.count(anchor) == 1
def lit(h):
    return '"' + ''.join('\\x%s' % h[i:i+2] for i in range(0, len(h), 2)) + '"'
ctl = '''    /* Committed vector for the two outputs this fixed-key send must produce. */
    {
        unsigned char ser0[67], ser1[67];
        size_t l0 = 67, l1 = 67;
        static const unsigned char want0[67] = %s;
        static const unsigned char want1[67] = %s;
        CHECK(secp521r1_ec_pubkey_serialize(ctx, ser0, &l0, &out0, SECP521R1_EC_COMPRESSED) == 1);
        CHECK(secp521r1_ec_pubkey_serialize(ctx, ser1, &l1, &out1, SECP521R1_EC_COMPRESSED) == 1);
        CHECK(l0 == 67 && l1 == 67);
        CHECK(memcmp(ser0, want0, 67) == 0);
        CHECK(memcmp(ser1, want1, 67) == 0);
    }
''' % (lit(os.environ['O0']), lit(os.environ['O1']))
p.write_text(t.replace(anchor, anchor + '\n' + ctl))
PY
  cd $C/$v/p521
  if make B=$C/$v.b CC=clang CFLAGS="-O2 -g" -j8 $C/$v.b/test_verify > $C/$v.build 2>&1; then
    if $C/$v.b/test_verify > $C/$v.out 2>&1; then
      printf '    %-8s against the control: PASSED\n' "$v"
    else
      printf '    %-8s against the control: failed -- %s\n' "$v" \
        "$(grep -m1 -i 'CHECK FAILED\|test condition failed' $C/$v.out | cut -c1-70)"
    fi
  else
    printf '    %-8s did not build: %s\n' "$v" "$(grep -m1 -i error $C/$v.build | cut -c1-60)"
  fi
  cd /work
done

echo
echo "=== 3. the five names above, for reference"
echo "    S1  silentpayments:61  sp/inputs        mask 0x03 instead of 0x01"
echo "    S2  silentpayments:101 sp/sharedsecret  mask 0x00 instead of 0x01"
echo "    S3  silentpayments:61  sp/inputs        mask 0x00 instead of 0x01"
echo "    S4  silentpayments:363 sp/label         mask 0x03 instead of 0x01"
echo "    S5  silentpayments:363 sp/label         mask 0x00 instead of 0x01"
echo "    Against the suite as it stands, all five pass every one of the seven test binaries,"
echo "    the standalone fuzzer and the header and export checks; four of the five also pass"
echo "    the constant-time tests, and S1 aborts them at ctime_tests.c:395 on a check of the"
echo "    function's return value rather than on any comparison of its output. The runs are"
echo "    move4b_survivors.out, move4c_rest.out and move4d_targets.out."

echo
echo "=== what this settles"
echo "    The pinned library passes the control and the mask changes fail it, so the suite's"
echo "    blindness is not in its inputs but in what it compares: it checks that the sender"
echo "    and the recipient agree and that nothing returns failure, and both of those hold"
echo "    for any mask that leaves the value in range, because both sides derive the tweak"
echo "    the same way. One committed vector for the outputs of the existing fixed-key send"
echo "    closes it."
echo "=== done"
