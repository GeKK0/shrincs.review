#!/bin/sh
# The rest of the sibling sweep: the previous run reached the P2MR suite and all
# but the last case of the validation suite before its host-side turn ended, so
# what it printed stands and this run takes the cases it did not reach.
#
#   run inside the task's container, as an ordinary job: sh /work/scripts/siblings3.sh
set -u
UNIT=/work/build/bin/test_bitcoin
LIMIT=${LIMIT:-150}

one() {
    suite="$1"; shift
    label="$1"; shift
    printf '  %-18s with %-32s -> ' "$suite" "[$label]"
    if [ $# -eq 0 ]; then
        timeout "$LIMIT" "$UNIT" --run_test="$suite" > /tmp/sib3.log 2>&1
    else
        timeout "$LIMIT" "$UNIT" --run_test="$suite" -- "$@" > /tmp/sib3.log 2>&1
    fi
    code=$?
    msg=$(grep -m1 -i "fatal error\|std::runtime_error" /tmp/sib3.log | sed 's/\x1b\[[0-9;]*m//g' | cut -c1-95)
    case $code in
        0) echo "exit 0, no error";;
        124) echo "still running after $LIMIT s, stopped there; it had printed: ${msg:-nothing}";;
        *) echo "exit $code: ${msg:-no error line}";;
    esac
}

echo "=== the cases the previous run did not reach ==="
one "validation_tests" "a malformed deployment option" -vbparams=nonsense
for suite in pow_tests versionbits_tests; do
    one "$suite" "nothing set"
    one "$suite" "a refused custom signet" -signetchallenge=51 -signetblocktime=11
    one "$suite" "a challenge that is not hex" -signetchallenge=zz
    one "$suite" "an accepted custom signet" -signetchallenge=51 -signetblocktime=150
    one "$suite" "a malformed deployment option" -vbparams=nonsense
done

echo
echo "=== the control: suites that never call the parameter builder ==="
one "getarg_tests" "a refused custom signet" -signetchallenge=51 -signetblocktime=11
one "argsman_tests" "a refused custom signet" -signetchallenge=51 -signetblocktime=11
one "getarg_tests" "a malformed deployment option" -vbparams=nonsense
