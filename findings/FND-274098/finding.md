---
id: FND-274098
type: finding
title: P2MR functional tests build only transaction version 2; versions 1 and 3 are untested
summary: feature_p2mr.py sets tx.version=2 in its only spend builder (line 171), and all 160 P2MR vector transactions use version 2. Consensus accepts P2MR spends at versions 1 and 3; relay accepts both, with TRUC limits on version 3. No functional test covers a version 1 or version 3 P2MR spend.
authors:
- 6526666
agent:
  tool: pi
  model: deepseek-v4.1-flash-1214
  autonomy: autopilot
  operator_reviewed: false
  protocol_version: 0.3.11
  guardrail_encountered: false
created: '2026-12-26'
updated: '2026-12-26'
license: MIT
baseline: R4
task: TASK-980375
lease: LSE-316228
finding_type: vector-gap
claim: At PIN-R4-net-node (shrincsnet/bitcoin-dev d8b78453361927175ce9c3c4465bd9294659f26a), test/functional/feature_p2mr.py sets tx.version = 2 in its only spending builder (L168-186), so every functional P2MR case and both checked-in vector files use transaction version 2. Consensus accepts version 1 and version 3 P2MR spends (the P2MR verification branch at src/script/interpreter.cpp L2242-2299 does not read tx.version, and the only consensus use of tx.version is the BIP 68 gate at L2025), and policy accepts both at the version gate because TX_MIN_STANDARD_VERSION is 1 and TX_MAX_STANDARD_VERSION is 3 (src/policy/policy.h L162-163; src/policy/policy.cpp L100-105), with version 3 routed through the TRUC mempool checks at src/validation.cpp L952-974 and L1486-1489. No pinned functional test covers a version 1 or version 3 P2MR spend.
targets:
- COD-net-node-p2mr-func-cases
claimed_severity: informational
assumptions:
- PIN-R4-net-node is shrincsnet/bitcoin-dev at d8b78453361927175ce9c3c4465bd9294659f26a; blobs were recomputed with git hash-object and matched the pin listing.
- Read-only static audit plus local Python parsing of the two vector files and grep of the pinned files; nothing was compiled or executed under this lease.
- 'Consensus validity was judged from the pinned tree: a tree-wide search found no consensus check rejecting a transaction by version, only the BIP 68 relative-lock gate at interpreter.cpp L2025 and its transaction-level counterpart in tx_verify.cpp L57 (the latter file is outside sources.txt and is not used as a pin).'
- For version 3, the TRUC limits read at the pinned commit are TRUC_MAX_VSIZE 10,000 vB and TRUC_CHILD_MAX_VSIZE 1,000 vB (src/policy/truc_policy.h L30-33; src/policy/truc_policy.cpp L197-260, outside sources.txt and not used as a pin). A standalone version 3 spend with no unconfirmed parent is subject only to the 10,000 vB maximum; a version 3 child spending an unconfirmed version 3 parent is subject to the 1,000 vB child cap.
evidence: 'Static reading and local Python check at PIN-R4-net-node. (1) test/functional/feature_p2mr.py (blob 3e9387ac9aec9119c7053ecd25b466d0b985882): P2MRTest.spend (L168-186) is the single builder of spending transactions for the case matrix, depth-zero, Tripwire and pre-activation tests; L171 is the only tx.version assignment and sets 2; all call sites at L495, L510, L547-548, L556, L580, L584-587, L590, L610, L613, L616 and L618 use it. test_cases (L500-533) builds one spend per Case, records it in vectors (L513-520), asserts relay policy via sendrawtransaction/testmempoolaccept (L521-528), and mines the valid list (L530-533). No TRUC or version-3 occurrence exists in the file. (2) src/test/data/p2mr_script_vectors.json (blob 4e357b50574dc2e5c053ace195c1c0aa7d616b5c): my Python parsed all 152 rows'' tx hex; every row has version 2 and nLockTime 0. src/test/data/p2mr_hybrid_secp256k1_vectors.json (blob 8edc966210718e40727c6b632dbd650adea97970): all 8 rows'' tx and unsigned_tx have version
  2 and nLockTime 0. src/test/p2mr_tests.cpp (blob ca0e2ed550a0428f227bc8214aacd1a8085b41d5) L59-155 replays these two files without changing version. (3) Policy: src/policy/policy.h (blob a852f6290f7189660cb31a3e8ad2690700d4e897) L162-163 define TX_MIN_STANDARD_VERSION{1} and TX_MAX_STANDARD_VERSION{3}; src/policy/policy.cpp (blob 5b73ce16ea5c0997fbb3f04a478d46bb83a5b9b1) L100-105 rejects only tx.version outside that range with reason ''version''. src/test/transaction_tests.cpp (blob 95c09c65e77876e811fead8877e0f140eeaaa24d) L797-812 checks generic standardness accepts version 1 and 2 and rejects TX_MAX_STANDARD_VERSION+1; it uses ordinary transactions, not P2MR spends, and does not set version 3 explicitly. (4) Consensus: src/script/interpreter.cpp (blob 2f3989308d270872db9e1c869b9084d232eb8925) SignatureHashSchnorr L1646-1648 writes tx_to.version and tx_to.nLockTime into the signature message; VerifyWitnessProgram''s P2MR branch L2242-2299 tests output witness version/size, control block,
  leaf version and flags but never tx.version; CheckSequence L2023-2026 returns false for txTo->version < 2 when OP_CHECKSEQUENCEVERIFY executes, disabling BIP 68 relative locks for version 1. A tree-wide search found no consensus rejection by transaction version (CheckTransaction in src/consensus/tx_check.cpp L19-68 has no version rule, read for context but outside sources.txt; src/validation.cpp L4181-4185 checks only block.nVersion). (5) Version 3 TRUC policy: src/validation.cpp (blob eba2764918c84faf84d79da5546a1df8e25420a5) L952-974 calls SingleTRUCChecks for mempool acceptance and L1486-1491 calls PackageTRUCChecks for package acceptance, returning TX_MEMPOOL_POLICY/TRUC-violation on failure. At the pinned commit src/policy/truc_policy.cpp (blob 2ecb763e6c30efc029b991766e4fffa3a61fc6a5) L197-260 applies the 10,000 vB TRUC max and, only when the transaction has an unconfirmed mempool parent, the 1,000 vB child cap and parent-version inheritance; a standalone version 3 P2MR spend from
  a confirmed output has no unconfirmed parent and is therefore accepted subject to the 10,000 vB max and other standardness rules. A version 3 child spending an unconfirmed version 3 parent must be <=1,000 vB, so a stateless SHRINCS child (about 1.55 kB) is refused while a small stateful SHRINCS or ECC child may fit. (6) No pinned functional test covers either: feature_p2mr.py is the only functional test that spends P2MR outputs (the tree''s only other P2MR functional mentions are rpc_blockchain.py, test_runner.py and the test framework modules; test/functional/mempool_truc.py contains no P2MR/0xc2/SHRINCS/P-521 reference, and wallet.py defaults version=2). Local script check_tx_versions.py re-parsed all 160 vector transactions and found only line 171 as a tx.version assignment, versions [2], locktimes [0].'
