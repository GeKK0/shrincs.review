#!/bin/sh
# Does anything in this campaign's corpus notice a missing budget charge on OP_CHECKSIGADD?
#
# The question asks whether any row of the draft's vectors puts OP_CHECKSIGVERIFY and
# OP_CHECKSIGADD in one leaf, and whether any such row makes the add the check that brings the
# weight budget to exactly 0 and to -1. Reading the bytes answers both with no. This measures what
# that costs: each leg changes the interpreter in one way, rebuilds, relinks and runs both corpora,
# and reports which rows change their outcome. A leg no row notices is a hole; the legs that follow
# it are controls, the same kind of change where the corpora do notice.
#
#   add-free        OP_CHECKSIGADD is exempt from the budget: it is charged nothing and cannot fail
#                   on it. This is the hole the question points at.
#   checksig-free   The same exemption for OP_CHECKSIG and OP_CHECKSIGVERIFY. Control.
#   stateful-250    The SHRINCS stateful charge becomes 250, the value the draft's own branch head
#                   now carries, with the pinned corpus. Control, and this hunt's version move.
#
# A statically linked driver carries the tree it was linked against, so every leg relinks it.
set -u
ulimit -c 0
SRC=/work/pin-rest
BUILD=/work/build
REPRO=/work/repro
VECTORS=/work/pin-bips/bip-tapscript-c2/test-vectors.json
ASSETS=$SRC/src/test/data/pq_script_assets.json

INTERP=$SRC/src/script/interpreter.cpp
SCRIPT_H=$SRC/src/script/script.h

# Pristine copies, so that restoring never depends on git working inside the container.
[ -f $REPRO/interpreter.cpp.orig ] || cp $INTERP $REPRO/interpreter.cpp.orig
[ -f $REPRO/script.h.orig ] || cp $SCRIPT_H $REPRO/script.h.orig

restore() {
  cp $REPRO/interpreter.cpp.orig $INTERP
  cp $REPRO/script.h.orig $SCRIPT_H
}

relink_driver() {
  g++ -std=c++20 -O1 -g1 -I"$BUILD/src" -I"$SRC/src" -I"$SRC/src/univalue/include" \
    -I"$SRC/src/secp256k1/include" $REPRO/driver.cpp -o $REPRO/driver \
    "$BUILD/lib/libbitcoin_common.a" "$BUILD/lib/libbitcoin_consensus.a" \
    "$BUILD/lib/libbitcoin_util.a" "$BUILD/lib/libbitcoin_crypto.a" \
    "$BUILD/lib/libbitcoin_clientversion.a" "$BUILD/src/secp256k1/lib/libsecp256k1.a" \
    "$BUILD/src/univalue/libunivalue.a" >> $REPRO/driver_build.log 2>&1
  echo "    driver relink: exit status $?"
}

# $1 name, $2 whether to rebuild and run the node's own test binary
leg() {
  name=$1
  with_suite=$2
  echo
  echo "### Leg $name"
  printf '  interpreter.cpp sha256: '
  sha256sum $INTERP | cut -d' ' -f1
  printf '  script.h sha256:        '
  sha256sum $SCRIPT_H | cut -d' ' -f1
  timeout 3600 cmake --build "$BUILD" -j 3 --target bitcoin_consensus bitcoin_common \
      > $REPRO/build-$name.log 2>&1
  echo "  library build: exit status $?"
  grep -E "error:" $REPRO/build-$name.log | head -3 | sed 's/^/    /'
  relink_driver
  echo "  the draft's 200 rows:"
  timeout 3600 $REPRO/driver "$VECTORS" --quiet > $REPRO/draft-$name.txt 2>&1
  echo "    exit status: $? (0 means every row still agreed with its own expectation)"
  grep "rows checked" $REPRO/draft-$name.txt | sed 's/^/    /'
  grep -c DIFFERS $REPRO/draft-$name.txt | sed 's/^/    rows that changed outcome: /'
  grep DIFFERS $REPRO/draft-$name.txt | head -12 | sed 's/^/    /'
  echo "  the node's own 168 rows:"
  timeout 3600 $REPRO/driver "$ASSETS" --quiet > $REPRO/assets-$name.txt 2>&1
  echo "    exit status: $?"
  grep "rows checked" $REPRO/assets-$name.txt | sed 's/^/    /'
  grep DIFFERS $REPRO/assets-$name.txt | head -8 | sed 's/^/    /'
  echo "  the rows built here, which do hold the missing shape:"
  timeout 600 $REPRO/driver /work/fill-vectors.json --quiet > $REPRO/fill-$name.txt 2>&1
  echo "    exit status: $?"
  grep "rows checked" $REPRO/fill-$name.txt | sed 's/^/    /'
  grep DIFFERS $REPRO/fill-$name.txt | sed 's/^/    /'
  echo "  the 1200 generated mixed-opcode leaves:"
  timeout 1800 $REPRO/driver /work/fuzz-vectors.json --quiet > $REPRO/fuzz-$name.txt 2>&1
  echo "    exit status: $?"
  grep "rows checked" $REPRO/fuzz-$name.txt | sed 's/^/    /'
  grep -c DIFFERS $REPRO/fuzz-$name.txt | sed 's/^/    rows that changed outcome: /'
  grep DIFFERS $REPRO/fuzz-$name.txt | head -6 | sed 's/^/    /'
  if [ "$with_suite" = yes ]; then
    timeout 5400 cmake --build "$BUILD" -j 3 --target test_bitcoin \
        > $REPRO/suite-build-$name.log 2>&1
    echo "  test_bitcoin build: exit status $?"
    grep -E "error:|Killed|signal 9" $REPRO/suite-build-$name.log | head -3 | sed 's/^/    /'
    timeout 3600 "$BUILD/bin/test_bitcoin" --run_test=pq_script_assets_tests \
        --report_level=short > $REPRO/unit-$name.txt 2>&1
    echo "  the pin's own vector suite: exit status $?"
    sed -i 's/\x1b\[[0-9;]*m//g' $REPRO/unit-$name.txt
    tail -3 $REPRO/unit-$name.txt | sed 's/^/    /'
  fi
}

