#!/usr/bin/env python3
"""Offline census and BIP340 verification for 32-byte keys + OP_CODESEPARATOR in leaf 0xc2.

Usage:
  python3 -I verify_c2_xonly_codesep.py [pq_script_assets.json] [bip_test_vectors.json]

Pure standard-library Python. Performs:
1. Self-contained BIP340 discriminating check for leaf 0xc2 script
   [OP_CODESEPARATOR, <32-byte x-only pubkey>, OP_CHECKSIG] comparing
   codesep_pos = 0 vs codesep_pos = 0xffffffff.
2. When JSON vector files are passed, exhaustive script-opcode census across all
   rows (stripping optional 0x50 annex) plus cryptographic BIP340 verification
   of row 32 (c2/xonly: 32-byte key, BIP340 signature).
"""

import hashlib
import json
import struct
import sys

P = 0xFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFEFFFFFC2F
N = 0xFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFEBAAEDCE6AF48A03BBFD25E8CD0364141
G = (
    0x79BE667EF9DCBBAC55A06295CE870B07029BFCDB2DCE28D959F2815B16F81798,
    0x483ADA7726A3C4655DA4FBFC0E1108A8FD17B448A68554199C47D08FFB10D4B8,
)


def tagged_hash(tag: str, data: bytes) -> bytes:
    th = hashlib.sha256(tag.encode("ascii")).digest()
    return hashlib.sha256(th + th + data).digest()


def compact_size(n: int) -> bytes:
    if n < 253:
        return bytes([n])
    if n <= 0xFFFF:
        return b"\xfd" + struct.pack("<H", n)
    if n <= 0xFFFFFFFF:
        return b"\xfe" + struct.pack("<I", n)
    return b"\xff" + struct.pack("<Q", n)


def point_add(p1, p2):
    if p1 is None:
        return p2
    if p2 is None:
        return p1
    x1, y1 = p1
    x2, y2 = p2
    if x1 == x2 and y1 != y2:
        return None
    if x1 == x2:
        lam = (3 * x1 * x1 * pow(2 * y1, P - 2, P)) % P
    else:
        lam = ((y2 - y1) * pow(x2 - x1, P - 2, P)) % P
    x3 = (lam * lam - x1 - x2) % P
    y3 = (lam * (x1 - x3) - y1) % P
    return (x3, y3)


def point_mul(pt, k: int):
    r = None
    a = pt
    while k:
        if k & 1:
            r = point_add(r, a)
        a = point_add(a, a)
        k >>= 1
    return r


