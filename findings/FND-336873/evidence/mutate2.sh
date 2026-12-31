#!/bin/bash
# Move 4, second part: the byte-order mutants of L2246 that mutate.sh's B could not build.
cd /work/pin
F=src/script/interpreter.cpp
cp $F /tmp/interp.orig
SUITES="pq_script_assets_tests,transaction_tests,script_tests,script_standard_tests,large_stack_item_tests"
run() {
  cmake --build /work/build -j 3 --target test_bitcoin > /work/logs/mut-$1.log 2>&1 || { echo "  build failed: $(grep -m2 'error' /work/logs/mut-$1.log)"; return; }
  timeout 1500 /work/build/bin/test_bitcoin --run_test=$SUITES > /work/tests/mut-$1.log 2>&1
  rc=$?; echo "  unit suites ($SUITES): exit $rc $(grep -Eo 'No errors detected|[0-9]+ failures? (is|are) detected' /work/tests/mut-$1.log | head -1)"
}
mut() {
  cp /tmp/interp.orig $F; perl -0pi -e "$2" $F
  if cmp -s $F /tmp/interp.orig; then echo "== $1: DID NOT APPLY"; return; fi
  echo "== $1: $(diff /tmp/interp.orig $F | grep '^>' | head -1 | tr -s ' ' | cut -c1-200)"
  run $1
}
mut B1-root-vs-reversed-program 's/std::ranges::equal\(ComputeP2MRMerkleRoot\(control, execdata.m_tapleaf_hash\), program\)/std::ranges::equal(ComputeP2MRMerkleRoot(control, execdata.m_tapleaf_hash), std::vector<unsigned char>(program.rbegin(), program.rend()))/'
mut B2-root-first-31-bytes 's/std::ranges::equal\(ComputeP2MRMerkleRoot\(control, execdata.m_tapleaf_hash\), program\)/[&]{ const uint256 r{ComputeP2MRMerkleRoot(control, execdata.m_tapleaf_hash)}; return std::equal(r.begin(), r.begin() + 31, program.begin()); }()/'
mut B3-branch-order-reversed 's/if \(std::lexicographical_compare\(a.begin\(\), a.end\(\), b.begin\(\), b.end\(\)\)\) \{\n        ss_branch << a << b;/if (!std::lexicographical_compare(a.begin(), a.end(), b.begin(), b.end())) {\n        ss_branch << a << b;/'
cp /tmp/interp.orig $F; echo "== restore"; run restore
cmp $F /tmp/interp.orig && echo restored
