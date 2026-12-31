---
id: FND-325051
type: finding
title: No 0xc2 vector or test skips a 48-byte SHRINCS check in an untaken OP_IF branch
summary: At b469e9c9, neither 0xc2 vector file nor the functional and unit tests put a 48-byte SHRINCS key OP_CHECKSIG in an unexecuted OP_IF branch. A validator that charges 750 or verifies it before execution passes every stored test while wrongly rejecting valid spends.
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
task: TASK-155256
lease: LSE-373562
finding_type: vector-gap
claim: At bitcoin-hashstone/bips 621d3bb8 and bitcoin-hashstone/bitcoin b469e9c9, no leaf-0xc2 vector or test with a fixed expected result puts OP_CHECKSIG with a 48-byte SHRINCS key and a non-empty stateless signature in an unexecuted OP_IF branch. The 200 draft vectors and 168 node asset rows contain only three conditional scripts (minimal OP_IF argument, 6000- and 6001-byte pushes in a dead branch), none with a signature opcode inside a conditional region; the functional test has only the minimal-argument conditional, and the randomized unit test uses a mock checker and compares the interpreter with itself. An implementation that charges 750 or verifies such a dead check before execution passes all stored tests while rejecting valid spends.
targets:
- SPC-hashstone-tapscript-c2
claimed_severity: informational
assumptions:
- Vector rows are zero-based unless a physical line number is given; physical lines are as the JSON files are stored at the pins.
- The census script decodes only the witness element before the control block, after stripping a trailing annex, and treats rows with fewer than two remaining elements as not executing a leaf script.
- The pinned node was read, not built or run; the no-hashing conclusion follows from the call path, not from an instrumented run.
- The SHA-256 tapleaf commitment over the script is not counted as a SHRINCS verification compression; it is computed for every script-path spend regardless of branch.
evidence: 'Pins and blobs: bip-tapscript-c2.md blob 5d3b3e86 L105-121 (OP_SUCCESS pre-scan then execution), L125-132 (BIP342 rules plus two changes), L188-203 (signature check, empty signature returns unsatisfied, then budget decrement 750/160 by indicator), L251-255 (budget 50 + serialized witness; nothing but a signature check charged), L381-382 (indicator identifies charge before any hashing). test-vectors.json blob 0a57e3e2, 200 rows: my check_unexec_branch.py decoded every leaf script and found only 3 conditional scripts, rows 76/150/151 (physical lines 78, 152, 153): 635168 minimalif, and dead-branch 6001/6000-byte pushes; 0 rows with a signature opcode inside a conditional region. Node: interpreter.cpp blob 49112ff9 L567 and L610 skip ordinary opcodes when fExec is false (only conditional opcodes pass the gate); L1171-1215 reach EvalChecksig only from executed OP_CHECKSIG/VERIFY/ADD; EvalChecksigTapscript L368-423 sets success=!sig.empty() L381, decrements 750/160 L385-396, and calls
  CheckShrincsSignature only if success L405; CheckShrincsSignature L1906-1927 calls VerifyShrincsSignature L1926; shrincs.cpp blob 50daa127 Verify L343-387 runs the SHA-256 hashing only from that call; ExecuteWitnessScript L2032-2054 pre-scans only GetOp/decode and IsOpSuccess and does not hash; weight starts at witness serialized size + 50 L2145; script.h blob 9d407e51 L66-91 defines 750/160/201/50/offset/6000; WitnessSigOps L2385-2399 returns 0 for non-v0. pq_script_assets.json blob bbd10b27, 168 rows, only conditional row 76 at L1604-1616, 0 signature opcodes in conditionals. pq_script_assets_tests.cpp blob be665dc9 L75-122 replays all rows and checks expected errors. feature_tapscript_c2.py blob 76632024 leaves L265-320 have only minimalif L309 conditional, and L400-423 test 750 in executed checks only. large_stack_item_tests.cpp blob 4f3797fb L35-48 MockChecker returns true without SHRINCS hashing, L162-206 random_scripts compares VerifyScript with EvalScript of the same interpreter
  template, and its random items never have first byte 255. Commands: python3 -I check_unexec_branch.py (output: bips 200 rows, 3 conditional, 0 signature opcodes in conditional; node 168 rows, 1 conditional, 0 in conditional); grep sweeps of all files containing TAPSCRIPT_C2 and all test files for dead-branch checks found only 32-byte-key checks in feature_taproot.py L1104-1109 and L1194-1195.'
