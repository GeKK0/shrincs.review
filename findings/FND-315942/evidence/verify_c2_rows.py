#!/usr/bin/env python3
# Independent verifier check (clean room, standard library; run with python3 -I).
# Usage: python3 -I verify_c2_rows.py <checkout of bitcoin-hashstone/bips at 621d3bb8>
# Reads bip-tapscript-c2/test-vectors.json as data. For each row it decodes the witness
# of the spent input, takes the leaf script and leaf version, and runs a small stack model
# in which a signature check with an empty signature is "unsatisfied" and any other
# signature is taken as satisfied (an over-approximation: more scripts run further).
# It reports (1) every opcode that consumes the element an unsatisfied OP_CHECKSIG pushed,
# and (2) every timelock opcode in any script and the length of every number operand read.
import json, sys, hashlib, collections, os

path = os.path.join(sys.argv[1], "bip-tapscript-c2", "test-vectors.json")
raw = open(path, "rb").read()
print("vector file sha256", hashlib.sha256(raw).hexdigest(), "git blob",
      hashlib.sha1(b"blob %d\0" % len(raw) + raw).hexdigest())
rows = json.loads(raw)
print("rows", len(rows))

NAMES = {0x00:"OP_0",0x4f:"OP_1NEGATE",0x61:"OP_NOP",0x63:"OP_IF",0x64:"OP_NOTIF",0x67:"OP_ELSE",
0x68:"OP_ENDIF",0x69:"OP_VERIFY",0x6a:"OP_RETURN",0x6b:"OP_TOALTSTACK",0x6c:"OP_FROMALTSTACK",
0x6d:"OP_2DROP",0x6e:"OP_2DUP",0x6f:"OP_3DUP",0x70:"OP_2OVER",0x71:"OP_2ROT",0x72:"OP_2SWAP",
0x73:"OP_IFDUP",0x74:"OP_DEPTH",0x75:"OP_DROP",0x76:"OP_DUP",0x77:"OP_NIP",0x78:"OP_OVER",
0x79:"OP_PICK",0x7a:"OP_ROLL",0x7b:"OP_ROT",0x7c:"OP_SWAP",0x7d:"OP_TUCK",0x82:"OP_SIZE",
0x87:"OP_EQUAL",0x88:"OP_EQUALVERIFY",0x8b:"OP_1ADD",0x8c:"OP_1SUB",0x8f:"OP_NEGATE",0x90:"OP_ABS",
0x91:"OP_NOT",0x92:"OP_0NOTEQUAL",0x93:"OP_ADD",0x94:"OP_SUB",0x9a:"OP_BOOLAND",0x9b:"OP_BOOLOR",
0x9c:"OP_NUMEQUAL",0x9d:"OP_NUMEQUALVERIFY",0x9e:"OP_NUMNOTEQUAL",0x9f:"OP_LESSTHAN",
0xa0:"OP_GREATERTHAN",0xa1:"OP_LESSTHANOREQUAL",0xa2:"OP_GREATERTHANOREQUAL",0xa3:"OP_MIN",
0xa4:"OP_MAX",0xa5:"OP_WITHIN",0xa6:"OP_RIPEMD160",0xa7:"OP_SHA1",0xa8:"OP_SHA256",
0xa9:"OP_HASH160",0xaa:"OP_HASH256",0xab:"OP_CODESEPARATOR",0xac:"OP_CHECKSIG",
0xad:"OP_CHECKSIGVERIFY",0xae:"OP_CHECKMULTISIG",0xaf:"OP_CHECKMULTISIGVERIFY",0xb0:"OP_NOP1",
0xb1:"OP_CHECKLOCKTIMEVERIFY",0xb2:"OP_CHECKSEQUENCEVERIFY",0xba:"OP_CHECKSIGADD"}
for i in range(1, 17): NAMES[0x50 + i] = "OP_%d" % i
def is_success(op):
    return op in (80, 98) or 126 <= op <= 129 or 131 <= op <= 134 or op in (137, 138, 141, 142) \
        or 149 <= op <= 153 or 187 <= op <= 254
def name(op):
    if 1 <= op <= 0x4e: return "PUSH"
    if is_success(op): return "OP_SUCCESS%d" % op
    return NAMES.get(op, "OP_0x%02x" % op)

class El:
    __slots__ = ("b", "t")
    def __init__(self, b, t=None): self.b = bytes(b); self.t = t
