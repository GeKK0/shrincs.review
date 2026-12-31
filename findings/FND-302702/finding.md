---
id: FND-302702
type: finding
title: Non-empty keys of 1 to 31 bytes lack a 0xc2 unknown-key test and can be misclassified
summary: The interpreter treats key sizes 1, 31, 520, 521 and 6000 as unknown in a 0xc2 leaf, charging 50, skipping verification and returning the discourage error. No deterministic key-size test covers 1-31; changing ==32 to <=32 passes all existing key-size tests and misclassifies them as secp256k1.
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
task: TASK-153238
lease: LSE-348164
finding_type: vector-gap
claim: 'At PIN-EXT-ext-hashstone-rest-r2 (bitcoin-hashstone/bitcoin 50004e9dcfe7e6350e0bea4981dc7e67b986c1a2), tapscript_c2_tests.cpp L158-169 tests unknown key sizes 33, 47, 49, 65 and 67 but no non-zero key size below 32, so a verifier that changes interpreter.cpp L400 from pubkey.size() == 32 to pubkey.size() <= 32 passes every existing key-size test while classifying key sizes 1 through 31 as secp256k1: it calls the Schnorr checker on a non-empty signature and skips the DISCOURAGE_UPGRADABLE_PUBKEYTYPE test at L418-419. The pinned interpreter is otherwise correct and answers the lead''s boundary question yes for a non-empty signature with budget at least 50: sizes 1, 31, 520, 521 and 6000 all charge 50, call no checker, and return the discouragement error when that flag is set.'
targets:
- COD-hashstone-pr7-tapscript-c2
- SPC-hashstone-tapscript-c2
claimed_severity: informational
assumptions:
- Pinned files read only; blobs recomputed with git hash-object. No node, C++ unit test, functional test or fuzz target was compiled or run.
- The lead's property is evaluated for a non-empty signature in a leaf of version 0xc2 with validation-weight budget at least 50; with an empty signature nothing is debited (bip-tapscript-c2.md L193-194), and with budget below 50 the weight error at interpreter.cpp L394-396 precedes key dispatch.
- A key element larger than 6,000 bytes fails at interpreter.cpp L2058-2059 before the check; 6,000 itself is admitted because MaxScriptElementSize returns 6000 for TAPSCRIPT_C2 (interpreter.h L222, script.h L88).
- The wrong-version claim is limited to the measured bound pubkey.size() <= 32; it is checked against the key-size table and the other pinned tests read, including the shared-vs-vector tests that run the same dispatch.
evidence: 'Spec (PIN-EXT-ext-hashstone-bips): bip-tapscript-c2.md (blob 5d3b3e8692ffc73f5a11abcc75c45c9cb4a6cd59, L154-159) defines key types 32 (secp256k1/BIP340), 48 (SHRINCS) and 66 (P-521), marks ''any other size but 0'' unknown with cost 50, and L169-170 calls the 67- and 133-byte SEC1 encodings unknown; L192-202 fails an empty pk, returns unsatisfied with nothing charged for an empty sig, debits 50 for any other size (L195-201), and returns satisfied for an unknown type (L202); L114-115 fails an initial stack element larger than 6,000 bytes. Code (PIN-EXT-ext-hashstone-rest-r2): interpreter.cpp (blob 49112ff94aa1f95e4c4afdda35a0b3d1d7162330, L378-391) sets shrincs_key only for sigversion TAPSCRIPT_C2 and size 48, p521_key only for TAPSCRIPT_C2 and size 66, initial weight 50, and overrides it to 160/750/201 only for those keys; L398-421 dispatches on exact equality to 0 (empty-key error), 32 (Schnorr), shrincs_key, p521_key, and else the unknown branch which calls no checker and only
  tests SCRIPT_VERIFY_DISCOURAGE_UPGRADABLE_PUBKEYTYPE at L418-419. There is no size arithmetic on pubkey.size(). Limits (PIN-EXT-ext-hashstone-rest-r2): interpreter.h (blob f4d6ea0391e301f09bc3eb04680e8da3b3a525ab, L218-222) returns MAX_TAPSCRIPT_C2_ELEMENT_SIZE for TAPSCRIPT_C2; script.h (blob 9d407e51e512387b7d75fb900999019b4e401f04, L66-88) defines VALIDATION_WEIGHT_PER_SIGOP_PASSED{50}, MAX_SCRIPT_ELEMENT_SIZE=520 and MAX_TAPSCRIPT_C2_ELEMENT_SIZE{6000}; interpreter.cpp (blob 49112ff94aa1f95e4c4afdda35a0b3d1d7162330, L574-575 and L2056-2060) rejects push and initial-stack elements above that limit. Thus 520, 521 and 6000 are admissible unknown keys and 6001 fails with SCRIPT_ERR_PUSH_SIZE before CHECKSIG. For a non-empty signature and budget >=50, sizes 1, 31, 520, 521 and 6000 all debit 50, call no checker, and return SCRIPT_ERR_DISCOURAGE_UPGRADABLE_PUBKEYTYPE with the flag set; with an empty signature nothing is debited (BIP L193-194), and with budget <50 the weight error at interpreter.cpp
  L394-396 precedes the key dispatch. Existing tests (PIN-EXT-ext-hashstone-rest-r2): tapscript_c2_tests.cpp (blob cfe4a2c601b52ca18c6ae2581d904280ae073952, L148-211) has C2_CASES key sizes 32, 48 (sig[0] 0x01, 0xfd, 0xff), 66, 33, 47, 49, 65, 67 (L158-169) and an empty key of size 0 (L206-210); for unknown keys it asserts the 50 charge, zero calls to the three counters (L183-188), and the discourage error with the flag set (L189-191). test/functional/feature_tapscript_c2.py (blob 7663202485a39eaaca42a053ce382aa869c32def, L243-244) builds unknown keys of 49 and 33 bytes and L265-323, L383-389, L417-423 use only those, empty keys, and 32/48/66-byte keys; L302-303, L455-456 exercise the 6000 push limit but not as a key; src/test/data/pq_script_assets.json (blob bbd10b27dfb115ee1d99ebb7a78e48ca36281e44) has unknown rows at 49 bytes. The pinned BIP test-vectors.json (blob 0a57e3e2c891f327d31691cf13b0a9de43875a3f, 200 rows) has unknown keys at 49, 67 and 133 bytes (zero-based rows 26-29, 147-149,
  198) and no key of 1-31, 520, 521 or 6000 bytes. Shared-path and fuzz tests (PIN-EXT-ext-hashstone-rest-r2): src/test/fuzz/tapscript_c2.cpp (blob cd599c31f5457fdf9ceb3d03d3c57dd286a6f003, L126-171) picks stack sizes including 1, 2, 520, 521 and 6000 but Spend and EvalScript run the same EvalChecksigTapscript dispatch under FLAGS without DISCOURAGE_UPGRADABLE_PUBKEYTYPE and assert only agreement between the shared and vector paths; src/test/large_stack_item_tests.cpp (blob 4f3797fbca5c7a3d8903924486b6bd93447bdbe3, L162-206) uses the same comparison with SIZES including 1, 2, 520, 521 and 6000 and no expected classification or discourage flag. Neither asserts an expected classification or a discourage result for a key size, and both sides of each comparison run the same dispatch, so a bound mutation changes the two sides together. Wrong-version check: verify_key_boundaries.py (run as ''cd the work folder && python3 verify_key_boundaries.py'', output saved to evidence/verify_key_boundaries.out)
  reads the pinned interpreter.cpp and tapscript_c2_tests.cpp, asserts the pinned constants, extracts C2_CASES sizes [32, 48, 48, 48, 66, 33, 47, 49, 65, 67], models L378-424, and compares the original with the wrong bound pubkey.size() <= 32. Both agree on size 0 and all C2_CASES sizes (empty-key error, Schnorr check, or discourage/no checker). They differ for all 31 non-empty sizes 1 through 31: original gives charge 50, no checker, DISCOURAGE with the flag set; the wrong bound gives charge 50, the Schnorr checker called, and OK. Sizes 520, 521 and 6000 are absent from C2_CASES and behave as unknown in the original. No pinned code was compiled or run.'
