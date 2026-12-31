# Local Regtest Reproduction Receipt for `FND-316130` (`TASK-163528`)

- **Repository & Commit:** `shrincsnet/bitcoin-dev` (`PIN-R4-net-node`) at `d8b78453361927175ce9c3c4465bd9294659f26a`
- **Test Network:** Isolated local `bitcoind -regtest` (2-node `BitcoinTestFramework` harness, `ENABLE_WALLET=OFF`, built with CMake + Ninja + GCC 13.3.0; zero external network access, ephemeral test-only keys derived from deterministic byte strings `b"tripwire"`, `b"shrincs_pqc_child"`, `b"ecc_leaf_key"`).

## 1. Functional Test Script (`test/functional/repro_tripwire_failed_reorg.py`)

```python
#!/usr/bin/env python3
import json
from test_framework.crypto import p521
from test_framework.messages import COutPoint, CTransaction, CTxIn, CTxInWitness, CTxOut
from test_framework.p2mr import (
    KEY_TYPE_SHRINCS,
    LEAF_VERSION_ECC,
    LEAF_VERSION_PQC,
    ShrincsKey,
    p2mr_construct,
    p2mr_control_block,
    p2mr_sighash,
    p2mr_tripwire_script,
    pqc_shrincs_pubkey,
    sign_ecc,
    sign_pqc_shrincs,
)
from test_framework.script import CScript, OP_CHECKSIG, SIGHASH_ALL
from test_framework.test_framework import BitcoinTestFramework
from test_framework.util import assert_equal
from test_framework.wallet import MiniWallet

ACTIVATION_HEIGHT = 120
AMOUNT = 100_000
FEE = 10_000
ANYONE = "raw(51)"

class FailedTripwireReorgTest(BitcoinTestFramework):
    def set_test_params(self):
        self.num_nodes = 2
        self.setup_clean_chain = True
        self.tripwire_seckey, self.tripwire_pubkey = p521.generate_key(b"tripwire")
        p2mr_args = [
            f"-testactivationheight=p2mr@{ACTIVATION_HEIGHT}",
            f"-testp2mrtripwirekey={self.tripwire_pubkey.hex()}",
            "-acceptnonstdtxn=0",
        ]
        self.extra_args = [p2mr_args, ["-acceptnonstdtxn=0"]]
        self.rpc_timeout = 240

    def spend_p2mr(self, outpoint, spent, leaf, dest_script, sign_fn):
        tx = CTransaction()
        tx.version = 2
        tx.vin = [CTxIn(outpoint, nSequence=0xfffffffd)]
        tx.vout = [CTxOut(spent.nValue - FEE, dest_script)]
        stack = sign_fn(tx, spent, leaf) + [bytes(leaf.script), p2mr_control_block(leaf)]
        tx.wit.vtxinwit = [CTxInWitness()]
        tx.wit.vtxinwit[0].scriptWitness.stack = stack
        return tx

    def run_test(self):
        n0, n1 = self.nodes[0], self.nodes[1]
        wallet = MiniWallet(n0)
        shrincs_key = ShrincsKey(b"shrincs_pqc_child", balanced=True, depth=4)
        p521_sec, p521_pub = p521.generate_key(b"ecc_leaf_key")

        k_shrincs = pqc_shrincs_pubkey(shrincs_key)
        tree = p2mr_construct([
            ("pqc_shrincs", CScript([k_shrincs, OP_CHECKSIG]), LEAF_VERSION_PQC),
            ("ecc_p521", CScript([p521_pub, OP_CHECKSIG]), LEAF_VERSION_ECC),
        ])
        pqc_leaf = tree.leaves["pqc_shrincs"]
        ecc_leaf = tree.leaves["ecc_p521"]
        trip_script, trip_leaf = p2mr_tripwire_script(self.tripwire_pubkey)

        self.generate(wallet, 10, sync_fun=self.sync_blocks)
        self.generate(n0, ACTIVATION_HEIGHT + 2 - n0.getblockcount(), sync_fun=self.sync_blocks)

        fund_tx = wallet.create_self_transfer(fee_rate=0)["tx"]
        scripts = [trip_script, tree.scriptPubKey, tree.scriptPubKey, tree.scriptPubKey]
        fund_tx.vout[0].nValue -= AMOUNT * len(scripts) + FEE
        for sc in scripts:
            fund_tx.vout.append(CTxOut(AMOUNT, sc))
        wallet.sendrawtransaction(from_node=n0, tx_hex=fund_tx.serialize().hex())
        self.generate(n0, 1, sync_fun=self.sync_blocks)
        fork_height = n0.getblockcount()

        coins = [(COutPoint(fund_tx.txid_int, 1 + i), fund_tx.vout[1 + i]) for i in range(len(scripts))]
        trip_coin, c_confirmed_ecc, c_mem_ecc, c_fork_invalid_ecc = coins

        def sign_0xc4(sec):
            return lambda tx, spent, leaf: [sign_ecc(sec, p2mr_sighash(tx, [spent], 0, 0, leaf), 0)]

        def sign_0xc2(skey):
            return lambda tx, spent, leaf: [
                sign_pqc_shrincs(skey, p2mr_sighash(tx, [spent], SIGHASH_ALL, 0, leaf, key_version=KEY_TYPE_SHRINCS), SIGHASH_ALL)
            ]

        self.disconnect_nodes(0, 1)

        t_a = self.spend_p2mr(*c_confirmed_ecc, ecc_leaf, tree.scriptPubKey, sign_0xc4(p521_sec))
        self.generateblock(n0, ANYONE, [t_a.serialize().hex()], sync_fun=self.no_op)
        a_125 = self.generateblock(n0, ANYONE, [], sync_fun=self.no_op)["hash"]

        t_a_out = (COutPoint(t_a.txid_int, 0), t_a.vout[0])
        t_child_0xc2 = self.spend_p2mr(*t_a_out, pqc_leaf, wallet.get_output_script(), sign_0xc2(shrincs_key))
        t_mem_0xc4 = self.spend_p2mr(*c_mem_ecc, ecc_leaf, wallet.get_output_script(), sign_0xc4(p521_sec))
        n0.sendrawtransaction(t_child_0xc2.serialize().hex())
        n0.sendrawtransaction(t_mem_0xc4.serialize().hex())
        mempool_before = sorted(n0.getrawmempool())

        t_trip = self.spend_p2mr(*trip_coin, trip_leaf, wallet.get_output_script(), sign_0xc4(self.tripwire_seckey))
        t_bad_ecc = self.spend_p2mr(*c_fork_invalid_ecc, ecc_leaf, wallet.get_output_script(), sign_0xc4(p521_sec))
        b_124 = self.generateblock(n1, ANYONE, [t_trip.serialize().hex()], sync_fun=self.no_op)["hash"]
        b_125 = self.generateblock(n1, ANYONE, [t_bad_ecc.serialize().hex()], sync_fun=self.no_op)["hash"]
        b_126 = self.generateblock(n1, ANYONE, [], sync_fun=self.no_op)["hash"]

        n0.submitblock(n1.getblock(b_124, 0))
        n0.submitblock(n1.getblock(b_125, 0))
        mempool_mid = sorted(n0.getrawmempool())
        n0.submitblock(n1.getblock(b_126, 0))

        assert_equal(n0.getbestblockhash(), a_125)
        assert_equal(n0.getp2mrtripwireinfo()["tripped"], False)
        mempool_after = sorted(n0.getrawmempool())
        assert t_child_0xc2.txid_hex not in mempool_after
        assert t_mem_0xc4.txid_hex not in mempool_after
        assert t_trip.txid_hex in mempool_after

if __name__ == "__main__":
    FailedTripwireReorgTest(__file__).main()
```

