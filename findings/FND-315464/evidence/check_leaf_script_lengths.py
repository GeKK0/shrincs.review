#!/usr/bin/env python3
"""Clean-room check (python3 -I, standard library only).

Usage: python3 -I check_leaf_script_lengths.py <path to a checkout of bitcoin-hashstone/bips at 621d3bb8>

Reads the three BIP 360 vector files and bip-tapscript-c2/test-vectors.json as data and reports the
length of every P2MR leaf script, to show that no P2MR vector has a leaf script of 253 bytes or more
(where compact_size(size of s) in the tapleaf hash becomes three bytes), and that for every length
present three different length encodings give the same byte.
"""
import hashlib
import json
import sys

ROOT = sys.argv[1]
DATA = ROOT + "/bip-0360/ref-impl/common/tests/data/"


def tagged(tag, data):
    t = hashlib.sha256(tag.encode()).digest()
    return hashlib.sha256(t + t + data).digest()


def compact_size(n):  # the encoding BIP 360 names in Script Validation
    if n < 253:
        return bytes([n])
    if n <= 0xFFFF:
        return b"\xfd" + n.to_bytes(2, "little")
    return b"\xfe" + n.to_bytes(4, "little")


def one_byte(n):  # wrong encoder 1: always a single byte
    return bytes([n & 0xFF])


def push_prefix(n):  # wrong encoder 2: the Script push opcode for n bytes
    if n < 76:
        return bytes([n])
    if n <= 0xFF:
        return b"\x4c" + bytes([n])
    return b"\x4d" + n.to_bytes(2, "little")


def leaf_hash(version, script, enc):
    return tagged("TapLeaf", bytes([version & 0xFE]) + enc(len(script)) + script)


def read_cs(b, o):
    n = b[o]
    o += 1
    if n < 253:
        return n, o
    if n == 253:
        return int.from_bytes(b[o:o + 2], "little"), o + 2
    if n == 254:
        return int.from_bytes(b[o:o + 4], "little"), o + 4
    return int.from_bytes(b[o:o + 8], "little"), o + 8


def witnesses(raw_hex):
    b = bytes.fromhex(raw_hex)
    segwit = b[4] == 0 and b[5] == 1
    o = 6 if segwit else 4
    nin, o = read_cs(b, o)
    for _ in range(nin):
        o += 36
        n, o = read_cs(b, o)
        o += n + 4
    nout, o = read_cs(b, o)
    for _ in range(nout):
        o += 8
        n, o = read_cs(b, o)
        o += n
    out = []
    if segwit:
        for _ in range(nin):
            cnt, o = read_cs(b, o)
            w = []
            for _ in range(cnt):
                n, o = read_cs(b, o)
                w.append(b[o:o + n])
                o += n
            out.append(w)
    return out


def tree_leaves(t, acc):
    if isinstance(t, dict):
        acc.append((t["leafVersion"], bytes.fromhex(t["script"])))
    elif isinstance(t, list):
        for x in t:
            tree_leaves(x, acc)


def witness_script(w, min_for_annex):
    w = list(w)
    if len(w) >= min_for_annex and len(w[-1]) > 0 and w[-1][0] == 0x50:
        w.pop()
    return w[-2] if len(w) >= 2 else None


all_lengths = []
hash_checks = 0

for name in ("p2mr_construction.json", "p2mr_pqc_construction.json"):
    lens = []
    for v in json.load(open(DATA + name))["test_vectors"]:
        leaves = []
        tree_leaves(v["given"].get("scriptTree"), leaves)
        expect = v.get("intermediary", {}).get("leafHashes") or []
        for i, (ver, s) in enumerate(leaves):
            lens.append(len(s))
            if i < len(expect):
                assert leaf_hash(ver, s, compact_size).hex() == expect[i], (name, v["id"], i)
                hash_checks += 1
    print("%s: %d leaf scripts, lengths %s, longest %d" % (name, len(lens), sorted(set(lens)), max(lens)))
    all_lengths += lens

