#!/usr/bin/env python3
"""The coverage matrix of the draft's vectors: which cells are filled and which are empty.

Move 12 of this hunt. The defects already accepted on this pin are of one shape: a cell of the
corpus that no row fills (a key size without an empty-signature row, a key size without a
tight-budget row). This lists the cells, so that the empty ones are read off a matrix rather than
guessed at: the check opcode a leaf uses, the key sizes it checks, whether any check in it takes an
empty signature, and whether the leaf sits at the budget boundary.

Usage: python3 -I matrix.py <vectors.json>
"""
import collections
import re
import json
import sys

sys.path.insert(0, "/work/repro" if sys.path and False else
                  __file__.rsplit("/", 1)[0])
import vectors as V

BUDGET_ERROR = "Too much signature validation relative to witness weight"


def key_class(size):
    return {32: "32 (secp256k1)", 48: "48 (SHRINCS)", 66: "66 (P-521)"}.get(size,
                                                                            "%s (other)" % size)


def main():
    rows = json.load(open(sys.argv[1], encoding="utf-8"))
    shapes = collections.Counter()
    opcode_key = collections.Counter()
    empty_sig_cells = collections.Counter()
    boundary = collections.Counter()
    mixed = []
    for i, row in enumerate(rows):
        kind = "success" if "success" in row else "failure"
        stack = [bytes.fromhex(h) for h in row[kind]["witness"]]
        a = V.analyse(stack)
        if a is None or not a["checks"]:
            continue
        ops = [c["op"] for c in a["checks"]]
        shape = frozenset(ops)
        shapes[tuple(sorted(shape))] += 1
        sizes = sorted({len(c["key"]) for c in a["checks"] if c["key"] is not None})
        for op in sorted(shape):
            for size in sizes:
                opcode_key[(op, key_class(size))] += 1
        # An empty element among the script's inputs is an empty signature for some check.
        inputs = stack[:len(stack) - (3 if a["annex"] else 2)]
        if any(len(item) == 0 for item in inputs):
            for op in sorted(shape):
                empty_sig_cells[op] += 1
        # A row is at the boundary if the budget runs out on it, or if its own comment says the
        # budget ends at exactly 0 or at -1. The first reading of this missed the rows whose
        # comment says a budget of exactly N "suffices" (rows 37 and 39, against 38 and 40 failing
        # one unit short): those end on exactly 0 as surely as the rows that name the number, and
        # leaving them out undercounted the boundary by two. Found in review.
        comment = row.get("comment", "")
        at_boundary = (kind == "failure" and row.get("error") == BUDGET_ERROR) \
            or "exactly 0" in comment or "leaves -1" in comment \
            or re.search(r"exactly \d+ suffices|budget of exactly \d+", comment) is not None
        if at_boundary:
            for op in sorted(shape):
                boundary[op] += 1
        if "CHECKSIGVERIFY" in shape and "CHECKSIGADD" in shape:
            mixed.append(i)

    print("=== the sets of check opcodes a leaf uses, over the whole file")
    for shape, count in shapes.most_common():
        print("  %-46s %d" % (" + ".join(shape), count))
    print()
    print("=== opcode against key size: how many leaves check a key of that size with that opcode")
    ops = sorted({op for op, _ in opcode_key})
    sizes = sorted({size for _, size in opcode_key})
    print("  %-18s %s" % ("", "".join("%-18s" % s for s in sizes)))
    for op in ops:
        print("  %-18s %s" % (op, "".join("%-18s" % opcode_key.get((op, s), 0) for s in sizes)))
    print()
    print("=== leaves with an empty signature among the script's inputs, by opcode present")
    for op in ops:
        print("  %-18s %d" % (op, empty_sig_cells.get(op, 0)))
    print()
    print("=== leaves at the budget boundary (the budget runs out, or the comment names exactly 0 or -1,")
    print("    or says a budget of exactly N suffices)")
    for op in ops:
        print("  %-18s %d" % (op, boundary.get(op, 0)))
    print()
    print("=== leaves holding both OP_CHECKSIGVERIFY and OP_CHECKSIGADD: %d %s"
          % (len(mixed), mixed))
    return 0


if __name__ == "__main__":
    sys.exit(main())
