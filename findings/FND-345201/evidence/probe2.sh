#!/bin/sh
# What the review asked for, on the pinned tree, before anything is patched.
#
# 1. The flag the tree's own CTest registration passes: --catch_system_error=no.
#    With it the framework installs no handler for the abort, so the question is
#    whether the run still fails to end. The same counts are run with and
#    without it, and the CTest command line itself is run as the tree writes it.
# 2. The node given the other two options, so the sentence about the node rests
#    on all three and not on one.
# 3. What the process that does not end is waiting on: its syscall, its wait
#    channel and, if a debugger is there, its stack.
#
#   run inside the task's container, as an ordinary job: sh /work/scripts/probe2.sh
set -u
UNIT=/work/build/bin/test_bitcoin
DD=/work/build/bin/bitcoind
LIMIT=${LIMIT:-60}

run() {
    label="$1"; shift
    printf '  %-54s ' "$label"
    timeout "$LIMIT" "$UNIT" "$@" > /tmp/p2.log 2>&1
    code=$?
    case $code in
        124) printf 'did not end (stopped at %s s)' "$LIMIT";;
        *) printf 'exit %-4s' "$code";;
    esac
    printf '  aborts: %s, assertions: %s, fatal errors: %s\n' \
        "$(grep -c SIGABRT /tmp/p2.log)" "$(grep -c 'args.cpp:674' /tmp/p2.log)" \
        "$(grep -c 'fatal error' /tmp/p2.log)"
}

echo "=== 1. the framework's signal catching, which the tree's CTest line turns off ==="
echo "--- as the tree registers its suites (src/test/CMakeLists.txt:198), with the option appended"
run "pow_tests, CTest's own flags, malformed deployment option" --run_test=pow_tests \
    --catch_system_error=no --log_level=test_suite -- -printtoconsole=1 -vbparams=nonsense
run "p2mr_tests, the same" --run_test=p2mr_tests \
    --catch_system_error=no --log_level=test_suite -- -printtoconsole=1 -vbparams=nonsense
echo "--- the counts with the catching turned off"
run "1 case, catching off" --run_test=pow_tests/get_next_work --catch_system_error=no -- -vbparams=nonsense
run "2 cases, catching off" --run_test=pow_tests/get_next_work,get_next_work_pow_limit --catch_system_error=no -- -vbparams=nonsense
run "3 cases, catching off" --run_test=pow_tests/get_next_work,get_next_work_pow_limit,get_next_work_lower_limit_actual --catch_system_error=no -- -vbparams=nonsense
run "the whole suite, catching off" --run_test=pow_tests --catch_system_error=no -- -vbparams=nonsense
echo "--- the same four with the catching left on, as the default is"
run "1 case" --run_test=pow_tests/get_next_work -- -vbparams=nonsense
run "2 cases" --run_test=pow_tests/get_next_work,get_next_work_pow_limit -- -vbparams=nonsense
run "3 cases" --run_test=pow_tests/get_next_work,get_next_work_pow_limit,get_next_work_lower_limit_actual -- -vbparams=nonsense
run "the whole suite" --run_test=pow_tests -- -vbparams=nonsense
echo "--- and the controls with nothing set"
run "the whole suite, catching off, nothing set" --run_test=pow_tests --catch_system_error=no
run "the whole suite, nothing set" --run_test=pow_tests

echo
echo "=== 2. the node given each of the three options ==="
for opt in -vbparams=nonsense -testactivationheight=segwit@notanumber -testp2mrtripwirekey=ff; do
    mkdir -p /tmp/dd2
    printf '  bitcoind %-40s ' "$opt"
    timeout 60 "$DD" -datadir=/tmp/dd2 -printtoconsole=1 "$opt" > /tmp/dd2.log 2>&1
    printf 'exit %s: %s\n' "$?" "$(grep -m1 -i "^Error\|error:" /tmp/dd2.log | cut -c1-95)"
    rm -rf /tmp/dd2
done
mkdir -p /tmp/dd3
printf '  bitcoind with nothing set (control, it is stopped after 20 s): '
timeout 20 "$DD" -datadir=/tmp/dd3 -printtoconsole=1 -connect=0 > /tmp/dd3.log 2>&1
printf 'exit %s, last line: %s\n' "$?" "$(tail -1 /tmp/dd3.log | cut -c1-80)"
rm -rf /tmp/dd3

echo
echo "=== 3. what the run that does not end is waiting on ==="
timeout 120 "$UNIT" --run_test=pow_tests/get_next_work,get_next_work_pow_limit,get_next_work_lower_limit_actual \
    -- -vbparams=nonsense > /tmp/p3.log 2>&1 &
sleep 20
pid=$(ps ax -o pid=,args= | grep -v grep | grep "bin/test_bitcoin --run_test=pow_tests/get_next_work," | head -1 | awk '{print $1}')
if [ -n "${pid:-}" ] && [ -d "/proc/$pid" ]; then
    printf '  the process: %s\n' "$pid"
    printf '  its state: %s\n' "$(awk '{print $3}' /proc/$pid/stat)"
    printf '  its syscall (number first, then its arguments): %s\n' "$(cat /proc/$pid/syscall 2>/dev/null)"
    printf '  its wait channel: %s\n' "$(cat /proc/$pid/wchan 2>/dev/null; echo)"
    printf '  threads: %s\n' "$(awk '/^Threads:/{print $2}' /proc/$pid/status)"
    for t in /proc/$pid/task/*; do
        printf '    thread %s: state %s, syscall %s\n' "$(basename "$t")" \
            "$(awk '{print $3}' "$t/stat" 2>/dev/null)" "$(cut -d' ' -f1 "$t/syscall" 2>/dev/null)"
    done
    echo "  (on this machine syscall 98 is futex, which is how a thread waits for a lock)"
    if command -v gdb >/dev/null 2>&1; then
        echo "  a debugger is here; the stack of the stuck thread:"
        timeout 60 gdb -p "$pid" -batch -ex "thread apply all bt" 2>/dev/null | head -25 | sed 's/^/    /'
    else
        echo "  no debugger in this image, so no stack"
    fi
    printf '  the last thing it printed: %s\n' "$(tail -1 /tmp/p3.log | sed 's/\x1b\[[0-9;]*m//g' | cut -c1-90)"
else
    echo "  it had already ended; nothing to look at"
fi
wait
printf '  the run ended with: exit %s\n' "$?"