finder_confidence: 0.88
prior_art: GRV-194416 answered the runtime-charging half for untaken branches from interpreter.cpp L384-396 and L610, but explicitly did not read the test vectors and did not trace the SHA-256 verification calls; this record confirms the no-hashing path through CheckShrincsSignature and Verify, and adds the census of both 0xc2 vector files and the node tests that shows the 48-byte stateless case is unrepresented in an unexecuted branch. GRV-119990 pins the contrasting eager check for 6000-byte pushes before fExec (L571-574), and FND-193649 reports the same dead-branch test gap for OP_CHECKMULTISIG; neither covers a 48-byte SHRINCS check or its 750 charge. FND-285423 reports the dead-branch gap for unknown-key 50-unit checks in the shared/node vectors; this record covers the separate SHRINCS key length and the stateless 750 charge and verification path, plus the draft test-vectors.json file it does not cover.
pins:
- pin: PIN-EXT-ext-hashstone-bips
  path: bip-tapscript-c2.md
  blob: 5d3b3e8692ffc73f5a11abcc75c45c9cb4a6cd59
  lines: 105-121
  permalink: https://github.com/bitcoin-hashstone/bips/blob/621d3bb8e3ccf8643a1313177a997361cb538d52/bip-tapscript-c2.md#L105-L121
- pin: PIN-EXT-ext-hashstone-bips
  path: bip-tapscript-c2.md
  blob: 5d3b3e8692ffc73f5a11abcc75c45c9cb4a6cd59
  lines: 125-132
  permalink: https://github.com/bitcoin-hashstone/bips/blob/621d3bb8e3ccf8643a1313177a997361cb538d52/bip-tapscript-c2.md#L125-L132
- pin: PIN-EXT-ext-hashstone-bips
  path: bip-tapscript-c2.md
  blob: 5d3b3e8692ffc73f5a11abcc75c45c9cb4a6cd59
  lines: 188-203
  permalink: https://github.com/bitcoin-hashstone/bips/blob/621d3bb8e3ccf8643a1313177a997361cb538d52/bip-tapscript-c2.md#L188-L203
- pin: PIN-EXT-ext-hashstone-bips
  path: bip-tapscript-c2.md
  blob: 5d3b3e8692ffc73f5a11abcc75c45c9cb4a6cd59
  lines: 251-255
  permalink: https://github.com/bitcoin-hashstone/bips/blob/621d3bb8e3ccf8643a1313177a997361cb538d52/bip-tapscript-c2.md#L251-L255
- pin: PIN-EXT-ext-hashstone-bips
  path: bip-tapscript-c2.md
  blob: 5d3b3e8692ffc73f5a11abcc75c45c9cb4a6cd59
  lines: 381-382
  permalink: https://github.com/bitcoin-hashstone/bips/blob/621d3bb8e3ccf8643a1313177a997361cb538d52/bip-tapscript-c2.md#L381-L382
- pin: PIN-EXT-ext-hashstone-bips
  path: bip-tapscript-c2/test-vectors.json
  blob: 0a57e3e2c891f327d31691cf13b0a9de43875a3f
  lines: 78-78
  permalink: https://github.com/bitcoin-hashstone/bips/blob/621d3bb8e3ccf8643a1313177a997361cb538d52/bip-tapscript-c2/test-vectors.json#L78-L78
