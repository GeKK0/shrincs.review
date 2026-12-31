#!/usr/bin/env python3
"""Model of the low-half borrow bits that the clang AVR builds branch on.

p521_sc_gte_n(a) (p521/src/scalar_impl.h L73-81) calls p521_u64_subb(a[i], n[i], borrow) for i = 0..8.
In the non-int128 path (L65-68):
    lo   = (a & 0xffffffff) - (b & 0xffffffff) - bin      (64-bit)
    hi   = (a >> 32) - (b >> 32) - (lo >> 63)
    bout = hi >> 63
The compiled AVR code materialises (lo >> 63) with a compare and a conditional branch:
taken (brlo) / not taken (brsh form at -O1) exactly when  (a & 0xffffffff) < (n[i] & 0xffffffff) + bin.
This script computes those nine bits for given inputs; it runs no library code.
"""
import random, collections, math, sys

N_WORDS = [0xbb6fb71e91386409, 0x3bb5c9b8899c47ae, 0x7fcc0148f709a5d0, 0x51868783bf2f966b,
           0xfffffffffffffffa, 0xffffffffffffffff, 0xffffffffffffffff, 0xffffffffffffffff, 0x1ff]
NC_WORDS = [0x449048e16ec79bf7, 0xc44a36477663b851, 0x8033feb708f65a2f, 0xae79787c40d06994, 0x5]
N = sum(w << (64 * i) for i, w in enumerate(N_WORDS))
NC = sum(w << (64 * i) for i, w in enumerate(NC_WORDS))
assert N + NC == 1 << 521          # P521_SC_N and P521_SC_NC of p521/src/curves/secp521r1.h L62, L64
M32, M64 = 0xffffffff, (1 << 64) - 1

def words(x):
    return [(x >> (64 * i)) & M64 for i in range(9)]

def trace(x):
    """Return (nine low-half borrow bits, result of p521_sc_gte_n) for the 9-word value x."""
    a = words(x)
    bin_ = 0
    bits = []
    for i in range(9):
        lo = ((a[i] & M32) - (N_WORDS[i] & M32) - bin_) & M64     # L65
        blo = lo >> 63                                            # the value the branch materialises
        assert blo == (1 if (a[i] & M32) < (N_WORDS[i] & M32) + bin_ else 0)   # the compare in the emitted code
        hi = ((a[i] >> 32) - (N_WORDS[i] >> 32) - blo) & M64      # L66
        bin_ = hi >> 63                                           # L68
        bits.append(blo)
    ge = 1 - bin_
    assert ge == (1 if x >= N else 0)
    return bits, ge

def stats(label, gen, count):
    rnd = random.Random(20261224)
    per = [0] * 9
    vecs = collections.Counter()
    zdist = collections.Counter()
    for _ in range(count):
        x = gen(rnd)
        b, ge = trace(x)
        for i in range(9):
            per[i] += b[i]
        vecs[tuple(b)] += 1
        zdist[9 - sum(b)] += 1
    ent = -sum(c / count * math.log2(c / count) for c in vecs.values())
    print('== %s (%d samples)' % (label, count))
    print('   branch-taken rate per word 0..8 (low-half borrow = 1): ' + ' '.join('%.4f' % (p / count) for p in per))
    print('   distinct nine-bit direction vectors: %d ; Shannon entropy of the vector: %.3f bits' % (len(vecs), ent))
    print('   words without low-half borrow (Z) -> samples: ' + ', '.join('Z=%d: %d' % (z, zdist[z]) for z in sorted(zdist)))
    print('   -O1 cycle term 2*Z: min %d, max %d cycles' % (2 * min(zdist), 2 * max(zdist)))

if __name__ == '__main__':
    cnt = int(sys.argv[1]) if len(sys.argv) > 1 else 100000
    # the two secret-key examples of the candidate
    for d in (0x1, 0xffffffff):
        b, ge = trace(d)
        print('seckey d = 0x%x: direction bits word0..8 = %s, p521_sc_gte_n = %d' % (d, ''.join(map(str, b)), ge))
    stats('p521_scalar_set_b66: w = secret key d, uniform in [1, n-1]', lambda r: r.randrange(1, N), cnt)
    stats('p521_scalar_add: t = a + b, a and b uniform in [1, n-1]', lambda r: r.randrange(1, N) + r.randrange(1, N), cnt)
