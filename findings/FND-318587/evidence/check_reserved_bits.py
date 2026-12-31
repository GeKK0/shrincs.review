#!/usr/bin/env python3
"""Clean-room NIST P-521 packed66 Schnorr check for reserved-bit omission.

Usage:
  python3 -I check_reserved_bits.py <test-vectors.csv> [p521_schnorr_vectors.json]

Reads the vector files strictly as data; imports no upstream code.
"""
import csv
import hashlib
import json
import sys

# SEC 2 / FIPS 186-5 secp521r1 parameters
P = (1 << 521) - 1
B = 0x0051953EB9618E1C9A1F929A21A0B68540EEA2DA725B99B315F3B8B489918EF109E156193951EC7E937B1652C0BD3BB1BF073573DF883D2C34F1EF451FD46B503F00
N = 0x01FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFA51868783BF2F966B7FCC0148F709A5D03BB5C9B8899C47AEBB6FB71E91386409
GX = 0x00C6858E06B70404E9CD9E3ECB662395B4429C648139053FB521F828AF606B4D3DBAA14B5E77EFE75928FE1DC127A2FFA8DE3348B3C1856A429BF97E7E31C2E5BD66
GY = 0x011839296A789A3BC0045C8A5FB42C7D1BD998F54449579B446817AFBD17273E662C97EE72995EF42640C550B9013FAD0761353C7086A272C24088BE94769FD16650
G = (GX, GY)
SIZE = 66


def is_on_curve(pt):
    if pt is None:
        return True
    x, y = pt
    return 0 <= x < P and 0 <= y < P and (y * y - (x * x * x - 3 * x + B)) % P == 0


def jac_dbl(pt):
    if pt is None:
        return None
    X1, Y1, Z1 = pt
    if Y1 == 0 or Z1 == 0:
        return None
    # a = -3 shortcut for NIST P-521
    Z1_2 = (Z1 * Z1) % P
    M = (3 * (X1 - Z1_2) * (X1 + Z1_2)) % P
    Y1_2 = (Y1 * Y1) % P
    S = (4 * X1 * Y1_2) % P
    X3 = (M * M - 2 * S) % P
    Y3 = (M * (S - X3) - 8 * Y1_2 * Y1_2) % P
    Z3 = (2 * Y1 * Z1) % P
    return (X3, Y3, Z3)


def jac_add(p1, p2):
    if p1 is None:
        return p2
    if p2 is None:
        return p1
    X1, Y1, Z1 = p1
    X2, Y2, Z2 = p2
    Z1_2 = (Z1 * Z1) % P
    Z2_2 = (Z2 * Z2) % P
    U1 = (X1 * Z2_2) % P
    U2 = (X2 * Z1_2) % P
    S1 = (Y1 * Z2_2 * Z2) % P
    S2 = (Y2 * Z1_2 * Z1) % P
    if U1 == U2:
        if S1 == S2:
            return jac_dbl(p1)
        return None
    H = (U2 - U1) % P
    R = (S2 - S1) % P
    H2 = (H * H) % P
    H3 = (H2 * H) % P
    U1H2 = (U1 * H2) % P
    X3 = (R * R - H3 - 2 * U1H2) % P
    Y3 = (R * (U1H2 - X3) - S1 * H3) % P
    Z3 = (H * Z1 * Z2) % P
    return (X3, Y3, Z3)


def to_aff(pt):
    if pt is None:
        return None
    X, Y, Z = pt
    if Z == 0:
        return None
    Zi = pow(Z, P - 2, P)
    Zi2 = (Zi * Zi) % P
    Zi3 = (Zi2 * Zi) % P
    return ((X * Zi2) % P, (Y * Zi3) % P)


def pt_add(p1, p2):
    j1 = None if p1 is None else (p1[0], p1[1], 1)
    j2 = None if p2 is None else (p2[0], p2[1], 1)
    return to_aff(jac_add(j1, j2))


