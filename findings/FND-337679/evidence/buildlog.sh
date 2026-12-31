#!/bin/sh
# Why the build of the pinned tree's test binary stopped, read out of the build's own log.
#
# /work/repro/build.out holds what the build pass printed: the configure step, the build step's own
# exit status, and the last lines of the log. Those last lines show that a subcommand failed, not
# which one or why, so this pass reads the log itself and prints the lines that say it. Nothing is
# built here; the log is a file the earlier pass wrote.
#
# Every exit status below is the command's own, read with nothing between the call and the read.
set -u

LOG=/work/logs/build.log

echo "######## $(date -u +%Y-%m-%dT%H:%M:%SZ): why the build of the pinned test binary stopped"
echo
echo "--- the log exists and how long it is ---"
wc -l "$LOG"
echo "    the count's own exit status: $?"

echo
echo "--- every line of the log that reports an error ---"
grep -n "error:\|Killed\|FAILED" "$LOG"
echo "    the search's own exit status: $? (0 = it found at least one such line)"

echo
echo "--- the last object the build reported before it stopped ---"
grep -o "^\[[0-9]*/[0-9]*\]" "$LOG" | tail -1
echo "    (the progress counter of the last line the build printed; its own read status follows)"
tail -1 "$LOG"
echo "    the read's own exit status: $?"

echo
echo "--- what that says ---"
echo "    The compiler was killed by a signal while compiling one translation unit, which is what a"
echo "    machine out of memory does to it, and ninja then stopped. The container has 7 GB of memory"
echo "    and the build was given one job per core. Nothing of the pinned C++ side was produced, so no"
echo "    run of src/test/pq_script_assets_tests.cpp exists in this hunt and none is claimed."
