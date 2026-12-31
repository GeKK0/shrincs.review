#!/bin/sh
# Move 7, the runs half: the pinned tests of this path under the sanitizers,
# and the cascade under them. No build here.
#
#   run inside the task's container, as an ordinary job: sh /work/scripts/asan_runs.sh
set -u
BUILD=/work/build-asan2
UNIT=$BUILD/bin/test_bitcoin
export ASAN_OPTIONS="detect_leaks=1:abort_on_error=0:print_summary=1"
export UBSAN_OPTIONS="print_stacktrace=1:halt_on_error=0"

if [ ! -x "$UNIT" ]; then
    echo "the sanitizer binary is not there yet: $UNIT"
    exit 1
fi

run() {
    label="$1"; limit="$2"; shift 2
    printf '\n--- %s\n' "$label"
    timeout "$limit" "$UNIT" "$@" > /tmp/asan.log 2>&1
    code=$?
    case $code in
        0) printf '    exit 0\n';;
        124) printf '    still running after %s s, stopped there\n' "$limit";;
        *) printf '    exit %s\n' "$code";;
    esac
    printf '    sanitizer lines: %s runtime errors, %s leak reports, %s AddressSanitizer errors\n' \
        "$(grep -c 'runtime error:' /tmp/asan.log)" \
        "$(grep -c 'detected memory leaks' /tmp/asan.log)" \
        "$(grep -c 'ERROR: AddressSanitizer' /tmp/asan.log)"
    grep -i "runtime error:\|ERROR: AddressSanitizer\|SUMMARY:\|fatal error\|Assertion\|No errors detected\|failure is detected" /tmp/asan.log \
        | sed 's/\x1b\[[0-9;]*m//g' | cut -c1-140 | head -6 | sed 's/^/      /'
}

echo "=== what this binary is ==="
grep -i "SANITIZERS:\|CMAKE_BUILD_TYPE:" "$BUILD/CMakeCache.txt" 2>/dev/null | head -4 | sed 's/^/  /'

echo
echo "=== the pinned tests of this path, under the sanitizers ==="
run "validation_tests (it holds the signet parse case)" 3600 --run_test=validation_tests
run "pow_tests" 3600 --run_test=pow_tests
run "versionbits_tests" 3600 --run_test=versionbits_tests
run "argsman_tests" 3600 --run_test=argsman_tests
run "getarg_tests" 3600 --run_test=getarg_tests

echo
echo "=== the cascade, under the sanitizers ==="
run "one case with the malformed deployment option" 600 --run_test=pow_tests/get_next_work -- -vbparams=nonsense
run "two cases with it" 600 --run_test=pow_tests/get_next_work,get_next_work_pow_limit -- -vbparams=nonsense
run "three cases with it" 600 --run_test=pow_tests/get_next_work,get_next_work_pow_limit,get_next_work_lower_limit_actual -- -vbparams=nonsense
run "a refused custom signet, read in a case body (control)" 1200 --run_test=pow_tests -- -signetchallenge=51 -signetblocktime=11
run "nothing set (control)" 1200 --run_test=pow_tests
