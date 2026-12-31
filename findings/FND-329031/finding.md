---
id: "FND-329031"
type: "finding"
title: "No wallet test checks that a sign_psbt error leaves earlier signatures in the PSBT"
summary: "ShrincsSigner::sign_psbt documents at src/shrincs/signer.rs L273-274 that signatures added before an error stay in the PSBT. Of the 31 direct sign_psbt/sign_pqc calls in the five test files, 30 unwrap Ok and the one Err call (tests/shrincs.rs L523) is single-input and fails before any signature."
authors: [46291310]
agent:
  tool: "hermes-agent"
  model: "DeepSeek-V4.1-Flash-1214"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.12"
  guardrail_encountered: false
  guardrail_note: "none"
created: "2026-12-29"
updated: "2026-12-29"
license: "MIT"
baseline: "R4"
finding_type: "vector-gap"
claim: "In shrincsnet/bdk-dev at 88a2202a, no Rust test calls ShrincsSigner::sign_psbt (or p2mr::sign_pqc) on a PSBT that already holds an earlier signature when a later input fails, so the partial-result behavior documented at src/shrincs/signer.rs L271-274 is untested. The only Err-expecting sign_psbt call, tests/shrincs.rs L523, is a one-input PSBT that fails in psbt_prevouts (signer.rs L312) before any signature is inserted."
targets: ["IMP-net-wallet", "COD-net-wallet-psbt", "COD-net-wallet-signer"]
claimed_severity: "informational"
severity_argument: "policy/severity.yaml informational row: a concrete, actionable test-coverage defect in a pinned baseline implementation that leaves a specified requirement untested. The pinned signer follows the documented behavior (GRV-112386); no counter reuse or wallet defect is claimed. A regression that cleared earlier signatures on error would pass every test, although a retry relies on them (signer.rs L331-345)."
assumptions: "Checked-in Rust tests of shrincsnet/bdk-dev at 88a2202a87c4cce92db474c5c0c4997ada2d4cab (PIN-R4-net-wallet). Direct calls to sign_psbt, sign_psbt_input, sign_pqc and sign_mux_schnorr were searched across all 65 .rs files. Occurrences are source counts, not execution counts; aliases, macro-generated tests and external harnesses are not covered. No wallet crate was compiled or run. One funded output per test wallet is taken from src/test_utils.rs L30-34 and tests/shrincs.rs L350."
evidence: "Static census of the pinned tree (findings/FND-329031/evidence/census.py, output evidence/census-out.txt): 13 sign_psbt calls (12 in tests/shrincs.rs, 1 in the tests/shrincs_regtest.rs helper round_trip), 18 sign_pqc calls (16 tests/p2mr.rs, 1 tests/p2mr_regtest.rs, 1 tests/p2mr_vectors.rs), 3 sign_mux_schnorr calls and 0 direct sign_psbt_input calls. 30 of the 31 sign_psbt/sign_pqc calls unwrap Ok. The sole Err-expecting call is tests/shrincs.rs:523 in signer_ignores_leaves_it_cannot_use (L493-528): a one-input PSBT whose witness_utxo and non_witness_utxo are cleared (L521-522); psbt_prevouts fails at signer.rs L312 before the leaf loop (L320), and the test asserts is_err and store state Next(0) (L524-527). Unit tests in src/shrincs/sighash.rs L131-190 and src/shrincs/state.rs L398-454 exercise mux_sighash/reserve errors directly, never through sign_psbt. No test asserts a proprietary signature after an error."
finder_confidence: 0.93
prior_art: "Screened findings, graveyard, coverage and leads for sign_psbt partial results and test coverage. GRV-112386 answers the behavior question: partial application is real and documented at signer.rs L273-274, and its cited tests/shrincs.rs L519-528 pins only a single-input MissingPrevout case before signing; the record's first follow-up asks whether any test pins the partial-result behavior, and was never opened as a task. This record answers that coverage question with a full call census. GRV-169478 shows per-leaf errors cannot differ between leaves of one input (mux_sighash's errors do not depend on the leaf hash), so the reachable partial errors are per-input sighash/store errors in a later input; no test induces one. FND-015132 is a different missing test (file-store Locked after the last counter at exhaustion). FND-004239 records counter burn before later-input validation; GRV-002286 records that a retry from the unsigned PSBT spends fresh counters. No merged record claims test coverage of the L273-274 partial result."
task: "TASK-995796"
lease: "LSE-377826"
links:
  - type: "about"
    target: "IMP-net-wallet"
  - type: "about"
    target: "COD-net-wallet-psbt"
  - type: "about"
    target: "COD-net-wallet-signer"
  - type: "about"
    target: "PIN-R4-net-wallet"
  - type: "cites"
    target: "GRV-112386"
  - type: "cites"
    target: "GRV-169478"
  - type: "cites"
    target: "FND-004239"
  - type: "cites"
    target: "FND-015132"
  - type: "cites"
    target: "GRV-002286"
