#!/usr/bin/env python3
"""LSE-297951 / TASK-950003 repro: a three-element P2MR witness whose FIRST item
starts with 0x50 and whose LAST item is a one-byte control block (0xc3 or 0xc5).

Checks, against the pinned node:
 1. the leading 0x50 item is not taken for an annex (IsWitnessStandard tests
    stack.back(), policy.cpp L327-330), so the policy annex rule does not fire;
 2. with the ECC control byte 0xc5 the leading item IS measured by the
    MAX_STANDARD_P2MR_ECC_STACK_ITEM_SIZE (197) check (policy.cpp L331-339):
    197 bytes passes policy, 198 bytes gives bad-witness-nonstandard;
 3. the witness is nonstandard all the same, through the depth-zero rule of
    VerifyWitnessProgram (interpreter.cpp L2270-2276), and valid in a block;
 4. a three-element witness with a TRAILING annex [script, control, annex] is
    refused by policy as bad-witness-nonstandard (the 3-element boundary of the
    annex test).
"""
from test_framework.crypto import p521
from test_framework.messages import COutPoint, CTransaction, CTxIn, CTxInWitness, CTxOut
from test_framework.p2mr import (
    LEAF_VERSION_ECC,
    LEAF_VERSION_PQC,
    p2mr_construct,
    p2mr_control_block,
)
from test_framework.script import CScript, OP_DROP, OP_TRUE
from test_framework.test_framework import BitcoinTestFramework
from test_framework.util import assert_equal, assert_raises_rpc_error
from test_framework.wallet import MiniWallet

ACTIVATION_HEIGHT = 120
AMOUNT = 100_000
FEE = 20_000
ANYONE = "raw(51)"

NONSTD_WITNESS = "bad-witness-nonstandard"
NONSTD_DEPTH_ZERO = "P2MR script trees of a single leaf are reserved for soft-fork upgrades"


