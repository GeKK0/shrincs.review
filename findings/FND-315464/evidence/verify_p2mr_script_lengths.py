#!/usr/bin/env python3
"""Independent check of the leaf script lengths in the P2MR vectors of bitcoin-hashstone/bips at 621d3bb8.

Usage: python3 -I verify_p2mr_script_lengths.py <checkout> [<node vector file> ...]
The optional node vector files are pq_script_assets.json (bitcoin-hashstone/bitcoin b469e9c9) and
p2mr_script_vectors.json (shrincsnet/bitcoin-dev d8b78453); they lie outside the repository the claim is about.

Written from scratch by the verifier. It classifies every spend by the scriptPubKey of the output spent
(5220 + 32 bytes = P2MR, 5120 + 32 bytes = Taproot), proves that each P2MR classification is right by folding
the revealed script with the control block to the 32-byte program, and scans every tracked file of the checkout
for other places that hold a P2MR output. Reads files as data; standard library only.
"""
import collections, hashlib, json, os, re, sys

ROOT = sys.argv[1]
DATA = "bip-0360/ref-impl/common/tests/data/"
C2 = "bip-tapscript-c2/test-vectors.json"
load = lambda p: json.load(open(os.path.join(ROOT, p), encoding="utf-8"))
sha = lambda b: hashlib.sha256(b).digest()
tagged = lambda t, b: sha(sha(t.encode()) * 2 + b)


def cs(n):
    if n < 253:
        return bytes([n])
    if n < 1 << 16:
        return b"\xfd" + n.to_bytes(2, "little")
    if n < 1 << 32:
        return b"\xfe" + n.to_bytes(4, "little")
    return b"\xff" + n.to_bytes(8, "little")


def leaf(v, s, enc=cs):
    return tagged("TapLeaf", bytes([v]) + enc(len(s)) + s)


class R:
    def __init__(self, b): self.b, self.i = b, 0
    def take(self, n):
        out = self.b[self.i:self.i + n]
        assert len(out) == n
        self.i += n
        return out
    def num(self, n): return int.from_bytes(self.take(n), "little")
    def cs(self):
        x = self.num(1)
        return x if x < 253 else self.num({253: 2, 254: 4, 255: 8}[x])
    def var(self): return self.take(self.cs())


def tx_witnesses(raw):
    r = R(bytes.fromhex(raw)); r.take(4)
    seg = r.b[4] == 0
    if seg: r.take(2)
    nin = r.cs()
    for _ in range(nin): r.take(36); r.var(); r.take(4)
    for _ in range(r.cs()): r.take(8); r.var()
    wit = [[r.var() for _ in range(r.cs())] for _ in range(nin)] if seg else [[] for _ in range(nin)]
    r.take(4); assert r.i == len(r.b)
    return wit


def split(wit, spk):
    """-> (kind, script or None, control, folds_to_program)"""
    kind = {b"\x52\x20": "p2mr", b"\x51\x20": "p2tr"}.get(spk[:2]) if len(spk) == 34 else None
    if kind is None: return "other", None, None, None
    w = list(wit)
    if len(w) >= (3 if kind == "p2mr" else 2) and w[-1][:1] == b"\x50": w.pop()
    if len(w) < 2: return kind, None, None, None
    s, c = w[-2], w[-1]
    base = 1 if kind == "p2mr" else 33
    folds = None
    if kind == "p2mr" and len(c) >= 1 and (len(c) - base) % 32 == 0:
        k = leaf(c[0] & 0xFE, s)
        for j in range(base, len(c), 32):
            k = tagged("TapBranch", b"".join(sorted((k, c[j:j + 32]))))
        folds = k == spk[2:]
    return kind, s, c, folds


def tree_leaves(t):
    if isinstance(t, dict): yield t
    elif isinstance(t, list):
        for x in t: yield from tree_leaves(x)


def script_fields(o, path=""):
    """every value under a key named like *script* (not scriptPubKey), wherever it is"""
    if isinstance(o, dict):
        for k, v in o.items():
            if isinstance(v, str) and re.search("script", k, re.I) and not re.search("pubkey|description", k, re.I):
                yield path + "/" + k, v
            yield from script_fields(v, path + "/" + k)
    elif isinstance(o, list):
        for i, v in enumerate(o): yield from script_fields(v, path + f"[{i}]")


