#!/usr/bin/env python3
"""Replay the scripts of bip-tapscript-c2/test-vectors.json under a small model and count what they distinguish.

usage: python3 -I check_c2_vector_mutants.py <checkout of bitcoin-hashstone/bips at 621d3bb8>

Clean-room, standard library only; reads the vector file as data and runs no upstream code.

The model implements the script rules of bip-tapscript-c2.md for the opcodes the rows contain. It does not verify
signatures or control blocks. For a row that Bitcoin Core rejects for its signature, its hash type, its signature
size or its control block, the recorded error is taken as given (the row is counted as "outside the model").
A non-empty signature in every other row is taken as satisfied, which the row's own recorded result requires.
"""
import hashlib, json, sys
from collections import Counter

rows = json.load(open(sys.argv[1] + "/bip-tapscript-c2/test-vectors.json"))
OUTSIDE = ("Invalid SHRINCS", "Invalid P-521", "Invalid Schnorr", "Witness program hash mismatch")
ERR = {
    "push": "Push value size limit exceeded", "stack": "Operation not valid with the current stack size",
    "num": "Script number overflowed or is non-minimally encoded", "budget": "Too much signature validation relative to witness weight",
    "emptykey": "Empty public key in tapscript", "csv": "Script failed an OP_CHECKSIGVERIFY operation",
    "eqv": "Script failed an OP_EQUALVERIFY operation", "verify": "Script failed an OP_VERIFY operation",
    "multisig": "OP_CHECKMULTISIG(VERIFY) is not available in tapscript", "minif": "OP_IF/NOTIF argument must be minimal in tapscript",
    "size": "Stack size limit exceeded", "false": "Script evaluated without error but finished with a false/empty top stack element",
    "clean": "(clean stack)", "op": "(other opcode)", "decode": "(push past the end)",
}
SUCCESS = {80, 98, *range(126, 130), *range(131, 135), 137, 138, 141, 142, *range(149, 154), *range(187, 255)}


class Fail(Exception):
    pass


def csize(n):
    return 1 if n < 253 else 3 if n < 65536 else 5


def truth(e):
    return any(e[:-1]) or (len(e) > 0 and e[-1] not in (0, 0x80))


def enc(n):
    if n == 0:
        return b""
    a, r = abs(n), bytearray()
    while a:
        r.append(a & 255); a >>= 8
    if r[-1] & 0x80:
        r.append(0x80 if n < 0 else 0)
    elif n < 0:
        r[-1] |= 0x80
    return bytes(r)


def decode(script):
    i, out = 0, []
    while i < len(script):
        op = script[i]; i += 1
        if op in SUCCESS:
            return None                      # OP_SUCCESSx: valid, nothing below applies
        data = None
        if 1 <= op <= 78:
            n = op
            if op > 75:
                k = {76: 1, 77: 2, 78: 4}[op]
                n = int.from_bytes(script[i:i + k], "little"); i += k
            data = script[i:i + n]; i += n
            if len(data) != n or i > len(script):
                raise Fail("decode")
        out.append((op, data))
    return out