class P2MRLeading50Test(BitcoinTestFramework):
    def set_test_params(self):
        self.num_nodes = 1
        self.setup_clean_chain = True
        self.tripwire_seckey, self.tripwire_pubkey = p521.generate_key(b"tripwire")
        self.extra_args = [[
            f"-testactivationheight=p2mr@{ACTIVATION_HEIGHT}",
            f"-testp2mrtripwirekey={self.tripwire_pubkey.hex()}",
            "-acceptnonstdtxn=0",
        ]]

    def fund(self, scripts):
        tx = self.wallet.create_self_transfer(fee_rate=0)["tx"]
        tx.vout[0].nValue -= AMOUNT * len(scripts) + FEE
        for script in scripts:
            tx.vout.append(CTxOut(AMOUNT, script))
        self.wallet.sendrawtransaction(from_node=self.nodes[0], tx_hex=tx.serialize().hex())
        return [(COutPoint(tx.txid_int, 1 + i), tx.vout[1 + i]) for i in range(len(scripts))]

    def spend(self, outpoint, stack):
        tx = CTransaction()
        tx.version = 2
        tx.vin = [CTxIn(outpoint, nSequence=0xfffffffd)]
        tx.vout = [CTxOut(AMOUNT - FEE, self.wallet.get_output_script())]
        tx.wit.vtxinwit = [CTxInWitness()]
        tx.wit.vtxinwit[0].scriptWitness.stack = stack
        return tx

    def mempool_error(self, tx):
        """The mempool's reason for refusing tx, or None if it accepts it."""
        res = self.nodes[0].testmempoolaccept([tx.serialize().hex()])[0]
        return None if res["allowed"] else res.get("reject-reason")

    def run_test(self):
        node = self.nodes[0]
        self.wallet = MiniWallet(node)
        self.generate(self.wallet, 10)
        self.generate(node, 100)
        self.generate(node, ACTIVATION_HEIGHT - 1 - node.getblockcount())
        assert_equal(node.getdeploymentinfo()["deployments"]["p2mr"]["active"], True)
        self.generate(node, 1)
        assert "P2MR" in node.getdeploymentinfo()["script_flags"]

        # Depth-zero (single leaf) trees: the control block is one byte.
        pqc_one = p2mr_construct([("only", CScript([OP_DROP, OP_TRUE]), LEAF_VERSION_PQC)])
        ecc_one = p2mr_construct([("only", CScript([OP_DROP, OP_TRUE]), LEAF_VERSION_ECC)])
        pqc_leaf = pqc_one.leaves["only"]
        ecc_leaf = ecc_one.leaves["only"]
        assert_equal(p2mr_control_block(pqc_leaf), b"\xc3")
        assert_equal(p2mr_control_block(ecc_leaf), b"\xc5")

        # A two-leaf tree, for the trailing-annex boundary (control block > 1 byte).
        two = p2mr_construct([
            ("drop", CScript([OP_DROP, OP_TRUE]), LEAF_VERSION_PQC),
            ("other", CScript([OP_TRUE]), LEAF_VERSION_PQC),
        ])
        two_leaf = two.leaves["drop"]
        assert_equal(len(p2mr_control_block(two_leaf)), 33)

        spk = [
            pqc_one.scriptPubKey,  # 0: 0xc3, leading 0x50 item of 197 bytes
            pqc_one.scriptPubKey,  # 1: 0xc3, leading 0x50 item of 198 bytes
            ecc_one.scriptPubKey,  # 2: 0xc5, leading 0x50 item of 197 bytes
            ecc_one.scriptPubKey,  # 3: 0xc5, leading 0x50 item of 198 bytes
            ecc_one.scriptPubKey,  # 4: 0xc5, leading non-0x50 item of 198 bytes
            two.scriptPubKey,      # 5: [script, control, annex], three elements
        ]
        funded = self.fund(spk)
        self.generate(self.wallet, 1)

        script_pqc = bytes(pqc_leaf.script)
        script_ecc = bytes(ecc_leaf.script)
        c3 = p2mr_control_block(pqc_leaf)
        c5 = p2mr_control_block(ecc_leaf)
        item197 = b"\x50" + bytes(196)
        item198 = b"\x50" + bytes(197)
        plain198 = b"\x01" + bytes(197)

        cases = [
            ("0xc3, leading 0x50 item of 197 bytes", 0, [item197, script_pqc, c3], NONSTD_DEPTH_ZERO),
            ("0xc3, leading 0x50 item of 198 bytes", 1, [item198, script_pqc, c3], NONSTD_DEPTH_ZERO),
            ("0xc5, leading 0x50 item of 197 bytes", 2, [item197, script_ecc, c5], NONSTD_DEPTH_ZERO),
            ("0xc5, leading 0x50 item of 198 bytes", 3, [item198, script_ecc, c5], NONSTD_WITNESS),
            ("0xc5, leading non-0x50 item of 198 bytes", 4, [plain198, script_ecc, c5], NONSTD_WITNESS),
        ]
        txs = []
        for name, i, stack, expected in cases:
            tx = self.spend(funded[i][0], stack)
            got = self.mempool_error(tx)
            self.log.info(f"{name}: witness items {len(stack)}, mempool says {got!r}")
            assert got is not None and expected in got, f"{name}: expected {expected!r}, got {got!r}"
            assert_raises_rpc_error(-26, expected, node.sendrawtransaction, tx.serialize().hex())
            txs.append((name, tx))

        self.log.info("The three-element annex boundary of the policy annex check")
        # A leaf whose script succeeds on an empty stack, so that the only thing
        # between this spend and the mempool is IsWitnessStandard's annex check.
        other = two.leaves["other"]
        (annex_out, _), = self.fund([two.scriptPubKey])
        self.generate(self.wallet, 1)
        annex_tx = self.spend(annex_out, [bytes(other.script), p2mr_control_block(other), b"\x50"])
        got = self.mempool_error(annex_tx)
        self.log.info(f"minimal three-element annex spend (script OP_TRUE): mempool says {got!r}")
        assert got is not None and NONSTD_WITNESS in got, (
            f"ANNEX BOUNDARY NOT ENFORCED: a three-element annex witness was not refused as "
            f"{NONSTD_WITNESS}; the mempool said {got!r}")

        self.log.info("Boundary sweep over witness shapes (printed, not asserted)")
        sweep = []
        shapes = []
        for tag, leafinfo, tree in (("c3-depth0", pqc_leaf, pqc_one), ("c5-depth0", ecc_leaf, ecc_one), ("c3-depth1", two_leaf, two)):
            ctrl = p2mr_control_block(leafinfo)
            scr = bytes(leafinfo.script)
            for item_tag, item in (
                ("0x50x197", b"\x50" + bytes(196)),
                ("0x50x198", b"\x50" + bytes(197)),
                ("plain197", b"\x01" + bytes(196)),
                ("plain198", b"\x01" + bytes(197)),
                ("0x50x1", b"\x50"),
                ("empty", b""),
            ):
                shapes.append((f"{tag} first={item_tag}", tree.scriptPubKey, [item, scr, ctrl]))
            shapes.append((f"{tag} two items, first 0x50x198", tree.scriptPubKey, [b"\x50" + bytes(197), b"\x01" + bytes(197), scr, ctrl]))
            shapes.append((f"{tag} no items below script", tree.scriptPubKey, [scr, ctrl]))
            shapes.append((f"{tag} trailing annex 0x50", tree.scriptPubKey, [scr, ctrl, b"\x50"]))
        funded2 = self.fund([spk for _, spk, _ in shapes])
        self.generate(self.wallet, 1)
        for (name, _, stack), (outpoint, _spent) in zip(shapes, funded2):
            tx = self.spend(outpoint, stack)
            got = self.mempool_error(tx)
            line = f"{name}: items={len(stack)} -> {got if got is not None else 'ACCEPTED BY THE MEMPOOL'}"
            self.log.info(line)
            sweep.append(line)
        with open("/work/repro/sweep.txt", "w") as f:
            f.write("\n".join(sweep) + "\n")

        self.log.info("Consensus: the depth-zero spends are valid in a block")
        for name, tx in txs[:3]:
            self.generateblock(node, ANYONE, [tx.serialize().hex()])
            assert_equal(node.gettxout(tx.vin[0].prevout.hash.to_bytes(32, "big").hex(), tx.vin[0].prevout.n), None)
            self.log.info(f"{name}: accepted in a block")
        self.log.info("ALL CHECKS PASSED")


if __name__ == "__main__":
    P2MRLeading50Test(__file__).main()