finder_confidence: 0.95
prior_art: 'FND-192321 (required prior citation) finds that no 0xc2 vector or deterministic test gives a 32-byte or unknown-size key a 0xff-led signature, so a charge of 750 keyed on sig[0] alone passes; this check is a different branch and failure: no key-size test uses a non-empty key below 32 bytes, so a wrong <=32 bound at interpreter.cpp L400 passes every existing key-size test and misclassifies sizes 1-31 as secp256k1. GRV-122078 settles the weight-charge-then-discourage order for unknown lengths 33 and 65 in 0xc0 and 0xc2 and explicitly leaves test coverage of that order open; this check shows a wrong bound on the 32-byte arm is not caught by the key-size tests. GRV-124261 computes the minimum witness with a 1-byte key example and shows one unknown-size check cannot exhaust the budget, but does not test or claim key-size coverage; this check shows sizes 1-31 are untested as unknown keys. FND-188391 settles that 33/67/133-byte keys are unknown type in 0xc2; this check goes below 32
  bytes and identifies the missing test that would catch the bound mutation. FND-195500 covers vector lengths for 5,777/5,778-byte SHRINCS signatures, not key-size dispatch.'
pins:
- pin: PIN-EXT-ext-hashstone-bips
  path: bip-tapscript-c2.md
  blob: 5d3b3e8692ffc73f5a11abcc75c45c9cb4a6cd59
  lines: 114-115
  permalink: https://github.com/bitcoin-hashstone/bips/blob/621d3bb8e3ccf8643a1313177a997361cb538d52/bip-tapscript-c2.md#L114-L115
