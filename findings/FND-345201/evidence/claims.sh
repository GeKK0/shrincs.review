#!/bin/sh
# Move 3: the claims the pin makes about the two options, each checked against
# what the code does. Read-only, no build. (The earlier round put this and the
# variant hunt in one file; each has its own run and its own file now.)
#
#   run inside the task's container, as an ordinary job: sh /work/scripts/claims.sh
set -u
PIN=/work/pin

echo "=== Move 3: the claims the pin makes about the two options ==="

echo
echo "--- claim 1: the help text says the default is 600 seconds"
grep -n "signetblocktime=<seconds>" "$PIN/src/chainparamsbase.cpp" | sed 's/^/  /'
echo "  what the signet builder does with it:"
grep -n "pow_target_spacing" "$PIN/src/kernel/chainparams.cpp" | sed 's/^/    /'
echo "  and what the other chains use, for comparison:"
grep -n "nPowTargetSpacing = " "$PIN/src/kernel/chainparams.cpp" | sed 's/^/    /'

echo
echo "--- claim 2: the help text says the difficulty still adjusts every two weeks' worth of blocks"
grep -n "nPowTargetTimespan" "$PIN/src/kernel/chainparams.cpp" | sed 's/^/    /'
echo "  the constant the check divides by:"
grep -n "TIMESPAN\|1209600\|14 \* 24" "$PIN/src/chainparams.cpp" | sed 's/^/    /'

echo
echo "--- claim 3: the reader's own comment, and the lines it stands over"
sed -n '107,135p' "$PIN/src/chainparams.cpp" | sed 's/^/  /'

echo
echo "--- claim 4: the help text says every node needs the same value"
grep -rn "signetblocktime" "$PIN/doc" 2>/dev/null | head -8 | sed 's/^/  /'
printf '  mentions in doc/: %s\n' "$(grep -rn 'signetblocktime' "$PIN/doc" 2>/dev/null | wc -l | tr -d ' ')"

echo
echo "--- claim 5: both options are registered as refusing negation"
grep -n "DISALLOW_NEGATION" "$PIN/src/chainparamsbase.cpp" | sed 's/^/  /'

echo
echo "--- claim 6: what setup_common.h says about the manager the fixture hands around"
sed -n '78,95p' "$PIN/src/test/util/setup_common.h" | sed 's/^/  /'

echo
echo "--- claim 7: the comment over the clear in the fixture's destructor"
sed -n '251,270p' "$PIN/src/test/util/setup_common.cpp" | sed 's/^/  /'

echo
echo "--- claim 8: what the test binary's own help says about passing node options to it"
sed -n '19,32p' "$PIN/src/test/main.cpp" | sed 's/^/  /'
