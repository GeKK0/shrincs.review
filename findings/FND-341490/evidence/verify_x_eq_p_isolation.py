#!/usr/bin/env python3
"""Clean-room verification for FND-341490 (P-521 packed66 x = p reduction isolation).

Uses only the Python standard library.
- Always runs:
  1. Algebraic check that x = p = 2^521 - 1 reduces mod p to x = 0, lifting to
     P0_even = decode_point(0x00^66) and P0_odd = decode_point(0x80 || 0x00^65).
  2. Toy Mersenne-prime curve check (p = 2^13 - 1, prime order n = 8111) showing
     that separating signatures for both pk = x = p (under raw-pk and re-encoded-pk
     challenge hashing) and R = x = p exist once log_G(P0) is known.
- Optional CLI arguments (paths to pinned upstream vector files):
  --assets <path/to/pq_script_assets.json>
  --vectors <path/to/p521_schnorr_vectors.json>
  --csv <path/to/bip-p521-schnorr/test-vectors.csv>
  --bip-c2 <path/to/bip-tapscript-c2/test-vectors.json>
"""

import argparse
import csv
import hashlib
import json
import struct
import sys

P = (1 << 521) - 1
B = 0x0051953EB9618E1C9A1F929A21A0B68540EEA2DA725B99B315F3B8B489918EF109E156193951EC7E937B1652C0BD3BB1BF073573DF883D2C34F1EF451FD46B503F00
N = 0x01FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFA51868783BF2F966B7FCC0148F709A5D03BB5C9B8899C47AEBB6FB71E91386409
GX = 0x00C6858E06B70404E9CD9E3ECB662395B4429C648139053FB521F828AF606B4D3DBAA14B5E77EFE75928FE1DC127A2FFA8DE3348B3C1856A429BF97E7E31C2E5BD66
GY = 0x011839296A789A3BC0045C8A5FB42C7D1BD998F54449579B446817AFBD17273E662C97EE72995EF42640C550B9013FAD0761353C7086A272C24088BE94769FD16650
G = (GX, GY)
SIZE = 66


def jac_dbl(q):
    if q is None:
        return None
    x1, y1, z1 = q
    if y1 == 0:
        return None
    delta = (z1 * z1) % P
    gamma = (y1 * y1) % P
    beta = (x1 * gamma) % P
    alpha = (3 * (x1 - delta) * (x1 + delta)) % P
    x3 = (alpha * alpha - 8 * beta) % P
    z3 = ((y1 + z1) ** 2 - gamma - delta) % P
    y3 = (alpha * (4 * beta - x3) - 8 * gamma * gamma) % P
    return (x3, y3, z3)


def jac_add(q1, q2):
    if q1 is None:
        return q2
    if q2 is None:
        return q1
    x1, y1, z1 = q1
    x2, y2, z2 = q2
    z1z1 = (z1 * z1) % P
    z2z2 = (z2 * z2) % P
    u1 = (x1 * z2z2) % P
    u2 = (x2 * z1z1) % P
    s1 = (y1 * z2 * z2z2) % P
    s2 = (y2 * z1 * z1z1) % P
    if u1 == u2:
        if s1 != s2:
            return None
        return jac_dbl(q1)
    h = (u2 - u1) % P
    i = ((2 * h) ** 2) % P
    j = (h * i) % P
    r = (2 * (s2 - s1)) % P
    v = (u1 * i) % P
    x3 = (r * r - j - 2 * v) % P
    y3 = (r * (v - x3) - 2 * s1 * j) % P
    z3 = (((z1 + z2) ** 2 - z1z1 - z2z2) * h) % P
    return (x3, y3, z3)


def to_affine(q):
    if q is None:
        return None
    x, y, z = q
    if z == 0:
        return None
    zinv = pow(z, P - 2, P)
    z2 = (zinv * zinv) % P
    z3 = (z2 * zinv) % P
    return ((x * z2) % P, (y * z3) % P)


