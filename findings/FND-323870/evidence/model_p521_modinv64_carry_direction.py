#!/usr/bin/env python3
"""Bit-exact model of p521_modinv64 (libsecp521r1 @5576d1da, P521_MODINV64_LIMBS=9,
P521_MODINV64_CT_ITERS=22) on the secp256k1_int128 STRUCT backend, instrumented at every
secp256k1_i128_accum_mul site.

At each site the SH-4 code emitted by gcc 13.3.0 -m4 evaluates
      r->lo += lo;  hi += r->lo < lo;
as  cmp/eq HI(new r->lo),HI(lo) ; bf/s L ; cmp/hi HI,HI ; cmp/hi LO,LO ; L: movt
so the conditional branch is NOT taken exactly when the two high 32-bit words are equal.
This model reports, per dynamic site evaluation, whether that branch is taken.
"""
import random

M64 = (1 << 64) - 1
M62 = (1 << 62) - 1
LIMBS = 9
CT_ITERS = 22

def s64(x):
    x &= M64
    return x - (1 << 64) if x >> 63 else x

class I128:
    __slots__ = ('lo', 'hi')
    def __init__(self, lo=0, hi=0):
        self.lo = lo & M64
        self.hi = hi & M64

def from_i64(a):
    return I128(a, M64 if a < 0 else 0)

def i128_mul(r, a, b):
    p = a * b
    r.lo = p & M64
    r.hi = (p >> 64) & M64

SITES = []          # (function name, site tag) in evaluation order per call
ACCUM_LOG = []      # parallel: 1 if hi32(new_lo) != hi32(lo_product)  (branch taken)

def accum_mul(r, a, b, tag):
    p = a * b
    lo = p & M64
    hi = (p >> 64) & M64
    new_lo = (r.lo + lo) & M64
    carry = 1 if new_lo < lo else 0
    hi = (hi + carry) & M64
    ACCUM_LOG.append((tag, 1 if (new_lo >> 32) != (lo >> 32) else 0))
    r.lo = new_lo
    r.hi = (r.hi + hi) & M64

def rshift(r, n):
    if n >= 64:
        r.lo = (s64(r.hi) >> (n - 64)) & M64
        r.hi = (M64 if s64(r.hi) < 0 else 0)
    elif n > 0:
        r.lo = (((1 * r.hi) << (64 - n)) | (r.lo >> n)) & M64
        r.hi = (s64(r.hi) >> n) & M64

def to_u64(c): return c.lo
def to_i64(c): return s64(c.lo)

def divsteps_59(zeta, f0, g0):
    u, v, q, r = 8, 0, 0, 8
    f, g = f0 & M64, g0 & M64
    for i in range(3, 62):
        c1 = (zeta >> 63) & M64
        mask1 = c1
        mask2 = (-(g & 1)) & M64
        x = ((f ^ mask1) - mask1) & M64
        y = ((u ^ mask1) - mask1) & M64
        z = ((v ^ mask1) - mask1) & M64
        g = (g + (x & mask2)) & M64
        q = (q + (y & mask2)) & M64
        r = (r + (z & mask2)) & M64
        mask1 &= mask2
        zeta = s64(((zeta & M64) ^ mask1) - 1)
        f = (f + (g & mask1)) & M64
        u = (u + (q & mask1)) & M64
        v = (v + (r & mask1)) & M64
        g >>= 1
        u = (u << 1) & M64
        v = (v << 1) & M64
    return zeta, (s64(u), s64(v), s64(q), s64(r))

def update_de_62(d, e, t, mi):
    u, v, q, r = t
    LM = LIMBS
    sd = -1 if s64(d[LM - 1]) < 0 else 0
    se = -1 if s64(e[LM - 1]) < 0 else 0
    md = (u & sd) + (v & se)
    me = (q & sd) + (r & se)
    di = d[0]; ei = e[0]
    cd = I128(); i128_mul(cd, u, di)
    accum_mul(cd, v, ei, 'de:L385')
    ce = I128(); i128_mul(ce, q, di)
    accum_mul(ce, r, ei, 'de:L387')
    md = s64(md - (((mi['inv62'] * to_u64(cd) + (md & M64)) & M64) & M62))
    me = s64(me - (((mi['inv62'] * to_u64(ce) + (me & M64)) & M64) & M62))
    accum_mul(cd, mi['mod'][0], md, 'de:L392')
    accum_mul(ce, mi['mod'][0], me, 'de:L393')
    rshift(cd, 62); rshift(ce, 62)
    for i in range(1, LM):
        di = d[i]; ei = e[i]
        accum_mul(cd, u, di, 'de:L401')
        accum_mul(cd, v, ei, 'de:L402')
        accum_mul(ce, q, di, 'de:L403')
        accum_mul(ce, r, ei, 'de:L404')
        accum_mul(cd, mi['mod'][i], md, 'de:L405')
        accum_mul(ce, mi['mod'][i], me, 'de:L406')
        d[i-1] = to_u64(cd) & M62; rshift(cd, 62)
        e[i-1] = to_u64(ce) & M62; rshift(ce, 62)
    d[LM-1] = to_i64(cd)
    e[LM-1] = to_i64(ce)

