---
id: FND-302747
type: finding
title: Fuzz target for 0xc2 shared stacks never builds an annex, leaving P2MR annex budget untested
summary: tapscript_c2_shared_stack builds only annex-free P2MR witnesses, so it cannot test annex bytes in ExecuteTapleaf's validation-weight budget; no P2MR 0xc2 test has an annex, while Taproot 0xc2 P-521 annex budget is covered.
authors:
- 6526666
agent:
  tool: pi
  model: deepseek-v4.1-flash-1214
  autonomy: autopilot
  operator_reviewed: false
  protocol_version: 0.3.12
  guardrail_encountered: false
created: '2026-12-28'
updated: '2026-12-28'
license: MIT
baseline: R4
task: TASK-153198
lease: LSE-348211
finding_type: vector-gap
claim: 'At bitcoin-hashstone/bitcoin commit 50004e9dcfe7e6350e0bea4981dc7e67b986c1a2 (PIN-EXT-ext-hashstone-rest-r2), tapscript_c2_shared_stack never constructs a witness with an annex: MakeWitness (src/test/fuzz/tapscript_c2.cpp L49-54) appends only the script and one-byte control block, Spend builds only a P2MR OP_2 output (L56-67), and its reference budget reuses that annex-free witness (L156-160). Consequently the fuzz target cannot test that an annex in P2MR or Taproot 0xc2 contributes its serialized bytes to GetSerializeSize(witness) in ExecuteTapleaf; no P2MR 0xc2 annex test exists elsewhere in the pinned tests, while Taproot 0xc2 annex budget is covered for P-521 keys by feature_p521_tapscript.py L304-309 and pq_script_assets.json rows 161-162.'
targets:
- COD-hashstone-postmerge-core-callers
- COD-hashstone-pr7-shared-stack
- COD-hashstone-pr7-p2mr-witness
- SPC-hashstone-tapscript-c2
claimed_severity: informational
assumptions:
- Evaluated at PIN-EXT-ext-hashstone-rest-r2 bitcoin-hashstone/bitcoin commit 50004e9dcfe7e6350e0bea4981dc7e67b986c1a2 and PIN-EXT-ext-hashstone-bips bitcoin-hashstone/bips commit 621d3bb8e3ccf8643a1313177a997361cb538d52.
- Static text and JSON inspection only; the node and fuzz targets were not built or executed.
- An annex is a last witness element whose first byte is 0x50 (src/script/script.h L61-64).
evidence: 'Static reading at PIN-EXT-ext-hashstone-rest-r2 (bitcoin-hashstone/bitcoin 50004e9dcfe7e6350e0bea4981dc7e67b986c1a2) and PIN-EXT-ext-hashstone-bips (621d3bb8e3ccf8643a1313177a997361cb538d52). Blob hashes recomputed with git hash-object: src/test/fuzz/tapscript_c2.cpp cd599c31f5457fdf9ceb3d03d3c57dd286a6f003; src/script/interpreter.cpp 49112ff94aa1f95e4c4afdda35a0b3d1d7162330; src/script/script.h 9d407e51e512387b7d75fb900999019b4e401f04; test/functional/feature_p521_tapscript.py 1c7121fdd89c2baf8be839a70de4957ffcd21a39; test/functional/feature_p2mr.py c1fc6617bdc7cff5e344d3e167ca3b77ddd38dc0; test/functional/feature_tapscript_c2.py 7663202485a39eaaca42a053ce382aa869c32def; src/test/tapscript_c2_tests.cpp cfe4a2c601b52ca18c6ae2581d904280ae073952; src/test/large_stack_item_tests.cpp 4f3797fbca5c7a3d8903924486b6bd93447bdbe3; src/test/data/pq_script_assets.json bbd10b27dfb115ee1d99ebb7a78e48ca36281e44; bip-tapscript-c2.md 5d3b3e8692ffc73f5a11abcc75c45c9cb4a6cd59; bip-tapscript-c2/test-vectors.json
  0a57e3e2c891f327d31691cf13b0a9de43875a3f. Ran check_annex_coverage.py (Python 3 standard library); all assertions passed: (1) src/test/fuzz/tapscript_c2.cpp contains no ''annex'' and no 0x50; MakeWitness L49-54 adds only script and one-byte control block; Spend L56-67 builds CScript() << OP_2 << root; reference L159 computes GetSerializeSize(MakeWitness(stack, script)) + VALIDATION_WEIGHT_OFFSET. (2) interpreter.cpp L2145 computes validation weight from ::GetSerializeSize(witness); L2220 (Taproot) and L2251 (P2MR) pass the original witness; L2193-2200 and L2227-2236 pop the annex only from the copied stack; script.h L735-739 serializes the full witness Data(). (3) No annex appears in src/test/tapscript_c2_tests.cpp, src/test/large_stack_item_tests.cpp, test/functional/feature_tapscript_c2.py, or the shrincs_keys/p521_keys blocks of feature_p2mr.py; feature_p2mr.py passes annex only to its secp 0xc0 leaf (L203-207) and future 0xc4 leaf (L208-209) plus short/relay cases. (4) feature_p521_tapscript.py
  L304-309 uses taproot_construct and tests annex budget exactly 0 and -1, mirrored by pq_script_assets.json rows 161-162 and bip-tapscript-c2/test-vectors.json rows 138-139; both have prevout scriptPubKey 5120 (P2TR), not P2MR. (5) Parsing pq_script_assets.json and test-vectors.json found 8 and 4 annex rows; P2MR (5220) annex rows are only p2mr/secp (rows 94-95), p2mr/future (96) and p2mr/short (119), with no P2MR 0xc2 row. (6) For the fuzz target''s witness shape, appending a 41-byte annex adds 42 serialized bytes (1-byte CompactSize length plus 41 bytes). No node or fuzz target was compiled or run.'
