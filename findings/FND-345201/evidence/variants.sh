#!/bin/sh
# Move 12: the same shape counted over the tree -- every place that reads the
# argument manager and throws, every caller of the three entry points the
# question names, and every fixture that hands a parsed manager on. Read-only.
#
#   run inside the task's container, as an ordinary job: sh /work/scripts/variants.sh
set -u
PIN=/work/pin

echo "=== Move 12: the same shape counted over the tree ==="

echo
echo "--- readers that throw on what the manager holds"
printf '  throw sites in src/chainparams.cpp: %s\n' "$(grep -c 'throw std::runtime_error' "$PIN/src/chainparams.cpp")"
printf '    of them in the signet reader (L107-135): %s\n' "$(sed -n '107,135p' "$PIN/src/chainparams.cpp" | grep -c 'throw std::runtime_error')"
printf '    of them in the deployment reader every chain shares (L26-95): %s\n' "$(sed -n '26,95p' "$PIN/src/chainparams.cpp" | grep -c 'throw std::runtime_error')"
echo "  the options those two readers consult:"
sed -n '26,135p' "$PIN/src/chainparams.cpp" | grep -o '"-[a-z0-9]*"' | sort -u | sed 's/^/    /'

echo
echo "--- every caller of the three entry points"
printf '  SetupServerArgs:\n'
grep -rn "SetupServerArgs(" "$PIN/src" --include=*.cpp | grep -v "void SetupServerArgs" | sed "s|$PIN/||" | sed 's/^/    /'
printf '  SelectParams:\n'
grep -rn "SelectParams(" "$PIN/src" --include=*.cpp | grep -v "void SelectParams" | sed "s|$PIN/||" | sed 's/^/    /'
printf '  CreateChainParams:\n'
grep -rn "CreateChainParams(" "$PIN/src" --include=*.cpp --include=*.h | sed "s|$PIN/||" | sed 's/^/    /'

echo
echo "--- the binaries that pass their own command line into the fixture"
grep -rn "G_TEST_COMMAND_LINE_ARGUMENTS" "$PIN/src" --include=*.cpp --include=*.h | sed "s|$PIN/||" | sed 's/^/  /'

echo
echo "--- the fixtures and helpers that reuse one manager across setups"
grep -rn "m_node.args = &gArgs\|gArgs.ClearArgs()\|ClearArgs()" "$PIN/src" --include=*.cpp --include=*.h | sed "s|$PIN/||" | sed 's/^/  /'

echo
echo "--- other asserts in the argument manager that a reused manager could reach"
grep -n "Assert(\|assert(" "$PIN/src/common/args.cpp" | sed 's/^/  /'

echo
echo "--- and what the same registration does in the other two binaries that call it"
grep -n "SetupServerArgs" "$PIN/src/bitcoind.cpp" "$PIN/src/qt/bitcoin.cpp" "$PIN/src/test/util/setup_common.cpp" | sed "s|$PIN/||" | sed 's/^/  /'
grep -n "ParseParameters" "$PIN/src/bitcoind.cpp" "$PIN/src/qt/bitcoin.cpp" "$PIN/src/test/util/setup_common.cpp" | sed "s|$PIN/||" | sed 's/^/  /'
