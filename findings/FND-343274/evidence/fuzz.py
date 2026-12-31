#!/usr/bin/env python3
"""Generated 0xc2 leaves that mix the check opcodes, each with the outcome the draft requires.

Move 6 of this hunt. The corpus holds no leaf with both OP_CHECKSIGVERIFY and OP_CHECKSIGADD, so
there is nothing in it to generate variants of; what can be generated is the shape itself. Each case
draws a sequence of checks, each OP_CHECKSIGVERIFY or OP_CHECKSIGADD, with a key of a size the draft
leaves unknown and a signature that is either empty or a few bytes, and an annex of a drawn length.
Keys of unknown type make the outcome follow from the draft's rules alone: a check with a non-empty
signature is charged 50 and returns satisfied, a check with an empty signature is charged nothing
and returns unsatisfied, and the budget is 50 plus the serialized witness size. So each case carries
the verdict the draft requires, and the pinned interpreter is asked whether it agrees.

The sizes drawn are deliberately the ones no signature exists for: 32, 48 and 66 bytes are left out,
since a check of a key of those sizes verifies a signature and no private key is held here.

Usage: python3 -I fuzz.py <output.json> [count] [seed]
"""
import json
import os
import random
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import fill  # noqa: E402

OP_DROP = 0x75
UNKNOWN_KEY_SIZES = (1, 2, 20, 33, 49, 65, 67, 100, 133, 200)
BUDGET_ERROR = "Too much signature validation relative to witness weight"
VERIFY_FAILED = "Script failed an OP_CHECKSIGVERIFY operation"


def case(rng, sequence):
    """One generated spend, and the verdict the draft's rules require of it."""
    # Half the cases push a key for every check, which puts the budget out of reach, and half push
    # one key and reach it again through the alt stack, which is what lets a leaf of several checks
    # reach the boundary at all. Both layouts are wanted: the first is what the corpus's own leaves
    # look like, the second is where the question lives.
    shared = rng.random() < 0.5
    count = rng.randint(1, 8 if shared else 6)
    key = bytes([rng.randrange(256)]) * rng.choice((1, 2) if shared else UNKNOWN_KEY_SIZES)
    checks = []
    for _ in range(count):
        checks.append({
            "op": rng.choice(("verify", "add")),
            "key": key if shared else bytes([rng.randrange(256)]) * rng.choice(UNKNOWN_KEY_SIZES),
            "sig": b"" if rng.random() < 0.35 else bytes(rng.randrange(1, 5)),
        })
    # At least one of each, so that every case holds the shape the corpus is missing.
    if len(checks) > 1:
        checks[0]["op"] = "verify"
        checks[-1]["op"] = "add"

    script = fill.push(key) + bytes([fill.OP_TOALTSTACK]) if shared else b""
    for check in checks:
        if shared:
            # A copy of the key above the next signature, the original kept for the checks to come.
            script += bytes([fill.OP_FROMALTSTACK, fill.OP_DUP, fill.OP_TOALTSTACK])
        else:
            script += fill.push(check["key"])
        script += bytes([fill.OP_CHECKSIGVERIFY if check["op"] == "verify"
                         else fill.OP_CHECKSIGADD])
        if check["op"] == "add":
            script += bytes([OP_DROP])     # the count the add leaves is not carried onward
    if shared:
        script += bytes([fill.OP_FROMALTSTACK, OP_DROP])   # the alt stack must be left empty
    script += bytes([fill.OP_1])           # the leaf leaves exactly one true element

    # The script pops from the top, so the first check's inputs are the last items of the witness.
    # Each add reads its count directly above its signature.
    items = []
    for check in reversed(checks):
        items.append(check["sig"])
        if check["op"] == "add":
            items.append(b"")              # the count, zero and minimally encoded
    annex_len = rng.choice((0, 0, 1, 2, 7, 33, 60))
    annex = bytes([0x50]) + bytes(annex_len - 1) if annex_len else None

    stack_items = list(items)
    probe, budget = fill.make_row(script, stack_items, annex, "", None, sequence)
    del probe

    running = budget
    error = None
    crossed_by = None
    exactly_zero_by = None
    for check in checks:
        satisfied = bool(check["sig"])
        if satisfied:
            running -= 50
            if running < 0:
                error = BUDGET_ERROR
                crossed_by = check["op"]
                break
            if running == 0:
                exactly_zero_by = check["op"]
        if check["op"] == "verify" and not satisfied:
            error = VERIFY_FAILED
            break
    shape = ",".join(c["op"] for c in checks)
    comment = ("fuzz: %s, keys %s, %d signatures empty, annex %d, budget %d%s"
               % (shape,
                  "/".join(str(len(c["key"])) for c in checks),
                  sum(1 for c in checks if not c["sig"]),
                  annex_len, budget,
                  "" if error else ", left %d" % running))
    row, _ = fill.make_row(script, stack_items, annex, comment, error, sequence)
    return row, error, crossed_by, exactly_zero_by


def main():
    out = sys.argv[1]
    total = int(sys.argv[2]) if len(sys.argv) > 2 else 400
    seed = int(sys.argv[3]) if len(sys.argv) > 3 else 20261230
    rng = random.Random(seed)
    rows = []
    tally = {}
    crossings = {}
    zeroes = {}
    for n in range(total):
        row, error, crossed_by, exactly_zero_by = case(rng, 0x1000 + n)
        rows.append(row)
        tally[error or "accepted"] = tally.get(error or "accepted", 0) + 1
        if crossed_by:
            crossings[crossed_by] = crossings.get(crossed_by, 0) + 1
        if exactly_zero_by:
            zeroes[exactly_zero_by] = zeroes.get(exactly_zero_by, 0) + 1
    with open(out, "w", encoding="utf-8") as handle:
        json.dump(rows, handle, indent=1)
    print("  generated %d cases with seed %d, every one a 0xc2 leaf" % (total, seed))
    print("  the verdicts the draft requires of them:")
    for what, number in sorted(tally.items(), key=lambda kv: -kv[1]):
        print("    %-58s %d" % (what, number))
    mixed = 0
    for row in rows:
        comment = row["comment"]
        if "verify" in comment.split(",")[0] or True:
            shape = comment[len("fuzz: "):].split(", keys")[0]
            if "verify" in shape and "add" in shape:
                mixed += 1
    print("  cases whose leaf holds both opcodes: %d of %d" % (mixed, total))
    print("  the opcode that takes the budget below zero: %s"
          % (crossings or "none of these cases exhausts it"))
    print("  the opcode that leaves the budget at exactly zero: %s"
          % (zeroes or "none of these cases lands on it"))
    return 0


if __name__ == "__main__":
    sys.exit(main())
