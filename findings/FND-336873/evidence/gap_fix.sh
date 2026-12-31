#!/bin/bash
# The proposed near-miss cases (program equal to the root but for its first or its last byte) run against
# the pinned interpreter.cpp and against the B2 mutant, through the case driver.
cd /work/repro
P=/work/pin/src; B=/work/build
mkdir -p gapfix && cp $P/script/interpreter.cpp gapfix/interp-pin.cpp
perl -0pe 's/std::ranges::equal\(ComputeP2MRMerkleRoot\(control, execdata.m_tapleaf_hash\), program\)/[&]{ const uint256 r{ComputeP2MRMerkleRoot(control, execdata.m_tapleaf_hash)}; return std::equal(r.begin(), r.begin() + 31, program.begin()); }()/' gapfix/interp-pin.cpp > gapfix/interp-b2.cpp
cmp -s gapfix/interp-pin.cpp gapfix/interp-b2.cpp && { echo "mutant did not apply"; exit 1; }
for v in pin b2; do
  g++ -std=c++20 -O1 -I$P -I$B/src -I$P/secp256k1/include p2mr_cases.cpp gapfix/interp-$v.cpp -Wl,--allow-multiple-definition -Wl,--start-group $B/lib/libbitcoin_consensus.a $B/lib/libbitcoin_common.a $B/lib/libbitcoin_util.a $B/lib/libbitcoin_crypto.a $B/src/secp256k1/lib/libsecp256k1.a -Wl,--end-group -lpthread -o gapfix/cases-$v 2> gapfix/build-$v.log || { echo "$v build failed"; tail -3 gapfix/build-$v.log; continue; }
  echo "== interpreter.cpp $v"
  (cd gapfix && ./cases-$v | grep -E "program (first|last) byte flipped|reversed|depth sweep")
done