- pin: PIN-EXT-ext-hashstone-bips
  path: bip-tapscript-c2/test-vectors.json
  blob: 0a57e3e2c891f327d31691cf13b0a9de43875a3f
  lines: 152-153
  permalink: https://github.com/bitcoin-hashstone/bips/blob/621d3bb8e3ccf8643a1313177a997361cb538d52/bip-tapscript-c2/test-vectors.json#L152-L153
- pin: PIN-EXT-ext-hashstone-rest
  path: src/script/interpreter.cpp
  blob: 49112ff94aa1f95e4c4afdda35a0b3d1d7162330
  lines: 368-423
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/script/interpreter.cpp#L368-L423
- pin: PIN-EXT-ext-hashstone-rest
  path: src/script/interpreter.cpp
  blob: 49112ff94aa1f95e4c4afdda35a0b3d1d7162330
  lines: 560-611
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/script/interpreter.cpp#L560-L611
- pin: PIN-EXT-ext-hashstone-rest
  path: src/script/interpreter.cpp
  blob: 49112ff94aa1f95e4c4afdda35a0b3d1d7162330
  lines: 1171-1215
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/script/interpreter.cpp#L1171-L1215
- pin: PIN-EXT-ext-hashstone-rest
  path: src/script/interpreter.cpp
  blob: 49112ff94aa1f95e4c4afdda35a0b3d1d7162330
  lines: 1905-1927
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/script/interpreter.cpp#L1905-L1927
- pin: PIN-EXT-ext-hashstone-rest
  path: src/script/interpreter.cpp
  blob: 49112ff94aa1f95e4c4afdda35a0b3d1d7162330
  lines: 2032-2054
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/script/interpreter.cpp#L2032-L2054
- pin: PIN-EXT-ext-hashstone-rest
  path: src/script/interpreter.cpp
  blob: 49112ff94aa1f95e4c4afdda35a0b3d1d7162330
  lines: 2131-2147
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/script/interpreter.cpp#L2131-L2147
- pin: PIN-EXT-ext-hashstone-rest
  path: src/script/interpreter.cpp
  blob: 49112ff94aa1f95e4c4afdda35a0b3d1d7162330
  lines: 2385-2399
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/script/interpreter.cpp#L2385-L2399
- pin: PIN-EXT-ext-hashstone-rest
  path: src/script/script.h
  blob: 9d407e51e512387b7d75fb900999019b4e401f04
  lines: 66-91
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/script/script.h#L66-L91
- pin: PIN-EXT-ext-hashstone-rest
  path: src/crypto/shrincs.cpp
  blob: 50daa127ea48a46451a1b8b8c4788e61c855bd1b
  lines: 343-387
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/crypto/shrincs.cpp#L343-L387
- pin: PIN-EXT-ext-hashstone-rest
  path: src/test/data/pq_script_assets.json
  blob: bbd10b27dfb115ee1d99ebb7a78e48ca36281e44
  lines: 1604-1616
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/test/data/pq_script_assets.json#L1604-L1616
- pin: PIN-EXT-ext-hashstone-rest
  path: src/test/pq_script_assets_tests.cpp
  blob: be665dc9f96bfee5ac12eb9f8e6eb0bba1ff159c
  lines: 75-122
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/test/pq_script_assets_tests.cpp#L75-L122
- pin: PIN-EXT-ext-hashstone-rest
  path: test/functional/feature_tapscript_c2.py
  blob: 7663202485a39eaaca42a053ce382aa869c32def
  lines: 265-320
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/test/functional/feature_tapscript_c2.py#L265-L320
- pin: PIN-EXT-ext-hashstone-rest
  path: test/functional/feature_tapscript_c2.py
  blob: 7663202485a39eaaca42a053ce382aa869c32def
  lines: 400-423
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/test/functional/feature_tapscript_c2.py#L400-L423
- pin: PIN-EXT-ext-hashstone-rest
  path: src/test/large_stack_item_tests.cpp
  blob: 4f3797fbca5c7a3d8903924486b6bd93447bdbe3
  lines: 35-48
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/test/large_stack_item_tests.cpp#L35-L48
- pin: PIN-EXT-ext-hashstone-rest
  path: src/test/large_stack_item_tests.cpp
  blob: 4f3797fbca5c7a3d8903924486b6bd93447bdbe3
  lines: 162-206
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/test/large_stack_item_tests.cpp#L162-L206
links:
- type: about
  target: SPC-hashstone-tapscript-c2