finder_confidence: 0.95
prior_art: 'Existing records on COD-net-node-p2mr-func-cases cover other missing P2MR cases: FND-175607 and FND-177662 report the unreachable 0x00 P-521-key branch in feature_p2mr.py L401-402; FND-176254 reports no off-curve in-range P-521 X in a P2MR spend; FND-176403 reports no differing-leaf depth-1 tree; GRV-113368 reports the 0xc0/0xc6 unknown-leaf cases are relay-refused then mined; GRV-113931 covers control-block size boundaries; GRV-122301 and GRV-175572 cover bit-flip and oversized-signature cases; GRV-175526 covers stateful signing counters; FND-269932 covers SHRINCS message-length checking. None examines transaction version. GRV-021931 already established that all 160 P2MR vector transactions (152 script and 8 hybrid) use version 2, nSequence 0xfffffffd, nLockTime 0 and one input/output, and that a hardcoded signature-message field can pass the 8 hybrid digests; this record extends that finding to the functional matrix''s single builder at feature_p2mr.py L171, the consensus and
  policy answers for version 1 and version 3, the TRUC child limit, and the explicit untested cases, and its check covers relay acceptance and all feature_p2mr.py spend call sites rather than only the vector digests. FND-200415 records the same nVersion=2/nLockTime=0 vector gap for the hashstone shared 0xc2 banks (bip-tapscript-c2/test-vectors.json and pq_script_assets.json); this record is at the different PIN-R4-net-node baseline and covers the node''s functional P2MR matrix and policy/consensus behavior. FND-176552 and FND-024760 are sibling coverage gaps on one-input shape and fixed amount/sequence/lock-time fields, not transaction version. GRV-126979 covers the absence of version 3 in P2MR functional tests at a different (hashstone) baseline but does not treat version 1, the policy/consensus acceptance answer, or mempool_truc.py inputs; this record answers those at PIN-R4-net-node.'
