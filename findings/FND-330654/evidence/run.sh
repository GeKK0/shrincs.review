#!/bin/sh
# Build the pinned verifier and nine mutants, then replay the vector-driven cases of
# src/test/shrincs_tests.cpp over the shared vectors, the per-escape-pair probes and the
# long-message controls. Everything runs offline in this task's own container.
set -e
cd /work
python3 t/tovec.py hs/src/test/data/shrincs_vectors.json t/shared.txt
python3 t/escape_set.py
python3 t/mkprobe.py
python3 t/gen2.py t/long_probe.txt
git hash-object hs/src/crypto/shrincs.cpp hs/src/test/data/shrincs_vectors.json py/shrincs.py
mkdir -p build
build() {
  name=$1; shift
  mkdir -p build/$name/crypto
  cp hs/src/crypto/shrincs.cpp build/$name/crypto/shrincs.cpp
  if [ $# -gt 0 ]; then
    python3 t/mut.py "$@" build/$name/crypto/shrincs.cpp
    if cmp -s hs/src/crypto/shrincs.cpp build/$name/crypto/shrincs.cpp; then
      echo "mutation $name did not apply"; exit 2
    fi
  fi
  g++ -std=c++20 -O1 -DDISABLE_OPTIMIZED_SHA256 -Ihs/src -o build/$name/h \
    t/harness.cpp build/$name/crypto/shrincs.cpp hs/src/crypto/sha256.cpp
}
build pinned
build drop_0_0 drop 0 0
build drop_0_3 drop 0 3
build drop_1_1 drop 1 1
build drop_35_6 drop 35 6
build drop_43_3 drop 43 3
build drop_43_4 drop 43 4
build drop_47_3 drop 47 3
build trunc201 trunc
build lenonly len
for m in pinned drop_0_0 drop_0_3 drop_1_1 drop_35_6 drop_43_3 drop_43_4 drop_47_3 trunc201 lenonly; do
  build/$m/h t/shared.txt > t/out_${m}_shared.txt
  echo "== $m on the 44 shared vectors: $(tail -1 t/out_${m}_shared.txt)"
done
for p in 0_0 0_3 1_1 35_6 43_3 43_4 47_3; do
  build/pinned/h t/probe_$p.txt > t/out_pinned_probe_$p.txt
  build/drop_$p/h t/probe_$p.txt > t/out_drop_${p}_probe.txt
  echo "== probe $p: pinned $(tail -1 t/out_pinned_probe_$p.txt)"
  echo "== probe $p: drop_$p $(tail -1 t/out_drop_${p}_probe.txt)"
done
for m in pinned trunc201 lenonly; do
  build/$m/h t/long_probe.txt > t/out_${m}_long.txt
  echo "== long messages: $m $(tail -1 t/out_${m}_long.txt)"
done
for m in drop_0_0 drop_0_3 drop_1_1 drop_35_6 drop_43_3 drop_43_4 drop_47_3 trunc201 lenonly; do
  if cmp -s t/out_${m}_shared.txt t/out_pinned_shared.txt; then
    echo "$m: suite-equivalent (replay output identical to the pinned verifier)"
  else
    echo "$m: DIFFERS on the suite:"
    diff t/out_pinned_shared.txt t/out_${m}_shared.txt | head -8
  fi
done
