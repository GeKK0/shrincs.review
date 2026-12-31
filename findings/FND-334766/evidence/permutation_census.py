#!/usr/bin/env python3
"""Exhaustive check of what the two rows can reject.

The rows' assertion (pq_script_assets_tests.cpp L99-110) is the boolean VerifyScript
result.  After the moving opcode the leaf only drops items, so the verdict is
CastToBool of the single item the drop sequence leaves.  This script therefore treats
the opcode's output as an ARBITRARY permutation of the initial stack and asks, for every
permutation, whether the row would still pass.  No opcode semantics are assumed - that is
the point: if every permutation passes, the row constrains nothing about the opcode's
output beyond the stack size.

CastToBool is interpreter.cpp L53-68: scan from the front, the first non-zero byte is
true unless it is the last byte and 0x80.
"""
import itertools
import json
import sys

PIN = "/home/seth/.hermes/cache/scratch/hashstone-rest"
rows = json.load(open(f"{PIN}/src/test/data/pq_script_assets.json"))

# drop sequence per row, read from the leaf script: 0x75 OP_DROP, 0x6d OP_2DROP
DROPS = {54: [1, 1, 1], 55: [1, 2, 2]}


def cast_to_bool(b: bytes) -> bool:
    for i, v in enumerate(b):
        if v != 0:
            if i == len(b) - 1 and v == 0x80:
                return False
            return True
    return False


def verdict_after(stack, drops):
    st = list(stack)
    for n in drops:
        if len(st) < n:
            return "stack-error"
        del st[-n:]
    if len(st) != 1:
        return "cleanstack"
    return "pass" if cast_to_bool(st[0]) else "fail(EVAL_FALSE)"


def run(row, label, items):
    print(f"row {row} ({label}): {len(items)} items, sizes {[len(x) for x in items]}")
    counts = {}
    examples = []
    total = 0
    for perm in itertools.permutations(range(len(items))):
        total += 1
        out = [items[i] for i in perm]
        v = verdict_after(out, DROPS[row])
        counts[v] = counts.get(v, 0) + 1
        if v != "pass" and len(examples) < 4:
            examples.append((perm, v))
    print(f"  permutations {total}: {counts}")
    if examples:
        print(f"  first non-pass permutations {examples}")


for i in (54, 55):
    r = rows[i]
    wit = [bytes.fromhex(x) for x in r["success"]["witness"]]
    items = wit[:-2]
    print("=" * 78)
    print(r["comment"], "| leaf", wit[-2].hex(), "| drops", DROPS[i], "| control", wit[-1].hex()[:2], "len", len(wit[-1]))
    run(i, "row bytes", items)
    distinct = [items[0]] + [bytes([2 + k]) for k in range(len(items) - 1)]
    run(i, "distinct short bytes", distinct)
    zero = [bytes(len(items[0]))] + items[1:]
    run(i, "all-zero 600-byte item", zero)
    one_zero_one = [bytes(len(items[0]) - 1) + b"\x80"] + items[1:]
    run(i, "negative-zero tail", one_zero_one)
