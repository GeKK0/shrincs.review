#!/bin/sh
# The previous probe showed the run not ending five times out of five under the
# `timeout` wrapper and five out of five under its foreground mode, and then
# stalled for good on the row that uses no wrapper at all - which is itself the
# answer, but it left the script hanging.
#
# This one starts each run as an ordinary background job of the shell, with no
# wrapper process in between, and watches it with a clock of its own, so an
# unwrapped run can be measured and still be stopped.
#
#   run inside the task's container, as an ordinary job: sh /work/scripts/probe5.sh
set -u
UNIT=/work/build/bin/test_bitcoin
CASES=pow_tests/get_next_work,get_next_work_pow_limit,get_next_work_lower_limit_actual
LIMIT=${LIMIT:-40}

watch_one() {
    "$@" > /tmp/p8.log 2>&1 &
    pid=$!
    waited=0
    while [ "$waited" -lt "$LIMIT" ]; do
        kill -0 "$pid" 2>/dev/null || break
        sleep 1
        waited=$((waited + 1))
    done
    if kill -0 "$pid" 2>/dev/null; then
        kill -9 "$pid" 2>/dev/null
        wait "$pid" 2>/dev/null
        printf 'did not end in %ss ' "$LIMIT"
    else
        wait "$pid"
        printf 'exit %s/%ss ' "$?" "$waited"
    fi
}

row() {
    label="$1"; shift
    reps="$1"; shift
    printf '  %-40s ' "$label"
    i=0
    while [ "$i" -lt "$reps" ]; do
        watch_one "$@"
        i=$((i + 1))
    done
    printf '\n'
}

echo "=== three cases with the malformed option, started with no wrapper ==="
row "no wrapper, three cases" 3 "$UNIT" --run_test="$CASES" -- -vbparams=nonsense
row "no wrapper, the whole suite" 2 "$UNIT" --run_test=pow_tests -- -vbparams=nonsense
row "no wrapper, two cases" 3 "$UNIT" --run_test=pow_tests/get_next_work,get_next_work_pow_limit -- -vbparams=nonsense
row "no wrapper, one case" 3 "$UNIT" --run_test=pow_tests/get_next_work -- -vbparams=nonsense

echo
echo "=== the controls, also with no wrapper ==="
row "nothing set, three cases" 2 "$UNIT" --run_test="$CASES"
row "nothing set, the whole suite" 2 "$UNIT" --run_test=pow_tests
row "the signal catching off, three cases" 2 "$UNIT" --run_test="$CASES" --catch_system_error=no -- -vbparams=nonsense
row "the signal catching off, the whole suite" 2 "$UNIT" --run_test=pow_tests --catch_system_error=no -- -vbparams=nonsense

echo
echo "=== and what such a run is waiting on, taken from the process itself ==="
"$UNIT" --run_test="$CASES" -- -vbparams=nonsense > /tmp/p9.log 2>&1 &
job=$!
sleep 20
if kill -0 "$job" 2>/dev/null; then
    printf '  it is still alive after 20 s, as process %s\n' "$job"
    printf '  its name: %s\n' "$(cat /proc/$job/comm 2>/dev/null)"
    printf '  state %s, threads %s\n' "$(awk '{print $3}' /proc/$job/stat 2>/dev/null)" \
        "$(awk '/^Threads:/{print $2}' /proc/$job/status 2>/dev/null)"
    printf '  syscall: %s\n' "$(cut -d' ' -f1 /proc/$job/syscall 2>/dev/null)"
    printf '  wait channel: %s\n' "$(cat /proc/$job/wchan 2>/dev/null; echo)"
    printf '  cpu ticks: %s' "$(awk '{print $14+$15}' /proc/$job/stat 2>/dev/null)"
    sleep 10
    printf ' then %s ten seconds later\n' "$(awk '{print $14+$15}' /proc/$job/stat 2>/dev/null)"
    if command -v gdb >/dev/null 2>&1; then
        echo "  the stack of every thread:"
        timeout 90 gdb -p "$job" -batch -ex "set pagination off" -ex "thread apply all bt" 2>/dev/null \
            | grep -v "^\[New\|^\[Thread" | head -35 | sed 's/^/    /'
    fi
    kill -9 "$job" 2>/dev/null
else
    echo "  it ended within 20 s"
fi
wait 2>/dev/null
printf '  what it had printed: %s fatal errors, %s assertions, %s aborts\n' \
    "$(grep -c 'fatal error' /tmp/p9.log)" "$(grep -c 'args.cpp:674' /tmp/p9.log)" "$(grep -c SIGABRT /tmp/p9.log)"
