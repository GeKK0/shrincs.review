#!/bin/sh
# One build, and then each move of the hunt run on its own with an output file
# of its own. The earlier rounds put several moves in one file, which is not
# what the record owes: a move that was run is named with the file its own run
# wrote.
#
# Built in: the question's own cases, the four moves of the first batch, the two
# of the second, and the registration called twice with nothing cleared.
#
#   run inside the task's container, in a build slot: sh /work/scripts/cases_d.sh
set -u
PIN=/work/pin
BUILD=/work/build
UNIT=$BUILD/bin/test_bitcoin
ORIG=/work/harness/orig
JOBS=${JOBS:-2}
CMAKELISTS=$PIN/src/test/CMakeLists.txt
mkdir -p "$ORIG" /work/repro
[ -f "$ORIG/test_CMakeLists.txt" ] || cp "$CMAKELISTS" "$ORIG/test_CMakeLists.txt"

echo "=============================================================="
echo "the build, with every case of the hunt in it"
echo "=============================================================="
for f in reuse_tests.cpp moves_tests.cpp moves_b_tests.cpp reuse2_tests.cpp; do
    cp "/work/scripts/$f" "$PIN/src/test/$f"
done
python3 -I - "$CMAKELISTS" <<'PY'
import io, re, sys
p = sys.argv[1]
t = io.open(p).read()
added = []
for f in ("reuse_tests.cpp", "moves_tests.cpp", "moves_b_tests.cpp", "reuse2_tests.cpp"):
    if f not in t:
        m = re.search(r"^(\s+)([a-z0-9_]+_tests\.cpp)$", t, re.M)
        t = t[:m.start()] + m.group(1) + f + "\n" + t[m.start():]
        added.append(f)
io.open(p, "w").write(t)
print("  registered:", ", ".join(added) if added else "(all were already there)")
PY
cmake --build "$BUILD" -j "$JOBS" --target test_bitcoin > /work/repro/cases_d-build.log 2>&1
code=$?
echo "  build exit: $code"
[ $code -eq 0 ] || { grep -m5 "error:" /work/repro/cases_d-build.log | sed 's/^/    /'; exit 1; }

# $1 the output file, $2 the case, $3 what the run is for
alone() {
    out="$1"; case="$2"; what="$3"
    printf '\n--- %s\n' "$what"
    printf '    %s -> /work/repro/%s\n' "$case" "$out"
    {
        echo "=== $what ==="
        echo "=== case: $case ==="
        timeout 1800 "$UNIT" --run_test="$case" 2>&1
        echo "=== exit: $? ==="
    } | grep -v "is skipped because disabled" | sed 's/\x1b\[[0-9;]*m//g' > "/work/repro/$out"
    printf '    exit line: %s\n' "$(grep '^=== exit:' "/work/repro/$out")"
    printf '    lines kept: %s\n' "$(wc -l < "/work/repro/$out" | tr -d ' ')"
}

alone question_reuse.out  signet_reuse_tests/setup_server_args_on_a_reused_manager \
      "the question itself: the registration on managers a caller could hand it"
alone move2.out  signet_moves_tests/move2_the_option_at_its_limits \
      "Move 2, the setting at its limit"
alone move6.out  signet_moves_tests/move6_generated_inputs \
      "Move 6, generated inputs"
alone move9.out  signet_moves_tests/move9_every_value_the_check_can_see \
      "Move 9, every value the check can see"
alone move13.out signet_moves_tests/move13_misuse_of_the_registration \
      "Move 13, misuse of the registration"
alone move5.out  signet_moves_b_tests/move5_the_same_question_of_every_chain \
      "Move 5, the same question of every chain's own reader"
alone move10.out signet_moves_b_tests/move10_under_threads \
      "Move 10, the reader under threads"
alone reuse_twice.out registration_reuse_tests/registration_twice_with_nothing_cleared \
      "the registration called twice with nothing cleared (it is expected to end the process)"
alone reuse_cleared.out registration_reuse_tests/registration_twice_with_a_clear_between \
      "the same two calls with the clear the harness destructor would have done"
alone reuse_what_clear.out registration_reuse_tests/what_the_clear_takes_away \
      "what the manager holds before and after the clear"

echo
echo "=============================================================="
echo "the tree put back"
echo "=============================================================="
for f in reuse_tests.cpp moves_tests.cpp moves_b_tests.cpp reuse2_tests.cpp; do
    rm -f "$PIN/src/test/$f"
done
cp "$ORIG/test_CMakeLists.txt" "$CMAKELISTS"
cmake --build "$BUILD" -j "$JOBS" --target test_bitcoin bitcoind bitcoin-cli > /work/repro/cases_d-restore.log 2>&1
echo "  rebuild after the restore, exit: $?"
printf '  src/test/CMakeLists.txt matches the pinned one: %s\n' \
  "$(diff -q "$ORIG/test_CMakeLists.txt" "$CMAKELISTS" >/dev/null && echo yes || echo NO)"
printf '  files of mine left in src/test: %s\n' \
  "$(ls "$PIN/src/test" | grep -c 'reuse_tests.cpp\|moves_tests.cpp\|moves_b_tests.cpp\|reuse2_tests.cpp\|lead_bucket_tests.cpp')"