def lift_x(x: int):
    if x >= P:
        return None
    y_sq = (pow(x, 3, P) + 7) % P
    y = pow(y_sq, (P + 1) // 4, P)
    if (y * y) % P != y_sq:
        return None
    return (x, y if y % 2 == 0 else P - y)


def bip340_sign(msg: bytes, seckey: int, aux: bytes = bytes(32)) -> bytes:
    pt = point_mul(G, seckey)
    d = seckey if pt[1] % 2 == 0 else N - seckey
    pk = pt[0].to_bytes(32, "big")
    t = bytes(a ^ b for a, b in zip(d.to_bytes(32, "big"), tagged_hash("BIP0340/aux", aux)))
    k0 = int.from_bytes(tagged_hash("BIP0340/nonce", t + pk + msg), "big") % N
    assert k0 != 0
    r_pt = point_mul(G, k0)
    k = k0 if r_pt[1] % 2 == 0 else N - k0
    r_bytes = r_pt[0].to_bytes(32, "big")
    e = int.from_bytes(tagged_hash("BIP0340/challenge", r_bytes + pk + msg), "big") % N
    s = (k + e * d) % N
    return r_bytes + s.to_bytes(32, "big")


def bip340_verify(msg: bytes, pk_bytes: bytes, sig_bytes: bytes) -> bool:
    if len(pk_bytes) != 32 or len(sig_bytes) != 64:
        return False
    pt = lift_x(int.from_bytes(pk_bytes, "big"))
    if pt is None:
        return False
    r = int.from_bytes(sig_bytes[:32], "big")
    s = int.from_bytes(sig_bytes[32:], "big")
    if r >= P or s >= N:
        return False
    e = int.from_bytes(tagged_hash("BIP0340/challenge", sig_bytes[:32] + pk_bytes + msg), "big") % N
    r_pt = point_add(point_mul(G, s), point_mul(pt, (N - e) % N))
    return r_pt is not None and r_pt[1] % 2 == 0 and r_pt[0] == r


def parse_varint(buf: bytes, off: int):
    v = buf[off]
    off += 1
    if v < 253:
        return v, off
    if v == 253:
        return struct.unpack_from("<H", buf, off)[0], off + 2
    if v == 254:
        return struct.unpack_from("<I", buf, off)[0], off + 4
    return struct.unpack_from("<Q", buf, off)[0], off + 8


def parse_tx_no_witness(raw: bytes):
    off = 0
    version = struct.unpack_from("<i", raw, off)[0]
    off += 4
    n_in, off = parse_varint(raw, off)
    vins = []
    for _ in range(n_in):
        prevout = raw[off : off + 36]
        off += 36
        slen, off = parse_varint(raw, off)
        ssig = raw[off : off + slen]
        off += slen
        seq = struct.unpack_from("<I", raw, off)[0]
        off += 4
        vins.append((prevout, ssig, seq))
    n_out, off = parse_varint(raw, off)
    vouts = []
    for _ in range(n_out):
        val = struct.unpack_from("<q", raw, off)[0]
        off += 8
        slen, off = parse_varint(raw, off)
        spk = raw[off : off + slen]
        off += slen
        vouts.append((val, spk))
    locktime = struct.unpack_from("<I", raw, off)[0]
    off += 4
    assert off == len(raw)
    return version, vins, vouts, locktime


def parse_ctout(raw: bytes):
    val = struct.unpack_from("<q", raw, 0)[0]
    slen, off = parse_varint(raw, 8)
    spk = raw[off : off + slen]
    assert off + slen == len(raw)
    return val, spk


def tapscript_sighash(
    tx_raw: bytes,
    prevouts_raw: list[bytes],
    in_pos: int,
    leaf_ver: int,
    script_bytes: bytes,
    key_version: int = 0,
    codesep_pos: int = 0xFFFFFFFF,
    hash_type: int = 0,
) -> bytes:
    version, vins, vouts, locktime = parse_tx_no_witness(tx_raw)
    prevouts = [parse_ctout(p) for p in prevouts_raw]
    sha_prevouts = hashlib.sha256(b"".join(v[0] for v in vins)).digest()
    sha_amounts = hashlib.sha256(b"".join(struct.pack("<q", p[0]) for p in prevouts)).digest()
    sha_spks = hashlib.sha256(b"".join(compact_size(len(p[1])) + p[1] for p in prevouts)).digest()
    sha_seqs = hashlib.sha256(b"".join(struct.pack("<I", v[2]) for v in vins)).digest()
    sha_outs = hashlib.sha256(
        b"".join(struct.pack("<q", o[0]) + compact_size(len(o[1])) + o[1] for o in vouts)
    ).digest()
    tapleaf_hash = tagged_hash("TapLeaf", bytes([leaf_ver]) + compact_size(len(script_bytes)) + script_bytes)
    msg = bytearray()
    msg.append(0x00)
    msg.append(hash_type)
    msg += struct.pack("<i", version)
    msg += struct.pack("<I", locktime)
    msg += sha_prevouts + sha_amounts + sha_spks + sha_seqs + sha_outs
    msg.append(0x02)  # ext_flag=1, annex=0
    msg += struct.pack("<I", in_pos)
    msg += tapleaf_hash
    msg.append(key_version)
    msg += struct.pack("<I", codesep_pos)
    return tagged_hash("TapSighash", bytes(msg))


def parse_script_opcodes(script_bytes: bytes):
    ops = []
    i = 0
    n = len(script_bytes)
    while i < n:
        op = script_bytes[i]
        i += 1
        if 1 <= op <= 75:
            data = script_bytes[i : i + op]
            if len(data) < op:
                break
            i += op
            ops.append((op, data))
        elif op == 0x4C:
            if i >= n:
                break
            ln = script_bytes[i]
            i += 1
            data = script_bytes[i : i + ln]
            if len(data) < ln:
                break
            i += ln
            ops.append((op, data))
        elif op == 0x4D:
            if i + 2 > n:
                break
            ln = struct.unpack_from("<H", script_bytes, i)[0]
            i += 2
            data = script_bytes[i : i + ln]
            if len(data) < ln:
                break
            i += ln
            ops.append((op, data))
        elif op == 0x4E:
            if i + 4 > n:
                break
            ln = struct.unpack_from("<I", script_bytes, i)[0]
            i += 4
            data = script_bytes[i : i + ln]
            if len(data) < ln:
                break
            i += ln
            ops.append((op, data))
        else:
            ops.append((op, None))
    return ops


def scan_corpus(path: str):
    rows = json.load(open(path, "r", encoding="utf-8"))
    c2_count = 0
    all_codesep = []
    c2_32byte = []
    c2_32byte_codesep = []
    for idx, row in enumerate(rows):
        outcome = "success" if "success" in row else "failure"
        wit = [bytes.fromhex(x) for x in row[outcome]["witness"]]
        if len(wit) >= 2 and wit[-1] and wit[-1][0] == 0x50:
            wit = wit[:-1]
        if len(wit) < 2 or not wit[-1]:
            continue
        lv = wit[-1][0] & 0xFE
        scr = wit[-2]
        ops = parse_script_opcodes(scr)
        has_ab = any(op == 0xAB for op, _ in ops)
        if lv == 0xC2:
            c2_count += 1
        if has_ab:
            all_codesep.append((idx, hex(lv), outcome, row.get("comment"), [(hex(op), len(d) if d is not None else None) for op, d in ops]))
        if lv == 0xC2:
            has_32_key = any(
                k > 0 and ops[k - 1][1] is not None and len(ops[k - 1][1]) == 32
                for k, (op, _) in enumerate(ops)
                if op in (0xAC, 0xAD, 0xBA)
            )
            if has_32_key:
                c2_32byte.append((idx, outcome, row.get("comment"), has_ab))
                if has_ab:
                    c2_32byte_codesep.append(idx)
    print(f"=== {path}: {len(rows)} rows, {c2_count} leaf-0xc2 rows ===")
    print(f"  OP_CODESEPARATOR rows (any leaf version): {len(all_codesep)}")
    for entry in all_codesep:
        print("   ", entry)
    print(f"  Leaf-0xc2 rows with 32-byte key push before CHECKSIG*: {len(c2_32byte)}")
    for entry in c2_32byte:
        print("   ", entry)
    print(f"  Intersection (0xc2 + 32-byte key + OP_CODESEPARATOR): {len(c2_32byte_codesep)}")

    # Cryptographically verify row 32 (c2/xonly) if present
    if len(rows) > 32 and "c2/xonly: 32-byte key, BIP340 signature" in rows[32].get("comment", ""):
        r32 = rows[32]
        wit32 = [bytes.fromhex(x) for x in r32["success"]["witness"]]
        sig32, scr32, cb32 = wit32[0], wit32[1], wit32[2]
        pk32 = scr32[1:33]
        tx_raw = bytes.fromhex(r32["tx"])
        prevs = [bytes.fromhex(p) for p in r32["prevouts"]]
        h_none = tapscript_sighash(tx_raw, prevs, r32["index"], cb32[0] & 0xFE, scr32, key_version=0, codesep_pos=0xFFFFFFFF)
        h_pos0 = tapscript_sighash(tx_raw, prevs, r32["index"], cb32[0] & 0xFE, scr32, key_version=0, codesep_pos=0)
        v_none = bip340_verify(h_none, pk32, sig32)
        v_pos0 = bip340_verify(h_pos0, pk32, sig32)
        print(f"  Row 32 BIP340 verify (codesep=0xffffffff): {v_none}  sighash={h_none.hex()}")
        print(f"  Row 32 BIP340 verify (codesep=0):          {v_pos0}  sighash={h_pos0.hex()}")
        assert v_none is True and v_pos0 is False


def discriminating_demo():
    # Minimal 1-in, 1-out dummy tx and prevout for leaf [OP_CODESEPARATOR, <32-byte pk>, OP_CHECKSIG] in 0xc2
    pk = G[0].to_bytes(32, "big")
    script = bytes([0xAB, 0x20]) + pk + bytes([0xAC])
    tx_raw = (
        struct.pack("<i", 2)
        + b"\x01"
        + bytes(32)
        + struct.pack("<I", 0)
        + b"\x00"
        + struct.pack("<I", 0xFFFFFFFD)
        + b"\x01"
        + struct.pack("<q", 1000)
        + b"\x01\x51"
        + struct.pack("<I", 0)
    )
    prevout_raw = struct.pack("<q", 2000) + b"\x22\x51\x20" + bytes(32)
    h_pos0 = tapscript_sighash(tx_raw, [prevout_raw], 0, 0xC2, script, key_version=0, codesep_pos=0)
    h_none = tapscript_sighash(tx_raw, [prevout_raw], 0, 0xC2, script, key_version=0, codesep_pos=0xFFFFFFFF)
    sig_pos0 = bip340_sign(h_pos0, 1)
    sig_none = bip340_sign(h_none, 1)
    assert bip340_verify(h_pos0, pk, sig_pos0) is True
    assert bip340_verify(h_pos0, pk, sig_none) is False
    assert bip340_verify(h_none, pk, sig_none) is True
    assert bip340_verify(h_none, pk, sig_pos0) is False
    print("=== Discriminating 0xc2 [OP_CODESEPARATOR, <32-byte pk>, OP_CHECKSIG] check ===")
    print(f"  sighash(codesep=0):          {h_pos0.hex()}")
    print(f"  sighash(codesep=0xffffffff): {h_none.hex()}")
    print("  sig_pos0 on pos0=True, on none=False; sig_none on none=True, on pos0=False")


if __name__ == "__main__":
    discriminating_demo()
    for arg in sys.argv[1:]:
        scan_corpus(arg)
