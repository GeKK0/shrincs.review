#!/bin/sh
# The fix this finding proposes, applied so it can be run: the fixture clears
# the global manager at the start of its constructor instead of trusting its
# destructor to do it afterwards. One line, before the registration.
#
# If the chain the finding describes is right, the first case then fails with
# the reader's own message and every case after it does the same, with no
# assertion, no abort and no run that fails to end.
#
#   run inside the task's container, as an ordinary job: sh /work/scripts/fix_apply.sh
set -u
PIN=/work/pin
ORIG=/work/harness/orig
FILE=$PIN/src/test/util/setup_common.cpp
mkdir -p "$ORIG"
[ -f "$ORIG/setup_common.cpp" ] || cp "$FILE" "$ORIG/setup_common.cpp"

python3 -I - "$FILE" <<'PY'
import io, sys
p = sys.argv[1]
t = io.open(p).read()
old = """    gArgs.ClearPathCache();
    {
        SetupServerArgs(*m_node.args);"""
new = """    gArgs.ClearPathCache();
    {
        // The fix under test: start from a manager with nothing registered,
        // whatever the previous case left behind.
        m_node.args->ClearArgs();
        SetupServerArgs(*m_node.args);"""
if old not in t:
    print("  the lines to patch were not found")
    sys.exit(1)
io.open(p, "w").write(t.replace(old, new, 1))
print("  the clear was moved to the start of the constructor")
PY
echo "  what changed:"
diff "$ORIG/setup_common.cpp" "$FILE" | sed 's/^/    /'
