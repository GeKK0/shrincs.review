#!/bin/bash
# Move 4: mutants of the P2MR branch of VerifyWitnessProgram (src/script/interpreter.cpp L2222-2251),
# each rebuilt and put to the pinned unit tests that carry P2MR vectors.
cd /work/pin
F=src/script/interpreter.cpp
cp $F /tmp/interp.orig
SUITES="pq_script_assets_tests,transaction_tests,script_tests,script_standard_tests,large_stack_item_tests"
run() {
  cmake --build /work/build -j 3 --target test_bitcoin > /work/logs/mut-$1.log 2>&1 || { echo "  build failed"; return; }
  timeout 1500 /work/build/bin/test_bitcoin --run_test=$SUITES > /work/tests/mut-$1.log 2>&1
  rc=$?; echo "  unit suites ($SUITES): exit $rc $(grep -Eo 'No errors detected|[0-9]+ failures? (is|are) detected' /work/tests/mut-$1.log | head -1)"
}
mut() {
  cp /tmp/interp.orig $F; perl -0pi -e "$2" $F
  if cmp -s $F /tmp/interp.orig; then echo "== $1: DID NOT APPLY"; return; fi
  echo "== $1: $(diff /tmp/interp.orig $F | grep '^>' | head -1 | tr -s ' ' | cut -c1-160)"
  run $1
}
echo "== baseline"; run base
mut A-no-control-bit 's/if \(!\(control\[0\] & 1\)\) return set_error\(serror, SCRIPT_ERR_P2MR_CONTROL_BIT\);/;/'
mut B-root-31-bytes 's/std::ranges::equal\(ComputeP2MRMerkleRoot\(control, execdata.m_tapleaf_hash\), program\)/std::ranges::equal(std::span{ComputeP2MRMerkleRoot(control, execdata.m_tapleaf_hash)}.first(31), std::span{program}.first(31))/'
mut C-max-depth-127 's/control.size\(\) > P2MR_CONTROL_MAX_SIZE/control.size() >= P2MR_CONTROL_MAX_SIZE/'
mut D-annex-two-elements 's/if \(stack.size\(\) == 2\) return set_error\(serror, SCRIPT_ERR_WITNESS_PROGRAM_MISMATCH\);\n            \/\/ Drop annex/\/\/ Drop annex/'
mut E-empty-witness 's/if \(stack.size\(\) == 0\) return set_error\(serror, SCRIPT_ERR_WITNESS_PROGRAM_WITNESS_EMPTY\);\n        if \(stack.size\(\) < 2\)/if (stack.size() < 2)/'
mut F-no-size-modulo 's/control.size\(\) > P2MR_CONTROL_MAX_SIZE \|\| \(\(control.size\(\) - P2MR_CONTROL_BASE_SIZE\) % TAPROOT_CONTROL_NODE_SIZE\) != 0/control.size() > P2MR_CONTROL_MAX_SIZE/'
mut G-p2sh-allowed 's/program.size\(\) == WITNESS_V2_P2MR_SIZE && !is_p2sh && \(flags & SCRIPT_VERIFY_P2MR\)/program.size() == WITNESS_V2_P2MR_SIZE \&\& (flags \& SCRIPT_VERIFY_P2MR)/'
mut H-leaf-mask-dropped 's/execdata.m_tapleaf_hash = ComputeTapleafHash\(control\[0\] & TAPROOT_LEAF_MASK, script\);\n        if \(!std::ranges::equal/execdata.m_tapleaf_hash = ComputeTapleafHash(control[0], script);\n        if (!std::ranges::equal/'
cp /tmp/interp.orig $F; echo "== restore"; run restore
cmp $F /tmp/interp.orig && echo restored
