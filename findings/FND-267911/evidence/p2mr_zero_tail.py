#!/usr/bin/env python3
"""Conformance check for FND-267911: P2MR ECC-leaf signatures whose encoding ends in 0x00.

The published vectors contain no 132-byte (P-521) or 196-byte (P-521+secp256k1) signature ending in
0x00, so a verifier that confused a final zero byte with an explicit SIGHASH_DEFAULT hash type would pass
them all. This test grinds the BIP340-style aux input until the signature ends in 0x00 and records, for
each spend, the mempool verdict (standardness + consensus) and the block verdict (consensus alone), next
to the verdict the Python reference verifier in the test framework gives. It observes; it asserts nothing
about the outcome, and writes $CONFORMANCE_OUT (JSON).
"""
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.realpath(__file__)))
# BITCOIN_DEV: the bitcoin-dev source root at d8b78453 (for feature_p2mr and test_framework).
sys.path.insert(0, os.path.join(os.environ.get("BITCOIN_DEV", "."), "test/functional"))

from feature_p2mr import ACTIVATION_HEIGHT, ANYONE, Case, P2MRTest  # noqa: E402
from test_framework.authproxy import JSONRPCException  # noqa: E402
from test_framework.crypto import p521  # noqa: E402
from test_framework.p2mr import ECC_KEY_VERSION_HYBRID_SECP256K1, sign_secp256k1  # noqa: E402
from test_framework.script import SIGHASH_ALL  # noqa: E402
from test_framework.test_framework import BitcoinTestFramework  # noqa: E402
from test_framework.util import assert_equal  # noqa: E402
from test_framework.wallet import MiniWallet  # noqa: E402

EH = ECC_KEY_VERSION_HYBRID_SECP256K1


def grind_p521(seckey, msg):
    """A P-521 Schnorr signature of msg whose last byte is 0x00, and the number of tries it took."""
    for i in range(1, 1 << 16):
        sig = p521.sign_schnorr(seckey, msg, aux=i.to_bytes(32, "big"))
        if sig[-1] == 0:
            return sig, i
    raise RuntimeError("no zero-ending signature found")


