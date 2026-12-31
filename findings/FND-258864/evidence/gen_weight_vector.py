#!/usr/bin/env python3
"""Two script vectors that exercise the P2MR validation-weight budget.

The pinned suite has no row that reaches SCRIPT_ERR_TAPSCRIPT_VALIDATION_WEIGHT on
either P2MR leaf version. These two rows do: one signature is reused by repeated
OP_2DUP OP_CHECKSIG OP_VERIFY, so each extra check costs 50 units of budget while
adding only 3 bytes of witness.

  pass: k checks, budget still positive
  fail: k+1 checks, expecting "Too much signature validation relative to witness weight"

Written for FND-258864; run inside the task's container, where the pinned
framework may run (protocol F2/F3).
"""
import hashlib
import json
import os
import sys

sys.path.insert(0, "/work/pin/test/functional")
from test_framework.crypto import p521                                        # noqa: E402
from test_framework.messages import COutPoint, CTransaction, CTxIn, CTxInWitness, CTxOut, ser_compact_size  # noqa: E402
from test_framework.p2mr import (                                             # noqa: E402
    LEAF_VERSION_ECC,
    p2mr_construct,
    p2mr_control_block,
    p2mr_sighash,
)
from test_framework.script import CScript, OP_2DUP, OP_CHECKSIG, OP_VERIFY    # noqa: E402

AMOUNT, FEE = 100_000, 1_000
ERR_WEIGHT = "Too much signature validation relative to witness weight"
OFFSET, CHARGE = 50, 50

seckey, pubkey = p521.generate_key(b"p2mr validation weight vector: p521")


def leaf_script(checks):
    """A script with `checks` non-empty signature checks that reuse one signature."""
    ops = [pubkey]
    for _ in range(checks - 1):
        ops += [OP_2DUP, OP_CHECKSIG, OP_VERIFY]
    ops += [OP_CHECKSIG]
    return CScript(ops)


def serialize_size(stack):
    return len(ser_compact_size(len(stack))) + sum(len(ser_compact_size(len(i))) + len(i) for i in stack)


def build(checks):
    tree = p2mr_construct([
        ("weight", leaf_script(checks), LEAF_VERSION_ECC),
        ("other", CScript([pubkey, OP_CHECKSIG]), LEAF_VERSION_ECC),
    ])
    spent = CTxOut(AMOUNT, tree.scriptPubKey)
    destination = bytes([0x00, 0x14]) + hashlib.sha256(b"p2mr validation weight: destination").digest()[:20]
    tx = CTransaction()
    tx.version = 2
    prev = int.from_bytes(hashlib.sha256(b"p2mr validation weight: prevout").digest(), "little")
    tx.vin = [CTxIn(COutPoint(prev, 0), nSequence=0xfffffffd)]
    tx.vout = [CTxOut(AMOUNT - FEE, destination)]
    tx.nLockTime = 0
    leaf = tree.leaves["weight"]
    sighash = p2mr_sighash(tx, [spent], 0, 0, leaf, key_version=0)
    sig = p521.sign_schnorr(seckey, sighash)
    stack = [sig, bytes(leaf.script), p2mr_control_block(leaf)]
    tx.wit.vtxinwit = [CTxInWitness()]
    tx.wit.vtxinwit[0].scriptWitness.stack = stack
    budget = serialize_size(stack) + OFFSET
    return tx, spent, budget, budget - CHARGE * checks


def main():
    rows, report = [], []
    for checks in range(1, 16):
        tx, spent, budget, left = build(checks)
        report.append((checks, budget, left))
    # The last count whose budget survives, and the first that does not.
    ok = max(c for c, b, l in report if l >= 0)
    bad = min((c for c, b, l in report if l < 0), default=None)
    for checks, error in ((ok, None), (bad, ERR_WEIGHT)):
        tx, spent, budget, left = build(checks)
        rows.append({
            "comment": f"P-521, {checks} checks of one reused signature, budget {budget}",
            "tx": tx.serialize().hex(),
            "prevout": spent.serialize().hex(),
            "error": error,
            "standard_error": error,
            "ecc": True,
        })
    print("checks budget left")
    for c, b, l in report:
        print(f"{c:>6} {b:>6} {l:>5}{'  <- last that fits' if c == ok else ''}{'  <- first that does not' if c == bad else ''}")
    out = os.path.join(os.path.dirname(__file__), "weight_rows.json")
    json.dump(rows, open(out, "w"), indent=1)
    print(f"\nwrote {len(rows)} rows to {out}: {ok} checks expecting success, {bad} expecting the weight error")


if __name__ == "__main__":
    main()
