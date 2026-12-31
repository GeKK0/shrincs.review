#!/usr/bin/env python3
"""Own conformance check (LSE-355767), run on regtest against bitcoin-hashstone/bitcoin 50004e9d.

The BIP 360 vector file p2mr_pqc_construction.json (bitcoin-hashstone/bips 621d3bb8) builds P2MR
outputs whose keyed leaves are <push> ... 0x7f at leaf version 0xc0. Under BIP 342 0x7f is
OP_SUCCESS127. For each such leaf this test funds the vector's own scriptPubKey and spends it with
an empty initial stack (only the leaf script and the vector's own control block in the witness,
nSequence 0), and records the mempool verdict (testmempoolaccept: policy + consensus) and the
block verdict (generateblock with that transaction alone: consensus only). A control case spends
the same-shaped leaf of p2mr_construction.json, which ends in OP_CHECKSIG (0xac), the same way.
It observes; it asserts nothing about the outcome. Output: JSON to $CONFORMANCE_OUT.
"""
import json
import os
import sys

# Directory of the built tree's functional tests (build/test/functional), for test_framework.
sys.path.insert(0, os.environ.get("FUNCTIONAL_DIR", os.path.dirname(os.path.abspath(__file__))))

from test_framework.authproxy import JSONRPCException
from test_framework.messages import COutPoint, CTransaction, CTxIn, CTxInWitness, CTxOut
from test_framework.test_framework import BitcoinTestFramework
from test_framework.wallet import MiniWallet

VEC_DIR = os.environ["P2MR_VEC_DIR"]
AMOUNT = 100_000
FEE = 10_000


def leaves(t):
    if t is None:
        return []
    if isinstance(t, dict):
        return [t]
    return [x for s in t for x in leaves(s)]


class P2MRPqcVectorSpend(BitcoinTestFramework):
    def set_test_params(self):
        self.num_nodes = 1
        self.setup_clean_chain = True

    def cases(self):
        out = []
        for fname in ("p2mr_pqc_construction.json", "p2mr_construction.json"):
            with open(os.path.join(VEC_DIR, fname)) as f:
                vecs = json.load(f)["test_vectors"]
            for tv in vecs:
                tree = tv["given"].get("scriptTree")
                if tree is None:
                    continue
                ls = sorted(leaves(tree), key=lambda leaf: leaf["id"])
                cbs = tv["expected"]["scriptPathControlBlocks"]
                for leaf, cb in zip(ls, cbs):
                    script = bytes.fromhex(leaf["script"])
                    # Keyed leaves only: those whose vector entry carries a key (pqc file) or whose
                    # script ends in OP_CHECKSIG (plain file, control cases).
                    if not (("priv_key" in leaf) or (fname == "p2mr_construction.json" and script[-1] == 0xac)):
                        continue
                    out.append({"file": fname, "vector": tv["id"], "leaf_id": leaf["id"],
                                "leafVersion": leaf["leafVersion"], "script": leaf["script"],
                                "last_opcode": hex(script[-1]), "description": leaf.get("description", ""),
                                "control": cb, "scriptPubKey": tv["expected"]["scriptPubKey"]})
        return out

    def run_test(self):
        node = self.nodes[0]
        wallet = MiniWallet(node)
        self.generate(wallet, 110)
        info = node.getdeploymentinfo()["deployments"].get("hashstone")
        cases = self.cases()
        funded = []
        for c in cases:
            spk = bytes.fromhex(c["scriptPubKey"])
            res = wallet.send_to(from_node=node, scriptPubKey=spk, amount=AMOUNT)
            funded.append((COutPoint(int(res["txid"], 16), res["sent_vout"]), res["txid"]))
        self.generate(node, 1)
        results = []
        for c, (outpoint, fund_txid) in zip(cases, funded):
            tx = CTransaction()
            tx.version = 2
            tx.vin = [CTxIn(outpoint, b"", 0)]
            tx.vout = [CTxOut(AMOUNT - FEE, wallet.get_output_script())]
            tx.wit.vtxinwit = [CTxInWitness()]
            tx.wit.vtxinwit[0].scriptWitness.stack = [bytes.fromhex(c["script"]), bytes.fromhex(c["control"])]
            hexed = tx.serialize().hex()
            mp = node.testmempoolaccept([hexed])[0]
            try:
                blk = node.generateblock(wallet.get_address(), [hexed], called_by_framework=True)["hash"]
                block = "accepted in block %s at height %d" % (blk, node.getblock(blk)["height"])
            except JSONRPCException as e:
                block = "rejected: " + e.error["message"]
            r = dict(c)
            r.update({"fund_txid": fund_txid, "spend_txid": tx.txid_hex,
                      "witness_items": 2, "initial_stack_items": 0, "nSequence": 0,
                      "mempool": "accepted" if mp["allowed"] else "rejected: %s %s" % (mp.get("reject-reason", ""), mp.get("reject-details", "")),
                      "block": block, "tx": hexed})
            results.append(r)
            self.log.info("%s %s leaf %d (last %s): mempool=%s | block=%s" % (c["file"], c["vector"], c["leaf_id"], c["last_opcode"], r["mempool"][:90], block[:40]))
        with open(os.environ.get("CONFORMANCE_OUT", "p2mr_pqc_vector_spend.json"), "w") as f:
            json.dump({"hashstone_deployment": info, "results": results}, f, indent=1)


if __name__ == "__main__":
    P2MRPqcVectorSpend(__file__).main()