- type: cites
  target: GRV-194416
- type: cites
  target: GRV-119990
- type: cites
  target: FND-193649
- type: cites
  target: FND-285423
---

# No 0xc2 vector or test skips a 48-byte SHRINCS check in an untaken OP_IF branch

## What the text says

Leaf version 0xc2 follows BIP 342 execution: an unexecuted OP_IF branch is skipped, and only a signature check with a non-empty signature decrements the budget. A 48-byte SHRINCS key costs 750 when the signature's first byte is 255 and 160 otherwise; nothing else is charged.

## The issue

This concerns test coverage in the node and its vectors, not SHRINCS itself. Between the two vector files, the only conditional scripts are a minimal-argument OP_IF test and two unexecuted large pushes. None has a signature opcode in any conditional region, and the deterministic tests add no 48-byte SHRINCS check in a dead branch.

## Does it matter

A validator that charges 750 for a dead stateless check, or verifies it eagerly, passes every stored case. The first rejects a valid spend whose executed checks leave less than 750; the second rejects a valid spend with an invalid signature in the dead branch. The pinned interpreter itself is correct.

## What would fix it

Add fixed-expectation vectors with an untaken OP_IF branch holding a 48-byte key and a stateless signature, and with an invalid 5777-byte signature there. Pair the first with executed checks that leave the budget below 750.

## Words I introduce

None.

# TASK-155256 / LSE-373562 — working notes

Question: when a stateless SHRINCS `OP_CHECKSIG` (48-byte key, signature first byte 255) sits inside an unexecuted `OP_IF` branch of leaf version 0xc2, are neither the 750 sigops nor any SHRINCS SHA-256 verification compressions incurred?

## Answer

The pinned specification and pinned node code say and do the right thing:

- **Zero sigop deduction:** the 750/160 charge is inside `EvalChecksigTapscript`, which is reached only from the executed `OP_CHECKSIG`, `OP_CHECKSIGVERIFY`, or `OP_CHECKSIGADD` handler. `EvalScriptImpl` computes `fExec` and gates ordinary opcodes on it, so an opcode in an untaken `OP_IF` branch never reaches the handler or the charge.
- **Zero SHRINCS verification hashing:** `CheckShrincsSignature` is called only from `EvalChecksigTapscript` after the charge, and `VerifyShrincsSignature` (the `shrincs::Verify` path with its SHA-256 hashing) is called only from `CheckShrincsSignature`. The only whole-script pass before execution is `ExecuteWitnessScript`'s `OP_SUCCESSx`/decode scan, which does not hash signature data. The ordinary `OP_CHECKSIG` opcode is still decoded and its pushed bytes copied/length-checked before `fExec`, but no SHRINCS verification hash occurs.
- **Budget nuance:** the budget starts at `GetSerializeSize(witness) + 50`, so bytes placed in an unexecuted branch script still increase the budget through the witness size. The question's claim is about the 750 sigop deduction and verification hashing, which are not incurred; tapleaf commitment SHA-256 over the script is unavoidable for every script-path spend and is not a SHRINCS verification compression.

However, **no pinned 0xc2 vector or fixed-expectation test exercises this case**. This satisfies the review's two-part rule for an untested behaviour:

1. Written requirement: `bip-tapscript-c2.md` L105-121 (execution follows the script rules; unexecuted `OP_IF` branches are skipped by BIP342 execution), L125-132 (only listed push and signature-opcode differences), L188-203 (signature check step: budget decrement, then verification; only reached for a signature check), L251-255 ("Nothing but a signature check is charged to the budget"), L381-382 (indicator fixes the charge before any hashing).
2. Plausible wrong version passes all existing tests: a validator that pre-scans a leaf for a 48-byte key with a 255 indicator and charges 750 before executing branches, or eagerly verifies the dead-branch signature, would pass every stored vector/test because none contains that construct in a conditional region, yet it would reject valid spends (e.g., executed checks leave <750 budget and the dead branch contains a one-byte `0xff` signature; or dead branch contains an invalid 5777-byte signature).

Outcome filed as `finding` (`vector-gap`, informational), not `null-result`, per the prompt rule for untested behaviour with both conditions met. The finding is against test coverage, not the pinned node's current behaviour.

## Pinned revisions and blobs

- `PIN-EXT-ext-hashstone-bips` = bitcoin-hashstone/bips 621d3bb8e3ccf8643a1313177a997361cb538d52
  - `bip-tapscript-c2.md` blob `5d3b3e8692ffc73f5a11abcc75c45c9cb4a6cd59`
  - `bip-tapscript-c2/test-vectors.json` blob `0a57e3e2c891f327d31691cf13b0a9de43875a3f` (200 rows)
- `PIN-EXT-ext-hashstone-rest` = bitcoin-hashstone/bitcoin b469e9c9409301429f46a1fbeda005df702e7ca0
  - `src/script/interpreter.cpp` blob `49112ff94aa1f95e4c4afdda35a0b3d1d7162330`
  - `src/script/script.h` blob `9d407e51e512387b7d75fb900999019b4e401f04`
  - `src/crypto/shrincs.cpp` blob `50daa127ea48a46451a1b8b8c4788e61c855bd1b`
  - `src/test/data/pq_script_assets.json` blob `bbd10b27dfb115ee1d99ebb7a78e48ca36281e44` (168 rows)
  - `src/test/pq_script_assets_tests.cpp` blob `be665dc9f96bfee5ac12eb9f8e6eb0bba1ff159c`
  - `test/functional/feature_tapscript_c2.py` blob `7663202485a39eaaca42a053ce382aa869c32def`
  - `src/test/large_stack_item_tests.cpp` blob `4f3797fbca5c7a3d8903924486b6bd93447bdbe3`

## Code path trace (node b469e9c9)

1. `EvalScriptImpl` (`interpreter.cpp` L560-611): `bool fExec = vfExec.all_true();` at L567; `GetOp` at L572; push-size check at L574-575; disabled opcodes L584-599; push opcode only if `fExec` L605-609; otherwise `else if (fExec || (OP_IF <= opcode && opcode <= OP_ENDIF))` at L610. Conditional opcodes update the condition stack; `OP_CHECKSIG`, `OP_CHECKSIGVERIFY` (L1171-1194), and `OP_CHECKSIGADD` (L1196-1215) are ordinary opcodes, so they are reached only when `fExec` is true.
2. `EvalChecksig` (L431-439) dispatches `TAPSCRIPT` and `TAPSCRIPT_C2` to `EvalChecksigTapscript`.
3. `EvalChecksigTapscript` (L368-423): key type booleans L379-380 (`shrincs_key` requires `sigversion == TAPSCRIPT_C2` and `pubkey.size() == shrincs::PUBKEY_SIZE`); `success = !sig.empty()` L381; weight selection L385-391 (750 if `sig[0] == SHRINCS_STATELESS_INDICATOR`, else 160); budget decrement/check L393-396; `CheckShrincsSignature` only under `if (success && ...)` L404-407.
4. `CheckShrincsSignature` (L1906-1927): size/hash-type checks, `SignatureHashSchnorr` L1923, `VerifyShrincsSignature` L1926. No call is made for an unexecuted opcode because the interpreter never calls `EvalChecksig`.
5. `shrincs::Verify` (`crypto/shrincs.cpp` L343-387): stateless dispatch L353-357 to `slh_dsa_verify` L262-293; stateful hashing L359-386. These SHA-256 compressions are all downstream of the `VerifyShrincsSignature` call.
6. Pre-execution scans: `ExecuteWitnessScript` L2032-2054 runs `GetOp` over the script and checks `IsOpSuccess`; it can return success or a decode error, does not evaluate conditionals, and does not hash signature data. `VerifyWitnessProgram`/`ExecuteTapleaf` set `m_validation_weight_left = GetSerializeSize(witness) + VALIDATION_WEIGHT_OFFSET` at L2145. `WitnessSigOps` L2385-2399 returns 0 for witness versions other than 0, so no static legacy sigop count is added.
7. Constants in `script.h`: `VALIDATION_WEIGHT_PER_SIGOP_PASSED=50` L67, `VALIDATION_WEIGHT_P521=201` L72, `SHRINCS_STATELESS_INDICATOR=255` L81, `VALIDATION_WEIGHT_SHRINCS_STATEFUL=160` L82, `VALIDATION_WEIGHT_SHRINCS_STATELESS=750` L83, `MAX_TAPSCRIPT_C2_ELEMENT_SIZE=6000` L88, `VALIDATION_WEIGHT_OFFSET=50` L91.

