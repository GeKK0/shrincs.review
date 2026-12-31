#!/bin/sh
# fixcheck.c against a fresh clone of the pin, as pinned and with mutant M7, both layouts where
# they apply, with VERIFY. Written for this lease.
rm -rf /tmp/fresh3 && git clone -q /work/pin /tmp/fresh3 2>/dev/null && cd /tmp/fresh3 && git checkout -q 5576d1da62415864b2046e0e208ad63f89d95258 && cd p521
run() { for v in "" -DUSE_FORCE_WIDEMUL_INT64; do gcc -O2 -DVERIFY $v -Iinclude -Isrc -I../src /work/repro/fixcheck.c src/precomputed_ecmult.c src/precomputed_ecmult_gen.c -o /tmp/fc && echo "$1 ${v:-9x58}: $(/tmp/fc | tail -1)"; done; }
run "as pinned"
sed -i '56s/(int)(t\[20\] == P521_FE_TOPM) & (int)(m == P521_FE_M)/(int)(m == P521_FE_M)/' src/field_21x25_impl.h
run "M7"
git checkout -q src/field_21x25_impl.h
