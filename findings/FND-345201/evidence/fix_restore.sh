#!/bin/sh
# Put the fixture back as the pin has it, and show that it is back.
#
#   run inside the task's container, as an ordinary job: sh /work/scripts/fix_restore.sh
set -u
PIN=/work/pin
ORIG=/work/harness/orig
FILE=$PIN/src/test/util/setup_common.cpp

if [ ! -f "$ORIG/setup_common.cpp" ]; then
    echo "  no copy of the pinned file was kept; nothing restored"
    exit 1
fi
cp "$ORIG/setup_common.cpp" "$FILE"
echo "  restored; what differs from the kept copy now:"
diff "$ORIG/setup_common.cpp" "$FILE" > /dev/null && echo "    nothing" || echo "    STILL DIFFERENT"
echo "  the ClearArgs lines in the file:"
grep -n "ClearArgs" "$FILE" | sed 's/^/    /'
