#!/usr/bin/env python3
"""Conformance check for TASK-156771 / LSE-357876: threshold composition across key types in leaf version 0xc2.

Builds, in one P2MR output of four leaves of version 0xc2 (bip-tapscript-c2 at bitcoin-hashstone/bips 621d3bb8):
  design   : the specification's own 2-of-3 example, lines 72-76:
             <secp256k1> OP_CHECKSIG <p521> OP_CHECKSIGADD <shrincs> OP_CHECKSIGADD OP_2 OP_NUMEQUAL
  and2     : a 2-of-2 that needs secp256k1 AND SHRINCS:  <secp256k1> OP_CHECKSIGVERIFY <shrincs> OP_CHECKSIG
  or2      : a 1-of-2 of P-521 OR SHRINCS:                <p521> OP_CHECKSIG <shrincs> OP_CHECKSIGADD OP_1 OP_NUMEQUAL
  pqdesign : SHRINCS required, then 1 of the two curves:  <shrincs> OP_CHECKSIGVERIFY <secp256k1> OP_CHECKSIG
                                                          <p521> OP_CHECKSIGADD OP_1 OP_NUMEQUAL
and, for each chosen set of signers (the others left as empty signatures), records the mempool verdict
(testmempoolaccept: policy and consensus) and the block verdict (a block with that transaction alone:
consensus only). It observes and asserts nothing about the outcome; it writes $CONFORMANCE_OUT (JSON).

Own code (shrincs.review protocol A7); runs on the operator's source build of bitcoin-hashstone/bitcoin
50004e9d (tools/hashstone-r2), regtest only, and reuses that tree's own feature_p2mr.py test helpers.
"""
import hashlib
import json
import os
import sys

sys.path.insert(0, "/Users/aivm/Documents/shrincs.review.claude/tools/hashstone-r2/test/functional")

from feature_p2mr import P2MRTest, Tree  # noqa: E402
from test_framework import p521  # noqa: E402
from test_framework.blocktools import add_witness_commitment, create_block, create_coinbase  # noqa: E402
from test_framework.crypto import shrincs  # noqa: E402
from test_framework.key import compute_xonly_pubkey, generate_privkey, sign_schnorr  # noqa: E402
from test_framework.messages import CTxInWitness  # noqa: E402
from test_framework.script import (  # noqa: E402
    CScript,
    LEAF_VERSION_TAPSCRIPT_C2,
    OP_1,
    OP_2,
    OP_CHECKSIG,
    OP_CHECKSIGADD,
    OP_CHECKSIGVERIFY,
    OP_NUMEQUAL,
)
from test_framework.wallet import MiniWallet  # noqa: E402

C2 = LEAF_VERSION_TAPSCRIPT_C2


