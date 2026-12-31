#!/bin/sh
# Second pass, after the review: the functional test as well as the unit suite,
# on the pinned tree and on the mutant that drops the message-size write, and
# the proposed case rerun with its corrected comment.
#
#   A  pinned tree          build, then feature_p2mr.py
#   B  pinned + case        p2mr_tests                       (the case passes)
#   C  mutant, pin's tests  p2mr_tests, the whole suite, feature_p2mr.py
#   D  mutant + case        p2mr_tests                       (the case fails)
#   E  restore and compare with the second extraction
set -u
cd /work
SIG=pin/src/script/sigcache.cpp
TST=pin/src/test/p2mr_tests.cpp
BIN=/build/bin/test_bitcoin
cp "$SIG" repro/sigcache.orig
cp "$TST" repro/p2mr_tests.orig

build() {
    cmake --build /build -j 3 --target bitcoind bitcoin-cli test_bitcoin > "repro/build2_$1.log" 2>&1
    code=$?
    echo "build $1 exit=$code"
    [ $code -eq 0 ] || tail -4 "repro/build2_$1.log"
    return $code
}

unit() {
    name=$1; shift
    "$BIN" "$@" > "repro/$name.out" 2>&1
    echo "$name exit=$?  $(grep -oE 'Running [0-9]+ test cases?' "repro/$name.out" | head -1)  $(tail -1 "repro/$name.out" | sed 's/\x1b\[[0-9;]*m//g')"
}

func() {
    name=$1
    /build/test/functional/feature_p2mr.py --timeout-factor=4 > "repro/$name.out" 2>&1
    echo "$name exit=$?  $(tail -2 "repro/$name.out" | tr '\n' ' ')"
}

add_case() {
    head -232 repro/p2mr_tests.orig > "$TST"
    cat repro/added_test_case.cpp >> "$TST"
    tail -n +233 repro/p2mr_tests.orig >> "$TST"
}

mutate() {
    # Two source lines: the message-size write in each of the two new entry
    # functions, sigcache.cpp:64 and :74.
    sed '64s/\.Write(msg_size, sizeof(msg_size))//; 74s/\.Write(msg_size, sizeof(msg_size))//' repro/sigcache.orig > "$SIG"
    echo "source lines changed: $(diff repro/sigcache.orig "$SIG" | grep -c '^<')"
}

echo "===== A: the pinned tree as extracted ====="
build A_pin && func func_pin

echo "===== B: the pinned tree with the proposed case ====="
add_case
build B_pin_added && unit suite_pin_added --run_test=p2mr_tests

echo "===== C: the mutant, with the pin's own test file ====="
cp repro/p2mr_tests.orig "$TST"
mutate
build C_mutant && { unit suite_mutant_p2mr --run_test=p2mr_tests; unit suite_mutant_all; func func_mutant; }

echo "===== D: the mutant with the proposed case ====="
add_case
build D_mutant_added && unit suite_mutant_added --run_test=p2mr_tests

echo "===== E: restore ====="
cp repro/sigcache.orig "$SIG"
cp repro/p2mr_tests.orig "$TST"
cmp -s "$SIG" pin2/src/script/sigcache.cpp && echo "sigcache.cpp equals the second clean extraction"
cmp -s "$TST" pin2/src/test/p2mr_tests.cpp && echo "p2mr_tests.cpp equals the second clean extraction"
echo "done"
