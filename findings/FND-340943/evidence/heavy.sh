#!/bin/bash
# Mutants of the packed66 P-521 key parser (src/secp521r1/p521/src/eckey_impl.h L23-39), each put to:
#  - test_bitcoin (all suites: pq_script_assets_tests runs pq_script_assets.json, p521_tests runs p521_schnorr_vectors.json)
#  - feature_p521_tapscript.py, feature_p2mr.py, feature_tapscript_c2.py
#  - the subtree's own test suite (src/secp521r1, its CMake, tests and noverify_tests)
# then the unmutated control. The file is restored and checked with cmp after each.
cd /work/pin
B=/work/build; SB=/work/secp-build
F=src/secp521r1/p521/src/eckey_impl.h
cp $F /tmp/eckey.orig
echo "== configure"
cmake -B $B -G Ninja -DCMAKE_BUILD_TYPE=RelWithDebInfo -DENABLE_WALLET=ON -DBUILD_DAEMON=ON -DBUILD_CLI=ON -DBUILD_GUI=OFF -DBUILD_TESTS=ON -DBUILD_BENCH=OFF -DBUILD_FUZZ_BINARY=OFF -DENABLE_IPC=OFF -DWITH_ZMQ=OFF > /work/logs/configure.log 2>&1 || { echo configure failed; tail -20 /work/logs/configure.log; exit 1; }
cmake -S src/secp521r1 -B $SB -G Ninja -DCMAKE_BUILD_TYPE=RelWithDebInfo -DSECP256K1_BUILD_TESTS=ON -DSECP256K1_BUILD_EXHAUSTIVE_TESTS=OFF -DSECP256K1_BUILD_BENCHMARK=OFF -DSECP256K1_BUILD_CTIME_TESTS=OFF > /work/logs/secp-configure.log 2>&1 || { echo secp configure failed; tail -20 /work/logs/secp-configure.log; }
round() { # label
  local l=$1
  echo "== $l: eckey_impl.h sha256 $(sha256sum $F | cut -c1-16)"
  if ! cmake --build $B -j 3 > /work/logs/build-$l.log 2>&1; then echo "  build failed: $(grep -m2 -E 'error' /work/logs/build-$l.log)"; return; fi
  timeout 3000 $B/bin/test_bitcoin > /work/tests/$l-unit.log 2>&1; echo "  test_bitcoin (all suites): exit $? $(grep -Eo 'No errors detected|[0-9]+ failures? (is|are) detected' /work/tests/$l-unit.log | head -1)"
  grep -E "error: in \"" /work/tests/$l-unit.log | sed -E 's/.*error: in "([^"]*)".*/    failing: \1/' | sort | uniq -c | head -8
  for t in feature_p521_tapscript.py feature_p2mr.py feature_tapscript_c2.py; do
    timeout 1800 python3 $B/test/functional/$t --tmpdir=/tmp/f-$l-$t > /work/tests/$l-$t.log 2>&1; rc=$?
    echo "  $t: exit $rc ($(grep -Eo 'Tests successful|Test failed|AssertionError.{0,120}' /work/tests/$l-$t.log | tail -1))"
    rm -rf /tmp/f-$l-$t
  done
  if cmake --build $SB -j 3 > /work/logs/secp-build-$l.log 2>&1; then
    for tb in tests noverify_tests; do
      bin=$(find $SB -type f -name "$tb" -perm -u+x | head -1)
      [ -z "$bin" ] && { echo "  subtree $tb: not built"; continue; }
      timeout 2400 $bin 4 > /work/tests/$l-secp-$tb.log 2>&1; echo "  subtree $tb (4 iterations): exit $? $(tail -1 /work/tests/$l-secp-$tb.log | cut -c1-120)"
    done
  else echo "  subtree build failed: $(grep -m2 error /work/logs/secp-build-$l.log)"; fi
}
mut() { # label perl-expr
  cp /tmp/eckey.orig $F; perl -0pi -e "$2" $F
  if cmp -s $F /tmp/eckey.orig; then echo "== $1: DID NOT APPLY"; return; fi
  diff /tmp/eckey.orig $F | sed 's/^/    /'
  round $1
}
# D1: a non-residue x is accepted (the on-curve check of the lift ignored; y is whatever the square root wrote)
mut D1-no-on-curve-check 's/    return p521_ge_set_xo_var\(elem, &x, y_odd\);\n\}\n\nstatic int p521_eckey_pubkey_serialize_packed/    (void)p521_ge_set_xo_var(elem, &x, y_odd);\n    elem->infinity = 0;\n    return 1;\n}\n\nstatic int p521_eckey_pubkey_serialize_packed/'
# D2: the reserved bits 6..1 are masked off instead of refused
mut D2-mask-reserved 's/    if \(\(pub66\[0\] & 0x7eU\) != 0\) \{\n        return 0;\n    \}\n//'
# D3: the reserved bits are folded into x (bits 527..521), the range check kept
mut D3-fold-reserved-range-checked 's/    if \(\(pub66\[0\] & 0x7eU\) != 0\) \{\n        return 0;\n    \}\n//; s/xbuf\[0\] = pub66\[0\] & 0x01U;/xbuf[0] = pub66[0] \& 0x7fU;/'
# D4: folded and reduced mod p instead of range-checked (x + k*2^521 read as x + k)
mut D4-fold-reserved-reduced 's/    if \(\(pub66\[0\] & 0x7eU\) != 0\) \{\n        return 0;\n    \}\n//; s/xbuf\[0\] = pub66\[0\] & 0x01U;\n    memcpy\(xbuf \+ 1, pub66 \+ 1, 65\);\n    if \(!p521_fe_set_bytes_limit\(&x, xbuf\)\) \{\n        return 0;\n    \}/xbuf[0] = pub66[0] \& 0x01U;\n    memcpy(xbuf + 1, pub66 + 1, 65);\n    if (!p521_fe_set_bytes_limit(\&x, xbuf)) {\n        return 0;\n    }\n    { p521_fe k; unsigned char kb[66] = {0}; kb[65] = (pub66[0] >> 1) \& 0x3fU; p521_fe_set_bytes_limit(\&k, kb); p521_fe_add(\&x, \&k); p521_fe_normalize_var(\&x); }/'
cp /tmp/eckey.orig $F
round control
cmp $F /tmp/eckey.orig && echo "eckey_impl.h restored"