def run(ops, stack, budget, limit, m):
    """m: the mutant's settings; {} is the specification."""
    st, alt, cond = list(stack), [], []
    maxnum = m.get("maxnum", 4)
    false = m.get("checksig_false", b"")

    def need(n):
        if len(st) < n:
            raise Fail("stack")

    def num(e, site):
        seen["operand", site, len(e)] += 1
        if len(e) > (m.get("addnum", 4) if site == "OP_CHECKSIGADD" else maxnum):
            raise Fail("num")
        if not e:
            return 0
        v = int.from_bytes(e, "little")
        return -(v & ~(0x80 << 8 * (len(e) - 1))) if e[-1] & 0x80 else v

    def check(sig, pk):
        nonlocal budget
        if not pk:
            raise Fail("emptykey")
        if not sig:
            return False
        if limit == 6000:
            budget -= {48: 750 if sig[0] == 255 else 160, 66: 201}.get(len(pk), 50)
        else:
            budget -= 50
        if budget < 0:
            raise Fail("budget")
        return True

    for pos, (op, data) in enumerate(ops):
        live = all(cond)
        if data is not None:
            if len(data) > limit:
                raise Fail("push")
            if live:
                st.append(data)
        elif op in (0xAE, 0xAF) and live:
            raise Fail("multisig")
        elif op == 0x63:
            v = False
            if live:
                need(1); e = st.pop()
                if e not in (b"", b"\x01"):
                    raise Fail("minif")
                v = e == b"\x01"
            cond.append(v)
        elif op == 0x68:
            cond.pop()
        elif not live:
            pass
        elif op == 0:
            st.append(b"")
        elif 0x51 <= op <= 0x60:
            st.append(bytes([op - 0x50]))
        elif op in (0x61, 0xAB):
            pass
        elif op == 0x69:
            need(1)
            if not truth(st.pop()):
                raise Fail("verify")
        elif op == 0x6B:
            need(1); alt.append(st.pop())
        elif op == 0x6C:
            st.append(alt.pop())
        elif op == 0x6D:
            need(2); del st[-2:]
        elif op == 0x6E:
            need(2); st += st[-2:]
        elif op == 0x6F:
            need(3); st += st[-3:]
        elif op == 0x70:
            need(4); st += st[-4:-2]
        elif op == 0x71:
            need(6); x = st[-6:-4]; del st[-6:-4]; st += x
        elif op == 0x72:
            need(4); st[-4:] = st[-2:] + st[-4:-2]
        elif op == 0x73:
            need(1)
            if truth(st[-1]):
                st.append(st[-1])
        elif op == 0x74:
            st.append(enc(len(st)))
        elif op == 0x75:
            need(1); st.pop()
        elif op == 0x76:
            need(1); st.append(st[-1])
        elif op == 0x77:
            need(2); del st[-2]
        elif op == 0x78:
            need(2); st.append(st[-2])
        elif op in (0x79, 0x7A):
            need(2); n = num(st.pop(), "OP_PICK/OP_ROLL"); need(n + 1)
            e = st[-1 - n]
            if op == 0x7A:
                del st[-1 - n]
            st.append(e)
        elif op == 0x7B:
            need(3); st.append(st.pop(-3))
        elif op == 0x7C:
            need(2); st.append(st.pop(-2))
        elif op == 0x7D:
            need(2); st.insert(-2, st[-1])
        elif op == 0x82:
            need(1); st.append(enc(len(st[-1])))
        elif op in (0x87, 0x88):
            need(2); r = st.pop() == st.pop()
            if op == 0x87:
                st.append(b"\x01" if r else b"")
            elif not r:
                raise Fail("eqv")
        elif op == 0x91:
            need(1); st.append(enc(int(num(st.pop(), "OP_NOT") == 0)))
        elif op == 0x9C:
            need(2); b, a = num(st.pop(), "OP_NUMEQUAL"), num(st.pop(), "OP_NUMEQUAL"); st.append(enc(int(a == b)))
        elif op in (0xA6, 0xA7, 0xA8, 0xA9, 0xAA):
            need(1); e = st.pop(); h = hashlib.sha256(e).digest()
            st.append({0xA6: lambda: hashlib.new("ripemd160", e).digest(), 0xA7: lambda: hashlib.sha1(e).digest(),
                       0xA8: lambda: h, 0xA9: lambda: hashlib.new("ripemd160", h).digest(),
                       0xAA: lambda: hashlib.sha256(h).digest()}[op]())
        elif op in (0xAC, 0xAD):
            need(2); pk, sig = st.pop(), st.pop(); r = check(sig, pk)
            if op == 0xAC:
                st.append(b"\x01" if r else false)
                nxt = "end of script" if pos + 1 == len(ops) else hex(ops[pos + 1][0]) if ops[pos + 1][1] is None else "push"
                seen["checksig", r, nxt] += 1
                if not r:
                    where.setdefault(nxt, []).append((rowno, hex(leafver)))
            elif not r:
                raise Fail("csv")
        elif op == 0xBA:
            need(3); pk, n, sig = st.pop(), num(st.pop(), "OP_CHECKSIGADD"), st.pop()
            st.append(enc(n + check(sig, pk)))
        else:
            raise Fail("op")
        if len(st) + len(alt) > 1000:
            raise Fail("size")
    if len(st) != 1:
        raise Fail("clean")
    if not truth(st[0]):
        raise Fail("false")


def result(x, m):
    w = [bytes.fromhex(e) for e in (x.get("success") or x["failure"])["witness"]]
    budget = 50 + csize(len(w)) + sum(csize(len(e)) + len(e) for e in w)
    if len(w) >= 2 and w[-1][:1] == b"\x50":
        w.pop()
    *stack, script, cb = w
    global rowno, leafver
    rowno, leafver = rows.index(x), cb[0] & 0xFE
    leaf, flags = cb[0] & 0xFE, x["flags"].split(",")
    if leaf not in (0xC0, 0xC2) or (leaf == 0xC2 and "TAPSCRIPT_C2" not in flags):
        return "valid"
    limit = 6000 if leaf == 0xC2 else 520
    try:
        ops = decode(script)
        if ops is None:
            return "valid"
        if len(stack) > 1000:
            raise Fail("size")
        if any(len(e) > limit for e in stack):
            raise Fail("push")
        run(ops, stack, budget, limit, m)
        return "valid"
    except Fail as f:
        return ERR[f.args[0]]


def compare(name, m):
    global seen, where
    seen = Counter(); where = {}; same = 0; diff = []; outside = 0
    for i, x in enumerate(rows):
        want = "valid" if "success" in x else x["error"]
        if want.startswith(OUTSIDE):
            outside += 1
            continue
        got = result(x, m)
        if got == want:
            same += 1
        else:
            diff.append((i, want, got))
    print(f"{name}: {same} rows as recorded, {len(diff)} different {diff[:4]}, {outside} outside the model")
    return seen


