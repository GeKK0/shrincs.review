#!/usr/bin/env python3
"""LSE-357874 own throwaway check (A7). Reads pinned BIP 360 files as data; executes no upstream code.

1. Static parse (ast) of bip-0360/ref-impl/python/p2mr.py: what it defines, imports and opens.
2. Independent BIP 340 signer/verifier and BIP 341 tree hashing, applied to p2mr_spending.json:
   do its signatures equal BIP340 Sign(privkey, sigHash, aux = 32 zero bytes)?
Usage: check_bip360_refcode.py <dir holding the pinned bip-0360 tree>
"""
import ast, hashlib, json, sys, os

root = sys.argv[1]
P = os.path.join(root, "bip-0360/ref-impl/python/p2mr.py")
J = os.path.join(root, "bip-0360/ref-impl/common/tests/data/p2mr_spending.json")

# ---------- 1. static parse of p2mr.py ----------
src = open(P, encoding="utf-8").read()
tree = ast.parse(src)
funcs = [n.name for n in ast.walk(tree) if isinstance(n, ast.FunctionDef)]
imports = sorted({a.name for n in ast.walk(tree) if isinstance(n, (ast.Import, ast.ImportFrom))
                  for a in n.names} | {n.module for n in ast.walk(tree) if isinstance(n, ast.ImportFrom)})
strs = [n.value for n in ast.walk(tree) if isinstance(n, ast.Constant) and isinstance(n.value, str)]
tags = sorted({s for s in strs if s in ("TapLeaf", "TapBranch", "TapTweak", "TapSighash",
                                        "BIP0340/aux", "BIP0340/nonce", "BIP0340/challenge")})
files_named = sorted({s for s in strs if s.endswith(".json")})
opens = [ast.get_source_segment(src, n) for n in ast.walk(tree)
         if isinstance(n, ast.Call) and getattr(n.func, "id", None) == "open"]
low = src.lower()
print("== p2mr.py static parse")
print("functions (%d):" % len(funcs), ", ".join(funcs))
print("imports:", ", ".join(imports))
print("hash tags used as string constants:", tags)
print("json files named:", files_named)
print("open() calls:", opens)
for w in ("secp256k1", "schnorr", "sighash", "signature", "sign(", "privkey", "priv_key", "witness", "p2mr_spending"):
    print("  occurrences of %-14r: %d" % (w, low.count(w)))

# ---------- 2. independent BIP 340 / BIP 341 checks ----------
p = 2**256 - 2**32 - 977
n = 0xFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFEBAAEDCE6AF48A03BBFD25E8CD0364141
G = (0x79BE667EF9DCBBAC55A06295CE870B07029BFCDB2DCE28D959F2815B16F81798,
     0x483ADA7726A3C4655DA4FBFC0E1108A8FD17B448A68554199C47D08FFB10D4B8)
def add(A, B):
    if A is None: return B
    if B is None: return A
    if A[0] == B[0] and (A[1] + B[1]) % p == 0: return None
    if A == B: l = 3 * A[0] * A[0] * pow(2 * A[1], p - 2, p) % p
    else: l = (B[1] - A[1]) * pow(B[0] - A[0], p - 2, p) % p
    x = (l * l - A[0] - B[0]) % p
    return (x, (l * (A[0] - x) - A[1]) % p)
def mul(k, Pt=G):
    R = None
    while k:
        if k & 1: R = add(R, Pt)
        Pt = add(Pt, Pt); k >>= 1
    return R
def th(tag, m):
    t = hashlib.sha256(tag.encode()).digest(); return hashlib.sha256(t + t + m).digest()