finder_confidence: 0.93
prior_art: 'On this target, GRV-128583 analyses the validation-weight budget (50 + serialized witness size) and the P-521 charge arithmetic, and my check extends it to the r2 fuzz harness that is supposed to exercise that budget. GRV-120883 and GRV-121214 distinguish validation weight from sigop cost; FND-186555 concerns psbtbumpfee weight estimation; GRV-186533 verifies that ExecuteTapleaf (interpreter.cpp L2145) uses the unmodified full witness including annex and that the shipped code counts annex bytes correctly, so this record differs by checking whether the new r2 fuzz target can reach an annex witness at all: it cannot. FND-193392 already reports that large_stack_item_tests.cpp MakeWitness (L50-55) never adds an annex and that its differential test compares no ScriptExecutionData field; that report is at b469e9c9 before the fuzz target existed. This record covers the new r2 file src/test/fuzz/tapscript_c2.cpp (tapscript_c2_shared_stack): MakeWitness never adds an annex, Spend is P2MR-only,
  and the reference budget reuses the annex-free witness. FND-187427 reports no annex in any 0xc2 SHRINCS or P2MR 0xc2 vector/functional test at b469e9c9; this record confirms that at 50004e9d still no P2MR 0xc2 annex test exists and adds the fuzz-target coverage gap, while noting Taproot 0xc2 P-521 annex budget is covered by feature_p521_tapscript.py L304-309 and pq_script_assets.json rows 161-162.'
pins:
- pin: PIN-EXT-ext-hashstone-rest-r2
  path: src/test/fuzz/tapscript_c2.cpp
  blob: cd599c31f5457fdf9ceb3d03d3c57dd286a6f003
  lines: 49-67
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/50004e9dcfe7e6350e0bea4981dc7e67b986c1a2/src/test/fuzz/tapscript_c2.cpp#L49-L67
- pin: PIN-EXT-ext-hashstone-rest-r2
  path: src/test/fuzz/tapscript_c2.cpp
  blob: cd599c31f5457fdf9ceb3d03d3c57dd286a6f003
  lines: 126-180
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/50004e9dcfe7e6350e0bea4981dc7e67b986c1a2/src/test/fuzz/tapscript_c2.cpp#L126-L180
- pin: PIN-EXT-ext-hashstone-rest-r2
  path: src/script/interpreter.cpp
  blob: 49112ff94aa1f95e4c4afdda35a0b3d1d7162330
  lines: 2133-2148
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/50004e9dcfe7e6350e0bea4981dc7e67b986c1a2/src/script/interpreter.cpp#L2133-L2148
- pin: PIN-EXT-ext-hashstone-rest-r2
  path: src/script/interpreter.cpp
  blob: 49112ff94aa1f95e4c4afdda35a0b3d1d7162330
  lines: 2150-2252
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/50004e9dcfe7e6350e0bea4981dc7e67b986c1a2/src/script/interpreter.cpp#L2150-L2252
- pin: PIN-EXT-ext-hashstone-rest-r2
  path: src/script/script.h
  blob: 9d407e51e512387b7d75fb900999019b4e401f04
  lines: 735-739
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/50004e9dcfe7e6350e0bea4981dc7e67b986c1a2/src/script/script.h#L735-L739
- pin: PIN-EXT-ext-hashstone-bips
  path: bip-tapscript-c2.md
  blob: 5d3b3e8692ffc73f5a11abcc75c45c9cb4a6cd59
  lines: 100-103
  permalink: https://github.com/bitcoin-hashstone/bips/blob/621d3bb8e3ccf8643a1313177a997361cb538d52/bip-tapscript-c2.md#L100-L103