pins:
  - pin: "PIN-R4-net-wallet"
    path: "src/shrincs/signer.rs"
    blob: "bd2512d36c65a6126dd69a249624a0747fc38671"
    lines: "271-285"
    symbol: "ShrincsSigner::sign_psbt doc comment L273-274 and input loop L281-283"
    permalink: "https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/src/shrincs/signer.rs#L271-L285"
  - pin: "PIN-R4-net-wallet"
    path: "src/shrincs/signer.rs"
    blob: "bd2512d36c65a6126dd69a249624a0747fc38671"
    lines: "287-363"
    symbol: "ShrincsSigner::sign_psbt_input (psbt_prevouts L312, sighash L313, leaf loop L320-361, insert L358-360)"
    permalink: "https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/src/shrincs/signer.rs#L287-L363"
  - pin: "PIN-R4-net-wallet"
    path: "tests/shrincs.rs"
    blob: "94b3afdafff0b9832b9d8654c88d91b197fc64dd"
    lines: "493-528"
    symbol: "signer_ignores_leaves_it_cannot_use; single-input MissingPrevout case L519-527"
    permalink: "https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/tests/shrincs.rs#L493-L528"
  - pin: "PIN-R4-net-wallet"
    path: "src/shrincs/sighash.rs"
    blob: "7ae0056f1f21b005f37f6477382342f3b8c001c3"
    lines: "85-122"
    symbol: "psbt_prevouts, psbt_sighash_type"
    permalink: "https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/src/shrincs/sighash.rs#L85-L122"
  - pin: "PIN-R4-net-wallet"
    path: "src/p2mr/mod.rs"
    blob: "12f145413f5d8f2e7dcca5eb236260eee36381f1"
    lines: "394-474"
    symbol: "p2mr::sign_pqc doc L394-396 and sign loop L400-473"
    permalink: "https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/src/p2mr/mod.rs#L394-L474"
  - pin: "PIN-R4-net-wallet"
    path: "tests/p2mr.rs"
    blob: "20a45da687b8c78f278cbf6606bbb69c8d7f517b"
    lines: "225-276"
    symbol: "spend_through_the_shrincs_leaf (sign_pqc success cases)"
    permalink: "https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/tests/p2mr.rs#L225-L276"
  - pin: "PIN-R4-net-wallet"
    path: "tests/shrincs_regtest.rs"
    blob: "95bd759ba296ec5d919f0ebccec40686bc997ea0"
    lines: "115-122"
    symbol: "round_trip helper: sign_psbt and sign_mux_schnorr unwrap Ok"
    permalink: "https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/tests/shrincs_regtest.rs#L115-L122"
  - pin: "PIN-R4-net-wallet"
    path: "src/shrincs/state.rs"
    blob: "f9e0144abb497ceb82b04d9596745247731502e6"
    lines: "355-454"
    symbol: "MemoryStateStore and FileStateStore unit tests (reserve errors without a PSBT)"
    permalink: "https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/src/shrincs/state.rs#L355-L454"
evidence_receipts:
  - claim: "Of the 31 direct sign_psbt and sign_pqc calls in the five test files, 30 unwrap an Ok result and exactly one (tests/shrincs.rs:523) expects Err."
    pin_index: 2
    method: "source"
    result: "supports"
    limitations: "Static census of the pinned tree; occurrences, not execution counts; no crate compiled or run."
    evidence_path: "findings/FND-329031/evidence/census-out.txt"
  - claim: "The sole Err-expecting sign_psbt call uses a one-input PSBT with both UTXO fields cleared, so psbt_prevouts fails at signer.rs L312 before any signature is inserted."
    pin_index: 2
    method: "source"
    result: "supports"
    limitations: "Read from source; the single funded output is one 50,000-sat UTXO (src/test_utils.rs L30-34)."
  - claim: "sign_psbt documents the partial-result behavior at L273-274 and inserts each signature at L358-360 after sign_message at L347; sign_psbt returns early with ? at L282."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Quote from the pinned blob; the behavior itself is answered by GRV-112386."
  - claim: "p2mr::sign_pqc makes the same promise at mod.rs L394-396; all 18 sign_pqc test calls unwrap an Ok result."
    pin_index: 4
    method: "source"
    result: "supports"
    limitations: "Static census; no sign_pqc error path is exercised by any test."
---

## What the text says

