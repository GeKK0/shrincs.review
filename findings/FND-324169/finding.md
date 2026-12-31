---
id: FND-324169
type: finding
title: Six-argument EvalScript accepts 0xc2 with uninitialized validation weight
summary: No pinned caller invokes EvalScript on 0xc2 uninitialized, but the six-argument EvalScript overload (interpreter.cpp L1358-1362) accepts TAPSCRIPT_C2 and default-constructs ScriptExecutionData; a non-empty OP_CHECKSIG* hits assert(m_validation_weight_left_init) L392 or reads an indeterminate value.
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
task: TASK-154186
lease: LSE-372414
finding_type: impl-bug
claim: At bitcoin-hashstone/bitcoin commit b469e9c9409301429f46a1fbeda005df702e7ca0, the six-parameter EvalScript overload (src/script/interpreter.cpp L1358-1362, declared at src/script/interpreter.h L429) constructs a default ScriptExecutionData (m_validation_weight_left_init=false at interpreter.h L244) and forwards any SigVersion to the seven-parameter overload. Called with SigVersion::TAPSCRIPT_C2 on a 0xc2 leaf with a non-empty OP_CHECKSIG/OP_CHECKSIGVERIFY/OP_CHECKSIGADD, EvalChecksigTapscript enters its weight block (interpreter.cpp L381-397) and hits assert(execdata.m_validation_weight_left_init) at L392, aborting; with assertions disabled, L393 decrements the indeterminate m_validation_weight_left and a later signature hash asserts or reads the uninitialized tapleaf field at L1679-1680. The overload neither rejects tapscript sigversions nor accepts a caller-supplied execdata. Every pinned use of this overload passes SigVersion::BASE, and the only pinned EvalScript call with TAPSCRIPT_C2
  is the test Reference helper at src/test/large_stack_item_tests.cpp L70-80, which uses the seven-parameter overload and sets m_validation_weight_left and m_validation_weight_left_init before the call.
targets:
- COD-hashstone-postmerge-core-callers
- COD-hashstone-pr7-tapscript-c2
claimed_severity: low
severity_argument: 'Matches the low row of policy/severity.yaml: a deviation with no plausible path to a broken property, defence-in-depth, and edge-case non-interoperability with no security effect. No pinned production caller invokes the six-argument EvalScript overload with TAPSCRIPT_C2; all 17 pinned calls to that overload pass SigVersion::BASE, and the only pinned TAPSCRIPT_C2 EvalScript call uses the seven-argument overload after setting both weight fields. Consensus validation, fee estimation, PSBT and signing are therefore unaffected. The consequence is still concrete for a direct API, test or tool caller: instead of a script error, a non-empty OP_CHECKSIG check in a 0xc2 script aborts at interpreter.cpp L392 in assertion-enabled builds, and under NDEBUG reads an indeterminate m_validation_weight_left at L393 and uninitialized tapleaf state at interpreter.cpp L1679-1680. This is an interface precondition accepted by one entry point and enforced only by callers, which review policy
  records at low even when every caller in the tree respects it today.'
