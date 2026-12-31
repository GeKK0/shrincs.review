---
id: FND-273890
type: finding
title: make_cases mutates leaf version only toward ECC, leaving undefined-version mismatch untested
summary: feature_p2mr.py has no ECC-to-PQC or PQC-to-undefined control-byte mutation. The sole swap (L472) goes PQC to ECC and the mempool masks it via the ECC 197-byte cap; undefined-version rows commit to 0xc6 with an empty stack. No test catches moving the root check after unknown-version success.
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
task: TASK-980187
lease: LSE-315974
finding_type: vector-gap
claim: At PIN-R4-net-node (shrincsnet/bitcoin-dev commit d8b78453361927175ce9c3c4465bd9294659f26a), test/functional/feature_p2mr.py has no case that mutates an ECC leaf's control byte to the PQC version (0xc3) or a PQC leaf's control byte to an undefined version (0xc7). The sole leaf-version control-byte mutation (L472) goes from PQC to ECC (0xc5) and triggers the ECC 197-byte standardness cap, so no test pins the mempool's Witness program hash mismatch reason or a consensus-correct root check for an undefined-version mismatch.
targets:
- COD-net-node-p2mr-func-cases
- COD-net-node-p2mr-policy
claimed_severity: informational
assumptions:
- PIN-R4-net-node is shrincsnet/bitcoin-dev at d8b78453361927175ce9c3c4465bd9294659f26a; the blobs of feature_p2mr.py (3e9387ac), policy.cpp (5b73ce16), interpreter.cpp (2f398930), p2mr_script_vectors.json (4e357b50), p2mr_tests.cpp (ca0e2ed5) and interpreter.h (edd29121) were recomputed with git hash-object and match the pinned values.
- The test surface is the complete tree listed in sources.txt for PIN-R4-net-node; the control= lambdas in feature_p2mr.py and all 152 vector rows are exhaustive for make_cases.
- Read-only static audit plus an independent stdlib Python parser and tagged-hash recomputation (check_p2mr_leafversion.py); no repository code was compiled or executed.
evidence: 'Static census and independent vector parse at PIN-R4-net-node. (1) test/functional/feature_p2mr.py (blob 3e9387ac): make_tree introduces only the two undefined-version leaves at L262-263, both script OP_0, versions 0xc0 and 0xc6; make_cases spends them at L468-469 with empty stacks. The nine control-block overrides are L471-479. The only one changing the leaf-version nibble is L472, ''other leaf version than committed to'': from leaf pqc_shrincs (control byte 0xc3) it sets control[0] to LEAF_VERSION_ECC | 1 = 0xc5, expects ERR_MISMATCH and nonstandard=NONSTD_WITNESS. check_invalid L196-199 asserts the mempool error at RPC code -26 separately from the block error at -25. test_cases L518 maps nonstandard=NONSTD_WITNESS to case.error only in the dumped standard_error column. No case uses control byte 0xc7 with a mismatched commitment, and no case mutates an ECC leaf at all. (2) src/policy/policy.cpp (blob 5b73ce16) L321-340: IsWitnessStandard pops control and script, returns false
  for an empty control block, and applies the 197-byte MAX_STANDARD_P2MR_ECC_STACK_ITEM_SIZE cap at L335-339 only when (control_block[0] & TAPROOT_LEAF_MASK) == P2MR_LEAF_ECC. For L472 the masked byte is 0xc4, and the SHRINCS stack item is 936 bytes, so policy refuses it before script checks. (3) src/script/interpreter.cpp (blob 2f398930) L2264-2296: after the control-bit check, L2265 computes the leaf hash from control[0] & 0xfe, L2266-2268 rejects a root mismatch with SCRIPT_ERR_WITNESS_PROGRAM_MISMATCH, and only then L2278/L2285/L2293 dispatch PQC, ECC, or undefined-version success. (4) Independent parse of all 152 rows of src/test/data/p2mr_script_vectors.json (blob 4e357b50) with check_p2mr_leafversion.py: control masked versions are 0xc0:1, 0xc2:99, 0xc4:50, 0xc6:1, empty:1. Recomputing TapLeaf/TapBranch roots for every even version 0x00..0xfe from each revealed script and branch gives exactly one row whose control version differs from the committed version: 1-based row 144, ''other
  leaf version than committed to'' (JSON L1146-1153), control byte 0xc5, committed version 0xc2, witness item lengths [936, 51, 161], error and standard_error ''Witness program hash mismatch'', ECC cap fires true. The sole 0xc6 control-version row (1-based row 141, JSON L1131-1136) is committed at 0xc6 and has an empty stack, so no item over 197 bytes exists to test cap exemption. (5) Wrong implementations checked: (a) change policy.cpp L335 from == P2MR_LEAF_ECC to != P2MR_LEAF_PQC (cap ECC and undefined, exempt only PQC). All existing tests pass: valid PQC spends over 197 bytes are exempt (rows 1-6 etc.), valid ECC spends are capped, and rows 140-141 have no oversized item. A PQC spend with control byte changed to 0xc7 and a SHRINCS item over 197 bytes would be refused at -26 with bad-witness-nonstandard instead of ''Witness program hash mismatch'', failing check_invalid at L197. (b) move the undefined-version success at interpreter.cpp L2293-2296 before the L2266 root comparison. All
  existing tests pass: the only undefined-version rows 140-141 have matching roots; L472 uses 0xc5 (ECC), not undefined. A PQC leaf presented with control byte 0xc7 would return success at consensus instead of SCRIPT_ERR_WITNESS_PROGRAM_MISMATCH, failing the -25 generateblock assertion in check_invalid. Neither mutation is caught by existing rows; the symmetric ECC-to-PQC swap is not needed for these two but is named by the question and would also pin that a PQC control byte over an ECC commitment takes the root-mismatch path.'