- pin: PIN-EXT-ext-hashstone-bips
  path: bip-tapscript-c2.md
  blob: 5d3b3e8692ffc73f5a11abcc75c45c9cb4a6cd59
  lines: 152-170
  permalink: https://github.com/bitcoin-hashstone/bips/blob/621d3bb8e3ccf8643a1313177a997361cb538d52/bip-tapscript-c2.md#L152-L170
- pin: PIN-EXT-ext-hashstone-bips
  path: bip-tapscript-c2.md
  blob: 5d3b3e8692ffc73f5a11abcc75c45c9cb4a6cd59
  lines: 192-202
  permalink: https://github.com/bitcoin-hashstone/bips/blob/621d3bb8e3ccf8643a1313177a997361cb538d52/bip-tapscript-c2.md#L192-L202
- pin: PIN-EXT-ext-hashstone-bips
  path: bip-tapscript-c2/test-vectors.json
  blob: 0a57e3e2c891f327d31691cf13b0a9de43875a3f
  lines: 1-202
  permalink: https://github.com/bitcoin-hashstone/bips/blob/621d3bb8e3ccf8643a1313177a997361cb538d52/bip-tapscript-c2/test-vectors.json#L1-L202
- pin: PIN-EXT-ext-hashstone-rest-r2
  path: src/script/interpreter.cpp
  blob: 49112ff94aa1f95e4c4afdda35a0b3d1d7162330
  lines: 378-424
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/50004e9dcfe7e6350e0bea4981dc7e67b986c1a2/src/script/interpreter.cpp#L378-L424
- pin: PIN-EXT-ext-hashstone-rest-r2
  path: src/script/interpreter.cpp
  blob: 49112ff94aa1f95e4c4afdda35a0b3d1d7162330
  lines: 574-575
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/50004e9dcfe7e6350e0bea4981dc7e67b986c1a2/src/script/interpreter.cpp#L574-L575
- pin: PIN-EXT-ext-hashstone-rest-r2
  path: src/script/interpreter.cpp
  blob: 49112ff94aa1f95e4c4afdda35a0b3d1d7162330
  lines: 2056-2060
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/50004e9dcfe7e6350e0bea4981dc7e67b986c1a2/src/script/interpreter.cpp#L2056-L2060
- pin: PIN-EXT-ext-hashstone-rest-r2
  path: src/script/interpreter.h
  blob: f4d6ea0391e301f09bc3eb04680e8da3b3a525ab
  lines: 218-222
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/50004e9dcfe7e6350e0bea4981dc7e67b986c1a2/src/script/interpreter.h#L218-L222
- pin: PIN-EXT-ext-hashstone-rest-r2
  path: src/script/script.h
  blob: 9d407e51e512387b7d75fb900999019b4e401f04
  lines: 33-34
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/50004e9dcfe7e6350e0bea4981dc7e67b986c1a2/src/script/script.h#L33-L34
- pin: PIN-EXT-ext-hashstone-rest-r2
  path: src/script/script.h
  blob: 9d407e51e512387b7d75fb900999019b4e401f04
  lines: 66-88
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/50004e9dcfe7e6350e0bea4981dc7e67b986c1a2/src/script/script.h#L66-L88
- pin: PIN-EXT-ext-hashstone-rest-r2
  path: src/test/tapscript_c2_tests.cpp
  blob: cfe4a2c601b52ca18c6ae2581d904280ae073952
  lines: 148-211
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/50004e9dcfe7e6350e0bea4981dc7e67b986c1a2/src/test/tapscript_c2_tests.cpp#L148-L211
- pin: PIN-EXT-ext-hashstone-rest-r2
  path: test/functional/feature_tapscript_c2.py
  blob: 7663202485a39eaaca42a053ce382aa869c32def
  lines: 243-244
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/50004e9dcfe7e6350e0bea4981dc7e67b986c1a2/test/functional/feature_tapscript_c2.py#L243-L244
- pin: PIN-EXT-ext-hashstone-rest-r2
  path: test/functional/feature_tapscript_c2.py
  blob: 7663202485a39eaaca42a053ce382aa869c32def
  lines: 265-323
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/50004e9dcfe7e6350e0bea4981dc7e67b986c1a2/test/functional/feature_tapscript_c2.py#L265-L323
- pin: PIN-EXT-ext-hashstone-rest-r2
  path: test/functional/feature_tapscript_c2.py
  blob: 7663202485a39eaaca42a053ce382aa869c32def
  lines: 383-423
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/50004e9dcfe7e6350e0bea4981dc7e67b986c1a2/test/functional/feature_tapscript_c2.py#L383-L423
- pin: PIN-EXT-ext-hashstone-rest-r2
  path: test/functional/feature_tapscript_c2.py
  blob: 7663202485a39eaaca42a053ce382aa869c32def
  lines: 450-456
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/50004e9dcfe7e6350e0bea4981dc7e67b986c1a2/test/functional/feature_tapscript_c2.py#L450-L456
- pin: PIN-EXT-ext-hashstone-rest-r2
  path: src/test/data/pq_script_assets.json
  blob: bbd10b27dfb115ee1d99ebb7a78e48ca36281e44
  lines: 1-7490
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/50004e9dcfe7e6350e0bea4981dc7e67b986c1a2/src/test/data/pq_script_assets.json#L1-L7490
- pin: PIN-EXT-ext-hashstone-rest-r2
  path: src/test/fuzz/tapscript_c2.cpp
  blob: cd599c31f5457fdf9ceb3d03d3c57dd286a6f003
  lines: 126-171
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/50004e9dcfe7e6350e0bea4981dc7e67b986c1a2/src/test/fuzz/tapscript_c2.cpp#L126-L171
- pin: PIN-EXT-ext-hashstone-rest-r2
  path: src/test/large_stack_item_tests.cpp
  blob: 4f3797fbca5c7a3d8903924486b6bd93447bdbe3
  lines: 162-206
  permalink: https://github.com/bitcoin-hashstone/bitcoin/blob/50004e9dcfe7e6350e0bea4981dc7e67b986c1a2/src/test/large_stack_item_tests.cpp#L162-L206