assumptions:
- PIN-EXT-ext-hashstone-rest is bitcoin-hashstone/bitcoin at commit b469e9c9409301429f46a1fbeda005df702e7ca0; cited files were hashed with git hash-object and match the pinned blobs.
- The six-parameter EvalScript overload is part of the shipped public script-interpreter API declared at src/script/interpreter.h L429; it accepts any SigVersion value and its declaration carries no restriction to legacy sigversions.
- EvalChecksigTapscript sets success = !sig.empty() at interpreter.cpp L381 and enters the weight block at L382 before public-key type handling, so any non-empty signature in a 0xc2 script reaches the L392 assertion regardless of pubkey length.
- No pinned test or caller invokes the six-parameter overload with TAPSCRIPT_C2; the only pinned TAPSCRIPT_C2 EvalScript call uses the seven-parameter overload with initialized ScriptExecutionData.
- This is static source analysis plus a call-site scanner; no node binary, unit test suite or C++ compiler was run.
evidence: 'Read PIN-EXT-ext-hashstone-rest (bitcoin-hashstone/bitcoin b469e9c9409301429f46a1fbeda005df702e7ca0) and verified blob IDs with git hash-object: src/script/interpreter.cpp 49112ff94aa1f95e4c4afdda35a0b3d1d7162330 (L365-397 EvalChecksigTapscript assertion and weight decrement; L531-566 EvalScriptImpl entry accepts all four SigVersions; L1347-1362 the 6-param and 7-param EvalScript overloads, with L1360 constructing ScriptExecutionData execdata and L1361 forwarding; L1676-1683 SignatureHashSchnorr asserts m_tapleaf_hash_init; L2018-2028 RunWitnessScript; L2030-2068 ExecuteWitnessScript; L2131-2148 ExecuteTapleaf sets m_validation_weight_left and m_validation_weight_left_init=true for 0xc0/0xc2; L2219/L2249 set m_tapleaf_hash_init; L2264-2355 VerifyScript calls EvalScript only with SigVersion::BASE before witness dispatch), src/script/interpreter.h f4d6ea0391e301f09bc3eb04680e8da3b3a525ab (L224-250 ScriptExecutionData, m_validation_weight_left_init=false at L244 and uninitialized
  int64_t m_validation_weight_left at L246; L428-430 overload declarations), src/script/sign.cpp 2eadb594a55c05ed5bae20d6632366d81e0d7e55 (L821-855 ProduceSignature VerifyScript at L822; Stacks EvalScript BASE at L854; L945-960 DummySignatureChecker), src/psbt.cpp 222fe2cee5f843b91126c16349eff29067a97275 (L552-584 PSBTInputSignedAndVerified uses VerifyScript), src/wallet/feebumper.cpp 3e6a4cfe3a2131da222e17d7a609ae17ec261384 (L218-239 fee-bumper external-input estimate uses VerifyScript), src/policy/policy.cpp 01237ac2bc6fff7d49be3bd63947d9928ef50ec7 (L246, L296, L389 EvalScript BASE), src/bench/verify_script.cpp 8afa79841bbbee59b591ac992f548c1df090f091 (L124-131 EvalScript BASE), src/test/large_stack_item_tests.cpp 4f3797fbca5c7a3d8903924486b6bd93447bdbe3 (L70-80 Reference sets both fields and calls 7-arg EvalScript with TAPSCRIPT_C2), src/test/script_tests.cpp c5e716eabb322c20ac170a89c7de72d31771cde7 (L999-1036 EvalScript BASE), src/test/transaction_tests.cpp dd08046e9a5e0212a4dc76c27bac6e1548936b60
  (L479 EvalScript BASE). Wrote and ran scan_eval_calls.py over the 96 files listed under PIN-EXT-ext-hashstone-rest in sources.txt (output scan_eval_calls.txt): 19 real EvalScript call sites. All 17 calls to the six-parameter overload pass SigVersion::BASE (bench L129; policy L246, L296, L389; interpreter L2281, L2286, L2332; sign L854; script_tests L999, L1003, L1008, L1013, L1022, L1024, L1026, L1036; transaction_tests L479). The two calls to the seven-parameter overload are interpreter.cpp L1361 (forwarding execdata) and large_stack_item_tests.cpp L77 (TAPSCRIPT_C2 with both weight fields initialized at L74-75). No other file calls EvalScript with TAPSCRIPT_C2; separate searches of the pinned tree show m_validation_weight_left_init appears only at interpreter.cpp L392, L2146, interpreter.h L244 and large_stack_item_tests.cpp L75.'
