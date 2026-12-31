#!/bin/sh
# Variants: the same gap looked for at every other equality term of the p tests and zero tests of
# the two field files (top-limb and low-limb), one mutant each, the term removed, graded by make check-tests in its own layout (9x58 default,
# 21x25 forced) and by bounded.c; the 9x58 normalize term (M2) and the 9x58 zero-test and
# set_bytes_limit terms (M4, M5) are in mutants.out. Written for this lease.
cd /work/pin/p521
mut() { id=$1; f=src/$2; ln=$3; from=$4; to=$5; what=$6
  cp $f /tmp/o.h; sum=$(sha256sum < $f)
  sed -n "${ln}p" $f | grep -qF -- "$from" || { echo "$id: line $ln of $2 does not have the text"; return; }
  python3 -c "import sys; p,ln,a,b=sys.argv[1],int(sys.argv[2]),sys.argv[3],sys.argv[4]; L=open(p).read().split(chr(10)); L[ln-1]=L[ln-1].replace(a,b,1); open(p,'w').write(chr(10).join(L))" "$f" "$ln" "$from" "$to"
  D=""; case $2 in field_21x25*) D="-DUSE_FORCE_WIDEMUL_INT64";; esac
  rm -rf /tmp/vb; t=$(make -s B=/tmp/vb CFLAGS="-O2 $D" check-tests > /tmp/vt.log 2>&1 && echo pass || echo "FAIL ($(grep -m1 -E 'test condition failed' /tmp/vt.log | cut -c1-80))")
  cc -O2 $D -Iinclude -Isrc -I../src /work/repro/bounded.c src/precomputed_ecmult.c src/precomputed_ecmult_gen.c -o /tmp/vbd 2>/dev/null && bc=$(/tmp/vbd | head -1 | grep -o 'wrong [0-9]*\|BAD' | head -1)
  cp /tmp/o.h $f; [ "$(sha256sum < $f)" = "$sum" ] || echo "RESTORE FAILED $f"
  echo "$id ($what, $2 L$ln): make check-tests $t; bounded: $bc"
}
mut V1 field_21x25_impl.h 126 "& (int)(t[20] == P521_FE_TOPM)" "" "21x25 normalizes_to_zero: top-limb term"
mut V2 field_21x25_impl.h 196 "& (int)(r->n[20] == P521_FE_TOPM)" "" "21x25 set_bytes_limit: top-limb term"
mut V3 field_21x25_impl.h 98 "(t[20] == P521_FE_TOPM) && " "" "21x25 normalize_var: top-limb term"
mut V4 field_9x58_impl.h 121 "(t8 == P521_FE_TOPM) && " "" "9x58 normalize_var: top-limb term"
mut V5 field_21x25_impl.h 56 "& (int)(m == P521_FE_M)" "" "21x25 normalize: low-limb term, M6 again"
mut V6 field_21x25_impl.h 98 " && (m == P521_FE_M)" "" "21x25 normalize_var: low-limb term"
mut V7 field_9x58_impl.h 121 " && (m == P521_FE_M)" "" "9x58 normalize_var: low-limb term"
mut V8 field_21x25_impl.h 126 "(int)(z1 == P521_FE_M) & " "" "21x25 normalizes_to_zero: low-limb term"
mut V9 field_9x58_impl.h 156 "(int)(z1 == P521_FE_M) & " "" "9x58 normalizes_to_zero: low-limb term"
mut V10 field_21x25_impl.h 196 "(int)(all == P521_FE_M) & " "" "21x25 set_bytes_limit: low-limb term"
mut V11 field_9x58_impl.h 269 "(int)(all == P521_FE_M) & " "" "9x58 set_bytes_limit: low-limb term"
