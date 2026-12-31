#!/usr/bin/env python3
"""LSE-358685 / TASK-157017: own throwaway check (protocol A7).

What a verifier can and cannot establish about a P2TR output's key path from the
address alone, using the pinned bip-tapscript-c2/test-vectors.json (blob 0a57e3e2)
as data. Independent secp256k1 / BIP340 / BIP341 arithmetic written from the BIP
texts; no upstream code is imported or executed.

Usage: python3 -I nums_audit.py <test-vectors.json> [p2mr_construction.json]
"""
import hashlib
import json
import sys
from collections import Counter

p = 2**256 - 2**32 - 977
n = 0xFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFEBAAEDCE6AF48A03BBFD25E8CD0364141
G = (0x79BE667EF9DCBBAC55A06295CE870B07029BFCDB2DCE28D959F2815B16F81798,
     0x483ADA7726A3C4655DA4FBFC0E1108A8FD17B448A68554199C47D08FFB10D4B8)


def add(P1, P2):
    if P1 is None:
        return P2
    if P2 is None:
        return P1
    if P1[0] == P2[0] and (P1[1] + P2[1]) % p == 0:
        return None
    if P1 == P2:
        lam = 3 * P1[0] * P1[0] * pow(2 * P1[1], p - 2, p) % p
    else:
        lam = (P2[1] - P1[1]) * pow(P2[0] - P1[0], p - 2, p) % p
    x3 = (lam * lam - P1[0] - P2[0]) % p
    return (x3, (lam * (P1[0] - x3) - P1[1]) % p)


def mul(Pt, k):
    R = None
    k %= n
    while k:
        if k & 1:
            R = add(R, Pt)
        Pt = add(Pt, Pt)
        k >>= 1
    return R


def neg(Pt):
    return None if Pt is None else (Pt[0], (-Pt[1]) % p)


