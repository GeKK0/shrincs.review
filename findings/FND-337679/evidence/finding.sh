#!/bin/sh
# The candidate finding of this hunt, run twice from clean copies with controls.
#
# Claim: in the interop pin's contrib/hashstone-vectors, the test named test_duplicate_field does not
# guard the rule it is named for. Its fixture is a row that is incomplete as well as duplicated, so
# when the duplicate-field check in unique_fields() is removed the call it makes still raises a
# ValueError - a different one, "expected one outcome" - and the assertion still holds. The whole
# 23-test suite passes with the check gone, while the behaviour the check provides is real and live: a
# complete row with a field written twice is rejected by the pinned program and accepted by the one
# with the check removed.
#
# Each run below is in a copy of the pinned directory under /work/repro; the pinned tree is never
# written to. The pinned code is run only inside this container, which has no network.
#
# Every exit status below is the program's own, read with nothing between the call and the read.
set -u

SRC=/work/pin-interop/contrib/hashstone-vectors
BASE=/work/repro/finding
rm -rf "$BASE"
mkdir -p "$BASE"

echo "######## $(date -u +%Y-%m-%dT%H:%M:%SZ): the candidate finding, run twice with controls"

echo
echo "--- the two lines this rests on, quoted from the pin ---"
grep -n -A 5 "^def unique_fields" "$SRC/compare.py"
echo "    the read's own exit status: $?"
grep -n -B 2 -A 3 "def test_duplicate_field" "$SRC/test_compare.py"
echo "    the read's own exit status: $?"
grep -n -B 2 -A 3 "def test_duplicate_case" "$SRC/test_compare.py"
echo "    the read's own exit status: $?"
grep -n -A 3 "^def row" "$SRC/test_compare.py"
echo "    the read's own exit status: $?"

