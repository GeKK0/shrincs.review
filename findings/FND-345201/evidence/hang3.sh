#!/bin/sh
# Where the line is: one case ends cleanly, two cases end with the abort
# reported, and a whole suite does not end at all. This counts up from one case
# to four to find where it stops ending, and does the same for the suite that
# showed it first.
#
#   run inside the task's container, as an ordinary job: sh /work/scripts/hang3.sh
set -u
UNIT=/work/build/bin/test_bitcoin
LIMIT=${LIMIT:-70}

try() {
    label="$1"; spec="$2"
    printf '  %-26s ' "$label"
    start=$(date +%s)
    timeout "$LIMIT" "$UNIT" --run_test="$spec" -- -vbparams=nonsense > /tmp/h6.log 2>&1
    code=$?
    took=$(( $(date +%s) - start ))
    aborts=$(grep -c "SIGABRT" /tmp/h6.log)
    asserts=$(grep -c "args.cpp:674" /tmp/h6.log)
    case $code in
        124) printf 'did not end (stopped at %s s)' "$LIMIT";;
        *) printf 'exit %-4s after %2s s' "$code" "$took";;
    esac
    printf '  aborts reported: %s, registration assertions: %s\n' "$aborts" "$asserts"
}

echo "=== counting the cases up, each run with the same malformed deployment option ==="
try "1 case" "pow_tests/get_next_work"
try "2 cases" "pow_tests/get_next_work,get_next_work_pow_limit"
try "3 cases" "pow_tests/get_next_work,get_next_work_pow_limit,get_next_work_lower_limit_actual"
try "4 cases" "pow_tests/get_next_work,get_next_work_pow_limit,get_next_work_lower_limit_actual,get_next_work_upper_limit_actual"
try "the whole suite (15)" "pow_tests"

echo
echo "=== the same count in the other suite it was seen in ==="
try "1 case" "p2mr_tests/script_vectors"
try "2 cases" "p2mr_tests/script_vectors,hybrid_secp256k1_vectors"
try "3 cases" "p2mr_tests/script_vectors,hybrid_secp256k1_vectors,p521_signature_cache_entry"
try "the whole suite (6)" "p2mr_tests"

echo
echo "=== the control: the same counts with nothing set ==="
for spec in "pow_tests/get_next_work" \
            "pow_tests/get_next_work,get_next_work_pow_limit,get_next_work_lower_limit_actual" \
            "pow_tests"; do
    printf '  %-62s ' "--run_test=$spec"
    timeout "$LIMIT" "$UNIT" --run_test="$spec" > /tmp/h7.log 2>&1
    printf 'exit %s\n' "$?"
done
