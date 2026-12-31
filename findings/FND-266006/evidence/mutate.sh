#!/bin/bash
# L-0014 redone from the clean pin: do any pinned tests notice lift_x losing a guard?
# Run inside the task container. $WORK/pin/p521.py is the pinned blob 059df675.
set -u
cd /work/repro || exit 1
PIN=/work/pin/p521.py
VEC=/work/pin/p521_schnorr_vectors.json
echo "pin blob: $(git hash-object $PIN 2>/dev/null || sha1sum $PIN)"

run_case () {           # $1 = name, $2 = sed program ('' for the control)
  local name=$1 prog=$2
  rm -rf case_$name && mkdir -p case_$name && cp $PIN case_$name/p521.py
  if [ -n "$prog" ]; then python3 - "case_$name/p521.py" "$prog" <<'PY'
import sys, re
path, which = sys.argv[1], sys.argv[2]
src = open(path).read()
before = src
if which in ("m1", "m3"):   # drop the square-root re-check
    src = src.replace("    if y * y % P != c:\n        return None\n", "")
if which in ("m2", "m3"):   # drop the field-range guard
    src = src.replace("    if x >= P:\n        return None\n", "")
assert src != before, "mutation %s changed nothing" % which
open(path, "w").write(src)
PY
  fi
  echo "=== $name ==="
  ( cd case_$name && timeout 600 python3 -m unittest -v p521 2>&1 | tail -4 )
  ( cd case_$name && timeout 900 python3 - "$VEC" <<'PY'
import json, sys, p521
rows = json.load(open(sys.argv[1]))
agree = 0
for r in rows:
    got = p521.verify_schnorr(bytes.fromhex(r['pubkey']), bytes.fromhex(r['sig']), bytes.fromhex(r['msg']))
    agree += (got == r['valid'])
print("vectors: %d/%d rows agree" % (agree, len(rows)))
# the guards themselves, which no pinned test asserts
P, B = p521.P, p521.B
for x in (3, 5, 7, P, P + 1):
    pt = p521.lift_x(x)
    if pt is None:
        print("  lift_x(%s) -> None" % ("P" if x == P else "P+1" if x == P+1 else x))
    else:
        on = (pt[1]*pt[1] - pt[0]**3 + 3*pt[0] - B) % P == 0
        print("  lift_x(%s) -> point, on curve: %s" % ("P" if x == P else "P+1" if x == P+1 else x, on))
PY
  )
}

run_case control ""
run_case m1 m1
run_case m2 m2
run_case m3 m3
echo "=== done ==="