finder_confidence: 0.95
prior_art: 'GRV-126947 (same target family) identified that only src/test/large_stack_item_tests.cpp L77 makes a direct TAPSCRIPT_C2 EvalScript call and that the 6-param overloads call EvalScriptImpl without ExecuteWitnessScript pre-checks, but recorded a null result because no production caller does so and the test supplies the budget and checks item sizes; it did not treat the overloads'' lack of a tapscript guard or execdata requirement as a defect. This check reports the public 6-param overload itself as the low interface defect under the rule that caller-enforced preconditions are reportable, and shows the consequence on its own accepted input (assert abort at L392 or indeterminate read under NDEBUG). GRV-122800 found every shown TAPSCRIPT_C2 EvalChecksig path runs after ExecuteTapleaf initialization and left open whether an alternate entry point bypasses it; the 6-param overload is that entry point. GRV-120298 verified ExecuteTapleaf and the test Reference initialize the weight fields
  at this pin; GRV-120319 verified empty signatures skip the assertion and that ExecuteTapleaf sets the flag; neither examined the 6-param overload''s contract. GRV-095653 and GRV-094761 recorded the equivalent R4 net-node 6-arg EvalScript default-constructed ScriptExecutionData hitting the tapscript weight assert and treated it as the existing API contract; this check reports the same missing guard in hashstone at this baseline as a low finding and names those null judgements in prior. GRV-117568 notes the standalone EvalScript overload creates its own execdata in the context of P2MR sighash locality; GRV-125511 notes Reference uses the 7-param EvalScript path with initialized budget; neither reports the C2-uninitialized overload. Required prior records: GRV-128848 answers that missing-data checkers cannot fire for 0xc2 and does not address EvalScript''s overload contract; GRV-199298 maps net-node validation-weight initialization, not hashstone''s no-execdata overload; FND-186555 examines
  psbtbumpfee SignatureWeightChecker/Weights 0xc2 accounting, not uninitialized execdata; FND-188649 examines DummySignatureChecker''s missing P-521/SHRINCS overrides, not weight initialization; FND-192970 examines libbitcoinkernel flag bits, not EvalScript callers; FND-302699 and FND-302747 examine missing exact-weight and annex tests, not the 6-param overload; FND-307678 examines decodescript address wrapping, not EvalScript; GRV-198286 and GRV-199560 concern relay/datacarrier and BIP152 behaviour; GRV-202247 concerns assumevalid witness-byte costs. No prior finding reports the six-parameter EvalScript overload as accepting TAPSCRIPT_C2 without initialized ScriptExecutionData.'
pins:
- pin: PIN-EXT-ext-hashstone-rest
  path: src/script/interpreter.cpp
  blob: 49112ff94aa1f95e4c4afdda35a0b3d1d7162330
  lines: 365-397
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/script/interpreter.cpp#L365-L397
- pin: PIN-EXT-ext-hashstone-rest
  path: src/script/interpreter.cpp
  blob: 49112ff94aa1f95e4c4afdda35a0b3d1d7162330
  lines: 1347-1362
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/script/interpreter.cpp#L1347-L1362
- pin: PIN-EXT-ext-hashstone-rest
  path: src/script/interpreter.cpp
  blob: 49112ff94aa1f95e4c4afdda35a0b3d1d7162330
  lines: 2131-2148
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/script/interpreter.cpp#L2131-L2148
- pin: PIN-EXT-ext-hashstone-rest
  path: src/script/interpreter.cpp
  blob: 49112ff94aa1f95e4c4afdda35a0b3d1d7162330
  lines: 2264-2355
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/script/interpreter.cpp#L2264-L2355
- pin: PIN-EXT-ext-hashstone-rest
  path: src/script/interpreter.cpp
  blob: 49112ff94aa1f95e4c4afdda35a0b3d1d7162330
  lines: 1676-1683
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/script/interpreter.cpp#L1676-L1683
- pin: PIN-EXT-ext-hashstone-rest
  path: src/script/interpreter.h
  blob: f4d6ea0391e301f09bc3eb04680e8da3b3a525ab
  lines: 224-250
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/script/interpreter.h#L224-L250
- pin: PIN-EXT-ext-hashstone-rest
  path: src/script/interpreter.h
  blob: f4d6ea0391e301f09bc3eb04680e8da3b3a525ab
  lines: 428-430
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/script/interpreter.h#L428-L430
- pin: PIN-EXT-ext-hashstone-rest
  path: src/test/large_stack_item_tests.cpp
  blob: 4f3797fbca5c7a3d8903924486b6bd93447bdbe3
  lines: 70-80
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/test/large_stack_item_tests.cpp#L70-L80
- pin: PIN-EXT-ext-hashstone-rest
  path: src/script/sign.cpp
  blob: 2eadb594a55c05ed5bae20d6632366d81e0d7e55
  lines: 821-855
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/script/sign.cpp#L821-L855
- pin: PIN-EXT-ext-hashstone-rest
  path: src/psbt.cpp
  blob: 222fe2cee5f843b91126c16349eff29067a97275
  lines: 552-584
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/psbt.cpp#L552-L584
- pin: PIN-EXT-ext-hashstone-rest
  path: src/wallet/feebumper.cpp
  blob: 3e6a4cfe3a2131da222e17d7a609ae17ec261384
  lines: 218-239
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/wallet/feebumper.cpp#L218-L239
- pin: PIN-EXT-ext-hashstone-rest
  path: src/policy/policy.cpp
  blob: 01237ac2bc6fff7d49be3bd63947d9928ef50ec7
  lines: 242-249
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/policy/policy.cpp#L242-L249
- pin: PIN-EXT-ext-hashstone-rest
  path: src/bench/verify_script.cpp
  blob: 8afa79841bbbee59b591ac992f548c1df090f091
  lines: 124-131
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/bench/verify_script.cpp#L124-L131
links:
- type: about
  target: COD-hashstone-postmerge-core-callers
