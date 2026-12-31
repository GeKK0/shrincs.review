#!/bin/sh
# The sibling callers, run cleanly: the earlier attempt shared its output file
# with an interrupted run of the same thing, so that file was thrown away and
# this one writes somewhere of its own.
#
# What is asked: the registration is safe in its three callers, but the same
# parameter builder is called by unit tests that hand it the fixture's own
# manager, which the fixture has already parsed into. If the options are on the
# test binary's own command line, those callers read them.
#
# Each case is a run of its own with its own limit, and the status printed is
# that run's own.
#
#   run inside the task's container, as an ordinary job: sh /work/scripts/siblings2.sh
set -u
UNIT=/work/build/bin/test_bitcoin
LIMIT=${LIMIT:-200}

one() {
    suite="$1"; shift
    label="$1"; shift
    printf '  %-18s with %-32s -> ' "$suite" "[$label]"
    if [ $# -eq 0 ]; then
        timeout "$LIMIT" "$UNIT" --run_test="$suite" > /tmp/sib.log 2>&1
    else
        timeout "$LIMIT" "$UNIT" --run_test="$suite" -- "$@" > /tmp/sib.log 2>&1
    fi
    code=$?
    msg=$(grep -m1 -i "fatal error\|std::runtime_error" /tmp/sib.log | sed 's/\x1b\[[0-9;]*m//g' | cut -c1-95)
    case $code in
        0) echo "exit 0, no error";;
        124) echo "still running after $LIMIT s, stopped there; it had printed: ${msg:-nothing}";;
        *) echo "exit $code: ${msg:-no error line}";;
    esac
}

echo "=== where each suite gets the manager it hands the builder ==="
grep -n "CreateChainParams" /work/pin/src/test/p2mr_tests.cpp /work/pin/src/test/validation_tests.cpp \
     /work/pin/src/test/pow_tests.cpp /work/pin/src/test/versionbits_tests.cpp 2>/dev/null \
    | sed 's|/work/pin/||' | sed 's/^/  /'

echo
echo "=== each suite, with nothing set and then with options an operator could pass ==="
for suite in p2mr_tests validation_tests pow_tests versionbits_tests; do
    one "$suite" "nothing set"
    one "$suite" "a refused custom signet" -signetchallenge=51 -signetblocktime=11
    one "$suite" "a challenge that is not hex" -signetchallenge=zz
    one "$suite" "an accepted custom signet" -signetchallenge=51 -signetblocktime=150
    one "$suite" "a malformed deployment option" -vbparams=nonsense
done

echo
echo "=== the control: a suite that never calls the builder ==="
one "getarg_tests" "a refused custom signet" -signetchallenge=51 -signetblocktime=11
one "argsman_tests" "a refused custom signet" -signetchallenge=51 -signetblocktime=11
