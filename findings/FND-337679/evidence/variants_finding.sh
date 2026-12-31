#!/bin/sh
# Variants of the candidate finding: the pattern is a test whose assertion is satisfied by more than
# one error path, so that the check it is named for can be deleted and the suite stays green. The same
# pattern is looked for at every error path of the two programs this suite guards, by running it: each
# `raise` of compare.py and native.py is disabled in turn, in a copy of the directory, and the whole
# pinned suite is run against that copy.
#
# A removal the suite notices is a guarded path. A removal it passes is another instance of the
# pattern, and the lines below say which test, if any, was named for that path.
#
# The pinned tree is never written to: each mutant is a copy under /work/repro. The pinned code is run
# only inside this container, which has no network.
#
# Every exit status below is the program's own, read with nothing between the call and the read.
set -u

SRC=/work/pin-interop/contrib/hashstone-vectors
OUT=/work/repro/variants
rm -rf "$OUT"
mkdir -p "$OUT"

echo "######## $(date -u +%Y-%m-%dT%H:%M:%SZ): the same pattern at every error path of these programs"

echo
echo "--- how the two suites assert, which is where the pattern lives ---"
echo "  bare assertRaises (the class only):"
grep -n "assertRaises(" "$SRC"/test_*.py
echo "    the read's own exit status: $?"
echo "  assertRaisesRegex (the class and the message):"
grep -n "assertRaisesRegex(" "$SRC"/test_*.py
echo "    the read's own exit status: $?"

echo
echo "--- every error path, disabled in turn, against the whole pinned suite ---"
python3 -I - "$SRC" "$OUT" <<'PY'
import os
import re
import shutil
import subprocess
import sys

SRC, OUT = sys.argv[1], sys.argv[2]

paths = []
for name in ("compare.py", "native.py"):
    for n, line in enumerate(open(os.path.join(SRC, name)).read().splitlines(), 1):
        m = re.match(r"(\s*)raise (ValueError|RuntimeError)\((.*)", line)
        if m:
            paths.append((name, n, line.strip(), m.group(1)))
print("    error paths found: %d" % len(paths))

rows = []
for name, n, text, indent in paths:
    label = "%s_L%d" % (name.replace(".py", ""), n)
    target = os.path.join(OUT, label)
    shutil.copytree(SRC, target)
    path = os.path.join(target, name)
    lines = open(path).read().splitlines(True)
    # Disable just this raise, keeping the block syntactically whole.
    lines[n - 1] = indent + "pass  # the raise of this line, disabled\n"
    open(path, "w").write("".join(lines))
    proc = subprocess.run([sys.executable, "-I", "-m", "unittest"], cwd=target,
                          capture_output=True, text=True)
    tail = proc.stderr.strip().splitlines()[-1] if proc.stderr.strip() else ""
    failed = [l for l in proc.stderr.splitlines() if l.startswith(("FAIL:", "ERROR:"))]
    rows.append((label, text, proc.returncode, tail, failed))

print()
print("    %-22s %-6s %-46s %s" % ("the path disabled", "suite", "what the suite said", "message"))
unnoticed = []
for label, text, code, tail, failed in rows:
    verdict = "noticed" if code != 0 else "PASSED"
    if code == 0:
        unnoticed.append((label, text))
    print("    %-22s %-6s %-46s %s" % (label, verdict, (failed[0] if failed else tail)[:46],
                                       text[:52]))
print()
print("    error paths the pinned suite notices: %d; paths it passes: %d; of %d"
      % (len(rows) - len(unnoticed), len(unnoticed), len(rows)))
print()
print("    (The first run of this pass ended with a column headed 'a test naming its message', which")
print("     matched short substrings across whole files and reported nonsense - three files 'naming'")
print("     the same message. It is replaced by a second mutant per path, which asks the same thing")
print("     by running: the message is changed to a sentinel and the suite is run again.)")
print()
print("    %-22s %-8s %-10s %s" % ("the path", "disabled", "message", "what that means"))
for name, n, text, indent in paths:
    label = "%s_L%d" % (name.replace(".py", ""), n)
    target = os.path.join(OUT, label + "_msg")
    shutil.copytree(SRC, target)
    path = os.path.join(target, name)
    lines = open(path).read().splitlines(True)
    kind = "ValueError" if "ValueError" in text else "RuntimeError"
    lines[n - 1] = indent + 'raise %s("SENTINEL-%d")\n' % (kind, n)
    open(path, "w").write("".join(lines))
    proc = subprocess.run([sys.executable, "-I", "-m", "unittest"], cwd=target,
                          capture_output=True, text=True)
    disabled = next(code for lab, _, code, _, _ in rows if lab == label)
    msg_noticed = proc.returncode != 0
    if disabled == 0 and not msg_noticed:
        meaning = "nothing in the suite depends on this path"
    elif disabled != 0 and not msg_noticed:
        meaning = "a test needs the error, not its wording"
    elif disabled != 0 and msg_noticed:
        meaning = "a test needs the error and its wording"
    else:
        meaning = "the wording is checked but the path may be reached another way"
    print("    %-22s %-8s %-10s %s"
          % (label, "noticed" if disabled != 0 else "PASSED",
             "noticed" if msg_noticed else "PASSED", meaning))
PY
echo "    the census's own exit status: $?"

echo
echo "--- the control: the same census with nothing disabled ---"
rm -rf "$OUT/unchanged"
cp -r "$SRC" "$OUT/unchanged"
( cd "$OUT/unchanged" && python3 -I -m unittest >"$OUT/unchanged/suite.out" 2>&1 )
echo "    the unchanged copy's own suite exit status: $?"
grep -E "^(Ran |OK|FAILED)" "$OUT/unchanged/suite.out" | tr '\n' ' '; echo
echo "    so a PASSED row above means the suite ran and noticed nothing, not that it could not run."
