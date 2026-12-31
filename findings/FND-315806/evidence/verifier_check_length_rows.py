#!/usr/bin/env python3
"""Verifier's clean-room check for the signature length rows of the P-521 Schnorr vectors.

Run:  python3 -I verifier_check_length_rows.py <checkout of bitcoin-hashstone/bips at 621d3bb8>

Written from the text of bip-p521-schnorr.md (Notation and Verification) alone, standard library only.
It reads bip-p521-schnorr/test-vectors.csv as data and never imports or runs any file of the checkout.
"""
import csv
import hashlib
import os
import sys

# P-521 (SEC 2, section 2.6.1), written from the standard and self-checked below.
p = 2**521 - 1
b = 0x0051953EB9618E1C9A1F929A21A0B68540EEA2DA725B99B315F3B8B489918EF109E156193951EC7E937B1652C0BD3BB1BF073573DF883D2C34F1EF451FD46B503F00
Gx = 0x00C6858E06B70404E9CD9E3ECB662395B4429C648139053FB521F828AF606B4D3DBAA14B5E77EFE75928FE1DC127A2FFA8DE3348B3C1856A429BF97E7E31C2E5BD66
Gy = 0x011839296A789A3BC0045C8A5FB42C7D1BD998F54449579B446817AFBD17273E662C97EE72995EF42640C550B9013FAD0761353C7086A272C24088BE94769FD16650
n = int("01FF" + "FFFFFFFF" * 7 + "FFFFFFFA" + "51868783BF2F966B7FCC0148F709A5D03BB5C9B8899C47AEBB6FB71E91386409", 16)
INF = None


def add(P, Q):
    if P is INF:
        return Q
    if Q is INF:
        return P
    x1, y1 = P
    x2, y2 = Q
    if x1 == x2:
        if (y1 + y2) % p == 0:
            return INF
        lam = (3 * x1 * x1 - 3) * pow(2 * y1, -1, p) % p
    else:
        lam = (y2 - y1) * pow(x2 - x1, -1, p) % p
    x3 = (lam * lam - x1 - x2) % p
    return (x3, (lam * (x1 - x3) - y1) % p)


def mul(k, P):
    R = INF
    while k:
        if k & 1:
            R = add(R, P)
        P = add(P, P)
        k >>= 1
    return R


def u64(x):
    return x.to_bytes(8, "big")


def frame(x):
    return u64(len(x)) + x


def expand(tag, *parts):
    t = frame(b"libp521/v4") + frame(b"SHAKE256") + frame(tag) + u64(66)
    for part in parts:
        t += frame(part)
    return hashlib.shake_256(t).digest(66)


def hash_to_scalar(tag, *parts):
    return int.from_bytes(expand(tag, *parts), "big") % n


def decode_point(enc):
    if len(enc) != 66:
        return None
    if enc[0] & 0x7E:
        return None
    x = int.from_bytes(enc, "big") % 2**527
    if x >= p:
        return None
    c = (x * x * x - 3 * x + b) % p
    y = pow(c, 2**519, p)
    if y * y % p != c:
        return None
    if y % 2 == (enc[0] >> 7):
        return (x, y)
    return (x, p - y)


def verify(pk, m, sig, length_rule, s_rule):
    """length_rule: 'exact' | 'none' | 'le132' | 'ge132'.  s_rule: 'tail' (sig[66:]) | 'slice' (sig[66:132])."""
    if len(pk) != 66:
        return False, "len(pk)"
    if length_rule == "exact" and len(sig) != 132:
        return False, "len(sig)"
    if length_rule == "le132" and len(sig) > 132:
        return False, "len(sig)"
    if length_rule == "ge132" and len(sig) < 132:
        return False, "len(sig)"
    P = decode_point(pk)
    if P is None:
        return False, "decode pk"
    r = sig[0:66]
    R = decode_point(r)
    if R is None:
        return False, "decode R"
    sbytes = sig[66:] if s_rule == "tail" else sig[66:132]
    s = int.from_bytes(sbytes, "big")  # fewer than 66 bytes: the integer of the bytes present
    if s >= n:
        return False, "s >= n"
    e = hash_to_scalar(b"schnorr/challenge", r, pk, m)
    if mul(s, (Gx, Gy)) != add(R, mul(e, P)):
        return False, "equation"
    return True, "ok"


