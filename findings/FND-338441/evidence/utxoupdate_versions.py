#!/usr/bin/env python3
# Paths: SRC is the pinned source tree, BUILD its CMake build directory, OUT the output directory, TMP scratch.
"""utxoupdatepsbt on confirmed outputs of witness versions 0, 1 and 2 (P2WPKH, P2TR, P2MR), on a node without
txindex, so that the previous transaction is found in neither the txindex nor the mempool and witness_utxo can
only come from the UTXO set through IsSegWitOutput (src/rpc/rawtransaction.cpp L194-205, src/script/sign.cpp
L1008-1012). Prints one line per output, then asserts that every output got a witness_utxo matching it, so it
fails on a node whose IsSegWitOutput leaves any of the three out."""
import os
import sys

from test_framework.test_framework import BitcoinTestFramework
from test_framework.wallet import MiniWallet
from test_framework.script import CScript, OP_0, OP_1, OP_2
from test_framework.messages import COIN


class UtxoUpdateVersions(BitcoinTestFramework):
    def set_test_params(self):
        self.num_nodes = 1
        self.setup_clean_chain = True
        self.extra_args = [["-txindex=0"]]

    def run_test(self):
        node = self.nodes[0]
        wallet = MiniWallet(node)
        self.generate(wallet, 101)
        outputs = {
            "v0 P2WPKH (control)": CScript([OP_0, bytes(range(20))]),
            "v1 P2TR": CScript([OP_1, bytes(range(1, 33))]),
            "v2 P2MR": CScript([OP_2, bytes(range(2, 34))]),
        }
        sent = {}
        for name, spk in outputs.items():
            res = wallet.send_to(from_node=node, scriptPubKey=spk, amount=COIN // 10)
            sent[name] = (res["txid"], res["sent_vout"], spk)
        self.generate(node, 1)
        assert node.getrawmempool() == []
        out = []
        for name, (txid, vout, spk) in sent.items():
            psbt = node.createpsbt([{"txid": txid, "vout": vout}], [{"data": "00"}])
            dec = node.decodepsbt(node.utxoupdatepsbt(psbt))["inputs"][0]
            wu = dec.get("witness_utxo")
            ok = wu is not None and wu["scriptPubKey"]["hex"] == spk.hex()
            out.append(f"{name}: witness_utxo attached {wu is not None}, matches the output {ok}, non_witness_utxo {'non_witness_utxo' in dec}")
        for line in out:
            self.log.info(line)
        with open(os.environ.get("UTXO_OUT", "/dev/stdout"), "w") as f:
            f.write("\n".join(out) + "\n")
        assert all("matches the output True" in line for line in out), "an output got no matching witness_utxo"


if __name__ == "__main__":
    UtxoUpdateVersions(__file__).main()
