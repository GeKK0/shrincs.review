#!/bin/sh
# The runs that say whether the fix removes the cascade: the same counts, the
# same options, the same suites as on the pinned tree.
#
#   run inside the task's container, as an ordinary job: sh /work/scripts/fix_runs.sh
set -u
UNIT=/work/build/bin/test_bitcoin
LIMIT=${LIMIT:-90}

run() {
    label="$1"; shift
    printf '  %-48s ' "$label"
    timeout "$LIMIT" "$UNIT" "$@" > /tmp/fx.log 2>&1
    code=$?
    case $code in
        124) printf 'did not end (stopped at %s s)' "$LIMIT";;
        *) printf 'exit %-4s' "$code";;
    esac
    printf '  aborts: %s, assertions: %s, fatal errors: %s, cases failed: %s\n' \
        "$(grep -c SIGABRT /tmp/fx.log)" "$(grep -c 'args.cpp:674' /tmp/fx.log)" \
        "$(grep -c 'fatal error' /tmp/fx.log)" "$(grep -c 'failures\? is detected\|failures are detected' /tmp/fx.log)"
    grep -m2 -i "std::runtime_error\|Assertion" /tmp/fx.log | sed 's/\x1b\[[0-9;]*m//g' | cut -c1-120 | sed 's/^/      /'
}

echo "=== is the binary the patched one? ==="
grep -n "ClearArgs" /work/pin/src/test/util/setup_common.cpp | sed 's/^/  /'

echo
echo "=== the same counts with a malformed deployment option ==="
run "1 case" --run_test=pow_tests/get_next_work -- -vbparams=nonsense
run "2 cases" --run_test=pow_tests/get_next_work,get_next_work_pow_limit -- -vbparams=nonsense
run "3 cases" --run_test=pow_tests/get_next_work,get_next_work_pow_limit,get_next_work_lower_limit_actual -- -vbparams=nonsense
run "4 cases" --run_test=pow_tests/get_next_work,get_next_work_pow_limit,get_next_work_lower_limit_actual,get_next_work_upper_limit_actual -- -vbparams=nonsense
run "the whole suite" --run_test=pow_tests -- -vbparams=nonsense
run "the other suite that showed it" --run_test=p2mr_tests -- -vbparams=nonsense
run "a suite that calls no builder" --run_test=getarg_tests -- -vbparams=nonsense

echo
echo "=== the fork's own option, and the activation height ==="
run "the whole suite, tripwire key of the wrong length" --run_test=pow_tests -- -testp2mrtripwirekey=ff
run "the whole suite, activation height that is not a number" --run_test=pow_tests -- -testactivationheight=segwit@notanumber

echo
echo "=== and that the fix breaks nothing: the pinned tests under it ==="
for suite in pow_tests p2mr_tests validation_tests versionbits_tests getarg_tests argsman_tests; do
    printf '  %-20s ' "$suite"
    timeout 1800 "$UNIT" --run_test="$suite" > "/work/repro/fix-$suite.log" 2>&1
    code=$?
    [ $code -eq 0 ] && echo "pass" || echo "FAIL (exit $code)"
done
printf '  %-20s ' "the whole unit suite"
timeout 5400 "$UNIT" > /work/repro/fix-unit.log 2>&1
code=$?
cases=$(grep -c "Entering test case" /work/repro/fix-unit.log 2>/dev/null)
if [ $code -eq 0 ]; then printf 'pass (%s cases entered, "%s")\n' "$cases" "$(grep -m1 'No errors detected' /work/repro/fix-unit.log)"
else printf 'FAIL (exit %s): %s\n' "$code" "$(grep -m1 -i 'error' /work/repro/fix-unit.log | cut -c1-90)"; fi

echo
echo "=== the accepted custom signet still works under the fix ==="
run "an accepted custom signet" --run_test=pow_tests -- -signetchallenge=51 -signetblocktime=150
run "a refused custom signet" --run_test=pow_tests -- -signetchallenge=51 -signetblocktime=11