def pt_neg(p):
    if p is None:
        return None
    return (p[0], (-p[1]) % P)


def pt_mul(p, k):
    k %= N
    if p is None or k == 0:
        return None
    res = None
    addend = (p[0], p[1], 1)
    while k:
        if k & 1:
            res = jac_add(res, addend)
        addend = jac_dbl(addend)
        k >>= 1
    return to_aff(res)


def enc_pt(pt):
    x, y = pt
    b = bytearray(x.to_bytes(SIZE, "big"))
    if y & 1:
        b[0] |= 0x80
    return bytes(b)


def dec_pt(b, check_reserved=True):
    if len(b) != SIZE:
        return None
    if check_reserved and (b[0] & 0x7E) != 0:
        return None
    parity = b[0] >> 7
    x = int.from_bytes(bytes([b[0] & 1]) + b[1:], "big")
    if x >= P:
        return None
    c = (x * x * x - 3 * x + B) % P
    y = pow(c, 1 << 519, P)
    if (y * y) % P != c:
        return None
    if (y & 1) != parity:
        y = P - y
    if (y & 1) != parity:
        return None
    return (x, y)


def frame(d):
    return len(d).to_bytes(8, "big") + d


def challenge(r_bytes, pk_bytes, msg):
    t = (
        frame(b"libp521/v4")
        + frame(b"SHAKE256")
        + frame(b"schnorr/challenge")
        + SIZE.to_bytes(8, "big")
        + frame(r_bytes)
        + frame(pk_bytes)
        + frame(msg)
    )
    return int.from_bytes(hashlib.shake_256(t).digest(SIZE), "big") % N


def verify_mode(msg, pk_bytes, sig_bytes, mode):
    if len(pk_bytes) != SIZE or len(sig_bytes) != 2 * SIZE:
        return False
    r_bytes = sig_bytes[:SIZE]
    s = int.from_bytes(sig_bytes[SIZE:], "big")
    if s >= N:
        return False

    if mode == "spec":
        P_pt = dec_pt(pk_bytes, True)
        R_pt = dec_pt(r_bytes, True)
        if P_pt is None or R_pt is None:
            return False
        e = challenge(r_bytes, pk_bytes, msg)
        return pt_mul(G, s) == pt_add(R_pt, pt_mul(P_pt, e))

    if mode == "no_reserved_raw_hash":
        P_pt = dec_pt(pk_bytes, False)
        R_pt = dec_pt(r_bytes, False)
        if P_pt is None or R_pt is None:
            return False
        e = challenge(r_bytes, pk_bytes, msg)
        return pt_mul(G, s) == pt_add(R_pt, pt_mul(P_pt, e))

    if mode == "no_reserved_L108_raw_hash":
        P_pt = dec_pt(pk_bytes, False)
        if P_pt is None:
            return False
        e = challenge(r_bytes, pk_bytes, msg)
        Rp = pt_add(pt_mul(G, s), pt_neg(pt_mul(P_pt, e)))
        return Rp is not None and enc_pt(Rp) == r_bytes

    if mode == "no_reserved_R_only_c_style":
        P_pt = dec_pt(pk_bytes, True)
        R_pt = dec_pt(r_bytes, False)
        if P_pt is None or R_pt is None:
            return False
        e = challenge(r_bytes, enc_pt(P_pt), msg)
        return pt_mul(G, s) == pt_add(R_pt, pt_mul(P_pt, e))

    if mode == "no_reserved_both_c_style":
        P_pt = dec_pt(pk_bytes, False)
        R_pt = dec_pt(r_bytes, False)
        if P_pt is None or R_pt is None:
            return False
        e = challenge(r_bytes, enc_pt(P_pt), msg)
        return pt_mul(G, s) == pt_add(R_pt, pt_mul(P_pt, e))

    if mode == "no_reserved_reserialize_both":
        P_pt = dec_pt(pk_bytes, False)
        R_pt = dec_pt(r_bytes, False)
        if P_pt is None or R_pt is None:
            return False
        e = challenge(enc_pt(R_pt), enc_pt(P_pt), msg)
        return pt_mul(G, s) == pt_add(R_pt, pt_mul(P_pt, e))

    raise ValueError(mode)


