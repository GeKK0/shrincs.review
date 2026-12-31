#!/bin/bash
# The test gap: does any pinned test notice when ReadSigNetArgs stops storing an accepted -signetblocktime?
# Usage: gap.sh mutant|control
# mutant : src/chainparams.cpp:132 'options.pow_target_spacing = *value;' replaced by '(void)0;'
# control: the pinned file unchanged
# Both: rebuild, show what bitcoin-util reports for -signetblocktime=150 and 60, then run the whole unit
# suite and every functional test that names signet or the tools.
MODE=$1
cd /work/pin
cp src/chainparams.cpp /tmp/cp.orig
if [ "$MODE" = mutant ]; then
  perl -0pi -e 's/options.pow_target_spacing = \*value;/(void)0;/' src/chainparams.cpp
  cmp -s src/chainparams.cpp /tmp/cp.orig && { echo "mutation did not apply"; exit 2; }
fi
echo "mode: $MODE"; echo "src/chainparams.cpp line 132 now: $(sed -n 132p src/chainparams.cpp | tr -s ' ')"
echo "sha256 of src/chainparams.cpp: $(sha256sum src/chainparams.cpp | cut -c1-16)"
cmake --build /work/build -j 3 --target bitcoind bitcoin-util bitcoin-tx bitcoin-wallet test_bitcoin > /work/logs/gap-build-$MODE.log 2>&1 || { echo build failed; exit 3; }
for v in 150 60; do
  printf "bitcoin-util -signet -signetchallenge=51 -signetblocktime=%s: " $v
  /work/build/bin/bitcoin-util -signet -signetchallenge=51 -signetblocktime=$v getchainparams | python3 -c 'import sys,json; p=json.load(sys.stdin)["pow"]; print("target_spacing", p["target_spacing"], "difficulty_retarget_interval", p["difficulty_retarget_interval"])'
done
echo "unit suite:"
timeout 2400 /work/build/bin/test_bitcoin > /work/tests/gap-$MODE-unit.log 2>&1; rc=$?
echo "  test_bitcoin exit $rc: $(grep -E '^\*\*\* No errors|failure|Leaving test module|errors detected' /work/tests/gap-$MODE-unit.log | head -2 | tr '\n' ' ')"
echo "functional:"
for t in feature_signet.py tool_signet_miner.py tool_utils.py tool_wallet.py feature_config_args.py wallet_crosschain.py; do
  timeout 1200 python3 /work/build/test/functional/$t --tmpdir=/tmp/gap-$MODE-$t > /work/tests/gap-$MODE-$t.log 2>&1; rc=$?
  echo "  $t exit $rc: $(grep -E 'Tests successful|Test skipped|failed|Assertion' /work/tests/gap-$MODE-$t.log | tail -1 | cut -c1-120)"
  rm -rf /tmp/gap-$MODE-$t
done
cp /tmp/cp.orig src/chainparams.cpp
cmp -s src/chainparams.cpp /tmp/cp.orig && echo "src/chainparams.cpp restored"
