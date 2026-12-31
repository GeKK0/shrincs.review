#!/usr/bin/env python3
"""Clean-room verification of the bit-520 signature scalar s coverage gap.

Usage:
    python3 -I -B verify_bit520_gap.py <p521_schnorr_vectors.json> <test-vectors.csv> [pq_script_assets.json]

Implements P-521 packed66 Schnorr verification and signing from bip-p521-schnorr.md
using only the Python standard library, plus a 9x64-bit arithmetic model of
p521_scalar_set_b66 / p521_scalar_set_b66_wide (scalar_impl.h L176-224).
"""
import csv
import hashlib
import json
import sys

# NIST P-521 / secp521r1 domain parameters (SEC 2 section 2.6.1 / FIPS 186-5)
P = (1 << 521) - 1
B = 0x0051953EB9618E1C9A1F929A21A0B68540EEA2DA725B99B315F3B8B489918EF109E156193951EC7E937B1652C0BD3BB1BF073573DF883D2C34F1EF451FD46B503F00
N = 0x01FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFA51868783BF2F966B7FCC0148F709A5D03BB5C9B8899C47AEBB6FB71E91386409
GX = 0x00C6858E06B70404E9CD9E3ECB662395B4429C648139053FB521F828AF606B4D3DBAA14B5E77EFE75928FE1DC127A2FFA8DE3348B3C1856A429BF97E7E31C2E5BD66
GY = 0x011839296A789A3BC0045C8A5FB42C7D1BD998F54449579B446817AFBD17273E662C97EE72995EF42640C550B9013FAD0761353C7086A272C24088BE94769FD16650
SIZE = 66
G = (GX, GY)

NC = (1 << 521) - N
SC_N = [(N >> (64 * i)) & ((1 << 64) - 1) for i in range(9)]
SC_NC = [(NC >> (64 * i)) & ((1 << 64) - 1) for i in range(5)]


def jac_double(pt):
    X1, Y1, Z1 = pt
    if Z1 == 0 or Y1 == 0:
        return (0, 1, 0)
    Z1Z1 = (Z1 * Z1) % P
    Y1Y1 = (Y1 * Y1) % P
    M = (3 * (X1 - Z1Z1) * (X1 + Z1Z1)) % P
    S = (4 * X1 * Y1Y1) % P
    X3 = (M * M - 2 * S) % P
    Y3 = (M * (S - X3) - 8 * Y1Y1 * Y1Y1) % P
    Z3 = (2 * Y1 * Z1) % P
    return (X3, Y3, Z3)


def jac_add(p1, p2):
    X1, Y1, Z1 = p1
    X2, Y2, Z2 = p2
    if Z1 == 0:
        return p2
    if Z2 == 0:
        return p1
    Z1Z1 = (Z1 * Z1) % P
    Z2Z2 = (Z2 * Z2) % P
    U1 = (X1 * Z2Z2) % P
    U2 = (X2 * Z1Z1) % P
    S1 = (Y1 * Z2 * Z2Z2) % P
    S2 = (Y2 * Z1 * Z1Z1) % P
    if U1 == U2:
        if S1 != S2:
            return (0, 1, 0)
        return jac_double(p1)
    H = (U2 - U1) % P
    R = (S2 - S1) % P
    HH = (H * H) % P
    HHH = (H * HH) % P
    V = (U1 * HH) % P
    X3 = (R * R - HHH - 2 * V) % P
    Y3 = (R * (V - X3) - S1 * HHH) % P
    Z3 = (H * Z1 * Z2) % P
    return (X3, Y3, Z3)


def jac_to_affine(pt):
    X, Y, Z = pt
    if Z == 0:
        return None
    zinv = pow(Z, P - 2, P)
    zinv2 = (zinv * zinv) % P
    return ((X * zinv2) % P, (Y * zinv2 * zinv) % P)


def point_mul(pt, k):
    if pt is None or k == 0:
        return None
    k %= N
    if k == 0:
        return None
    acc = (0, 1, 0)
    base = (pt[0], pt[1], 1)
    for i in range(k.bit_length() - 1, -1, -1):
        acc = jac_double(acc)
        if (k >> i) & 1:
            acc = jac_add(acc, base)
    return jac_to_affine(acc)