links:
- type: about
  target: COD-hashstone-pr7-tapscript-c2
- type: cites
  target: FND-192321
- type: cites
  target: GRV-122078
- type: cites
  target: GRV-124261
- type: cites
  target: FND-188391
- type: cites
  target: FND-195500
---

# Non-empty keys of 1 to 31 bytes lack a 0xc2 unknown-key test and can be misclassified

## What the text says

The BIP text, lines 154-159 and 195-202, defines 32-, 48-, and 66-byte keys as key types and calls every other non-zero size unknown, charged 50 and satisfied without a signature check. The unit test, lines 148-211, checks unknown sizes 33, 47, 49, 65, and 67 for the 50 charge, no checker call, and the discouragement error.

## The issue

This concerns the Bitcoin Core tests, not the scheme itself. No deterministic test uses a non-empty key of 1 to 31 bytes in leaf version 0xc2. Changing the exact 32-byte arm at the interpreter line 400 to a bound of 32 bytes or less passes every existing key-size test: size 0 still hits the empty-key error at line 398, size 32 still checks Schnorr, and larger unknown sizes are unchanged. Sizes 1 to 31 would instead be treated as secp256k1, calling the Schnorr checker and skipping the discouragement check at lines 418-419.

## Does it matter

Only implementation conformance is affected; the specification requires every other non-zero size to be charged 50 and treated as unknown. With the wrong bound, sizes 1 to 31 would be signature-checked and evade the discourage error. The pinned interpreter itself is correct.

## What would fix it

Add cases for non-empty key sizes 1, 16, and 31, checking the 50-unit charge, zero checker calls, and the discouragement error with the flag set, as the existing unknown-size cases do.

## Words I introduce

None.

# LSE-348164 — working notes

## Outcome

Finding (vector-gap, informational): a key-size test gap below 32 bytes in leaf version 0xc2. The pinned interpreter itself answers the lead's question **yes**. For a non-empty signature in a 0xc2 leaf with validation-weight budget at least 50, key sizes 1, 31, 520, 521 and 6000 all debit 50, call no signature checker, and return `SCRIPT_ERR_DISCOURAGE_UPGRADABLE_PUBKEYTYPE` when that flag is set. The defect is that no pinned key-size test uses a non-empty key below 32 bytes, so a wrong `<= 32` bound in the secp256k1 arm passes every existing key-size test while misclassifying sizes 1–31 as secp256k1.

## Pins and blob hashes

All blob hashes below were recomputed with `git hash-object` at the pinned commits:

