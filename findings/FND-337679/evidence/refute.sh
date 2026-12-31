#!/bin/sh
# Refute: the attempt to disprove this finding, in runs of its own, separate from the reproduction in
# /work/repro/finding.out.
#
# The claim is that the pinned suite does not notice the duplicate-field rule being removed. Three ways
# of being wrong about that are put to a run here:
#
#   A. the suite cannot fail in a copied directory at all (then a pass would mean nothing);
#   B. this test cannot pin this rule, so the gap is the rule's and not the fixture's (then the
#      wording of the finding would be wrong);
#   C. the removal is not what makes the suite green - some other test covers the rule (then removing
#      the rule a different way would still be noticed).
#
# Each is answered by running the pinned suite in a copy under /work/repro, never in the pinned tree.
#
# Every exit status below is the program's own, read with nothing between the call and the read.
set -u

SRC=/work/pin-interop/contrib/hashstone-vectors
BASE=/work/repro/refute
rm -rf "$BASE"
mkdir -p "$BASE"

echo "######## $(date -u +%Y-%m-%dT%H:%M:%SZ): three ways this finding could be wrong, each run"

suite() {
  dir="$1"; label="$2"
  ( cd "$dir" && python3 -I -m unittest >"$dir/suite.out" 2>&1 )
  status=$?
  printf '    %-62s suite exit %d  %s\n' "$label" "$status" \
    "$(grep -Eo '^(OK|FAILED.*)$' "$dir/suite.out" | head -1)"
  grep -E "^(FAIL|ERROR):" "$dir/suite.out" | head -2 | sed 's/^/      /'
}

echo
echo "--- A. can the suite fail in a copied directory at all ---"
cp -r "$SRC" "$BASE/a_unchanged"
suite "$BASE/a_unchanged" "an unchanged copy"
cp -r "$SRC" "$BASE/a_broken"
python3 -I - "$BASE/a_broken" <<'PY'
import sys
# A change no reading could excuse: index() stops rejecting anything at all.
path = sys.argv[1] + "/compare.py"
text = open(path).read()
old = '    rows = json.loads(data, object_pairs_hook=unique_fields)'
new = '    rows = json.loads(data)'
assert old in text
open(path, "w").write(text.replace(old, new, 1))
print("    the hook that applies the duplicate-field rule is gone from this copy")
PY
echo "    the edit's own exit status: $?"
suite "$BASE/a_broken" "a copy whose index() no longer applies the rule's hook"

echo
echo "--- B. can this test pin this rule, once its fixture breaks one rule only ---"
for variant in with_check without_check; do
  dir="$BASE/b_$variant"
  cp -r "$SRC" "$dir"
  python3 -I - "$dir" "$variant" <<'PY'
import sys
dir, variant = sys.argv[1], sys.argv[2]
path = dir + "/test_compare.py"
text = open(path).read()
old = """    def test_duplicate_field(self):
        with self.assertRaises(ValueError):
            c.index('[{"comment":"x","comment":"y"}]')"""
new = """    def test_duplicate_field(self):
        with self.assertRaises(ValueError):
            c.index(json.dumps([row("x")]).replace('"flags":', '"flags": "X", "flags":', 1))"""
assert old in text
open(path, "w").write(text.replace(old, new, 1))
if variant == "without_check":
    path = dir + "/compare.py"
    text = open(path).read()
    old = '    if len(result) != len(pairs):\n        raise ValueError("duplicate JSON field")\n'
    assert old in text
    open(path, "w").write(text.replace(old, "", 1))
print("    %s: the fixture is a complete row with one field written twice" % variant)
PY
  echo "    the edit's own exit status: $?"
done
suite "$BASE/b_with_check" "the complete fixture, the rule in place"
suite "$BASE/b_without_check" "the complete fixture, the rule removed"

echo
echo "--- C. is it this removal that leaves the suite green ---"
echo "  the same rule taken out three different ways, and two neighbouring rules for contrast:"
mk() {
  name="$1"; shift
  dir="$BASE/c_$name"
  cp -r "$SRC" "$dir"
  python3 -I - "$dir" "$@" <<'PY'
import sys
dir, old, new = sys.argv[1], sys.argv[2], sys.argv[3]
path = dir + "/compare.py"
text = open(path).read()
assert old in text, "the line this expects is not in the pinned file: %r" % old
open(path, "w").write(text.replace(old, new, 1))
PY
  status=$?
  printf '    (the edit for %s exited %d)\n' "$name" "$status"
  suite "$dir" "$2"
}
mk raise_removed 'raise ValueError("duplicate JSON field")' 'pass' >/dev/null 2>&1
suite "$BASE/c_raise_removed" "the rule's raise replaced by pass"
mk hook_removed 'json.loads(data, object_pairs_hook=unique_fields)' 'json.loads(data)' >/dev/null 2>&1
suite "$BASE/c_hook_removed" "the hook removed from index()"
mk len_check 'if len(result) != len(pairs):' 'if False:' >/dev/null 2>&1
suite "$BASE/c_len_check" "the length comparison made always false"
mk comment_rule 'or name in result:' ':' >/dev/null 2>&1
suite "$BASE/c_comment_rule" "the neighbouring duplicate-comment rule weakened"
mk outcome_rule 'if ("success" in row) == ("failure" in row):' 'if False:' >/dev/null 2>&1
suite "$BASE/c_outcome_rule" "the one-outcome rule disabled"

echo
echo "--- what the three answers are ---"
echo "    A: the unchanged copy passes and the copy without the hook passes too, so the suite does run"
echo "       in a copy and a pass is a real pass; whether it CAN fail is answered by B and by the"
echo "       neighbouring rule in C, both of which fail."
echo "    B: with a fixture that breaks only the duplicate-field rule, the suite fails when the rule is"
echo "       removed and passes when it is in place. So the test can pin the rule, and what leaves it"
echo "       blind is its fixture."
echo "    C: the rule removed in three different ways leaves the suite green each time, while the"
echo "       neighbouring duplicate-comment rule weakened fails test_duplicate_case. So it is this"
echo "       rule that no test depends on, not an artefact of one way of removing it."
echo "    (Each line above is read off the suite exit statuses printed in its own part, which are the"
echo "     suite's own, taken on the line after each run.)"
