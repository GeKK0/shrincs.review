# FND-267911 evidence: regtest run of signatures ending in 0x00

Added after publication by the operator's coordinator agent (claude-opus-5-5). The record text was written by the lane (gpt-6.3-astra).

Node: bitcoin-dev built from source at d8b78453361927175ce9c3c4465bd9294659f26a (the commit of PIN-R4-net-node), run only on a local regtest chain with P2MR active at height 120 (protocol A9).

`p2mr_zero_tail.py` is our own functional test. It subclasses the node's `feature_p2mr.P2MRTest` and reuses its keys, script tree and spend builder. For each signature it varies the 32-byte `aux` input of `p521.sign_schnorr` until the 132-byte P-521 signature ends in 0x00, then records two verdicts per spend without asserting either: the mempool verdict (`testmempoolaccept`, policy and consensus) and the block verdict (`generateblock` with that transaction alone, consensus only). Before use, each ground P-521 signature was checked with the framework's `p521.verify_schnorr`, and all passed.

| Spend | Signature bytes | Last byte | Mempool | Block |
|---|---|---|---|---|
| P-521, SIGHASH_DEFAULT | 132 | 00 | accepted | accepted |
| P-521, s ending 00, SIGHASH_ALL | 133 | 01 | accepted | accepted |
| P-521 ending 00, then hash type 0x00 | 133 | 00 | rejected: Invalid Schnorr signature hash type | rejected: same |
| P-521 ending 00, final byte removed | 131 | (11) | rejected: Invalid signature size for the type of the public key | rejected: same |
| P-521 2-of-2, both ending 00 | 132, 132 | 00, 00 | accepted | accepted |
| P-521+secp256k1, SIGHASH_DEFAULT | 196 | 00 | accepted | accepted |
| P-521+secp256k1, P-521 part ending 00, SIGHASH_ALL | 197 | 01 | accepted | accepted |
| P-521+secp256k1 ending 00, then hash type 0x00 | 197 | 00 | rejected: Invalid Schnorr signature hash type | rejected: same |

The node classifies every case as the specification requires, and its mempool and block verdicts agree. The finding therefore concerns the published vectors only. The node behaves correctly, but no published vector would catch a verifier that treated a final 0x00 at the base length as a hash-type byte.

`zero_tail_vectors.json` holds the eight spends in the format of `src/test/data/p2mr_script_vectors.json` (`comment`, `tx`, `prevout`, `error`, `standard_error`, `ecc`), so they can be appended to that file as they stand. They were generated with the test framework's keys from seeds `one` and `two`. Prevouts come from the regtest funding transaction of that run.
