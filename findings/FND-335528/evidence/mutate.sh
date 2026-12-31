#!/bin/sh
# Mutants of the 0xc2 validation-weight code (src/script/interpreter.cpp), each built into the full build and
# run against the pinned unit tests and functional tests that touch the budget. Usage: mutate.sh NAME
# (NAME = none for the unmodified pin). The source file is restored after each run.
set -u
NAME=$1
SRC=/work/up/src/script/interpreter.cpp
B=/work/build/full
cp $SRC /work/build/interpreter.cpp.orig
T=/work/up/src/test/large_stack_item_tests.cpp
cp $T /work/build/lsi.orig
[ -n "${ADDTEST:-}" ] && cat /work/repro/c2trace_tests.inc >> $T && echo "appended c2_budget_trace_tests to large_stack_item_tests.cpp"
python3 - "$NAME" "$SRC" <<'EOF'
import sys
name, p = sys.argv[1], sys.argv[2]
s = open(p).read()
DEBIT = """        assert(execdata.m_validation_weight_left_init);
        execdata.m_validation_weight_left -= weight;
        if (execdata.m_validation_weight_left < 0) {
            return set_error(serror, SCRIPT_ERR_TAPSCRIPT_VALIDATION_WEIGHT);
        }
"""
P521CALL = """        if (success && !checker.CheckP521Signature(sig, pubkey, sigversion, execdata, serror)) {
            return false; // serror is set
        }
"""
SHCALL = """        if (success && !checker.CheckShrincsSignature(sig, pubkey, sigversion, execdata, serror)) {
            return false; // serror is set
        }
"""
LATE = """        if (success) {
            execdata.m_validation_weight_left -= %s;
            if (execdata.m_validation_weight_left < 0) return set_error(serror, SCRIPT_ERR_TAPSCRIPT_VALIDATION_WEIGHT);
        }
"""
subs = {
    "none": [],
    # P-521: verify first, debit 201 after a successful verification
    "p521-debit-after-verify": [("weight = VALIDATION_WEIGHT_P521;", "weight = 0;"), (P521CALL, P521CALL + LATE % "VALIDATION_WEIGHT_P521")],
    # SHRINCS (both kinds): verify first, debit after
    "shrincs-debit-after-verify": [
        ("weight = sig[0] == SHRINCS_STATELESS_INDICATOR ? VALIDATION_WEIGHT_SHRINCS_STATELESS : VALIDATION_WEIGHT_SHRINCS_STATEFUL;", "weight = 0;"),
        (SHCALL, SHCALL + LATE % "(sig[0] == SHRINCS_STATELESS_INDICATOR ? VALIDATION_WEIGHT_SHRINCS_STATELESS : VALIDATION_WEIGHT_SHRINCS_STATEFUL)")],
    # the budget a P-521 method sees on entry is one check higher, the total unchanged: debit only after the call,
    # failing on the debit whatever the call returned
    "p521-debit-after-call": [("weight = VALIDATION_WEIGHT_P521;", "weight = 0;"),
        (P521CALL, "        { bool r = !success || checker.CheckP521Signature(sig, pubkey, sigversion, execdata, serror);\n" + LATE % "VALIDATION_WEIGHT_P521" + "        if (!r) return false; }\n")],
    "offset-dropped": [("execdata.m_validation_weight_left = ::GetSerializeSize(witness) + VALIDATION_WEIGHT_OFFSET;", "execdata.m_validation_weight_left = ::GetSerializeSize(witness);")],
    "p521-weight-200": [("weight = VALIDATION_WEIGHT_P521;", "weight = VALIDATION_WEIGHT_P521 - 1;")],
    "strict-le-zero": [("        if (execdata.m_validation_weight_left < 0) {\n            return set_error(serror, SCRIPT_ERR_TAPSCRIPT_VALIDATION_WEIGHT);", "        if (execdata.m_validation_weight_left <= 0) {\n            return set_error(serror, SCRIPT_ERR_TAPSCRIPT_VALIDATION_WEIGHT);")],
    "shrincs-debit-after-call": [
        ("weight = sig[0] == SHRINCS_STATELESS_INDICATOR ? VALIDATION_WEIGHT_SHRINCS_STATELESS : VALIDATION_WEIGHT_SHRINCS_STATEFUL;", "weight = 0;"),
        (SHCALL, "        { bool r = !success || checker.CheckShrincsSignature(sig, pubkey, sigversion, execdata, serror);\n" + LATE % "(sig[0] == SHRINCS_STATELESS_INDICATOR ? VALIDATION_WEIGHT_SHRINCS_STATELESS : VALIDATION_WEIGHT_SHRINCS_STATEFUL)" + "        if (!r) return false; }\n")],
    "schnorr-debit-after-call": [
        ("        int64_t weight{VALIDATION_WEIGHT_PER_SIGOP_PASSED};", "        int64_t weight{pubkey.size() == 32 ? 0 : VALIDATION_WEIGHT_PER_SIGOP_PASSED};"),
        ("""        if (success && !checker.CheckSchnorrSignature(sig, pubkey, sigversion, execdata, serror)) {
            return false; // serror is set
        }
""", "        { bool r = !success || checker.CheckSchnorrSignature(sig, pubkey, sigversion, execdata, serror);\n" + LATE % "VALIDATION_WEIGHT_PER_SIGOP_PASSED" + "        if (!r) return false; }\n")],
    "stateless-charged-stateful": [("weight = sig[0] == SHRINCS_STATELESS_INDICATOR ? VALIDATION_WEIGHT_SHRINCS_STATELESS : VALIDATION_WEIGHT_SHRINCS_STATEFUL;", "weight = VALIDATION_WEIGHT_SHRINCS_STATEFUL;")],
}
for old, new in subs[name]:
    assert s.count(old) == 1, (name, old[:60], s.count(old))
    s = s.replace(old, new)