def main():
    assert is_on_curve(G)
    assert pt_mul(G, N) is None
    assert P % 4 == 3 and (P + 1) // 4 == (1 << 519)
    assert pt_mul(G, 3) == pt_add(pt_add(G, G), G)

    csv_path = sys.argv[1]
    json_path = sys.argv[2] if len(sys.argv) > 2 else None

    with open(csv_path, newline="") as f:
        rows = list(csv.DictReader(f))

    modes = [
        "spec",
        "no_reserved_raw_hash",
        "no_reserved_L108_raw_hash",
        "no_reserved_R_only_c_style",
        "no_reserved_both_c_style",
        "no_reserved_reserialize_both",
    ]

    print(f"=== CSV vectors ({len(rows)} rows) ===")
    for m in modes:
        mismatches = []
        for row in rows:
            pk = bytes.fromhex(row["public key"])
            msg = bytes.fromhex(row["message"])
            sig = bytes.fromhex(row["signature"])
            want = row["verification result"].upper() == "TRUE"
            got = verify_mode(msg, pk, sig, m)
            if got != want:
                mismatches.append((int(row["index"]), row["comment"], want, got))
        print(f"  {m:30s}: {len(rows)-len(mismatches)}/{len(rows)} match; mismatches={mismatches}")

    # Trace rows 6 and 11 specifically under no_reserved_raw_hash
    r1 = rows[1]
    r6 = rows[6]
    r11 = rows[11]
    pk1, msg1, sig1 = bytes.fromhex(r1["public key"]), bytes.fromhex(r1["message"]), bytes.fromhex(r1["signature"])
    pk6, sig6 = bytes.fromhex(r6["public key"]), bytes.fromhex(r6["signature"])
    pk11, sig11 = bytes.fromhex(r11["public key"]), bytes.fromhex(r11["signature"])
    assert dec_pt(pk6, False) == dec_pt(pk1, True)
    assert sig6 == sig1
    assert dec_pt(sig11[:SIZE], False) == dec_pt(sig1[:SIZE], True)
    assert sig11[SIZE:] == sig1[SIZE:]
    e1 = challenge(sig1[:SIZE], pk1, msg1)
    e6 = challenge(sig6[:SIZE], pk6, msg1)
    e11 = challenge(sig11[:SIZE], pk11, msg1)
    print("\n=== Row 6 & Row 11 root cause (no_reserved_raw_hash) ===")
    print(f"  Row 6 : dec_pt(pk6, check_reserved=False) == P1: True; sig6 == sig1: True; e6 != e1: {e6 != e1}")
    print(f"  Row 11: dec_pt(r11, check_reserved=False) == R1: True; s11 == s1 : True; e11 != e1: {e11 != e1}")

    if json_path:
        with open(json_path) as f:
            jrows = json.load(f)
        print(f"\n=== Node JSON vectors ({len(jrows)} rows) ===")
        for m in modes:
            mismatches = []
            for idx, row in enumerate(jrows):
                pk = bytes.fromhex(row["pubkey"])
                msg = bytes.fromhex(row["msg"])
                sig = bytes.fromhex(row["sig"])
                want = bool(row["valid"])
                got = verify_mode(msg, pk, sig, m)
                if got != want:
                    mismatches.append((idx, row["comment"], want, got))
            print(f"  {m:30s}: {len(jrows)-len(mismatches)}/{len(jrows)} match; mismatches={mismatches}")

    # Exhaustive sweep of all 63 non-zero reserved-bit patterns (0x02..0x7E)
    d = 3
    P_pt = pt_mul(G, d)
    pk_canon = enc_pt(P_pt)
    k = 7
    R_pt = pt_mul(G, k)
    r_canon = enc_pt(R_pt)
    msg = b"\x00" * 32

    pk_counts = {m: 0 for m in modes}
    r_counts = {m: 0 for m in modes}
    cand_pk_02 = None
    cand_r_40 = None

    for mask in range(1, 64):
        bits = mask << 1  # 0x02 .. 0x7E
        pk_bad = bytes([pk_canon[0] | bits]) + pk_canon[1:]
        e_pk = challenge(r_canon, pk_bad, msg)
        s_pk = (k + e_pk * d) % N
        sig_pk = r_canon + s_pk.to_bytes(SIZE, "big")
        for m in modes:
            if verify_mode(msg, pk_bad, sig_pk, m):
                pk_counts[m] += 1
        if bits == 0x02:
            cand_pk_02 = (pk_bad, msg, sig_pk)

        r_bad = bytes([r_canon[0] | bits]) + r_canon[1:]
        e_r = challenge(r_bad, pk_canon, msg)
        s_r = (k + e_r * d) % N
        sig_r = r_bad + s_r.to_bytes(SIZE, "big")
        for m in modes:
            if verify_mode(msg, pk_canon, sig_r, m):
                r_counts[m] += 1
        if bits == 0x40:
            cand_r_40 = (pk_canon, msg, sig_r)

    print("\n=== Freshly signed non-canonical encodings across all 63 patterns (0x02..0x7E) ===")
    for m in modes:
        print(f"  {m:30s}: non-canon pk={pk_counts[m]:2d}/63, non-canon r={r_counts[m]:2d}/63")

    # Passive malleation without secret key d (mutating row 0's byte 0 only)
    row0 = rows[0]
    pk0 = bytes.fromhex(row0["public key"])
    msg0 = bytes.fromhex(row0["message"])
    sig0 = bytes.fromhex(row0["signature"])
    passive_r = {m: 0 for m in modes}
    passive_pk = {m: 0 for m in modes}
    for mask in range(1, 64):
        bits = mask << 1
        sig_m = bytes([sig0[0] | bits]) + sig0[1:]
        pk_m = bytes([pk0[0] | bits]) + pk0[1:]
        for m in modes:
            if verify_mode(msg0, pk0, sig_m, m):
                passive_r[m] += 1
            if verify_mode(msg0, pk_m, sig0, m):
                passive_pk[m] += 1

    print("\n=== Passive malleation without d (row 0, keeping s unchanged, 63 patterns) ===")
    for m in modes:
        print(f"  {m:30s}: mutated r[0]={passive_r[m]:2d}/63, mutated pk[0]={passive_pk[m]:2d}/63")

    print("\n=== Concrete freshly signed discriminating negative vectors (expected FALSE) ===")
    print("Vector A (non-canonical pk[0] | 0x02, freshly signed with d=3, k=7, msg=0x00*32):")
    print(f"  pk : {cand_pk_02[0].hex().upper()}")
    print(f"  msg: {cand_pk_02[1].hex().upper()}")
    print(f"  sig: {cand_pk_02[2].hex().upper()}")
    print("  verdicts:", {m: verify_mode(cand_pk_02[1], cand_pk_02[0], cand_pk_02[2], m) for m in modes})

    print("Vector B (non-canonical r[0] | 0x40, freshly signed with d=3, k=7, msg=0x00*32):")
    print(f"  pk : {cand_r_40[0].hex().upper()}")
    print(f"  msg: {cand_r_40[1].hex().upper()}")
    print(f"  sig: {cand_r_40[2].hex().upper()}")
    print("  verdicts:", {m: verify_mode(cand_r_40[1], cand_r_40[0], cand_r_40[2], m) for m in modes})


if __name__ == "__main__":
    main()