## Vector census

Script: `check_unexec_branch.py` (in this work folder). It reads each JSON row as data, strips a trailing annex element when the last witness byte starts with `0x50`, takes the script as the element before the control block, decodes opcodes, tracks static `OP_IF`/`OP_NOTIF`/`OP_ELSE`/`OP_ENDIF` depth, and counts `OP_CHECKSIG`/`OP_CHECKSIGVERIFY`/`OP_CHECKSIGADD` with depth > 0.

Run `python3 -I check_unexec_branch.py`:

- bips `test-vectors.json` (200 rows): 3 conditional rows; 129 rows with any signature opcode; **0 rows with a signature opcode inside a conditional region**.
  - row 76 (physical line 78): `c2/minimalif`, script `635168` (`OP_IF OP_1 OP_ENDIF`), no signature opcode
  - row 150 (line 152): `c2/unexec_over`, script `00 63 4d71 17 ...` (6001-byte push in dead branch), fails `PUSH_SIZE`
  - row 151 (line 153): `c2/unexec_max`, script `00 63 4d70 17 ...` (6000-byte push in dead branch), succeeds
- node `pq_script_assets.json` (168 rows): 1 conditional row; 122 rows with any signature opcode; **0 rows with a signature opcode inside a conditional region**.
  - row 76 at lines 1604-1616: `c2/minimalif`, script `635168`

## Test review

- `pq_script_assets_tests.cpp` L75-122 replays every row of `pq_script_assets.json` and checks the expected error string plus flag subset/superset behaviour. It therefore inherits the vector gap above and would exercise a new row.
- `feature_tapscript_c2.py`: leaves L265-320 contain only one conditional script, `("minimalif", CScript([OP_IF, OP_1, OP_ENDIF]))` at L309. Dead-branch push tests live in the two JSON vector files (`unexec_max`/`unexec_over`); the functional test's executed SHRINCS budget tests are L400-423 and use `mix_stateful`/`mix_stateless` leaves with no `OP_IF`.
- `feature_p2mr.py` L295-363 uses 0xc2 SHRINCS leaves but no conditional branches (`OP_IF`/`OP_NOTIF`/`OP_ELSE` do not appear).
- `feature_p521_tapscript.py` has no `OP_IF`/`OP_NOTIF`/`OP_ELSE` leaves; its branches are not conditional branches.
- `feature_taproot.py` has unexecuted-branch tests (e.g. L1104-1109, L1194-1195) but they use 32-byte secp256k1 keys, not 48-byte SHRINCS keys.
- `large_stack_item_tests.cpp`: `MockChecker` L35-48 returns true for a signature with odd first byte without invoking `VerifyShrincsSignature` or any SHA-256; `random_scripts` L162-206 uses `OP_IF`/`OP_CHECKSIG` from `OTHER_OPS` but compares `VerifyScript` with `EvalScript` on the same interpreter template (`Compare`), so a shared-interpreter mutation changes both sides; its random items have first/last bytes only 0, 1, or `0x80`, so the stateless indicator 255 is never generated. It is not a fixed-expectation test for the 750 path.
- A grep over every file containing `TAPSCRIPT_C2` plus the functional test files found no other dead-branch 48-byte SHRINCS check.