- type: cites
  target: GRV-126947
- type: cites
  target: GRV-122800
- type: cites
  target: GRV-120298
- type: cites
  target: GRV-120319
- type: cites
  target: GRV-095653
- type: cites
  target: GRV-094761
- type: cites
  target: GRV-128848
- type: cites
  target: GRV-199298
- type: cites
  target: FND-186555
- type: cites
  target: FND-188649
- type: cites
  target: FND-192970
- type: cites
  target: FND-302699
- type: cites
  target: FND-302747
- type: cites
  target: FND-307678
- type: cites
  target: GRV-117568
- type: cites
  target: GRV-125511
- type: cites
  target: GRV-120070
- type: cites
  target: GRV-125516
- type: cites
  target: GRV-125570
- type: cites
  target: GRV-195598
- type: cites
  target: GRV-195704
- type: cites
  target: GRV-134219
- type: cites
  target: GRV-198286
- type: cites
  target: GRV-199560
- type: cites
  target: GRV-202247
---

# Six-argument EvalScript accepts 0xc2 with uninitialized validation weight

## What the text says

In src/script/interpreter.cpp lines 368-397, the tapscript signature checker asserts that execdata.m_validation_weight_left_init is true before subtracting a non-empty signature's weight. Lines 2133-2147 set that flag before execution, and lines 1353-1362 provide one EvalScript overload taking ScriptExecutionData and another that constructs a default ScriptExecutionData and accepts any SigVersion.

## The issue

This is about the Bitcoin script interpreter, not SHRINCS itself. The overload without ScriptExecutionData at lines 1358-1362 accepts SigVersion::TAPSCRIPT_C2. A 0xc2 leaf with a non-empty OP_CHECKSIG check reaches the assertion at line 392 with the initialization flag false and aborts; with assertions disabled, the decrement at line 393 reads an indeterminate int64_t and signature hashing reads uninitialized tapleaf state. Every caller in the tree passes BASE, and the one 0xc2 test uses the overload with ScriptExecutionData and initializes both fields (src/test/large_stack_item_tests.cpp lines 70-78).

## Does it matter

Direct users of the public EvalScript overload, such as tests, tools, or future call paths, who pass TAPSCRIPT_C2 get a process abort in assertion-enabled builds and indeterminate behaviour otherwise instead of a script error. Current node, wallet, PSBT, signing and benchmark callers pass BASE or go through VerifyScript, so consensus and fee estimation do not reach this path today.

## What would fix it

Reject tapscript sigversions in the overload without ScriptExecutionData by returning a script error, or make that overload require BASE or WITNESS_V0; callers needing tapscript execution must use the overload that takes initialized ScriptExecutionData.

## Words I introduce

None.

# LSE-372414 / TASK-154186 — Validation weight initialization check in 0xc2

**Outcome:** finding, low severity (`impl-bug`).
**Baseline pin:** `PIN-EXT-ext-hashstone-rest` = bitcoin-hashstone/bitcoin `b469e9c9409301429f46a1fbeda005df702e7ca0`.

## Short answer

No pinned caller invokes `EvalScript` for `SigVersion::TAPSCRIPT_C2` without initializing the validation-weight state: all 17 calls to the six-parameter `EvalScript` overload pass `SigVersion::BASE`, and the sole `TAPSCRIPT_C2` call is the test helper `Reference` in `src/test/large_stack_item_tests.cpp` L70-80, which uses the seven-parameter overload and sets both `m_validation_weight_left` and `m_validation_weight_left_init` before calling.