b32 = lambda x: x.to_bytes(32, "big")
i32 = lambda b: int.from_bytes(b, "big")
def lift_x(x):
    y2 = (pow(x, 3, p) + 7) % p; y = pow(y2, (p + 1) // 4, p)
    if y * y % p != y2: return None
    return (x, y if y % 2 == 0 else p - y)
def sign(sk, m, aux):
    d0 = i32(sk); Pk = mul(d0); d = d0 if Pk[1] % 2 == 0 else n - d0
    t = bytes(a ^ b for a, b in zip(b32(d), th("BIP0340/aux", aux)))
    k0 = i32(th("BIP0340/nonce", t + b32(Pk[0]) + m)) % n
    R = mul(k0); k = k0 if R[1] % 2 == 0 else n - k0
    e = i32(th("BIP0340/challenge", b32(R[0]) + b32(Pk[0]) + m)) % n
    return b32(R[0]) + b32((k + e * d) % n), b32(Pk[0])
def verify(pk, m, sig):
    Pk = lift_x(i32(pk)); r = i32(sig[:32]); s = i32(sig[32:])
    if Pk is None or r >= p or s >= n: return False
    e = i32(th("BIP0340/challenge", sig[:32] + pk + m)) % n
    R = add(mul(s), mul(n - e, Pk))
    return R is not None and R[1] % 2 == 0 and R[0] == r
def cs(b): 
    l = len(b); return (bytes([l]) if l < 253 else b"\xfd" + l.to_bytes(2, "little")) + b
def leaf_hash(v, s): return th("TapLeaf", bytes([v & 0xfe]) + cs(s))
def root_from_cb(k, cb):
    for j in range((len(cb) - 1) // 32):
        e = cb[1 + 32 * j:33 + 32 * j]
        k = th("TapBranch", k + e if k < e else e + k)
    return k
def leaves(t):
    if isinstance(t, dict): return [t]
    out = []
    for c in t: out += leaves(c)
    return out

d = json.load(open(J))
known_keys = {hashlib.sha256(("p2mr_spending/key/%d" % i).encode()).hexdigest(): i for i in range(256)}
print("\n== p2mr_spending.json, independent recomputation")
tot = sig_eq = ver_ok = sh_ok = tree_ok = key_ok = 0
lv = {}
for gi, g in enumerate(d["scriptPathSpending"]):
    for inp in g["inputSpending"]:
        gv, im, w = inp["given"], inp["intermediary"], [bytes.fromhex(x) for x in inp["expected"]["witness"]]
        leaf = [l for l in leaves(gv["scriptTree"]) if l["id"] == gv["leafId"]][0]
        lv[leaf["leafVersion"]] = lv.get(leaf["leafVersion"], 0) + 1
        s = bytes.fromhex(leaf["script"]); cb = bytes.fromhex(im["controlBlock"])
        k0 = leaf_hash(cb[0], s); r = root_from_cb(k0, cb)
        spk = bytes.fromhex(g["given"]["utxosSpent"][gv["txinIndex"]]["scriptPubKey"])
        t_ok = (spk == b"\x52\x20" + r and r.hex() == im["merkleRoot"] and cb[0] & 1 == 1
                and cb[0] & 0xfe == leaf["leafVersion"] and (im.get("leafHash") in (None, k0.hex())))
        tree_ok += t_ok
        line = "g%d in%d leaf 0x%02x cb0 0x%02x depth %d tree_ok=%s" % (gi, gv["txinIndex"], leaf["leafVersion"], cb[0], (len(cb) - 1) // 32, t_ok)
        if gv.get("privkey"):
            tot += 1
            sk = bytes.fromhex(gv["privkey"]); m = bytes.fromhex(im["sigHash"])
            sh = th("TapSighash", bytes.fromhex(im["sigMsg"])) == m; sh_ok += sh
            mine, xpk = sign(sk, m, bytes(32))
            ht = gv["hashType"]; exp = mine + (bytes([ht]) if ht else b"")
            eq = (w[0] == exp); sig_eq += eq
            v = verify(s[1:33], m, w[0][:64]) and s[0] == 0x20 and s[33] == 0xac and s[1:33] == xpk; ver_ok += v
            kn = gv["privkey"] in known_keys; key_ok += kn
            line += " hashType %s sigHash=TapSighash(sigMsg) %s zero-aux sig equal %s verifies %s key=sha256(p2mr_spending/key/%s)" % (
                ht, sh, eq, v, known_keys.get(gv["privkey"]))
        print(line)
print("signed inputs: %d; sigHash matches %d; zero-aux signature byte-equal %d; verifies under leaf key %d; key derivation as commented %d" % (tot, sh_ok, sig_eq, ver_ok, key_ok))
print("all inputs: tree/control/scriptPubKey consistent %d of %d" % (tree_ok, sum(len(g["inputSpending"]) for g in d["scriptPathSpending"])))
print("spent leaf versions:", {hex(k): v for k, v in sorted(lv.items())}, "; any spent leaf version below 0xc0:", any(k < 0xc0 for k in lv))
# control: a nonzero aux must NOT reproduce the published signatures
gv = d["scriptPathSpending"][0]["inputSpending"][0]
alt, _ = sign(bytes.fromhex(gv["given"]["privkey"]), bytes.fromhex(gv["intermediary"]["sigHash"]), b"\x01" * 32)
print("control (aux = 0x01*32) equals published g0 in0 signature:", alt == bytes.fromhex(gv["expected"]["witness"][0])[:64])
