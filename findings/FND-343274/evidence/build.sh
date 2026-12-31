#!/bin/sh
# The pinned node of this campaign, built once, and the draft's own vectors put to it.
#
# -g1 and --no-keep-memory from the start: on an earlier task of this session the link of a -g3
# binary was killed by the kernel for memory in a container of this size.
set -u
ulimit -c 0
SRC=/work/pin-rest
BUILD=/work/build
VECTORS=/work/pin-bips/bip-tapscript-c2/test-vectors.json

echo "### The pinned trees"
echo "  node:  $(cd $SRC && git log -1 --format=%H 2>/dev/null)"
echo "  draft: $(cd /work/pin-bips && git log -1 --format=%H 2>/dev/null)"
printf '  interpreter.cpp sha256: '
sha256sum $SRC/src/script/interpreter.cpp | cut -d' ' -f1
cp $SRC/src/script/interpreter.cpp /work/repro/interpreter.cpp.pin
echo "  the weights this node charges:"
grep -nE "VALIDATION_WEIGHT_(PER_SIGOP_PASSED|P521|SHRINCS_STATEFUL|SHRINCS_STATELESS|OFFSET)\{" \
    $SRC/src/script/script.h | sed 's/^/    /'

echo
echo "### Configure and build"
cmake -B "$BUILD" -S "$SRC" -DCMAKE_BUILD_TYPE=Release \
      -DBUILD_GUI=OFF -DBUILD_BENCH=OFF -DBUILD_FUZZ_BINARY=OFF -DENABLE_WALLET=OFF \
      -DAPPEND_CXXFLAGS="-g1" -DAPPEND_LDFLAGS="-Wl,--no-keep-memory" \
      > /work/repro/cmake.log 2>&1
echo "  cmake: exit status $?"
tail -2 /work/repro/cmake.log | sed 's/^/    /'
timeout 7200 cmake --build "$BUILD" -j 3 --target test_bitcoin bitcoin_common bitcoin_consensus \
    bitcoin_util bitcoin_crypto bitcoin_clientversion > /work/repro/build.log 2>&1
echo "  build: exit status $?"
grep -E "error:|signal 9|Killed" /work/repro/build.log | head -3 | sed 's/^/    /'

echo
echo "### This node's own vector suite, on the pinned tree"
timeout 3600 "$BUILD/bin/test_bitcoin" --run_test=pq_script_assets_tests --report_level=short \
    > /work/repro/unit-pin.txt 2>&1
echo "  exit status: $?"
sed -i 's/\x1b\[[0-9;]*m//g' /work/repro/unit-pin.txt
tail -3 /work/repro/unit-pin.txt | sed 's/^/    /'

echo
echo "### The driver, built against the pinned libraries"
g++ -std=c++20 -O1 -g1 -I"$BUILD/src" -I"$SRC/src" -I"$SRC/src/univalue/include" \
  -I"$SRC/src/secp256k1/include" /work/repro/driver.cpp -o /work/repro/driver \
  "$BUILD/lib/libbitcoin_common.a" "$BUILD/lib/libbitcoin_consensus.a" \
  "$BUILD/lib/libbitcoin_util.a" "$BUILD/lib/libbitcoin_crypto.a" \
  "$BUILD/lib/libbitcoin_clientversion.a" "$BUILD/src/secp256k1/lib/libsecp256k1.a" \
  "$BUILD/src/univalue/libunivalue.a" > /work/repro/driver_build.log 2>&1
echo "  driver build: exit status $?"
tail -4 /work/repro/driver_build.log | sed 's/^/    /'

if [ -x /work/repro/driver ]; then
  echo
  echo "### The draft's 200 rows, through this node's interpreter"
  timeout 3600 /work/repro/driver "$VECTORS" --quiet > /work/repro/draft-pin.txt 2>&1
  echo "  exit status: $?"
  tail -26 /work/repro/draft-pin.txt | sed 's/^/    /'

  echo
  echo "### The node's own 168 rows, through the same driver"
  timeout 3600 /work/repro/driver "$SRC/src/test/data/pq_script_assets.json" --quiet \
      > /work/repro/assets-pin.txt 2>&1
  echo "  exit status: $?"
  grep "rows checked" /work/repro/assets-pin.txt | sed 's/^/    /'

  echo
  echo "### The rows the corpus is missing, built here and put to this interpreter"
  python3 /work/repro/fill.py /work/fill-vectors.json | sed 's/^/    /'
  python3 /work/repro/misuse.py /work/misuse-vectors.json | sed 's/^/    /'
  echo "  the four budget rows:"
  timeout 600 /work/repro/driver /work/fill-vectors.json > /work/repro/fill-pin.txt 2>&1
  echo "    exit status: $? (0 means the interpreter agreed with every prediction)"
  cat /work/repro/fill-pin.txt | sed 's/^/    /'
  echo "  the six misuse and limit rows:"
  timeout 600 /work/repro/driver /work/misuse-vectors.json > /work/repro/misuse-pin.txt 2>&1
  echo "    exit status: $?"
  cat /work/repro/misuse-pin.txt | sed 's/^/    /'
fi
