#!/bin/sh
# The run of three cases did not end under every earlier measurement, and ended
# within 25 seconds when the last probe started it without the `timeout`
# wrapper. So the wrapper itself is now a suspect, which would make the
# non-termination a property of my harness and not of the code.
#
# Each way of starting the same command is run five times and timed by the
# clock: with the wrapper, with the wrapper in foreground mode, with none, and
# with none inside a new process group.
#
#   run inside the task's container, as an ordinary job: sh /work/scripts/probe4.sh
set -u
UNIT=/work/build/bin/test_bitcoin
CASES=pow_tests/get_next_work,get_next_work_pow_limit,get_next_work_lower_limit_actual
LIMIT=${LIMIT:-45}

row() {
    label="$1"; shift
    printf '  %-34s ' "$label"
    for i in 1 2 3 4 5; do
        start=$(date +%s)
        "$@" > /tmp/p5.log 2>&1
        code=$?
        took=$(( $(date +%s) - start ))
        printf '%s/%ss ' "$code" "$took"
    done
    printf '\n'
}

echo "=== the same three cases with the malformed option, started four ways, five times each ==="
echo "    (the status and the seconds it took; $LIMIT s means the wrapper stopped it)"
row "with timeout" timeout "$LIMIT" "$UNIT" --run_test="$CASES" -- -vbparams=nonsense
row "with timeout --foreground" timeout --foreground "$LIMIT" "$UNIT" --run_test="$CASES" -- -vbparams=nonsense
row "with no wrapper at all" "$UNIT" --run_test="$CASES" -- -vbparams=nonsense
row "with setsid, a new session" setsid "$UNIT" --run_test="$CASES" -- -vbparams=nonsense

echo
echo "=== the whole suite, the same four ways, three times each ==="
row2() {
    label="$1"; shift
    printf '  %-34s ' "$label"
    for i in 1 2 3; do
        start=$(date +%s)
        "$@" > /tmp/p6.log 2>&1
        code=$?
        printf '%s/%ss ' "$code" "$(( $(date +%s) - start ))"
    done
    printf '\n'
}
row2 "with timeout" timeout "$LIMIT" "$UNIT" --run_test=pow_tests -- -vbparams=nonsense
row2 "with timeout --foreground" timeout --foreground "$LIMIT" "$UNIT" --run_test=pow_tests -- -vbparams=nonsense
row2 "with no wrapper at all" "$UNIT" --run_test=pow_tests -- -vbparams=nonsense
row2 "with setsid" setsid "$UNIT" --run_test=pow_tests -- -vbparams=nonsense

echo
echo "=== what a run with no wrapper prints, in full ==="
"$UNIT" --run_test="$CASES" -- -vbparams=nonsense > /tmp/p7.log 2>&1
printf '  exit %s\n' "$?"
sed 's/\x1b\[[0-9;]*m//g' /tmp/p7.log | sed 's/^/    /'
