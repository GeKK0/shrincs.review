#!/bin/sh
# The Variants question for the defect itself: the pattern is a caller that
# reuses one argument manager across two registrations, where a throw between
# them skips the clear. Where else in this pin can that happen, and does it?
#
# The sites: the three callers of the registration, the unit binary's fixture
# (where it does happen), the benchmark binary and the GUI test binary, which
# have the same hook for passing node options in, and the fuzz binary.
#
#   run inside the task's container, as an ordinary job: sh /work/scripts/variants_pattern.sh
set -u
PIN=/work/pin
BUILD=/work/build

echo "=== every binary with the hook that passes its own command line into the fixture ==="
grep -rn "G_TEST_COMMAND_LINE_ARGUMENTS = \|G_TEST_COMMAND_LINE_ARGUMENTS{" "$PIN/src" --include=*.cpp \
    | sed "s|$PIN/||" | sed 's/^/  /'

echo
echo "--- what each of them forwards"
echo "  the unit binary (src/test/main.cpp): every argument after --"
sed -n '25,31p' "$PIN/src/test/main.cpp" | sed 's/^/    /'
echo "  the benchmark binary (src/bench/bench_bitcoin.cpp): only the ones on its own list"
sed -n '51,61p' "$PIN/src/bench/bench_bitcoin.cpp" | sed 's/^/    /'
echo "  the GUI test binary (src/qt/test/test_main.cpp): the hook is empty"
grep -n "G_TEST_COMMAND_LINE_ARGUMENTS" "$PIN/src/qt/test/test_main.cpp" | sed 's/^/    /'
echo "  the fuzz binary (src/test/fuzz/fuzz.cpp):"
sed -n '55,70p' "$PIN/src/test/fuzz/fuzz.cpp" | sed 's/^/    /'

echo
echo "=== the benchmark binary put to the same option, which its list should refuse ==="
for opt in -vbparams=nonsense -signetblocktime=11 -testp2mrtripwirekey=ff; do
    printf '  bench_bitcoin -sanity-check -filter=Base58Encode %s -> ' "$opt"
    timeout 300 "$BUILD/bin/bench_bitcoin" -sanity-check -filter=Base58Encode "$opt" > /tmp/bench.out 2>&1
    code=$?
    printf 'exit %s: %s\n' "$code" "$(head -2 /tmp/bench.out | tr '\n' ' ' | cut -c1-90)"
done
printf '  bench_bitcoin -sanity-check -filter=Base58Encode (nothing set) -> '
timeout 300 "$BUILD/bin/bench_bitcoin" -sanity-check -filter=Base58Encode > /tmp/bench2.out 2>&1
printf 'exit %s\n' "$?"
printf '  and one that uses a testing setup, with the same option:\n'
printf '    bench_bitcoin -sanity-check -filter=MempoolEviction -vbparams=nonsense -> '
timeout 600 "$BUILD/bin/bench_bitcoin" -sanity-check -filter=MempoolEviction -vbparams=nonsense > /tmp/bench3.out 2>&1
printf 'exit %s: %s\n' "$?" "$(head -2 /tmp/bench3.out | tr '\n' ' ' | cut -c1-90)"

echo
echo "=== the three callers of the registration, and the order each uses ==="
for f in src/bitcoind.cpp src/qt/bitcoin.cpp src/test/util/setup_common.cpp; do
    printf '  %s:\n' "$f"
    grep -n "SetupServerArgs\|ParseParameters\|ClearArgs" "$PIN/$f" | sed 's/^/    /'
done

echo
echo "=== the other fixtures built on the one that does it ==="
grep -n "struct .*TestingSetup\|: BasicTestingSetup\|: ChainTestingSetup\|: TestingSetup" "$PIN/src/test/util/setup_common.h" | sed 's/^/  /'

echo
echo "=== and the same clear-after-a-throw shape elsewhere in the tree ==="
printf '  destructors that clear global state in this harness: %s\n' \
  "$(grep -c "ClearArgs()" "$PIN/src/test/util/setup_common.cpp")"
grep -rn "ClearArgs()" "$PIN/src" --include=*.cpp | sed "s|$PIN/||" | sed 's/^/    /'
