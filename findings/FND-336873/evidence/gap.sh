#!/bin/bash
# The 31-byte comparison mutant (B2) against the whole unit suite and the P2MR functional tests, then the
# unmodified control, in one fresh build directory with bitcoind.
cd /work/pin
F=src/script/interpreter.cpp
cp $F /tmp/interp.orig
B=/work/build-gap
cmake -B $B -G Ninja -DCMAKE_BUILD_TYPE=RelWithDebInfo -DENABLE_WALLET=OFF -DBUILD_DAEMON=ON -DBUILD_CLI=ON -DBUILD_GUI=OFF -DBUILD_TESTS=ON -DBUILD_BENCH=OFF -DBUILD_FUZZ_BINARY=OFF -DENABLE_IPC=OFF -DWITH_ZMQ=OFF > /work/logs/gap-configure.log 2>&1 || { echo configure failed; exit 1; }
FT="feature_p2mr.py feature_tapscript_c2.py feature_p521_tapscript.py"
round() { # label
  cmake --build $B -j 3 --target bitcoind bitcoin-cli test_bitcoin > /work/logs/gap-build-$1.log 2>&1 || { echo "$1: build failed"; tail -5 /work/logs/gap-build-$1.log; return; }
  echo "== $1: interpreter.cpp sha256 $(sha256sum $F | cut -c1-16)"
  timeout 3000 $B/bin/test_bitcoin > /work/tests/gap-unit-$1.log 2>&1; echo "  test_bitcoin (all suites): exit $? $(grep -Eo 'No errors detected|[0-9]+ failures? (is|are) detected' /work/tests/gap-unit-$1.log | head -1)"
  for t in $FT; do
    timeout 1200 python3 $B/test/functional/$t --tmpdir=/tmp/gap-$1-$t > /work/tests/gap-func-$1-$t.log 2>&1; rc=$?
    echo "  $t: exit $rc ($(grep -Eo 'Tests successful|Test failed|skipped' /work/tests/gap-func-$1-$t.log | tail -1))"
  done
}
perl -0pi -e 's/std::ranges::equal\(ComputeP2MRMerkleRoot\(control, execdata.m_tapleaf_hash\), program\)/[&]{ const uint256 r{ComputeP2MRMerkleRoot(control, execdata.m_tapleaf_hash)}; return std::equal(r.begin(), r.begin() + 31, program.begin()); }()/' $F
cmp -s $F /tmp/interp.orig && { echo "mutant did not apply"; exit 1; }
diff /tmp/interp.orig $F
round mutant-B2
cp /tmp/interp.orig $F
round control
cmp $F /tmp/interp.orig && echo "restored: interpreter.cpp identical to the pin"