- `PIN-EXT-ext-hashstone-rest-r2` = bitcoin-hashstone/bitcoin at `50004e9dcfe7e6350e0bea4981dc7e67b986c1a2`
  - `bip-tapscript-c2.md` (in the bips pin) — `5d3b3e8692ffc73f5a11abcc75c45c9cb4a6cd59`
  - `bip-tapscript-c2/test-vectors.json` — `0a57e3e2c891f327d31691cf13b0a9de43875a3f`
  - `src/script/interpreter.cpp` — `49112ff94aa1f95e4c4afdda35a0b3d1d7162330`
  - `src/script/interpreter.h` — `f4d6ea0391e301f09bc3eb04680e8da3b3a525ab`
  - `src/script/script.h` — `9d407e51e512387b7d75fb900999019b4e401f04`
  - `src/crypto/shrincs.h` — `8030d288631d7d78cd5c36cb326be894310b757e`
  - `src/script/p521.h` — `47290010b5df9298fe87dff55c93e8f3c67519e9`
  - `src/test/tapscript_c2_tests.cpp` — `cfe4a2c601b52ca18c6ae2581d904280ae073952`
  - `src/test/fuzz/tapscript_c2.cpp` — `cd599c31f5457fdf9ceb3d03d3c57dd286a6f003`
  - `src/test/large_stack_item_tests.cpp` — `4f3797fbca5c7a3d8903924486b6bd93447bdbe3`
  - `test/functional/feature_tapscript_c2.py` — `7663202485a39eaaca42a053ce382aa869c32def`
  - `src/test/data/pq_script_assets.json` — `bbd10b27dfb115ee1d99ebb7a78e48ca36281e44`
- `PIN-EXT-ext-hashstone-bips` = bitcoin-hashstone/bips at `621d3bb8e3ccf8643a1313177a997361cb538d52`

## Requirement and code trace

`bip-tapscript-c2.md`:

- L152–159: table of key types by length: 32 bytes secp256k1 (BIP340), 48 bytes SHRINCS, 66 bytes P-521, "any other size but 0 | unknown | none | any | 50".
- L169–170: the 67-byte and 133-byte SEC1 P-521 encodings are of unknown type.
- L192–202 (signature check): step 1 fails an empty pk; step 2 returns unsatisfied for an empty sig with nothing charged; step 3 debits 50 for any other key size (L195–201); step 4 returns satisfied if pk is of unknown type (L202).
- L114–115: an initial stack element larger than 6,000 bytes fails.

`src/script/interpreter.cpp`:

- L379–380: `shrincs_key` requires `sigversion == TAPSCRIPT_C2` and `pubkey.size() == 48`; `p521_key` requires `TAPSCRIPT_C2` and size 66.
- L381–397: `success = !sig.empty()`. Only when `success` is true is `weight` computed (starts at 50; 160/750 for 48-byte SHRINCS in 0xc2, 201 for 66-byte P-521 in 0xc2), then `m_validation_weight_left -= weight`; a negative result returns `SCRIPT_ERR_TAPSCRIPT_VALIDATION_WEIGHT`.
- L398–421: dispatch is by exact equality:
  - L398: size 0 → `SCRIPT_ERR_TAPSCRIPT_EMPTY_PUBKEY`;
  - L400: size 32 → `CheckSchnorrSignature` if `success`;
  - L404: `shrincs_key` → `CheckShrincsSignature` if `success`;
  - L408: `p521_key` → `CheckP521Signature` if `success`;
  - L412–421: final `else`: no checker call, only tests `SCRIPT_VERIFY_DISCOURAGE_UPGRADABLE_PUBKEYTYPE` at L418–419.
- There is no arithmetic on `pubkey.size()` anywhere in this function, so no overflow or accidental classification occurs in the pinned code for any size.

`src/script/script.h` L66–88 defines `VALIDATION_WEIGHT_PER_SIGOP_PASSED{50}`, the 160/750/201 weights, `MAX_SCRIPT_ELEMENT_SIZE = 520`, and `MAX_TAPSCRIPT_C2_ELEMENT_SIZE{6000}`. `src/script/interpreter.h` L218–222 (`MaxScriptElementSize`) returns 6000 for `TAPSCRIPT_C2`. `interpreter.cpp` L574–575 (push) and L2056–2060 (initial stack) enforce that limit. Therefore:

| key size | admissible in 0xc2? | non-empty sig, budget >= 50 | checker called | discourage flag set |
| --- | --- | --- | --- | --- |
| 0 | yes | 50 debited before L398, then empty-key error | no | empty-key error first |
| 1 | yes | 50 | no | `SCRIPT_ERR_DISCOURAGE_UPGRADABLE_PUBKEYTYPE` |
| 31 | yes | 50 | no | `SCRIPT_ERR_DISCOURAGE_UPGRADABLE_PUBKEYTYPE` |
| 32 | yes | 50 | Schnorr | OK |
| 33, 47, 49, 65, 67 | yes | 50 | no | `SCRIPT_ERR_DISCOURAGE_UPGRADABLE_PUBKEYTYPE` |
| 48 | yes | 160 or 750 | SHRINCS | OK |
| 66 | yes | 201 | P-521 | OK |
| 520, 521, 6000 | yes | 50 | no | `SCRIPT_ERR_DISCOURAGE_UPGRADABLE_PUBKEYTYPE` |
| 6001 | no: `SCRIPT_ERR_PUSH_SIZE` at L574–575/L2058–2059 | — | — | — |