def main():
    root = sys.argv[1]
    # self-checks of the constants
    assert (Gy * Gy - (Gx**3 - 3 * Gx + b)) % p == 0
    assert mul(n, (Gx, Gy)) is INF
    with open(os.path.join(root, "bip-p521-schnorr", "test-vectors.csv"), newline="") as f:
        rows = list(csv.reader(f))
    head, rows = rows[0], rows[1:]
    assert head[:7] == ["index", "secret key", "public key", "aux_rand", "message", "signature", "verification result"]
    print("data rows:", len(rows))
    vec = []
    for r in rows:
        vec.append((int(r[0]), bytes.fromhex(r[2]), bytes.fromhex(r[4]), bytes.fromhex(r[5]), r[6] == "TRUE", r[7]))
    variants = [("exact", "tail"), ("exact", "slice"), ("none", "tail"), ("none", "slice"),
                ("le132", "tail"), ("le132", "slice"), ("ge132", "tail"), ("ge132", "slice")]
    results = {}
    for v in variants:
        bad = []
        for (i, pk, m, sig, exp, _c) in vec:
            got, why = verify(pk, m, sig, *v)
            results[(v, i)] = (got, why)
            if got != exp:
                bad.append(i)
        print("length rule %-5s s from %-5s: %d of %d rows as recorded; differing rows: %s"
              % (v[0], v[1], len(vec) - len(bad), len(vec), bad))
    print("reasons under the exact rule:", {i: results[(("exact", "slice"), i)][1] for (i, *_r) in vec})
    for i in (16, 20):
        print("row %d reasons:" % i, {"%s/%s" % v: results[(v, i)][1] for v in variants})
    # rows 16 and 20 against every valid row
    valid = [t for t in vec if t[4]]
    print("valid rows:", [t[0] for t in valid], "first byte of s:", ["%02x" % t[3][66] for t in valid],
          "sig lengths:", sorted({len(t[3]) for t in vec}), "rows with len != 132:", [t[0] for t in vec if len(t[3]) != 132],
          "pk lengths != 66:", [t[0] for t in vec if len(t[1]) != 66])
    for i in (16, 20):
        t = vec[i]
        for u in valid:
            if t[1] == u[1] and t[2] == u[2]:
                if t[3] == u[3][:-1]:
                    print("row %d = row %d signature without its last byte (dropped byte %02x)" % (i, u[0], u[3][-1]))
                if t[3][:132] == u[3] and len(t[3]) == 133:
                    print("row %d = row %d signature plus byte %02x" % (i, u[0], t[3][132]))
    # the two re-encodings of each valid row
    for v in variants:
        a = [verify(pk, m, sig[:66] + b"\x00" + sig[66:], *v)[0] for (_i, pk, m, sig, _e, _c) in valid]
        s1 = [verify(pk, m, sig[:66] + sig[67:], *v)[0] for (_i, pk, m, sig, _e, _c) in valid]
        print("length rule %-5s s from %-5s: accepts r||00||s for %d of %d, r||s[1:] for %d of %d"
              % (v[0], v[1], sum(a), len(a), sum(s1), len(s1)))
    # any wrong-length row whose s (either reading) is still below n and satisfies the equation?
    for (i, pk, m, sig, exp, _c) in vec:
        if len(sig) != 132:
            for sr in ("tail", "slice"):
                print("row %d (len %d) with no length test, s from %s: %s" % ((i, len(sig), sr) + (results[(("none", sr), i)][1],)))
    ok = all(results[(("exact", s), i)][0] == exp for s in ("tail", "slice") for (i, _p, _m, _s, exp, _c) in vec)
    sys.exit(0 if ok else 1)


if __name__ == "__main__":
    main()
