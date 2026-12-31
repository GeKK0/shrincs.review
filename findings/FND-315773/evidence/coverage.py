#!/usr/bin/env python3
# Clean-room coverage table for the BIP 360 P2MR spending vectors (standard library only).
# Usage: python3 -I coverage.py <checkout of the bips repository at the pinned commit>
import json, sys, hashlib
U = sys.argv[1]
SP = U + "/bip-0360/ref-impl/common/tests/data/p2mr_spending.json"
C2 = U + "/bip-tapscript-c2/test-vectors.json"

def th(tag, b):
    t = hashlib.sha256(tag.encode()).digest()
    return hashlib.sha256(t + t + b).digest()

def cs(n):
    if n < 253: return bytes([n])
    if n < 0x10000: return b"\xfd" + n.to_bytes(2, "little")
    return b"\xfe" + n.to_bytes(4, "little")

class R:
    def __init__(s, b): s.b = b; s.p = 0
    def take(s, n):
        v = s.b[s.p:s.p+n]; assert len(v) == n; s.p += n; return v
    def u(s, n): return int.from_bytes(s.take(n), "little")
    def cs(s):
        x = s.u(1)
        return x if x < 253 else s.u({253: 2, 254: 4, 255: 8}[x])

def parse_tx(h):
    r = R(bytes.fromhex(h)); r.u(4)
    segwit = r.b[r.p] == 0 and r.b[r.p+1] == 1
    if segwit: r.take(2)
    nin = r.cs()
    for _ in range(nin): r.take(36); r.take(r.cs()); r.u(4)
    for _ in range(r.cs()): r.u(8); r.take(r.cs())
    wits = []
    if segwit:
        for _ in range(nin): wits.append([r.take(r.cs()) for _ in range(r.cs())])
    r.u(4); assert r.p == len(r.b)
    return wits