## Why finding rather than null-result / already-reported

- `GRV-194416` (TASK-155174, same target) already established the runtime-charge half for untaken branches and the absence of static sigop counting, but its own record says it did not read the test vectors and it does not trace the SHA-256 hashing calls. It leaves the test coverage part of the question open.
- `GRV-119990` pins the contrasting eager push-limit check before `fExec` (and vectors 150/151) and `FND-193649` covers the same gap for disabled `OP_CHECKMULTISIG` in a dead branch; `FND-285423` covers unknown-key 50-unit checks in dead branches of `pq_script_assets.json` and the 153-row interop file. None covers a 48-byte SHRINCS key with the stateless 750 charge or the draft `bip-tapscript-c2/test-vectors.json` file.
- The missing test meets both untested-behaviour conditions, so the outcome is `finding` (vector-gap, informational), citing `GRV-194416` in prior/prior_art as the prior null result it extends.

## Suggested minimal test shape

A fixed-expectation leaf can keep a one-byte `0xff` signature in the dead branch so the witness stays small, avoiding a large-budget inflation:

- Stack: one valid SHRINCS signature and 48-byte key; script executes repeated `OP_2DUP OP_CHECKSIGVERIFY` enough times that the remaining budget is <750, then has an untaken `OP_IF` branch `[0x01 0xff] [48-byte key] OP_CHECKSIG OP_ENDIF OP_1`.
- Correct node: skipped dead branch, success. A validator that pre-charges 750 for the dead stateless check: `SCRIPT_ERR_TAPSCRIPT_VALIDATION_WEIGHT`.
- Second leaf: dead branch holds an invalid 5777-byte `0xff...` signature and 48-byte key; correct node succeeds, a validator eager-verifying the dead branch rejects.

## Limits

- No build or execution of the pinned node was performed. The code-path conclusion is from static reading; the census was executed with `python3 -I check_unexec_branch.py` on the pinned JSON files.
- The census treats rows with a valid script/control pair; rows with fewer than two witness elements after annex stripping do not execute a leaf script and were skipped (3 node rows). None of the skipped rows is a conditional script.
- Byte-level runtime hash counts (e.g. instrumentation of `CSHA256`) were not measured; the claim is no verification hash is invoked, not a specific counter value.


## Script check_unexec_branch.py

