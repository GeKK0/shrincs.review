#!/usr/bin/env python3
"""Repro for FND-269932 / ASK-021448: sign_pqc_shrincs does not assert a 32-byte
sighash, and shrincs_sign returns a normal-sized signature over a wrong-length message.

Layout: files fetched from shrincsnet/bitcoin-dev at PIN-R4-net-node commit
d8b78453361927175ce9c3c4465bd9294659f26a, blobs verified with git hash-object:

  pkg/test_framework/p2mr.py                  c60c44d37441c2a1f128e05fe415a28bc49f39b3
  pkg/test_framework/crypto/shrincs.py        7077d4e78af987a3c97d4c58acf4e73be20c3ff8
  pkg/test_framework/crypto/p521.py           059df675256ef1f5632f3dcf8e0f214987d81d37

p2mr.py is imported unchanged. .key and .script are import shims (stub functions
that raise NotImplementedError); neither is called on the sign_pqc_shrincs /
ShrincsKey.sign path (only crypto.shrincs is). Run: python3 -I repro_sign_length.py
"""


import sys, os
sys.path.insert(0, sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(os.path.abspath(__file__)), "pkg"))
from test_framework.p2mr import ShrincsKey, sign_pqc_shrincs
from test_framework.crypto import shrincs

def show(tag, f):
    try:
        v = f()
        print(tag, "->", type(v).__name__, len(v) if isinstance(v,(bytes,bytearray)) else v)
        return v
    except Exception as e:
        print(tag, "RAISED", type(e).__name__, str(e)[:200])
        return None

# --- stateless path: depth 0 key (leaf_position None -> SLH-DSA). ---
k0 = ShrincsKey(b"control-seed-0", balanced=True, depth=0)
print("k0 sf_structure bytes:", k0.structure.hex(), "pubkey len", len(k0.pubkey), "counter", k0.counter)
m32 = bytes(range(32))
m31 = bytes(range(31))
m33 = bytes(range(33))
s32 = show("stateless sign 32B", lambda: k0.sign(m32))
s31 = show("stateless sign 31B", lambda: k0.sign(m31))
s33 = show("stateless sign 33B", lambda: k0.sign(m33))
print("counters after:", k0.counter, "(stateless calls still increment counter when stateless=False)")
print("verify 32B sig over 32B:", shrincs.shrincs_verify(m32, s32, b"", k0.pubkey))
print("verify 31B sig over 31B:", shrincs.shrincs_verify(m31, s31, b"", k0.pubkey))
print("verify 33B sig over 33B:", shrincs.shrincs_verify(m33, s33, b"", k0.pubkey))
print("verify 31B sig over 32B:", shrincs.shrincs_verify(m32, s31, b"", k0.pubkey))
print("verify 32B sig over 31B:", shrincs.shrincs_verify(m31, s32, b"", k0.pubkey))

# sign_pqc_shrincs wrapper (adds hash_type byte)
p31 = show("sign_pqc_shrincs(sighash=31B, hash_type=1)", lambda: sign_pqc_shrincs(k0, m31, 1, stateless=True))
p33 = show("sign_pqc_shrincs(sighash=33B, hash_type=1)", lambda: sign_pqc_shrincs(k0, m33, 1, stateless=True))
print("wrapper 31B tail:", p31[-1] if p31 else None, "sig part verifies over 31B:", shrincs.shrincs_verify(m31, p31[:-1], b"", k0.pubkey) if p31 else None)

# --- stateful path: balanced depth 1 (2 leaves). ---
k1 = ShrincsKey(b"control-seed-1", balanced=True, depth=1)
print("k1 sf_structure:", k1.structure.hex(), "counter", k1.counter)
t32 = show("stateful sign 32B (ctr 0)", lambda: k1.sign(m32))
t31 = show("stateful sign 31B (ctr 1)", lambda: k1.sign(m31))
print("counter now:", k1.counter)
print("verify stateful 32B sig over 32B:", shrincs.shrincs_verify(m32, t32, b"", k1.pubkey) if t32 else None)
print("verify stateful 31B sig over 31B:", shrincs.shrincs_verify(m31, t31, b"", k1.pubkey) if t31 else None)
print("verify stateful 31B sig over 32B:", shrincs.shrincs_verify(m32, t31, b"", k1.pubkey) if t31 else None)
print("t32 len/t31 len:", len(t32) if t32 else None, len(t31) if t31 else None)