class ZeroTail(P2MRTest):
    def set_test_params(self):
        super().set_test_params()

    def make_cases(self):
        e1, e2 = self.p521_seckey1, self.p521_seckey2
        k1 = self.secp_seckey1
        self.grind = {}

        def p521_sig(key, hash_type, tag, key_version=0):
            def stack(s):
                msg = s.sighash(hash_type, key_version)
                sig, tries = grind_p521(key, msg)
                pub = p521.compute_xonly_pubkey(key)[0]
                self.grind[tag] = {"tries": tries, "ref_verify": bool(pub and p521.verify_schnorr(pub, sig, msg))}
                return sig + (bytes([hash_type]) if hash_type else b"")
            return stack

        def hybrid_sig(hash_type, tag):
            def stack(s):
                msg = s.sighash(hash_type, EH)
                secp = sign_secp256k1(k1, msg)
                sig, tries = grind_p521(e1, msg + secp)
                self.grind[tag] = {"tries": tries}
                return secp + sig + (bytes([hash_type]) if hash_type else b"")
            return stack

        one = lambda f: (lambda s: [f(s)])  # noqa: E731
        return [
            Case("P-521, 132 bytes ending 0x00 (SIGHASH_DEFAULT)", "ecc_p521", one(p521_sig(e1, 0, "a")), ecc=True),
            Case("P-521, s ending 0x00 + SIGHASH_ALL (133 bytes)", "ecc_p521", one(p521_sig(e1, SIGHASH_ALL, "b")), ecc=True),
            Case("P-521, 132 bytes ending 0x00, then explicit hash type 0x00", "ecc_p521",
                 one(lambda s: p521_sig(e1, 0, "c")(s) + b"\x00"), error="hash type", ecc=True),
            Case("P-521, 132 bytes ending 0x00 with the zero stripped (131 bytes)", "ecc_p521",
                 one(lambda s: p521_sig(e1, 0, "d")(s)[:-1]), error="size", ecc=True),
            Case("P-521 2-of-2, both 132-byte signatures ending 0x00", "ecc_2of2",
                 lambda s: [p521_sig(e2, 0, "e2")(s), p521_sig(e1, 0, "e1")(s)], ecc=True),
            Case("P-521+secp256k1, 196 bytes ending 0x00 (SIGHASH_DEFAULT)", "ecc_hybrid", one(hybrid_sig(0, "f")), ecc=True),
            Case("P-521+secp256k1, P-521 part ending 0x00 + SIGHASH_ALL (197 bytes)", "ecc_hybrid", one(hybrid_sig(SIGHASH_ALL, "g")), ecc=True),
            Case("P-521+secp256k1, 196 bytes ending 0x00, then explicit hash type 0x00", "ecc_hybrid",
                 one(lambda s: hybrid_sig(0, "h")(s) + b"\x00"), error="hash type", ecc=True),
        ]

    def observe(self):
        node = self.nodes[0]
        cases = self.make_cases()
        funded = self.fund([self.tree.scriptPubKey] * len(cases))
        self.confirm()
        results = []
        for case, (outpoint, spent) in zip(cases, funded):
            tx = self.spend(outpoint, spent, self.tree.leaves[case.leaf], case)
            hexed = tx.serialize().hex()
            sigs = [x.hex() for x in tx.wit.vtxinwit[0].scriptWitness.stack[:-2]]
            mp = node.testmempoolaccept([hexed])[0]
            try:
                node.generateblock(ANYONE, [hexed], called_by_framework=True)
                block = "accepted"
            except JSONRPCException as e:
                block = "rejected: " + e.error["message"]
            self.sync_blocks()
            results.append({
                "case": case.name, "expected": "invalid (" + case.error + ")" if case.error else "valid",
                "sig_sizes": [len(x) // 2 for x in sigs], "sig_last_bytes": [x[-2:] for x in sigs],
                "mempool": "accepted" if mp["allowed"] else "rejected: " + mp.get("reject-reason", "") + " " + mp.get("reject-details", ""),
                "block": block, "tx": hexed, "prevout": spent.serialize().hex(),
            })
            self.log.info(f"{case.name}: mempool={results[-1]['mempool'][:60]} block={block[:60]}")
        return results

    def run_test(self):
        node = self.nodes[0]
        self.wallet = MiniWallet(node)
        self.make_keys()
        self.make_tree()
        self.generate(self.wallet, 10, sync_fun=self.sync_blocks)
        self.generate(node, 100, sync_fun=self.sync_blocks)
        self.generate(node, ACTIVATION_HEIGHT - 1 - node.getblockcount(), sync_fun=self.sync_blocks)
        self.generate(node, 1, sync_fun=self.sync_blocks)
        assert_equal(node.getdeploymentinfo()["deployments"]["p2mr"]["active"], True)
        results = self.observe()
        out = os.environ.get("CONFORMANCE_OUT", "p2mr_zero_tail.json")
        with open(out, "w") as f:
            json.dump({"node_commit": "d8b78453361927175ce9c3c4465bd9294659f26a", "grind": self.grind, "results": results}, f, indent=1)
        # The same spends in the format of the node's p2mr_script_vectors.json (input of the p2mr_tests unit test).
        errs = {"hash type": "Invalid Schnorr signature hash type", "size": "Invalid signature size for the type of the public key"}
        vec = [{"comment": r["case"], "tx": r["tx"], "prevout": r["prevout"],
                "error": errs.get(r["expected"][9:-1]) if r["expected"] != "valid" else None,
                "standard_error": errs.get(r["expected"][9:-1]) if r["expected"] != "valid" else None,
                "ecc": True} for r in results]
        with open(out.replace(".json", "_vectors.json"), "w") as f:
            json.dump(vec, f, indent=0)
        self.log.info(f"wrote {out}")


if __name__ == "__main__":
    ZeroTail(__file__).main()
