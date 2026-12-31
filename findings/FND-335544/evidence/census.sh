#!/bin/sh
# The census: every call that asks the hash for 66 bytes, what it does with the top 7 bits of
# the first byte, and whether the length it declares to the hash matches the length it then
# squeezes. Produced by reading the pinned tree, with the lines quoted so a reader can check
# each row without the tree in front of them.
set -u
exec > /work/repro/census.out 2>&1
cd /work/pin

echo "=== the function under review, in full"
awk 'NR>=143 && NR<=147 {printf "  %d: %s\n", NR, $0}' p521/src/shake256_impl.h
echo
echo "    It finalizes, squeezes out_len bytes and clears the state. It applies no mask and"
echo "    performs no reduction, so the 7 excess bits of out[0] arrive at the caller exactly"
echo "    as SHAKE256 produced them. Every answer to the question is therefore the caller's."

echo
echo "=== every call that asks it for 66 bytes"
grep -rn "v4_finish" p521/src p521/fuzz | grep -v "shake256_impl.h" | grep "66)" \
  | sed 's/^/  /'

echo
echo "=== and what each of those callers does with the bytes next"
for spec in "p521/src/p521_impl.h:851" \
            "p521/src/modules/schnorrsig/main_impl.h:21" \
            "p521/src/modules/schnorrsig/main_impl.h:55" \
            "p521/src/modules/schnorrsig/main_impl.h:158" \
            "p521/src/modules/musig/session_impl.h:401" \
            "p521/src/modules/musig/session_impl.h:554" \
            "p521/src/modules/musig/keyagg_impl.h:68" \
            "p521/src/modules/silentpayments/main_impl.h:60" \
            "p521/src/modules/silentpayments/main_impl.h:100" \
            "p521/src/modules/silentpayments/main_impl.h:362"; do
  f=${spec%:*}; l=${spec##*:}
  echo "  ---- $f:$l"
  awk -v s="$l" -v e="$((l+5))" 'NR>=s && NR<=e {printf "    %d: %s\n", NR, $0}' "$f"
done

echo
echo "=== the generic entry point, where the length is the caller's own"
awk 'NR>=787 && NR<=800 {printf "  %d: %s\n", NR, $0}' p521/src/p521_impl.h

echo
echo "=== does any call declare one length to the hash and squeeze another"
python3 -I - <<'PY'
import re, pathlib
rows, pend = [], None
for f in sorted(list(pathlib.Path('p521').rglob('*.h')) + list(pathlib.Path('p521').rglob('*.c'))):
    try:
        lines = f.read_text().split('\n')
    except Exception:
        continue
    pend = None
    for i, l in enumerate(lines, 1):
        mi = re.search(r'v4_init\(&?\w+,\s*("(?:[^"]*)"|\w+)\s*,\s*([^,]+),\s*([^)]+)\)', l)
        if mi:
            pend = (i, mi.group(1), mi.group(3).strip())
        mf = re.search(r'v4_finish\(&?\w+,\s*([^,]+),\s*([^)]+)\)', l)
        if mf and pend:
            rows.append((str(f), pend[0], i, pend[1], pend[2], mf.group(2).strip()))
            pend = None
print("  %-44s %-6s %-6s %-24s %-10s %s" % ("file", "init", "fin", "tag", "declared", "squeezed"))
bad = 0
for f, li, lf, tag, dec, sq in rows:
    flag = "" if dec == sq else "   <-- DIFFERENT"
    bad += dec != sq
    print("  %-44s %-6d %-6d %-24s %-10s %s%s"
          % (f.replace('p521/src/', ''), li, lf, tag[:24], dec, sq, flag))
print("\n  pairs the pairing matched: %d, of which declaring a length other than the one"
      % len(rows))
print("  squeezed: %d" % bad)

# The pairing above takes the last init before a finish in the same file, so an init whose
# finish is in another function or another file is left out. Count and name those, so the
# figure above is read for what it is.
inits, fins = [], []
all_files = sorted(list(pathlib.Path('p521').rglob('*.h')) + list(pathlib.Path('p521').rglob('*.c')))
for f in all_files:
    try:
        lines = f.read_text().split('\n')
    except Exception:
        continue
    for i, l in enumerate(lines, 1):
        if re.search(r'v4_init\(', l):
            m = re.search(r'v4_init\(&?\w+,\s*("(?:[^"]*)"|\w+)\s*,\s*([^,]+),\s*([^)]+)\)', l)
            inits.append((str(f), i, m.group(1) if m else "?", m.group(3).strip() if m else "?"))
        if re.search(r'v4_finish\(', l):
            fins.append((str(f), i))
print("  v4_init sites in the tree: %d; v4_finish sites: %d; pairs matched above: %d"
      % (len(inits), len(fins), len(rows)))
paired_lines = set((f, li) for f, li, lf, tag, dec, sq in rows)
print("  init sites the pairing did not match, with the length each declares:")
for f, i, tag, dec in inits:
    if (f, i) not in paired_lines:
        print("    %s:%d  tag=%s  declared=%s" % (f.replace('p521/src/', ''), i, tag, dec))
print("  (an unmatched init is one whose squeeze happens in another function or through a")
print("   helper; the two ellsq sites declare 0 and stream through their own encoder)")
print("  the distinct lengths this tree declares:")
print("    %s" % sorted(set(d for _, _, _, d in inits if d.isdigit()), key=int))
PY

echo
echo
echo "=== does any call that passes a literal length overrun the array it names"
python3 -I - <<'PY2'
import re, pathlib
# For every call that passes a literal length to the hash or to a squeeze, find the most
# recent declaration of the array it names in the same file and compare offset + length
# against the declared size. A call that exceeds its array is an off-by-one by inspection.
files = sorted(list(pathlib.Path('p521').rglob('*.h')) + list(pathlib.Path('p521').rglob('*.c')))
calls = re.compile(r'(v4_write_frame|v4_finish|shake256_squeeze)\(\s*&?\w+\s*,\s*([A-Za-z_]\w*)(?:\s*\+\s*(\d+))?\s*,\s*(\d+)\s*\)')
rows = 0; checked = 0; bad = []
for f in files:
    try: lines = f.read_text().split('\n')
    except Exception: continue
    decls = {}
    for i, l in enumerate(lines, 1):
        for m in re.finditer(r'\b(?:unsigned char|char|uint8_t)\s+(\w+)\s*\[\s*(\d+)\s*\]', l):
            decls.setdefault(m.group(1), []).append((i, int(m.group(2))))
    for i, l in enumerate(lines, 1):
        for m in calls.finditer(l):
            fn, name, off, ln = m.group(1), m.group(2), int(m.group(3) or 0), int(m.group(4))
            rows += 1
            cand = [d for d in decls.get(name, []) if d[0] < i]
            if not cand:
                continue
            checked += 1
            size = cand[-1][1]
            if off + ln > size:
                bad.append((str(f), i, fn, name, off, ln, size))
print("  calls passing a literal length                        : %d" % rows)
print("  of those, with a local array declaration to check against: %d" % checked)
print("  whose offset plus length exceeds that array             : %d" % len(bad))
for b in bad:
    print("   ", b)
print("  (the calls without a declaration take a pointer argument rather than a local array;")
print("   they are covered instead by the guarded-window run of move9_bounded.out and by the")
print("   heap run of move7_san.out, where each buffer is an allocation of exactly 66 bytes)")
PY2

echo "=== where the project's own tests pin the handling of those bits"
awk 'NR>=308 && NR<=336 {printf "  %d: %s\n", NR, $0}' p521/src/tests.c
echo "=== done"
