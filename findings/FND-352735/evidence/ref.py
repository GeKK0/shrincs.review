#!/usr/bin/env python3
# Paths: SRC is the pinned tree (src/ in it is upstream libsecp256k1 at the port's base 813a75e), OUT the output directory, TMP scratch.
"""Checks sq.c output against Python integers: for each line 'op m NL limbs... result66', the value of the limbs
(radix 2^25 for 21 limbs, 2^58 for 9) squared mod p must equal the result. Prints, per op, the magnitudes whose
result is right and the first that is wrong."""
import sys
p = 2**521 - 1
res = {}
for line in open(sys.argv[1]):
    f = line.split()
    if len(f) < 4 or f[0] not in ("sqr", "mul"): continue
    op, m, nl = f[0], int(f[1]), int(f[2])
    limbs = [int(x, 16) for x in f[3:3 + nl]]; got = int(f[3 + nl], 16)
    r = 25 if nl == 21 else 58
    v = sum(l << (r * i) for i, l in enumerate(limbs))
    ok = (v * v) % p == got
    res.setdefault(op, []).append((m, ok))
for op, rows in res.items():
    wrong = [m for m, ok in rows if not ok]
    ms = sorted(set(m for m, _ in rows))
    if len(ms) > 1 and ms == list(range(ms[0], ms[-1] + 1)) and all(m >= 1 for m in ms) and ms[0] == 1 and len(rows) == len(ms):
        print("%s: magnitudes %d..%d run; right for %d of them; first wrong at magnitude %s; wrong at %s" % (
            op, ms[0], ms[-1], len(rows) - len(wrong), wrong[0] if wrong else "none", ",".join(map(str, wrong)) or "none"))
    else:
        print("%s: %d inputs; %d right, %d wrong" % (op, len(rows), len(rows) - len(wrong), len(wrong)))