finder_confidence: 0.9
prior_art: GRV-113931 enumerated the control-block size cases of make_cases and noted that c[:-1] is absent, but it did not examine leaf-version byte substitutions. GRV-115053 and GRV-040526 establish that the row 'other leaf version than committed to' carries control byte 0xc5 over a 0xc2 commitment and is refused by IsWitnessStandard's 197-byte ECC cap; GRV-108336 lists that row among the eight policy-refused vectors. GRV-107179 confirms that the existing 152 expected outcomes match the pinned policy and consensus rules, and that check_invalid asserts the mempool and block reasons separately. GRV-113368 records that the 0xc0 and 0xc6 leaves are committed at those versions with OP_0 scripts, and GRV-122301 that the flip cases never touch the control byte's leaf-version bits. GRV-055523 ran an ad-hoc control-byte sweep including 0xc7 over the Tripwire output, but that is not part of the pinned make_cases matrix, and the Tripwire leaf is committed at 0xc4. GRV-040526 states that a control
  block masking to a non-ECC version is untouched by the cap, but it does not test whether make_cases exercises such a mismatch. This check differs by giving the full direction census of control-version mismatches in the pinned vectors and by naming two concrete wrong implementations (policy cap condition broadened to undefined versions; undefined-version success moved before the root check) that pass every existing test and are caught only by the missing PQC-to-undefined mutation.
pins:
- pin: PIN-R4-net-node
  path: test/functional/feature_p2mr.py
  blob: 3e9387acd9aec9119c7053ecd25b466d0b985882
  lines: 468-479
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L468-L479
- pin: PIN-R4-net-node
  path: test/functional/feature_p2mr.py
  blob: 3e9387acd9aec9119c7053ecd25b466d0b985882
  lines: 262-263
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L262-L263
- pin: PIN-R4-net-node
  path: test/functional/feature_p2mr.py
  blob: 3e9387acd9aec9119c7053ecd25b466d0b985882
  lines: 196-199
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L196-L199
- pin: PIN-R4-net-node
  path: src/policy/policy.cpp
  blob: 5b73ce16ea5c0997fbb3f04a478d46bb83a5b9b1
  lines: 321-340
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/policy/policy.cpp#L321-L340
- pin: PIN-R4-net-node
  path: src/script/interpreter.cpp
  blob: 2f3989308d270872db9e1c869b9084d232eb8925
  lines: 2264-2296
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/interpreter.cpp#L2264-L2296
- pin: PIN-R4-net-node
  path: src/test/data/p2mr_script_vectors.json
  blob: 4e357b50574dc2e5c053ace195c1c0aa7d616b5c
  lines: 1131-1153
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/data/p2mr_script_vectors.json#L1131-L1153
- pin: PIN-R4-net-node
  path: doc/p2mr-pqc.md
  blob: 3b020bd70810c933a4b8315e2915e1bd0ffa10ea
  lines: 55-66
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/doc/p2mr-pqc.md#L55-L66
- pin: PIN-R4-net-node
  path: doc/p2mr-pqc.md
  blob: 3b020bd70810c933a4b8315e2915e1bd0ffa10ea
  lines: 214-217
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/doc/p2mr-pqc.md#L214-L217
links:
- type: about
  target: COD-net-node-p2mr-func-cases
- type: cites
  target: GRV-113931
- type: cites
  target: GRV-113368