restore

# --- the hole: OP_CHECKSIGADD exempt from the budget -----------------------------------------
python3 - <<'PYEOF'
path = "/work/pin-rest/src/script/interpreter.cpp"
text = open(path).read()
old = """                    bool success = true;
                    if (!EvalChecksig(sig, pubkey, pbegincodehash, pend, execdata, flags, checker, sigversion, serror, success)) return false;"""
new = """                    bool success = true;
                    const int64_t mutant_saved{execdata.m_validation_weight_left};
                    execdata.m_validation_weight_left = 1000000000;
                    const bool mutant_ok{EvalChecksig(sig, pubkey, pbegincodehash, pend, execdata, flags, checker, sigversion, serror, success)};
                    execdata.m_validation_weight_left = mutant_saved;
                    if (!mutant_ok) return false;"""
assert text.count(old) == 1, "the OP_CHECKSIGADD call site was not found exactly once"
open(path, "w").write(text.replace(old, new))
print("  patched: OP_CHECKSIGADD is exempt from the budget")
PYEOF
leg add-free "${WITH_SUITE:-no}"
restore

# --- control: OP_CHECKSIG and OP_CHECKSIGVERIFY exempt ----------------------------------------
python3 - <<'PYEOF'
path = "/work/pin-rest/src/script/interpreter.cpp"
text = open(path).read()
old = """                    bool fSuccess = true;
                    if (!EvalChecksig(vchSig, vchPubKey, pbegincodehash, pend, execdata, flags, checker, sigversion, serror, fSuccess)) return false;"""
new = """                    bool fSuccess = true;
                    const int64_t mutant_saved{execdata.m_validation_weight_left};
                    execdata.m_validation_weight_left = 1000000000;
                    const bool mutant_ok{EvalChecksig(vchSig, vchPubKey, pbegincodehash, pend, execdata, flags, checker, sigversion, serror, fSuccess)};
                    execdata.m_validation_weight_left = mutant_saved;
                    if (!mutant_ok) return false;"""
assert text.count(old) == 1, "the OP_CHECKSIG call site was not found exactly once"
open(path, "w").write(text.replace(old, new))
print("  patched: OP_CHECKSIG and OP_CHECKSIGVERIFY are exempt from the budget")
PYEOF
leg checksig-free "${WITH_SUITE:-no}"
restore

# --- control: the charge the draft's branch head now names -------------------------------------
python3 - <<'PYEOF'
path = "/work/pin-rest/src/script/script.h"
text = open(path).read()
old = "inline constexpr int64_t VALIDATION_WEIGHT_SHRINCS_STATEFUL{160};"
new = "inline constexpr int64_t VALIDATION_WEIGHT_SHRINCS_STATEFUL{250};"
assert text.count(old) == 1, "the stateful charge was not found exactly once"
open(path, "w").write(text.replace(old, new))
print("  patched: the SHRINCS stateful charge is 250, as at the draft's branch head")
PYEOF
leg stateful-250 no
restore

echo
echo "### The tree, restored"
cmp $INTERP $REPRO/interpreter.cpp.orig && echo "  interpreter.cpp is byte-for-byte the pinned file"
cmp $SCRIPT_H $REPRO/script.h.orig && echo "  script.h is byte-for-byte the pinned file"
sha256sum $INTERP $SCRIPT_H | sed 's/^/    /'
echo
echo "### The pinned tree again, as the last word"
timeout 3600 cmake --build "$BUILD" -j 3 --target bitcoin_consensus bitcoin_common \
    > $REPRO/build-restored.log 2>&1
echo "  library build: exit status $?"
relink_driver
timeout 3600 $REPRO/driver "$VECTORS" --quiet > $REPRO/draft-restored.txt 2>&1
echo "  the draft's 200 rows: exit status $?"
grep "rows checked" $REPRO/draft-restored.txt | sed 's/^/    /'
