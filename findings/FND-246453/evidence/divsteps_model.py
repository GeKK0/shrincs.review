# Own model of p521_modinv32 matrix entries (pinned modinv32_impl.h L117-169, L397-417).
# Python port of divsteps_30 plus the exact big-integer f, g update; asserts g == 0 and |f| == 1.
# Counts how many matrix entries fit a sign-extended halfword (-2^15 <= x < 2^15), the PPC405
# "Halfword x Word" case (Table C-1: reissue 2 / latency 3 instead of 4 / 5 for mullw, mulhw).
# Usage: python3 -I divsteps_model.py <seed>. Nothing from the pin is executed.
import random, sys
P = 2**521 - 1
M32 = 2**32 - 1
def s32(x): x &= M32; return x - (1<<32) if x>>31 else x
def divsteps30(zeta, f0, g0):
    u,v,q,r = 1,0,0,1; f,g = f0,g0
    for _ in range(30):
        m1 = M32 if zeta < 0 else 0
        m2 = M32 if g & 1 else 0
        x = ((f ^ m1) - m1) & M32; y = ((u ^ m1) - m1) & M32; z = ((v ^ m1) - m1) & M32
        g = (g + (x & m2)) & M32; q = (q + (y & m2)) & M32; r = (r + (z & m2)) & M32
        m1 &= m2
        zeta = s32((zeta & M32) ^ m1) - 1
        f = (f + (g & m1)) & M32; u = (u + (q & m1)) & M32; v = (v + (r & m1)) & M32
        g >>= 1; u = (u << 1) & M32; v = (v << 1) & M32
    return zeta, s32(u), s32(v), s32(q), s32(r)
def small(x): return -32768 <= x < 32768
random.seed(int(sys.argv[1]) if len(sys.argv) > 1 else 1)
N = 200
tot_small_coef = 0; tot_coef = 0; per_inv = []
for _ in range(N):
    x = random.randrange(1, P)
    f, g, zeta = P, x, -1
    cnt = 0
    for it in range(43):
        zeta, u, v, q, r = divsteps30(zeta, f & M32, g & M32)
        for c in (u, v, q, r):
            tot_coef += 1
            if small(c): tot_small_coef += 1; cnt += 1
        f, g = (u*f + v*g) >> 30, (q*f + r*g) >> 30
    assert g == 0 and abs(f) == 1
    per_inv.append(cnt)
per_inv.sort()
print("coef small fraction %.4f" % (tot_small_coef / tot_coef))
print("small coefs per inversion: min %d median %d max %d" % (per_inv[0], per_inv[N//2], per_inv[-1]))
# each entry multiplies 18 d/e limbs + 18 f/g limbs, each a mullw+mulhw pair: 72 multiplies, 2 cycles fewer each
print("cycle delta per small coef (latency 5->3 or reissue 4->2): ~%d cycles" % (36*2*2))
print("per-inversion spread (max-min) ~%d cycles" % ((per_inv[-1]-per_inv[0])*144))