def lift_x(x):
    if x >= p:
        return None
    c = (pow(x, 3, p) + 7) % p
    y = pow(c, (p + 1) // 4, p)
    if y * y % p != c:
        return None
    return (x, y if y % 2 == 0 else p - y)


def tagged(tag, msg):
    th = hashlib.sha256(tag.encode()).digest()
    return hashlib.sha256(th + th + msg).digest()


def b32(i):
    return i.to_bytes(32, "big")


def i32(b):
    return int.from_bytes(b, "big")


def compact(nb):
    if nb < 0xfd:
        return bytes([nb])
    if nb <= 0xffff:
        return b"\xfd" + nb.to_bytes(2, "little")
    return b"\xfe" + nb.to_bytes(4, "little")


def tapleaf(lv, script):
    return tagged("TapLeaf", bytes([lv]) + compact(len(script)) + script)


def merkle_root(leaf_hash, path):
    k = leaf_hash
    for i in range(0, len(path), 32):
        e = path[i:i + 32]
        k = tagged("TapBranch", k + e if k < e else e + k)
    return k


def taproot_output(P, k):
    """BIP341 taproot_tweak_pubkey: returns (t, Q) for x-only internal key P."""
    t = i32(tagged("TapTweak", b32(P[0]) + k))
    assert t < n
    return t, add(P, mul(G, t))


def bip340_sign(seckey, msg, aux=b"\x00" * 32):
    d0 = seckey % n
    Pp = mul(G, d0)
    d = d0 if Pp[1] % 2 == 0 else n - d0
    tt = i32(hashlib.sha256(b32(d)).digest()) ^ i32(tagged("BIP0340/aux", aux))
    k0 = i32(tagged("BIP0340/nonce", b32(tt) + b32(Pp[0]) + msg)) % n
    R = mul(G, k0)
    k = k0 if R[1] % 2 == 0 else n - k0
    e = i32(tagged("BIP0340/challenge", b32(R[0]) + b32(Pp[0]) + msg)) % n
    return b32(R[0]) + b32((k + e * d) % n)


def bip340_verify(pkx, msg, sig):
    Pp = lift_x(pkx)
    r, s = i32(sig[:32]), i32(sig[32:])
    if Pp is None or r >= p or s >= n:
        return False
    e = i32(tagged("BIP0340/challenge", sig[:32] + b32(pkx) + msg)) % n
    R = add(mul(G, s), neg(mul(Pp, e)))
    return R is not None and R[1] % 2 == 0 and R[0] == r


def read_compact(b, o):
    v = b[o]
    if v < 0xfd:
        return v, o + 1
    if v == 0xfd:
        return int.from_bytes(b[o + 1:o + 3], "little"), o + 3
    if v == 0xfe:
        return int.from_bytes(b[o + 1:o + 5], "little"), o + 5
    return int.from_bytes(b[o + 1:o + 9], "little"), o + 9


def spk_of(prevout_hex):
    b = bytes.fromhex(prevout_hex)
    ln, o = read_compact(b, 8)
    return b[o:o + ln]


def main(path):
    vec = json.load(open(path))
    print("vectors:", len(vec))

    # 1. BIP341 NUMS point H = lift_x(SHA256(uncompressed G)), recomputed.
    Gser = b"\x04" + b32(G[0]) + b32(G[1])
    H = lift_x(i32(hashlib.sha256(Gser).digest()))
    print("H.x =", b32(H[0]).hex())
    assert b32(H[0]).hex() == "50929b74c1a04954b78b4b6035e97a5e078a5a0f28ec96d547bfee9ace803ac0"

    # 2. Classify every spend and rebuild each P2TR output key from the witness.
    stats = Counter()
    internal_keys = Counter()
    demo = None
    fields = Counter(k for e in vec for k in e)
    for idx, e in enumerate(vec):
        spk = spk_of(e["prevouts"][e["index"]])
        if len(spk) != 34 or spk[1] != 0x20 or spk[0] not in (0x51, 0x52):
            stats["other_spk"] += 1
            continue
        ver = "v1" if spk[0] == 0x51 else "v2"
        prog = spk[2:]
        for kind in ("success", "failure"):
            if kind not in e:
                continue
            wit = [bytes.fromhex(x) for x in e[kind]["witness"]]
            if len(wit) >= 2 and wit[-1][:1] == b"\x50":
                wit = wit[:-1]
            if len(wit) == 1:
                stats[f"{ver}_{kind}_keypath_shape"] += 1
                continue
            if len(wit) == 0:
                stats[f"{ver}_{kind}_empty"] += 1
                continue
            c, s = wit[-1], wit[-2]
            lv = c[0] & 0xFE
            stats[f"{ver}_{kind}_scriptpath_lv{lv:02x}"] += 1
            if ver == "v1":
                if len(c) < 33 or (len(c) - 33) % 32:
                    stats["v1_bad_control_len"] += 1
                    continue
                P = lift_x(i32(c[1:33]))
                if P is None:
                    stats["v1_internal_key_not_on_curve"] += 1
                    continue
                k = merkle_root(tapleaf(lv, s), c[33:])
                t, Q = taproot_output(P, k)
                ok = (b32(Q[0]) == prog) and (Q[1] % 2 == (c[0] & 1))
                stats[f"v1_{kind}_Q_rebuilt_{ok}"] += 1
                internal_keys[c[1:33].hex()] += 1
                if ok and kind == "success" and lv == 0xC2 and demo is None:
                    demo = (idx, e["comment"], P, k, prog, len(c[33:]) // 32)
            else:
                if len(c) < 1 or (len(c) - 1) % 32:
                    stats["v2_bad_control_len"] += 1
                    continue
                k = merkle_root(tapleaf(lv, s), c[1:])
                stats[f"v2_{kind}_root_equals_program_{k == prog}"] += 1
    for kk in sorted(stats):
        print(f"  {kk}: {stats[kk]}")
    print("vector fields:", dict(fields))
    print("distinct P2TR internal keys in control blocks:", len(internal_keys))
    small = {}
    acc = None
    for j in range(1, 2**16 + 1):  # is any internal key j*G for a small j?
        acc = add(acc, G)
        small[b32(acc[0]).hex()] = j
    for hx, cnt in internal_keys.most_common():
        print(f"  {hx}  x{cnt}  equals_BIP341_H={hx == b32(H[0]).hex()} "
              f"small_dlog={small.get(hx)}")

    # 3. Same 0xc2 Merkle root, two internal keys: H + rG (r disclosed) and sG (s kept).
    idx, comment, P0, k, prog, depth = demo
    print(f"demo tree: vector {idx} ({comment}), depth {depth}, root k = {k.hex()}")
    r = i32(hashlib.sha256(b"LSE-358685 disclosed r").digest()) % n
    s = i32(hashlib.sha256(b"LSE-358685 creator secret s").digest()) % n
    P_nums = add(H, mul(G, r))
    P_known = mul(G, s)
    outs = {}
    for name, P in (("H+rG", P_nums), ("sG", P_known)):
        if P[1] % 2:  # x-only internal key: BIP341 uses the even-Y lift
            P = neg(P)
        t, Q = taproot_output(P, k)
        outs[name] = (P, t, Q)
        print(f"  {name:5s} P.x={b32(P[0]).hex()} Q.x={b32(Q[0]).hex()} "
              f"Q.x lifts={lift_x(Q[0]) is not None}")

    # 3a. Address-only view: the only public check on Q is that it lifts; both pass.
    # 3b. Verifier given (P, k, r): checks Q == P + tG and P - rG == H (either Y of P).
    def verifier(Qx, P, k, r_claim):
        t, Q = taproot_output(P, k)
        if b32(Q[0]) != Qx:
            return "Q mismatch"
        # x-only keys: P stands for +-(H + rG); both have log_G = +-(log_G(H) + r)
        C = add(H, mul(G, r_claim))
        return "NUMS proven" if C is not None and C[0] == P[0] else "not proven"
    for name in outs:
        P, t, Q = outs[name]
        print(f"  verifier(P,k,r) on {name}: {verifier(b32(Q[0]), P, k, r)}")
    # 3c. Key path: whoever knows log_G(P) signs for Q with seckey = log_G(P) + t.
    msg = hashlib.sha256(b"LSE-358685 stand-in sighash").digest()
    P, t, Q = outs["sG"]
    sk = (s if mul(G, s) == P else n - s) + t
    sig = bip340_sign(sk, msg)
    print("  key-path BIP340 sig under Q(sG) verifies:", bip340_verify(Q[0], msg, sig))
    # 3d. Tweak cancellation is circular: P1 = sG - t0 G with t0 from another key gives
    #     a fresh tweak t1 = H(P1 || k) != t0, so Q1 != sG.
    _, t0, _ = outs["H+rG"]
    P1 = add(mul(G, s), neg(mul(G, t0)))
    if P1[1] % 2:
        P1 = neg(P1)
    t1, Q1 = taproot_output(P1, k)
    print("  cancellation: t1 == t0:", t1 == t0, "; Q1.x == (sG).x:", Q1[0] == mul(G, s)[0])
    # log_G(Q) = log_G(P) + t, so a key-path signer must know log_G(P).

    # 4. Optional: the BIP 360 misuse vector carries a BIP341 key-path-only tweak.
    if len(sys.argv) > 2:
        cv = json.load(open(sys.argv[2]))["test_vectors"][0]
        Px = i32(bytes.fromhex(cv["given"]["internalPubkey"]))
        P = lift_x(Px)
        t = i32(tagged("TapTweak", b32(Px)))
        Q = add(P, mul(G, t))
        print("misuse vector:", cv["id"])
        print("  tweak matches:", b32(t).hex() == cv["intermediary"]["tweak"],
              "; tweakedPubkey matches:", b32(Q[0]).hex() == cv["intermediary"]["tweakedPubkey"],
              "; spk:", cv["expected"]["scriptPubKey"][:4], "; error:", cv["expected"]["error"])


if __name__ == "__main__":
    main(sys.argv[1])