def point_add(p1, p2):
    if p1 is None:
        return p2
    if p2 is None:
        return p1
    return jac_to_affine(jac_add((p1[0], p1[1], 1), (p2[0], p2[1], 1)))


def encode_point(pt):
    x, y = pt
    b = bytearray(x.to_bytes(SIZE, "big"))
    if y & 1:
        b[0] |= 0x80
    return bytes(b)


def decode_point(b):
    if len(b) != SIZE or (b[0] & 0x7E):
        return None
    parity = b[0] >> 7
    x = int.from_bytes(bytes([b[0] & 1]) + b[1:], "big")
    if x >= P:
        return None
    rhs = (x * x * x - 3 * x + B) % P
    y = pow(rhs, 1 << 519, P)
    if (y * y) % P != rhs:
        return None
    if (y & 1) != parity:
        y = P - y
    if (y & 1) != parity:
        return None
    return (x, y)


def frame(data):
    return len(data).to_bytes(8, "big") + data


def expand(tag, size, *parts):
    t = frame(b"libp521/v4") + frame(b"SHAKE256") + frame(tag.encode()) + size.to_bytes(8, "big")
    for part in parts:
        t += frame(part)
    return hashlib.shake_256(t).digest(size)


def hash_to_scalar(tag, *parts):
    return int.from_bytes(expand(tag, SIZE, *parts), "big") % N


def sign_spec(msg, sk_bytes, aux_bytes):
    d = int.from_bytes(sk_bytes, "big")
    assert 1 <= d < N
    pk = encode_point(point_mul(G, d))
    mask = expand("schnorr/aux", SIZE, aux_bytes)
    masked = bytes(a ^ b for a, b in zip(sk_bytes, mask))
    k = hash_to_scalar("schnorr/nonce", masked, pk, msg)
    assert k != 0
    R_enc = encode_point(point_mul(G, k))
    e = hash_to_scalar("schnorr/challenge", R_enc, pk, msg)
    s = (k + e * d) % N
    return pk, R_enc + s.to_bytes(SIZE, "big")


def sc_gte_n(w):
    borrow = 0
    for i in range(9):
        borrow = 1 if (w[i] - SC_N[i] - borrow) < 0 else 0
    return 1 if borrow == 0 else 0


def model_set_b66(b, top_mask=0x1FF):
    w = [int.from_bytes(b[2 + 8 * (7 - i): 2 + 8 * (8 - i)], "big") for i in range(8)]
    w.append((b[0] << 8) | b[1])
    hi = w[8] >> 9
    ov = (1 if hi != 0 else 0) | sc_gte_n(w)
    w2 = list(w)
    w2[8] &= top_mask
    carry = 0
    for i in range(5):
        prod = hi * SC_NC[i]
        tot = w2[i] + (prod & ((1 << 64) - 1)) + carry
        w2[i] = tot & ((1 << 64) - 1)
        carry = (prod >> 64) + (tot >> 64)
    for i in range(5, 9):
        tot = w2[i] + carry
        w2[i] = tot & ((1 << 64) - 1)
        carry = tot >> 64
    assert carry == 0
    val = sum(w2[i] << (64 * i) for i in range(9))
    if sc_gte_n(w2):
        val -= N
    return val, ov