- pin: PIN-EXT-ext-hashstone-bips
  path: bip-tapscript-c2.md
  blob: 5d3b3e8692ffc73f5a11abcc75c45c9cb4a6cd59
  lines: 242-252
  permalink: https://github.com/bitcoin-hashstone/bips/blob/621d3bb8e3ccf8643a1313177a997361cb538d52/bip-tapscript-c2.md#L242-L252
- pin: PIN-EXT-ext-hashstone-rest-r2
  path: test/functional/feature_p521_tapscript.py
  blob: 1c7121fdd89c2baf8be839a70de4957ffcd21a39
  lines: 304-309
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/50004e9dcfe7e6350e0bea4981dc7e67b986c1a2/test/functional/feature_p521_tapscript.py#L304-L309
- pin: PIN-EXT-ext-hashstone-rest-r2
  path: test/functional/feature_p2mr.py
  blob: c1fc6617bdc7cff5e344d3e167ca3b77ddd38dc0
  lines: 203-209
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/50004e9dcfe7e6350e0bea4981dc7e67b986c1a2/test/functional/feature_p2mr.py#L203-L209
- pin: PIN-EXT-ext-hashstone-rest-r2
  path: test/functional/feature_p2mr.py
  blob: c1fc6617bdc7cff5e344d3e167ca3b77ddd38dc0
  lines: 294-350
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/50004e9dcfe7e6350e0bea4981dc7e67b986c1a2/test/functional/feature_p2mr.py#L294-L350
- pin: PIN-EXT-ext-hashstone-rest-r2
  path: src/test/data/pq_script_assets.json
  blob: bbd10b27dfb115ee1d99ebb7a78e48ca36281e44
  lines: 7350-7375
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/50004e9dcfe7e6350e0bea4981dc7e67b986c1a2/src/test/data/pq_script_assets.json#L7350-L7375
- pin: PIN-EXT-ext-hashstone-bips
  path: bip-tapscript-c2/test-vectors.json
  blob: 0a57e3e2c891f327d31691cf13b0a9de43875a3f
  lines: 138-139
  permalink: https://github.com/bitcoin-hashstone/bips/blob/621d3bb8e3ccf8643a1313177a997361cb538d52/bip-tapscript-c2/test-vectors.json#L138-L139
links:
- type: about
  target: COD-hashstone-postmerge-core-callers
- type: cites
  target: GRV-128583
- type: cites
  target: GRV-120883
- type: cites
  target: FND-186555
- type: cites
  target: GRV-186533
- type: cites
  target: FND-193392
- type: cites
  target: FND-187427
- type: cites
  target: GRV-121214
---

# Fuzz target for 0xc2 shared stacks never builds an annex, leaving P2MR annex budget untested

## What the text says

The leaf-version 0xc2 specification sets the sigops budget to 50 plus the serialized size of the input's witness, including CompactSize prefixes (bip-tapscript-c2.md, lines 242-252), and defines the initial stack as the witness without the script, control block and annex (lines 100-103). In the node, ExecuteTapleaf sets m_validation_weight_left from GetSerializeSize(witness) (src/script/interpreter.cpp, lines 2133-2148) using the unmodified witness passed by both Taproot and P2MR branches (lines 2193-2220 and 2227-2251).

## The issue

The fuzz target tapscript_c2_shared_stack never constructs an annex. MakeWitness (src/test/fuzz/tapscript_c2.cpp, lines 49-54) appends only the script and a one-byte control block; Spend builds only a witness-v2 P2MR output (lines 56-67); the reference budget reuses the annex-free witness (lines 156-160). Taproot 0xc2 annex budget is tested separately with a P-521 key (feature_p521_tapscript.py, lines 304-309), but no P2MR 0xc2 test, vector or fuzz input carries an annex, so the target cannot test annex bytes in the P2MR budget.

