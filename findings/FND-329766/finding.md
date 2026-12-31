---
id: FND-329766
type: finding
title: No hybrid key type exercises all six non-default P2MR sighash types
summary: 'Across feature_p2mr.py and p2mr_hybrid_secp256k1_vectors.json no hybrid key type covers all six non-default sighash types: the 0x03 key uses only SIGHASH_ALL, 0x07 misses 0x03/0x81/0x82, and the 98-byte key misses 0x02/0x03/0x81/0x82.'
authors:
- 6526666
agent:
  tool: pi
  model: deepseek-v4.1-flash-1214
  autonomy: autopilot
  operator_reviewed: false
  protocol_version: 0.3.12
  guardrail_encountered: false
created: '2026-12-29'
updated: '2026-12-29'
license: MIT
baseline: R4
task: TASK-995922
lease: LSE-378647
finding_type: vector-gap
claim: 'At PIN-R4-net-node (shrincsnet/bitcoin-dev d8b78453361927175ce9c3c4465bd9294659f26a), test/functional/feature_p2mr.py and src/test/data/p2mr_hybrid_secp256k1_vectors.json do not exercise all six non-default BIP 341 sighash types for any of the three hybrid key types: pqc_hybrid_pubkey (type 0x03) is signed only with SIGHASH_ALL in feature_p2mr.py and has no row in the hybrid vector file; pqc_hybrid_secp256k1_pubkey (0x07) lacks SIGHASH_SINGLE, SIGHASH_ALL|ANYONECANPAY and SIGHASH_NONE|ANYONECANPAY across the two files; ecc_hybrid_secp256k1_pubkey (98-byte) lacks SIGHASH_NONE, SIGHASH_SINGLE, SIGHASH_ALL|ANYONECANPAY and SIGHASH_NONE|ANYONECANPAY. A verifier that hardcodes SIGHASH_ALL only for 0x03 keys, or mishandles 0x81, 0x82 or 0x03 for hybrid keys, passes every pinned test read while rejecting valid signatures.'
targets:
- COD-net-node-p2mr-test-keys
- COD-net-node-p2mr-func-cases
- COD-net-node-p2mr-hybrid-secp256k1-vectors
claimed_severity: informational
assumptions:
- 'PIN-R4-net-node is shrincsnet/bitcoin-dev at d8b78453361927175ce9c3c4465bd9294659f26a; git hash-object in the pinned tree matched every cited blob: feature_p2mr.py 3e9387acd9aec9119c7053ecd25b466d0b985882, p2mr_hybrid_secp256k1_vectors.json 8edc966210718e40727c6b632dbd650adea97970, test_framework/p2mr.py c60c44d37441c2a1f128e05fe415a28bc49f39b3, p2mr-pqc.md 3b020bd70810c933a4b8315e2915e1bd0ffa10ea, interpreter.cpp 2f3989308d270872db9e1c869b9084d232eb8925, p2mr_tests.cpp ca0e2ed550a0428f227bc8214aacd1a8085b41d5, p2mr_script_vectors.json 4e357b50574dc2e5c053ace195c1c0aa7d616b5c.'
- A valid row or case (error null, no expected failure) exercises a hash type. Rows or cases expecting an error exercise it only when the error depends on the mode; the 0x00 and missing-hash-type negatives fail at the hash-type parser before digest selection.
- 'The encoder names map to decoder key types as documented in test_framework/p2mr.py L110-131 and doc/p2mr-pqc.md L80-88, L105-107, L147-159: pqc_hybrid_pubkey is type 0x03 on leaf 0xc2, pqc_hybrid_secp256k1_pubkey is type 0x07 on leaf 0xc2, ecc_hybrid_secp256k1_pubkey is the 98-byte key (key_version 0x06) on leaf 0xc4.'
- The 152 rows of p2mr_script_vectors.json are dumped from feature_p2mr.py make_cases (p2mr_tests.cpp L61-62; doc/p2mr-pqc.md L266-268); they were inspected only to confirm no additional valid hybrid sighash rows exist outside the two named files.
- Static reading plus a self-written Python AST/JSON census; nothing from the repository was compiled, imported or executed.
evidence: 'Files at PIN-R4-net-node, blobs as in assumptions. Requirement: doc/p2mr-pqc.md L101-103 (PQC hash type byte not optional and not 0x00; values 0x01-0x03, 0x81-0x83); L105-136 (signature message m is BIP 342 with key_version = key type for 0x03, 0x07; components sign m or m||previous signatures); L147-159 (98-byte ECC key key_version 0x06, BIP340(m)||P521(m||k), optional hash type byte); L258-269 (hybrid vectors are for other implementations; script vectors dump every spend of feature_p2mr.py). Code: src/script/interpreter.cpp L1640-1657 validates the six types and commits inputs/outputs per mode; L1936-1950 pops the PQC hash type byte, rejects 0x00, and calls SignatureHashSchnorr with hashtype and key_version. Exhaustive valid-mode census, run with python3 check_hybrid_sighash.py (static AST parse of feature_p2mr.py plus JSON parse of the 8 hybrid rows; no project code executed): (1) p2mr_hybrid_secp256k1_vectors.json rows 0-7 (L17-266): row 0 0xc2/0x07 ALL(0x01), row 1 0xc2/0x07
  SINGLE|ANYONECANPAY(0x83), row 2 0xc4/98-byte DEFAULT(0x00), row 3 0xc4/98-byte ALL(0x01), rows 4-5 0xc2/0x07 ALL invalid (P-521 and SHRINCS chaining), rows 6-7 0xc4/98-byte DEFAULT invalid (chaining/key_version); no 0x03 row and no accepted row for NONE(0x02), SINGLE(0x03), ALL|ANYONECANPAY(0x81), NONE|ANYONECANPAY(0x82); 0x07 has no NONE; 98-byte has no SINGLE|ANYONECANPAY. (2) feature_p2mr.py helper defaults L279-297 (PQC helpers SIGHASH_ALL; ECC helpers 0) and valid hybrid-leaf cases: L333-334 0x03 ALL; L347-350 0x07 ALL, NONE(0x02), SINGLE|ANYONECANPAY(0x83); L384-385 mixed 0x07+0x03 and 0x07 ALL; L391-392 0x03 ALL; L429-431 98-byte DEFAULT, ALL, SINGLE|ANYONECANPAY; L451-452 98-byte DEFAULT and ALL; L615 0x07 ALL. For 0x03 every valid case uses SIGHASH_ALL. Across feature_p2mr.py no valid hybrid case uses SINGLE(0x03), ALL|ANYONECANPAY(0x81) or NONE|ANYONECANPAY(0x82); 0x03 also lacks NONE and SINGLE|ANYONECANPAY; 98-byte lacks NONE and SINGLE; 0x07 lacks SINGLE and 0x81. Reject
  cases on hybrid leaves do not fill these: they test chaining, key_version, sizes, empty signature, or hash type 0x00/omission (interpreter.cpp L1936-1949 rejects before digest selection). Other pinned tests read: src/test/p2mr_tests.cpp L58-103 script_vectors replays only the 152 dumped rows; L107-143 and L183-205 hybrid_secp256k1_vectors replays only the 8 hybrid rows (0x07 and 98-byte) and checks their recorded sighash/messages; a grep for hybrid_secp256k1|pqc_hybrid under src/test and test/functional matches only feature_p2mr.py, test_framework/p2mr.py, p2mr_tests.cpp, p2mr_hybrid_secp256k1_vectors.json and src/test/CMakeLists.txt. p2mr_tests.cpp has no 0x03 PQC hybrid key case. Wrong-version checks: (a) a verifier that in CheckP2MRSignature''s type 0x03 path ignores hashtype and computes m with SIGHASH_ALL passes every existing test read, because every valid 0x03 case uses ALL and the 0x03 reject cases fail before digest selection or for unrelated chaining/size reasons, yet it rejects
  valid 0x02/0x03/0x81/0x82/0x83 signatures on 0x03 keys; (b) a verifier that rejects 0x81/0x82/0x03 only for hybrid keys passes because no accepted row or case in either named file uses those modes on any hybrid key; (c) a verifier that mishandles SINGLE output commitments or ANYONECANPAY omission only for 0x07/98-byte hybrid keys passes because their accepted coverage is ALL/NONE/0x83 (0x07) and DEFAULT/ALL/0x83 (98-byte). This ''passes every existing test'' claim covers the files read above; nothing was compiled or run.'