def verify_rule(msg, pubkey, sig, rule):
    if len(pubkey) != SIZE or len(sig) != 2 * SIZE:
        return False
    pk = decode_point(pubkey)
    R = decode_point(sig[:SIZE])
    if pk is None or R is None:
        return False
    s_bytes = sig[SIZE:]
    s_raw = int.from_bytes(s_bytes, "big")
    if rule == "spec":
        if s_raw >= N:
            return False
        s = s_raw
    elif rule == "c_model_real":
        s, ov = model_set_b66(s_bytes, top_mask=0x1FF)
        if ov:
            return False
    elif rule == "c_model_mask520":
        s, ov = model_set_b66(s_bytes, top_mask=0xFF)
        if ov:
            return False
    elif rule == "reject_bit520":
        if s_raw >= (1 << 520):
            return False
        s = s_raw
    elif rule == "mask520_after_range":
        if s_raw >= N:
            return False
        s = s_raw & ((1 << 520) - 1)
    elif rule == "mask520_before_range":
        s = s_raw & ((1 << 520) - 1)
        if s >= N:
            return False
    elif rule == "mask520_no_range":
        s = int.from_bytes(s_bytes[1:], "big")
    else:
        raise ValueError(rule)
    e = hash_to_scalar("schnorr/challenge", sig[:SIZE], pubkey, msg)
    return point_mul(G, s) == point_add(R, point_mul(pk, e))


