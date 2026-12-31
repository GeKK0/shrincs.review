#!/bin/sh
# Paths: SRC is the pinned source tree, BUILD its CMake build directory, OUT the output directory, TMP scratch.
# Mutants of src/script/sign.cpp at d8b78453 in $SRC, each rebuilt incrementally in $BUILD and run
# against the pinned unit suites and functional tests that use IsSegWitOutput or SignTransaction, and against
# the repro utxoupdate_versions.py. Usage: mutate.sh NAME. The source is restored and rebuilt afterwards.
set -u
NAME=$1
F=$SRC/src/script/sign.cpp
cp $F $TMP/sign.cpp.orig
python3 - "$NAME" $F <<'PY'
import sys
name, p = sys.argv[1], sys.argv[2]
s = open(p).read()
GATE = "    if (script.IsWitnessProgram(version, program)) return true;\n    if (script.IsPayToScriptHash()) {"
subs = {
  "none": [],
  "segwit-v0-only": [(GATE, "    if (script.IsWitnessProgram(version, program)) return version == 0;\n    if (script.IsPayToScriptHash()) {")],
  "never-segwit": [(GATE, "    if (script.IsWitnessProgram(version, program)) return false;\n    if (script.IsPayToScriptHash()) {")],
  "segwit-v0-v1-only": [(GATE, "    if (script.IsWitnessProgram(version, program)) return version <= 1;\n    if (script.IsPayToScriptHash()) {")],
}
for old, new in subs[name]:
    assert s.count(old) == 1, (name, s.count(old))
    s = s.replace(old, new)
open(p, "w").write(s)
PY
[ $? -eq 0 ] || { echo "$NAME: CHANGE NOT APPLIED"; exit 1; }
cd $BUILD && cmake --build . -j2 --target test_bitcoin bitcoind bitcoin-cli bitcoin-wallet > $TMP/mut-build.log 2>&1 || { echo "$NAME: BUILD FAILED"; tail -5 $TMP/mut-build.log; cp $TMP/sign.cpp.orig $F; exit 1; }
unit=$(timeout 3000 ./bin/test_bitcoin --log_level=error --run_test=psbt_wallet_tests,script_tests,transaction_tests,script_p2sh_tests,sighash_tests,txvalidationcache_tests,wallet_tests,p2mr_tests > $TMP/mut-unit.log 2>&1 && echo pass || echo "FAIL($(grep -c 'error:' $TMP/mut-unit.log))")
cp $OUT/utxoupdate_versions.py $BUILD/test/functional/utxoupdate_versions.py
UTXO_OUT=$TMP/utxo-$NAME.out timeout 1200 python3 $BUILD/test/functional/utxoupdate_versions.py --tmpdir=$TMP/ft-utxo-$NAME > $TMP/utxo-$NAME.log 2>&1
repro="exit $?: $(tr '\n' ';' < $TMP/utxo-$NAME.out 2>/dev/null)"
ft=""
for t in ${FTS:-rpc_psbt.py feature_p2mr.py wallet_signer.py rpc_signrawtransactionwithkey.py}; do
  r=$(timeout 3000 python3 $BUILD/test/functional/test_runner.py --jobs=1 --tmpdirprefix=$TMP/ft $t > $TMP/mut-ft-$t.log 2>&1 && echo pass || echo FAIL)
  ft="$ft $t=$r"
done
echo "$NAME: unit $unit;$ft | repro: $repro"
cp $TMP/sign.cpp.orig $F
cd $BUILD && cmake --build . -j2 --target test_bitcoin bitcoind bitcoin-cli bitcoin-wallet > $TMP/restore-build.log 2>&1 || echo "$NAME: REBUILD AFTER RESTORE FAILED"