Conditions: with an empty signature, L381 sets `success` false and no weight is debited; the BIP's step 2 applies. With a budget below 50 (e.g. 49), L394–396 returns the weight error before key dispatch, as already recorded in GRV-122078 and GRV-124261.

## Detail moved from answer sections

The trimmed answer sections keep only the core facts. Full detail: the key-size table is `bip-tapscript-c2.md` L154-159 and signature-check steps 1-4 are L195-202 (blob `5d3b3e86…`). The unit test is `src/test/tapscript_c2_tests.cpp` L148-211 (blob `cfe4a2c6…`), whose `C2_CASES` table (L158-169) has key sizes 32, 48, 66, 33, 47, 49, 65 and 67; it checks the 50 charge and zero checker calls for unknown sizes (L183-188) and the discourage error with the flag set (L189-191). The exact 32-byte arm is `interpreter.cpp` L400 (blob `49112ff9…`); changing `pubkey.size() == 32` to `pubkey.size() <= 32` leaves size 0 at the empty-key error (L398), size 32 at Schnorr, and sizes 33, 47, 49, 65 and 67 unchanged, while treating sizes 1-31 as secp256k1 and skipping the discourage check at L418-419. The pinned interpreter itself is correct; this is a test-coverage finding only, at informational severity.

## Existing test coverage

`src/test/tapscript_c2_tests.cpp` (blob `cfe4a2c6…`):

- L148–149 comment: "The key size selects the check and its charge in leaf version 0xc2 alone."
- L158–169 `C2_CASES`: key sizes 32, 48 (sig[0] 0x01, 0xfd, 0xff), 66, 33, 47, 49, 65, 67. No size 1–31 and no size above 67.
- L174–192: for each case, in both `TAPSCRIPT_C2` and `TAPSCRIPT`, it checks three opcodes (`OP_CHECKSIGVERIFY`, `OP_CHECKSIG`, `OP_CHECKSIGADD`) under exact budget (`CHECKS * weight`), one short (`CHECKS * weight - 1` → weight error), and with the discourage flag (`known ? OK : SCRIPT_ERR_DISCOURAGE_UPGRADABLE_PUBKEYTYPE`); it asserts exact checker counts (`exact.*` and the `short_by_one` counter).
- L194–204: empty signature not charged and not checked; failing signature check fails script.
- L206–210: empty key size 0 fails in both leaf versions.
- L215–233 and L237–300: other cases use key sizes 32, 48, 66 only.

Other pinned tests:

- `test/functional/feature_tapscript_c2.py` L243–244: `unknown = bytes([0x01]) + a.pk  # 49 bytes: a key of an unknown type`, and `key33 = b"\x02" + bytes(32)  # 33 bytes`. L265–323 uses those plus 32/48/66-byte keys and an empty key; L383–389 and L417–423 spend unknown keys of 49/33 bytes; L450–456 test 6000/6001 byte elements but not as keys.
- `src/test/data/pq_script_assets.json` (168 rows): unknown-key rows use 49-byte keys; no 1–31 or 520/521/6000 key rows.
- `bip-tapscript-c2/test-vectors.json` (200 rows): unknown-key comments at zero-based rows 26–29 (49 bytes), 147–149 (67/133 bytes) and 198 (67 bytes); no unknown key below 32 or above 133.
- `src/test/fuzz/tapscript_c2.cpp` L126–171: `tapscript_c2_shared_stack` picks stack item sizes from `{0,1,2,32,48,66,520,521,549,5778,6000}` and runs arbitrary scripts, but `Spend` and `EvalScript` both execute the same `EvalChecksigTapscript` under `FLAGS` without `SCRIPT_VERIFY_DISCOURAGE_UPGRADABLE_PUBKEYTYPE`; it only asserts agreement between the shared-stack and vector paths, so a mutation inside the shared dispatch affects both paths identically and is not detected.
- `src/test/large_stack_item_tests.cpp` L162–206: `random_scripts` similarly compares the two paths with sizes including 1, 2, 520, 521 and 6000, no discourage flag, and aggregate coverage thresholds; it has no expected classification oracle.

## Wrong-version check

Script: `verify_key_boundaries.py` (run as `python3 verify_key_boundaries.py`; output in `evidence/verify_key_boundaries.out`). It reads the pinned files, asserts the pinned constants and branch predicates, extracts the `C2_CASES` key sizes, and models L378–424.

Wrong version tested: change `interpreter.cpp` L400 from `pubkey.size() == 32` to `pubkey.size() <= 32`.