def num(b):
    if not b: return 0
    v = int.from_bytes(b, "little")
    if b[-1] & 0x80: v = -(v & ~(0x80 << (8 * (len(b) - 1))))
    return v
def enc(n):
    if n == 0: return b""
    a = abs(n); out = bytearray()
    while a: out.append(a & 0xff); a >>= 8
    if out[-1] & 0x80: out.append(0x80 if n < 0 else 0)
    elif n < 0: out[-1] |= 0x80
    return bytes(out)
def truth(b):
    for i, x in enumerate(b):
        if x != 0: return not (i == len(b) - 1 and x == 0x80)
    return False

def parse(s):
    ops = []; i = 0
    while i < len(s):
        op = s[i]; i += 1; data = None
        if 1 <= op <= 0x4b: n = op
        elif op == 0x4c:
            if i + 1 > len(s): raise ValueError("trunc")
            n = s[i]; i += 1
        elif op == 0x4d:
            if i + 2 > len(s): raise ValueError("trunc")
            n = int.from_bytes(s[i:i+2], "little"); i += 2
        elif op == 0x4e:
            if i + 4 > len(s): raise ValueError("trunc")
            n = int.from_bytes(s[i:i+4], "little"); i += 4
        else: n = None
        if n is not None:
            if i + n > len(s): raise ValueError("trunc")
            data = s[i:i+n]; i += n
        ops.append((op, data))
    return ops

class Fail(Exception): pass
NUMERIC1 = {0x8b,0x8c,0x8f,0x90,0x91,0x92}
NUMERIC2 = {0x93,0x94,0x9a,0x9b,0x9c,0x9d,0x9e,0x9f,0xa0,0xa1,0xa2,0xa3,0xa4}

