#!/usr/bin/env python3
"""Own regtest probe (lane LSE-366683, A7/A9) for the hashstone-r2 build.

Reuses the node's own feature_p521_tapscript.P521TapscriptTest (KeyCase keys, 0xc2 "single"
leaf, fund/spend/set_witness helpers) and records, without asserting, the mempool verdict
(testmempoolaccept) and the block verdict (submitblock with that transaction alone) for:
  control: the framework's own P-521 signature over the spend's sighash;
  flipped: a key holder's signature over the parity-flipped nonce encoding, built with my own
           code (rparity_check.py): R = k*G, r* = encode_point(-R), e* = H(r*, pk, m),
           s* = k + e*d. bip-p521-schnorr.md Verification step 6 requires rejection.
Run: HASHSTONE_FUNC_DIR=<build>/test/functional python3.12 p521_rparity_regtest.py --tmpdir=/private/tmp/shrincs-regtest-<random>
"""
import os
import sys

BUILD_FUNC = os.environ["HASHSTONE_FUNC_DIR"]  # <hashstone-r2 build>/test/functional
sys.path.insert(0, BUILD_FUNC)
sys.path.insert(1, os.path.dirname(os.path.abspath(__file__)))

import rparity_check as mine  # noqa: E402
from feature_p521_tapscript import P521TapscriptTest, KeyCase  # noqa: E402
from test_framework.blocktools import add_witness_commitment, create_block, create_coinbase  # noqa: E402
from test_framework.script import TaprootSignatureHash  # noqa: E402


class RParityProbe(P521TapscriptTest):
    def set_test_params(self):
        super().set_test_params()

    def record(self, label, tx):
        node = self.nodes[0]
        mp = node.testmempoolaccept([tx.serialize().hex()])[0]
        tip = node.getbestblockhash()
        height = node.getblockcount() + 1
        block = create_block(int(tip, 16), create_coinbase(height), ntime=node.getblock(tip)["time"] + 1, txlist=[tx])
        add_witness_commitment(block)
        block.solve()
        res = node.submitblock(block.serialize().hex())
        self.log.info(f"RESULT {label}: txid={tx.txid_hex} mempool allowed={mp['allowed']} "
                      f"reject={mp.get('reject-reason')} | block submitblock={res!r} "
                      f"tip_advanced={node.getbestblockhash() != tip}")
        self.log.info(f"HEX {label}: {tx.serialize().hex()}")

    def run_test(self):
        from test_framework.script_assets import AssetDump
        self.dump = AssetDump(None)
        from test_framework.wallet import MiniWallet
        self.wallet = MiniWallet(self.nodes[0])
        self.generate(self.wallet, 101)
        case = KeyCase()
        utxos = iter(self.fund(case, 2))
        info = case.tap.leaves["single"]
        d = int.from_bytes(case.seckeys[0], "big")
        pk = case.pks[0]
        assert mine.encode_point(mine.mul(mine.G, d)) == pk

        # control
        tx, spent = self.spend(case, next(utxos))
        sig = self.sign(case, tx, spent, "single", 0)
        self.set_witness(case, tx, "single", [sig])
        self.record("control", tx)

        # flipped
        tx, spent = self.spend(case, next(utxos))
        msg = TaprootSignatureHash(tx, spent, 0, 0, scriptpath=True, leaf_script=info.script, leaf_ver=info.version,
                                   codeseparator_pos=0xffffffff, annex=None, key_version=case.key_version)
        k = mine.hash_to_scalar(b"lane-366683/k", pk, msg)
        R = mine.mul(mine.G, k)
        r_flip = mine.encode_point(mine.neg(R))
        e = mine.hash_to_scalar(b"schnorr/challenge", r_flip, pk, msg)
        flip = r_flip + mine.b66((k + e * d) % mine.N)
        self.log.info(f"flipped sig: spec={mine.verify(pk, msg, flip)} xonly={mine.verify(pk, msg, flip, 'X')} sig={flip.hex()}")
        self.set_witness(case, tx, "single", [flip])
        self.record("flipped", tx)


if __name__ == "__main__":
    RParityProbe(os.path.join(BUILD_FUNC, "feature_p521_tapscript.py")).main()
