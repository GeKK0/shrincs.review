#!/usr/bin/env python3
# Paths: SRC is the pinned tree (src/ in it is upstream libsecp256k1 at the port's base 813a75e), OUT the output directory, TMP scratch.
"""Move 9: an exact model of the 21x25 p521_fe_sqr_inner (curves/secp521r1_field_mul.h:38-83) in Python integers,
on the largest limbs magnitude m permits, for m = 1..MMAX: the widest doubled product ((a[i]*a[j]) << 1, the
question's L51/L56/L59/L65), the widest lo and hi accumulator and c, each as a number of bits, and the first m at
which a doubled product loses bit 63 or lo, hi or c passes 2^64."""
import sys, math
M, MTOP = 0x1ffffff, 0x1fffff
def run(m):
    a = [2 * m * M] * 20 + [2 * m * MTOP]
    W = 2**64; mx = {"dbl": 0, "lo": 0, "hi": 0, "c": 0}; c = 0
    def dbl(x):
        mx["dbl"] = max(mx["dbl"], x << 1); return x << 1
    for k in range(21):
        lo, hi = c, 0
        half_lo, hi_start, hi_mid = k >> 1, k + 1, (k + 21) >> 1
        for i in range(half_lo): lo += dbl(a[i] * a[k - i])
        lo += a[half_lo] * a[half_lo] if k % 2 == 0 else dbl(a[half_lo] * a[half_lo + 1])
        for i in range(hi_start, hi_mid): hi += dbl(a[i] * a[k + 21 - i])
        if hi_start < 21:
            if (k + 21) % 2 == 0: hi += a[hi_mid] * a[hi_mid]
            elif hi_mid < 20: hi += dbl(a[hi_mid] * a[hi_mid + 1])
        mx["hi"] = max(mx["hi"], hi)
        lo += (hi & M) << 4
        mx["lo"] = max(mx["lo"], lo)
        c = (lo >> 25) + ((hi >> 25) << 4) if k < 20 else lo >> 21
        mx["c"] = max(mx["c"], c)
    return mx
mmax = int(sys.argv[1]) if len(sys.argv) > 1 else 40
first = {}
for m in range(1, mmax + 1):
    mx = run(m)
    for k, v in mx.items():
        if v >= 2**64 and k not in first: first[k] = m
    if m in (1, 8, 14, 15, 16, 32, 45, 46) or m == mmax:
        print("m=%2d: widest doubled product %.2f bits, hi %.2f, lo %.2f, c %.2f (of 64)" % (
            m, *[math.log2(mx[k]) for k in ("dbl", "hi", "lo", "c")]))
print("first magnitude past 2^64: doubled product %s, hi %s, lo %s, c %s" % tuple(first.get(k, "none") for k in ("dbl", "hi", "lo", "c")))
m = 1
while 2 * (2 * m * M) ** 2 < 2**64: m += 1
print("the question's bound 2*(limb)^2 < 2^64 with limb = 2*m*M holds up to m=%d; at the contract's m=8 the doubled product is %.2f bits" % (m - 1, math.log2(2 * (16 * M) ** 2)))
