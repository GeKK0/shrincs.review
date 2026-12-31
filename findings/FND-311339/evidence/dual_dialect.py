#!/usr/bin/env python3
"""Own conformance probe for TASK-156874 / LSE-358258 (A7, A9; regtest only).

Question: if a later leaf version (0xc4) were defined for SLH-DSA, would it have to repeat the key
types of leaf version 0xc2? This probe records, on the bitcoin-hashstone node at 50004e9d, what the
node does today with one secp256k1 policy, <32-byte key> OP_CHECKSIG, written in leaf versions 0xc0,
0xc2 and 0xc4, in Taproot (P2TR) and P2MR outputs:

  * a BIP340 signature over the spent leaf's own tapleaf hash (key_version 0x00);
  * a signature made for the same key and script in the other leaf version (cross-dialect);
  * an initial stack element of 7,857 bytes (SLH-DSA-128s signature, 7,856 bytes, plus hash type).

For every spend it records the mempool verdict (testmempoolaccept: policy + consensus) and the block
verdict (generateblock with that transaction alone: consensus only). It asserts nothing about the
outcome. It also records the leaf hashes and output scripts of the one-leaf trees of the same policy
in 0xc0 and in 0xc2. Writes $CONFORMANCE_OUT (JSON).
"""
import json
import os
import sys

# Run from the root of a bitcoin-hashstone build tree, or set FUNCTIONAL_DIR to its build/test/functional.
sys.path.insert(0, os.environ.get("FUNCTIONAL_DIR", os.path.join(os.getcwd(), "build", "test", "functional")))

from test_framework.authproxy import JSONRPCException
from test_framework.key import compute_xonly_pubkey, generate_privkey, sign_schnorr
from test_framework.messages import COutPoint, CTransaction, CTxIn, CTxInWitness, CTxOut
from test_framework.script import (
    CScript,
    LEAF_VERSION_TAPSCRIPT,
    LEAF_VERSION_TAPSCRIPT_C2,
    OP_2,
    OP_CHECKSIG,
    OP_DROP,
    TaprootSignatureHash,
    taproot_construct,
    taproot_tree_helper,
)
from test_framework.test_framework import BitcoinTestFramework
from test_framework.wallet import MiniWallet

AMOUNT = 100_000
FEE = 20_000
C4 = 0xc4
SLH128S = 7856  # FIPS 205 Table 2: SLH-DSA-{SHA2,SHAKE}-128s signature bytes


class P2MRTree:
    """A P2MR output (witness v2) whose program is the root of the given leaves."""

    def __init__(self, scripts):
        leaves, root = taproot_tree_helper(scripts)
        self.leaves = {n: (v, s, b, h) for n, v, s, b, h in leaves}
        self.scriptPubKey = CScript([OP_2, root])
        self.root = root

    def control(self, name):
        v, _, b, _ = self.leaves[name]
        return bytes([v | 1]) + b

    def leaf(self, name):
        v, s, _, h = self.leaves[name]
        return v, s, h


class P2TRTree:
    def __init__(self, scripts):
        self.tap = taproot_construct(compute_xonly_pubkey(generate_privkey())[0], scripts)
        self.scriptPubKey = self.tap.scriptPubKey

    def control(self, name):
        info = self.tap.leaves[name]
        return bytes([info.version + self.tap.negflag]) + self.tap.internal_pubkey + info.merklebranch

    def leaf(self, name):
        info = self.tap.leaves[name]
        return info.version, info.script, info.leaf_hash


