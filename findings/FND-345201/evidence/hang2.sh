#!/bin/sh
# Two things the first round left open about the run that does not end.
#
# 1. Whether it is the container's doing. A process killed by its own abort can
#    sit waiting while the kernel tries to write a core; that would be the
#    environment, not the code. So: what the core pattern is here, what the core
#    limit is, whether a plain program that aborts ends at once, and whether the
#    same run with the core limit set to zero ends.
# 2. The two-case probe printed nothing and exited 200, which is the test
#    framework refusing the argument, not a result. The separators it does take
#    are tried here until one runs two cases.
#
#   run inside the task's container, as an ordinary job: sh /work/scripts/hang2.sh
set -u
UNIT=/work/build/bin/test_bitcoin
LIMIT=${LIMIT:-70}

echo "=== 1. is the run that does not end the container's doing? ==="
printf '  the kernel core pattern here: %s\n' "$(cat /proc/sys/kernel/core_pattern 2>/dev/null || echo '(not readable)')"
printf '  the core limit of this shell: %s\n' "$(ulimit -c)"

cat > /tmp/ab.cpp <<'CPP'
#include <cstdlib>
int main() { abort(); }
CPP
if g++ -O0 -o /tmp/ab /tmp/ab.cpp 2>/tmp/ab.log; then
    printf '  a plain program whose only statement is abort(): '
    start=$(date +%s)
    timeout 30 /tmp/ab >/dev/null 2>&1
    code=$?
    printf 'exit %s after %s s\n' "$code" "$(( $(date +%s) - start ))"
else
    printf '  (the control program did not build: %s)\n' "$(head -1 /tmp/ab.log)"
fi

printf '  the suite that did not end, with the core limit at zero: '
start=$(date +%s)
( ulimit -c 0; timeout "$LIMIT" "$UNIT" --run_test=pow_tests -- -vbparams=nonsense >/tmp/h2.log 2>&1 )
code=$?
printf 'exit %s after %s s\n' "$code" "$(( $(date +%s) - start ))"
printf '    it had printed: %s\n' "$(grep -c 'fatal error' /tmp/h2.log) fatal errors"

printf '  and with the core limit unlimited: '
start=$(date +%s)
( ulimit -c unlimited 2>/dev/null; timeout "$LIMIT" "$UNIT" --run_test=pow_tests -- -vbparams=nonsense >/tmp/h3.log 2>&1 )
code=$?
printf 'exit %s after %s s\n' "$code" "$(( $(date +%s) - start ))"

echo
echo "=== 2. two cases in one run, with the separators the framework takes ==="
for spec in "pow_tests/get_next_work,pow_tests/get_next_work_pow_limit" \
            "pow_tests/get_next_work:pow_tests/get_next_work_pow_limit" \
            "pow_tests/get_next_work,get_next_work_pow_limit" \
            "pow_tests/get_next_work*"; do
    printf '  --run_test=%-56s ' "$spec"
    timeout "$LIMIT" "$UNIT" --run_test="$spec" --list_content 2>&1 | sed 's/\x1b\[[0-9;]*m//g' | grep -c '\*$' | tr '\n' ' '
    printf 'cases listed\n'
done

echo
echo "  the spelling that lists two, run with the option:"
spec="pow_tests/get_next_work,get_next_work_pow_limit"
printf '    --run_test=%s: ' "$spec"
timeout "$LIMIT" "$UNIT" --run_test="$spec" -- -vbparams=nonsense > /tmp/h4.log 2>&1
code=$?
case $code in
    124) printf 'still running after %s s, stopped there\n' "$LIMIT";;
    *) printf 'exit %s\n' "$code";;
esac
grep -i "fatal error\|Assertion\|last checkpoint\|failure is detected" /tmp/h4.log | sed 's/\x1b\[[0-9;]*m//g' | cut -c1-130 | sed 's/^/      /'

echo
echo "  and the first case of the suite alone, as the control:"
printf '    --run_test=pow_tests/get_next_work: '
timeout "$LIMIT" "$UNIT" --run_test=pow_tests/get_next_work -- -vbparams=nonsense > /tmp/h5.log 2>&1
printf 'exit %s\n' "$?"
grep -ci "assertion" /tmp/h5.log | sed 's/^/      assertion lines: /'