However, the public six-parameter `EvalScript` overload itself accepts `SigVersion::TAPSCRIPT_C2` while having no `ScriptExecutionData` parameter. It default-constructs `ScriptExecutionData` (where `m_validation_weight_left_init = false`) and delegates to the seven-parameter overload. A direct caller passing a 0xc2 script with a non-empty `OP_CHECKSIG`/`OP_CHECKSIGVERIFY`/`OP_CHECKSIGADD` therefore reaches `assert(execdata.m_validation_weight_left_init)` at `src/script/interpreter.cpp` L392 and aborts; in builds with assertions disabled it decrements the uninitialized `int64_t m_validation_weight_left` at L393 and later hits/reads uninitialized tapleaf state at L1679-1680. This is an interface precondition enforced only by callers, which the review policy records as a low-severity defect even when every in-tree caller respects it today.

## Defect trace

1. `src/script/interpreter.h` L224-250: `ScriptExecutionData` has `bool m_validation_weight_left_init = false;` (L244) and an uninitialized `int64_t m_validation_weight_left;` (L246).
2. `src/script/interpreter.h` L428-430 declares both overloads:
   - seven parameters with `ScriptExecutionData& execdata`;
   - six parameters without `execdata`, with no documented tapscript restriction.
3. `src/script/interpreter.cpp` L1353-1356 forwards the explicit-`execdata` overload to `EvalScriptImpl`.
4. `src/script/interpreter.cpp` L1358-1362: the no-`execdata` overload executes `ScriptExecutionData execdata;` (L1360) and calls the seven-parameter overload with the caller's `sigversion` (L1361). No check rejects `IsTapscript(sigversion)`.
5. `src/script/interpreter.cpp` L531-566: `EvalScriptImpl` accepts BASE, WITNESS_V0 and both tapscript sigversions (`assert` at L545; `set_error` at L554; sets only `m_codeseparator_pos_init` at L561-562).
6. `src/script/interpreter.cpp` L368-397: for `TAPSCRIPT`/`TAPSCRIPT_C2`, `EvalChecksigTapscript` sets `success = !sig.empty()` (L381), then for any non-empty signature enters the weight block (L382-397), selects a weight (L385-391), executes `assert(execdata.m_validation_weight_left_init)` at L392, decrements `execdata.m_validation_weight_left` at L393, and fails if negative at L394-396. This happens before public-key type handling at L398-421, so any non-empty signature in an executed `OP_CHECKSIG*` reaches L392.
7. `src/script/interpreter.cpp` L1676-1683: `SignatureHashSchnorr` asserts `execdata.m_tapleaf_hash_init` at L1679 when `IsTapscript(sigversion)`; with assertions disabled, the default-constructed execdata supplies an uninitialized tapleaf hash there as well.
8. `src/script/interpreter.cpp` L2133-2147: the legitimate leaf dispatcher `ExecuteTapleaf` sets `m_validation_weight_left = GetSerializeSize(witness) + VALIDATION_WEIGHT_OFFSET` and `m_validation_weight_left_init = true` (L2145-2146) before `ExecuteWitnessScript`; `VerifyWitnessProgram` also sets `m_tapleaf_hash_init = true` at L2219 (Taproot) and L2249 (P2MR). `VerifyScript` uses the six-parameter overload only with `SigVersion::BASE` at L2281, L2286, L2332.

## Why in-tree callers are unaffected today

`scan_eval_calls.py` (kept in this work folder; output `scan_eval_calls.txt`) scans the 96 files listed under `PIN-EXT-ext-hashstone-rest` in `sources.txt` and finds 19 real `EvalScript` calls:

- **17 calls to the six-parameter overload**, all with `SigVersion::BASE`:
  - `src/bench/verify_script.cpp` L129
  - `src/policy/policy.cpp` L246, L296, L389
  - `src/script/interpreter.cpp` L2281, L2286, L2332
  - `src/script/sign.cpp` L854
  - `src/test/script_tests.cpp` L999, L1003, L1008, L1013, L1022, L1024, L1026, L1036
  - `src/test/transaction_tests.cpp` L479
