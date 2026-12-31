#!/bin/sh
# Move 4: one-line mutants of the equality terms against P521_FE_M and P521_FE_TOPM, each graded
# by the pin's own tests (make check-tests, a fresh build directory per mutant) and by fecheck
# (fecheck.py on 3000 random cases plus the edges) and by bounded.c, for the layout the mutant is in. The file is
# restored from a copy after each mutant and its SHA-256 checked. Written for this lease.
cd /work/pin/p521
mut() { # id file line from to what
  id=$1; f=src/$2; ln=$3; from=$4; to=$5; what=$6
  cp $f /tmp/orig.h; sum=$(sha256sum < $f)
  sed -n "${ln}p" $f | grep -qF -- "$from" || { echo "$id: line $ln of $2 does not have the text; skipped"; return; }
  python3 - "$f" "$ln" "$from" "$to" <<'PY'
import sys
p, ln, a, b = sys.argv[1], int(sys.argv[2]), sys.argv[3], sys.argv[4]
L = open(p).read().split("\n"); L[ln - 1] = L[ln - 1].replace(a, b, 1); open(p, "w").write("\n".join(L))
PY
  D=""; case $2 in field_21x25*) D="-DUSE_FORCE_WIDEMUL_INT64";; esac
  rm -rf /tmp/mb; t=$(make -s B=/tmp/mb CFLAGS="-O2 $D" check-tests > /tmp/mt.log 2>&1 && echo pass || echo "FAIL ($(grep -m1 -iE 'fail|error|abort|assert' /tmp/mt.log | cut -c1-90))")
  cc -O2 $D -Iinclude -Isrc -I../src /work/repro/fecheck.c src/precomputed_ecmult.c src/precomputed_ecmult_gen.c -o /tmp/fm 2>/dev/null && /tmp/fm 3000 > /tmp/fm.txt; fc=$(python3 /work/repro/fecheck.py /tmp/fm.txt | sed 's/.*wrong: \([0-9]*\).*/\1/')
  cc -O2 $D -Iinclude -Isrc -I../src /work/repro/bounded.c src/precomputed_ecmult.c src/precomputed_ecmult_gen.c -o /tmp/bm 2>/dev/null && bc=$(/tmp/bm | head -1 | sed 's/.*wrong \([0-9]*\).*/\1/') || bc="did not build"
  cp /tmp/orig.h $f; [ "$(sha256sum < $f)" = "$sum" ] || echo "RESTORE FAILED $f"
  echo "$id ($what): tests $t; fecheck wrong results: $fc; bounded wrong results: $bc"
}
rm -rf /tmp/mb; echo "baseline 9x58: tests $(make -s B=/tmp/mb CFLAGS=-O2 check-tests > /tmp/mt.log 2>&1 && echo pass || echo FAIL)"
rm -rf /tmp/mb; echo "baseline 21x25: tests $(make -s B=/tmp/mb CFLAGS='-O2 -DUSE_FORCE_WIDEMUL_INT64' check-tests > /tmp/mt.log 2>&1 && echo pass || echo FAIL)"
mut M1 field_9x58_impl.h 64 "& (int)(m == P521_FE_M)" "" "normalize: the low-limb term dropped, p no longer reduced"
mut M2 field_9x58_impl.h 64 "(int)(t8 == P521_FE_TOPM) &" "" "normalize: the top-limb term dropped"
mut M3 field_9x58_impl.h 64 "(int)(t8 == P521_FE_TOPM) & (int)(m == P521_FE_M)" "(int)(t8 == P521_FE_TOPM) && (int)(m == P521_FE_M)" "normalize: & made && (same value, short-circuit)"
mut M4 field_9x58_impl.h 156 "& (int)(t8 == P521_FE_TOPM)" "" "normalizes_to_zero: the top-limb term of the p test dropped"
mut M5 field_9x58_impl.h 269 "& (int)(r->n[8] == P521_FE_TOPM)" "" "set_bytes_limit: the top-limb term of the p test dropped"
mut M6 field_21x25_impl.h 56 "& (int)(m == P521_FE_M)" "" "21x25 normalize: the low-limb term dropped"
mut M7 field_21x25_impl.h 56 "(int)(t[20] == P521_FE_TOPM) &" "" "21x25 normalize: the top-limb term dropped"