```python
#!/usr/bin/env python3
"""Census of conditional branches and signature opcodes in pinned 0xc2 vectors.

Reads the two pinned JSON vector files as data. It decodes each leaf script
(witness element before the control block, skipping a trailing annex), tracks
static OP_IF/OP_NOTIF/OP_ELSE/OP_ENDIF nesting, and reports:
  * every row whose leaf script has a conditional opcode;
  * every row with a signature opcode (OP_CHECKSIG, OP_CHECKSIGVERIFY,
    OP_CHECKSIGADD) inside a conditional region, and whether any such row
    exists at all.
No upstream code is built or run.
"""
import hashlib, json

BIPS = "pins/bitcoin-hashstone--bips-621d3bb8e3ccf8643a1313177a997361cb538d52/bip-tapscript-c2/test-vectors.json"
NODE = "pins/bitcoin-hashstone--bitcoin-b469e9c9409301429f46a1fbeda005df702e7ca0/src/test/data/pq_script_assets.json"

def blob(path):
    data = open(path, 'rb').read()
    return "sha256=" + hashlib.sha256(data).hexdigest()[:16] + " blob=" + hashlib.sha1(b"blob %d\0" % len(data) + data).hexdigest()

def decode(script):
    """Return (opcodes, error). Each opcode is (offset, op, data)."""
    out = []
    i = 0
    n = len(script)
    while i < n:
        start = i
        op = script[i]; i += 1
        data = b""
        if 1 <= op <= 0x4b:
            if i + op > n: return out, (start, "truncated direct push")
            data = script[i:i+op]; i += op
        elif op == 0x4c:
            if i + 1 > n: return out, (start, "truncated OP_PUSHDATA1")
            l = script[i]; i += 1
            if i + l > n: return out, (start, "truncated OP_PUSHDATA1 payload")
            data = script[i:i+l]; i += l
        elif op == 0x4d:
            if i + 2 > n: return out, (start, "truncated OP_PUSHDATA2")
            l = int.from_bytes(script[i:i+2], 'little'); i += 2
            if i + l > n: return out, (start, "truncated OP_PUSHDATA2 payload")
            data = script[i:i+l]; i += l
        elif op == 0x4e:
            if i + 4 > n: return out, (start, "truncated OP_PUSHDATA4")
            l = int.from_bytes(script[i:i+4], 'little'); i += 4
            if i + l > n: return out, (start, "truncated OP_PUSHDATA4 payload")
            data = script[i:i+l]; i += l
        out.append((start, op, data))
    return out, None

def analyze(script):
    ops, err = decode(script)
    depth = 0
    has_cond = False
    sig_in_cond = []
    sig_any = []
    sigs = (0xac, 0xad, 0xba)
    for off, op, data in ops:
        if op in (0x63, 0x64):       # OP_IF, OP_NOTIF
            has_cond = True
            depth += 1
        elif op == 0x67:             # OP_ELSE
            has_cond = True
        elif op == 0x68:             # OP_ENDIF
            has_cond = True
            if depth: depth -= 1
        elif op in sigs:
            sig_any.append((off, op, depth))
            if depth > 0:
                sig_in_cond.append((off, op, depth))
    return ops, err, has_cond, sig_any, sig_in_cond

def rows(path):
    for i, r in enumerate(json.load(open(path))):
        body = r.get('success') or r.get('failure')
        witness = [bytes.fromhex(x) for x in body['witness']]
        # Annex, if present, is the last witness element and begins with 0x50.
        # Strip it before locating the script/control pair; rows with fewer
        # than two remaining elements fail before any leaf script runs.
        body_elts = witness[:-1] if witness and witness[-1][:1] == b"\x50" else witness
        if len(body_elts) < 2:
            yield i, r, witness, None
            continue
        script = body_elts[-2]
        yield i, r, witness, script

def main():
    for label, path in [("bips-test-vectors", BIPS), ("node-pq-script-assets", NODE)]:
        print("==", label, blob(path))
        n = cond_rows = sig_any_rows = sig_in_cond_rows = short = 0
        for i, r, witness, script in rows(path):
            n += 1
            if script is None:
                short += 1
                continue
            ops, err, has_cond, sig_any, sig_in_cond = analyze(script)
            if err:
                print("  decode error row", i, err)
            if has_cond:
                cond_rows += 1
                print("  conditional row", i, r.get('comment',''), "len", len(script), "sha1", hashlib.sha1(script).hexdigest(), "script", script.hex()[:120] + ("..." if len(script)>120 else ""))
            if sig_any:
                sig_any_rows += 1
            if sig_in_cond:
                sig_in_cond_rows += 1
        print("  rows:", n, "short witness rows:", short)
        print("  rows with conditional opcode:", cond_rows)
        print("  rows with any signature opcode:", sig_any_rows)
        print("  rows with signature opcode inside a conditional region:", sig_in_cond_rows)
        print()

if __name__ == '__main__':
    main()
```