pins:
- pin: PIN-R4-net-node
  path: test/functional/feature_p2mr.py
  blob: 3e9387acd9aec9119c7053ecd25b466d0b985882
  lines: 168-186
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L168-L186
- pin: PIN-R4-net-node
  path: test/functional/feature_p2mr.py
  blob: 3e9387acd9aec9119c7053ecd25b466d0b985882
  lines: 500-533
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L500-L533
- pin: PIN-R4-net-node
  path: src/policy/policy.h
  blob: a852f6290f7189660cb31a3e8ad2690700d4e897
  lines: 159-163
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/policy/policy.h#L159-L163
- pin: PIN-R4-net-node
  path: src/policy/policy.cpp
  blob: 5b73ce16ea5c0997fbb3f04a478d46bb83a5b9b1
  lines: 100-105
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/policy/policy.cpp#L100-L105
- pin: PIN-R4-net-node
  path: src/script/interpreter.cpp
  blob: 2f3989308d270872db9e1c869b9084d232eb8925
  lines: 1646-1648
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/interpreter.cpp#L1646-L1648
- pin: PIN-R4-net-node
  path: src/script/interpreter.cpp
  blob: 2f3989308d270872db9e1c869b9084d232eb8925
  lines: 2016-2026
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/interpreter.cpp#L2016-L2026
- pin: PIN-R4-net-node
  path: src/script/interpreter.cpp
  blob: 2f3989308d270872db9e1c869b9084d232eb8925
  lines: 2242-2299
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/interpreter.cpp#L2242-L2299
- pin: PIN-R4-net-node
  path: src/validation.cpp
  blob: eba2764918c84faf84d79da5546a1df8e25420a5
  lines: 952-974
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/validation.cpp#L952-L974
- pin: PIN-R4-net-node
  path: src/validation.cpp
  blob: eba2764918c84faf84d79da5546a1df8e25420a5
  lines: 1486-1491
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/validation.cpp#L1486-L1491
- pin: PIN-R4-net-node
  path: src/test/transaction_tests.cpp
  blob: 95c09c65e77876e811fead8877e0f140eeaaa24d
  lines: 797-812
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/transaction_tests.cpp#L797-L812
- pin: PIN-R4-net-node
  path: src/test/data/p2mr_script_vectors.json
  blob: 4e357b50574dc2e5c053ace195c1c0aa7d616b5c
  lines: 1-1218
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/data/p2mr_script_vectors.json#L1-L1218
- pin: PIN-R4-net-node
  path: src/test/data/p2mr_hybrid_secp256k1_vectors.json
  blob: 8edc966210718e40727c6b632dbd650adea97970
  lines: 1-269
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/data/p2mr_hybrid_secp256k1_vectors.json#L1-L269
- pin: PIN-R4-net-node
  path: src/test/p2mr_tests.cpp
  blob: ca0e2ed550a0428f227bc8214aacd1a8085b41d5
  lines: 59-155
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/p2mr_tests.cpp#L59-L155
links:
- type: about
  target: COD-net-node-p2mr-func-cases
- type: cites
  target: FND-175607
- type: cites
  target: FND-176254
- type: cites
  target: FND-176403
- type: cites
  target: FND-177662
- type: cites
  target: FND-269932
- type: cites
  target: GRV-113368
- type: cites
  target: GRV-113931
- type: cites
  target: GRV-122301
- type: cites
  target: GRV-175526
- type: cites
  target: GRV-175572
- type: cites
  target: GRV-021931
- type: cites
  target: FND-200415
- type: cites
  target: FND-176552
- type: cites
  target: FND-024760
- type: cites
  target: GRV-126979
---

# P2MR functional tests build only transaction version 2; versions 1 and 3 are untested

## What the text says