## Does it matter

A P2MR-only change that computes the budget after removing the annex would pass every existing P2MR test and this fuzz target, rejecting valid P2MR 0xc2 spends whose annex brings the budget to exactly zero. The interpreter currently counts the annex correctly; this is a coverage gap, not a present consensus divergence.

## What would fix it

Append a fuzzer-chosen annex beginning with 0x50 in MakeWitness, compute the reference budget from that same witness, and add a P2MR 0xc2 annex pair at budget zero and minus one to the functional tests.

## Words I introduce

None.

# LSE-348211 working notes

Task: TASK-153198, baseline R4, target COD-hashstone-postmerge-core-callers.
Question: Does omitting the witness annex in `tapscript_c2_shared_stack` fail to test that an annex in P2MR or Taproot 0xc2 still contributes its serialized bytes to `GetSerializeSize(witness)` in `ExecuteTapleaf`?

Outcome: finding (vector-gap, informational).

## Pinned baseline used

- `PIN-EXT-ext-hashstone-rest-r2`: bitcoin-hashstone/bitcoin at `50004e9dcfe7e6350e0bea4981dc7e67b986c1a2`
  - `src/test/fuzz/tapscript_c2.cpp`, blob `cd599c31f5457fdf9ceb3d03d3c57dd286a6f003` (new in r2; absent from r1 `b469e9c9`)
  - `src/script/interpreter.cpp`, blob `49112ff94aa1f95e4c4afdda35a0b3d1d7162330` (same blob as r1)
  - `src/script/script.h`, blob `9d407e51e512387b7d75fb900999019b4e401f04`
  - `test/functional/feature_p521_tapscript.py`, blob `1c7121fdd89c2baf8be839a70de4957ffcd21a39`
  - `test/functional/feature_p2mr.py`, blob `c1fc6617bdc7cff5e344d3e167ca3b77ddd38dc0`
  - `test/functional/feature_tapscript_c2.py`, blob `7663202485a39eaaca42a053ce382aa869c32def`
  - `src/test/tapscript_c2_tests.cpp`, blob `cfe4a2c601b52ca18c6ae2581d904280ae073952`
  - `src/test/large_stack_item_tests.cpp`, blob `4f3797fbca5c7a3d8903924486b6bd93447bdbe3`
  - `src/test/data/pq_script_assets.json`, blob `bbd10b27dfb115ee1d99ebb7a78e48ca36281e44`
- `PIN-EXT-ext-hashstone-bips`: bitcoin-hashstone/bips at `621d3bb8e3ccf8643a1313177a997361cb538d52`
  - `bip-tapscript-c2.md`, blob `5d3b3e8692ffc73f5a11abcc75c45c9cb4a6cd59`
  - `bip-tapscript-c2/test-vectors.json`, blob `0a57e3e2c891f327d31691cf13b0a9de43875a3f`

## What the files show

### Runtime behaviour is correct

- `bip-tapscript-c2.md` L100-103 defines the initial stack as the witness without script, control block and annex; L242-252 sets sigops budget to `50 + serialized size of the input's witness, including CompactSize prefixes`.
- `src/script/interpreter.cpp` L2133-2148: `ExecuteTapleaf` sets `execdata.m_validation_weight_left = ::GetSerializeSize(witness) + VALIDATION_WEIGHT_OFFSET` at L2145.
- `VerifyWitnessProgram` takes `const CScriptWitness& witness` at L2150 and copies it to `stack = witness.ToVectors()` at L2156. It pops the annex only from the copied stack (Taproot L2193-2200; P2MR L2227-2236) and calls `ExecuteTapleaf(std::move(stack), witness, ...)` with the original witness at L2220 and L2251.
- `src/script/script.h` L735-739 serializes the full `Data()` of `CScriptWitness`; `VALIDATION_WEIGHT_OFFSET` is 50 at L91.
- Therefore the shipped code counts annex bytes; no current runtime defect.

### Fuzz target omits annex and is P2MR-only

`src/test/fuzz/tapscript_c2.cpp`:

- L49-54 `MakeWitness`: appends script and one-byte `{TAPROOT_LEAF_TAPSCRIPT_C2 | 1}` control block only; no annex ever.
- L56-67 `Spend`: constructs `CScript() << OP_2 << root`, i.e. a P2MR witness-v2 output, not Taproot v1.
- L156-160 reference: `execdata.m_validation_weight_left = ::GetSerializeSize(MakeWitness(stack, script)) + VALIDATION_WEIGHT_OFFSET`, reusing the same annex-free witness.
- The file contains no string "annex" and no `0x50` tag construction.
- So `tapscript_c2_shared_stack` cannot exercise an annex at all, in P2MR or Taproot.

### Existing coverage elsewhere

- Taproot 0xc2 annex budget IS covered: `test/functional/feature_p521_tapscript.py` L304-309 (uses `taproot_construct`, i.e. P2TR) tests an annex that brings the budget to exactly 0 and one byte shorter that leaves -1. Same rows are in `src/test/data/pq_script_assets.json` rows 161-162 (L7350-7375) and `bip-tapscript-c2/test-vectors.json` rows 136-139 (L138-139); all have prevout scriptPubKey `5120` (OP_1 push32, Taproot v1).
- No P2MR 0xc2 annex test anywhere at r2:
  - `src/test/fuzz/tapscript_c2.cpp`: no annex.
  - `src/test/tapscript_c2_tests.cpp`: no annex string.
  - `src/test/large_stack_item_tests.cpp`: no annex string.
  - `test/functional/feature_tapscript_c2.py`: no annex string.
  - `test/functional/feature_p2mr.py`: annex used only on secp 0xc0 leaf (L203-207), future 0xc4 leaf (L208-209), short stack (L248), relay secp (L277-279); `shrincs_keys` (L294-325) and `p521_keys` (L327 onward) have no annex.
  - `pq_script_assets.json`: 8 annex rows. P2MR (`5220`) annex rows are rows 94-95 (p2mr/secp, 0xc0), 96 (p2mr/future, 0xc4), 119 (p2mr/short, two-element mismatch). Taproot annex rows are p521/tapscript exact-budget/message rows. None is P2MR 0xc2.
  - `bip-tapscript-c2/test-vectors.json`: 4 annex rows, all p521/tapscript P2TR.
- Plausible wrong implementation escaping existing tests: a P2MR-branch-only change that computes the validation-weight budget from the witness after removing the annex (e.g., changing the r2 P2MR branch at `interpreter.cpp` L2251 to pass a witness built from the post-pop `stack`). Existing P2MR tests have no annex and the fuzz target never adds one; Taproot P-521 annex tests would not catch a P2MR-only change. Such a change would reject valid P2MR 0xc2 spends whose annex makes the budget exactly 0 (off by the annex's serialized bytes, e.g. 42 bytes for a 41-byte annex: 1-byte CompactSize length plus 41).

## Why finding rather than null or already-reported

- The code behaviour holds, but the lead asks whether the fuzz target fails to test annex contribution. That is a concrete test-coverage gap under the review's "not tested" rule. Required behaviour is in bip-tapscript-c2.md L242-252; the harness never constructs the input that distinguishes the wrong implementation.
- Not already-reported: GRV-186533 verifies the runtime full-witness budget but not the fuzz harness. FND-193392 reports the annex omission in the older unit differential test `src/test/large_stack_item_tests.cpp` at b469e9c9 (before the fuzz target existed). FND-187427 reports no annex on 0xc2 SHRINCS or P2MR 0xc2 in vectors/functional tests at b469e9c9 but not the new r2 fuzz target. This record covers the new `src/test/fuzz/tapscript_c2.cpp` (r2) and confirms no P2MR 0xc2 annex coverage at 50004e9d.
- Cited required prior record: GRV-128583 (validation-weight arithmetic); also GRV-120883, FND-186555.

## Verification run

Script: `check_annex_coverage.py` (Python 3 stdlib; run with `python3 check_annex_coverage.py`).
It checks 11 git blob hashes, parses the fuzz target, interpreter, unit/functional test files and both JSON vector sets, and prints all results. All assertions passed. No node or fuzz target was compiled or executed (static/text question; no compiled behaviour needed).

Note from `notes.md` (previous contributor on the same task) matched the text observations but called it null because the runtime code counts annex. I rechecked the pinned lines; under this task's explicit rule that an untested case is a recordable gap, the P2MR 0xc2 annex budget gap is filed as an informational vector-gap.


The agent wrote check_annex_coverage.py (6489 characters) as well. That is too long to carry here, so what it establishes is stated above instead.
