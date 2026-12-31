# Paths: SRC is the pinned source tree, BUILD its CMake build directory, OUT the output directory, TMP scratch.
#!/bin/sh
# Mutants of src/script/interpreter.cpp at hashstone b469e9c9, each built incrementally in $BUILD and run
# against the pinned unit suites that exercise leaf 0xc2 and the 0xc2 functional test (and, with FT=all,
# feature_taproot.py and feature_p2mr.py). Usage: mutate.sh NAME. The source is restored afterwards.
set -u
NAME=$1
F=$SRC/src/script/interpreter.cpp
cp $F $TMP/interpreter.cpp.orig
V=$SRC/src/test/data/pq_script_assets.json
cp $V $TMP/vectors.orig
[ -n "${VECTORS:-}" ] && cp "$VECTORS" $V
cp $TMP/mut-unit.log $TMP/mut-unit.prev 2>/dev/null
python3 - "$NAME" $F <<'PY'
import sys
name, p = sys.argv[1], sys.argv[2]
s = open(p).read()
GUARD_IF = "                        if (IsTapscript(sigversion)) {\n                            // The input argument"
COND_IF = "if (vch.size() > 1 || (vch.size() == 1 && vch[0] != 1)) {"
subs = {
  "none": [],
  # the three guards the question names, each dropped for 0xc2 only
  "minimalif-not-in-c2": [(GUARD_IF, "                        if (sigversion == SigVersion::TAPSCRIPT) {\n                            // The input argument")],
  "multisig-allowed-in-c2": [("if (IsTapscript(sigversion)) return set_error(serror, SCRIPT_ERR_TAPSCRIPT_CHECKMULTISIG);",
                              "if (sigversion == SigVersion::TAPSCRIPT) return set_error(serror, SCRIPT_ERR_TAPSCRIPT_CHECKMULTISIG);")],
  "opsuccess-not-in-c2": [("            if (IsOpSuccess(opcode)) {", "            if (IsOpSuccess(opcode) && sigversion != SigVersion::TAPSCRIPT_C2) {")],
  # narrower changes the rows may not see
  "c2-rejects-valid-if-arg": [(COND_IF, "if (vch.size() > 1 || (vch.size() == 1 && vch[0] != 1) || (sigversion == SigVersion::TAPSCRIPT_C2 && !vch.empty())) {")],
  "zero-byte-accepted": [(COND_IF, "if (vch.size() > 1 || (vch.size() == 1 && vch[0] > 1)) {")],
  "two-byte-accepted": [(COND_IF, "if (vch.size() > 2 || (vch.size() == 1 && vch[0] != 1)) {")],
  "notif-exempt-in-c2": [(GUARD_IF, "                        if (IsTapscript(sigversion) && !(opcode == OP_NOTIF && sigversion == SigVersion::TAPSCRIPT_C2)) {\n                            // The input argument")],
  "c2-if-inverted": [("                        if (opcode == OP_NOTIF)\n                            fValue = !fValue;\n",
                      "                        if (opcode == OP_NOTIF)\n                            fValue = !fValue;\n                        if (sigversion == SigVersion::TAPSCRIPT_C2) fValue = !fValue;\n")],
  "c2-rejects-empty-if-arg": [(COND_IF, "if (vch.size() > 1 || (vch.size() == 1 && vch[0] != 1) || (sigversion == SigVersion::TAPSCRIPT_C2 && vch.empty())) {")],
  "cmsv-allowed-in-c2": [("if (IsTapscript(sigversion)) return set_error(serror, SCRIPT_ERR_TAPSCRIPT_CHECKMULTISIG);",
                          "if (IsTapscript(sigversion) && !(opcode == OP_CHECKMULTISIGVERIFY && sigversion == SigVersion::TAPSCRIPT_C2)) return set_error(serror, SCRIPT_ERR_TAPSCRIPT_CHECKMULTISIG);")],
}
for old, new in subs[name]:
    assert s.count(old) == 1, (name, s.count(old))
    s = s.replace(old, new)
open(p, "w").write(s)
PY
cd $BUILD && cmake --build . -j2 --target test_bitcoin bitcoind > $TMP/mut-build.log 2>&1 || { echo "$NAME: BUILD FAILED"; tail -5 $TMP/mut-build.log; cp $TMP/interpreter.cpp.orig $F; cp $TMP/vectors.orig $V; exit 1; }
SUITES=${SUITES:-script_tests,pq_script_assets_tests,large_stack_item_tests,transaction_tests,script_standard_tests}
unit=$(timeout 3000 ./bin/test_bitcoin --log_level=error --run_test=$SUITES > $TMP/mut-unit.log 2>&1 && echo pass || echo "FAIL($(grep -c 'error:' $TMP/mut-unit.log) errors: $(grep -m1 -o 'pq_script_assets[^:]*\|large_stack_item_tests/[a-z_]*\|script_tests/[a-z_]*\|transaction_tests/[a-z_]*' $TMP/mut-unit.log | head -1))")
FT_FILE=$SRC/test/functional/feature_tapscript_c2.py
cp $FT_FILE $TMP/ft.orig
[ "${TESTPATCH:-}" = 1 ] && python3 $OUT/patch_test.py $FT_FILE > /dev/null
grep -E "error|fatal" $TMP/mut-unit.log | head -5 > $OUT/unit-$NAME.log
fts="feature_tapscript_c2.py"; [ -n "${VECTORS:-}" ] && fts=""; [ "${FT:-}" = all ] && fts="feature_tapscript_c2.py feature_taproot.py feature_p2mr.py feature_p521_tapscript.py"
ft=""
for t in $fts; do
  r=$(timeout 3000 python3 $BUILD/test/functional/test_runner.py --jobs=1 --tmpdirprefix=$TMP/ft $t > $TMP/mut-ft-$t.log 2>&1 && echo pass || echo FAIL)
  ft="$ft $t=$r"
done
echo "$NAME${TESTPATCH:+ (with the added rows)}${VECTORS:+ (vectors: $(basename $VECTORS))}: unit $unit;$ft"
cp $TMP/vectors.orig $V
cp $TMP/ft.orig $FT_FILE
cp $TMP/interpreter.cpp.orig $F