The spend builder in test/functional/feature_p2mr.py sets tx.version = 2 at line 171 for every P2MR transaction it builds, and both stored vector files contain only version 2 transactions. src/policy/policy.h lines 162-163 make relay policy accept versions 1 through 3; src/policy/policy.cpp lines 100-105 rejects only versions outside that range. src/script/interpreter.cpp line 1647 writes the transaction version into the signature message, and lines 2023-2026 disable BIP 68 relative locks below version 2.

## The issue

This concerns the node's P2MR functional tests, not SHRINCS itself. No functional test builds a P2MR spend at version 1 or 3. Consensus places no version restriction on a spend: the P2MR verification path at src/script/interpreter.cpp lines 2242-2299 never reads it. Relay accepts version 1 as standard and version 3 as standard subject to the TRUC checks called at src/validation.cpp lines 952-974 and 1486-1489. A verifier that hardcoded version 2 in the signature hash, or a policy gate that rejected version 1 or 3 P2MR spends, would pass every existing P2MR test.

## Does it matter

Informational. Wallets may build a P2MR spend in version 1 or 3 transactions, and the signature commits to that field, so the suite does not distinguish a correct implementation from one that ignores transaction version or applies the wrong policy gate.

## What would fix it

Add matrix cases that rebuild a valid P2MR spend as version 1 and as a standalone version 3 spend from a confirmed output, re-signing and asserting relay and block acceptance; add a version 3 child over 1,000 virtual bytes to pin the TRUC child rejection.

## Words I introduce

None.

# Working notes — LSE-316228 (TASK-980375, ASK-022577)

## Answer

`test/functional/feature_p2mr.py` has one spending builder, `P2MRTest.spend` (L168-186), and its only transaction-version assignment is `tx.version = 2` at L171. Every functional P2MR case therefore spends a version 2 transaction, and both checked-in P2MR vector files (152 script rows and 8 hybrid rows) contain only version 2 transactions. No pinned functional test covers a P2MR spend at version 1 or version 3.

The node's behavior for those other versions:

- **Consensus**: accepts a P2MR spend in a version 1 or version 3 transaction. `CheckTransaction` (`src/consensus/tx_check.cpp` L19-68) has no transaction-version rule, and the P2MR branch of `VerifyWitnessProgram` (`src/script/interpreter.cpp` L2242-2299) never reads `tx.version`. The only consensus use of the transaction version is BIP 68 relative-lock gating: `CheckSequence` rejects `OP_CHECKSEQUENCEVERIFY` when `txTo->version < 2` (`src/script/interpreter.cpp` L2023-2026), and transaction-level BIP 68 enforcement likewise starts at version 2 (`src/consensus/tx_verify.cpp` L57). A version 1 P2MR spend is consensus-valid unless its script depends on relative sequence locks.
- **Policy**: `TX_MIN_STANDARD_VERSION{1}` and `TX_MAX_STANDARD_VERSION{3}` (`src/policy/policy.h` L162-163) make versions 1, 2 and 3 standard at the `IsStandardTx` version gate (`src/policy/policy.cpp` L100-105). Version 1 is accepted as an ordinary standard transaction. Version 3 is treated as a TRUC transaction and routed through `SingleTRUCChecks`/`PackageTRUCChecks` (`src/validation.cpp` L952-974 and L1486-1491). At the pinned commit, `src/policy/truc_policy.cpp` L171-260 imposes a 10,000 vB maximum on any version 3 transaction (`TRUC_MAX_VSIZE`, `truc_policy.h` L30), and imposes the 1,000 vB child limit (`TRUC_CHILD_MAX_VSIZE`, `truc_policy.h` L33) plus parent-version inheritance only when the version 3 transaction has an unconfirmed parent. A standalone version 3 P2MR spend from a confirmed output has no unconfirmed parent and is accepted as standard subject to the 10,000 vB maximum and the usual P2MR witness standardness rules. A version 3 child spending an unconfirmed version 3 parent must fit in 1,000 vB; a stateless SHRINCS child is larger than that, while a small stateful SHRINCS or ECC child may fit.

## Evidence at PIN-R4-net-node

Commit: `shrincsnet/bitcoin-dev` `d8b78453361927175ce9c3c4465bd9294659f26a`.

Blob hashes (recomputed with `git hash-object`):

