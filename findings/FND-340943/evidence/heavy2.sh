#!/bin/bash
# D1b: a decoder with no on-curve check at all: the lift's square-root failure ignored in the packed66 parser
# (eckey_impl.h L38) AND the curve-equation ARG_CHECK of secp521r1_pubkey_load (p521_impl.h L280) removed,
# so that only the expected verdicts of the vectors and tests can tell. Then the unmutated control the same way.
# Unit suites are run one by one (pq_script_assets_tests, p521_tests, then the whole suite) with short timeouts.
cd /work/pin
B=/work/build; SB=/work/secp-build
E=src/secp521r1/p521/src/eckey_impl.h; I=src/secp521r1/p521/src/p521_impl.h
cp $E /tmp/e.orig; cp $I /tmp/i.orig
round() {
  local l=$1
  echo "== $l: eckey_impl.h $(sha256sum $E | cut -c1-16), p521_impl.h $(sha256sum $I | cut -c1-16)"
  cmake --build $B -j 3 > /work/logs/build-$l.log 2>&1 || { echo "  build failed: $(grep -m2 error /work/logs/build-$l.log)"; return; }
  for s in pq_script_assets_tests p521_tests; do
    timeout 900 $B/bin/test_bitcoin --run_test=$s > /work/tests/$l-$s.log 2>&1; rc=$?
    echo "  test_bitcoin --run_test=$s: exit $rc $(grep -Eo 'No errors detected|[0-9]+ failures? (is|are) detected|fatal error.{0,80}' /work/tests/$l-$s.log | head -1)"
    grep -E 'error: in "|check .* has failed' /work/tests/$l-$s.log | head -4 | cut -c1-220 | sed 's/^/      /'
  done
  timeout 2400 $B/bin/test_bitcoin > /work/tests/$l-unit.log 2>&1; echo "  test_bitcoin (all suites): exit $? $(grep -Eo 'No errors detected|[0-9]+ failures? (is|are) detected' /work/tests/$l-unit.log | head -1)"
  for t in feature_p521_tapscript.py feature_p2mr.py feature_tapscript_c2.py; do
    timeout 1800 python3 $B/test/functional/$t --tmpdir=/tmp/g-$l-$t > /work/tests/$l-$t.log 2>&1; rc=$?
    echo "  $t: exit $rc ($(grep -Eo 'Tests successful|Test failed|AssertionError.{0,160}' /work/tests/$l-$t.log | tail -1))"
    rm -rf /tmp/g-$l-$t
  done
  if cmake --build $SB -j 3 > /work/logs/secp-build-$l.log 2>&1; then
    for tb in tests noverify_tests; do
      bin=$(find $SB -type f -name "$tb" -perm -u+x | head -1)
      [ -z "$bin" ] && { echo "  subtree $tb: not built"; continue; }
      timeout 1500 $bin 4 > /work/tests/$l-secp-$tb.log 2>&1; echo "  subtree $tb (4 iterations): exit $? $(tail -2 /work/tests/$l-secp-$tb.log | tr '\n' ' ' | cut -c1-200)"
    done
  else echo "  subtree build failed"; fi
}
perl -0pi -e 's/    return p521_ge_set_xo_var\(elem, &x, y_odd\);\n\}\n\nstatic int p521_eckey_pubkey_serialize_packed/    (void)p521_ge_set_xo_var(elem, &x, y_odd);\n    elem->infinity = 0;\n    return 1;\n}\n\nstatic int p521_eckey_pubkey_serialize_packed/' $E
perl -0pi -e 's/    p521_ge_set_xy\(ge, &x, &y\);\n    ARG_CHECK\(p521_ge_is_valid_var\(ge\)\);\n    return 1;/    p521_ge_set_xy(ge, \&x, \&y);\n    return 1;/' $I
if cmp -s $E /tmp/e.orig || cmp -s $I /tmp/i.orig; then echo "mutant did not apply"; else diff /tmp/e.orig $E | sed 's/^/    /'; diff /tmp/i.orig $I | sed 's/^/    /'; round D1b-no-on-curve-anywhere; fi
cp /tmp/e.orig $E; cp /tmp/i.orig $I
round control2
cmp $E /tmp/e.orig && cmp $I /tmp/i.orig && echo "eckey_impl.h and p521_impl.h restored"