finder_confidence: 0.9
prior_art: 'Required target records checked in full: GRV-185565 answers whether sign_pqc_shrincs appends 0x00 and whether the PQC byte is mandatory (callers pass ALL/NONE/SINGLE|ANYONECANPAY, never 0); my check differs by inventorying which of the six modes each hybrid key type actually exercises in the two named files. GRV-187080 censuses OP_CHECKSIGVERIFY against the four encoders; no sighash coverage. GRV-202821 censuses raw 48-byte SHRINCS keys and unknown-type arms; no sighash modes. FND-274659 reports the missing P-521 length assertion in pqc_hybrid_pubkey; not coverage. FND-273143 reports 2-of-3 PQC signature placement; not hash types. FND-275109 (repeated keys under the signature cache), FND-275113 (undefined leaf control bit), FND-275541 (multisig in an unexecuted branch), FND-318011 (test-key helper mutations), GRV-178941 (secp256k1 part chaining), GRV-184475 (SHA-384 argument evaluation) each address another axis of the same test matrix; none gives the per-hybrid-key six-mode
  matrix. Direct prior coverage records: GRV-189913 (R4) answered whether 0x81 and 0x03 are signed anywhere in feature_p2mr.py by leaf version, explicitly did not count the vector files, and aggregates PQC leaves, so it does not show that the 0x03 key is signed only with SIGHASH_ALL or give per-key coverage; my check completes the per-key matrix across both named files and confirms the vector side at R4. GRV-113119 (R4) answers single-input mutation invariants, lists the six valid non-default feature cases, and notes in reusable_parts that no 0x03 hybrid case uses a non-default type; it does not cover the hybrid vector file or frame the per-key gap. GRV-020657 (R1) covers both vector files for the two secp256k1 hybrid key types and notes some gaps, but does not count feature_p2mr.py and treats 0x03 as out of scope (no secp256k1 part), so it does not state the 0x03 ALL-only coverage in feature_p2mr.py or the missing 0x82 for hybrid keys there. FND-032110 (R3) claims accepted 0xc2/0xc4 vectors
  omit 0x03 and 0x81 across both vector files and targets the script vectors; my check confirms the hybrid-file side at R4 and adds the per-hybrid-key breakdown, 0x07 NONE, 98-byte SINGLE|ANYONECANPAY, 0x82 on hybrid keys, and feature_p2mr.py. FND-067409 (R4) reports mode 3 and mode 130 (0x82) omissions in the hybrid and script vectors for key versions 6 and 7 plus the missing-output SINGLE path; it does not report 0x81, the 0x03 key, or feature_p2mr.py. FND-029211 (R1) notes both vector files contain non-default flags but gives only an aggregate partial list and no coverage verdict. GRV-093046 and GRV-172781 concern byte layout and P-521 sighash integration tests respectively; neither is a coverage census of the two named files for the three hybrid key types. None of these records states the combined per-key-type answer to this lead, so this is filed as a finding extending their observations.'