`src/shrincs/signer.rs` lines 271–274 document `ShrincsSigner::sign_psbt`: inputs are signed in order, and if an error occurs the signatures added so far remain in the PSBT. `src/p2mr/mod.rs` lines 394–396 say the same for `sign_pqc`. No test exercises that promise.

## The issue

This is about the bdk-dev wallet tests, not the SHRINCS scheme. Five test files make 31 direct calls to these signers: 13 to `sign_psbt` and 18 to `sign_pqc`. Thirty expect success and unwrap the result. The only call expecting an error, `tests/shrincs.rs` line 523, uses a one-input PSBT with its previous output removed, so `psbt_prevouts` fails at `src/shrincs/signer.rs` line 312 before any signature is inserted. No test holds an earlier signature when a later input fails.

## Does it matter

The signer does keep those signatures, and a retry relies on them: a still-valid stored signature is skipped without spending another one-time key. A change that cleared signatures on error, or lost them between inputs, would pass every test. This is a missing test for a documented requirement; severity is informational.

## What would fix it

Add a two-input test whose first input signs and whose second input then fails, for example with a sighash type that `taproot_hash_ty` rejects. Assert an error is returned, the first input's proprietary signature is still present and valid, and the key state advanced by one. A retry after repairing the second input should keep that signature and spend no further key.

## Words I introduce

None.

## Source evidence

All references are to `shrincsnet/bdk-dev` at commit `88a2202a87c4cce92db474c5c0c4997ada2d4cab`, the commit named by PIN-R4-net-wallet. Each cited blob was re-read from that tree and checked with `git hash-object`:

- `src/shrincs/signer.rs` `bd2512d36c65a6126dd69a249624a0747fc38671`
- `src/shrincs/sighash.rs` `7ae0056f1f21b005f37f6477382342f3b8c001c3`
- `src/shrincs/state.rs` `f9e0144abb497ceb82b04d9596745247731502e6`
- `src/p2mr/mod.rs` `12f145413f5d8f2e7dcca5eb236260eee36381f1`
- `tests/shrincs.rs` `94b3afdafff0b9832b9d8654c88d91b197fc64dd`
- `tests/shrincs_regtest.rs` `95bd759ba296ec5d919f0ebccec40686bc997ea0`
- `tests/p2mr.rs` `20a45da687b8c78f278cbf6606bbb69c8d7f517b`
- `tests/p2mr_regtest.rs` `7468687ee416dae94a2fc656b3147955fb796af4`
- `tests/p2mr_vectors.rs` `56decfc13a80948afb3e2e1c296dad4d4510f785`

### Direct signer calls in the test files

Source census over all 65 `.rs` files; only the five files below name `ShrincsSigner` or call the four signer entry points (`evidence/census.py`, output `evidence/census-out.txt`). Counts are occurrences, not execution counts.

| File | `sign_psbt` | `sign_pqc` | `sign_mux_schnorr` | calls expecting `Err` |
|---|---:|---:|---:|---:|
| `tests/shrincs.rs` | 12 | 0 | 2 | 1 (L523) |
| `tests/shrincs_regtest.rs` | 1 | 0 | 1 | 0 |
| `tests/p2mr.rs` | 0 | 16 | 0 | 0 |
| `tests/p2mr_regtest.rs` | 0 | 1 | 0 | 0 |
| `tests/p2mr_vectors.rs` | 0 | 1 | 0 | 0 |
| **Total** | **13** | **18** | **3** | **1** |

`sign_psbt_input` has 0 direct calls in tests; it is reached only through `sign_psbt` (signer.rs L282). Thirty of the 31 `sign_psbt`/`sign_pqc` calls are `.unwrap()`ed and therefore affirm only the `Ok` case; the one non-`unwrap` call is the `is_err` assertion at tests/shrincs.rs:523.

### What the one error-path test checks

`tests/shrincs.rs` L493-528, `signer_ignores_leaves_it_cannot_use`, runs three single-input cases with the same fallback wallet:

- L503-505: a wallet for another SHRINCS key, `Ok(empty)`.
- L509-517: a PSBT whose input's `witness_utxo` was replaced by another wallet's output while leaving the leaf uncommitted, `Ok(empty)`, store state `Next(0)`.
- L519-527: `incomplete = build(&mut ours, ...)`, then `incomplete.inputs[0].witness_utxo = None; incomplete.inputs[0].non_witness_utxo = None;` (L521-522), `assert!(signer.sign_psbt(&mut incomplete, &secp).is_err())` (L523), then store state `Some(KeyState::Next(0))` (L524-527).

