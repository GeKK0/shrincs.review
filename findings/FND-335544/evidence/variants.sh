#!/bin/sh
# Variants. The pattern is: a 66-byte hash output cut down to a 521-bit value, where the
# cutting is checked by nothing that commits the result to a number. This runs the same
# one-bit experiment at every 66-byte site in the pin, grouped by what the site does with the
# bytes, and -- separately labelled -- at the three sites that squeeze 130 bytes instead.
#
# For a site that folds all 528 bits, the change is to mask the excess bits away at that one
# site, which is the other answer to the question. For the site that uses the bytes as an XOR
# mask, it is to mask the same bits of that mask. For the three sites that already mask, it
# is to the mask itself. A site whose test notices is a site the project pins.
set -u
exec > /work/repro/variants.out 2>&1
V=/work/var
rm -rf $V; mkdir -p $V

try() { # name, file, sed program, description
  name=$1; file=$2; prog=$3; desc=$4
  rm -rf $V/$name; cp -a /work/pin $V/$name
  sed -i "$prog" $V/$name/$file
  if diff -q /work/pin/$file $V/$name/$file > /dev/null; then
    printf '  %-20s %-44s %s\n' "$name" "$desc" "NOT APPLIED (the pinned text did not match)"
    return
  fi
  cd $V/$name/p521
  if ! make B=$V/$name.b CC=clang CFLAGS="-O2 -g" -j8 $V/$name.b/test_verify $V/$name.b/test_core \
       > $V/$name.build 2>&1; then
    printf '  %-20s %-44s %s\n' "$name" "$desc" "DID NOT BUILD -- not a measurement"
    grep -m2 -i "error" $V/$name.build | sed 's/^/        /'
    cd /work; return
  fi
  tv=noticed; tc=noticed
  $V/$name.b/test_verify > $V/$name.tv 2>&1 && tv="NOT NOTICED"
  $V/$name.b/test_core 32 > $V/$name.tc 2>&1 && tc="NOT NOTICED"
  printf '  %-20s %-44s test_verify: %-12s test_core: %s\n' "$name" "$desc" "$tv" "$tc"
  if [ "$tv" = "NOT NOTICED" ]; then
    echo "        ^ this site's handling of those bits is pinned by neither test"
  else
    echo "        test_verify says: $(grep -m1 -i 'CHECK FAILED\|test condition failed' $V/$name.tv | cut -c1-70)"
  fi
  cd /work
}

echo "=== group A: the six 66-byte sites that fold all 528 bits"
echo "    (each change inserts one line, x[0] &= 0x01, at that call site alone, so the site"
echo "     masks the excess bits instead of folding them -- the other answer to the question)"
printf '  %-20s %-44s %s\n' "site" "change" "outcome"
try chal   "p521/src/p521_impl.h" \
  '851a\    buf[0] \&= 0x01;' "p521_impl.h:851 schnorr/challenge"
try nonce  "p521/src/modules/schnorrsig/main_impl.h" \
  '55a\    nonce_buf[0] \&= 0x01;' "schnorrsig:55 schnorr/nonce"
try adapt  "p521/src/modules/schnorrsig/main_impl.h" \
  '158a\    nonce_buf[0] \&= 0x01;' "schnorrsig:158 schnorr/adaptor/nonce"
try mu_n   "p521/src/modules/musig/session_impl.h" \
  '401a\        buf[0] \&= 0x01;' "musig/session:401 musig nonce (out of task scope)"
try mu_b   "p521/src/modules/musig/session_impl.h" \
  '554a\    b_buf[0] \&= 0x01;' "musig/session:554 musig/binding (out of task scope)"
try mu_w   "p521/src/modules/musig/keyagg_impl.h" \
  '68a\        buf[0] \&= 0x01;' "musig/keyagg:68 musig/weight (out of task scope)"

echo
echo "=== group B: the one 66-byte site that uses the bytes as an XOR mask and reduces nothing"
try aux    "p521/src/modules/schnorrsig/main_impl.h" \
  '21a\    mask[0] \&= 0x01;' "schnorrsig:21 schnorr/aux, mask byte 0 cleared"

echo
echo "=== group C: the three 66-byte sites that already mask, one bit either way"
try sp_in_03 "p521/src/modules/silentpayments/main_impl.h" \
  '61s/input_hash\[0\] \&= 0x01;/input_hash[0] \&= 0x03;/' "silentpayments:61 sp/inputs, mask 0x03"
try sp_in_00 "p521/src/modules/silentpayments/main_impl.h" \
  '61s/input_hash\[0\] \&= 0x01;/input_hash[0] \&= 0x00;/' "silentpayments:61 sp/inputs, mask 0x00"
try sp_ss_03 "p521/src/modules/silentpayments/main_impl.h" \
  '101s/hash_ser\[0\] \&= 0x01;/hash_ser[0] \&= 0x03;/' "silentpayments:101 sp/sharedsecret, 0x03"
try sp_ss_00 "p521/src/modules/silentpayments/main_impl.h" \
  '101s/hash_ser\[0\] \&= 0x01;/hash_ser[0] \&= 0x00;/' "silentpayments:101 sp/sharedsecret, 0x00"
try sp_lb_03 "p521/src/modules/silentpayments/main_impl.h" \
  '363s/label_tweak66\[0\] \&= 0x01;/label_tweak66[0] \&= 0x03;/' "silentpayments:363 sp/label, mask 0x03"
try sp_lb_00 "p521/src/modules/silentpayments/main_impl.h" \
  '363s/label_tweak66\[0\] \&= 0x01;/label_tweak66[0] \&= 0x00;/' "silentpayments:363 sp/label, mask 0x00"

echo
echo "=== group D: the three sites that squeeze 130 bytes, not 66, shown for comparison only"
echo "    (these are not sites of the question; they are included because the same kind of"
echo "     change can be made to them and their outcome says how the rest of the tree behaves)"
try hd_m   "p521/src/modules/hd/main_impl.h" \
  '63a\    stream[0] \&= 0x01;' "hd:63 hd/master, 130-byte squeeze"
try hd_cp  "p521/src/modules/hd/main_impl.h" \
  '179a\    stream[0] \&= 0x01;' "hd:179 hd/normal and hd/hardened, 130 bytes"
try hd_cx  "p521/src/modules/hd/main_impl.h" \
  '234a\    stream[0] \&= 0x01;' "hd:234 hd/normal from an xpub, 130 bytes"

echo
echo "=== which modules the project commits to a vector at all"
echo "    p521/vectors holds:"
ls /work/pin/p521/vectors/ | sed 's/^/      /'
echo "    and in its Roasbeef directory:"
ls /work/pin/p521/vectors/roasbeef_packed66/ | sed 's/^/      /'
echo "    (p521/vectors/wycheproof holds ECDH and ECDSA JSON, and SOURCE names the origin)"
echo "    the vector symbols compiled into the test data header:"
grep -o "p521_rv_[a-z0-9_]*" /work/pin/p521/src/testdata/roasbeef_vectors.h | sort -u | sed 's/^/      /'
echo "    lines of that header naming silent payments:"
grep -ci "silentpayment\|sp_" /work/pin/p521/src/testdata/roasbeef_vectors.h | sed 's/^/      /'
echo "    and whether the project's own reference implementation covers the module:"
grep -c "silentpayment\|sp_inputs\|sp/label\|sp/sharedsecret" /work/pin/p521/tools/reference.py \
  | sed 's/^/      mentions in tools\/reference.py: /'
echo "=== done"
