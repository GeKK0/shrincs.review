# Word-level port of libsecp521r1 5576d1da p521/src/scalar_impl.h p521_scalar_mul (L288-333) on the
# 32-bit p521_mul64 fallback (L116-124) and p521_mul_acc (L129-149), with p521_sc_gte_n / p521_sc_csub_n.
# Part 1 checks the reduction. Part 2 is a cost model only: per (a[i], b[j]) the clang Book-E build
# issues one mullw and one mulhwu per 32-bit half pair, rA = half of b[j], rB = half of a[i]
# (evidence/scalar_mul_ppc_e500_O2.s). A multiply is charged 1-4 cycles = significant bytes of the early-out
# operand. Which operand is used is not published, so rA and rB rules are both modelled.
# Nothing here is a measurement. Run: python3 -I scalar_mul_check.py
import math
import random

M64, M32 = (1 << 64) - 1, (1 << 32) - 1
NW = [0xbb6fb71e91386409, 0x3bb5c9b8899c47ae, 0x7fcc0148f709a5d0, 0x51868783bf2f966b,
      0xfffffffffffffffa, M64, M64, M64, 0x1ff]                        # P521_SC_N
NCW = [0x449048e16ec79bf7, 0xc44a36477663b851, 0x8033feb708f65a2f, 0xae79787c40d06994, 0x5]  # P521_SC_NC
val = lambda w: sum(x << (64 * i) for i, x in enumerate(w))
N, NC = val(NW), val(NCW)
assert NC == (1 << 521) - N