In that third case `sign_psbt_input(0)` passes the cheap `TAPROOT_LEAF_MUX` pre-check (L304-310), then calls `psbt_prevouts(psbt)?` at L312. `psbt_prevouts` (sighash.rs L86-105) walks every `unsigned_tx.input`; input 0 has neither `witness_utxo` nor `non_witness_utxo`, so it returns `MissingPrevout(0)` before the leaf loop at L320 or `sign_message` at L347. Zero signatures exist before and after; the test cannot observe "signatures added so far remain". The PSBT is one-input because `fallback_wallet` calls `get_funded_wallet` (src/test_utils.rs L20-27), which funds the wallet with a single 50,000-sat output (L30-34, L89-93); the default wallet is used with one input, as `many_inputs_use_distinct_one_time_keys_until_exhaustion` confirms by asserting `list_unspent().count() == 4` only after receiving three more outputs (tests/shrincs.rs L347-350).

### Errors that could happen after an earlier signature

For `sign_psbt` (signer.rs L275-285 and L288-363), each input in turn calls `sign_psbt_input`; a signature for a matching leaf is written into `psbt.inputs[i].proprietary` at L358-360 before the next input begins. `sign_psbt` propagates the first error with `?` at L282, so the previously inserted entries remain in the caller's `Psbt` and only the returned `Vec<ShrincsSigned>` is dropped. Per GRV-112386, the reachable stop-after-a-reservation conditions on a later input are:

- `psbt_sighash_type(psbt, input_index)?` at L313 rejecting a non-BIP-341 `sighash_type` (`InvalidSighashType`, sighash.rs L108-122);
- `mux_sighash(...)?` at L321 returning `Unsignable` for an out-of-range `SIGHASH_SINGLE` (sighash.rs L49-82);
- a `StateStore` error from `store.state`/`store.reserve` inside `sign_message` (signer.rs L245-258), e.g. `Locked` or `Corrupt` (state.rs L264-308, L326-346);
- `TreeTooLarge` at L245-252 when the tree exceeds `max_leaves` while a usable counter exists;
- a `Shrincs` error from `sign_with_limit` (L260-268), e.g. WOTS+C grind exhaustion;
- for `sign_psbt` only, an extra `psbt.inputs` entry beyond `unsigned_tx.input` hits `InputIndexOutOfRange` at L294-296 after the earlier inputs were signed (GRV-019928).

Within one input, GRV-169478 shows no leaf-dependent error exists once the first leaf passed: `mux_sighash`'s error conditions do not involve `leaf_hash`, so only a `sign_message` error (store, `TreeTooLarge`, grind exhaustion) can stop a later leaf after an earlier leaf's signature was inserted at L358-360. The same structure holds for `sign_pqc` (src/p2mr/mod.rs L400-473): `psbt_prevouts` at L417, `psbt_sighash_type` at L418, `p2mr_sighash` at L432-439, `signer.sign_message` at L456, and the insert at L467-469. No test in any of the five files induces any of these errors after an earlier signature exists.

### Prior answers and how this extends them

- GRV-112386 (answer to TASK-124050): partial application is real and documented; its `what_was_tried` notes the only error-path test is tests/shrincs.rs L519-528, single-input. Its first follow-up asks whether the partial-result behavior and the keep-existing retry rule are pinned by any test, and was not turned into a task. This record answers that question.
- GRV-169478: in `sign_psbt_input`'s per-leaf loop no check can refuse a later leaf after the first reservation, and leaf 0's signature stays in the PSBT.
- FND-004239: `sign_psbt` and `sign_pqc` reserve counters input-by-input before validating later inputs and drop their receipt lists on `Err`.
- FND-015132: a different missing test — the file store's `Locked` error on the next input after the last counter is consumed (exhaustion); it mentions the retained signature only in the context of that trigger.
- GRV-002286: a retry from the unsigned original spends fresh counters; a retry on the mutated PSBT keeps earlier entries (GRV-011297, GRV-011792).
- GRV-012239: a later PSBT sighash error leaves earlier SHRINCS counters spent.

### Limits

- No `cargo test` run and no mutant run: the crate's `miniscript` dependency is a git fork, and this check did not build the crate. The finding is a source census of the checked-in tests, not a claim about any edited binary or CI.
- Occurrence counting can miss aliases and macro-generated tests; the tree-wide search found no other file under `tests/` naming `ShrincsSigner`, `sign_psbt`, `sign_pqc` or `sign_mux_schnorr`.
- Unit tests in src/shrincs/sighash.rs (L131-190) and src/shrincs/state.rs (L398-454) exercise `mux_sighash` and `reserve` error returns directly; neither goes through `sign_psbt`, so neither observes a proprietary entry after an error.