pins:
- pin: PIN-R4-net-node
  path: doc/p2mr-pqc.md
  blob: 3b020bd70810c933a4b8315e2915e1bd0ffa10ea
  lines: 101-103
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/doc/p2mr-pqc.md#L101-L103
- pin: PIN-R4-net-node
  path: doc/p2mr-pqc.md
  blob: 3b020bd70810c933a4b8315e2915e1bd0ffa10ea
  lines: 105-136
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/doc/p2mr-pqc.md#L105-L136
- pin: PIN-R4-net-node
  path: doc/p2mr-pqc.md
  blob: 3b020bd70810c933a4b8315e2915e1bd0ffa10ea
  lines: 147-159
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/doc/p2mr-pqc.md#L147-L159
- pin: PIN-R4-net-node
  path: doc/p2mr-pqc.md
  blob: 3b020bd70810c933a4b8315e2915e1bd0ffa10ea
  lines: 258-269
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/doc/p2mr-pqc.md#L258-L269
- pin: PIN-R4-net-node
  path: test/functional/test_framework/p2mr.py
  blob: c60c44d37441c2a1f128e05fe415a28bc49f39b3
  lines: 110-131
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/test_framework/p2mr.py#L110-L131
- pin: PIN-R4-net-node
  path: test/functional/feature_p2mr.py
  blob: 3e9387acd9aec9119c7053ecd25b466d0b985882
  lines: 135-136
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L135-L136
- pin: PIN-R4-net-node
  path: test/functional/feature_p2mr.py
  blob: 3e9387acd9aec9119c7053ecd25b466d0b985882
  lines: 279-297
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L279-L297
- pin: PIN-R4-net-node
  path: test/functional/feature_p2mr.py
  blob: 3e9387acd9aec9119c7053ecd25b466d0b985882
  lines: 333-350
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L333-L350
- pin: PIN-R4-net-node
  path: test/functional/feature_p2mr.py
  blob: 3e9387acd9aec9119c7053ecd25b466d0b985882
  lines: 384-385
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L384-L385
- pin: PIN-R4-net-node
  path: test/functional/feature_p2mr.py
  blob: 3e9387acd9aec9119c7053ecd25b466d0b985882
  lines: 391-392
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L391-L392
- pin: PIN-R4-net-node
  path: test/functional/feature_p2mr.py
  blob: 3e9387acd9aec9119c7053ecd25b466d0b985882
  lines: 429-431
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L429-L431
- pin: PIN-R4-net-node
  path: test/functional/feature_p2mr.py
  blob: 3e9387acd9aec9119c7053ecd25b466d0b985882
  lines: 451-452
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L451-L452
- pin: PIN-R4-net-node
  path: test/functional/feature_p2mr.py
  blob: 3e9387acd9aec9119c7053ecd25b466d0b985882
  lines: 615-615
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L615-L615
- pin: PIN-R4-net-node
  path: src/test/data/p2mr_hybrid_secp256k1_vectors.json
  blob: 8edc966210718e40727c6b632dbd650adea97970
  lines: 1-269
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/data/p2mr_hybrid_secp256k1_vectors.json#L1-L269
- pin: PIN-R4-net-node
  path: src/test/data/p2mr_script_vectors.json
  blob: 4e357b50574dc2e5c053ace195c1c0aa7d616b5c
  lines: 1-1218
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/data/p2mr_script_vectors.json#L1-L1218
- pin: PIN-R4-net-node
  path: src/script/interpreter.cpp
  blob: 2f3989308d270872db9e1c869b9084d232eb8925
  lines: 1640-1657
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/interpreter.cpp#L1640-L1657
- pin: PIN-R4-net-node
  path: src/script/interpreter.cpp
  blob: 2f3989308d270872db9e1c869b9084d232eb8925
  lines: 1936-1950
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/interpreter.cpp#L1936-L1950
- pin: PIN-R4-net-node
  path: src/test/p2mr_tests.cpp
  blob: ca0e2ed550a0428f227bc8214aacd1a8085b41d5
  lines: 58-143
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/p2mr_tests.cpp#L58-L143
- pin: PIN-R4-net-node
  path: src/test/p2mr_tests.cpp
  blob: ca0e2ed550a0428f227bc8214aacd1a8085b41d5
  lines: 183-205
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/p2mr_tests.cpp#L183-L205
links:
- type: about
  target: COD-net-node-p2mr-test-keys
