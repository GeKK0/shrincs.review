#!/bin/sh
# Two things in one build turn.
#
# 1. The registration called twice on one manager with nothing cleared between,
#    which is what the harness leaves behind when a constructor throws. It is
#    expected to end the process, so each case is run on its own and judged by
#    that run's own exit status.
# 2. Move 4: mutants of the reader's own lines, each built and put to the tests
#    the pinned tree has (/work/scripts/mutants.sh).
#
#   run inside the task's container, in a build slot: sh /work/scripts/cases_c.sh
set -u
PIN=/work/pin
BUILD=/work/build
UNIT=$BUILD/bin/test_bitcoin
ORIG=/work/harness/orig
JOBS=${JOBS:-2}
CMAKELISTS=$PIN/src/test/CMakeLists.txt
mkdir -p "$ORIG" /work/repro
[ -f "$ORIG/test_CMakeLists.txt" ] || cp "$CMAKELISTS" "$ORIG/test_CMakeLists.txt"

echo "=============================================================="
echo "1. the registration called twice on one manager"
echo "=============================================================="
cp /work/scripts/reuse2_tests.cpp "$PIN/src/test/reuse2_tests.cpp"
python3 -I - "$CMAKELISTS" <<'PY'
import io, re, sys
p = sys.argv[1]
t = io.open(p).read()
if "reuse2_tests.cpp" not in t:
    m = re.search(r"^(\s+)([a-z0-9_]+_tests\.cpp)$", t, re.M)
    t = t[:m.start()] + m.group(1) + "reuse2_tests.cpp\n" + t[m.start():]
    io.open(p, "w").write(t)
    print("  registered reuse2_tests.cpp")
else:
    print("  already registered")
PY
cmake --build "$BUILD" -j "$JOBS" --target test_bitcoin > /work/repro/cases_c-build.log 2>&1
code=$?
echo "  build exit: $code"
if [ $code -ne 0 ]; then grep -m5 "error:" /work/repro/cases_c-build.log | sed 's/^/    /'; fi

if [ $code -eq 0 ]; then
    for case in registration_twice_with_nothing_cleared registration_twice_with_a_clear_between what_the_clear_takes_away; do
        printf '\n  --- %s, run on its own\n' "$case"
        timeout 300 "$UNIT" --run_test="registration_reuse_tests/$case" > "/work/repro/cases_c-$case.log" 2>&1
        rc=$?
        printf '    exit %s\n' "$rc"
        grep -v "is skipped because disabled" "/work/repro/cases_c-$case.log" \
            | sed 's/\x1b\[[0-9;]*m//g' | grep -v "^$" | tail -8 | sed 's/^/      /'
    done
fi

echo
echo "  the tree put back and rebuilt:"
rm -f "$PIN/src/test/reuse2_tests.cpp"
cp "$ORIG/test_CMakeLists.txt" "$CMAKELISTS"
cmake --build "$BUILD" -j "$JOBS" --target test_bitcoin > /work/repro/cases_c-restore.log 2>&1
echo "    rebuild exit: $?"

echo
echo "=============================================================="
echo "2. the mutants of the reader's own lines"
echo "=============================================================="
JOBS="$JOBS" sh /work/scripts/mutants.sh
