#!/usr/bin/env python3
# Own throwaway check (protocol A7/A9). Runs against a
# from-source build of bitcoin-hashstone/bitcoin 50004e9d (interpreter.cpp blob 49112ff9,
# identical to the b469e9c9 pin). Regtest only, -listen=0. Records verdicts and timings;
# asserts no outcome.
#
# Part 1 (verdicts): a leaf-0xc2 script that pushes an element inline and compares it with
# OP_EQUAL to a separate witness element of the same length (equal, or differing in the last
# byte). Mempool verdict (testmempoolaccept) and block verdict (submitblock, tx alone).
#
# Part 2 (timing): four leaf-0xc2 loops of N comparisons of 6,000-byte elements, one spend per
# block, block validation time from -debug=bench "Verify" lines (and submitblock wall time):
#   eq_distinct : witness [A, A'] (equal bytes, separate elements), (OP_2DUP OP_EQUALVERIFY) x N
#   eq_shared   : witness [A], OP_DUP, then (OP_2DUP OP_EQUALVERIFY) x N   (copies of one element)
#   eq_push     : witness [A], inline push A', then (OP_2DUP OP_EQUALVERIFY) x N
#   ne_last     : witness [A, B] (B = A with last byte changed), (OP_2DUP OP_EQUAL OP_DROP) x N
# A per-input map that makes equal initial witness elements share one item turns eq_distinct
# into eq_shared; it leaves eq_push (one witness element) and ne_last (unequal) as they are.
import hashlib
import os
import re
import sys
import time

# Path to test/functional of a from-source build of bitcoin-hashstone/bitcoin at 50004e9d (or b469e9c9).
sys.path.insert(0, os.environ.get("HASHSTONE_FUNCTIONAL", "test/functional"))

from test_framework.blocktools import add_witness_commitment, create_block, create_coinbase
from test_framework.key import compute_xonly_pubkey, generate_privkey
from test_framework.messages import COutPoint, CTransaction, CTxIn, CTxInWitness, CTxOut
from test_framework.script import (
    CScript, LEAF_VERSION_TAPSCRIPT_C2, OP_1, OP_2DROP, OP_2DUP, OP_DROP, OP_DUP, OP_EQUAL,
    OP_EQUALVERIFY, taproot_construct,
)
from test_framework.test_framework import BitcoinTestFramework
from test_framework.wallet import MiniWallet

AMOUNT = 100_000
FEE = 10_000


def det_bytes(seed, n):
    out = b""
    i = 0
    while len(out) < n:
        out += hashlib.sha256(seed + i.to_bytes(4, "little")).digest()
        i += 1
    return out[:n]