def sb(v):
    return max(1, (v.bit_length() + 7) // 8)


class Cost:
    def __init__(s):
        s.c = {k: 0 for k in ("rA_all", "rB_all", "rA_mullw", "rB_mullw")}

    def mul(s, ra, rb, op):           # op: "mullw" or "mulhwu"
        s.c["rA_all"] += sb(ra); s.c["rB_all"] += sb(rb)
        if op == "mullw":
            s.c["rA_mullw"] += sb(ra); s.c["rB_mullw"] += sb(rb)


def mul64(a, b, cost):               # L116-124, operands as in the clang build: rA = b half, rB = a half
    a0, a1, b0, b1 = a & M32, a >> 32, b & M32, b >> 32
    for x in (a0, a1):
        for y in (b0, b1):
            cost.mul(y, x, "mullw"); cost.mul(y, x, "mulhwu")
    p00, p01, p10, p11 = a0 * b0, a0 * b1, a1 * b0, a1 * b1
    mid = (p00 >> 32) + (p01 & M32) + (p10 & M32)
    return (p11 + (p01 >> 32) + (p10 >> 32) + (mid >> 32)) & M64, ((p00 & M32) | (mid << 32)) & M64


def add3(a, b, c):
    t = a + b + c
    return t & M64, t >> 64


def mul_acc(acc, acc_len, a, an, b, bn, cost):   # L129-149
    for i in range(an):
        carry = 0
        for j in range(bn):
            hi, lo = mul64(a[i], b[j], cost)
            acc[i + j], cout = add3(acc[i + j], lo, carry)
            carry = hi + cout
        for j in range(i + bn, acc_len):
            acc[j], carry = add3(acc[j], carry, 0)
        assert carry == 0


def gte_n(a):
    borrow = 0
    for i in range(9):
        t = a[i] - NW[i] - borrow
        borrow = 1 if t < 0 else 0
    return 1 - borrow


def scalar_mul(a, b, costs=None, stats=None):   # L288-333
    c = costs or [Cost(), Cost(), Cost()]
    ad, bd = [(a >> (64 * k)) & M64 for k in range(9)], [(b >> (64 * k)) & M64 for k in range(9)]
    prod = [0] * 18
    mul_acc(prod, 18, ad, 9, bd, 9, c[0])                          # L296
    m1 = prod[:8] + [prod[8] & 0x1ff] + [0] * 5
    h0 = [((prod[i + 8] >> 9) | (prod[i + 9] << 55)) & M64 for i in range(8)] + [prod[16] >> 9]
    mul_acc(m1, 14, h0, 9, NCW, 5, c[1])                           # L308
    m2 = m1[:8] + [m1[8] & 0x1ff, 0]
    h1 = [((m1[i + 8] >> 9) | (m1[i + 9] << 55)) & M64 for i in range(4)] + [m1[12] >> 9]
    assert val(h1) < (1 << 259)
    mul_acc(m2, 10, h1, 5, NCW, 5, c[2])                           # L320
    assert m2[9] == 0
    ge = gte_n(m2)
    r = val(m2) - N if ge else val(m2)
    if stats is not None:
        stats["max_m2"] = max(stats.get("max_m2", 0), val(m2))
    assert 0 <= r < N and r >> 512 <= 0x1ff and r == a * b % N
    return r, c


# ---------------- Part 1: reduction is exact ----------------
st = {}
assert scalar_mul(N - 1, N - 1, stats=st)[0] == 1
for x in (0, 1, 2, N - 1, N - 2, 1 << 520, (1 << 520) - 1):
    assert scalar_mul(x, 0, stats=st)[0] == 0 and scalar_mul(0, x, stats=st)[0] == 0
rng = random.Random(5)
for _ in range(2000):
    a = rng.randrange(1, N)
    assert scalar_mul(a, pow(a, -1, N), stats=st)[0] == 1
    assert scalar_mul(a, N - a, stats=st)[0] == (-a * a) % N
    assert scalar_mul(a, rng.randrange(N), stats=st)[0] is not None
print("part1: (n-1)^2 -> 1, x*0 -> 0, 2000 a*a^-1 -> 1, a*(n-a) and random products exact")
print("part1: max m2 seen = 2^%.6f, n = 2^%.6f, 2n = 2^%.6f, m2 < 2n: %s" % (
    math.log2(st["max_m2"]), math.log2(N), math.log2(2 * N), st["max_m2"] < 2 * N))
# analytic bound: L1 < 2^521, H1 < 2^259, NC < 2^259 -> m2 < 2^521 + 2^518 < 2n
assert (1 << 521) + (1 << 518) < 2 * N
print("part1: analytic m2 < 2^521 + 2^518 < 2n holds, so one conditional subtraction suffices; d[8] <= 0x1ff on every output")

# ---------------- Part 2: cost model (model only, not measured) ----------------
def tot(c, key, calls=(0, 1, 2)):
    return sum(c[i].c[key] for i in calls)

rng = random.Random(7)
tweak, e = rng.randrange(1, N), rng.randrange(1, N)
red_rA = set()
sch = {"rA_all": [], "rB_all": []}
tw = {"rA_all": [], "rB_all": []}
for _ in range(300):
    k = rng.randrange(1, N)
    _, c = scalar_mul(e, k)                 # Schnorr L66: a = e (public), b = sk
    for key in sch: sch[key].append(tot(c, key))
    red_rA.add(tot(c, "rA_all", (1, 2)))
    _, c = scalar_mul(k, tweak)             # tweak_mul: a = key, b = public tweak
    for key in tw: tw[key].append(tot(c, key))
rng_s = lambda xs: "%d-%d (spread %d)" % (min(xs), max(xs), max(xs) - min(xs))
print("part2: Schnorr s = e*sk, rA rule:", rng_s(sch["rA_all"]), "| rB rule:", rng_s(sch["rB_all"]))
print("part2: tweak_mul key*tweak, rA rule:", rng_s(tw["rA_all"]), "| rB rule:", rng_s(tw["rB_all"]))
print("part2: rA rule, reduction calls L308+L320 distinct costs over 300 secrets:", len(red_rA), "(constant)")
k0 = rng.randrange(1, 1 << 512) | (1 << 512)
k1 = k0 | (1 << 520)
c0, c1 = scalar_mul(e, k0)[1], scalar_mul(e, k1)[1]
print("part2: bit-520 pair, sk as b at L296, rA rule: mullw+mulhwu delta %d, mullw-only delta %d" % (
    c1[0].c["rA_all"] - c0[0].c["rA_all"], c1[0].c["rA_mullw"] - c0[0].c["rA_mullw"]))
c0, c1 = scalar_mul(k0, tweak)[1], scalar_mul(k1, tweak)[1]
print("part2: bit-520 pair, key as a at L296, rB rule: mullw+mulhwu delta %d, mullw-only delta %d" % (
    c1[0].c["rB_all"] - c0[0].c["rB_all"], c1[0].c["rB_mullw"] - c0[0].c["rB_mullw"]))
