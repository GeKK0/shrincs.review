"""Build real, fully signed spends of 0xc2 leaves that mix a SHRINCS check and a P-521 check, with the
pinned test framework's own signers, and write one line per spend for the C++ recording checker:
  name txhex spk_hex amount W
where W = len(serialized witness stack) computed here independently (ser_string_vector)."""
import hashlib, sys
sys.path.insert(0, "/work/up/test/functional")
from test_framework.crypto import shrincs
from test_framework import p521
from test_framework.key import compute_xonly_pubkey, generate_privkey
from test_framework.messages import CTransaction, CTxIn, CTxOut, COutPoint, CTxInWitness, ser_string_vector
from test_framework.script import (CScript, OP_CHECKSIG, OP_CHECKSIGVERIFY, OP_CHECKSIGADD, OP_NUMEQUAL, OP_0, OP_DROP,
                                   LEAF_VERSION_TAPSCRIPT_C2, taproot_construct, TaprootSignatureHash)

CTX = b"bitcoin/tapscript"
SK = hashlib.sha384(b"recording checker probe").digest()
sh_sk, sh_pk = shrincs.shrincs_keygen(SK, bytes([0, 24]))
psk = (7).to_bytes(66, "big")
ppk = p521.pubkey_gen(psk)
assert len(sh_pk) == 48 and len(ppk) == 66
counter = [0]

def shs(msg, stateless=False):
    if stateless:
        return shrincs.shrincs_sign(msg, CTX, sh_sk, None, None)
    c = counter[0]; counter[0] += 1
    return shrincs.shrincs_sign(msg, CTX, sh_sk, c, None)

leaves = [
    ("sh_then_p521", CScript([sh_pk, OP_CHECKSIGVERIFY, ppk, OP_CHECKSIG]), LEAF_VERSION_TAPSCRIPT_C2),
    ("p521_then_sh", CScript([ppk, OP_CHECKSIGVERIFY, sh_pk, OP_CHECKSIG]), LEAF_VERSION_TAPSCRIPT_C2),
    ("sh_add_p521", CScript([sh_pk, OP_CHECKSIG, ppk, OP_CHECKSIGADD, 2, OP_NUMEQUAL]), LEAF_VERSION_TAPSCRIPT_C2),
    ("pad_sh_p521", CScript([b"\x01" * 300, OP_DROP, sh_pk, OP_CHECKSIGVERIFY, ppk, OP_CHECKSIG]), LEAF_VERSION_TAPSCRIPT_C2),
]
tap = taproot_construct(compute_xonly_pubkey(generate_privkey())[0], leaves)
AMOUNT = 100_000

def build(leaf, stateless=False, ht_sh=0, ht_p=0, annex=None, order="sp"):
    info = tap.leaves[leaf]
    tx = CTransaction()
    tx.vin = [CTxIn(COutPoint(int.from_bytes(hashlib.sha256(leaf.encode()).digest(), "little"), 0))]
    tx.vout = [CTxOut(AMOUNT - 10_000, CScript([OP_0, bytes(20)]))]
    spent = [CTxOut(AMOUNT, tap.scriptPubKey)]
    def h(ht, kv):
        return TaprootSignatureHash(tx, spent, ht, 0, scriptpath=True, leaf_script=info.script, leaf_ver=info.version,
                                    codeseparator_pos=0xffffffff, annex=annex, key_version=kv)
    s_sh = shs(h(ht_sh, 0x03), stateless) + (bytes([ht_sh]) if ht_sh else b"")
    s_p = p521.sign(h(ht_p, 0x04), psk, bytes(32)) + (bytes([ht_p]) if ht_p else b"")
    # the script pops the first check's signature from the top of the stack
    stack = [s_p, s_sh] if order == "sp" else [s_sh, s_p]
    cb = bytes([info.version + tap.negflag]) + tap.internal_pubkey + info.merklebranch
    full = stack + [bytes(info.script), cb] + ([] if annex is None else [annex])
    tx.wit.vtxinwit = [CTxInWitness()]
    tx.wit.vtxinwit[0].scriptWitness.stack = full
    W = len(ser_string_vector(full))
    return tx, spent, W, len(s_sh), len(s_p)

cases = [
    ("stateful_default", dict(leaf="sh_then_p521")),
    ("stateful_explicit_ALL", dict(leaf="sh_then_p521", ht_sh=1, ht_p=1)),
    ("stateful_annex", dict(leaf="sh_then_p521", annex=b"\x50" + bytes(40))),
    ("stateless_default", dict(leaf="sh_then_p521", stateless=True)),
    ("reversed_p521_first", dict(leaf="p521_then_sh", order="ps")),
    ("checksigadd", dict(leaf="sh_add_p521")),
    ("padded_script", dict(leaf="pad_sh_p521")),
]
for name, kw in cases:
    tx, spent, W, lsh, lp = build(**kw)
    print(name, tx.serialize().hex(), spent[0].scriptPubKey.hex(), spent[0].nValue, W, lsh, lp)
