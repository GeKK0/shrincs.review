#!/bin/sh
# What the sibling sweep turned up, taken apart: the unit binary given a node
# option that makes a chain-parameter read throw does not simply fail the case.
# It fails the first case, and then the second case dies in the registration
# itself with the duplicate-registration assertion, after which the process does
# not end.
#
# What is asked here, each run its own process with its own status:
#   - which case prints which of the two errors
#   - whether two cases are enough, and whether one case alone is clean
#   - whether a throw from a case body does the same thing as a throw from the
#     fixture's constructor, which is the difference that would explain it
#   - whether the suites whose later cases pass after a body throw really do pass
#
#   run inside the task's container, as an ordinary job: sh /work/scripts/cascade.sh
set -u
UNIT=/work/build/bin/test_bitcoin
LIMIT=${LIMIT:-90}

run() {
    label="$1"; shift
    printf '\n--- %s\n' "$label"
    printf '    %s\n' "test_bitcoin $*"
    timeout "$LIMIT" "$UNIT" "$@" > /tmp/casc.log 2>&1
    code=$?
    case $code in
        0) printf '    exit 0\n';;
        124) printf '    still running after %s s, stopped there\n' "$LIMIT";;
        *) printf '    exit %s\n' "$code";;
    esac
    printf '    what it printed about errors:\n'
    grep -i "fatal error\|Assertion\|runtime_error\|last checkpoint\|failure is detected\|No errors detected" /tmp/casc.log \
        | sed 's/\x1b\[[0-9;]*m//g' | cut -c1-150 | sed 's/^/      /'
}

echo "=== the cases of pow_tests, in the order the binary runs them ==="
"$UNIT" --run_test=pow_tests --list_content 2>&1 | sed 's/\x1b\[[0-9;]*m//g' | sed 's/^/  /'

echo
echo "=== a malformed deployment option, which the fixture's own SelectParams reads ==="
run "one case alone" --run_test=pow_tests/get_next_work -- -vbparams=nonsense
run "the same case twice over, as two cases" --run_test=pow_tests/get_next_work,pow_tests/get_next_work_pow_limit -- -vbparams=nonsense
run "the whole suite" --run_test=pow_tests -- -vbparams=nonsense

echo
echo "=== the control: a refused custom signet, which only a case body reads ==="
run "the case that reads it, alone" --run_test=pow_tests/ChainParams_SIGNET_sanity -- -signetchallenge=51 -signetblocktime=11
run "that case and another after it" --run_test=pow_tests/ChainParams_SIGNET_sanity,pow_tests/ChainParams_REGTEST_sanity -- -signetchallenge=51 -signetblocktime=11
run "the whole suite" --run_test=pow_tests -- -signetchallenge=51 -signetblocktime=11

echo
echo "=== the control: nothing set ==="
run "the whole suite" --run_test=pow_tests

echo
echo "=== the same deployment option, the other two spellings of it ==="
run "an activation height that is not a number" --run_test=pow_tests -- -testactivationheight=segwit@notanumber
run "a tripwire key of the wrong length" --run_test=pow_tests -- -testp2mrtripwirekey=ff

echo
echo "=== and where the assertion lives ==="
sed -n '666,680p' /work/pin/src/common/args.cpp | sed 's/^/  /'
