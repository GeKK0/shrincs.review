# Decode every spend in the pinned P2MR vector files and report, per row:
# leaf version, witness item sizes, and whether the leaf script executes
# OP_SIZE (0x82) and OP_EQUALVERIFY (0x88).
import json, sys

OP_SIZE = 0x82
OP_EQUALVERIFY = 0x88
MAX_SCRIPT_ELEMENT_SIZE = 520

def rd(b, o, n):
    return b[o:o+n], o+n

def varint(b, o):
    n = b[o]; o += 1
    if n < 0xfd: return n, o
    if n == 0xfd: return int.from_bytes(b[o:o+2], 'little'), o+2
    if n == 0xfe: return int.from_bytes(b[o:o+4], 'little'), o+4
    return int.from_bytes(b[o:o+8], 'little'), o+8

def parse_tx(raw):
    """Return list of per-input witness stacks (list of bytes)."""
    b = bytes.fromhex(raw); o = 4
    marker_flag = False
    if b[o] == 0x00 and b[o+1] == 0x01:
        marker_flag = True; o += 2
    nin, o = varint(b, o)
    for _ in range(nin):
        o += 36
        sl, o = varint(b, o)
        o += sl
        o += 4
    nout, o = varint(b, o)
    for _ in range(nout):
        o += 8
        sl, o = varint(b, o)
        o += sl
    wits = []
    if marker_flag:
        for _ in range(nin):
            cnt, o = varint(b, o)
            stack = []
            for _ in range(cnt):
                ln, o = varint(b, o)
                item, o = rd(b, o, ln)
                stack.append(item)
            wits.append(stack)
    else:
        wits = [[] for _ in range(nin)]
    return wits

def script_opcodes(script):
    """Yield (opcode, pushed_len) for every opcode in a raw script."""
    o = 0; out = []
    n = len(script)
    while o < n:
        op = script[o]; o += 1
        plen = None
        if op <= 0x4b:
            plen = op; o += plen
        elif op == 0x4c:
            if o >= n: break
            plen = script[o]; o += 1 + plen
        elif op == 0x4d:
            if o + 2 > n: break
            plen = int.from_bytes(script[o:o+2], 'little'); o += 2 + plen
        elif op == 0x4e:
            if o + 4 > n: break
            plen = int.from_bytes(script[o:o+4], 'little'); o += 4 + plen
        out.append((op, plen))
    return out

def analyse(label, rows):
    print("=== %s: %d rows ===" % (label, len(rows)))
    hits = []
    c2_rows = 0
    big_item_rows = 0
    for i, (comment, witness) in enumerate(rows):
        if len(witness) < 2:
            print("row %3d  %-44s  witness items %d (no script path)" % (i, comment[:44], len(witness)))
            continue
        control = witness[-1]
        leaf_script = witness[-2]
        leaf_version = control[0] & 0xfe if control else None
        sizes = [len(x) for x in witness]
        big = [s for s in sizes if s > MAX_SCRIPT_ELEMENT_SIZE]
        ops = script_opcodes(leaf_script)
        codes = [op for op, _ in ops]
        has_size = OP_SIZE in codes
        has_eqv = OP_EQUALVERIFY in codes
        if leaf_version == 0xc2:
            c2_rows += 1
        if big:
            big_item_rows += 1
        if has_size or has_eqv:
            hits.append((i, comment, hex(leaf_version), has_size, has_eqv, big))
        print("row %3d  lv %s  items %s  >520: %s  OP_SIZE %s  OP_EQUALVERIFY %s  %s"
              % (i, hex(leaf_version) if leaf_version is not None else "?",
                 sizes, big, has_size, has_eqv, comment[:40]))
    print("--- %s summary: rows %d, 0xc2 rows %d, rows with a witness item over 520 bytes %d, rows whose leaf script holds OP_SIZE or OP_EQUALVERIFY %d"
          % (label, len(rows), c2_rows, big_item_rows, len(hits)))
    for h in hits:
        print("    HIT", h)
    return hits

base = sys.argv[1]
rows = []
for vec in json.load(open(base + "/p2mr_script_vectors.json")):
    w = parse_tx(vec["tx"])
    rows.append((vec["comment"], w[0] if w else []))
h1 = analyse("p2mr_script_vectors.json", rows)

hyb = json.load(open(base + "/p2mr_hybrid_secp256k1_vectors.json"))
rows2 = []
for vec in hyb["vectors"]:
    rows2.append((vec["comment"], [bytes.fromhex(x) for x in vec["witness"]]))
h2 = analyse("p2mr_hybrid_secp256k1_vectors.json", rows2)

print()
print("ANSWER: rows whose leaf script executes OP_SIZE and OP_EQUALVERIFY on any element: %d"
      % len([h for h in h1 + h2 if h[3] and h[4]]))
print("ANSWER: of those, rows that also carry a witness item over 520 bytes: %d"
      % len([h for h in h1 + h2 if h[3] and h[4] and h[5]]))