hist = lambda xs: dict(sorted(collections.Counter(xs).items()))
all360 = []

print("== BIP 360 files: every 'script' field found by a key-independent walk, against the declared trees")
for f in sorted(os.listdir(os.path.join(ROOT, DATA))):
    d = load(DATA + f)
    fields = [len(bytes.fromhex(v)) for _, v in script_fields(d)]
    trees = []
    def find_trees(o):
        if isinstance(o, dict):
            for k, v in o.items():
                if k == "scriptTree": trees.extend(tree_leaves(v))
                else: find_trees(v)
        elif isinstance(o, list):
            for v in o: find_trees(v)
    find_trees(d)
    lens = [len(bytes.fromhex(l["script"])) for l in trees]
    assert sorted(lens) == sorted(fields), f
    print(f"  {f}: {len(lens)} tree scripts, lengths {hist(lens)}, max {max(lens)}, leaf versions {hist(l['leafVersion'] for l in trees)}")
    all360 += lens

print("== p2mr_spending.json witnesses, classified by the output spent")
sp = load(DATA + "p2mr_spending.json"); got = []
def add(name, wit, spk):
    kind, s, c, folds = split(wit, bytes.fromhex(spk))
    got.append((name, kind, None if s is None else len(s), folds))
for g in sp["scriptPathSpending"]:
    ws = tx_witnesses(g["auxiliary"]["fullySignedTx"])
    for e in g["inputSpending"]:
        i = e["given"]["txinIndex"]
        assert [x.hex() for x in ws[i]] == e["expected"]["witness"]
        add(e.get("comment", ""), ws[i], g["given"]["utxosSpent"][i]["scriptPubKey"])
nvalid = len(got)
for e in sp["invalidSpending"]:
    for i, w in enumerate(tx_witnesses(e["given"]["rawTx"])):
        add(e["id"], w, e["given"]["utxoSpent"]["scriptPubKey"])
for n in got[nvalid:]: print("   invalid row:", n)
wl = [n[2] for n in got if n[2] is not None]
print(f"  valid {nvalid}, invalid {len(got) - nvalid}, kinds {hist(n[1] for n in got)}, scripts {len(wl)}, lengths {hist(wl)}, commitment holds {hist(str(n[3]) for n in got)}")
all360 += wl
print(f"== BIP 360 total {len(all360)} scripts, max {max(all360)}, >=253: {sum(x >= 253 for x in all360)}, >=76: {sum(x >= 76 for x in all360)}")

print("== leaf 0xc2 file")
c2 = load(C2); rows = []
for n, t in enumerate(c2):
    spk = [R(bytes.fromhex(p)) for p in t["prevouts"]]
    spks = []
    for r in spk: r.take(8); spks.append(r.var()); assert r.i == len(r.b)
    for part in ("success", "failure"):
        if part in t:
            kind, s, c, folds = split([bytes.fromhex(x) for x in t[part]["witness"]], spks[t["index"]])
            rows.append((n, t["comment"], part, kind, None if s is None else len(s), folds, spks[t["index"]].hex()[:4], "P2MR" in t["flags"].split(",")))
print("  rows", len(c2), "witnesses", len(rows), "parts", hist(r[2] for r in rows), "kinds", hist(r[3] for r in rows))
m = [r for r in rows if r[3] == "p2mr"]
print("  p2mr rows", len({r[0] for r in m}), "witnesses", len(m), "lengths", hist(r[4] for r in m), "commitment holds", hist(str(r[5]) for r in m))
print("  rows named p2mr/", sum(t["comment"].startswith("p2mr/") for t in c2), "| named so but not a P2MR output:", [r[1] for r in rows if r[1].startswith("p2mr/") and r[3] != "p2mr"], "| P2MR output but not named so:", [r[1] for r in m if not r[1].startswith("p2mr/")])
other_v2 = [n for n, t in enumerate(c2) for p in t["prevouts"] if p[18:22] == "5220"]
print("  prevouts (any index) that are 5220..:", len(other_v2), "in rows", len(set(other_v2)))
big = [r for r in rows if r[4] is not None and r[4] >= 253]
print("  scripts >=253:", len(big), "kinds", hist(r[3] for r in big))
for r in big: print("    ", r[0], r[1], r[2], r[3], r[4], r[6])
print("  max script by kind", {k: max(r[4] for r in rows if r[3] == k and r[4] is not None) for k in ("p2mr", "p2tr")})