class C2EqualDedup(BitcoinTestFramework):
    def add_options(self, parser):
        parser.add_argument("--n", dest="n", type=int, default=600_000)
        parser.add_argument("--reps", dest="reps", type=int, default=3)

    def set_test_params(self):
        self.num_nodes = 1
        self.setup_clean_chain = True
        self.extra_args = [["-debug=bench", "-par=1", "-listen=0", "-nobind"]]

    def tap_for(self, name, script):
        return taproot_construct(compute_xonly_pubkey(generate_privkey())[0], [(name, script, LEAF_VERSION_TAPSCRIPT_C2)])

    def fund(self, tap):
        res = self.wallet.send_to(from_node=self.nodes[0], scriptPubKey=tap.scriptPubKey, amount=AMOUNT)
        return COutPoint(int(res["txid"], 16), res["sent_vout"])

    def build(self, tap, name, outpoint, items):
        info = tap.leaves[name]
        tx = CTransaction()
        tx.vin = [CTxIn(outpoint)]
        tx.vout = [CTxOut(AMOUNT - FEE, self.wallet.get_output_script())]
        tx.wit.vtxinwit = [CTxInWitness()]
        control = bytes([info.version + tap.negflag]) + tap.internal_pubkey + info.merklebranch
        tx.wit.vtxinwit[0].scriptWitness.stack = list(items) + [bytes(info.script), control]
        return tx

    def submit(self, txs):
        node = self.nodes[0]
        tip = node.getbestblockhash()
        height = node.getblockcount() + 1
        block = create_block(int(tip, 16), create_coinbase(height), ntime=node.getblock(tip)["time"] + 1, txlist=txs)
        add_witness_commitment(block)
        block.solve()
        raw = block.serialize().hex()
        log = os.path.join(node.chain_path, "debug.log")
        start = os.path.getsize(log)
        t0 = time.perf_counter()
        res = node.submitblock(raw)
        wall = time.perf_counter() - t0
        accepted = node.getbestblockhash() == block.hash_hex
        with open(log, "rb") as f:
            f.seek(start)
            tail = f.read().decode(errors="replace")
        m = re.findall(r"- Verify (\d+) txins: ([0-9.]+)ms", tail)
        verify_ms = float(m[-1][1]) if m else None
        return accepted, res, wall, verify_ms, block.hash_hex, len(raw) // 2

    def run_test(self):
        node = self.nodes[0]
        self.wallet = MiniWallet(node)
        self.generate(self.wallet, 101)
        info = node.getdeploymentinfo()
        self.log.info(f"deployments: { {k: v.get('active') for k, v in info['deployments'].items()} }")

        # ---------------- Part 1: inline push against a separate witness element ----------------
        for size in (5000, 6000):
            W = det_bytes(b"W%d" % size, size)
            Wlast = W[:-1] + bytes([W[-1] ^ 1])
            cases = [
                (f"push_eq_{size}", CScript([W, OP_EQUAL]), [W]),
                (f"push_ne_last_{size}", CScript([Wlast, OP_EQUAL]), [W]),
                (f"push_eqv_{size}", CScript([W, OP_EQUALVERIFY, OP_1]), [W]),
            ]
            taps = []
            for name, script, items in cases:
                tap = self.tap_for(name, script)
                taps.append((name, tap, items, self.fund(tap)))
            self.generate(node, 1)
            for name, tap, items, op in taps:
                tx = self.build(tap, name, op, items)
                mp = node.testmempoolaccept([tx.serialize().hex()])[0]
                mp_v = "allowed" if mp["allowed"] else mp.get("reject-reason")
                acc, res, wall, vms, bh, bsz = self.submit([tx])
                self.log.info(f"P1 {name}: txid={tx.txid_hex} wtxid={tx.wtxid_hex} vsize_w={tx.get_weight()} "
                              f"script_len={len(tap.leaves[name].script)} mempool={mp_v} "
                              f"block={'accepted' if acc else res} sha256(tx)={hashlib.sha256(tx.serialize()).hexdigest()}")

        # ---------------- Part 2: timing of N comparisons ----------------
        N = self.options.n
        A = det_bytes(b"A", 6000)
        A2 = bytes(bytearray(A))  # equal bytes, a separate witness element
        B = A[:-1] + bytes([A[-1] ^ 1])
        tail = bytes([OP_2DROP, OP_1])
        eqv = bytes([OP_2DUP, OP_EQUALVERIFY]) * N
        loops = {
            "eq_distinct": (CScript(eqv + tail), [A, A2]),
            "eq_shared": (CScript(bytes([OP_DUP]) + eqv + tail), [A]),
            "eq_push": (CScript(bytes(CScript([A2])) + eqv + tail), [A]),
            "ne_last": (CScript(bytes([OP_2DUP, OP_EQUAL, OP_DROP]) * N + tail), [A, B]),
        }
        results = {k: [] for k in loops}
        for rep in range(self.options.reps):
            pending = []
            for name, (script, items) in loops.items():
                tap = self.tap_for(name, script)
                pending.append((name, tap, items, self.fund(tap)))
            self.generate(node, 1)
            for name, tap, items, op in pending:
                tx = self.build(tap, name, op, items)
                acc, res, wall, vms, bh, bsz = self.submit([tx])
                results[name].append((acc, wall, vms, tx.get_weight(), len(tap.leaves[name].script), tx.txid_hex))
                self.log.info(f"P2 rep{rep} {name}: accepted={acc} res={res} weight={tx.get_weight()} "
                              f"script_len={len(tap.leaves[name].script)} verify_ms={vms} wall_s={wall:.4f} txid={tx.txid_hex}")
        self.log.info(f"P2 summary (N={N} compares per spend, median over {self.options.reps}):")
        for name, rows in results.items():
            v = sorted(r[2] for r in rows if r[2] is not None)
            w = sorted(r[1] for r in rows)
            med_v = v[len(v) // 2] if v else None
            med_w = w[len(w) // 2]
            per = (med_v * 1e6 / N) if med_v else None
            self.log.info(f"  {name}: accepted={[r[0] for r in rows]} weight={rows[0][3]} verify_ms_median={med_v} "
                          f"ns_per_compare={per:.1f} wall_s_median={med_w:.4f} all_verify_ms={v}")


if __name__ == "__main__":
    C2EqualDedup(__file__).main()