- type: cites
  target: GRV-185565
- type: cites
  target: GRV-187080
- type: cites
  target: GRV-202821
- type: cites
  target: FND-274659
- type: cites
  target: FND-273143
- type: cites
  target: FND-275109
- type: cites
  target: FND-275113
- type: cites
  target: FND-275541
- type: cites
  target: FND-318011
- type: cites
  target: GRV-178941
- type: cites
  target: GRV-184475
- type: cites
  target: GRV-189913
- type: cites
  target: GRV-113119
- type: cites
  target: GRV-020657
- type: cites
  target: FND-032110
- type: cites
  target: FND-067409
- type: cites
  target: FND-029211
- type: cites
  target: GRV-093046
- type: cites
  target: GRV-172781
---

# No hybrid key type exercises all six non-default P2MR sighash types

## What the text says

The BIP 341 rules, as the specification repeats them, allow six non-default hash type bytes: ALL, NONE, SINGLE and their ANYONECANPAY combinations. For every hybrid key type the specification requires each component to sign the BIP 342 message computed for the actual hash type and key version.

## The issue

This concerns the implementation's tests, not the scheme. Across the functional test and the hybrid vector file, the 0x03 key is signed only with ALL; the 0x07 key lacks SINGLE, ALL|ANYONECANPAY and NONE|ANYONECANPAY; the 98-byte key lacks NONE, SINGLE, ALL|ANYONECANPAY and NONE|ANYONECANPAY. No hybrid key type exercises all six.

## Does it matter

A verifier that hardcodes ALL for the 0x03 key, or rejects SINGLE, ALL|ANYONECANPAY or NONE|ANYONECANPAY on hybrid keys, passes every existing test while rejecting valid signatures. Implementers using the published vectors also get no example of several modes.