print("== whole checkout: files naming P2MR/BIP 360, or holding a 5220<32 bytes> output or a bc1z/tb1z address")
for dp, dn, fn in os.walk(ROOT):
    dn[:] = [x for x in dn if x != ".git"]
    for f in fn:
        p = os.path.join(dp, f)
        try: s = open(p, encoding="utf-8", errors="replace").read()
        except OSError: continue
        a = len(re.findall(r"p2mr|p2tsh|p2qrh|bip-?\s?0?360|pay-to-merkle-root", s, re.I))
        b = len(re.findall(r"(?<![0-9a-f])(?:[0-9a-f]{16}22)?5220[0-9a-f]{64}(?![0-9a-f])", s))
        c = len(re.findall(r"\b(?:bc|tb|bcrt)1z[02-9ac-hj-np-z]{20,}", s))
        d = len(re.findall(r"OP_2 (?:OP_PUSHBYTES_32|0x20|32)", s))
        if a or b or c or d: print(f"  {os.path.relpath(p, ROOT)}: names {a}, 5220 outputs {b}, addresses {c}, asm {d}")

print("== other files with witness version 2 outputs, and the BIP 341 vectors the BIP 360 text refers to")
seen = []
for t in load("bip-0460/consensus-test-vectors.json")["testCases"]:
    for w, p in zip(tx_witnesses(t["tx"]), t["prevouts"]):
        w = list(w)
        if len(w) > 1 and w[-1][:1] == b"\x50": w.pop()
        if len(w) > 1 and p["scriptPubKey"].startswith("5220"): seen.append((len(w[-2]), len(w[-1])))
print("  bip-0460/consensus-test-vectors.json (another proposal), (script, control block) lengths:", seen)
for f in ("bip-0460/wallet-test-vectors.json", "bip-0341/wallet-test-vectors.json"):
    print(f"  {f}: script lengths", hist(len(v) // 2 for k, v in script_fields(load(f)) if k.endswith("/script")))
for f in sys.argv[2:]:
    out = []
    d = json.load(open(f, encoding="utf-8"))
    for t in d:
        i = t.get("index", 0)
        r = R(bytes.fromhex(t["prevout"] if "prevout" in t else t["prevouts"][i])); r.take(8); spk = r.var()
        parts = [t[k]["witness"] for k in ("success", "failure") if k in t]
        ws = [[bytes.fromhex(x) for x in w] for w in parts] or [tx_witnesses(t["tx"])[i]]
        out += [(len(s), "%02x" % c[0], ok) for kind, s, c, ok in (split(w, spk) for w in ws) if kind == "p2mr" and s is not None and c]
    print(f"  outside this repository, {os.path.basename(f)}: {len(d)} rows, {len(out)} P2MR scripts, longest {max(x[0] for x in out)}, of 253 or more (length, control byte, commitment holds): {[x for x in out if x[0] >= 253]}")

print("== boundary")
for n in (75, 76, 252, 253, 65535, 65536): print("  ", n, cs(n).hex())
one = lambda n: bytes([n & 0xFF])
push = lambda n: bytes([n]) if n < 76 else (b"\x4c" + bytes([n]) if n < 256 else b"\x4d" + n.to_bytes(2, "little"))
for name, enc in (("compact_size", cs), ("one byte", one), ("push opcode", push)):
    print(f"   leaf hash of 252 / 253 x OP_1, {name}: {leaf(0xC0, b'Q' * 252, enc).hex()[:16]} / {leaf(0xC0, b'Q' * 253, enc).hex()[:16]}")
print("   all 204 lengths give one encoding under all three:", all(cs(n) == one(n) == push(n) for n in all360))