- **2 calls to the seven-parameter overload**:
  - `src/script/interpreter.cpp` L1361 (internal forwarding from the six-parameter overload)
  - `src/test/large_stack_item_tests.cpp` L77 (`Reference`, with `SigVersion::TAPSCRIPT_C2`; both weight fields are set at L74-75).

Paths named in the lead:

- **Dummy script verification:** `DummySignatureChecker` is defined in `src/script/sign.cpp` L945-960 (missing P-521/SHRINCS overrides is FND-188649). Signing/verification paths go through `VerifyScript` (for example `src/script/sign.cpp` L822) or `EvalScript` with BASE (`Stacks` at L854). `VerifyScript` initializes weight in `ExecuteTapleaf` before dispatch.
- **Fee-bumping estimators:** `src/wallet/feebumper.cpp` L218-239 builds `SignatureWeightChecker` and calls `VerifyScript` (L235), not `EvalScript`. Its `SignatureWeightChecker`/`SignatureWeights` 0xc2 accounting gap is FND-186555, not an initialization gap.
- **PSBT verification:** `src/psbt.cpp` L552-584 calls `VerifyScript` with `STANDARD_SCRIPT_VERIFY_FLAGS` and `MutableTransactionSignatureChecker`; initialization occurs in `ExecuteTapleaf`.
- **Existing tests:** `script_tests.cpp` and `transaction_tests.cpp` call the six-parameter overload only with BASE; `large_stack_item_tests.cpp` uses the seven-parameter overload for 0xc2 and initializes both weight fields. No test calls the six-parameter overload with `TAPSCRIPT_C2`, so the defect is uncaught by existing tests.

## Why this is a finding and not a null result / already-reported

- **GRV-126947** examined direct `EvalScript` calls with `TAPSCRIPT_C2` and found only `large_stack_item_tests.cpp` L77; it noted the direct overloads lack `ExecuteWitnessScript` pre-checks and that the test supplies the budget, but concluded a clean null result because no production caller exists. It did not report the six-parameter overload's acceptance of `TAPSCRIPT_C2` without `ScriptExecutionData` as an interface defect.
- **GRV-122800** asked whether any caller can invoke `EvalChecksigTapscript` for `TAPSCRIPT_C2` with the flag false, verified the `ExecuteTapleaf` sequence, and left alternate/direct entry points open. The six-parameter overload is the alternate entry point.
- **GRV-120298** verified `ExecuteTapleaf` and the test `Reference` initialize the fields at this pin; it did not examine the six-parameter overload.
- **GRV-120319** covered empty signatures skipping the assertion and confirmed `ExecuteTapleaf` initialization; it did not examine the overload contract.
- **GRV-095653** and **GRV-094761** recorded the analogous R4 net-node six-argument `EvalScript` default-constructed `ScriptExecutionData` hitting the tapscript weight assert and treated it as the existing API contract. This check reports the same missing guard at hashstone `b469e9c9` as a low finding under the review instruction that caller-enforced interface preconditions are reportable.
- **GRV-117568** notes the standalone `EvalScript` overload creates its own `execdata` only in the context of P2MR sighash state locality; **GRV-125511** notes `Reference` uses the seven-parameter path with an initialized budget. Neither reports the C2-uninitialized six-parameter overload.

Required prior records on the target (all checked; none reports this defect):

- **GRV-128848** answers the missing-data checker route for 0xc2; it does not address `EvalScript`'s overload contract.
- **GRV-199298** maps net-node validation-weight initialization; it does not address hashstone's no-`execdata` overload.
- **FND-186555** reports psbtbumpfee `SignatureWeightChecker`/`SignatureWeights` 0xc2 budget headroom; different defect in the fee-bumper area.
- **FND-188649** reports `DummySignatureChecker` missing P-521/SHRINCS overrides; different defect.
- **FND-192970** reports libbitcoinkernel flag bits omitting P2MR/TAPSCRIPT_C2; different API and defect.
- **FND-302699** and **FND-302747** report missing exact-weight and annex test coverage; test-coverage gaps, not `EvalScript` initialization.
- **FND-307678** reports `decodescript` unspendable address wrapping; unrelated.
- **GRV-198286** and **GRV-199560** concern datacarrier relay policy and BIP152 relay; unrelated.
- **GRV-202247** concerns assumevalid witness-byte costs; unrelated.

