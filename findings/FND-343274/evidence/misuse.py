#!/usr/bin/env python3
"""The mixed leaf misused, and the mixed leaf at the element limit.

Moves 13 and 2 of this hunt, on the shape the corpus does not hold. Each row puts
OP_CHECKSIGVERIFY and OP_CHECKSIGADD in one leaf of version 0xc2 and then does one thing wrong, or
one thing at its limit, so that the error paths of the mix are exercised rather than assumed. The
expected errors are the strings the pinned corpus itself uses for the same misuse of a single
opcode: row 22 for an underflow, row 25 for a count longer than four bytes, row 44 for an add whose
signature is empty, rows 66 and 67 for a witness element of 6,000 and 6,001 bytes.

Usage: python3 -I misuse.py <output.json>
"""
import json
import os
import sys

# python3 -I keeps this script's own directory off the path; its companion is beside it.
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import fill  # noqa: E402

KEY = bytes([0x02]) + bytes(48)            # 49 bytes: a key of unknown type
SIG = b"\x01"
SCRIPT = fill.leaf_script(1, 1, KEY)       # one OP_CHECKSIGVERIFY, then one OP_CHECKSIGADD

UNDERFLOW = "Operation not valid with the current stack size"
NUM = "Script number overflowed or is non-minimally encoded"
FALSE_TOP = "Script evaluated without error but finished with a false/empty top stack element"
VERIFY_FAILED = "Script failed an OP_CHECKSIGVERIFY operation"
PUSH_LIMIT = "Push value size limit exceeded"


def main():
    out = sys.argv[1]
    # items are laid out bottom up: the add's signature, the add's count, then the verify's.
    plan = [
        ([SIG, b"", b""],
         "misuse: the mixed leaf, empty signature under the OP_CHECKSIGVERIFY", VERIFY_FAILED,
         0x50),
        ([b"", b"", SIG],
         "misuse: the mixed leaf, empty signature under the OP_CHECKSIGADD", FALSE_TOP, 0x51),
        ([b"", SIG],
         "misuse: the mixed leaf, one element short for the OP_CHECKSIGADD", UNDERFLOW, 0x52),
        ([SIG, b"\x01\x00\x00\x00\x00", SIG],
         "misuse: the mixed leaf, a five-byte count under the OP_CHECKSIGADD", NUM, 0x53),
        ([bytes(6000), b"", SIG],
         "limit: the mixed leaf, a 6000-byte signature under the OP_CHECKSIGADD", None, 0x54),
        ([bytes(6001), b"", SIG],
         "limit: the mixed leaf, a 6001-byte signature under the OP_CHECKSIGADD", PUSH_LIMIT,
         0x55),
    ]
    rows = []
    print("  %-66s %-9s %s" % ("row", "budget", "expected"))
    for items, comment, error, sequence in plan:
        row, budget = fill.make_row(SCRIPT, items, None, comment, error, sequence)
        rows.append(row)
        print("  %-66s %-9d %s" % (comment[:66], budget, error or "accepted"))
    with open(out, "w", encoding="utf-8") as handle:
        json.dump(rows, handle, indent=1)
    print()
    print("  wrote %d rows to %s" % (len(rows), out))
    return 0


if __name__ == "__main__":
    sys.exit(main())