def update_fg_62(f, g, t):
    u, v, q, r = t
    LM = LIMBS
    fi = f[0]; gi = g[0]
    cf = I128(); i128_mul(cf, u, fi)
    accum_mul(cf, v, gi, 'fg:L471')
    cg = I128(); i128_mul(cg, q, fi)
    accum_mul(cg, r, gi, 'fg:L473')
    rshift(cf, 62); rshift(cg, 62)
    for i in range(1, LM):
        fi = f[i]; gi = g[i]
        accum_mul(cf, u, fi, 'fg:L479')
        accum_mul(cf, v, gi, 'fg:L480')
        accum_mul(cg, q, fi, 'fg:L481')
        accum_mul(cg, r, gi, 'fg:L482')
        f[i-1] = to_u64(cf) & M62; rshift(cf, 62)
        g[i-1] = to_u64(cg) & M62; rshift(cg, 62)
    f[LM-1] = to_i64(cf)
    g[LM-1] = to_i64(cg)

def normalize_62(r, sign, mi):
    t = list(r)
    cond_add = s64(t[LIMBS-1]) >> 63
    for i in range(LIMBS):
        t[i] += mi['mod'][i] & cond_add
    cond_negate = s64(sign) >> 63
    for i in range(LIMBS):
        t[i] = ((t[i] ^ cond_negate) - cond_negate)
    for i in range(LIMBS-1):
        t[i+1] += s64(t[i]) >> 62
        t[i] &= M62
    cond_add = s64(t[LIMBS-1]) >> 63
    for i in range(LIMBS):
        t[i] += mi['mod'][i] & cond_add
    for i in range(LIMBS-1):
        t[i+1] += s64(t[i]) >> 62
        t[i] &= M62
    for i in range(LIMBS):
        r[i] = t[i]

def modinv64(x, mi):
    d = [0]*LIMBS
    e = [0]*LIMBS; e[0] = 1
    f = list(mi['mod'])
    g = list(x)
    zeta = -1
    for _ in range(CT_ITERS):
        zeta, t = divsteps_59(zeta, f[0], g[0])
        update_de_62(d, e, t, mi)
        update_fg_62(f, g, t)
    normalize_62(d, f[LIMBS-1], mi)
    return d

P_MOD = [0x3fffffffffffffff]*8 + [0x0000000001ffffff]
P_INV62 = 0x3fffffffffffffff
N_MOD = [0x3b6fb71e91386409, 0x2ed726e226711eba, 0x3cc0148f709a5d03,
         0x21a1e0efcbe59adf, 0x3ffffffffffffa51, 0x3fffffffffffffff,
         0x3fffffffffffffff, 0x3fffffffffffffff, 0x0000000001ffffff]
N_INV62 = 0x22d0a33286566a39

def limbs_from_int(v):
    v %= (1 << 521)
    out = []
    for i in range(LIMBS-1):
        out.append(v & M62); v >>= 62
    out.append(v)
    return out

def int_from_limbs(l):
    v = 0
    for i in range(LIMBS-1, -1, -1):
        v = (v << 62) + (l[i] & M62 if i < LIMBS-1 else l[i])
    return v

def run(name, x, p, mi):
    ACCUM_LOG.clear()
    xl = limbs_from_int(x)
    d = modinv64(list(xl), mi)
    got = int_from_limbs([d[i] if i == LIMBS-1 else d[i] for i in range(LIMBS)])
    ok = (got * x) % p == (1 if x % p else 0)
    taken = sum(t for _, t in ACCUM_LOG)
    n = len(ACCUM_LOG)
    per_site = {}
    for tag, t in ACCUM_LOG:
        a, b = per_site.get(tag, (0, 0))
        per_site[tag] = (a + t, b + 1)
    print(f'{name:14s} sites={n:5d} carry-branch taken={taken:5d} not-taken={n-taken:5d} '
          f'fraction-taken={taken/n:.6f} inverse_ok={ok}')
    return per_site, n, taken

if __name__ == '__main__':
    p = (1 << 521) - 1
    n = int_from_limbs(N_MOD)
    Gx = 0x00c6858e06b70404e9cd9e3ecb662395b4429c648139053fb521f828af606b4d3dbaa14b5e77efe75928fe1dc127a2ffa8de3348b3c1856a429bf97e7e31c2e5bd66
    mi_p = dict(mod=P_MOD, inv62=P_INV62)
    mi_n = dict(mod=N_MOD, inv62=N_INV62)
    cases = [('p:1', 1, p, mi_p), ('p:2', 2, p, mi_p), ('p:3', 3, p, mi_p),
             ('p:Gx', Gx, p, mi_p), ('p:p-1', p-1, p, mi_p),
             ('n:1', 1, n, mi_n), ('n:2', 2, n, mi_n), ('n:Gx%n', Gx % n, n, mi_n),
             ('n:n-1', n-1, n, mi_n)]
    random.seed(1234)
    for k in range(3):
        cases.append((f'p:rand{k}', random.randrange(1, p), p, mi_p))
        cases.append((f'n:rand{k}', random.randrange(1, n), n, mi_n))
    per_site_all = {}
    for name, x, mod, mi in cases:
        ps, tot, tk = run(name, x, mod, mi)
        for k, (t, c) in ps.items():
            a, b = per_site_all.get(k, (0, 0)); per_site_all[k] = (a+t, b+c)
    print('\nper-site (branch taken / evaluations) over all runs:')
    for k in sorted(per_site_all):
        t, c = per_site_all[k]
        print(f'  {k:9s} {t:6d}/{c:6d}  taken {100.0*t/c:.4f}%')