print("rows", len(rows), "valid", sum("success" in x for x in rows), "invalid", sum("failure" in x for x in rows))
spec = compare("specification", {})
print("unsatisfied OP_CHECKSIG, rows (0-based) and leaf version by next opcode:", where)
compare("mutant A, unsatisfied OP_CHECKSIG pushes 00", {"checksig_false": b"\x00"})
compare("mutant B, unsatisfied OP_CHECKSIG pushes 80", {"checksig_false": b"\x80"})
compare("mutant C, no size limit on number operands except OP_CHECKSIGADD", {"maxnum": 6000})
print("control, unsatisfied OP_CHECKSIG pushes 01 (must differ):")
compare("  control", {"checksig_false": b"\x01"})
compare("mutant D, OP_CHECKSIGADD reads numbers of any size too (must differ)", {"maxnum": 6000, "addnum": 6000})
out = [i for i, x in enumerate(rows) if x.get("error", "").startswith(OUTSIDE)]
empty = [i for i in out if "" in rows[i]["failure"]["witness"]]
print("rows outside the model that hold an empty witness element (a possible unsatisfied check):", empty)


def ops_of(x):
    w = [bytes.fromhex(e) for e in (x.get("success") or x["failure"])["witness"]]
    if len(w) >= 2 and w[-1][:1] == b"\x50":
        w.pop()
    return [op for op, data in decode(w[-2]) or []]


print("  of these rows, scripts with OP_0:", [i for i in out if 0 in ops_of(rows[i])],
      "; with more than one signature opcode:", [i for i in out if sum(o in (0xAC, 0xAD, 0xBA) for o in ops_of(rows[i])) > 1],
      "; opcodes before the first one:", sorted({hex(o) for i in out for o in ops_of(rows[i])[:min(k for k, o in enumerate(ops_of(rows[i])) if o in (0xAC, 0xAD, 0xBA))]}))
print("rows whose flags name both timelock rules:", sum("CHECKLOCKTIMEVERIFY" in x["flags"] and "CHECKSEQUENCEVERIFY" in x["flags"] for x in rows),
      "; rows whose flags name MINIMALDATA:", sum("MINIMALDATA" in x["flags"] for x in rows))
print("OP_CHECKSIG results by (satisfied, next opcode):")
for k, v in sorted((k[1:], v) for k, v in spec.items() if k[0] == "checksig"):
    print("  ", k, v)
print("number operands by (opcode, length in bytes):")
for k, v in sorted((k[1:], v) for k, v in spec.items() if k[0] == "operand"):
    print("  ", k, v)

# Opcode census over every script, executed or not, up to an OP_SUCCESSx.
census, tx = Counter(), Counter()
for x in rows:
    w = [bytes.fromhex(e) for e in (x.get("success") or x["failure"])["witness"]]
    if len(w) >= 2 and w[-1][:1] == b"\x50":
        w.pop()
    try:
        for op, data in decode(w[-2]) or []:
            if data is None:
                census[op] += 1
    except Fail:
        census["undecodable"] += 1
    raw = bytes.fromhex(x["tx"])
    nseq = [raw[5 + 41 * k + 37:5 + 41 * k + 41].hex() for k in range(raw[4])]   # every scriptSig in tx is empty
    assert all(raw[5 + 41 * k + 36] == 0 for k in range(raw[4]))
    tx["nSequence values", tuple(sorted(set(nseq)))] += 1
    tx["version", int.from_bytes(raw[:4], "little"), "locktime", int.from_bytes(raw[-4:], "little")] += 1
print("OP_IF", census[0x63], "OP_NOTIF", census[0x64], "OP_IFDUP", census[0x73], "OP_SIZE", census[0x82])
print("OP_CHECKLOCKTIMEVERIFY", census[0xB1], "OP_CHECKSEQUENCEVERIFY", census[0xB2], "undecodable", census["undecodable"])
print("arithmetic opcodes present", sorted(hex(o) for o in census if isinstance(o, int) and 0x8B <= o <= 0xA5))
print("transactions", dict(tx))

# Rows that would tell the mutants apart: script opcodes, initial stack (48-byte key, empty signature).
def verdict(ops, stack, m):
    global rowno, leafver
    rowno, leafver = None, 0xC2
    try:
        run(ops, stack, 10000, 6000, m)
        return "valid"
    except Fail as f:
        return ERR[f.args[0]]


key = (48, bytes(range(48)))
for name, ops, stack in (("<pk> OP_CHECKSIG OP_0 OP_EQUAL, empty signature", [key, (0xAC, None), (0, None), (0x87, None)], [b""]),
                         ("<pk> OP_CHECKSIG OP_IF OP_ENDIF OP_1, empty signature", [key, (0xAC, None), (0x63, None), (0x68, None), (0x51, None)], [b""]),
                         ("OP_NOT OP_NOT on the 5-byte number 0100000001", [(0x91, None), (0x91, None)], [bytes.fromhex("0100000001")])):
    print("proposed:", name)
    for mn, m in (("specification", {}), ("mutant A", {"checksig_false": b"\x00"}), ("mutant B", {"checksig_false": b"\x80"}), ("mutant C", {"maxnum": 6000})):
        print("  ", mn, "->", verdict(ops, stack, m))
