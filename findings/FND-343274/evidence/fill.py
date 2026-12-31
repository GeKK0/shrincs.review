#!/usr/bin/env python3
"""The vectors the corpus is missing, built so that the implementation can be put to them.

The draft's 200 rows never put OP_CHECKSIGVERIFY and OP_CHECKSIGADD in one leaf, and never make an
OP_CHECKSIGADD the check that brings the validation weight budget to its boundary. This builds
spends that do, in the row format the draft documents, so that the gap is shown to be fillable and
the implementation's behaviour at that point is measured rather than assumed.

The keys are 49 bytes, an unknown key type: the draft charges such a check 50 and then returns
satisfied without examining the signature (step 4 of its signature check), so a spend can be built
without holding any private key, and the budget is the only thing under test. One key is pushed
once and reached again through the alt stack, so that each further check costs the budget 50 while
adding only a few bytes to the witness; that is what lets a leaf with several checks reach the
boundary at all.

  mix            a plain OP_CHECKSIGVERIFY and OP_CHECKSIGADD in one 0xc2 leaf, well inside the
                 budget: the shape the corpus never holds.
  mix-exactly-0  four checks whose last, the OP_CHECKSIGADD, brings the budget to exactly 0.
  mix-minus-1    the same with an annex one byte shorter, so that the OP_CHECKSIGADD brings it
                 to -1 and the spend must fail on the weight.
  add-only-0     the same boundary with no OP_CHECKSIGVERIFY in the leaf, as a control.

Usage: python3 -I fill.py <output.json>
"""
import hashlib
import json
import sys

P = 2**256 - 2**32 - 977
G = (0x79BE667EF9DCBBAC55A06295CE870B07029BFCDB2DCE28D959F2815B16F81798,
     0x483ADA7726A3C4655DA4FBFC0E1108A8FD17B448A68554199C47D08FFB10D4B8)
# The point of BIP341's "nothing up my sleeve" internal key, used here for the same reason.
NUMS_X = 0x50929B74C1A04954B78B4B6035E97A5E078A5A0F28EC96D547BFEE9ACE803AC0

OP_TOALTSTACK = 0x6B
OP_FROMALTSTACK = 0x6C
OP_DUP = 0x76
OP_CHECKSIGVERIFY = 0xAD
OP_CHECKSIGADD = 0xBA
OP_1 = 0x51
OP_NUMEQUAL = 0x9C
LEAF_VERSION = 0xC2
BUDGET_ERROR = "Too much signature validation relative to witness weight"
FLAGS = ("P2SH,DERSIG,CHECKLOCKTIMEVERIFY,CHECKSEQUENCEVERIFY,WITNESS,NULLDUMMY,TAPROOT,"
         "P2MR,TAPSCRIPT_C2")


def point_add(a, b):
    if a is None:
        return b
    if b is None:
        return a
    if a[0] == b[0] and (a[1] + b[1]) % P == 0:
        return None
    if a == b:
        lam = 3 * a[0] * a[0] % P * pow(2 * a[1] % P, P - 2, P) % P
    else:
        lam = (b[1] - a[1]) * pow((b[0] - a[0]) % P, P - 2, P) % P
    x = (lam * lam - a[0] - b[0]) % P
    return (x, (lam * (a[0] - x) - a[1]) % P)


def point_mul(point, scalar):
    result = None
    for bit in range(256):
        if (scalar >> bit) & 1:
            result = point_add(result, point)
        point = point_add(point, point)
    return result


