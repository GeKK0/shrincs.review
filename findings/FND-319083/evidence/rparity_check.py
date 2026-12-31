#!/usr/bin/env python3
"""Own clean-room check (lane LSE-366683, A7). Written from bip-p521-schnorr.md
(bitcoin-hashstone/bips 621d3bb8, blob 1794608e) L44-118; imports no upstream code.

1. Spec verifier (Verification steps 1-7, full-point equation s*G == R + e*P) run on the
   23 published rows of bip-p521-schnorr/test-vectors.csv (data only).
2. Variant X: identical, except the last step compares only x(s*G - e*P) with x(R)
   (a BIP340-style "x(R') == r" port that drops parity from the comparison).
3. Variant D: decodes R ignoring its parity bit (always the even root), full compare.
4. For each valid row (secret key published in the CSV), a key holder's signature over
   the parity-flipped nonce encoding: R = k*G, r* = encode_point(-R), e* = H(r*, pk, m),
   s* = k + e*d. Spec requires rejection (decode(r*) = -R != s*G - e*P = R).
Usage: python3 -I rparity_check.py <test-vectors.csv>
"""
import csv
import hashlib
import sys

P = 2**521 - 1
N = int("01FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFA51868783BF2F966B7FCC0148F709A5D03BB5C9B8899C47AEBB6FB71E91386409", 16)
B = int("0051953EB9618E1C9A1F929A21A0B68540EEA2DA725B99B315F3B8B489918EF109E156193951EC7E937B1652C0BD3BB1BF073573DF883D2C34F1EF451FD46B503F00", 16)
GX = int("00C6858E06B70404E9CD9E3ECB662395B4429C648139053FB521F828AF606B4D3DBAA14B5E77EFE75928FE1DC127A2FFA8DE3348B3C1856A429BF97E7E31C2E5BD66", 16)
GY = int("011839296A789A3BC0045C8A5FB42C7D1BD998F54449579B446817AFBD17273E662C97EE72995EF42640C550B9013FAD0761353C7086A272C24088BE94769FD16650", 16)
G = (GX, GY)
SIZE = 66


def add(p1, p2):
    if p1 is None:
        return p2
    if p2 is None:
        return p1
    if p1[0] == p2[0] and (p1[1] + p2[1]) % P == 0:
        return None
    if p1 == p2:
        lam = (3 * p1[0] * p1[0] - 3) * pow(2 * p1[1], P - 2, P) % P
    else:
        lam = (p2[1] - p1[1]) * pow(p2[0] - p1[0], P - 2, P) % P
    x3 = (lam * lam - p1[0] - p2[0]) % P
    return (x3, (lam * (p1[0] - x3) - p1[1]) % P)


def mul(pt, k):
    r = None
    for i in range(k.bit_length() - 1, -1, -1):
        r = add(r, r)
        if (k >> i) & 1:
            r = add(r, pt)
    return r


def neg(pt):
    return None if pt is None else (pt[0], (P - pt[1]) % P)


def b66(x):
    return x.to_bytes(SIZE, "big")


def encode_point(pt):  # L54
    x, y = pt
    return b66(x + 2**527 * (y % 2))


def decode_point(enc, ignore_parity=False):  # L55
    if len(enc) != SIZE or enc[0] & 0x7E:
        return None
    x = int.from_bytes(enc, "big") % 2**527
    if x >= P:
        return None
    c = (x**3 - 3 * x + B) % P
    y = pow(c, 2**519, P)
    if y * y % P != c:
        return None
    bit = 0 if ignore_parity else enc[0] >> 7
    return (x, y) if y % 2 == bit else (x, P - y)


def frame(x):  # L53
    return len(x).to_bytes(8, "big") + x


def hash_to_scalar(tag, *parts):  # L56-57
    t = frame(b"libp521/v4") + frame(b"SHAKE256") + frame(tag) + (66).to_bytes(8, "big")
    for part in parts:
        t += frame(part)
    return int.from_bytes(hashlib.shake_256(t).digest(66), "big") % N


def verify(pk, m, sig, mode="spec"):  # L100-106
    if len(pk) != 66 or len(sig) != 132:
        return False
    Pt = decode_point(pk)
    if Pt is None:
        return False
    r = sig[:66]
    R = decode_point(r, ignore_parity=(mode == "D"))
    if R is None:
        return False
    s = int.from_bytes(sig[66:], "big")
    if s >= N:
        return False
    e = hash_to_scalar(b"schnorr/challenge", r, pk, m)
    Rp = add(mul(G, s), neg(mul(Pt, e)))  # R' = s*G - e*P
    if Rp is None:
        return False
    if mode == "X":
        return Rp[0] == R[0]
    return Rp == R


def main():
    assert mul(G, N) is None and (GY * GY - (GX**3 - 3 * GX + B)) % P == 0
    rows = list(csv.DictReader(open(sys.argv[1])))
    print(f"rows: {len(rows)}")
    agree = {"spec": 0, "X": 0, "D": 0}
    for row in rows:
        pk, m, sig = (bytes.fromhex(row[k]) for k in ("public key", "message", "signature"))
        want = row["verification result"] == "TRUE"
        got = {mode: verify(pk, m, sig, mode) for mode in agree}
        for mode in agree:
            agree[mode] += got[mode] == want
        if any(got[mode] != want for mode in agree):
            print(f"  row {row['index']}: expected {want}, spec {got['spec']}, X {got['X']}, D {got['D']} | {row['comment']}")
    print("rows matching the CSV result:", {k: f"{v}/{len(rows)}" for k, v in agree.items()})

    print("key-holder signatures over the parity-flipped nonce encoding (valid-row keys):")
    for row in rows:
        if row["verification result"] != "TRUE":
            continue
        d = int.from_bytes(bytes.fromhex(row["secret key"]), "big")
        pk = bytes.fromhex(row["public key"])
        m = bytes.fromhex(row["message"])
        assert encode_point(mul(G, d)) == pk
        k = hash_to_scalar(b"lane-366683/k", pk, m)  # any nonzero nonce
        R = mul(G, k)
        r_honest = encode_point(R)
        r_flip = encode_point(neg(R))
        assert r_flip[1:] == r_honest[1:] and (r_flip[0] ^ r_honest[0]) == 0x80
        ctrl = r_honest + b66((k + hash_to_scalar(b"schnorr/challenge", r_honest, pk, m) * d) % N)
        flip = r_flip + b66((k + hash_to_scalar(b"schnorr/challenge", r_flip, pk, m) * d) % N)
        print(f"  row {row['index']}: control spec={verify(pk, m, ctrl)} X={verify(pk, m, ctrl, 'X')} | "
              f"flipped spec={verify(pk, m, flip)} X={verify(pk, m, flip, 'X')} D={verify(pk, m, flip, 'D')}")
        if row["index"] == "0":
            print(f"    row 0 flipped sig = {flip.hex()}")


if __name__ == "__main__":
    main()