## Pins verified (blobs via `git hash-object`)

| File | Blob | Lines used |
|---|---|---|
| `src/script/interpreter.cpp` | `49112ff94aa1f95e4c4afdda35a0b3d1d7162330` | 365-397, 531-566, 1347-1362, 1676-1683, 2018-2068, 2131-2148, 2264-2355 |
| `src/script/interpreter.h` | `f4d6ea0391e301f09bc3eb04680e8da3b3a525ab` | 224-250, 428-430 |
| `src/script/sign.cpp` | `2eadb594a55c05ed5bae20d6632366d81e0d7e55` | 821-855, 945-960 |
| `src/psbt.cpp` | `222fe2cee5f843b91126c16349eff29067a97275` | 552-584 |
| `src/wallet/feebumper.cpp` | `3e6a4cfe3a2131da222e17d7a609ae17ec261384` | 218-239 |
| `src/policy/policy.cpp` | `01237ac2bc6fff7d49be3bd63947d9928ef50ec7` | 242-249, 290-299, 383-392 |
| `src/bench/verify_script.cpp` | `8afa79841bbbee59b591ac992f548c1df090f091` | 124-131 |
| `src/test/large_stack_item_tests.cpp` | `4f3797fbca5c7a3d8903924486b6bd93447bdbe3` | 70-80 |
| `src/test/script_tests.cpp` | `c5e716eabb322c20ac170a89c7de72d31771cde7` | 999-1036 |
| `src/test/transaction_tests.cpp` | `dd08046e9a5e0212a4dc76c27bac6e1548936b60` | 479 |

## Reusable verification

`scan_eval_calls.py` enumerates every `EvalScript(` occurrence in the files listed for `PIN-EXT-ext-hashstone-rest` under `sources.txt` and counts argument count up to the matching `)`. Output: 19 real calls (17 six-parameter overloads all with `SigVersion::BASE`; 2 seven-parameter calls: `interpreter.cpp` L1361 forwarding and `large_stack_item_tests.cpp` L77 with initialized `execdata`). A search for `m_validation_weight_left_init` in the same pinned tree finds it only at `interpreter.cpp` L392 and L2146, `interpreter.h` L244, and `large_stack_item_tests.cpp` L75.

No binary or test suite was built or run. `follow_ups` is empty (terminal task). `refused` is null.


## Script scan_eval_calls.py

```python
#!/usr/bin/env python3
"""List every EvalScript call in the 96 files listed under PIN-EXT-ext-hashstone-rest in sources.txt."""
import os, re, sys
srcfile='sources.txt'
root='pins/bitcoin-hashstone--bitcoin-b469e9c9409301429f46a1fbeda005df702e7ca0'
files=[]; inb=False
for l in open(srcfile):
    l=l.rstrip('\n')
    if l.startswith('PIN-EXT-ext-hashstone-rest ='): inb=True; continue
    if inb and l.startswith('PIN-'): break
    if inb:
        m=re.match(r'    (\S+)\s',l)
        if m: files.append(m.group(1))
pat=re.compile(r'\bEvalScript\s*\(')
for rel in files:
    if not rel.endswith(('.cpp','.h','.cc')): continue
    p=os.path.join(root,rel)
    if not os.path.exists(p): continue
    txt=open(p,errors='replace').read()
    for m in pat.finditer(txt):
        ls=txt.rfind('\n',0,m.start())+1
        le=txt.find('\n',m.end())
        line=txt[ls:le if le!=-1 else len(txt)]
        if re.match(r'\s*(static\s+)?bool\s+EvalScript\s*\(', line): continue
        i=m.end(); depth=1; commas=0; in_str=None; esc=False
        while i<len(txt) and depth:
            c=txt[i]
            if in_str:
                if esc: esc=False
                elif c=='\\': esc=True
                elif c==in_str: in_str=None
            else:
                if c in '\"\'': in_str=c
                elif c=='(': depth+=1
                elif c==')': depth-=1
                elif c==',' and depth==1: commas+=1
            i+=1
        lineno=txt.count('\n',0,m.start())+1
        snippet=' '.join(txt[ls:min(le, ls+260)].split())
        print(f'{rel}:{lineno}: args={commas+1}: {snippet}')
```