def run(ri, ops, stack, consume, numlog):
    alt = []; ex = []
    def pop(role, opn):
        if not stack: raise Fail("stack underflow at " + opn)
        e = stack.pop()
        if e.t: consume.append((ri, opn, role, len(e.b)))
        return e
    def rd(e, opn, role, maxlen=4):
        numlog.append((ri, opn, role, len(e.b), bool(e.t)))
        if len(e.b) > maxlen: raise Fail("number too long at " + opn)
        return num(e.b)
    for pos, (op, data) in enumerate(ops):
        opn = name(op); live = all(ex)
        if op in (0x63, 0x64):
            v = False
            if live:
                e = pop("condition (bytes read: minimal-if)", opn)
                if e.b not in (b"", b"\x01"): raise Fail("minimal-if at " + opn)
                v = (e.b == b"\x01")
                if op == 0x64: v = not v
            ex.append(v); continue
        if op == 0x67:
            if not ex: raise Fail("unbalanced")
            ex[-1] = not ex[-1]; continue
        if op == 0x68:
            if not ex: raise Fail("unbalanced")
            ex.pop(); continue
        if not live: continue
        if data is not None: stack.append(El(data)); continue
        if op == 0x00: stack.append(El(b"")); continue
        if op == 0x4f: stack.append(El(b"\x81")); continue
        if 0x51 <= op <= 0x60: stack.append(El(bytes([op - 0x50]))); continue
        if op in (0x61, 0xab, 0xb0) or 0xb3 <= op <= 0xb9: continue
        if op == 0x69:
            if not truth(pop("truth value", opn).b): raise Fail("verify")
        elif op == 0x6a: raise Fail("op_return")
        elif op == 0x6b: alt.append(pop("moved", opn)) if stack else (_ for _ in ()).throw(Fail("underflow"))
        elif op == 0x6c:
            if not alt: raise Fail("alt underflow")
            stack.append(alt.pop())
        elif op == 0x6d: pop("dropped", opn); pop("dropped", opn)
        elif op == 0x6e:
            if len(stack) < 2: raise Fail("underflow")
            stack.extend([stack[-2], stack[-1]])
        elif op == 0x6f:
            if len(stack) < 3: raise Fail("underflow")
            stack.extend([stack[-3], stack[-2], stack[-1]])
        elif op == 0x70:
            if len(stack) < 4: raise Fail("underflow")
            stack.extend([stack[-4], stack[-3]])
        elif op == 0x71:
            if len(stack) < 6: raise Fail("underflow")
            a = stack.pop(-6); b = stack.pop(-5); stack.extend([a, b])
        elif op == 0x72:
            if len(stack) < 4: raise Fail("underflow")
            a = stack.pop(-4); b = stack.pop(-3); stack.extend([a, b])
        elif op in (0xae, 0xaf): raise Fail("OP_CHECKMULTISIG is disabled in tapscript")
        elif op == 0x73:
            if not stack: raise Fail("underflow")
            if stack[-1].t: consume.append((ri, opn, "truth value (copied if true)", len(stack[-1].b)))
            if truth(stack[-1].b): stack.append(stack[-1])
        elif op == 0x74: stack.append(El(enc(len(stack))))
        elif op == 0x75: pop("dropped", opn)
        elif op == 0x76:
            if not stack: raise Fail("underflow")
            stack.append(stack[-1])
        elif op == 0x77:
            if len(stack) < 2: raise Fail("underflow")
            e = stack.pop(-2)
            if e.t: consume.append((ri, opn, "dropped", len(e.b)))
        elif op == 0x78:
            if len(stack) < 2: raise Fail("underflow")
            stack.append(stack[-2])
        elif op in (0x79, 0x7a):
            n = rd(pop("number", opn), opn, "index")
            if n < 0 or n >= len(stack): raise Fail("pick/roll range")
            e = stack[-1 - n]
            if op == 0x7a: del stack[-1 - n]
            stack.append(e)
        elif op == 0x7b:
            if len(stack) < 3: raise Fail("underflow")
            stack.append(stack.pop(-3))
        elif op == 0x7c:
            if len(stack) < 2: raise Fail("underflow")
            stack.append(stack.pop(-2))
        elif op == 0x7d:
            if len(stack) < 2: raise Fail("underflow")
            stack.insert(-2, stack[-1])
        elif op == 0x82:
            if not stack: raise Fail("underflow")
            if stack[-1].t: consume.append((ri, opn, "size (bytes read)", len(stack[-1].b)))
            stack.append(El(enc(len(stack[-1].b))))
        elif op in (0x87, 0x88):
            a = pop("bytes compared", opn); b = pop("bytes compared", opn)
            if op == 0x87: stack.append(El(b"\x01" if a.b == b.b else b""))
            elif a.b != b.b: raise Fail("equalverify")
        elif op in NUMERIC1:
            n = rd(pop("number", opn), opn, "operand")
            r = {0x8b: n + 1, 0x8c: n - 1, 0x8f: -n, 0x90: abs(n), 0x91: int(n == 0), 0x92: int(n != 0)}[op]
            stack.append(El(enc(r)))
        elif op in NUMERIC2:
            b = rd(pop("number", opn), opn, "operand"); a = rd(pop("number", opn), opn, "operand")
            r = {0x93: a + b, 0x94: a - b, 0x9a: int(a != 0 and b != 0), 0x9b: int(a != 0 or b != 0),
                 0x9c: int(a == b), 0x9d: int(a == b), 0x9e: int(a != b), 0x9f: int(a < b), 0xa0: int(a > b),
                 0xa1: int(a <= b), 0xa2: int(a >= b), 0xa3: min(a, b), 0xa4: max(a, b)}[op]
            if op == 0x9d:
                if not r: raise Fail("numequalverify")
            else: stack.append(El(enc(r)))
        elif op == 0xa5:
            c = rd(pop("number", opn), opn, "operand"); b = rd(pop("number", opn), opn, "operand")
            a = rd(pop("number", opn), opn, "operand"); stack.append(El(enc(int(b <= a < c))))
        elif 0xa6 <= op <= 0xaa:
            e = pop("bytes hashed", opn)
            sha = lambda x: hashlib.sha256(x).digest()
            rip = lambda x: hashlib.new("ripemd160", x).digest()
            h = {0xa6: rip, 0xa7: lambda x: hashlib.sha1(x).digest(), 0xa8: sha,
                 0xa9: lambda x: rip(sha(x)), 0xaa: lambda x: sha(sha(x))}[op]
            stack.append(El(h(e.b)))
        elif op in (0xac, 0xad):
            if len(stack) < 2: raise Fail("underflow")
            pk = pop("public key (bytes read)", opn); sig = pop("signature (bytes read)", opn)
            if not pk.b: raise Fail("empty pk")
            if op == 0xac:
                stack.append(El(b"", "unsat") if not sig.b else El(b"\x01"))
                if not sig.b: consume.append((ri, "PRODUCED", "len(pk)=%d" % len(pk.b), 0))
            elif not sig.b: raise Fail("checksigverify unsatisfied")
        elif op == 0xba:
            if len(stack) < 3: raise Fail("underflow")
            pk = pop("public key (bytes read)", opn); n = pop("number n", opn); sig = pop("signature (bytes read)", opn)
            v = rd(n, opn, "n")
            if not pk.b: raise Fail("empty pk")
            stack.append(El(enc(v + (1 if sig.b else 0))))
        elif op in (0xb1, 0xb2):
            if not stack: raise Fail("underflow")
            rd(stack[-1], opn, "timelock", 5)
        else:
            raise Fail("UNMODELLED " + opn)
    if ex: raise Fail("unbalanced")
    if len(stack) != 1: raise Fail("cleanstack %d" % len(stack))
    if stack[-1].t: consume.append((ri, "FINAL-STACK-CHECK", "truth value", len(stack[-1].b)))
    if not truth(stack[-1].b): raise Fail("eval false")