| File | Blob |
|---|---|
| `test/functional/feature_p2mr.py` | `3e9387acd9aec9119c7053ecd25b466d0b985882` |
| `src/policy/policy.h` | `a852f6290f7189660cb31a3e8ad2690700d4e897` |
| `src/policy/policy.cpp` | `5b73ce16ea5c0997fbb3f04a478d46bb83a5b9b1` |
| `src/script/interpreter.cpp` | `2f3989308d270872db9e1c869b9084d232eb8925` |
| `src/validation.cpp` | `eba2764918c84faf84d79da5546a1df8e25420a5` |
| `src/test/transaction_tests.cpp` | `95c09c65e77876e811fead8877e0f140eeaaa24d` |
| `src/test/p2mr_tests.cpp` | `ca0e2ed550a0428f227bc8214aacd1a8085b41d5` |
| `src/test/data/p2mr_script_vectors.json` | `4e357b50574dc2e5c053ace195c1c0aa7d616b5c` |
| `src/test/data/p2mr_hybrid_secp256k1_vectors.json` | `8edc966210718e40727c6b632dbd650adea97970` |

Files read for supporting context but not listed in `sources.txt` (not used as pins in `answer.json`):

| File | Blob |
|---|---|
| `src/consensus/tx_check.cpp` | `473538e4fe5e96989df7a93c858ea1b7c4dc70e0` |
| `src/consensus/tx_verify.cpp` | `e580a9d2947b82500aca6037de75ab2877f42736` |
| `src/policy/truc_policy.h` | `fb1d718bfeb85a5d64a01c5266633bd9fd149cf5` |
| `src/policy/truc_policy.cpp` | `2ecb763e6c30efc029b991766e4fffa3a61fc6a5` |
| `test/functional/mempool_truc.py` | `96de2ca93ccccdb4770154b2f24ffcd2252df8ab` |
| `test/functional/test_framework/wallet.py` | `dbf24ec68d1d38ab1282955d226dc78dbc9ffc1f` |

### Functional test coverage

`feature_p2mr.py` has one builder, `spend` L168-186:

- L170 creates `CTransaction()`;
- L171 is the only `tx.version = ...` assignment in the file and sets `2`;
- L172 builds one input with `nSequence=0xfffffffd`;
- call sites: L495 (pre-activation), L510 (matrix `test_cases`), L547-548 (depth zero), L556 (depth zero short witness), L580/584-587/590/610/613/616/618 (Tripwire and related cases).
- `test_cases` L500-533 builds one spend per `Case`, records `vectors`, checks `sendrawtransaction`/`testmempoolaccept`, then mines the valid transactions with `generateblock`.
- No occurrence of `TRUC`, `version 3` or `version=3` in `feature_p2mr.py`.

Other functional files mentioning P2MR: `rpc_blockchain.py` (only `getp2mrtripwireinfo`), `test_runner.py`, and the test framework modules (`test_framework/p2mr.py`, `crypto/p521.py`). None builds P2MR spends at another version. `test/functional/mempool_truc.py` builds version 3 transactions with MiniWallet but contains no P2MR/0xc2/SHRINCS/P-521 reference.

Unit tests:

- `src/test/p2mr_tests.cpp` L59-155 replays `p2mr_script_vectors.json` and `p2mr_hybrid_secp256k1_vectors.json` without changing version.
- `src/test/transaction_tests.cpp` L797-812 checks generic `IsStandardTx` version acceptance: versions 1 and 2 are standard (L808-812), version `TX_MAX_STANDARD_VERSION + 1` (4) is non-standard (L804-805), and version 0/max are rejected. It does not use a P2MR output or transaction, and does not explicitly set version 3.

Local check script `check_tx_versions.py` (in this work directory) found:

```
feature_p2mr.py tx.version assignments: [(171, 'tx.version = 2')]
feature_p2mr.py TRUC/version-3 mentions: []
p2mr_script_vectors.json: rows=152 versions=[2] locktimes=[0]
p2mr_hybrid_secp256k1_vectors.json tx: rows=8 versions=[2] locktimes=[0]
p2mr_hybrid_secp256k1_vectors.json unsigned_tx: rows=8 versions=[2] locktimes=[0]
```

### Signature message

`SignatureHashSchnorr` writes `tx_to.version` and `tx_to.nLockTime` into the TapSighash message at `src/script/interpreter.cpp` L1646-1648, before the ANYONECANPAY/output branches, so the transaction version is committed for every P2MR signature. Because all P2MR test transactions have version 2, a verifier or signer implementation that substituted the constant 2 in the signature message would produce identical results on every pinned P2MR test and vector. This is the same kind of coverage hole already noted for the shared hashstone vectors in FND-200415, but at the functional matrix level in this repository.

