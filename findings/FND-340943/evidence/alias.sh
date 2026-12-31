#!/bin/bash
# Builds alias.c against two copies of the pinned src/secp521r1 tree (pristine files from the pinned commit, and the
# same with the D4 fold-and-reduce mutant of eckey_impl.h), the way src/crypto/p521/CMakeLists.txt does.
set -e
R=/work/repro; T=/tmp/alias; rm -rf $T; mkdir -p $T
for v in pinned d4 d1b; do
  cp -r /work/pin/src/secp521r1 $T/$v
  # take the two files heavy jobs may mutate from the pinned commit's blobs, saved beforehand in $R/blobs
  cp $R/blobs/eckey_impl.h $T/$v/p521/src/eckey_impl.h; cp $R/blobs/p521_impl.h $T/$v/p521/src/p521_impl.h
done
perl -0pi -e 's/    if \(\(pub66\[0\] & 0x7eU\) != 0\) \{\n        return 0;\n    \}\n//; s/xbuf\[0\] = pub66\[0\] & 0x01U;\n    memcpy\(xbuf \+ 1, pub66 \+ 1, 65\);\n    if \(!p521_fe_set_bytes_limit\(&x, xbuf\)\) \{\n        return 0;\n    \}/xbuf[0] = pub66[0] \& 0x01U;\n    memcpy(xbuf + 1, pub66 + 1, 65);\n    if (!p521_fe_set_bytes_limit(\&x, xbuf)) {\n        return 0;\n    }\n    { p521_fe k; unsigned char kb[66] = {0}; kb[65] = (pub66[0] >> 1) \& 0x3fU; p521_fe_set_bytes_limit(\&k, kb); p521_fe_add(\&x, \&k); p521_fe_normalize_var(\&x); }/' $T/d4/p521/src/eckey_impl.h
perl -0pi -e 's/    return p521_ge_set_xo_var\(elem, &x, y_odd\);\n\}\n\nstatic int p521_eckey_pubkey_serialize_packed/    (void)p521_ge_set_xo_var(elem, &x, y_odd);\n    elem->infinity = 0;\n    return 1;\n}\n\nstatic int p521_eckey_pubkey_serialize_packed/' $T/d1b/p521/src/eckey_impl.h
perl -0pi -e 's/    p521_ge_set_xy\(ge, &x, &y\);\n    ARG_CHECK\(p521_ge_is_valid_var\(ge\)\);\n    return 1;/    p521_ge_set_xy(ge, \&x, \&y);\n    return 1;/' $T/d1b/p521/src/p521_impl.h
echo "d1b diff lines: $(diff -r $T/pinned/p521/src $T/d1b/p521/src | grep -c '^[<>]')"
echo "pinned copy differs from blob: $(cmp -s $T/pinned/p521/src/eckey_impl.h $R/blobs/eckey_impl.h && echo no || echo yes); d4 diff lines: $(diff $T/pinned/p521/src/eckey_impl.h $T/d4/p521/src/eckey_impl.h | grep -c '^[<>]')"
for v in pinned d4 d1b; do
  D=$T/$v
  for u in secp521r1.c precomputed_ecmult.c precomputed_ecmult_gen.c; do
    cc -O1 -w -c -DECMULT_WINDOW_SIZE=13 -DENABLE_MODULE_EXTRAKEYS -DENABLE_MODULE_SCHNORRSIG -DSECP521R1_STATIC \
      -I$D/p521/src -I$D/src -I$D/p521/include -o $T/$v-$u.o $D/p521/src/$u
  done
  cc -O1 -DLIBNAME="\"$v\"" -DSECP521R1_STATIC -I$D/p521/include -o $T/alias-$v $R/alias.c $T/$v-*.o
  $T/alias-$v
done