## What would fix it

Add valid functional-test cases and vector rows for all missing hash types on each hybrid key type: SINGLE, ALL|ANYONECANPAY and NONE|ANYONECANPAY for all three; NONE for the 0x03 and 98-byte keys; SINGLE|ANYONECANPAY for the 0x03 key; and NONE for the 0x07 key in the vector file.

## Words I introduce

None.

# LSE-378647 working notes

Lead TASK-995922 / ASK-031812: do `test/functional/feature_p2mr.py` and
`src/test/data/p2mr_hybrid_secp256k1_vectors.json` exercise all six non-default
BIP 341 sighash types (ALL, NONE, SINGLE and their ANYONECANPAY combinations)
for `pqc_hybrid_pubkey`, `pqc_hybrid_secp256k1_pubkey` and
`ecc_hybrid_secp256k1_pubkey`?

Baseline: R4, `PIN-R4-net-node` = shrincsnet/bitcoin-dev at
`d8b78453361927175ce9c3c4465bd9294659f26a`.

## Outcome

Finding (`vector-gap`, informational): none of the three hybrid key types
exercises all six non-default sighash types across the two named files.
The answer is **no** for all three.

## Source hashes (verified with `git hash-object` in the pinned tree)

| file | blob |
|---|---|
| `test/functional/feature_p2mr.py` | `3e9387acd9aec9119c7053ecd25b466d0b985882` |
| `src/test/data/p2mr_hybrid_secp256k1_vectors.json` | `8edc966210718e40727c6b632dbd650adea97970` |
| `test/functional/test_framework/p2mr.py` | `c60c44d37441c2a1f128e05fe415a28bc49f39b3` |
| `doc/p2mr-pqc.md` | `3b020bd70810c933a4b8315e2915e1bd0ffa10ea` |
| `src/script/interpreter.cpp` | `2f3989308d270872db9e1c869b9084d232eb8925` |
| `src/test/p2mr_tests.cpp` | `ca0e2ed550a0428f227bc8214aacd1a8085b41d5` |
| `src/test/data/p2mr_script_vectors.json` | `4e357b50574dc2e5c053ace195c1c0aa7d616b5c` |

## Requirement

`doc/p2mr-pqc.md`:
- L101-103: a PQC signature ends in a hash type byte, not optional and not
  `0x00`; the values are those of BIP 341 (`0x01`-`0x03`, `0x81`-`0x83`).
- L105-136: the signature message `m` is BIP 342 with `key_version` set to the
  key type (`0x01`, `0x03`, `0x07`), and each component of a hybrid signature
  signs `m` or `m` followed by every signature byte before it.
- L147-159: the 98-byte ECC key has `key_version` `0x06`; its signature is
  BIP340(`m`) || P521(`m || k`) with optional trailing hash type byte.
- L260-269: `p2mr_hybrid_secp256k1_vectors.json` has spends of both secp256k1
  hybrid key types (0x07 and the 98-byte ECC key), and
  `p2mr_script_vectors.json` has every spend of `feature_p2mr.py`.

`src/script/interpreter.cpp`:
- L1640-1657: `SignatureHashSchnorr` accepts `0x01`-`0x03` and
  `0x81`-`0x83`, commits the hash type byte, commits all prevouts unless
  ANYONECANPAY, commits outputs only for ALL, and for SINGLE commits output at
  input index (fails if none).
- L1936-1950: `CheckP2MRSignature` pops the mandatory PQC hash type byte,
  rejects `0x00`, and passes the byte to `SignatureHashSchnorr` with
  `key_version`.

## Census script

`check_hybrid_sighash.py` (in this folder) parses the JSON file and
`feature_p2mr.py`'s AST statically; nothing from the pinned tree was imported
or executed. Run: `python3 check_hybrid_sighash.py`.

### JSON vectors (8 rows)

| row | leaf | key type | hash_type | error |
|---|---|---|---|---|
| 0 | 0xc2 | 0x07 | 0x01 ALL | null |
| 1 | 0xc2 | 0x07 | 0x83 SINGLE\|ACP | null |
| 2 | 0xc4 | 98-byte | 0x00 DEFAULT | null |
| 3 | 0xc4 | 98-byte | 0x01 ALL | null |
| 4 | 0xc2 | 0x07 | 0x01 ALL | Invalid P-521 Schnorr signature |
| 5 | 0xc2 | 0x07 | 0x01 ALL | Invalid SHRINCS signature |
| 6 | 0xc4 | 98-byte | 0x00 DEFAULT | Invalid P-521 Schnorr signature |
| 7 | 0xc4 | 98-byte | 0x00 DEFAULT | Invalid secp256k1 Schnorr signature of a P2MR hybrid key |