class DualDialect(BitcoinTestFramework):
    def set_test_params(self):
        self.num_nodes = 1
        self.setup_clean_chain = True

    def fund(self, spk, n):
        node = self.nodes[0]
        out = []
        for _ in range(n):
            res = self.wallet.send_to(from_node=node, scriptPubKey=spk, amount=AMOUNT)
            out.append((COutPoint(int(res["txid"], 16), res["sent_vout"]), CTxOut(AMOUNT, spk)))
        self.generate(node, 1)
        return out

    def run_case(self, tree, utxo, leaf, make_stack, label):
        node = self.nodes[0]
        tx = CTransaction()
        tx.vin = [CTxIn(utxo[0])]
        tx.vout = [CTxOut(utxo[1].nValue - FEE, self.wallet.get_output_script())]
        spent = [utxo[1]]
        _, script, _ = tree.leaf(leaf)
        tx.wit.vtxinwit = [CTxInWitness()]
        tx.wit.vtxinwit[0].scriptWitness.stack = make_stack(tx, spent) + [bytes(script), tree.control(leaf)]
        hexed = tx.serialize().hex()
        mp = node.testmempoolaccept([hexed])[0]
        try:
            bh = node.generateblock(self.wallet.get_address(), [hexed], called_by_framework=True)["hash"]
            block = f"accepted (height {node.getblock(bh)['height']}, hash {bh})"
        except JSONRPCException as e:
            block = "rejected: " + e.error["message"]
        mempool = "accepted" if mp["allowed"] else "rejected: " + mp.get("reject-reason", "") + " " + mp.get("reject-details", "")
        self.log.info(f"{label}: mempool={mempool[:90]} | block={block[:90]}")
        wit = tx.wit.vtxinwit[0].scriptWitness.stack
        return {"case": label, "mempool": mempool, "block": block,
                "witness_item_sizes": [len(x) for x in wit], "control_byte": "0x%02x" % wit[-1][0],
                "txid": tx.txid_hex, "tx": hexed if len(hexed) < 4000 else hexed[:4000] + "...(truncated)",
                "prevout": utxo[1].serialize().hex()}

    def run_test(self):
        node = self.nodes[0]
        self.wallet = MiniWallet(node)
        self.generate(self.wallet, 110)
        dep = node.getdeploymentinfo()["deployments"]
        hs = {k: v for k, v in dep.items() if "hashstone" in k or "p2mr" in k}
        self.log.info(f"deployments: {hs}")

        sk = generate_privkey()
        xpk = compute_xonly_pubkey(sk)[0]
        policy = CScript([xpk, OP_CHECKSIG])
        big = CScript([OP_DROP, xpk, OP_CHECKSIG])
        leaves = [("c0", policy, LEAF_VERSION_TAPSCRIPT), ("c2", policy, LEAF_VERSION_TAPSCRIPT_C2),
                  ("c4", policy, C4), ("c2_big", big, LEAF_VERSION_TAPSCRIPT_C2), ("c4_big", big, C4)]

        def sig_for(tree, leaf, sign_leaf=None):
            sign_leaf = sign_leaf or leaf
            def stack(tx, spent):
                v, s, _ = tree.leaf(sign_leaf)
                msg = TaprootSignatureHash(tx, spent, 0, 0, scriptpath=True, leaf_script=s, leaf_ver=v, key_version=0, codeseparator_pos=0xffffffff)
                return [sign_schnorr(sk, msg, bytes(32))]
            return stack

        def big_then_sig(tree, leaf):
            def stack(tx, spent):
                return sig_for(tree, leaf)(tx, spent) + [b"\x5a" * (SLH128S + 1)]
            return stack

        results = {"node_commit": "50004e9dcfe7e6350e0bea4981dc7e67b986c1a2", "deployments": hs, "cases": []}
        for kind, tree in (("P2TR", P2TRTree(leaves)), ("P2MR", P2MRTree(leaves))):
            utxos = iter(self.fund(tree.scriptPubKey, 9))
            cases = [
                ("c0", sig_for(tree, "c0"), "0xc0 leaf, BIP340 signature over its own leaf"),
                ("c2", sig_for(tree, "c2"), "0xc2 leaf, BIP340 signature over its own leaf"),
                ("c2", sig_for(tree, "c2", "c0"), "0xc2 leaf, signature made for the 0xc0 leaf of the same key and script"),
                ("c0", sig_for(tree, "c0", "c2"), "0xc0 leaf, signature made for the 0xc2 leaf of the same key and script"),
                ("c4", lambda tx, sp: [], "0xc4 leaf, empty initial stack (undefined leaf version)"),
                ("c4", sig_for(tree, "c2"), "0xc4 leaf, signature made for the 0xc2 leaf"),
                ("c2_big", big_then_sig(tree, "c2_big"), "0xc2 leaf, valid signature plus a dropped 7,857-byte element"),
                ("c4_big", big_then_sig(tree, "c4_big"), "0xc4 leaf, valid-shaped signature plus a dropped 7,857-byte element"),
            ]
            for leaf, mk, label in cases:
                r = self.run_case(tree, next(utxos), leaf, mk, f"{kind}: {label}")
                r["output_type"] = kind
                results["cases"].append(r)

        # Same policy, one-leaf trees: the leaf hash and the P2MR output differ by leaf version alone.
        one = {}
        for name, ver in (("c0", LEAF_VERSION_TAPSCRIPT), ("c2", LEAF_VERSION_TAPSCRIPT_C2), ("c4", C4)):
            t = P2MRTree([(name, policy, ver)])
            one[name] = {"leaf_version": "0x%02x" % ver, "tapleaf_hash": t.leaves[name][3].hex(),
                         "p2mr_scriptPubKey": t.scriptPubKey.hex()}
        results["one_leaf_trees_same_policy"] = one
        results["policy_script"] = policy.hex()
        out = os.environ.get("CONFORMANCE_OUT", "dual_dialect.json")
        with open(out, "w") as f:
            json.dump(results, f, indent=1)
        self.log.info(f"wrote {out}")


if __name__ == "__main__":
    DualDialect(__file__).main()
