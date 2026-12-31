#!/usr/bin/env python3
"""Clean-room check of bip-p521-schnorr/test-vectors.csv (own code, standard library only).

Usage: python3 -I check_p521_vectors.py <checkout of bitcoin-hashstone/bips at 621d3bb8>

Written from the text of bip-p521-schnorr.md. It reads the CSV as data and never imports or runs
reference.py. It answers one question: do the two rows with a wrong signature length (16 and 20)
test the length check of Verification step 1? Exit status 0 means every assertion below held.
"""
import csv
import hashlib
import pathlib
import sys

P = 2**521 - 1
B = int("0051953EB9618E1C9A1F929A21A0B68540EEA2DA725B99B315F3B8B489918EF109E1"
        "56193951EC7E937B1652C0BD3BB1BF073573DF883D2C34F1EF451FD46B503F00", 16)
N = int("01FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFA"
        "51868783BF2F966B7FCC0148F709A5D03BB5C9B8899C47AEBB6FB71E91386409", 16)
G = (int("00C6858E06B70404E9CD9E3ECB662395B4429C648139053FB521F828AF606B4D3DBA"
         "A14B5E77EFE75928FE1DC127A2FFA8DE3348B3C1856A429BF97E7E31C2E5BD66", 16),
     int("011839296A789A3BC0045C8A5FB42C7D1BD998F54449579B446817AFBD17273E662C"
         "97EE72995EF42640C550B9013FAD0761353C7086A272C24088BE94769FD16650", 16))


def add(a, b):
    if a is None:
        return b
    if b is None:
        return a
    if a[0] == b[0]:
        if (a[1] + b[1]) % P == 0:
            return None
        m = (3 * a[0] * a[0] - 3) * pow(2 * a[1], -1, P) % P
    else:
        m = (b[1] - a[1]) * pow(b[0] - a[0], -1, P) % P
    x = (m * m - a[0] - b[0]) % P
    return x, (m * (a[0] - x) - a[1]) % P


def mul(k, pt):
    acc = None
    while k:
        if k & 1:
            acc = add(acc, pt)
        pt = add(pt, pt)
        k >>= 1
    return acc


def decode(enc):
    """decode_point of the text, for a 66-byte string."""
    if len(enc) != 66 or enc[0] & 0x7E:
        return None
    x = int.from_bytes(enc, "big") % 2**527
    if x >= P:
        return None
    c = (x**3 - 3 * x + B) % P
    y = pow(c, 2**519, P)
    if y * y % P != c:
        return None
    return (x, y) if y % 2 == enc[0] >> 7 else (x, P - y)


def frame(b):
    return len(b).to_bytes(8, "big") + b


def challenge(r, pk, m):
    t = frame(b"libp521/v4") + frame(b"SHAKE256") + frame(b"schnorr/challenge") + (66).to_bytes(8, "big")
    t += frame(r) + frame(pk) + frame(m)
    return int.from_bytes(hashlib.shake_256(t).digest(66), "big") % N


LENGTH_RULES = {
    "exact": lambda n: n == 132,
    "none": lambda n: True,
    "at most 132": lambda n: n <= 132,
    "at least 132": lambda n: n >= 132,
}
S_READINGS = {
    "sig[66:]": lambda sig: sig[66:],
    "sig[66:132]": lambda sig: sig[66:132],
}


def verify(pk, m, sig, rule="exact", s_reading="sig[66:]"):
    """Verification steps 1 to 6 of the text. rule replaces only the test len(sig) = 132."""
    if len(pk) != 66 or not LENGTH_RULES[rule](len(sig)):
        return False
    r = sig[:66]
    pt, rt = decode(pk), decode(r)
    if pt is None or rt is None:
        return False
    s = int.from_bytes(S_READINGS[s_reading](sig), "big")
    if s >= N:
        return False
    return mul(s, G) == add(rt, mul(challenge(r, pk, m), pt))


def main():
    base = pathlib.Path(sys.argv[1]) / "bip-p521-schnorr"
    with open(base / "test-vectors.csv", newline="") as f:
        rows = list(csv.DictReader(f))
    assert len(rows) == 23 and mul(N, G) is None
    data = [(int(r["index"]), bytes.fromhex(r["public key"]), bytes.fromhex(r["message"]),
             bytes.fromhex(r["signature"]), r["verification result"] == "TRUE", r["comment"]) for r in rows]
    valid = [d for d in data if d[4]]
    lens = {n: [d[0] for d in data if len(d[3]) == n] for n in sorted({len(d[3]) for d in data})}
    print("signature length: rows")
    for n, idx in lens.items():
        print(f"  {n}: {idx}")
    assert lens[131] == [16] and lens[133] == [20] and len(lens) == 3

    byidx = {d[0]: d for d in data}
    s1 = int.from_bytes(byidx[1][3][66:], "big")
    print("\nrows 16 and 20 against the valid row 1 (same key and message):")
    a, b, v = byidx[16], byidx[20], byidx[1]
    assert a[1:3] == b[1:3] == v[1:3] and a[3] == v[3][:-1] and b[3] == v[3] + b"\x00"
    s16, s20 = (int.from_bytes(x[3][66:], "big") for x in (a, b))
    assert s16 == s1 >> 8 and s20 == s1 << 8 and s16 < N <= s20
    print("  row 16 = row 1 without its last byte:  int(sig[66:]) = s >> 8, below n, equation fails")
    print("  row 20 = row 1 with 00 at the end:     int(sig[66:]) = s << 8, not below n")

    # The two re-encodings that no row contains: the length changes at the front of s.
    assert all(d[3][66] == 0 for d in valid)
    longer = [(d[1], d[2], d[3][:66] + b"\x00" + d[3][66:]) for d in valid]
    shorter = [(d[1], d[2], d[3][:66] + d[3][67:]) for d in valid]
    assert {len(x[2]) for x in longer} == {133} and {len(x[2]) for x in shorter} == {131}
    present = {d[3] for d in data}
    assert not present & {x[2] for x in longer + shorter}

    print("\nrule on len(sig)  s read from   rows as the file says   accepts r||00||s   accepts r||s[1:]")
    got = {}
    for rule in LENGTH_RULES:
        for rd in S_READINGS:
            bad = [d[0] for d in data if verify(d[1], d[2], d[3], rule, rd) != d[4]]
            lo = sum(verify(*x, rule, rd) for x in longer)
            sh = sum(verify(*x, rule, rd) for x in shorter)
            got[rule, rd] = (bad, lo, sh)
            print(f"{rule:<16}  {rd:<12}  {23 - len(bad)} of 23{'  wrong: ' + str(bad) if bad else '':<14} "
                  f"{lo} of 5             {sh} of 5")
    assert got["exact", "sig[66:]"] == got["exact", "sig[66:132]"] == ([], 0, 0)
    assert got["none", "sig[66:]"] == ([], 5, 5)
    assert got["at most 132", "sig[66:]"] == got["at most 132", "sig[66:132]"] == ([], 0, 5)
    assert got["at least 132", "sig[66:]"] == ([], 5, 0)
    assert got["none", "sig[66:132]"][0] == got["at least 132", "sig[66:132]"][0] == [20]
    print("\nall assertions held")


main()