sp = json.load(open(DATA + "p2mr_spending.json"))
lens = []
wlens = []
for g in sp["scriptPathSpending"]:
    for inp in g["inputSpending"]:
        leaves = []
        tree_leaves(inp["given"]["scriptTree"], leaves)
        lens += [len(s) for _, s in leaves]
        chosen = [x for x in leaves]
        got = set(leaf_hash(ver, s, compact_size).hex() for ver, s in leaves)
        assert inp["intermediary"]["leafHash"] in got, inp["comment"]
        hash_checks += 1
    for w in witnesses(g["auxiliary"]["fullySignedTx"]):
        s = witness_script(w, 3)
        if s is not None:
            wlens.append(len(s))
for v in sp["invalidSpending"]:
    for w in witnesses(v["given"]["rawTx"]):
        s = witness_script(w, 3)
        if s is not None:
            wlens.append(len(s))
print("p2mr_spending.json: %d leaf scripts in the declared trees, lengths %s, longest %d" % (len(lens), sorted(set(lens)), max(lens)))
print("p2mr_spending.json: %d scripts revealed in transaction witnesses (valid and invalid rows), lengths %s, longest %d" % (len(wlens), sorted(set(wlens)), max(wlens)))
all_lengths += lens + wlens

print("leaf hashes recomputed with compact_size and equal to the file's value: %d" % hash_checks)
print("BIP 360 vector files together: %d scripts, longest %d, of 253 bytes or more: %d, of 76 bytes or more: %d"
      % (len(all_lengths), max(all_lengths), sum(1 for n in all_lengths if n >= 253), sum(1 for n in all_lengths if n >= 76)))

same = all(compact_size(n) == one_byte(n) == push_prefix(n) for n in set(all_lengths))
print("for every script length present, compact_size, a single length byte and the Script push opcode are the same byte: %s" % same)
for n in (75, 76, 252, 253):
    print("  length %3d: compact_size %-6s single byte %-2s push opcode %s" % (n, compact_size(n).hex(), one_byte(n).hex(), push_prefix(n).hex()))
s253 = bytes([0x51]) * 253
a = leaf_hash(0xC0, s253, compact_size).hex()
b = leaf_hash(0xC0, s253, one_byte).hex()
c = leaf_hash(0xC0, s253, push_prefix).hex()
print("tapleaf hash of a 253-byte script of OP_1 bytes, leaf version 0xc0:")
print("  compact_size (as specified): %s" % a)
print("  single length byte:          %s" % b)
print("  Script push opcode:          %s" % c)
assert len({a, b, c}) == 3

rows = json.load(open(ROOT + "/bip-tapscript-c2/test-vectors.json"))
p2mr_lens = []
p2mr_rows = set()
p2tr_big = 0
other_big = 0
for r in rows:
    prevouts = r["prevouts"]
    po = bytes.fromhex(prevouts[int(r["index"])])
    n, o = read_cs(po, 8)
    spk = po[o:o + n]
    for key in ("success", "failure"):
        if key not in r:
            continue
        w = [bytes.fromhex(x) for x in r[key]["witness"]]
        is_p2mr = len(spk) == 34 and spk[:2] == b"\x52\x20"
        is_p2tr = len(spk) == 34 and spk[:2] == b"\x51\x20"
        s = witness_script(w, 3 if is_p2mr else 2)
        if s is None:
            continue
        if is_p2mr:
            p2mr_lens.append(len(s))
            p2mr_rows.add(id(r))
        elif len(s) >= 253:
            if is_p2tr:
                p2tr_big += 1
            else:
                other_big += 1
print("bip-tapscript-c2/test-vectors.json: %d rows; rows spending a witness version 2 (P2MR) output: %d, with %d witnesses, longest script %d, of 253 bytes or more: %d"
      % (len(rows), len(p2mr_rows), len(p2mr_lens), max(p2mr_lens), sum(1 for n in p2mr_lens if n >= 253)))
print("bip-tapscript-c2/test-vectors.json: witnesses with a script of 253 bytes or more spending a witness version 1 (Taproot) output: %d; spending any other output: %d" % (p2tr_big, other_big))

assert max(all_lengths) < 76 and same
assert sum(1 for n in p2mr_lens if n >= 253) == 0
print("RESULT: no P2MR vector at this commit has a leaf script of 253 bytes or more")
