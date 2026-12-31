#!/usr/bin/env python3
"""What the 200 rows of the draft's tapscript-c2 vectors actually contain.

The question is whether any row puts OP_CHECKSIGVERIFY and OP_CHECKSIGADD in one leaf of version
0xc2, and whether any such row makes the OP_CHECKSIGADD the check that brings the validation weight
budget to exactly 0 and to -1. Everything here is derived from the pinned bytes and from the
draft's own rules (bip-tapscript-c2.md: the budget is 50 plus the serialized size of the input's
witness, and a signature check with a non-empty signature is charged 50 for a 32-byte key, 160 or
750 for a 48-byte key by its indicator byte, 201 for a 66-byte key, and 50 for any other size;
nothing else is charged, and an empty signature is charged nothing).

Usage: python3 -I vectors.py <path to test-vectors.json>
"""
import json
import sys

CHECK_OPS = {0xAC: "CHECKSIG", 0xAD: "CHECKSIGVERIFY", 0xBA: "CHECKSIGADD"}
ANNEX_TAG = 0x50


def compact_size(n):
    if n < 0xFD:
        return 1
    if n <= 0xFFFF:
        return 3
    if n <= 0xFFFFFFFF:
        return 5
    return 9


def witness_serialized_size(items):
    """CompactSize(count) plus, for each item, CompactSize(len) and the bytes."""
    return compact_size(len(items)) + sum(compact_size(len(i)) + len(i) for i in items)


def parse_script(script):
    """[(opcode, pushed bytes or None)] over a script, honouring the push encodings."""
    out = []
    i = 0
    while i < len(script):
        op = script[i]
        i += 1
        if op == 0 or op > 0x4E:
            out.append((op, None))
            continue
        if op < 0x4C:
            size = op
        elif op == 0x4C:
            if i >= len(script):
                return out + [("truncated", None)]
            size = script[i]
            i += 1
        elif op == 0x4D:
            size = int.from_bytes(script[i:i + 2], "little")
            i += 2
        else:
            size = int.from_bytes(script[i:i + 4], "little")
            i += 4
        data = script[i:i + size]
        i += size
        if len(data) != size:
            return out + [("truncated", None)]
        out.append((op, data))
    return out


def charge(pk, sig):
    """The draft's decrement for one check, and the name of the key type."""
    if not sig:
        return 0, "empty signature, nothing charged"
    if len(pk) == 32:
        return 50, "secp256k1 (32-byte key)"
    if len(pk) == 48:
        if sig[0] == 255:
            return 750, "SHRINCS stateless (48-byte key, indicator 255)"
        return 160, "SHRINCS stateful (48-byte key, indicator %d)" % sig[0]
    if len(pk) == 66:
        return 201, "P-521 (66-byte key)"
    return 50, "unknown key type (%d bytes)" % len(pk)


def leaf_of(stack):
    """(script, control, annex present) for a script-path spend, or None."""
    items = list(stack)
    annex = False
    if len(items) >= 2 and items[-1] and items[-1][0] == ANNEX_TAG:
        items.pop()
        annex = True
    if len(items) < 2:
        return None
    return items[-2], items[-1], annex


def analyse(stack):
    """What one witness says: leaf version, the checks in script order, and the budget."""
    leaf = leaf_of(stack)
    if leaf is None:
        return None
    script, control, annex = leaf
    if not control:
        return None
    version = control[0] & 0xFE
    ops = parse_script(script)
    checks = []
    previous_push = None
    for op, data in ops:
        if op in CHECK_OPS:
            checks.append({"op": CHECK_OPS[op], "key": previous_push})
        if data is not None:
            previous_push = data
    # The script's inputs are the witness items before the script element, and the script pops
    # them from the top: the check that runs first takes the item nearest the script.
    inputs = stack[:len(stack) - (3 if annex else 2)]
    for n, check in enumerate(checks):
        index = len(inputs) - 1 - n
        check["sig"] = inputs[index] if 0 <= index < len(inputs) else None
    budget = 50 + witness_serialized_size(stack)
    running = budget
    for check in checks:
        if check["key"] is None or check["sig"] is None:
            check["charge"], check["why"] = None, "could not be paired"
            continue
        check["charge"], check["why"] = charge(check["key"], check["sig"])
        running -= check["charge"]
        check["left"] = running
    return {"version": version, "annex": annex, "checks": checks, "budget": budget,
            "left": running, "script": script.hex()}


def main():
    path = sys.argv[1]
    rows = json.load(open(path, encoding="utf-8"))
    print("rows in the file: %d" % len(rows))
    both = []
    by_shape = {}
    versions = {}
    boundary = []
    for i, row in enumerate(rows):
        for kind in ("success", "failure"):
            if kind not in row or not isinstance(row[kind], dict):
                continue
            stack = [bytes.fromhex(h) for h in row[kind].get("witness", [])]
            result = analyse(stack)
            if result is None:
                continue
            versions[(result["version"], kind)] = versions.get((result["version"], kind), 0) + 1
            names = [c["op"] for c in result["checks"]]
            shape = (result["version"], ",".join(names) or "no check opcode")
            by_shape[shape] = by_shape.get(shape, 0) + 1
            if "CHECKSIGVERIFY" in names and "CHECKSIGADD" in names:
                both.append((i, kind, row.get("comment", ""), names, result))
            for n, check in enumerate(result["checks"]):
                if check.get("left") in (0, -1):
                    boundary.append((i, kind, row.get("comment", ""), check["op"],
                                     check.get("left"), check.get("why")))
    print()
    print("leaf versions seen, by witness kind: %s"
          % {("0x%02x" % v, k): n for (v, k), n in sorted(versions.items())})
    print()
    print("the shapes of the check opcodes in each leaf, in script order:")
    for (version, names), count in sorted(by_shape.items(), key=lambda kv: (-kv[1], kv[0])):
        print("  leaf 0x%02x  %-46s %d" % (version, names, count))
    print()
    print("rows whose leaf holds both OP_CHECKSIGVERIFY and OP_CHECKSIGADD: %d" % len(both))
    for i, kind, comment, names, result in both[:20]:
        print("  row %-4d %-8s leaf 0x%02x  %-40s %s"
              % (i, kind, result["version"], ",".join(names), comment[:60]))
    print()
    print("checks that bring the budget to exactly 0 or to -1: %d" % len(boundary))
    for i, kind, comment, op, left, why in boundary[:20]:
        print("  row %-4d %-8s %-16s leaves %-3s  %-34s %s"
              % (i, kind, op, left, why, comment[:50]))
    return 0


if __name__ == "__main__":
    sys.exit(main())