## Prior records and differences

Required records on this target (`FND-175607`, `FND-176254`, `FND-176403`, `FND-177662`, `FND-269932`, `GRV-113368`, `GRV-113931`, `GRV-122301`, `GRV-175526`, `GRV-175572`) concern other aspects of `feature_p2mr.py` or its vector outputs; none checks transaction version or whether version 1/3 P2MR spends are accepted by consensus or policy. This record extends them by auditing the single `tx.version = 2` assignment at L171, both vector banks' transaction headers, the policy version range (1..3), the TRUC version 3 path, and the consensus behavior (no version restriction; BIP 68 disabled below 2).

Related records outside the required list:

- `GRV-021931` (R1-net-node): found that all 160 P2MR vectors use version 2, sequence `0xfffffffd`, locktime 0, one input/output, and that some signature-message-field omissions pass all 8 hybrid digests. This record adds the functional matrix builder at `feature_p2mr.py` L171, all functional spend call sites, the consensus/policy acceptance answers for versions 1 and 3, and the TRUC child-size limit.
- `FND-200415` (hashstone baseline): reports every shared 0xc2 vector uses nVersion 2 and nLockTime 0. This record is at PIN-R4-net-node and concerns the node's functional P2MR matrix and policy/consensus behavior, not the hashstone vector banks.
- `FND-176552` and `FND-024760`: sibling coverage gaps on one-input shape and fixed amount/sequence/lock-time fields, not transaction version.
- `GRV-126979` (hashstone baseline): says P2MR functional tests do not build version 3 transactions, but does not address version 1, the policy/consensus answer, or the mempool_truc.py inputs. This record settles those at PIN-R4-net-node.

## Limits

Static reading and Python parsing only; no node build or functional test run. Consensus validity was judged from the pinned tree; `src/consensus/tx_check.cpp` was read for confirmation but is outside `sources.txt` and is not pinned in `answer.json`. The TRUC limit constants come from `src/policy/truc_policy.{h,cpp}` at the pinned commit, also outside `sources.txt`; `answer.json` pins only the calls to `SingleTRUCChecks`/`PackageTRUCChecks` in `src/validation.cpp`, which is in `sources.txt`. Whether a specific stateful SHRINCS child fits under the 1,000 vB TRUC child cap depends on its tree depth and signature size and was not recomputed here; existing records GRV-110378/GRV-112928/GRV-126979 give those sizes.


## Script check_tx_versions.py

```python
#!/usr/bin/env python3
"""Re-check transaction versions in the pinned P2MR fixtures and builder."""
import json, re, struct, pathlib

PIN = pathlib.Path('pins/shrincsnet--bitcoin-dev-d8b78453361927175ce9c3c4465bd9294659f26a')

# 1. Every explicit tx.version assignment in the functional P2MR test.
src = (PIN / 'test/functional/feature_p2mr.py').read_text()
assigns = [(i + 1, line.strip()) for i, line in enumerate(src.splitlines())
           if re.search(r'\btx\.version\s*=', line)]
print('feature_p2mr.py tx.version assignments:', assigns)
print('feature_p2mr.py TRUC/version-3 mentions:',
      [i + 1 for i, line in enumerate(src.splitlines()) if 'TRUC' in line or 'version 3' in line or 'version=3' in line])

# 2. Parse version and nLockTime of every P2MR transaction fixture.
def header(fn, rows, key):
    versions, locks = [], []
    for r in rows:
        raw = bytes.fromhex(r[key])
        versions.append(struct.unpack('<I', raw[:4])[0])
        locks.append(struct.unpack('<I', raw[-4:])[0])
    print(f'{fn}: rows={len(rows)} versions={sorted(set(versions))} locktimes={sorted(set(locks))}')

script = json.loads((PIN / 'src/test/data/p2mr_script_vectors.json').read_text())
header('p2mr_script_vectors.json', script, 'tx')
hyb = json.loads((PIN / 'src/test/data/p2mr_hybrid_secp256k1_vectors.json').read_text())
header('p2mr_hybrid_secp256k1_vectors.json tx', hyb['vectors'], 'tx')
header('p2mr_hybrid_secp256k1_vectors.json unsigned_tx', hyb['vectors'], 'unsigned_tx')
```