def pt_mul(pt, k):
    if pt is None or k % N == 0:
        return None
    k %= N
    q = (pt[0], pt[1], 1)
    r = None
    for i in reversed(range(k.bit_length())):
        r = jac_dbl(r)
        if (k >> i) & 1:
            r = jac_add(r, q)
    return to_affine(r)


def pt_add(p1, p2):
    if p1 is None:
        return p2
    if p2 is None:
        return p1
    return to_affine(jac_add((p1[0], p1[1], 1), (p2[0], p2[1], 1)))


def encode_point(pt):
    x, y = pt
    b = bytearray(x.to_bytes(SIZE, "big"))
    if y & 1:
        b[0] |= 0x80
    return bytes(b)


def decode_point(b, reduce_x=False):
    if len(b) != SIZE or (b[0] & 0x7E):
        return None
    parity = b[0] >> 7
    x = int.from_bytes(bytes([b[0] & 1]) + b[1:], "big")
    if x >= P:
        if not reduce_x:
            return None
        x %= P
    c = (pow(x, 3, P) - 3 * x + B) % P
    y = pow(c, 1 << 519, P)
    if (y * y) % P != c:
        return None
    if (y & 1) != parity:
        y = P - y
    if (y & 1) != parity:
        return None
    return (x, y)


def frame(data):
    return len(data).to_bytes(8, "big") + data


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


def verify_schnorr(msg, pubkey, sig, reduce_x=False, reencode_pk=False):
    if len(pubkey) != SIZE or len(sig) != 2 * SIZE:
        return False
    pk = decode_point(pubkey, reduce_x=reduce_x)
    r = decode_point(sig[:SIZE], reduce_x=reduce_x)
    s = int.from_bytes(sig[SIZE:], "big")
    if pk is None or r is None or s >= N:
        return False
    pk_for_hash = encode_point(pk) if reencode_pk else pubkey
    e = challenge(sig[:SIZE], pk_for_hash, msg)
    return pt_mul(G, s) == pt_add(r, pt_mul(pk, e))


