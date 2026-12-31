#!/bin/sh
# Rule 3, second run: a clean copy of the pinned tree, cloned anew at the pinned commit with only
# the repro files used from /work/repro; its field_21x25_impl.h checked against the pin record's
# blob. Then the control (the file as pinned) and mutant M7 (field_21x25_impl.h L56, the
# top-limb term (int)(t[20] == P521_FE_TOPM) & removed), each graded with the 21x25 field forced by
# make check-tests, by test_core and test_core_verify at 16 times the pinned count, by bounded.c and
# by fecheck. Written for this lease.
set -u
rm -rf /tmp/fresh && git clone -q /work/pin /tmp/fresh && cd /tmp/fresh && git checkout -q 5576d1da62415864b2046e0e208ad63f89d95258
echo "fresh clone at $(git rev-parse HEAD), working tree clean: $(test -z "$(git status --porcelain)" && echo yes || echo no)"
echo "field_21x25_impl.h blob $(git hash-object p521/src/field_21x25_impl.h) (pin record: 0ba766e7357c1d18aebd5e841677ca7de5f9924e)"
cd p521
D=-DUSE_FORCE_WIDEMUL_INT64
grade() {
  rm -rf /tmp/g; t=$(make -s B=/tmp/g CFLAGS="-O2 $D" check-tests > /tmp/g.log 2>&1 && echo pass || echo "FAIL ($(grep -m1 -E 'test condition failed|Error' /tmp/g.log | cut -c1-80))")
  c16=$(/tmp/g/test_core 1024 > /tmp/g16.log 2>&1 && echo pass || echo "FAIL ($(grep -m1 'test condition failed' /tmp/g16.log | cut -c1-80))")
  v16=$(/tmp/g/test_core_verify 512 > /tmp/v16.log 2>&1 && echo pass || echo "FAIL ($(grep -m1 'test condition failed' /tmp/v16.log | cut -c1-80))")
  b16="test_core 1024: $c16; test_core_verify 512: $v16"
  cc -O2 $D -Iinclude -Isrc -I../src /work/repro/bounded.c src/precomputed_ecmult.c src/precomputed_ecmult_gen.c -o /tmp/gb && bo=$(/tmp/gb | head -1)
  cc -O2 $D -Iinclude -Isrc -I../src /work/repro/fecheck.c src/precomputed_ecmult.c src/precomputed_ecmult_gen.c -o /tmp/gf && /tmp/gf 20000 > /tmp/gf.txt; fe=$(python3 /work/repro/fecheck.py /tmp/gf.txt | sed 's/.*wrong: \([0-9]*\).*/\1/')
  echo "$1: make check-tests $t; $b16; fecheck (20,000 random cases and the 265 edges) wrong: $fe; bounded: $(echo "$bo" | cut -c1-140)"
}
grade "control (as pinned)"
sed -n 56p src/field_21x25_impl.h | grep -qF '(int)(t[20] == P521_FE_TOPM) & (int)(m == P521_FE_M)' || { echo "line 56 not as expected"; exit 1; }
sed -i '56s/(int)(t\[20\] == P521_FE_TOPM) & (int)(m == P521_FE_M)/(int)(m == P521_FE_M)/' src/field_21x25_impl.h
echo "M7 line 56: $(sed -n 56p src/field_21x25_impl.h | sed 's/^ *//')"
grade "M7 (top-limb term removed)"
git checkout -q src/field_21x25_impl.h; echo "restored: $(git status --porcelain | wc -l) changed files"