run_once() {
  label="$1"
  dir="$BASE/$label"
  rm -rf "$dir"
  cp -r "$SRC" "$dir"
  echo
  echo "======== $label: a clean copy of the pinned directory ========"
  echo "  the copy is the pin byte for byte:"
  diff -r "$SRC" "$dir" >/dev/null 2>&1
  echo "    diff's own exit status (0 means identical): $?"

  echo
  echo "  1. the pinned suite on the copy as it is"
  ( cd "$dir" && python3 -I -m unittest >"$dir/base.out" 2>&1 )
  echo "    the suite's own exit status: $?"
  grep -E "^(Ran |OK|FAILED)" "$dir/base.out" | tr '\n' ' '; echo

  echo
  echo "  2. the duplicate-field check removed, and the suite run again"
  python3 -I - "$dir" <<'PY'
import sys
path = sys.argv[1] + "/compare.py"
text = open(path).read()
old = '    if len(result) != len(pairs):\n        raise ValueError("duplicate JSON field")\n'
assert old in text, "the pinned lines are not where this expects them"
open(path, "w").write(text.replace(old, "", 1))
print("    the two lines are gone from the copy: %s"
      % ("duplicate JSON field" not in open(path).read()))
PY
  echo "    the edit's own exit status: $?"
  ( cd "$dir" && python3 -I -m unittest >"$dir/mutant.out" 2>&1 )
  echo "    the suite's own exit status with the check gone: $?"
  grep -E "^(Ran |OK|FAILED)" "$dir/mutant.out" | tr '\n' ' '; echo
  echo "    the test named for the rule, run by name (with the copy'\''s own directory put on the"
  echo "    module path explicitly, since python3 -I does not put it there - the first run of this"
  echo "    pass read the resulting import error as a test result):"
  ( cd "$dir" && python3 -I -c "
import sys, unittest
sys.path.insert(0, '$dir')
r = unittest.main(module=None, argv=['x', '-v', 'test_compare.Compatibility.test_duplicate_field'],
                  exit=False).result
print('tests run:', r.testsRun, 'failures:', len(r.failures), 'errors:', len(r.errors))
" >"$dir/one.out" 2>&1 )
  echo "      its own exit status: $?"
  grep -E "test_duplicate_field|^(OK|FAILED|Ran |tests run)" "$dir/one.out" | tr '\n' ' '; echo

  echo
  echo "  3. why it still passes: what the test's own input raises, with the check gone"
  python3 -I -c "
import sys
sys.path.insert(0, '$dir')
import compare
for text, what in ((chr(91) + '{\"comment\":\"x\",\"comment\":\"y\"}' + chr(93),
                   'the test fixture'),):
    try:
        compare.index(text)
        print('      with the check gone, %s raises nothing at all' % what)
    except ValueError as exc:
        print('      with the check gone, %s raises ValueError: %s' % (what, exc))
    except Exception as exc:
        print('      with the check gone, %s raises %s: %s' % (what, type(exc).__name__, exc))
"
  echo "    that read's own exit status: $?"
  echo "    and what the pinned program raises on the same input:"
  python3 -I -c "
import sys
sys.path.insert(0, '$SRC')
import compare
try:
    compare.index(chr(91) + '{\"comment\":\"x\",\"comment\":\"y\"}' + chr(93))
    print('      the pinned program raises nothing at all')
except ValueError as exc:
    print('      the pinned program raises ValueError: %s' % exc)
"
  echo "    that read's own exit status: $?"

  echo
  echo "  4. that the rule is live: a complete row with one field written twice"
  python3 -I - <<'PY'
import json
rows = json.load(open("/work/pin-rest/src/test/data/pq_script_assets.json"))
one = json.dumps(rows[27])
# A row that is complete in every other way, with "flags" written a second time.
doubled = one.replace('"flags":', '"flags": "P2SH", "flags":', 1)
open("/work/repro/finding/complete_dup.json", "w").write("[" + doubled + "]")
open("/work/repro/finding/complete_ok.json", "w").write("[" + one + "]")
print("      the input is one complete row with its flags field written twice; it parses as JSON: %s"
      % bool(json.loads(open("/work/repro/finding/complete_dup.json").read())))
print("      python's own json keeps the last value: %s"
      % json.loads(open("/work/repro/finding/complete_dup.json").read())[0]["flags"][:40])
PY
  echo "    the input's own exit status: $?"
  python3 -I "$SRC/compare.py" --files "$BASE/complete_ok.json" "$BASE/complete_dup.json" >"$dir/pin_dup.out" 2>&1
  echo "    the pinned program on it exits: $?"
  head -3 "$dir/pin_dup.out"
  python3 -I "$dir/compare.py" --files "$BASE/complete_ok.json" "$BASE/complete_dup.json" >"$dir/mut_dup.out" 2>&1
  echo "    the copy with the check removed exits: $?"
  head -6 "$dir/mut_dup.out"

  echo
  echo "  5. the control: the same removal, with the test's fixture made complete"
  ctl="$BASE/${label}_control"
  rm -rf "$ctl"
  cp -r "$dir" "$ctl"
  python3 -I - "$ctl" <<'PY'
import sys
path = sys.argv[1] + "/test_compare.py"
text = open(path).read()
old = """    def test_duplicate_field(self):
        with self.assertRaises(ValueError):
            c.index('[{"comment":"x","comment":"y"}]')"""
new = """    def test_duplicate_field(self):
        with self.assertRaises(ValueError):
            c.index(json.dumps([row("x")]).replace('"flags":', '"flags": "X", "flags":', 1))"""
assert old in text
open(path, "w").write(text.replace(old, new, 1))
print("      the fixture is now a complete row with one field written twice")
PY
  echo "    the edit's own exit status: $?"
  ( cd "$ctl" && python3 -I -m unittest >"$ctl/control.out" 2>&1 )
  echo "    that suite's own exit status, with the check still removed: $?"
  grep -E "^(Ran |OK|FAILED)|^FAIL:" "$ctl/control.out" | tr '\n' ' '; echo
  echo "      and the same control with the check put back:"
  ctl2="$BASE/${label}_control_pinned"
  rm -rf "$ctl2"
  cp -r "$SRC" "$ctl2"
  python3 -I - "$ctl2" <<'PY'
import sys
path = sys.argv[1] + "/test_compare.py"
text = open(path).read()
old = """    def test_duplicate_field(self):
        with self.assertRaises(ValueError):
            c.index('[{"comment":"x","comment":"y"}]')"""
new = """    def test_duplicate_field(self):
        with self.assertRaises(ValueError):
            c.index(json.dumps([row("x")]).replace('"flags":', '"flags": "X", "flags":', 1))"""
assert old in text
open(path, "w").write(text.replace(old, new, 1))
PY
  echo "        the edit's own exit status: $?"
  ( cd "$ctl2" && python3 -I -m unittest >"$ctl2/control.out" 2>&1 )
  echo "        that suite's own exit status: $?"
  grep -E "^(Ran |OK|FAILED)" "$ctl2/control.out" | tr '\n' ' '; echo

  echo
  echo "  6. the second control: the neighbouring check, whose own test does notice"
  nb="$BASE/${label}_neighbour"
  rm -rf "$nb"
  cp -r "$SRC" "$nb"
  python3 -I - "$nb" <<'PY'
import sys
path = sys.argv[1] + "/compare.py"
text = open(path).read()
old = 'if not isinstance(name, str) or not name.strip() or name in result:'
new = 'if not isinstance(name, str) or not name.strip():'
assert old in text
open(path, "w").write(text.replace(old, new, 1))
PY
  echo "    the edit's own exit status: $?"
  ( cd "$nb" && python3 -I -m unittest >"$nb/suite.out" 2>&1 )
  echo "    the suite's own exit status with the duplicate-comment check removed: $?"
  grep -E "^(Ran |OK|FAILED)|^FAIL:" "$nb/suite.out" | tr '\n' ' '; echo
}

run_once run1
run_once run2

echo
echo "--- the two runs side by side ---"
for r in run1 run2; do
  printf '    %s: suite on the pin %s | with the check removed %s | that one test %s\n' "$r" \
    "$(grep -Eo '^(OK|FAILED.*)$' "$BASE/$r/base.out" | head -1)" \
    "$(grep -Eo '^(OK|FAILED.*)$' "$BASE/$r/mutant.out" | head -1)" \
    "$(grep -Eo '^(OK|FAILED.*)$' "$BASE/$r/one.out" | head -1)"
done
echo "    (both runs are from copies made fresh from the pinned directory in this same pass; each"
echo "     copy was shown identical to the pin before it was changed)"
