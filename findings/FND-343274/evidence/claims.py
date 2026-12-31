#!/usr/bin/env python3
"""The draft's own account of its corpus, checked against the corpus.

Move 3. The section that publishes the vectors says how many spends the file holds, how many are
invalid, how they divide into groups, and names a 2-of-3 across the three schemes among the designs
covered. Each of those is counted here from the bytes.

Usage: python3 -I claims.py <vectors.json>
"""
import collections
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import vectors as V  # noqa: E402


def main():
    rows = json.load(open(sys.argv[1], encoding="utf-8"))
    groups = collections.Counter(r.get("comment", "").split("/")[0] for r in rows)
    invalid = sum(1 for r in rows if "failure" in r)
    print("  the draft says 200 spends:        the file holds %d" % len(rows))
    print("  the draft says 82 of them invalid: %d rows carry a failure" % invalid)
    print("  the draft says c2 134, p521 50, p2mr 16: %s"
          % ", ".join("%s %d" % (k, v) for k, v in sorted(groups.items())))
    mixed = []
    for i, row in enumerate(rows):
        kind = "success" if "success" in row else "failure"
        stack = [bytes.fromhex(h) for h in row[kind]["witness"]]
        a = V.analyse(stack)
        if not a or not a["checks"]:
            continue
        sizes = {len(c["key"]) for c in a["checks"] if c["key"] is not None}
        if {32, 48, 66} <= sizes:
            mixed.append((i, [c["op"] for c in a["checks"]], row.get("comment", "")[:58]))
    print("  the draft names a 2-of-3 across the three schemes: %d leaves check 32-, 48- and"
          " 66-byte keys" % len(mixed))
    for i, ops, comment in mixed:
        print("    row %-4d %-34s %s" % (i, ",".join(ops), comment))
    ok = (len(rows) == 200 and invalid == 82 and groups["c2"] == 134 and groups["p521"] == 50
          and groups["p2mr"] == 16 and len(mixed) > 0)
    print()
    print("  every claim the section makes about its own corpus holds: %s" % ok)
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
