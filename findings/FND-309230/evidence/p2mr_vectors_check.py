"""Own independent check (LSE-355767): recompute BIP 360 (hashstone 0.13.0) P2MR construction
vectors from the BIP text rules (bip-0360.mediawiki L127-153, L197-231) and compare.
Usage: python3 -I p2mr_vectors_check.py <vector.json> [...]"""
import hashlib, json, sys

def tagged(tag, data):
    t = hashlib.sha256(tag.encode()).digest()
    return hashlib.sha256(t + t + data).digest()

def compact_size(n):
    if n < 253: return bytes([n])
    if n <= 0xffff: return b'\xfd' + n.to_bytes(2, 'little')
    if n <= 0xffffffff: return b'\xfe' + n.to_bytes(4, 'little')
    return b'\xff' + n.to_bytes(8, 'little')

def leaf_hash(ver, script):
    return tagged("TapLeaf", bytes([ver]) + compact_size(len(script)) + script)

def branch(a, b):
    return tagged("TapBranch", a + b if a < b else b + a)

# BIP 350 bech32m
CHARSET = "qpzry9x8gf2tvdw0s3jn54khce6mua7l"
def polymod(values):
    gen = [0x3b6a57b2, 0x26508e6d, 0x1ea119fa, 0x3d4233dd, 0x2a1462b3]
    chk = 1
    for v in values:
        b = chk >> 25
        chk = (chk & 0x1ffffff) << 5 ^ v
        for i in range(5):
            chk ^= gen[i] if ((b >> i) & 1) else 0
    return chk
def hrp_expand(h): return [ord(x) >> 5 for x in h] + [0] + [ord(x) & 31 for x in h]
def convertbits(data, f, t):
    acc = bits = 0; out = []; maxv = (1 << t) - 1
    for v in data:
        acc = (acc << f) | v; bits += f
        while bits >= t:
            bits -= t; out.append((acc >> bits) & maxv)
    if bits: out.append((acc << (t - bits)) & maxv)
    return out
def segwit_addr(hrp, ver, prog):
    data = [ver] + convertbits(prog, 8, 5)
    pm = polymod(hrp_expand(hrp) + data + [0]*6) ^ 0x2bc830a3
    return hrp + "1" + "".join(CHARSET[d] for d in data + [(pm >> 5*(5-i)) & 31 for i in range(6)])

def walk(tree):
    """Returns (hash, [(leaf_id, ver, leafhash, path list)]) for BIP341-style nested lists."""
    if isinstance(tree, dict):
        h = leaf_hash(tree["leafVersion"], bytes.fromhex(tree["script"]))
        return h, [(tree["id"], tree["leafVersion"], h, [])]
    assert isinstance(tree, list) and len(tree) in (1, 2), tree
    if len(tree) == 1: return walk(tree[0])
    lh, ll = walk(tree[0]); rh, rl = walk(tree[1])
    leaves = [(i, v, h, p + [rh]) for (i, v, h, p) in ll] + [(i, v, h, p + [lh]) for (i, v, h, p) in rl]
    return branch(lh, rh), leaves

def check(path):
    d = json.load(open(path)); fails = 0; n = 0
    for tv in d["test_vectors"]:
        tree = tv["given"].get("scriptTree")
        exp = tv["expected"]
        if tree is None:
            print(f"{tv['id']}: expects error {exp.get('error')!r} (no tree): consistent"); continue
        root, leaves = walk(tree)
        leaves.sort(key=lambda x: x[0])
        got = {
            "leafHashes": [h.hex() for (_, _, h, _) in leaves],
            "merkleRoot": root.hex(),
            "scriptPubKey": "5220" + root.hex(),
            "bip350Address": segwit_addr("bc", 2, root),
            "scriptPathControlBlocks": [(bytes([v | 1]) + b"".join(p)).hex() for (_, v, _, p) in leaves],
        }
        inter = tv.get("intermediary", {})
        for k in ("leafHashes", "merkleRoot"):
            if k in inter:
                n += 1; ok = inter[k] == got[k]; fails += not ok
                if not ok: print(f"  MISMATCH {tv['id']} {k}: vec={inter[k]} own={got[k]}")
        for k in ("scriptPubKey", "bip350Address", "scriptPathControlBlocks"):
            if k in exp:
                n += 1; ok = exp[k] == got[k]; fails += not ok
                if not ok: print(f"  MISMATCH {tv['id']} {k}: vec={exp[k]} own={got[k]}")
        print(f"{tv['id']}: leaves={len(leaves)} depths={[len(p) for (_,_,_,p) in leaves]} versions={sorted({v for (_,v,_,_) in leaves})}")
    print(f"{path}: {n} fields compared, {fails} mismatches")

for p in sys.argv[1:]: check(p)
