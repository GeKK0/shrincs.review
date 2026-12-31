"""Independent check of which BIP 360 Script Validation step each P2MR vector fails first.
Usage: python3 -I verifier_check.py <bips checkout at 621d3bb8> [<bitcoin-hashstone/bitcoin checkout at b469e9c9>]
Clean-room, standard library only: own transaction parser, BIP 341/342 message and BIP 340 verification.
The table part was written and run before coverage.py was read; the last sections were added afterwards."""
import hashlib, json, sys
from collections import Counter
root = sys.argv[1]
H = lambda b: hashlib.sha256(b).digest()
def tag(t, m): h = H(t.encode()); return H(h + h + m)
def cs(n): return bytes([n]) if n < 253 else b"\xfd" + n.to_bytes(2, "little") if n < 65536 else b"\xfe" + n.to_bytes(4, "little")

# ---- secp256k1 / BIP 340 verify
P = 2**256 - 2**32 - 977
N = 0xFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFEBAAEDCE6AF48A03BBFD25E8CD0364141
G = (0x79BE667EF9DCBBAC55A06295CE870B07029BFCDB2DCE28D959F2815B16F81798, 0x483ADA7726A3C4655DA4FBFC0E1108A8FD17B448A68554199C47D08FFB10D4B8)
def add(a, b):
    if a is None: return b
    if b is None: return a
    if a[0] == b[0]:
        if (a[1] + b[1]) % P == 0: return None
        l = 3 * a[0] * a[0] * pow(2 * a[1], -1, P) % P
    else: l = (b[1] - a[1]) * pow(b[0] - a[0], -1, P) % P
    x = (l * l - a[0] - b[0]) % P
    return x, (l * (a[0] - x) - a[1]) % P
def mul(k, q):
    r = None
    while k:
        if k & 1: r = add(r, q)
        q = add(q, q); k >>= 1
    return r