consume = []; numlog = []; static = collections.Counter(); static_rows = collections.defaultdict(set)
kinds = collections.Counter(); model = collections.Counter(); notes = []
for ri, r in enumerate(rows):
    side = r.get("success") or r.get("failure")
    ok = "success" in r
    wit = [bytes.fromhex(x) for x in side["witness"]]
    spk = bytes.fromhex(r["prevouts"][r["index"]])[8:]
    spk = spk[1:]  # compact size of the script (all under 253 bytes)
    c2on = "TAPSCRIPT_C2" in r["flags"].split(",")
    if len(wit) >= 2 and wit[-1][:1] == b"\x50": wit = wit[:-1]
    if len(wit) < 2 or len(spk) != 34 or spk[0] not in (0x51, 0x52):
        kinds[("not a script path", spk[:2].hex(), len(wit))] += 1; continue
    ctrl = wit[-1]; script = wit[-2]; leaf = ctrl[0] & 0xfe if ctrl else None
    kinds[("script path", spk[:1].hex(), "leaf %s" % (hex(leaf) if leaf is not None else None), "c2 active" if c2on else "c2 off")] += 1
    try: ops = parse(script)
    except ValueError:
        notes.append((ri, "script does not parse", r.get("error"))); ops = None
    if ops is None: continue
    for op, d in ops:
        if d is None:
            static[(hex(leaf), name(op))] += 1; static_rows[name(op)].add(ri)
    if any(d is None and is_success(op) for op, d in ops):
        model["OP_SUCCESS present, not run"] += 1; continue
    if leaf not in (0xc0, 0xc2) or (leaf == 0xc2 and not c2on):
        model["leaf not executed"] += 1; continue
    stack = [El(x) for x in wit[:-2]]
    try:
        run(ri, ops, stack, consume, numlog); res = "valid"
    except Fail as e: res = "fail: " + str(e)
    if "UNMODELLED" in res: notes.append((ri, res))
    model[(hex(leaf), "recorded " + ("valid" if ok else "failure"), "model " + res.split(":")[0])] += 1
    if ok and res != "valid": notes.append((ri, "RECORDED VALID BUT MODEL " + res))
    r["_res"] = res; r["_leaf"] = leaf

print("\n== spend kinds =="); [print(" ", k, v) for k, v in sorted(kinds.items(), key=str)]
print("\n== model outcome against recorded =="); [print(" ", k, v) for k, v in sorted(model.items(), key=str)]
print("\n== notes =="); [print(" ", n) for n in notes]

print("\n== PART 1: rows where an OP_CHECKSIG is unsatisfied (empty signature), and what consumes its result ==")
by = collections.defaultdict(list)
for ri, opn, role, ln in consume: by[ri].append((opn, role, ln))
tally = collections.Counter()
for ri in sorted(by):
    r = rows[ri]
    evs = by[ri]
    cons = [e for e in evs if e[0] != "PRODUCED"]
    print("  row %3d leaf %s recorded %-7s %-22s model %-28s produced x%d consumers %s | %s" % (
        ri, hex(r["_leaf"]), "valid" if "success" in r else "failure", (r.get("error") or "")[:22], r["_res"][:28],
        sum(1 for e in evs if e[0] == "PRODUCED"), [(e[0], e[1]) for e in cons], r["comment"][:60]))
    for e in cons: tally[(hex(r["_leaf"]), e[0], e[1])] += 1
    if not cons: tally[(hex(r["_leaf"]), "NO CONSUMER (script failed first or result unused)", "")] += 1