open(p, "w").write(s)
print("applied", name)
EOF
fail=0
if cmake --build $B --target bitcoind bitcoin-cli test_bitcoin -j2 > /work/build/mut_build.log 2>&1; then
  TESTS="pq_script_assets_tests script_assets_tests large_stack_item_tests p521_tests shrincs_tests script_tests"
  [ -n "${ADDTEST:-}" ] && TESTS="c2_budget_trace_tests/result_only c2_budget_trace_tests/trace large_stack_item_tests"
  for t in $TESTS; do
    L=/work/build/mut_$(echo $t | tr / _).log; $B/bin/test_bitcoin -t $t > $L 2>&1; rc=$?
    echo "$NAME${ADDTEST:+ +added tests} unit $t: exit $rc $(grep -m1 -E 'error|No errors|failure' $L | sed 's/\x1b\[[0-9;]*m//g' | cut -c1-160)"
    [ $rc -eq 0 ] || fail=1
  done
  FT="feature_tapscript_c2.py feature_p521_tapscript.py feature_p2mr.py ${EXTRA_FT:-}"; [ -n "${ADDTEST:-}" ] && FT=""
  for f in $FT; do
    timeout 1500 python3 $B/test/functional/$f --configfile=$B/test/config.ini --tmpdir=/work/build/ft_${NAME}_$f > /work/build/mut_$f.log 2>&1; rc=$?
    echo "$NAME functional $f: exit $rc $(grep -m1 -E 'AssertionError|expected|Tests successful|failed' /work/build/mut_$f.log | cut -c1-200)"
    [ $rc -eq 0 ] || fail=1
    rm -rf /work/build/ft_${NAME}_$f
  done
else
  echo "$NAME build failed: $(grep -m3 error /work/build/mut_build.log)"; fail=2
fi
cp /work/build/interpreter.cpp.orig $SRC; cp /work/build/lsi.orig $T
echo "$NAME SUMMARY: $([ $fail -eq 0 ] && echo 'every test passes (survived)' || echo 'some test fails (killed)')"