def root_of(script, control):
    k = th("TapLeaf", bytes([control[0] & 0xfe]) + cs(len(script)) + script)
    for j in range((len(control) - 1) // 32):
        e = control[1+32*j:33+32*j]
        k = th("TapBranch", k + e if k < e else e + k)
    return k

def classify(wit, spk):
    """Return the first Script Validation rule (BIP 360 lines 224-238) that the witness breaks, or 'structure ok'."""
    q = spk[2:]
    n = len(wit)
    if n < 2: return "L224 fewer than two elements", None
    last = wit[-1]
    if n == 2 and last[:1] == b"\x50": return "L225 two elements, last starts 0x50", None
    annex = None
    if n >= 3 and last[:1] == b"\x50": annex = last; wit = wit[:-1]
    s, c = wit[-2], wit[-1]
    info = dict(n=n, annex=None if annex is None else len(annex), slen=len(s), clen=len(c),
                c0=c[0] if c else None, stack=len(wit) - 2)
    if len(c) < 1 or (len(c) - 1) % 32 or (len(c) - 1) // 32 > 128: return "L229 control length not 1+32m, m<=128", info
    info["m"] = (len(c) - 1) // 32
    if not c[0] & 1: return "L230 last bit of c[0] is 0", info
    if root_of(s, c) != q: return "L238 q != r", info
    return "structure ok", info

rows = []
d = json.load(open(SP))
for gi, g in enumerate(d["scriptPathSpending"]):
    wits = parse_tx(g["auxiliary"]["fullySignedTx"])
    for i, inp in enumerate(g["inputSpending"]):
        idx = inp["given"]["txinIndex"]
        spk = bytes.fromhex(g["given"]["utxosSpent"][idx]["scriptPubKey"])
        w = [bytes.fromhex(x) for x in inp["expected"]["witness"]]
        assert w == wits[idx], "witness list differs from fullySignedTx"
        rows.append(("spending valid %d.%d" % (gi, i), "valid", spk, w, inp.get("comment", "")))
for v in d["invalidSpending"]:
    wits = parse_tx(v["given"]["rawTx"])
    assert len(wits) <= 1
    spk = bytes.fromhex(v["given"]["utxoSpent"]["scriptPubKey"])
    # a transaction serialized without the witness marker has an empty witness for its one input
    rows.append(("spending invalid " + v["id"], "invalid: " + v["expected"]["error"], spk, wits[0] if wits else [], v.get("comment", "")))
c2 = json.load(open(C2))
nc2 = 0
for ri, row in enumerate(c2):
    r = R(bytes.fromhex(row["prevouts"][row["index"]])); r.u(8); spk = r.take(r.cs())
    if not (len(spk) == 34 and spk[:2] == b"\x52\x20"): continue
    nc2 += 1
    for side in ("success", "failure"):
        if side in row:
            w = [bytes.fromhex(x) for x in row[side]["witness"]]
            rows.append(("c2 row %d %s" % (ri, side), "valid" if side == "success" else "invalid", spk, w, row["comment"]))

print("p2mr_spending.json: %d valid inputs, %d invalidSpending rows; test-vectors.json: %d of %d rows spend a 34-byte version 2 output"
      % (sum(len(g["inputSpending"]) for g in d["scriptPathSpending"]), len(d["invalidSpending"]), nc2, len(c2)))
print()
print("%-58s %-9s %-40s n annex slen clen m   c0   stack" % ("row", "expect", "first structural rule broken"))
from collections import Counter
tab = Counter(); ms = Counter(); c0s = Counter(); clens = Counter(); ns = Counter(); rules = Counter()
for name, exp, spk, w, com in rows:
    rule, info = classify(w, spk)
    i = info or {}
    src = "spending" if name.startswith("spending") else "c2"
    e = "valid" if exp == "valid" else "invalid"
    if src == "spending":
        print("%-58s %-9s %-40s %d %-5s %-4s %-4s %-3s %-4s %s   | %s" % (name[:58], e, rule, len(w), i.get("annex"), i.get("slen"),
              i.get("clen"), i.get("m"), ("0x%02x" % i["c0"]) if i.get("c0") is not None else None, i.get("stack"), exp if e == "invalid" else ""))
    rules[(src, e, rule)] += 1
    if info:
        clens[(src, e, info["clen"])] += 1
        c0s[(src, e, info["c0"])] += 1
        ns[(src, e, info["n"], info["annex"] is not None)] += 1
print()
print("== first structural rule broken, by file and expectation ==")
for k in sorted(rules): print("  %-9s %-8s %-40s %d" % (k[0], k[1], k[2], rules[k]))
print("== control block lengths (bytes) ==")
for k in sorted(clens): print("  %-9s %-8s clen=%-5d m=%-8s %d" % (k[0], k[1], k[2], ((k[2]-1)/32 if k[2] else "-"), clens[k]))
print("== control byte c[0] ==")
for k in sorted(c0s, key=str): print("  %-9s %-8s c0=%s %d" % (k[0], k[1], ("0x%02x" % k[2]) if k[2] is not None else None, c0s[k]))
print("== witness element count, annex present ==")
for k in sorted(ns): print("  %-9s %-8s n=%-3d annex=%-5s %d" % (k[0], k[1], k[2], k[3], ns[k]))

# ---- decisive check: do the rows distinguish a verifier that accepts a non-0xc0 leaf before the structural rules? ----
def lenient(wit, spk):
    """Same as classify, except that a leaf version other than 0xc0 is accepted before L229, L230 and L238 are checked."""
    n = len(wit)
    if n < 2: return "L224 fewer than two elements"
    if n == 2 and wit[-1][:1] == b"\x50": return "L225 two elements, last starts 0x50"
    if n >= 3 and wit[-1][:1] == b"\x50": wit = wit[:-1]
    c = wit[-1]
    if len(c) >= 1 and (c[0] & 0xfe) != 0xc0: return "accepted: non-0xc0 leaf, no structural check"
    return classify(wit, spk)[0]

print()
print("== p2mr_spending.json: strict reading of lines 224-238 against the lenient model ==")
differ = 0; inv_with_c = []; non_c0 = []
for name, exp, spk, w, com in rows:
    if not name.startswith("spending"): continue
    strict, info = classify(w, spk)
    len_ = lenient(w, spk)
    s_ok = strict == "structure ok"; l_ok = len_ == "structure ok" or len_.startswith("accepted")
    if s_ok != l_ok: differ += 1
    if exp != "valid" and info is not None: inv_with_c.append((name, info["c0"], info["slen"]))
    if info is not None and info["c0"] is not None and (info["c0"] & 0xfe) != 0xc0: non_c0.append((name, exp, strict, info["c0"], info["m"], info["n"]))
print("rows on which the two models reach a different structural verdict: %d of %d" % (differ, sum(1 for r in rows if r[0].startswith("spending"))))
print("failing rows with a script and a control block element: %d; control bytes %s; script lengths %s" % (
    len(inv_with_c), sorted(set("empty" if c is None else "0x%02x" % c for _, c, _ in inv_with_c)), sorted(set(s for _, _, s in inv_with_c))))
print("rows whose leaf version c[0] & 0xfe is not 0xc0:")
for r in non_c0: print("   %s expect=%s strict=%s c0=0x%02x m=%s elements=%d" % r)
assert differ == 0
assert all(c is None or (c & 0xfe) == 0xc0 for _, c, _ in inv_with_c)
assert len(non_c0) == 2 and all(r[1] == "valid" and r[2] == "structure ok" and r[3] == 0xfb for r in non_c0)

print()
print("== three witnesses derived from the valid 0xfa row 'spending valid 2.0' (not in the file) ==")
name, exp, spk, w, com = [r for r in rows if r[0] == "spending valid 2.0"][0]
s, c = w[-2], w[-1]
derived = [("control byte 0xfb -> 0xfa (low bit cleared)", [s, bytes([c[0] & 0xfe]) + c[1:]]),
           ("one bit of the Merkle path flipped", [s, c[:1] + bytes([c[1] ^ 1]) + c[2:]]),
           ("one byte appended to the control block (34 bytes)", [s, c + b"\x00"])]
assert root_of(s, bytes([c[0] & 0xfe]) + c[1:]) == spk[2:]   # clearing the low bit leaves the root unchanged
for label, wit in derived:
    st = classify(wit, spk)[0]; le = lenient(wit, spk)
    print("   %-52s strict: %-40s lenient: %s" % (label, st, le))
    assert st != "structure ok" and le.startswith("accepted")
print("the strict reading rejects all three; the lenient model accepts all three; no row of the file is one of them")

print()
print("== test-vectors.json rows that spend a version 2 output ==")
c2rows = [(n, e, classify(w, spk)) for n, e, spk, w, com in rows if n.startswith("c2")]
print("rows: %d; control bytes: %s; structural verdicts: %s" % (len(c2rows), sorted(set("0x%02x" % i["c0"] for _, _, (r, i) in c2rows)), sorted(set(r for _, _, (r, i) in c2rows))))

print()
print("== control block size on the wire (the task's own question) ==")
for m in (0, 1, 2, 7, 8, 128):
    L = 1 + 32 * m
    print("   m=%-3d control block %4d bytes, length prefix %d byte(s), serialized %4d" % (m, L, len(cs(L)), L + len(cs(L))))
assert (1 + 32*8 + len(cs(1 + 32*8))) - (1 + 32*7 + len(cs(1 + 32*7))) == 34
print("   step from m=7 to m=8: +34 bytes (32 for the path element, 2 for the prefix); every other step: +32")
sp = [i for n, e, spk, w, com in rows if n.startswith("spending") for i in [classify(w, spk)[1]] if i]
print("   control block lengths present in p2mr_spending.json: %s (none of 225 or 257 bytes)" % sorted(set(i["clen"] for i in sp)))
assert 225 not in set(i["clen"] for i in sp) and 257 not in set(i["clen"] for i in sp)

print()
print("== do the low-bit row and the 4129-byte row break only their own rule? ==")
for name, exp, spk, w, com in rows:
    if name.endswith("p2mr_spend_control_byte_low_bit_zero") or name.endswith("p2mr_spend_control_block_too_deep"):
        s, c = w[-2], w[-1]
        ok = root_of(s, c) == spk[2:]
        print("   %-55s control block %d bytes, last bit %d, recomputed root equals the witness program: %s" % (name[17:], len(c), c[0] & 1, ok))
        assert ok

print()
print("== shape of the 34-byte scripts in the failing rows of p2mr_spending.json ==")
shapes = Counter()
for name, exp, spk, w, com in rows:
    if name.startswith("spending invalid") and len(w) >= 2 and not (len(w) == 2 and w[-1][:1] == b"\x50"):
        s = w[-2]
        shapes[(len(s), s[0] == 0x20 and s[-1] == 0xac)] += 1
print("   (script length, is <32-byte push> OP_CHECKSIG): count ->", dict(shapes))
assert dict(shapes) == {(34, True): 8}
