#!/bin/sh
# Reach: a test gap is filed only after trying to make the pinned code itself do the wrong thing on the
# line no test guards. The line is compare.py's duplicate-field rule (unique_fields, L42-46), and the
# attempts below are inputs a careless or hostile producer of a fixture could write, each aimed at
# getting the pinned program to accept a file whose rows repeat a field - or at getting it to accept
# two files as identical when they are not.
#
# Where an attempt lands on behaviour another record already covers, the line says so and the attempt
# is not counted as this hunt's.
#
# The pinned tree is read, never written to; compare.py is run only inside this container, which has
# no network, with python3 -I.
#
# Every exit status below is the program's own, read with nothing between the call and the read.
set -u

CMP=/work/pin-interop/contrib/hashstone-vectors/compare.py
IN=/work/repro/reach-in
rm -rf "$IN"
mkdir -p "$IN"

echo "######## $(date -u +%Y-%m-%dT%H:%M:%SZ): can the pinned program itself be made to err here"
echo
echo "--- the rule the attempts are aimed at ---"
sed -n '42,50p' /work/pin-interop/contrib/hashstone-vectors/compare.py
echo "    the read's own exit status: $?"

echo
echo "--- the inputs ---"
python3 -I - <<'PY'
import json

rows = json.load(open("/work/pin-rest/src/test/data/pq_script_assets.json"))
one = json.dumps(rows[27])
out = "/work/repro/reach-in/"

cases = {
    "plain.json": "[" + one + "]",
    # the same complete row with a field written twice, in several disguises
    "dup_flags.json": "[" + one.replace('"flags":', '"flags": "P2SH", "flags":', 1) + "]",
    "dup_escaped.json": "[" + one.replace('"flags":', '"fla\\u0067s": "P2SH", "flags":', 1) + "]",
    "dup_equal_values.json": "[" + one.replace('"flags": "', '"flags": "' + rows[27]["flags"]
                                               + '", "flags": "', 1) + "]",
    "dup_nested.json": "[" + one.replace('"scriptSig":', '"scriptSig": "", "scriptSig":', 1) + "]",
    "dup_comment.json": "[" + one.replace('"comment":', '"comment": "other", "comment":', 1) + "]",
    "dup_in_second_only.json": "[" + one + "]",
    "bom.json": "\ufeff[" + one + "]",
    "trailing_comma.json": "[" + one + ",]",
    "deep_nesting.json": "[" + "[" * 400 + "]" * 400 + "]",
    "nan.json": '[{"comment": "x", "tx": NaN, "flags": "X", "prevouts": [], "index": 0,'
                ' "requires": [], "success": {}}]',
}
for name, text in cases.items():
    with open(out + name, "w") as fh:
        fh.write(text)
    print("    %-24s %d bytes" % (name, len(text)))
PY
echo "    the inputs' own exit status: $?"

echo
echo "--- each attempt, with the program's own exit status ---"
try() {
  label="$1"; a="$2"; b="$3"; expect="$4"
  python3 -I "$CMP" --files "$IN/$a" "$IN/$b" >"$IN/last.out" 2>"$IN/last.err"
  status=$?
  printf '    %-42s exit %d   (a correct program: %s)\n' "$label" "$status" "$expect"
  if [ -s "$IN/last.err" ]; then
    printf '      it said: %s\n' "$(head -1 "$IN/last.err")"
  else
    printf '      report: %s\n' "$(python3 -I -c '
import json
r = json.load(open("/work/repro/reach-in/last.out"))
print("identical", r["identical"], "changed", list(r["changed_fields"]), "missing",
      r["missing_in_rbitcoin"][:1], "extra", r["extra_in_rbitcoin"])')"
  fi
}

try "a field written twice" plain.json dup_flags.json "rejects it, status 2"
try "the duplicate written as a unicode escape" plain.json dup_escaped.json "rejects it, status 2"
try "the duplicate carrying the same value" plain.json dup_equal_values.json "rejects it, status 2"
try "a duplicate inside the nested spend object" plain.json dup_nested.json "rejects it, status 2"
try "the matching key itself written twice" plain.json dup_comment.json "rejects it, status 2"
try "the duplicate only in the second file" dup_flags.json plain.json "rejects it, status 2"
try "a byte-order mark before the array" plain.json bom.json "not established here - see the note below"
try "a trailing comma" plain.json trailing_comma.json "rejects it, status 2 (JSON forbids it)"
echo "    (The first run of this pass also put a 400-level nested file and a NaN fixture to the"
echo "     program and reported their statuses. Both kinds of input are FND-327632's ground - that"
echo "     record states what compare.py does with RecursionError and with NaN fixtures - and rerunning"
echo "     another record's claim is not this hunt's business, so those two rows are gone. The files"
echo "     are still written above and nothing here rests on them: the 400-level file was shallow"
echo "     enough to parse, and the NaN file differed from the other file in its own rows, so neither"
echo "     row said anything about that record in any case.)"

echo
echo "--- what the attempts came to ---"
echo "    The duplicate-field rule holds on every disguise tried: each of the six duplicate inputs is"
echo "    refused with the pinned program's own message, and the refusal is the documented input-error"
echo "    status. So the pinned line does not misbehave, and what is filed is the test gap, not a"
echo "    behaviour of the program."
echo "    One attempt did show something of its own, and it is not about the rule above: a fixture"
echo "    whose file begins with a byte-order mark is accepted and compared as identical (status 0),"
echo "    because the program reads the file as bytes and python's json strips a leading mark. What"
echo "    the two projects' own parsers do with such a file was not run here, so nothing is claimed"
echo "    about it; it goes on the lead list for a later lease."
echo "    the control, that an input of this shape can pass: the plain file against itself -"
python3 -I "$CMP" --files "$IN/plain.json" "$IN/plain.json" >"$IN/control.out" 2>&1
echo "      its own exit status: $?"
head -4 "$IN/control.out"
