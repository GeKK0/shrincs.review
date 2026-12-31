#!/usr/bin/env python3
"""The settings of a mixed leaf swept to their limits, as rows for the interpreter to judge.

Move 2. Two settings bound a 0xc2 leaf that ends in an OP_CHECKSIGADD: the annex length, which buys
budget a byte at a time, and the size of a stack element, which the draft caps at 6,000 bytes. Both
are swept here across their limit, every row carrying the verdict the draft's rules require, so that
the interpreter is asked where the behaviour changes rather than told.

Usage: python3 -I limits.py <output.json>
"""
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import fill  # noqa: E402

KEY = bytes([0x02]) + bytes(48)
SIG = b"\x01"
BUDGET_ERROR = "Too much signature validation relative to witness weight"
PUSH_LIMIT = "Push value size limit exceeded"


def main():
    out = sys.argv[1]
    rows = []
    print("  swept annex=30..45 on a leaf of three OP_CHECKSIGVERIFYs and a final OP_CHECKSIGADD")
    print("  %-10s %-9s %-9s %-7s %s" % ("annex", "budget", "charged", "left", "the draft requires"))
    for annex_len in range(30, 46):
        row, budget, charge, _ = fill.build(
            3, 1, annex_len,
            "limit: annex of %d bytes under a final OP_CHECKSIGADD" % annex_len,
            annex_len >= 37, 0x2000 + annex_len)
        left = budget - charge
        print("  %-10d %-9d %-9d %-7d %s"
              % (annex_len, budget, charge, left, "accepted" if left >= 0 else "refused on weight"))
        rows.append(row)

    print()
    print("  swept element=5998..6001 as the signature under the OP_CHECKSIGADD of a mixed leaf")
    script = fill.leaf_script(1, 1, KEY)
    for size in range(5998, 6002):
        error = PUSH_LIMIT if size > 6000 else None
        row, budget = fill.make_row(script, [bytes(size), b"", SIG],
                                    None,
                                    "limit: a %d-byte signature under the OP_CHECKSIGADD" % size,
                                    error, 0x3000 + size % 100)
        print("  %-10d %-9d %s" % (size, budget, error or "accepted"))
        rows.append(row)

    with open(out, "w", encoding="utf-8") as handle:
        json.dump(rows, handle, indent=1)
    print()
    print("  wrote %d rows to %s" % (len(rows), out))
    return 0


if __name__ == "__main__":
    sys.exit(main())
