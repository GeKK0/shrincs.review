#!/usr/bin/env python3
"""Own code (lane LSE-381518): classify every row of the node's p2mr_script_vectors.json (the dump of
feature_p2mr.py's spends, replayed by p2mr_tests.cpp script_vectors) by what its revealed leaf script can
leave for ExecuteWitnessScript's final CastToBool, and by what consumes each witness item over 520 bytes.

Usage: python3 -I classify_vectors.py <p2mr_script_vectors.json>
"""
import collections
import json
import sys


def rd_cs(b, i):
    n = b[i]
    if n < 0xfd:
        return n, i + 1
    if n == 0xfd:
        return int.from_bytes(b[i + 1:i + 3], "little"), i + 3
    if n == 0xfe:
        return int.from_bytes(b[i + 1:i + 5], "little"), i + 5
    return int.from_bytes(b[i + 1:i + 9], "little"), i + 9


def parse_tx(h):
    b = bytes.fromhex(h)
    i = 4
    seg = b[i] == 0 and b[i + 1] == 1
    if seg:
        i += 2
    nin, i = rd_cs(b, i)
    for _ in range(nin):
        i += 36
        sl, i = rd_cs(b, i)
        i += sl + 4
    nout, i = rd_cs(b, i)
    for _ in range(nout):
        i += 8
        sl, i = rd_cs(b, i)
        i += sl
    wits = []
    if seg:
        for _ in range(nin):
            n, i = rd_cs(b, i)
            st = []
            for _ in range(n):
                l, i = rd_cs(b, i)
                st.append(b[i:i + l])
                i += l
            wits.append(st)
    return wits


def ops(script):
    """(opcode, pushdata or None) list; None for the whole list if the script does not decode."""
    out, i = [], 0
    while i < len(script):
        op = script[i]
        i += 1
        if 1 <= op <= 75:
            out.append((op, script[i:i + op])); i += op
        elif op == 76:
            n = script[i]; out.append((op, script[i + 1:i + 1 + n])); i += 1 + n
        elif op == 77:
            n = int.from_bytes(script[i:i + 2], "little"); out.append((op, script[i + 2:i + 2 + n])); i += 2 + n
        elif op == 78:
            n = int.from_bytes(script[i:i + 4], "little"); out.append((op, script[i + 4:i + 4 + n])); i += 4 + n
        else:
            out.append((op, None))
        if i > len(script):
            return None
    return out


NAMES = {0x00: "OP_0", 0x51: "OP_1", 0x52: "OP_2", 0x75: "OP_DROP", 0x91: "OP_NOT", 0x9c: "OP_NUMEQUAL",
         0xac: "OP_CHECKSIG", 0xad: "OP_CHECKSIGVERIFY", 0xba: "OP_CHECKSIGADD", 0xae: "OP_CHECKMULTISIG", 0x50: "OP_SUCCESS80"}
# Opcodes whose output is at most a 4-byte number or a 0/1 boolean (never a 521+ byte item).
SMALL_RESULT = {0x00, 0x51, 0x52, 0x91, 0x9c, 0xac, 0xba}


def skeleton(o):
    return " ".join(f"<{len(d)}B>" if d is not None else NAMES.get(op, hex(op)) for op, d in o)


def main(path):
    rows = json.load(open(path))
    per_leaf = collections.Counter()
    large_items = collections.Counter()
    final_large = []
    exec_c2 = 0
    for r in rows:
        st = parse_tx(r["tx"])[0]
        annex = len(st) >= 3 and st[-1][:1] == b"\x50"
        if annex:
            st = st[:-1]
        if len(st) < 2:
            per_leaf[("witness<2", "")] += 1
            continue
        control, script, items = st[-1], st[-2], st[:-2]
        lv = control[0] & 0xfe if control else None
        depth = (len(control) - 1) // 32 if control else None
        o = ops(script)
        sk = skeleton(o) if o is not None else "undecodable"
        per_leaf[(hex(lv) if lv is not None else "none", sk)] += 1
        if lv == 0xc2 and depth and depth >= 1 and o is not None:
            exec_c2 += 1
            for it in items:
                if len(it) > 520:
                    large_items[(sk, len(it), it.count(0) == len(it))] += 1
            last = o[-1] if o else None
            # Can the final stack item be a 521+ byte item? Only if the script is empty (a witness item
            # survives) or ends with a push of more than 520 bytes.
            if last is None:
                if items and len(items[-1]) > 520:
                    final_large.append(r["comment"])
            elif last[1] is not None and len(last[1]) > 520:
                final_large.append(r["comment"])
            elif last[0] not in SMALL_RESULT and last[0] != 0x50:
                final_large.append("UNCLASSIFIED: " + r["comment"] + " | " + sk)
    print(f"rows: {len(rows)}; executed 0xc2 rows (depth >= 1, decodable): {exec_c2}")
    print("leaf skeletons (leaf version, script) -> rows:")
    for (lv, sk), n in sorted(per_leaf.items()):
        print(f"  {lv:5} {n:3}  {sk}")
    print("0xc2 witness items > 520 bytes (script skeleton, size, all-zero) -> rows:")
    for (sk, size, z), n in sorted(large_items.items(), key=lambda x: (x[0][1], x[0][0])):
        print(f"  {n:3}  size={size} all_zero={z}  under: {sk}")
    print("0xc2 rows whose final stack item can exceed 520 bytes:", final_large or "none")


if __name__ == "__main__":
    main(sys.argv[1])
