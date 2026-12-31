#!/usr/bin/env python3
"""Conformance check for TASK-996967 / ASK-032691 (own code, lane LSE-381518).

Question: feature_p2mr.py make_tree has no leaf version 0xc2 leaf that leaves a 521- to 6000-byte
element as the single final stack item (ExecuteWitnessScript's CastToBool, interpreter.cpp L2104),
or feeds one to OP_NOT. This test adds such leaves in a second P2MR tree and records, for each spend,
the mempool verdict (testmempoolaccept: policy + consensus) and the block verdict (generateblock with
that transaction alone: consensus only), next to the verdict an independent CastToBool written from
the BIP 342 / Bitcoin script rule gives. It asserts nothing about the node's outcome. Writes
$CONFORMANCE_OUT (JSON).

Run: BITCOIN_DEV_SRC=<checkout> python3 <build>/test/functional/p2mr_large_final.py --tmpdir=<fresh dir> --configfile=<build>/test/config.ini
(with this file symlinked into <build>/test/functional/).
"""
import hashlib
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.realpath(__file__)))
# BITCOIN_DEV_SRC: a shrincsnet/bitcoin-dev checkout at d8b78453 (the node's own functional test harness is imported from it).
sys.path.insert(0, os.path.join(os.environ["BITCOIN_DEV_SRC"], "test", "functional"))

from feature_p2mr import ACTIVATION_HEIGHT, ANYONE, Case, P2MRTest  # noqa: E402
from test_framework.authproxy import JSONRPCException  # noqa: E402
from test_framework.p2mr import LEAF_VERSION_PQC, p2mr_construct, pqc_shrincs_pubkey  # noqa: E402
from test_framework.script import CScript, OP_CHECKSIG, OP_DROP, OP_IFDUP, OP_NOT, OP_TRUE, OP_VERIFY  # noqa: E402
from test_framework.util import assert_equal  # noqa: E402
from test_framework.wallet import MiniWallet  # noqa: E402


def spec_truth(b):
    """Truth value as BIP 342 inherits it from Bitcoin script: false iff every byte is zero,
    except that the last byte may be 0x80 (negative zero). Written from the rule, not the node."""
    if not b:
        return False
    body, last = b[:-1], b[-1]
    return not (all(x == 0 for x in body) and last in (0x00, 0x80))


def item(size, pattern):
    z = bytearray(size)
    if pattern == "zero":
        pass
    elif pattern == "negzero":
        z[-1] = 0x80
    elif pattern == "last01":
        z[-1] = 0x01
    elif pattern == "first01":
        z[0] = 0x01
    elif pattern == "x80_at_519":
        z[519] = 0x80
    elif pattern == "x01_at_520":
        z[520] = 0x01
    elif pattern == "x80_at_5998":
        z[5998] = 0x80
    else:
        raise ValueError(pattern)
    return bytes(z)


