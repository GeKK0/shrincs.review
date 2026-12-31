#!/usr/bin/env python3
"""An attempt to break this record's own claim, by a method that cannot miss a mix.

The claim rests on a push-aware walk of each leaf script, and a walk can be wrong. So the claim is
attacked here with the opposite kind of reading: every byte of every leaf script is scanned for the
opcode bytes of OP_CHECKSIGVERIFY (0xad) and OP_CHECKSIGADD (0xba), counting them wherever they
appear, inside pushed data as well. That over-counts by construction, so it is a superset of any
correct parse: if the superset holds no leaf with both bytes, no parsing subtlety can be hiding one.

The count of leaves holding either byte is printed beside it, so that a zero in the first count
cannot be mistaken for a scan that found nothing at all. The node's corpus and the draft branch head
are scanned the same way.

Usage: python3 -I refute.py <vectors.json> [more.json ...]
"""
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import vectors as V  # noqa: E402

VERIFY = 0xAD
ADD = 0xBA


def regions(script):
    """For every byte offset, whether it is an opcode position or inside pushed data."""
    kind = ["opcode"] * len(script)
    i = 0
    while i < len(script):
        op = script[i]
        start = i
        i += 1
        if op == 0 or op > 0x4E:
            continue
        if op < 0x4C:
            size = op
        elif op == 0x4C:
            if i >= len(script):
                break
            size = script[i]
            kind[i] = "push length"
            i += 1
        elif op == 0x4D:
            size = int.from_bytes(script[i:i + 2], "little")
            for n in range(i, min(i + 2, len(script))):
                kind[n] = "push length"
            i += 2
        else:
            size = int.from_bytes(script[i:i + 4], "little")
            for n in range(i, min(i + 4, len(script))):
                kind[n] = "push length"
            i += 4
        for n in range(i, min(i + size, len(script))):
            kind[n] = "pushed data"
        i += size
        del start
    return kind


def explain(leaf):
    """Where each 0xad and 0xba byte of this leaf script falls."""
    kind = regions(leaf)
    out = []
    for offset, byte in enumerate(leaf):
        if byte in (VERIFY, ADD):
            out.append((offset, "OP_CHECKSIGVERIFY" if byte == VERIFY else "OP_CHECKSIGADD",
                        kind[offset] if offset < len(kind) else "past the end"))
    return out


def main():
    total_rows = 0
    for path in sys.argv[1:]:
        rows = json.load(open(path, encoding="utf-8"))
        leaf_hits = []
        witness_hits = []
        for i, row in enumerate(rows):
            for kind in ("success", "failure"):
                if kind not in row or not isinstance(row[kind], dict):
                    continue
                items = [bytes.fromhex(h) for h in row[kind].get("witness", [])]
                if len(items) < 2:
                    continue
                # Which element is the leaf script is structural, not a matter of parsing the
                # script: it is the element below the control block, and the annex, when the last
                # element begins 0x50 and two more remain, is set aside first.
                stack = list(items)
                if len(stack) >= 3 and stack[-1] and stack[-1][0] == 0x50:
                    stack.pop()
                if len(stack) < 2:
                    continue
                leaf = stack[-2]
                # Now the part that could be wrong in the record is deliberately not done: the
                # script is not walked. Every byte of it counts, pushed data included.
                if VERIFY in leaf and ADD in leaf:
                    leaf_hits.append((i, kind, len(leaf), row.get("comment", "")[:60]))
                if VERIFY in leaf or ADD in leaf:
                    witness_hits.append((i, kind, row.get("comment", "")[:60]))
        total_rows += len(rows)
        print("  %s" % path)
        print("    rows: %d" % len(rows))
        print("    leaf scripts holding both opcode bytes anywhere, pushes included: %d"
              % len(leaf_hits))
        real_mixes = 0
        for i, kind, size, comment in leaf_hits:
            items = [bytes.fromhex(h) for h in rows[i][kind]["witness"]]
            stack = list(items)
            if len(stack) >= 3 and stack[-1] and stack[-1][0] == 0x50:
                stack.pop()
            leaf = stack[-2]
            where = explain(leaf)
            executed = sorted({name for _, name, place in where if place == "opcode"})
            mixed = len(executed) == 2
            real_mixes += mixed
            print("      row %-4d %-8s %-5d bytes  executed: %-36s %s"
                  % (i, kind, size, ",".join(executed) or "neither",
                     "A REAL MIX" if mixed else "not a mix"))
            for offset, name, place in where:
                print("          byte %-5d %-18s %s" % (offset, name, place))
            del comment
        print("    of those, leaves in which both opcodes are really executed: %d" % real_mixes)
        print("    leaf scripts holding either opcode byte anywhere: %d" % len(witness_hits))
        for hit in witness_hits[:10]:
            print("      row %-4d %-8s %s" % hit)
    print()
    print("  %d rows scanned in all. A leaf that really held both opcodes would appear in the first"
          % total_rows)
    print("  count; a zero there cannot be a parsing mistake, because this scan does not parse.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