def main():
    if len(sys.argv) < 3:
        sys.exit("Usage: verify_bit520_gap.py <p521_schnorr_vectors.json> <test-vectors.csv> [pq_script_assets.json]")

    assert (GY * GY - (GX * GX * GX - 3 * GX + B)) % P == 0
    assert point_mul(G, N) is None
    assert (P + 1) // 4 == (1 << 519)

    json_rows = json.load(open(sys.argv[1]))
    csv_rows = list(csv.DictReader(open(sys.argv[2])))

    print("=== 1. Census of p521_schnorr_vectors.json (19 rows) ===")
    for i, r in enumerate(json_rows):
        sig = bytes.fromhex(r["sig"])
        s_bytes = sig[SIZE:]
        s_int = int.from_bytes(s_bytes, "big")
        s0 = s_bytes[0]
        if r["valid"]:
            print(f"  valid row {i}: msg_len={len(bytes.fromhex(r['msg'])):3d} s[0]=0x{s0:02x} bit_len(s)={s_int.bit_length()} s/n={s_int/N:.6f} ({r['comment']})")
    s0_counts = {}
    for i, r in enumerate(json_rows):
        s0 = bytes.fromhex(r["sig"])[SIZE]
        s0_counts.setdefault(f"0x{s0:02x}", []).append((i, r["valid"]))
    print("  JSON s[0] distribution:", s0_counts)

    frac_all = (N - (1 << 520)) / N
    p_all5_clear = ((1 << 520) / N) ** 5
    print(f"  Fraction of [0, n-1] with bit 520 set: (n - 2^520)/n = {frac_all:.15f}")
    print(f"  P(5 independent uniform signatures all have bit 520 clear) = {p_all5_clear:.6f} (approx 1/32)")

    assert len(json_rows) == 19 and len(csv_rows) == 23
    for i in range(19):
        jr, cr = json_rows[i], csv_rows[i]
        assert jr["pubkey"].upper() == cr["public key"].upper()
        assert jr["msg"].upper() == cr["message"].upper()
        assert jr["sig"].upper() == cr["signature"].upper()
        assert jr["valid"] == (cr["verification result"].upper() == "TRUE")
    print("  Confirmed: JSON rows 0-18 are byte-identical to CSV rows 0-18.")

    sk3 = (3).to_bytes(SIZE, "big")
    msg0 = bytes(32)
    found_valid = None
    for aux_ctr in range(1, 50):
        aux = aux_ctr.to_bytes(32, "big")
        pk, sig = sign_spec(msg0, sk3, aux)
        if sig[SIZE] == 0x01:
            found_valid = (aux_ctr, aux, pk, msg0, sig)
            break
    assert found_valid is not None
    aux_ctr, aux_b, v_pk, v_msg, v_sig = found_valid
    v_s = int.from_bytes(v_sig[SIZE:], "big")
    assert verify_rule(v_msg, v_pk, v_sig, "spec") is True
    print("\n=== 2. Constructed valid 32-byte-msg signature with bit 520 set (s[0] == 0x01) ===")
    print(f"  sk = 3, aux = {aux_ctr} (32-byte BE), msg = 00*32")
    print(f"  pk  = {v_pk.hex()}")
    print(f"  sig = {v_sig.hex()}")
    print(f"  s[0]= 0x{v_sig[SIZE]:02x}, bit_len(s)={v_s.bit_length()}, 2^520 <= s < n: {(1<<520) <= v_s < N}")

    r0_pk = bytes.fromhex(json_rows[0]["pubkey"])
    r0_msg = bytes.fromhex(json_rows[0]["msg"])
    r0_sig = bytes.fromhex(json_rows[0]["sig"])
    r0_s = int.from_bytes(r0_sig[SIZE:], "big")
    mal_s = r0_s + (1 << 520)
    assert mal_s < N
    mal_sig = r0_sig[:SIZE] + mal_s.to_bytes(SIZE, "big")
    assert mal_sig[SIZE] == 0x01
    print("\n=== 3. Constructed invalid malleated alias from row 0: s_mal = s_row0 + 2^520 ===")
    print(f"  s_row0[0]=0x{r0_sig[SIZE]:02x} -> s_mal[0]=0x{mal_sig[SIZE]:02x}, s_mal < n: {mal_s < N}")

    fnd193189_sig = r0_sig[:SIZE] + bytes([r0_sig[SIZE] | 0x80]) + r0_sig[SIZE + 1:]

    rules = [
        "spec",
        "c_model_real",
        "c_model_mask520",
        "reject_bit520",
        "mask520_after_range",
        "mask520_before_range",
        "mask520_no_range",
    ]
    print("\n=== 4. Differential matrix across all rules ===")
    print(f"{'rule':<22} {'JSON(19)':<10} {'CSV(23)':<10} {'bip_flips(264)':<16} {'s0|0x80(inv)':<14} {'valid(0x01)':<13} {'mal(s+2^520)':<13}")
    for rule in rules:
        json_bad = [i for i, r in enumerate(json_rows)
                    if verify_rule(bytes.fromhex(r["msg"]), bytes.fromhex(r["pubkey"]), bytes.fromhex(r["sig"]), rule) != r["valid"]]
        csv_bad = [int(r["index"]) for r in csv_rows
                   if verify_rule(bytes.fromhex(r["message"]), bytes.fromhex(r["public key"]), bytes.fromhex(r["signature"]), rule) != (r["verification result"].upper() == "TRUE")]
        flip_accepted = []
        for row_idx in (0, 1):
            r = json_rows[row_idx]
            pk, msg, sig = bytes.fromhex(r["pubkey"]), bytes.fromhex(r["msg"]), bytes.fromhex(r["sig"])
            for pos in range(len(sig)):
                bad = bytearray(sig)
                bad[pos] ^= (1 << (pos % 8))
                if verify_rule(msg, pk, bytes(bad), rule):
                    flip_accepted.append((row_idx, pos))
        res_high = verify_rule(r0_msg, r0_pk, fnd193189_sig, rule)
        res_valid01 = verify_rule(v_msg, v_pk, v_sig, rule)
        res_mal = verify_rule(r0_msg, r0_pk, mal_sig, rule)
        print(f"{rule:<22} {f'{19-len(json_bad)}/19':<10} {f'{23-len(csv_bad)}/23':<10} {f'{len(flip_accepted)} accepted':<16} {str(res_high):<14} {str(res_valid01):<13} {str(res_mal):<13}")
        if flip_accepted:
            print(f"    -> flips accepted by {rule}: {flip_accepted}")

    if len(sys.argv) >= 4:
        assets = json.load(open(sys.argv[3]))
        succ = []
        for i, row in enumerate(assets):
            if "success" in row:
                for item in row["success"].get("witness", []):
                    b = bytes.fromhex(item)
                    if len(b) in (132, 133):
                        succ.append((i, len(b), b[SIZE], row.get("comment", "")))
        n_01 = sum(1 for _, _, s0, _ in succ if s0 == 0x01)
        print(f"\n=== 5. Cross-check: pq_script_assets.json ({len(assets)} rows) ===")
        print(f"  132/133-byte witness items in success rows: {len(succ)}, with s[0]==0x01: {n_01}")


if __name__ == "__main__":
    main()