def check_p521_algebra():
    pk_p_even = bytes([0x01]) + bytes([0xFF] * 65)
    pk_p_odd = bytes([0x81]) + bytes([0xFF] * 65)
    pk_0_even = bytes(SIZE)
    pk_0_odd = bytes([0x80]) + bytes(65)

    assert int.from_bytes(pk_p_even, "big") == P
    assert pow(B, (P - 1) // 2, P) == 1
    assert decode_point(pk_p_even, reduce_x=False) is None
    assert decode_point(pk_p_odd, reduce_x=False) is None

    p0_even = decode_point(pk_0_even, reduce_x=False)
    p0_odd = decode_point(pk_0_odd, reduce_x=False)
    assert p0_even is not None and p0_odd is not None
    assert p0_even[0] == 0 and (p0_even[1] & 1) == 0
    assert p0_odd[0] == 0 and (p0_odd[1] & 1) == 1 and p0_odd[1] == P - p0_even[1]

    assert decode_point(pk_p_even, reduce_x=True) == p0_even
    assert decode_point(pk_p_odd, reduce_x=True) == p0_odd
    assert encode_point(p0_even) == pk_0_even
    assert encode_point(p0_odd) == pk_0_odd
    print(f"PASS p521_algebra: 0x01ff..ff -> P0_even == decode(0x00^66), y_even={hex(p0_even[1])}")


def check_toy_mersenne_curve():
    p_toy = (1 << 13) - 1  # 8191
    b_toy = 5105           # quadratic residue mod 8191; curve order n = 8111 (prime)
    n_toy = 8111
    assert pow(b_toy, (p_toy - 1) // 2, p_toy) == 1

    def t_add(p1, p2):
        if p1 is None:
            return p2
        if p2 is None:
            return p1
        (x1, y1), (x2, y2) = p1, p2
        if x1 == x2:
            if (y1 + y2) % p_toy == 0:
                return None
            lam = (3 * x1 * x1 - 3) * pow(2 * y1, p_toy - 2, p_toy) % p_toy
        else:
            lam = (y2 - y1) * pow(x2 - x1, p_toy - 2, p_toy) % p_toy
        x3 = (lam * lam - x1 - x2) % p_toy
        return (x3, (lam * (x1 - x3) - y1) % p_toy)

    def t_mul(pt, k):
        r = None
        for i in reversed(range(k.bit_length())):
            r = t_add(r, r)
            if (k >> i) & 1:
                r = t_add(r, pt)
        return r

    y0 = pow(b_toy, (p_toy + 1) // 4, p_toy)
    if y0 & 1:
        y0 = p_toy - y0
    p0 = (0, y0)
    assert t_mul(p0, n_toy) is None
    g_toy = t_mul(p0, 17)
    d0 = pow(17, -1, n_toy)
    assert t_mul(g_toy, d0) == p0

    def t_enc(pt):
        return ((pt[1] & 1) << 15) | pt[0]

    def t_dec(val, reduce_x=False):
        if val & 0x6000:
            return None
        par = val >> 15
        x = val & 0x1FFF
        if x >= p_toy:
            if not reduce_x:
                return None
            x %= p_toy
        c = (pow(x, 3, p_toy) - 3 * x + b_toy) % p_toy
        y = pow(c, (p_toy + 1) // 4, p_toy)
        if (y * y) % p_toy != c:
            return None
        if (y & 1) != par:
            y = p_toy - y
        return (x, y)

    def t_chal(r_enc, pk_enc, msg):
        h = hashlib.sha256(r_enc.to_bytes(2, "big") + pk_enc.to_bytes(2, "big") + msg).digest()
        return int.from_bytes(h, "big") % n_toy

    def t_verify(msg, pk_enc, r_enc, s, reduce_x=False, reencode_pk=False):
        p_pt = t_dec(pk_enc, reduce_x)
        r_pt = t_dec(r_enc, reduce_x)
        if p_pt is None or r_pt is None or s >= n_toy:
            return False
        e = t_chal(r_enc, t_enc(p_pt) if reencode_pk else pk_enc, msg)
        return t_mul(g_toy, s) == t_add(r_pt, t_mul(p_pt, e))

    pk_p = p_toy  # parity 0, x = p_toy
    pk_0 = 0      # parity 0, x = 0
    k = 1234
    r_enc = t_enc(t_mul(g_toy, k))
    msg = b"split-test"

    # Separating signature for pk = x = p under raw-pk challenge
    s_raw = (k + t_chal(r_enc, pk_p, msg) * d0) % n_toy
    assert not t_verify(msg, pk_p, r_enc, s_raw, False, False)
    assert t_verify(msg, pk_p, r_enc, s_raw, True, False)

    # Separating signature for pk = x = p under re-encoded-pk challenge (libsecp521r1 style)
    s_enc = (k + t_chal(r_enc, pk_0, msg) * d0) % n_toy
    assert not t_verify(msg, pk_p, r_enc, s_enc, False, True)
    assert t_verify(msg, pk_p, r_enc, s_enc, True, True)
    assert t_verify(msg, pk_0, r_enc, s_enc, False, True)

    # Separating signature for R = x = p under a normal key P = 5*G (using k = d0)
    d_norm = 5
    pk_norm = t_enc(t_mul(g_toy, d_norm))
    s_r = (d0 + t_chal(pk_p, pk_norm, msg) * d_norm) % n_toy
    assert not t_verify(msg, pk_norm, pk_p, s_r, False, False)
    assert t_verify(msg, pk_norm, pk_p, s_r, True, False)
    assert t_verify(msg, pk_norm, pk_p, s_r, True, True)
    print("PASS toy_mersenne_curve: p=2^13-1, n=8111 separating signatures verified for pk=x=p and R=x=p")


def tagged_hash(tag, data):
    h = hashlib.sha256(tag.encode()).digest()
    return hashlib.sha256(h + h + data).digest()


def read_varint(b, i):
    v = b[i]
    i += 1
    if v < 0xFD:
        return v, i
    if v == 0xFD:
        return int.from_bytes(b[i:i + 2], "little"), i + 2
    if v == 0xFE:
        return int.from_bytes(b[i:i + 4], "little"), i + 4
    return int.from_bytes(b[i:i + 8], "little"), i + 8


def ser_compact(n):
    if n < 0xFD:
        return bytes([n])
    if n <= 0xFFFF:
        return b"\xfd" + n.to_bytes(2, "little")
    if n <= 0xFFFFFFFF:
        return b"\xfe" + n.to_bytes(4, "little")
    return b"\xff" + n.to_bytes(8, "little")


def parse_pushes(script):
    pushes = []
    i, n = 0, len(script)
    while i < n:
        op = script[i]
        i += 1
        if op <= 0x4B:
            ln = op
        elif op in (0x4C, 0x4D, 0x4E):
            w = {0x4C: 1, 0x4D: 2, 0x4E: 4}[op]
            if i + w > n:
                break
            ln = int.from_bytes(script[i:i + w], "little")
            i += w
        else:
            continue
        if i + ln > n:
            break
        pushes.append(script[i:i + ln])
        i += ln
    return pushes


def tapscript_sighash(entry, key_version=0x04):
    raw = bytes.fromhex(entry["tx"])
    i = 0
    n_version = struct.unpack_from("<i", raw, i)[0]
    i += 4
    vin_n, i = read_varint(raw, i)
    vins = []
    for _ in range(vin_n):
        prevout = raw[i:i + 36]
        i += 36
        slen, i = read_varint(raw, i)
        i += slen
        nseq = raw[i:i + 4]
        i += 4
        vins.append((prevout, nseq))
    vout_n, i = read_varint(raw, i)
    vouts = []
    for _ in range(vout_n):
        start = i
        i += 8
        slen, i = read_varint(raw, i)
        i += slen
        vouts.append(raw[start:i])
    n_locktime = struct.unpack_from("<I", raw, i)[0]
    assert i + 4 == len(raw)

    prevouts = [bytes.fromhex(p) for p in entry["prevouts"]]
    idx = entry["index"]
    spend = entry.get("success") or entry["failure"]
    wit = [bytes.fromhex(x) for x in spend["witness"]]
    leaf_script = wit[-2]
    leaf_ver = wit[-1][0] & 0xFE

    sigmsg = bytearray()
    sigmsg.append(0x00)
    sigmsg.append(0x00)
    sigmsg += struct.pack("<iI", n_version, n_locktime)
    sigmsg += hashlib.sha256(b"".join(v[0] for v in vins)).digest()
    sigmsg += hashlib.sha256(b"".join(p[:8] for p in prevouts)).digest()
    sigmsg += hashlib.sha256(b"".join(p[8:] for p in prevouts)).digest()
    sigmsg += hashlib.sha256(b"".join(v[1] for v in vins)).digest()
    sigmsg += hashlib.sha256(b"".join(vouts)).digest()
    sigmsg.append(0x02)
    sigmsg += struct.pack("<I", idx)
    sigmsg += tagged_hash("TapLeaf", bytes([leaf_ver]) + ser_compact(len(leaf_script)) + leaf_script)
    sigmsg.append(key_version)
    sigmsg += struct.pack("<I", 0xFFFFFFFF)
    return tagged_hash("TapSighash", bytes(sigmsg))


def check_script_corpus(path, label, check_147_151=False):
    data = json.load(open(path))
    pk_x_eq_p = []
    sig_r_x_eq_p = []
    sig_items = 0
    for idx, e in enumerate(data):
        spend = e.get("success") or e["failure"]
        w = [bytes.fromhex(x) for x in spend["witness"]]
        if len(w) >= 2 and w[-1] and w[-1][0] == 0x50:
            w = w[:-1]
        if len(w) >= 2:
            for p in parse_pushes(w[-2]):
                if len(p) == SIZE and (p[0] & 0x7E) == 0:
                    x = ((p[0] & 1) << 520) | int.from_bytes(p[1:], "big")
                    if x >= P:
                        pk_x_eq_p.append((idx, hex(p[0]), e.get("comment", ""), len(w[0]) if len(w) >= 3 else None))
            for item in w[:-2]:
                if len(item) in (2 * SIZE, 2 * SIZE + 1):
                    sig_items += 1
                    r = item[:SIZE]
                    if (r[0] & 0x7E) == 0:
                        x = ((r[0] & 1) << 520) | int.from_bytes(r[1:], "big")
                        if x >= P:
                            sig_r_x_eq_p.append((idx, hex(r[0]), e.get("comment", "")))
    print(f"PASS {label}: {len(data)} entries, {sig_items} 132/133B sigs, pk(x>=p)={pk_x_eq_p}, R(x>=p)={sig_r_x_eq_p}")
    assert len(sig_r_x_eq_p) == 0

    if check_147_151:
        assert [row[0] for row in pk_x_eq_p] == [146, 147]
        pk0 = encode_point(pt_mul(G, 4001))
        for idx in (147, 151):
            e = data[idx]
            wit = [bytes.fromhex(x) for x in e["failure"]["witness"]]
            sig, leaf_script = wit[0], wit[1]
            leaf_pk = leaf_script[1:1 + SIZE]
            sh = tapscript_sighash(e, key_version=0x04)
            assert verify_schnorr(sh, pk0, sig, False, False) is True
            assert verify_schnorr(sh, leaf_pk, sig, False, False) is False
            assert verify_schnorr(sh, leaf_pk, sig, True, False) is False
            assert verify_schnorr(sh, leaf_pk, sig, True, True) is False
            print(f"  PASS entry {idx}: sighash={sh.hex()}, verifies under pk0(sk=4001), fails strict & both reducing modes")


def check_json_vectors(path):
    vecs = json.load(open(path))
    diffs = 0
    for i, v in enumerate(vecs):
        pk, msg, sig, exp = bytes.fromhex(v["pubkey"]), bytes.fromhex(v["msg"]), bytes.fromhex(v["sig"]), v["valid"]
        r0 = verify_schnorr(msg, pk, sig, False, False)
        r1 = verify_schnorr(msg, pk, sig, True, False)
        r2 = verify_schnorr(msg, pk, sig, True, True)
        assert r0 == exp, f"row {i} strict mismatch"
        if not (r0 == r1 == r2):
            diffs += 1
    assert diffs == 0
    print(f"PASS p521_schnorr_vectors.json: {len(vecs)} rows, 0 diffs across strict/reduce+raw/reduce+reencode")


def check_csv_vectors(path):
    with open(path) as f:
        rows = list(csv.DictReader(f))
    diffs = 0
    for r in rows:
        pk = bytes.fromhex(r["public key"])
        msg = bytes.fromhex(r["message"])
        sig = bytes.fromhex(r["signature"])
        exp = r["verification result"] == "TRUE"
        r0 = verify_schnorr(msg, pk, sig, False, False)
        r1 = verify_schnorr(msg, pk, sig, True, False)
        r2 = verify_schnorr(msg, pk, sig, True, True)
        assert r0 == exp, f"csv row {r['index']} strict mismatch"
        if not (r0 == r1 == r2):
            diffs += 1
    assert diffs == 0
    print(f"PASS test-vectors.csv: {len(rows)} rows, 0 diffs across strict/reduce+raw/reduce+reencode")


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--assets", help="path to src/test/data/pq_script_assets.json")
    ap.add_argument("--vectors", help="path to src/test/data/p521_schnorr_vectors.json")
    ap.add_argument("--csv", help="path to bip-p521-schnorr/test-vectors.csv")
    ap.add_argument("--bip-c2", dest="bip_c2", help="path to bip-tapscript-c2/test-vectors.json")
    args = ap.parse_args()

    check_p521_algebra()
    check_toy_mersenne_curve()
    if args.assets:
        check_script_corpus(args.assets, "pq_script_assets.json", check_147_151=True)
    if args.vectors:
        check_json_vectors(args.vectors)
    if args.csv:
        check_csv_vectors(args.csv)
    if args.bip_c2:
        check_script_corpus(args.bip_c2, "bip-tapscript-c2/test-vectors.json", check_147_151=False)


if __name__ == "__main__":
    main()
