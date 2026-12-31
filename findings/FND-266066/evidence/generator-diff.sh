#!/bin/sh
# Does the committed hybrid-vector generator reproduce the committed JSON, on the
# pin and on the mutant? And does any committed test run that comparison?
set -x
cd /work/pin && python3 contrib/p2mr/gen_hybrid_secp256k1_vectors.py > /work/repro/gen-pin.json
cd /work/mut && python3 contrib/p2mr/gen_hybrid_secp256k1_vectors.py > /work/repro/gen-mut.json
set +x
for w in pin mut; do
  if diff -q /work/$w/src/test/data/p2mr_hybrid_secp256k1_vectors.json /work/repro/gen-$w.json >/dev/null; then
    echo "$w: the generator reproduces the committed src/test/data/p2mr_hybrid_secp256k1_vectors.json byte for byte"
  else
    echo "$w: the generator no longer reproduces the committed src/test/data/p2mr_hybrid_secp256k1_vectors.json"
    echo "$w: differing lines: $(diff /work/$w/src/test/data/p2mr_hybrid_secp256k1_vectors.json /work/repro/gen-$w.json | grep -c '^[<>]')"
    echo "$w: first differing p521_sig:"
    diff /work/$w/src/test/data/p2mr_hybrid_secp256k1_vectors.json /work/repro/gen-$w.json | grep 'p521_sig' | head -2 | cut -c1-90
  fi
done
echo "--- which committed files run that generator or diff its output ---"
cd /work/pin && grep -rln 'gen_hybrid_secp256k1_vectors' src/ test/ ci/ cmake/ .github/ 2>/dev/null || echo "none under src/ test/ ci/ cmake/ .github/"
echo "--- the committed functional runner of the framework unit tests ---"
set -x
cd /work/pin/test/functional && timeout 600 python3 ./feature_framework_unit_tests.py --configfile=/build/pin/test/config.ini --tmpdir=/work/repro/tmp-ffut-pin 2>&1 | tail -3
cd /work/mut/test/functional && timeout 600 python3 ./feature_framework_unit_tests.py --configfile=/build/pin/test/config.ini --tmpdir=/work/repro/tmp-ffut-mut 2>&1 | tail -3
