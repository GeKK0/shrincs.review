#!/bin/sh
# The four findings carried over from sibling targets, each looked for in the
# code this lease covers, by running the search and the tests rather than by
# reading alone.
#
#   run inside the task's container, as an ordinary job: sh /work/scripts/port.sh
set -u
PIN=/work/pin
UNIT=/work/build/bin/test_bitcoin

echo "=============================================================="
echo "1-3. three findings about a cluster signing service"
echo "=============================================================="
echo "--- the names those findings turn on, counted over this pin's sources"
for sym in "Hub" "listen(" "key_setup" "mesh" "seat" "share" "WOTS"; do
    n=$(grep -rl "$sym" "$PIN/src" 2>/dev/null | wc -l | tr -d ' ')
    printf '    files naming %-12s %s\n' "\"$sym\":" "$n"
done
echo "--- what the two files naming WOTS are, and whether either exchanges shares"
for f in $(grep -rl "WOTS" "$PIN/src" 2>/dev/null); do
    printf '    %s: %s lines, functions: %s\n' "$(echo "$f" | sed 's|/work/pin/||')" \
        "$(wc -l < "$f" | tr -d ' ')" \
        "$(grep -c '^[A-Za-z].*(' "$f" | tr -d ' ')"
    printf '      lines that send or receive anything: %s\n' \
        "$(grep -c -i "send\|recv\|socket\|peer\|party\|round" "$f" | tr -d ' ')"
done
echo "    (those three findings are about a service that exchanges shares between parties;"
echo "     this pin is a node, and the signing code it carries verifies and signs locally)"

echo
echo "=============================================================="
echo "4. a finding about variable-time scalar work on a secret value"
echo "=============================================================="
echo "--- the P-521 code this pin carries"
ls "$PIN/src/crypto" | grep -i "p521\|shrincs" | sed 's/^/    /'
echo "--- what it exposes"
grep -n "^[A-Za-z].*(" "$PIN/src/crypto/p521.h" | head -20 | sed 's/^/    /'
echo "--- whether any of it takes a secret key"
grep -n -i "seckey\|secret\|privkey" "$PIN/src/crypto/p521.h" | head -10 | sed 's/^/    /'
echo "--- whether it calls anything named as variable time"
printf '    calls to _var functions in p521.cpp: %s\n' "$(grep -c "_var(" "$PIN/src/crypto/p521.cpp" | tr -d ' ')"
printf '    calls to _var functions in shrincs.cpp: %s\n' "$(grep -c "_var(" "$PIN/src/crypto/shrincs.cpp" | tr -d ' ')"
echo "--- and what the finding's own function is called here"
grep -rn "keypair_tweak_add" "$PIN/src" 2>/dev/null | sed 's|/work/pin/||' | sed 's/^/    /'

echo
echo "--- the tests this pin has for that code, run"
for suite in p521_tests shrincs_tests; do
    timeout 1800 "$UNIT" --run_test="$suite" > "/work/repro/port-$suite.log" 2>&1
    code=$?
    if [ $code -eq 0 ]; then printf '    %-16s pass\n' "$suite"
    else printf '    %-16s FAIL (exit %s): %s\n' "$suite" "$code" \
         "$(grep -m1 -i 'error' "/work/repro/port-$suite.log" | sed 's/\x1b\[[0-9;]*m//g' | cut -c1-90)"; fi
done

echo
echo "--- the control: the same search for a name this pin certainly has"
printf '    files naming CreateChainParams: %s\n' "$(grep -rl "CreateChainParams" "$PIN/src" 2>/dev/null | wc -l | tr -d ' ')"
printf '    files naming ReadSigNetArgs:    %s\n' "$(grep -rl "ReadSigNetArgs" "$PIN/src" 2>/dev/null | wc -l | tr -d ' ')"