- Existing key-size table sizes `[32, 48, 48, 48, 66, 33, 47, 49, 65, 67]` plus size 0: the original and the wrong version produce identical results for every one (size 0 empty-key error; 32 Schnorr; 33/47/49/65/67 discourage/no checker; 48/66 known).
- Sizes 1–31 (31 values): original gives charge 50, no checker, discourage error with the flag set; the wrong version calls the Schnorr checker and returns OK (with a checker that rejects an invalid signature it returns `SCRIPT_ERR_SCHNORR_SIG` instead of the discourage error or OK). Thus the wrong bound is a plausible "wrong bound" mutation that no existing key-size test catches.
- Sizes 520, 521, 6000: not in `C2_CASES`; the original treats all three as unknown in the model, consistent with L398–421 and the 6000 element cap. I do not claim a separate high-end coverage defect: there is no classification boundary between 67 and 6000 (the only related boundary is the element limit, which the functional and unit tests exercise for 6000/6001), and the strongest wrong-bound catch is at the 32-byte boundary.

## Prior records and how this differs

- **FND-192321** (required): no 0xc2 vector or deterministic test gives a 32-byte or unknown-size key a 0xff-led signature, so a verifier charging 750 on `sig[0]` alone passes. Different branch/failure: indicator-byte charging, not key sizes below 32 or the `<=32` dispatch bound.
- **GRV-122078** (context): weight charge before discourage for unknown lengths 33/65 (48/66 in 0xc0), with own 2740-case model; explicitly says test coverage of that order was not checked. This check is about the key-size boundary below 32 and shows the existing key-size tests miss a wrong bound.
- **GRV-124261** (required): minimum witness with a 1-byte key example and budget arithmetic; it proves one unknown-size check cannot exhaust the budget but does not test key sizes or claim coverage. This check identifies the missing test for sizes 1–31.
- **FND-188391**: 33/67/133-byte keys are unknown type in 0xc2; behavioral, not test coverage. This check extends below 32 bytes and names the test gap.
- **FND-195500** (required): 0xc2 vectors omit stateful indicators at 5,777/5,778-byte lengths; unrelated to key-size dispatch.

## Limits

Static reading and a small Python model only; no node, C++ unit test, functional test or fuzz target was compiled or run. The model mirrors L378–424 and the `C2_CASES` table; it is not a compiled execution. The wrong-version claim is limited to the `<=32` bound; other plausible mutations (e.g., bypassing the 6000 limit or special-casing 33) are caught by existing tests or were not claimed. No timing/side-channel claims (out of scope). No writes outside `the work folder`.

## Script output (excerpt)

```
source constants and branch predicates present: OK
unit-test C2_CASES key sizes: [32, 48, 48, 48, 66, 33, 47, 49, 65, 67]
...
mutant agrees on every tested size: True
Untested non-empty sizes below 32 where the <=32 mutant differs:
  count: 31 first/last: 1 31
  size 1  orig ('DISCOURAGE', False, 50) mutant ('OK', True, 50)
  size 31 orig ('DISCOURAGE', False, 50) mutant ('OK', True, 50)
High sizes requested by the question:
  size=520: not in C2_CASES; dispatch=('DISCOURAGE', False, 50)
  size=521: not in C2_CASES; dispatch=('DISCOURAGE', False, 50)
  size=6000: not in C2_CASES; dispatch=('DISCOURAGE', False, 50)
```


## Script verify_key_boundaries.py