There is no 0x03 key row; by doc L260 the file is scoped to the two secp256k1
hybrid key types, so that absence is expected rather than itself a gap.

### feature_p2mr.py valid cases on hybrid-key leaves

| line | case | leaf / key | hash type |
|---|---|---|---|
| 333 | hybrid, stateful | 0xc2 / 0x03 | 0x01 ALL |
| 334 | hybrid, stateless | 0xc2 / 0x03 | 0x01 ALL |
| 347 | hybrid secp256k1, stateful | 0xc2 / 0x07 | 0x01 ALL |
| 348 | hybrid secp256k1, stateless | 0xc2 / 0x07 | 0x01 ALL |
| 349 | hybrid secp256k1, SIGHASH_NONE | 0xc2 / 0x07 | 0x02 NONE |
| 350 | hybrid secp256k1, SIGHASH_SINGLE\|ACP | 0xc2 / 0x07 | 0x83 SINGLE\|ACP |
| 384 | 2 of 3, hybrid secp256k1 and hybrid | mixed 0x07+0x03 | 0x01 ALL |
| 385 | 2 of 3, SHRINCS and hybrid secp256k1 | 0x07 (+0x01) | 0x01 ALL |
| 391 | 2 of 3, SHRINCS and hybrid | 0x03 (+0x01) | 0x01 ALL |
| 392 | 2 of 3, two SHRINCS | 0x03 (+0x01) | 0x01 ALL |
| 429 | P-521+secp256k1 | 0xc4 / 98-byte | 0x00 DEFAULT |
| 430 | P-521+secp256k1, SIGHASH_ALL | 0xc4 / 98-byte | 0x01 ALL |
| 431 | P-521+secp256k1, SIGHASH_SINGLE\|ACP | 0xc4 / 98-byte | 0x83 SINGLE\|ACP |
| 451 | P-521+secp256k1, 2 of 3 | 98-byte (+66-byte) | 0x00 DEFAULT |
| 452 | P-521+secp256k1, 2 of 3, two hybrid keys | 98-byte | 0x00 DEFAULT + 0x01 ALL |
| 615 | hybrid secp256k1 (tripwire test) | 0xc2 / 0x07 | 0x01 ALL |

Helper defaults are at L279-297: PQC helpers default to `SIGHASH_ALL`; ECC
helpers default to `0` (SIGHASH_DEFAULT). `Signer.sighash` is L135-136.

Reject cases on hybrid leaves use the same types (mostly ALL/MUTATED) and
expect errors from signature chaining, key version, size, empty signature, or
the hash-type parser (`0x00`/missing), not from a different valid hash type.
None uses a valid non-ALL signature on a 0x03 key.

### Coverage matrix (valid rows/cases only)

| key type | feature_p2mr.py | hybrid JSON | combined missing from six |
|---|---|---|---|
| `pqc_hybrid_pubkey` (0x03) | ALL | none (file scoped to secp256k1 types) | NONE, SINGLE, ALL\|ACP, NONE\|ACP, SINGLE\|ACP |
| `pqc_hybrid_secp256k1_pubkey` (0x07) | ALL, NONE, SINGLE\|ACP | ALL, SINGLE\|ACP | SINGLE, ALL\|ACP, NONE\|ACP (and NONE in JSON) |
| `ecc_hybrid_secp256k1_pubkey` (98-byte) | DEFAULT, ALL, SINGLE\|ACP | DEFAULT, ALL | NONE, SINGLE, ALL\|ACP, NONE\|ACP (and SINGLE\|ACP in JSON) |

Ghost check on other tests: `p2mr_tests.cpp` `script_vectors` L61-103 replays
the 152 rows dumped from `feature_p2mr.py`; `hybrid_secp256k1_vectors`
L107-143, L183-205 replays the 8 hybrid rows and only those. A grep for
`hybrid_secp256k1|pqc_hybrid` under `src/test` and `test/functional` matches
only `feature_p2mr.py`, `test_framework/p2mr.py`, `p2mr_tests.cpp`,
`p2mr_hybrid_secp256k1_vectors.json` and `src/test/CMakeLists.txt`.
`p2mr_tests.cpp` does not test the 0x03 PQC hybrid key at all; that key
appears only via `feature_p2mr.py` and the script vectors.