class LargeFinal(P2MRTest):
    def set_test_params(self):
        super().set_test_params()

    def make_xtree(self):
        k1 = pqc_shrincs_pubkey(self.shrincs1)
        pqc = LEAF_VERSION_PQC
        self.xpush = {
            "push_zero_6000": item(6000, "zero"),
            "push_negzero_6000": item(6000, "negzero"),
            "push_last01_6000": item(6000, "last01"),
            "push_x80_at_519_6000": item(6000, "x80_at_519"),
        }
        leaves = [
            ("x_empty", CScript([]), pqc),
            ("x_not", CScript([OP_NOT]), pqc),
            ("x_verify", CScript([OP_VERIFY, OP_TRUE]), pqc),
            ("x_ifdup", CScript([OP_IFDUP, OP_DROP]), pqc),
            ("x_sig", CScript([k1, OP_CHECKSIG]), pqc),
        ]
        for name, data in self.xpush.items():
            leaves.append((name, CScript([data]), pqc))
        self.xtree = p2mr_construct(leaves)

    def make_xcases(self):
        cases = []
        # Witness item as the only final stack item, through an empty 0xc2 script.
        for size in (1, 520, 521, 6000):
            pats = ["zero", "negzero", "last01", "first01"]
            if size >= 521:
                pats += ["x80_at_519", "x01_at_520"]
            if size == 6000:
                pats += ["x80_at_5998"]
            for p in pats:
                data = item(size, p)
                cases.append(("final", f"empty script, witness item {size} B {p}", "x_empty", data))
        # The same items through OP_VERIFY (also CastToBool).
        for size in (521, 6000):
            for p in ("zero", "negzero", "last01", "x80_at_519"):
                cases.append(("verify", f"OP_VERIFY OP_TRUE, witness item {size} B {p}", "x_verify", item(size, p)))
        # The same items through OP_IFDUP OP_DROP: a true item is copied and one copy dropped (valid);
        # a false item is not copied, the drop empties the stack (CLEANSTACK).
        for size in (521, 6000):
            for p in ("zero", "negzero", "last01", "x80_at_519", "x01_at_520"):
                cases.append(("ifdup", f"OP_IFDUP OP_DROP, witness item {size} B {p}", "x_ifdup", item(size, p)))
        # OP_NOT on a large item, and a 1-byte control.
        for size, p in ((6000, "zero"), (6000, "last01"), (521, "zero"), (5, "zero"), (1, "zero")):
            cases.append(("not", f"OP_NOT, witness item {size} B {p}", "x_not", item(size, p)))
        # A 6000-byte push left as the final item (empty witness below the script).
        for name, data in self.xpush.items():
            cases.append(("push", f"script push left on top: {name}", name, data))
        return cases

    def observe(self):
        node = self.nodes[0]
        xcases = self.make_xcases()
        funded = self.fund([self.xtree.scriptPubKey] * len(xcases))
        self.confirm()
        results = []
        for (kind, name, leaf, data), (outpoint, spent) in zip(xcases, funded):
            wit_items = [] if kind == "push" else [data]
            case = Case(name, leaf, (lambda items: (lambda s: list(items)))(wit_items))
            tx = self.spend(outpoint, spent, self.xtree.leaves[leaf], case)
            hexed = tx.serialize().hex()
            mp = node.testmempoolaccept([hexed])[0]
            try:
                node.generateblock(ANYONE, [hexed], called_by_framework=True)
                block = "accepted"
            except JSONRPCException as e:
                block = "rejected: " + e.error["message"]
            self.sync_blocks()
            if kind in ("final", "push", "verify", "ifdup"):
                fail = {"verify": "invalid (VERIFY)", "ifdup": "invalid (CLEANSTACK)"}.get(kind, "invalid (EVAL_FALSE)")
                expected = "valid" if spec_truth(data) else fail
            else:
                # OP_NOT: BIP 342 keeps the 4-byte CScriptNum operand limit, so >4 bytes is a script error;
                # <=4 bytes zero -> NOT gives 1 -> true.
                expected = "invalid (script number overflow)" if len(data) > 4 else ("valid" if not spec_truth(data) else "invalid (EVAL_FALSE)")
            results.append({
                "kind": kind, "case": name, "leaf": leaf, "item_size": len(data),
                "item_sha256": hashlib.sha256(data).hexdigest(),
                "spec_truth": spec_truth(data), "expected": expected,
                "mempool": "accepted" if mp["allowed"] else "rejected: " + mp.get("reject-reason", "") + " " + mp.get("reject-details", ""),
                "block": block, "txid": tx.txid_hex, "wtxid": tx.wtxid_hex, "tx": hexed,
                "prevout": spent.serialize().hex(),
            })
            self.log.info(f"{name}: expected={expected} mempool={results[-1]['mempool'][:70]} block={block[:70]}")
        return results

    def run_test(self):
        node = self.nodes[0]
        self.wallet = MiniWallet(node)
        self.make_keys()
        self.make_tree()
        self.make_xtree()
        self.generate(self.wallet, 10, sync_fun=self.sync_blocks)
        self.generate(node, 100, sync_fun=self.sync_blocks)
        self.generate(node, ACTIVATION_HEIGHT - 1 - node.getblockcount(), sync_fun=self.sync_blocks)
        self.generate(node, 1, sync_fun=self.sync_blocks)
        assert_equal(node.getdeploymentinfo()["deployments"]["p2mr"]["active"], True)
        results = self.observe()
        out = os.environ.get("CONFORMANCE_OUT", "p2mr_large_final.json")
        with open(out, "w") as f:
            json.dump({"node_commit": "d8b78453361927175ce9c3c4465bd9294659f26a", "results": results}, f, indent=1)
        self.log.info(f"wrote {out}")


if __name__ == "__main__":
    LargeFinal(__file__).main()