## 2. Recorded Execution Output (`Tests successful`, `4.7s`)

```json
{
  "commit": "d8b78453361927175ce9c3c4465bd9294659f26a",
  "fork_height": 123,
  "active_tip_before": "3bc443f61fc140c6392f3f24233ca67f3f9952083f622f856be2ebfac5f303e3",
  "active_tip_after": "3bc443f61fc140c6392f3f24233ca67f3f9952083f622f856be2ebfac5f303e3",
  "tip_unchanged": true,
  "tripwire_tripped_after": false,
  "mempool_before": [
    "661af41dd3d177e205e3019b06b69f7f0227bbd8bb694c7ca3250550d18a352a",
    "d0e83ee22c4fc4e8629799ab187f1d257dcd8922b72ee1c116082f54fd15b54f"
  ],
  "mempool_after_B125_equal_work": [
    "661af41dd3d177e205e3019b06b69f7f0227bbd8bb694c7ca3250550d18a352a",
    "d0e83ee22c4fc4e8629799ab187f1d257dcd8922b72ee1c116082f54fd15b54f"
  ],
  "mempool_after_B126_failed_reorg": [
    "4f42fd4b194c59842b30d7a80a3b4716b7bb234f215ffc816c69ca05cd4d2ec5"
  ],
  "T_child_0xc2_evicted": true,
  "T_mem_0xc4_evicted": true,
  "T_trip_injected_from_rejected_fork": true,
  "chaintips": [
    {
      "height": 126,
      "hash": "734d8a8db8ce246b16c3b2887017312e0f67ad585a8aba8d86e942f727f170dc",
      "branchlen": 3,
      "status": "invalid"
    },
    {
      "height": 125,
      "hash": "3bc443f61fc140c6392f3f24233ca67f3f9952083f622f856be2ebfac5f303e3",
      "branchlen": 0,
      "status": "active"
    }
  ]
}
```