## Two questions for an untested behaviour

1. **What requires it?** `doc/p2mr-pqc.md` L101-103 states the hash type byte
   takes all six BIP 341 values; L105-136 and L147-159 require each component
   of a hybrid signature to sign the BIP 342 message for the actual hash type
   and key version. `feature_p2mr.py`'s accepted cases and the vector file are
   the pinned checks for those key types; the vector file is published as test
   vectors for other implementations (doc L258-269).

2. **Which wrong version passes existing tests?** A verifier that hardcodes
   `SIGHASH_ALL` in the 0x03-key arm (or rejects 0x81/0x82/0x03 for hybrid
   keys) passes every pinned test: every valid 0x03 case/row is signed with
   ALL, and no accepted case/row in either named file uses 0x81, 0x82 or 0x03
   on any hybrid key. For the 0x07 and 98-byte keys, a defect confined to
   hash types 0x81, 0x82 or 0x03 would also pass because no accepted pinned
   case/row uses them. The reject cases that name 0x00 or a missing byte fail
   at the hash-type parser (interpreter.cpp L1936-1949) before digest
   selection, so they do not discriminate these modes. This is a statement
   about the tests read: `feature_p2mr.py`, both vector files, and
   `p2mr_tests.cpp`; nothing was built or run.

## Prior art and duplicate assessment

Not already-reported in full. The closest records:

- **GRV-189913** (R4): inventories `feature_p2mr.py` by leaf version for the
  narrower question whether 0x81 and 0x03 are signed anywhere. Its table
  aggregates PQC leaves and ECC leaves, explicitly excludes the vector files,
  and does not show that the 0x03 hybrid key is signed only with SIGHASH_ALL.
  It is prior art, not a full answer to this lead.
- **GRV-113119** (R4): mutation invariants; lists the six valid non-default
  cases and notes in `reusable_parts` that no 0x03 hybrid case uses a
  non-default type. It does not give the per-key six-mode matrix or inspect
  the hybrid vector file.
- **GRV-020657** (R1): covers both vector files for the two secp256k1 hybrid
  key types and lists some gaps; does not include `feature_p2mr.py` and treats
  0x03 as out of scope for the hybrid file. It does not state the feature
  file's 0x03 ALL-only coverage or the missing 0x82 for hybrid keys in the
  feature file.
- **FND-032110** (R3): reports accepted vectors in `p2mr_script_vectors.json`
  omit 0x03 and 0x81 across both leaf versions (claim also names the hybrid
  file); targets script vectors. Confirms part of the vector half; not
  per-hybrid-key and not `feature_p2mr.py`.
- **FND-067409** (R4): reports the hybrid and script vectors omit mode 3 and
  mode 130 (0x82) for key versions 6 and 7, plus missing-output SINGLE. Does
  not report 0x81, the 0x03 key type, or `feature_p2mr.py`.
- **FND-029211** (R1): notes both vector files include non-default flags, with
  a partial (and aggregate) list; not a gap analysis.

Required target records: GRV-185565 (PQC hash-type byte mandatory; callers
pass ALL/NONE/SINGLE|ACP), GRV-187080 (OP_CHECKSIGVERIFY census), GRV-202821
(raw 48-byte SHRINCS key census), FND-274659 (missing P-521 length check in
`pqc_hybrid_pubkey`), FND-273143 (2-of-3 PQC signature placement), FND-275109
(repeated public keys under signature cache), FND-275113 (undefined leaf
control bit), FND-275541 (multisig in unexecuted branch), FND-318011
(test-key helper mutations), GRV-178941 (secp256k1 part chaining),
GRV-184475 (SHA-384 argument evaluation). Each addresses another axis; none
gives the per-hybrid-key sighash matrix.

## Why a finding rather than duplicate/already-reported

The lead's exact question spans two files and three key types, and the
constituent missing combinations are not all stated in any one record (in
particular 0x82 on hybrid keys in `feature_p2mr.py`, the full 0x03 matrix, and
the per-key combined view). The two untested-behaviour conditions both hold,
so this is filed as `vector-gap` informational rather than a null result.


The agent wrote check_hybrid_sighash.py (6474 characters) as well. That is too long to carry here, so what it establishes is stated above instead.
