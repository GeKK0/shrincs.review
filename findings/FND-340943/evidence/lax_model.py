#!/usr/bin/env python3
"""Move 5: the pinned Python P-521 Schnorr reference (test/functional/test_framework/p521.py) with its decode_point
replaced by lax decoders, run over src/test/data/p521_schnorr_vectors.json. A row "catches" a decoder when the
verdict differs from the row's expected one. The challenge is computed over the re-encoded parsed key, as the C++
verifier does (schnorrsig/main_impl.h serializes P before hashing), and, for comparison, over the raw bytes as the
Python reference does."""
import json, sys
sys.path.insert(0, "/work/pin/test/functional")
from test_framework import p521 as R

P, B, SIZE = R.P, R.B, R.SIZE

def lift(x, parity, check):
    c = (x * x * x - 3 * x + B) % P
    y = pow(c, 2**519, P)
    if check and y * y % P != c:
        return None
    if y & 1 != parity:
        y = P - y
    return (x, y)

def dec(b, mode):
    if len(b) != SIZE:
        return None
    parity = b[0] >> 7
    if mode in ("strict", "no-on-curve") and b[0] & 0x7E:
        return None
    if mode in ("strict", "no-on-curve", "mask-reserved"):
        x = R.int_from_bytes(bytes([b[0] & 1]) + b[1:])
    else:  # fold the reserved bits into x
        x = R.int_from_bytes(bytes([b[0] & 0x7F]) + b[1:])
    if x >= P:
        if mode != "fold-reduced":
            return None
        x %= P
    return lift(x, parity, mode != "no-on-curve")

def enc(pt):
    x, y = pt
    b = bytearray(R.bytes_from_int(x))
    if y & 1:
        b[0] |= 0x80
    return bytes(b)

def verify(msg, pk, sig, mode, reencode):
    if len(pk) != SIZE or len(sig) != 2 * SIZE:
        return False
    Pt = dec(pk, mode); Rt = dec(sig[:SIZE], mode); s = R.int_from_bytes(sig[SIZE:])
    if Pt is None or Rt is None or s >= R.N:
        return False
    e = R.challenge(sig[:SIZE], enc(Pt) if reencode else pk, msg)
    return R.point_mul(R.G, s) == R.point_add(Rt, R.point_mul(Pt, e))

rows = json.load(open("/work/pin/src/test/data/p521_schnorr_vectors.json"))
modes = ["strict", "no-on-curve", "mask-reserved", "fold-range-checked", "fold-reduced"]
for reencode in (True, False):
    print(f"== challenge over the {'re-encoded parsed key (as the C++ verifier)' if reencode else 'raw key bytes (as the Python reference)'}")
    for m in modes:
        caught = []
        for i, r in enumerate(rows):
            got = verify(bytes.fromhex(r["msg"]), bytes.fromhex(r["pubkey"]), bytes.fromhex(r["sig"]), m, reencode)
            if got != r["valid"]:
                caught.append(f"{i}:{r['comment']}")
        print(f"  {m:20s} caught by {len(caught)} of {len(rows)} rows" + ("" if not caught else ": " + "; ".join(caught)))