print("  tally:"); [print("   ", k, v) for k, v in sorted(tally.items())]
BYTES = [k for k in tally if "bytes" in k[2] or k[1] in ("OP_IF", "OP_NOTIF", "OP_SIZE", "OP_EQUAL", "OP_EQUALVERIFY")]
print("  consumers that read the bytes and not the number or truth value:", BYTES or "NONE")
print("  rows with OP_CHECKSIG unsatisfied: %d (leaf 0xc2: %d)" % (len(by), sum(1 for ri in by if rows[ri]["_leaf"] == 0xc2)))
print("  rows whose script holds OP_IF:", sorted(static_rows["OP_IF"]), "OP_NOTIF:", sorted(static_rows["OP_NOTIF"]),
      "OP_SIZE:", sorted(static_rows["OP_SIZE"]), "OP_EQUAL:", sorted(static_rows["OP_EQUAL"]),
      "OP_EQUALVERIFY:", sorted(static_rows["OP_EQUALVERIFY"]), "OP_IFDUP:", sorted(static_rows["OP_IFDUP"]))
print("  rows whose flags list MINIMALDATA:", [i for i, r in enumerate(rows) if "MINIMALDATA" in r["flags"]])

print("\n== PART 2: timelock opcodes and number operands ==")
print("  static opcode counts (leaf, opcode): ")
for k, v in sorted(static.items()): print("   ", k, v, "rows", len({ri for ri in static_rows[k[1]] }))
print("  rows whose script holds OP_CHECKLOCKTIMEVERIFY:", sorted(static_rows["OP_CHECKLOCKTIMEVERIFY"]),
      "OP_CHECKSEQUENCEVERIFY:", sorted(static_rows["OP_CHECKSEQUENCEVERIFY"]))
nl = collections.Counter(); big = []
for ri, opn, role, ln, t in numlog:
    nl[(hex(rows[ri]["_leaf"]), opn, role, ln)] += 1
    if ln > 4: big.append((ri, opn, role, ln, rows[ri].get("error"), "success" in rows[ri]))
print("  number operands read in the model (leaf, opcode, role, operand length): count")
for k, v in sorted(nl.items()): print("   ", k, v)
print("  operands longer than 4 bytes:", big)
lens = collections.Counter()
for ri, opn, role, ln, t in numlog: lens[(opn, ln)] += 1
print("  by opcode and length:", sorted(lens.items()))

print("\n== PART 3: transaction fields and flags ==")
def varint(b, i):
    v = b[i]
    if v < 0xfd: return v, i + 1
    n = {0xfd: 2, 0xfe: 4, 0xff: 8}[v]
    return int.from_bytes(b[i+1:i+1+n], "little"), i + 1 + n
tv = collections.Counter(); seqs = collections.Counter(); nin = 0
for r in rows:
    b = bytes.fromhex(r["tx"]); i = 4
    assert b[4:6] != b"\x00\x01", "witness serialization not expected"
    n, i = varint(b, i)
    for _ in range(n):
        i += 36; l, i = varint(b, i); i += l
        seqs[b[i:i+4].hex()] += 1; i += 4; nin += 1
    m, i = varint(b, i)
    for _ in range(m):
        i += 8; l, i = varint(b, i); i += l
    assert i + 4 == len(b), "transaction does not parse to its end"
    tv[(int.from_bytes(b[:4], "little"), int.from_bytes(b[-4:], "little"))] += 1
print("  (nVersion, nLockTime): rows", dict(tv))
print("  inputs", nin, "sequence values (hex, as serialized): count", dict(seqs))
both = sum(1 for r in rows if {"CHECKLOCKTIMEVERIFY", "CHECKSEQUENCEVERIFY"} <= set(r["flags"].split(",")))
print("  rows whose flags list both CHECKLOCKTIMEVERIFY and CHECKSEQUENCEVERIFY:", both, "of", len(rows))
print("  leaf scripts parsed into opcodes:", sum(kinds.values()), "of", len(rows), "; scripts that do not parse:", len([n for n in notes if "parse" in n[1]]))
print("  OP_CHECKLOCKTIMEVERIFY in any leaf script:", len(static_rows["OP_CHECKLOCKTIMEVERIFY"]), "rows; OP_CHECKSEQUENCEVERIFY:", len(static_rows["OP_CHECKSEQUENCEVERIFY"]), "rows")
