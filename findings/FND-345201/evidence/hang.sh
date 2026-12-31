#!/bin/sh
# The one case in the sibling sweep that did not end on its own: the unit binary
# given a malformed deployment option prints the error the builder threw and then
# does not exit. It happened twice, in two suites, so it is looked at here on its
# own rather than cited from a run that was stopped by a timeout.
#
# What is asked:
#   - does it happen for one test case alone, or only for a whole suite
#   - is the process spinning or waiting (its own CPU time over twenty seconds)
#   - how many threads it has left
#   - does the same suite end normally when the option it is given is a refused
#     signet option instead, which throws from the same reader
#
#   run inside the task's container, as an ordinary job: sh /work/scripts/hang.sh
set -u
UNIT=/work/build/bin/test_bitcoin
LIMIT=${LIMIT:-120}

watch_run() {
    label="$1"; shift
    printf '\n--- %s\n' "$label"
    timeout "$LIMIT" "$UNIT" "$@" > /tmp/hang.log 2>&1 &
    job=$!
    sleep 25
    pid=$(ps ax -o pid=,args= | grep -v grep | grep "bin/test_bitcoin" | head -1 | awk '{print $1}')
    if [ -n "$pid" ] && [ -d "/proc/$pid" ]; then
        utime1=$(awk '{print $14+$15}' "/proc/$pid/stat" 2>/dev/null)
        threads1=$(awk '/^Threads:/{print $2}' "/proc/$pid/status" 2>/dev/null)
        state1=$(awk '{print $3}' "/proc/$pid/stat" 2>/dev/null)
        sleep 20
        if [ -d "/proc/$pid" ]; then
            utime2=$(awk '{print $14+$15}' "/proc/$pid/stat" 2>/dev/null)
            threads2=$(awk '/^Threads:/{print $2}' "/proc/$pid/status" 2>/dev/null)
            state2=$(awk '{print $3}' "/proc/$pid/stat" 2>/dev/null)
            printf '    still alive 45 s in: cpu ticks %s then %s (a spin would climb), threads %s then %s, state %s then %s\n' \
                "$utime1" "$utime2" "$threads1" "$threads2" "$state1" "$state2"
            printf '    the state of each of its threads: %s\n' \
                "$(for t in /proc/$pid/task/*/stat; do awk '{printf "%s ", $3}' "$t" 2>/dev/null; done)"
        else
            printf '    it ended between 25 s and 45 s (cpu ticks at 25 s: %s, threads %s)\n' "$utime1" "$threads1"
        fi
    else
        printf '    it had already ended 25 s in\n'
    fi
    wait $job
    code=$?
    case $code in
        124) printf '    stopped at the %s s limit, so it had not ended on its own\n' "$LIMIT";;
        0) printf '    exit 0\n';;
        *) printf '    exit %s\n' "$code";;
    esac
    printf '    the last three lines it printed:\n'
    tail -3 /tmp/hang.log | sed 's/\x1b\[[0-9;]*m//g' | sed 's/^/      /'
    printf '    how many cases it entered: %s, how many fatal errors it printed: %s\n' \
        "$(grep -c 'Entering test case' /tmp/hang.log)" "$(grep -c 'fatal error' /tmp/hang.log)"
}

echo "=== the unit binary given a malformed deployment option ==="
watch_run "a whole suite: pow_tests, malformed deployment option" --run_test=pow_tests -- -vbparams=nonsense
watch_run "one case of it: pow_tests/get_next_work, same option" --run_test=pow_tests/get_next_work -- -vbparams=nonsense
watch_run "a whole suite: p2mr_tests, same option" --run_test=p2mr_tests -- -vbparams=nonsense

echo
echo "=== the controls, which throw from the same reader through the other option ==="
watch_run "pow_tests, a refused custom signet" --run_test=pow_tests -- -signetchallenge=51 -signetblocktime=11
watch_run "pow_tests, nothing set" --run_test=pow_tests

echo
echo "=== and the same option given to the node itself, which is the caller that matters ==="
printf '  bitcoind -vbparams=nonsense -chain=main: '
mkdir -p /tmp/hangdd
timeout 60 /work/build/bin/bitcoind -datadir=/tmp/hangdd -vbparams=nonsense -printtoconsole=1 > /tmp/dd.log 2>&1
printf 'exit %s\n' "$?"
tail -2 /tmp/dd.log | sed 's/^/    /'
rm -rf /tmp/hangdd