def bip340(pk, m, sig):
    x = int.from_bytes(pk, "big"); r = int.from_bytes(sig[:32], "big"); s = int.from_bytes(sig[32:], "big")
    c = (pow(x, 3, P) + 7) % P; y = pow(c, (P + 1) // 4, P)
    if x >= P or y * y % P != c or r >= P or s >= N: return False
    if y & 1: y = P - y
    e = int.from_bytes(tag("BIP0340/challenge", sig[:32] + pk + m), "big") % N
    R = add(mul(s, G), mul(N - e, (x, y)))
    return R is not None and R[1] % 2 == 0 and R[0] == r

# ---- transaction parsing
class R:
    def __init__(s, b): s.b, s.i = b, 0
    def t(s, n):
        v = s.b[s.i:s.i + n]; assert len(v) == n; s.i += n; return v
    def u(s, n): return int.from_bytes(s.t(n), "little")
    def c(s):
        n = s.u(1); return n if n < 253 else s.u({253: 2, 254: 4, 255: 8}[n])
def parse(raw):
    r = R(raw); ver = r.t(4); seg = raw[4] == 0 and raw[5] == 1
    if seg: r.t(2)
    vin = []
    for _ in range(r.c()):
        o = r.t(36); r.t(r.c()); vin.append((o, r.t(4)))
    vout = []
    for _ in range(r.c()):
        a = r.t(8); l = r.c(); vout.append(a + cs(l) + r.t(l))
    wit = [[r.t(r.c()) for _ in range(r.c())] for _ in vin] if seg else [[] for _ in vin]
    lock = r.t(4); assert r.i == len(raw)
    return ver, vin, vout, wit, lock
def sighash(tx, i, spent, ht, annex, leaf):
    ver, vin, vout, _, lock = tx
    if ht not in (0, 1, 2, 3, 0x81, 0x82, 0x83): return None
    acp, base = ht & 0x80, ht & 3
    m = bytes([ht]) + ver + lock
    spk = lambda s: cs(len(s)) + s
    if not acp:
        m += H(b"".join(o for o, _ in vin)) + H(b"".join(a.to_bytes(8, "little") for a, _ in spent))
        m += H(b"".join(spk(s) for _, s in spent)) + H(b"".join(q for _, q in vin))
    if base not in (2, 3): m += H(b"".join(vout))
    m += bytes([2 + (annex is not None)])
    if acp: m += vin[i][0] + spent[i][0].to_bytes(8, "little") + spk(spent[i][1]) + vin[i][1]
    else: m += i.to_bytes(4, "little")
    if annex is not None: m += H(cs(len(annex)) + annex)
    if base == 3:
        if i >= len(vout): return None
        m += H(vout[i])
    return tag("TapSighash", b"\0" + m + leaf + b"\0" + b"\xff" * 4)

# ---- the text, bip-0360.mediawiki lines 224-239, in order
def text(tx, i, spent):
    w = list(tx[3][i]); q = spent[i][1]
    assert q[:2] == b"\x52\x20" and len(q) == 34; q = q[2:]
    if len(w) < 2: return "L224 fewer than two elements", None
    if len(w) == 2 and w[-1][:1] == b"\x50": return "L225 two elements, last starts 0x50", None
    annex = w.pop() if len(w) >= 3 and w[-1][:1] == b"\x50" else None
    c = w.pop(); s = w.pop()
    info = dict(control=c[:1].hex() or "none", leaf="%02x" % (c[0] & 0xfe) if c else "none", cb=len(c), script=s.hex(), slen=len(s))
    if len(c) % 32 != 1 or len(c) > 4097: return "L229 control block length", info
    if not c[0] & 1: return "L230 last bit of c[0]", info
    k = leaf = tag("TapLeaf", bytes([c[0] & 0xfe]) + cs(len(s)) + s)
    for j in range(1, len(c), 32):
        e = c[j:j + 32]; k = tag("TapBranch", k + e if k < e else e + k)
    if k != q: return "L238 root mismatch", info
    if c[0] & 0xfe != 0xc0: return "valid (future leaf version)", info
    if len(s) == 34 and s[0] == 0x20 and s[-1] == 0xac:   # <key> OP_CHECKSIG
        if len(w) != 1 or not w[0]: return "L239 script execution", info
        sig = w[0]; ht = 0 if len(sig) == 64 else sig[64] or 999
        m = sighash(tx, i, spent, ht, annex, leaf) if len(sig) in (64, 65) else None
        return ("valid" if m and bip340(s[1:33], m, sig[:64]) else "L239 script execution"), info
    return "NOT MODELLED script " + s.hex()[:20], info

def early(tx, i, spent):
    """Model: like text(), but a leaf version other than 0xc0 is accepted before L229, L230 and L238."""
    w = list(tx[3][i])
    if len(w) >= 3 and w[-1][:1] == b"\x50": w.pop()
    elif len(w) == 2 and w[-1][:1] == b"\x50": return text(tx, i, spent)[0]
    if len(w) >= 2 and w[-1] and w[-1][0] & 0xfe != 0xc0: return "valid (accepted early)"
    return text(tx, i, spent)[0]
if __name__ == "__main__":
    d = json.load(open(root + "/bip-0360/ref-impl/common/tests/data/p2mr_spending.json"))
    rows = []; same = []; fa = []
    for g, grp in enumerate(d["scriptPathSpending"]):
        unsigned = parse(bytes.fromhex(grp["given"]["rawUnsignedTx"]))
        spent = [(u["amountSats"], bytes.fromhex(u["scriptPubKey"])) for u in grp["given"]["utxosSpent"]]
        assert len(grp["inputSpending"]) == len(unsigned[1])
        for inp in grp["inputSpending"]:
            i = inp["given"]["txinIndex"]; tx = list(unsigned); tx[3] = list(tx[3])
            tx[3][i] = [bytes.fromhex(x) for x in inp["expected"]["witness"]]
            rows.append(("valid[%d][%d]" % (g, i), True) + text(tx, i, spent))
            same.append(early(tx, i, spent).startswith("valid") is True)
            if tx[3][i][-1][:1] == b"\xfb": fa.append((rows[-1][0], tx, i, spent))
    for v in d["invalidSpending"]:
        tx = parse(bytes.fromhex(v["given"]["rawTx"])); u = v["given"]["utxoSpent"]
        us = u if isinstance(u, list) else [u]
        assert len(tx[1]) == len(us) == 1
        sp = [(x["amountSats"], bytes.fromhex(x["scriptPubKey"])) for x in us]
        rows.append((v["id"], False) + text(tx, 0, sp))
        same.append(not early(tx, 0, sp).startswith("valid"))
    for n, ok, res, inf in rows:
        print("%-42s %-8s %-38s %s" % (n, "valid" if ok else "invalid", res, {k: v for k, v in (inf or {}).items() if k != "script"}))
        assert ok == res.startswith("valid"), n
    print("rows", len(rows), "valid", sum(r[1] for r in rows), "invalid", sum(not r[1] for r in rows))
    f = [r for r in rows if not r[1] and r[3]]
    print("failing with script and control block:", len(f), Counter(r[3]["control"] for r in f), "script lengths", Counter(r[3]["slen"] for r in f),
          "all <key> CHECKSIG:", all(r[3]["script"][:2] == "20" and r[3]["script"][-2:] == "ac" for r in f))
    print("failing by first failed line:", Counter(r[2] for r in rows if not r[1]))
    print("valid by control byte:", Counter(r[3]["control"] for r in rows if r[1]))
    print("failing with a leaf version other than 0xc0:", [r[0] for r in f if r[3]["leaf"] not in ("c0", "none")])
    print("rows where the early-accept model gives the expected full verdict (signatures verified):", sum(same), "of", len(same))
    print("\nwitnesses derived from the valid 0xfa inputs (not in the file): text | early-accept model")
    for n, tx, i, sp in fa:
        s, c = tx[3][i][-2:]
        for lab, c2 in (("control byte 0xfa", b"\xfa" + c[1:]), ("one path bit flipped", c[:1] + bytes([c[1] ^ 1]) + c[2:]), ("34 bytes", c + b"\0"), ("32 bytes", c[:-1])):
            t2 = list(tx); t2[3] = list(tx[3]); t2[3][i] = tx[3][i][:-1] + [c2]
            a, b = text(t2, i, sp)[0], early(t2, i, sp)
            print("  %-12s %-22s %-28s | %s" % (n, lab, a, b)); assert a.startswith("L2") and b.startswith("valid")
    print("\ncontrol block lengths: valid", sorted({r[3]["cb"] for r in rows if r[1]}), "invalid", sorted({r[3]["cb"] for r in f}))
    for name in ("p2mr_construction.json", "p2mr_pqc_construction.json"):
        x = json.load(open(root + "/bip-0360/ref-impl/common/tests/data/" + name))["test_vectors"]
        cb = [bytes.fromhex(b) for v in x for b in v.get("expected", {}).get("scriptPathControlBlocks") or []]
        print("  %s: %d expected control blocks, lengths %s, control bytes %s" % (name, len(cb), sorted({len(b) for b in cb}), sorted({"%02x" % b[0] for b in cb})))
    ser = [len(cs(1 + 32 * m)) + 1 + 32 * m for m in range(129)]
    print("serialized control block m=7: %d, m=8: %d; steps other than 32: %s" % (ser[7], ser[8], [(m, ser[m] - ser[m - 1]) for m in range(1, 129) if ser[m] - ser[m - 1] != 32]))
    print("\nbip-tapscript-c2/test-vectors.json")
    t = json.load(open(root + "/bip-tapscript-c2/test-vectors.json")); cnt = Counter(); bad = Counter()
    for n, r in enumerate(t):
        spk = bytes.fromhex(r["prevouts"][r["index"]])
        spk = spk[8 + 1:]
        for kind in ("success", "failure"):
            if kind not in r or spk[:2] != b"\x52\x20": continue
            w = [bytes.fromhex(x) for x in r[kind]["witness"]]; tx = list(parse(bytes.fromhex(r["tx"]))); tx[3] = {r["index"]: w}
            sp = [(int.from_bytes(bytes.fromhex(p)[:8], "little"), bytes.fromhex(p)[9:]) for p in r["prevouts"]]
            res, inf = text(tx, r["index"], sp)
            cnt[kind, inf and inf["control"], res] += 1
            if kind == "failure": print("  row", n, r["comment"], "| expects", r.get("error"), "|", res, {k: v for k, v in (inf or {}).items() if k != "script"})
    for k, v in sorted(cnt.items(), key=str): print("  ", v, k)
    p2, p1 = set(), set()
    for r in t:
        w = [bytes.fromhex(x) for x in (r.get("success") or r.get("failure"))["witness"]]
        if len(w) > 2 and w[-1][:1] == b"\x50": w.pop()
        (p2 if bytes.fromhex(r["prevouts"][r["index"]])[9:11] == b"\x52\x20" else p1).add(len(w[-1]))
    print("  control block lengths: version 2 rows", sorted(p2), "; version 1 (Taproot) rows", sorted(p1))
    if len(sys.argv) > 2:
        print("\nnode file pq_script_assets.json: version 2 failure rows with a leaf version other than 0xc0")
        for n, r in enumerate(json.load(open(sys.argv[2] + "/src/test/data/pq_script_assets.json"))):
            if "failure" not in r or bytes.fromhex(r["prevouts"][r["index"]])[9:11] != b"\x52\x20": continue
            tx = list(parse(bytes.fromhex(r["tx"]))); tx[3] = {r["index"]: [bytes.fromhex(x) for x in r["failure"]["witness"]]}
            sp = [(0, bytes.fromhex(p)[9:]) for p in r["prevouts"]]
            res, inf = text(tx, r["index"], sp)
            if inf and inf["leaf"] not in ("c0", "none"): print("  row", n, r["comment"], "|", r["error"], "|", res, inf["control"], inf["cb"])
