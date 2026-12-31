#!/bin/bash
# The pinned library's own tests, natively (gcc, aarch64): make check-tests on the default backend (9x58, int128),
# on 21x25 (-DUSE_FORCE_WIDEMUL_INT64) and on 9x58 with the portable int128 struct
# (-DUSE_FORCE_WIDEMUL_INT128_STRUCT, the backend the m68k build uses), each from a copy of the pinned tree in /tmp.
P=/work/pin; R=/work/repro; : > $R/tests-pinned.out
echo "toolchain: $(gcc --version | head -1); $(uname -m)" >> $R/tests-pinned.out
for be in "" -DUSE_FORCE_WIDEMUL_INT64 -DUSE_FORCE_WIDEMUL_INT128_STRUCT; do
  rm -rf /tmp/pt && cp -r $P /tmp/pt
  ( cd /tmp/pt/p521 && make -j3 B=/tmp/bt CFLAGS="-O2 $be" check-tests > /tmp/pt.log 2>&1; echo "backend ${be:-default (9x58)}: make check-tests exit $?"; grep -E "PASSED|passed|FAIL" /tmp/pt.log | tail -4 | sed 's/^/  /' ) >> $R/tests-pinned.out 2>&1
  rm -rf /tmp/bt /tmp/pt
done
cat $R/tests-pinned.out
