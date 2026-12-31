#!/bin/sh
# The previous look at the process that does not end picked the wrong process:
# the pattern matched the `timeout` wrapper, whose stack is a signal wait of
# its own and says nothing. This one picks the process by its own name and
# takes its state, its syscall, its wait channel and a stack of every thread.
#
#   run inside the task's container, as an ordinary job: sh /work/scripts/probe3.sh
set -u
UNIT=/work/build/bin/test_bitcoin
LIMIT=${LIMIT:-150}

pick() {
    for d in /proc/[0-9]*; do
        [ -r "$d/comm" ] || continue
        case "$(cat "$d/comm" 2>/dev/null)" in
            test_bitcoin)
                case "$(tr "\0" " " < "$d/cmdline" 2>/dev/null)" in
                    /work/build/bin/test_bitcoin*) basename "$d"; return;;
                esac;;
        esac
    done
}

look() {
    label="$1"; shift
    printf '\n--- %s\n' "$label"
    "$UNIT" "$@" > /tmp/p4.log 2>&1 &
    runner=$!
    sleep 25
    pid=$(pick)
    if [ -z "${pid:-}" ]; then
        printf '    it had already ended 25 s in\n'
    else
        printf '    the process named test_bitcoin: %s\n' "$pid"
        printf '    its command line: %s\n' "$(tr "\0" " " < /proc/$pid/cmdline | cut -c1-110)"
        printf '    state %s, threads %s\n' "$(awk '{print $3}' /proc/$pid/stat)" \
            "$(awk '/^Threads:/{print $2}' /proc/$pid/status)"
        printf '    syscall: %s\n' "$(cat /proc/$pid/syscall 2>/dev/null | cut -c1-70)"
        printf '    wait channel: %s\n' "$(cat /proc/$pid/wchan 2>/dev/null; echo)"
        printf '    cpu ticks now: %s\n' "$(awk '{print $14+$15}' /proc/$pid/stat)"
        sleep 15
        if [ -d "/proc/$pid" ]; then
            printf '    cpu ticks 15 s later: %s (a spin would climb)\n' "$(awk '{print $14+$15}' /proc/$pid/stat)"
            if command -v gdb >/dev/null 2>&1; then
                printf '    the stack of every thread:\n'
                timeout 90 gdb -p "$pid" -batch -ex "set pagination off" -ex "thread apply all bt" 2>/dev/null \
                    | grep -v "^\[" | head -40 | sed 's/^/      /'
            fi
        else
            printf '    it ended between 25 s and 40 s\n'
        fi
    fi
    kill "$runner" 2>/dev/null
    pkill -f "/work/build/bin/test_bitcoin --run_test" 2>/dev/null
    sleep 2
    printf '    what it had printed: %s fatal errors, %s assertions, %s aborts reported\n' \
        "$(grep -c 'fatal error' /tmp/p4.log)" "$(grep -c 'args.cpp:674' /tmp/p4.log)" \
        "$(grep -c SIGABRT /tmp/p4.log)"
    tail -2 /tmp/p4.log | sed 's/\x1b\[[0-9;]*m//g' | cut -c1-120 | sed 's/^/      /'
}

echo "=== the run that does not end, looked at properly ==="
look "three cases with a malformed deployment option" \
     --run_test=pow_tests/get_next_work,get_next_work_pow_limit,get_next_work_lower_limit_actual -- -vbparams=nonsense

echo
echo "=== and, as the control, a run of the same three cases with nothing set ==="
look "three cases, nothing set" \
     --run_test=pow_tests/get_next_work,get_next_work_pow_limit,get_next_work_lower_limit_actual

echo
echo "=== where the lock the assertion is taken under lives ==="
grep -n "cs_args" /work/pin/src/common/args.h | head -5 | sed 's/^/  /'
sed -n '666,676p' /work/pin/src/common/args.cpp | sed 's/^/  /'