class ThresholdComposition(P2MRTest):
    def set_test_params(self):
        super().set_test_params()

    def add_options(self, parser):
        parser.add_argument("--dumpassets", dest="dump_assets", default=None)

    def submit_alone(self, tx):
        node = self.nodes[0]
        tip = node.getbestblockhash()
        height = node.getblockcount() + 1
        block = create_block(int(tip, 16), create_coinbase(height), ntime=node.getblock(tip)["time"] + 1, txlist=[tx])
        add_witness_commitment(block)
        block.solve()
        res = node.submitblock(block.serialize().hex())
        accepted = res is None and node.getbestblockhash() == block.hash_hex
        return {"accepted": accepted, "result": res, "block_hash": block.hash_hex if accepted else None,
                "height": height if accepted else None}

    def run_test(self):
        node = self.nodes[0]
        self.wallet = MiniWallet(node)
        self.generate(self.wallet, 101)
        info = node.getdeploymentinfo()["deployments"].get("hashstone")
        self.log.info(f"hashstone deployment: {info}")

        sk = generate_privkey()
        pk = compute_xonly_pubkey(sk)[0]
        p_sk = (7).to_bytes(p521.SIZE, "big")
        p_pk = p521.pubkey_gen(p_sk)
        sh_sk, sh_pk = shrincs.shrincs_keygen(hashlib.sha384(b"lse-357876").digest(), bytes([0, 8]))
        assert len(pk) == 32 and len(p_pk) == 66 and len(sh_pk) == 48

        leaves = {
            "design": CScript([pk, OP_CHECKSIG, p_pk, OP_CHECKSIGADD, sh_pk, OP_CHECKSIGADD, OP_2, OP_NUMEQUAL]),
            "and2": CScript([pk, OP_CHECKSIGVERIFY, sh_pk, OP_CHECKSIG]),
            "or2": CScript([p_pk, OP_CHECKSIG, sh_pk, OP_CHECKSIGADD, OP_1, OP_NUMEQUAL]),
            "pqdesign": CScript([sh_pk, OP_CHECKSIGVERIFY, pk, OP_CHECKSIG, p_pk, OP_CHECKSIGADD, OP_1, OP_NUMEQUAL]),
        }
        tree = Tree([[("design", leaves["design"], C2), ("and2", leaves["and2"], C2)],
                     [("or2", leaves["or2"], C2), ("pqdesign", leaves["pqdesign"], C2)]])

        # Witness order is bottom..top; the first signature opcode consumes the top element.
        # Each entry: leaf, signer set, the order of signature slots bottom..top.
        cases = [
            ("design", {"secp", "p521"}, ["shrincs", "p521", "secp"]),
            ("design", {"secp", "shrincs"}, ["shrincs", "p521", "secp"]),
            ("design", {"p521", "shrincs"}, ["shrincs", "p521", "secp"]),
            ("design", {"shrincs"}, ["shrincs", "p521", "secp"]),
            ("and2", {"secp", "shrincs"}, ["shrincs", "secp"]),
            ("and2", {"secp"}, ["shrincs", "secp"]),
            ("and2", {"shrincs"}, ["shrincs", "secp"]),
            ("or2", {"p521"}, ["shrincs", "p521"]),
            ("or2", {"shrincs"}, ["shrincs", "p521"]),
            ("or2", set(), ["shrincs", "p521"]),
            ("pqdesign", {"shrincs", "secp"}, ["p521", "secp", "shrincs"]),
            ("pqdesign", {"shrincs", "p521"}, ["p521", "secp", "shrincs"]),
            ("pqdesign", {"secp", "p521"}, ["p521", "secp", "shrincs"]),
        ]
        utxos = self.fund(tree, len(cases))
        counter = 0
        results = []
        for name, signers, slots in cases:
            tx, spent = self.spend(next(utxos))

            def sig(kind):
                nonlocal counter
                if kind not in signers:
                    return b""
                if kind == "secp":
                    return sign_schnorr(sk, self.sighash(tx, spent, tree, name, key_version=0x00), bytes(32))
                if kind == "p521":
                    return p521.sign(self.sighash(tx, spent, tree, name, key_version=0x04), p_sk, bytes(32))
                s = shrincs.shrincs_sign(self.sighash(tx, spent, tree, name, key_version=0x03), b"bitcoin/tapscript",
                                         sh_sk, counter, None)
                counter += 1
                return s

            stack = [sig(k) for k in slots] + [bytes(tree.leaves[name][1]), tree.control(name)]
            tx.wit.vtxinwit = [CTxInWitness()]
            tx.wit.vtxinwit[0].scriptWitness.stack = stack
            hexes = tx.serialize().hex()
            mp = node.testmempoolaccept([hexes])[0]
            blk = self.submit_alone(tx)
            row = {
                "leaf": name,
                "leaf_script": bytes(tree.leaves[name][1]).hex(),
                "signers": sorted(signers),
                "slot_sizes_bottom_to_top": [len(x) for x in stack[:-2]],
                "mempool_allowed": mp.get("allowed"),
                "mempool_reject_reason": mp.get("reject-reason"),
                "block_accepted": blk["accepted"],
                "block_result": blk["result"],
                "block_hash": blk["block_hash"],
                "block_height": blk["height"],
                "tx_hex": hexes,
                "txid": tx.txid_hex if hasattr(tx, "txid_hex") else tx.rehash(),
                "tx_hex_len": len(hexes) // 2,
            }
            results.append(row)
            self.log.info(f"{name:9s} signers={sorted(signers)} mempool={row['mempool_allowed']} "
                          f"({row['mempool_reject_reason']}) block={row['block_accepted']} ({row['block_result']})")

        out = os.environ.get("CONFORMANCE_OUT")
        if out:
            with open(out, "w") as f:
                json.dump({"node_tree": "bitcoin-hashstone/bitcoin 50004e9dcfe7e6350e0bea4981dc7e67b986c1a2",
                           "hashstone_deployment": info, "results": results}, f, indent=1)


if __name__ == "__main__":
    ThresholdComposition(__file__).main()