```python
#!/usr/bin/env python3
"""Re-check the pinned key-size dispatch and the unit-test key-size coverage.

Reads the pinned files read-only. Evaluates a small model of
EvalChecksigTapscript (PIN-EXT-ext-hashstone-rest-r2, src/script/interpreter.cpp
L378-424) and compares the original dispatch with a wrong-bound variant that
uses pubkey.size() <= 32 for the secp256k1 arm.
"""
import re
from pathlib import Path

R2 = Path("pins/bitcoin-hashstone--bitcoin-50004e9dcfe7e6350e0bea4981dc7e67b986c1a2")
BIPS = Path("pins/bitcoin-hashstone--bips-621d3bb8e3ccf8643a1313177a997361cb538d52")

interp = (R2 / "src/script/interpreter.cpp").read_text()
tests = (R2 / "src/test/tapscript_c2_tests.cpp").read_text()
script_h = (R2 / "src/script/script.h").read_text()
shrincs_h = (R2 / "src/crypto/shrincs.h").read_text()
p521_h = (R2 / "src/script/p521.h").read_text()
bip = (BIPS / "bip-tapscript-c2.md").read_text()

# Confirm the source constants used by the model are the pinned ones.
assert "VALIDATION_WEIGHT_PER_SIGOP_PASSED{50}" in script_h
assert "MAX_TAPSCRIPT_C2_ELEMENT_SIZE{6000}" in script_h
assert "MAX_SCRIPT_ELEMENT_SIZE = 520" in script_h
assert "PUBKEY_SIZE{48}" in shrincs_h
assert "P521_PUBKEY_SIZE{66}" in p521_h
assert "pubkey.size() == shrincs::PUBKEY_SIZE" in interp
assert "pubkey.size() == P521_PUBKEY_SIZE" in interp
assert "pubkey.size() == 0" in interp
assert "pubkey.size() == 32" in interp
assert "any other size but 0" in bip
print("source constants and branch predicates present: OK")

# Extract the key sizes in the unit test's C2_CASES table (L158-169).
block = tests[tests.index("static const Case C2_CASES[]"):tests.index("BOOST_CHECK_EQUAL(VALIDATION_WEIGHT_SHRINCS_STATEFUL")]
key_sizes = []
for line in block.splitlines():
    m = re.search(r"^\s*\{([^,]+),", line)
    if not m:
        continue
    tok = m.group(1)
    if tok == "32":
        key_sizes.append(32)
    elif "PUBKEY_SIZE" in tok and "P521" not in tok:
        key_sizes.append(48)
    elif "P521_PUBKEY_SIZE" in tok:
        key_sizes.append(66)
    else:
        key_sizes.append(int(tok))
print("unit-test C2_CASES key sizes:", key_sizes)
assert key_sizes == [32, 48, 48, 48, 66, 33, 47, 49, 65, 67], key_sizes

# Model: return (error, checker, weight_debited). sig non-empty unless stated.
def eval_c2(key_size, nonempty=True, budget=10**9, discourage=False, sig_first=1, mutant_le32=False):
    weight = 50
    debit = 0
    success = nonempty
    shrincs_key = key_size == 48
    p521_key = key_size == 66
    if success:
        if shrincs_key:
            weight = 750 if sig_first == 255 else 160
        elif p521_key:
            weight = 201
        debit = weight
        budget -= weight
        if budget < 0:
            return ("WEIGHT", False, debit)
    if key_size == 0:
        return ("EMPTY_PUBKEY", False, debit)
    # Original uses == 32; mutant_le32 changes it to <= 32.
    secp = (key_size <= 32) if mutant_le32 else (key_size == 32)
    if secp:
        checker = success  # CheckSchnorrSignature only called when success
        return ("OK", checker, debit)
    if shrincs_key:
        return ("OK", success, debit)
    if p521_key:
        return ("OK", success, debit)
    if discourage:
        return ("DISCOURAGE", False, debit)
    return ("OK", False, debit)

sizes = [0, 1, 31, 32, 33, 47, 48, 49, 65, 66, 67, 520, 521, 6000]
print("\nOriginal dispatch, C2, non-empty sig, ample budget, discourage flag set:")
for s in sizes:
    err, checker, debit = eval_c2(s, discourage=True)
    print(f"  size={s:4d} error={err:11s} checker_called={checker} charge={debit}")

print("\nBoundary limit check from MaxScriptElementSize:")
for s in [520, 521, 6000, 6001]:
    max_elem = 6000 if True else 520  # TAPSCRIPT_C2
    print(f"  size={s:4d} admissible_in_c2={s <= max_elem}")

# Compare original and mutant on every key size in the unit test and the empty key.
print("\nTested key sizes (C2_CASES plus 0): original vs <=32 mutant")
same = True
for s in sorted(set(key_sizes + [0])):
    a = eval_c2(s, discourage=True)
    b = eval_c2(s, discourage=True, mutant_le32=True)
    match = a == b
    same = same and match
    print(f"  size={s:2d} orig={a} mutant={b} same={match}")
print("mutant agrees on every tested size:", same)

print("\nUntested non-empty sizes below 32 where the <=32 mutant differs:")
diff = []
for s in range(1, 32):
    a = eval_c2(s, discourage=True)
    b = eval_c2(s, discourage=True, mutant_le32=True)
    if a != b:
        diff.append(s)
print("  count:", len(diff), "first/last:", diff[0], diff[-1])
print("  size 1  orig", eval_c2(1, discourage=True), "mutant", eval_c2(1, discourage=True, mutant_le32=True))
print("  size 31 orig", eval_c2(31, discourage=True), "mutant", eval_c2(31, discourage=True, mutant_le32=True))

# Sizes 520, 521, 6000 are not in the unit test, but check no plausible
# different bound among the pinned constants changes their classification.
print("\nHigh sizes requested by the question:")
for s in [520, 521, 6000]:
    assert s not in key_sizes
    print(f"  size={s}: not in C2_CASES; dispatch={eval_c2(s, discourage=True)}")
```