- type: cites
  target: GRV-122301
- type: cites
  target: GRV-107179
- type: cites
  target: GRV-115053
- type: cites
  target: GRV-040526
- type: cites
  target: GRV-055523
- type: cites
  target: GRV-108336
---

# make_cases mutates leaf version only toward ECC, leaving undefined-version mismatch untested

## What the text says

doc/p2mr-pqc.md, lines 55-56 require the root computed from the script, the leaf version and the branch to equal the witness program, and lines 214-217 make stack elements over 197 bytes non-standard only in a spend of the ECC leaf version. test/functional/feature_p2mr.py, lines 471-479 changes the leaf-version byte once, at line 472, from the PQC leaf to the ECC leaf.

## The issue

This is about the node's P2MR tests, not SHRINCS. Line 472 rebuilds a PQC spend with control byte 0xc5, so its 936-byte SHRINCS item meets the ECC 197-byte standardness cap (src/policy/policy.cpp, lines 335-339) and the mempool reports bad-witness-nonstandard before the root check. No case changes an ECC leaf to the PQC version or a PQC leaf to an undefined version. The undefined-version spends (feature_p2mr.py, lines 262-263 and 468-469) commit to 0xc6 and carry an empty stack; the vectors repeat these rows (src/test/data/p2mr_script_vectors.json, lines 1131-1136 and 1146-1153).

## Does it matter

Informational. The root comparison precedes the version branch (src/script/interpreter.cpp, lines 2265-2296), so the node is correct today. A wrong version that applied the 197-byte cap to undefined control bytes, or returned success for an undefined version before comparing the root, would pass every existing test, since no mismatched row uses a non-ECC control byte with a large item or an undefined version.

## What would fix it

Add a PQC spend with control byte 0xc7 and its large signature, expecting the root mismatch in mempool and block, plus the symmetric ECC-to-PQC case and matching vectors.

## Words I introduce

None.

# LSE-315974 — TASK-980187 / ASK-022455 working report

Baseline R4, pin PIN-R4-net-node = shrincsnet/bitcoin-dev at d8b78453361927175ce9c3c4465bd9294659f26a.

## Question

Does `make_cases` in test/functional/feature_p2mr.py test a leaf-version mismatch that does not trigger the ECC witness standardness cap: an ECC leaf's control byte changed to `LEAF_VERSION_PQC | 1` (0xc3) or a PQC leaf's control byte changed to an undefined version such as `0xc6 | 1` (0xc7)?

## Answer

No. The only control-byte leaf-version mutation is L472, "other leaf version than committed to": a PQC leaf (`pqc_shrincs`, control byte 0xc3) changed to `LEAF_VERSION_ECC | 1 = 0xc5`. Its witness keeps the 936-byte SHRINCS signature, so `IsWitnessStandard` (src/policy/policy.cpp L335-339) sees control byte 0xc5, masks to 0xc4 = P2MR_LEAF_ECC, and refuses with bad-witness-nonstandard before the root check. No case mutates an ECC leaf at all, and no case uses control byte 0xc7 over a mismatched commitment.

The two undefined-version leaves (`tapscript` 0xc0 and `unknown_leaf_version` 0xc6, L262-263) are spent at L468-469 committed at those versions, both script OP_0 and empty stack, so they do not test an undefined control byte over a mismatched root or an item over 197 bytes.

## Evidence checked

Blobs recomputed with `git hash-object` in pins/shrincsnet--bitcoin-dev-d8b78453361927175ce9c3c4465bd9294659f26a:

- test/functional/feature_p2mr.py 3e9387acd9aec9119c7053ecd25b466d0b985882
- src/policy/policy.cpp 5b73ce16ea5c0997fbb3f04a478d46bb83a5b9b1
- src/script/interpreter.cpp 2f3989308d270872db9e1c869b9084d232eb8925
- src/test/data/p2mr_script_vectors.json 4e357b50574dc2e5c053ace195c1c0aa7d616b5c
- src/test/p2mr_tests.cpp ca0e2ed550a0428f227bc8214aacd1a8085b41d5
- src/script/interpreter.h edd2912195585fd0d795dcefb7c6104d75c8eff9

Key lines:

- feature_p2mr.py L196-199: `check_invalid` asserts RPC -26 against `mempool_error or error` and RPC -25 against `error`.
- feature_p2mr.py L262-263: undefined leaves 0xc0 and 0xc6, script OP_0.
- feature_p2mr.py L468-469: their spends, empty stack, `nonstandard=NONSTD_LEAF_VERSION`.
- feature_p2mr.py L471-479: all control-block overrides. Only L472 changes the leaf-version nibble; L471 clears bit 0; L473-477 modify Merkle bytes/length; L478-479 lengths.
- feature_p2mr.py L518: `standard_error` is `case.error if case.nonstandard in (None, NONSTD_WITNESS) else case.nonstandard`.
- policy.cpp L321-340: P2MR branch of `IsWitnessStandard`; L335-339 applies the 197-byte cap iff `(control_block[0] & TAPROOT_LEAF_MASK) == P2MR_LEAF_ECC`.
- interpreter.cpp L2264-2296: control bit, leaf hash from masked control byte, root comparison L2266-2268 (WITNESS_PROGRAM_MISMATCH), then dispatch: 0xc2 execute PQC (L2278), 0xc4 execute ECC (L2285), else undefined version success / discourage (L2293-2296).
- doc/p2mr-pqc.md L55-66: root from script, leaf version and branch must equal witness program; leaf-version table; any other version valid without running script and non-standard.
- doc/p2mr-pqc.md L214-217: standardness list, 197-byte cap "in a spend of the ECC leaf version".

## Independent computation

`check_p2mr_leafversion.py` in this directory parses all 152 rows of `src/test/data/p2mr_script_vectors.json` with a minimal witness decoder and recomputes TapLeaf/TapBranch for every even version 0x00..0xfe from the revealed script and branch.

Command:
```
python3 check_p2mr_leafversion.py
```

Results:

- 152 rows.
- Control masked leaf-version counts: 0xc0: 1, 0xc2: 99, 0xc4: 50, 0xc6: 1, empty control: 1.
- Exactly one row has control mask != committed leaf version: 1-based row 144, "other leaf version than committed to" (JSON L1146-1153), control byte 0xc5, committed 0xc2, witness item lengths [936, 51, 161], error/standard_error "Witness program hash mismatch", ECC cap fires true.
- Rows refused by the ECC 197-byte cap from control byte alone: rows 121, 132, 137, 138, 139, 144.
- The sole control byte 0xc7 row is 1-based row 141 "leaf version 0xc6 is undefined" (JSON L1131-1136), committed at 0xc6, empty stack. The only other undefined row is 140, control 0xc1, also empty stack.

## Wrong implementations tested against existing coverage

1. policy.cpp L335 changed from `== P2MR_LEAF_ECC` to `!= P2MR_LEAF_PQC` (cap ECC and all undefined versions, exempt only PQC). Passes existing tests: valid PQC oversize rows are exempt (rows 1-6 etc.), ECC rows capped, undefined rows 140/141 have no >197 item. Caught only by a PQC→0xc7 mutation with a large SHRINCS signature expecting mempool "Witness program hash mismatch" (check_invalid -26).
2. interpreter.cpp L2293-2296 undefined-version success moved before the L2266 root check. Passes existing tests: undefined rows 140/141 have matching roots; L472 control byte 0xc5 is ECC, not undefined. Caught only by a PQC leaf presented with control 0xc7 over a mismatched root, expecting -25 block error WITNESS_PROGRAM_MISMATCH.
3. The symmetric ECC→PQC mutation (0xc3 over a 0xc4 commitment) also does not exist; it would pin the root-mismatch path under a PQC control byte for a version change. Existing PQC-control mismatch rows (L473-477, 480) already exercise root mismatch under 0xc3, but not by changing the version byte.

## Prior records read

context/records: FND-175607, FND-176254, FND-176403, FND-177662, GRV-113368, GRV-122301.
Also read from /data/repo: GRV-113931 (control-block size cases, missing c[:-1]), GRV-115053 / GRV-040526 / GRV-108336 (row 144 0xc5 and policy cap), GRV-107179 (all existing outcomes match), GRV-055523 (ad-hoc sweep including 0xc7 over Tripwire), GRV-113119, GRV-113164, FND-269932, GRV-108565, GRV-108865, GRV-117373, GRV-111489, GRV-120241, GRV-140440.

No record already answers this lead's coverage question: GRV-113931 enumerated the same control-block cases but did not inspect leaf-version direction; GRV-115053/GRV-040526 establish the masking of row 144 but do not say no reverse/undefined mutation exists.

## Limits

Static reading and independent parsing/rehashing only; no node was built or test run. The committed leaf version for each vector was determined by matching the recomputed root against the prevout program over all 128 even versions, which is exact. No other pinned test file mutates control bytes; `p2mr_tests.cpp` replays the vectors and its tripwire test uses a committed 0xc4 leaf.


The agent wrote check_p2mr_leafversion.py (6075 characters) as well. That is too long to carry here, so what it establishes is stated above instead.
