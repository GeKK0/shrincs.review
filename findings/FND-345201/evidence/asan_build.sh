#!/bin/sh
# Move 7, the build half only: configure and build the test binary with
# AddressSanitizer and UndefinedBehaviorSanitizer in a directory of its own.
# It builds and ends; the runs under it are a separate, light command.
#
# The first attempt used the Debug type, whose -g3 debug info plus the
# sanitizers made the link need more memory than this machine has: ld was
# killed with signal 9 after twelve minutes. This one keeps the sanitizers,
# asks for one level of debug info, and lets the linker work from the file.
#
#   run inside the task's container, in a build slot: sh /work/scripts/asan_build.sh
set -u
PIN=/work/pin
BUILD=/work/build-asan2
JOBS=${JOBS:-2}

if [ ! -f "$BUILD/CMakeCache.txt" ]; then
    cmake -B "$BUILD" -S "$PIN" -G Ninja \
        -DCMAKE_BUILD_TYPE=RelWithDebInfo \
        -DSANITIZERS=address,undefined \
        -DAPPEND_CXXFLAGS="-g1" \
        -DAPPEND_LDFLAGS="-Wl,--no-keep-memory" \
        -DBUILD_GUI=OFF -DBUILD_TESTS=ON -DENABLE_WALLET=ON \
        > /work/repro/asan-configure.log 2>&1
    echo "configure exit: $?"
    tail -3 /work/repro/asan-configure.log | sed 's/^/  /'
else
    echo "configure: already done"
fi

start=$(date +%s)
cmake --build "$BUILD" -j "$JOBS" --target test_bitcoin > /work/repro/asan-build.log 2>&1
code=$?
echo "build exit: $code after $(( ($(date +%s) - start) / 60 )) minutes"
if [ $code -eq 0 ]; then
    ls -la "$BUILD/bin/test_bitcoin" | sed 's/^/  /'
else
    grep -m8 "error:\|Killed\|signal 9" /work/repro/asan-build.log | sed 's/^/  /'
fi