def lift_x(x):
    """The point with this x coordinate and even y, as BIP340 defines it."""
    y_squared = (pow(x, 3, P) + 7) % P
    y = pow(y_squared, (P + 1) // 4, P)
    if pow(y, 2, P) != y_squared:
        raise ValueError("x is not on the curve")
    return (x, y if y % 2 == 0 else P - y)


def tagged_hash(tag, msg):
    prefix = hashlib.sha256(tag.encode()).digest()
    return hashlib.sha256(prefix + prefix + msg).digest()


def compact_size(n):
    if n < 0xFD:
        return bytes([n])
    if n <= 0xFFFF:
        return b"\xfd" + n.to_bytes(2, "little")
    if n <= 0xFFFFFFFF:
        return b"\xfe" + n.to_bytes(4, "little")
    return b"\xff" + n.to_bytes(8, "little")


def push(data):
    """A minimal push of these bytes."""
    if len(data) < 0x4C:
        return bytes([len(data)]) + data
    if len(data) <= 0xFF:
        return bytes([0x4C, len(data)]) + data
    raise ValueError("this generator pushes at most 255 bytes")


def witness_size(items):
    return len(compact_size(len(items))) + sum(len(compact_size(len(i))) + len(i) for i in items)


def leaf_script(verifies, adds, key):
    """One key, pushed once, checked (verifies) times with VERIFY and (adds) times with ADD."""
    script = push(key) + bytes([OP_TOALTSTACK])
    for _ in range(verifies):
        # A copy of the key on top of the next signature, the original kept for the checks to come.
        script += bytes([OP_FROMALTSTACK, OP_DUP, OP_TOALTSTACK, OP_CHECKSIGVERIFY])
    for n in range(adds):
        last = n == adds - 1
        script += bytes([OP_FROMALTSTACK]) if last else bytes([OP_FROMALTSTACK, OP_DUP,
                                                               OP_TOALTSTACK])
        script += bytes([OP_CHECKSIGADD])
    if adds == 0:
        script += bytes([OP_1])            # the leaf must leave one true element
    else:
        # Every check returned satisfied, so the count the add leaves is the number of adds.
        script += bytes([0x50 + adds, OP_NUMEQUAL])
    return script


def prevout(script_pubkey, value=90000):
    return (value.to_bytes(8, "little") + compact_size(len(script_pubkey))
            + script_pubkey).hex()


def transaction(sequence=0):
    """A one input, one output spend, serialized without witnesses."""
    txid = bytes.fromhex("cf98a9c4693f16215783b5f890a2371c1ef2fda0b52bd40693659557bfc4816c")
    out_script = bytes([OP_1, 0x20]) + bytes(32)
    body = (b"\x02\x00\x00\x00"
            + b"\x01" + txid + (0).to_bytes(4, "little") + b"\x00"
            + sequence.to_bytes(4, "little")
            + b"\x01" + (80000).to_bytes(8, "little") + compact_size(len(out_script)) + out_script
            + b"\x00\x00\x00\x00")
    return body.hex()


def make_row(script, items, annex, comment, error, sequence, leaf_version=LEAF_VERSION):
    """A row spending a single leaf tree that holds this script, with these items beneath it.

    The output key is the internal key tweaked by the leaf, so the control block is the leaf
    version with the output key's parity and the internal key, and nothing else.
    """
    leaf_hash = tagged_hash("TapLeaf", bytes([leaf_version]) + compact_size(len(script)) + script)
    internal = lift_x(NUMS_X)
    tweak = int.from_bytes(tagged_hash("TapTweak", NUMS_X.to_bytes(32, "big") + leaf_hash), "big")
    output = point_add(internal, point_mul(G, tweak))
    control = bytes([leaf_version | (output[1] & 1)]) + NUMS_X.to_bytes(32, "big")
    stack = list(items) + [script, control]
    if annex is not None:
        stack.append(annex)
    script_pubkey = bytes([OP_1, 0x20]) + output[0].to_bytes(32, "big")
    row = {
        "tx": transaction(sequence),
        "prevouts": [prevout(script_pubkey)],
        "index": 0,
        "flags": FLAGS,
        "comment": comment,
        "requires": ["TAPSCRIPT_C2"],
    }
    row["failure" if error else "success"] = {"scriptSig": "",
                                              "witness": [item.hex() for item in stack]}
    if error:
        row["error"] = error
    return row, 50 + witness_size(stack)


def build(verifies, adds, annex_len, comment, expect_success, sequence):
    """One row, and what the draft's rules say its budget does."""
    assert adds in (0, 1), "this generator lays out the inputs of at most one OP_CHECKSIGADD"
    key = bytes([0x02]) + bytes(48)        # 49 bytes: a key of unknown type
    signature = b"\x01"                    # non-empty, so every check is charged
    annex = bytes([0x50]) + bytes(annex_len - 1) if annex_len else None
    # The script pops its inputs from the top, so the check that runs first takes the item nearest
    # the script. The OP_CHECKSIGADD runs last and reads, from the bottom up, its signature and the
    # count; the OP_CHECKSIGVERIFY chain above it reads one signature each.
    items = ([signature, b""] if adds else []) + [signature] * verifies
    script = leaf_script(verifies, adds, key)
    row, budget = make_row(script, items, annex, comment,
                           None if expect_success else BUDGET_ERROR, sequence)
    return row, budget, 50 * (verifies + adds), script


def annex_for(verifies, adds, target):
    """The annex length that leaves exactly this much budget after the last check."""
    for annex_len in range(2, 300):
        _, budget, charge, _ = build(verifies, adds, annex_len, "", True, 0)
        if budget - charge == target:
            return annex_len
    raise ValueError("no annex length leaves %d" % target)


def main():
    out = sys.argv[1]
    exact = annex_for(3, 1, 0)
    short = annex_for(3, 1, -1)
    print("  the annex that leaves exactly 0 after four checks: %d bytes; one leaving -1: %d bytes"
          % (exact, short))
    print()
    plan = [
        (1, 1, 0, "mix: OP_CHECKSIGVERIFY and OP_CHECKSIGADD in one 0xc2 leaf, inside the budget",
         True, 0x40),
        (3, 1, exact, "mix: the OP_CHECKSIGADD brings the budget to exactly 0", True, 0x41),
        (3, 1, short, "mix: the OP_CHECKSIGADD brings the budget to -1", False, 0x42),
        (0, 1, 0, "control: OP_CHECKSIGADD alone in a 0xc2 leaf, inside the budget", True, 0x43),
    ]
    rows = []
    print("  %-58s %-8s %-8s %s" % ("row", "budget", "charged", "left"))
    for verifies, adds, annex_len, comment, expect_success, sequence in plan:
        row, budget, charge, script = build(verifies, adds, annex_len, comment, expect_success,
                                            sequence)
        rows.append(row)
        print("  %-58s %-8d %-8d %d" % (comment[:58], budget, charge, budget - charge))
        print("      leaf script (%d bytes): %s" % (len(script), script.hex()))
    with open(out, "w", encoding="utf-8") as handle:
        json.dump(rows, handle, indent=1)
    print()
    print("  wrote %d rows to %s" % (len(rows), out))
    return 0


if __name__ == "__main__":
    sys.exit(main())
