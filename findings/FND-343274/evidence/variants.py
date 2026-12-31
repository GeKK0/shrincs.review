#!/usr/bin/env python3
"""Is the empty cell particular to this opcode pair, or is every pair thin?

The variant search. The defect claimed here is an unfilled cell of a corpus, so the way to look for
the same defect elsewhere is to ask the same question of every pair of check opcodes, in every
corpus of this campaign at once: the draft's rows, the node's rows and the draft branch head's rows.
A pair that no leaf holds is an empty cell of the same kind; a pair that many leaves hold shows the
corpus is not simply thin everywhere.

Usage: python3 -I variants.py <vectors.json> [more.json ...]
"""
import collections
import itertools
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import vectors as V  # noqa: E402

OPS = ("CHECKSIG", "CHECKSIGVERIFY", "CHECKSIGADD")


def leaves(path):
    rows = json.load(open(path, encoding="utf-8"))
    for row in rows:
        for kind in ("success", "failure"):
            if kind not in row or not isinstance(row[kind], dict):
                continue
            stack = [bytes.fromhex(h) for h in row[kind].get("witness", [])]
            a = V.analyse(stack)
            if a and a["checks"]:
                yield a


def main():
    overall = collections.Counter()
    for path in sys.argv[1:]:
        pairs = collections.Counter()
        singles = collections.Counter()
        total = 0
        for a in leaves(path):
            total += 1
            present = {c["op"] for c in a["checks"]}
            for op in present:
                singles[op] += 1
            for one, two in itertools.combinations(OPS, 2):
                if {one, two} <= present:
                    pairs[(one, two)] += 1
                    overall[(one, two)] += 1
        print("  %s" % path)
        print("    leaves holding a check: %d" % total)
        for op in OPS:
            print("      %-18s alone or with others: %d" % (op, singles[op]))
        for one, two in itertools.combinations(OPS, 2):
            print("      %-18s with %-18s %d" % (one, two, pairs[(one, two)]))
    print()
    print("  over all these corpora, by pair:")
    empty = []
    for one, two in itertools.combinations(OPS, 2):
        count = overall[(one, two)]
        print("    %-18s with %-18s %d%s" % (one, two, count, "   EMPTY CELL" if not count else ""))
        if not count:
            empty.append((one, two))
    print("  pairs no leaf of any corpus holds: %s" % (empty or "none"))
    return 0


if __name__ == "__main__":
    sys.exit(main())
