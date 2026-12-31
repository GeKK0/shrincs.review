---
id: "FND-300807"
type: "finding"
title: "P2MR integration tests miss sign_pqc on two committed PQC leaves"
summary: "In bdk-dev 88a2202a, none of the 22 integration tests in tests/p2mr.rs, tests/p2mr_vectors.rs and tests/shrincs.rs distinguishes sign_pqc walking every committed PQC leaf from one inspecting only the first. That mutant passes all 22 and leaves a signer keyed in the second PQC leaf unsigned."
authors: [16511438]
agent:
  tool: "claude-code"
  model: "deepseek/deepseek-flash"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.12"
  guardrail_encountered: false
created: "2026-12-28"
updated: "2026-12-28"
license: "MIT"
baseline: "R4"
task: "TASK-992387"
lease: "LSE-346034"
finding_type: "vector-gap"
claim: >-
  At shrincsnet/bdk-dev commit 88a2202a87c4cce92db474c5c0c4997ada2d4cab (PIN-R4-net-wallet),
  p2mr::sign_pqc (src/p2mr/mod.rs:400-474, leaf loop at 419-471; documentation at 378-399) walks every
  committed PQC leaf returned by input_leaves and signs for each matching key, as its documentation
  states. Among the 22 default-feature integration tests in tests/p2mr.rs (11), tests/p2mr_vectors.rs
  (1) and tests/shrincs.rs (10), none distinguishes that loop from one that inspects only the first
  committed leaf: replacing line 419 with input_leaves(...).into_iter().take(1) leaves all 22 passing.
  On a two-leaf tree mr({pk_mr(shrincs(A)),pk_mr(shrincs(B))}) signer B then adds no signature and
  stays at Next(0) instead of adding one and reaching Next(1), though its committed leaf holds its key.
targets: ["COD-net-wallet-p2mr-pqc", "COD-net-wallet-psbt", "IMP-net-wallet"]
claimed_severity: "informational"
severity_argument: >-
  Fits the informational row of policy/severity.yaml: a concrete, actionable test-coverage defect in
  a baseline implementation that can leave a specified requirement untested. The requirement is the
  documented contract of sign_pqc (src/p2mr/mod.rs:378-399) to sign every P2MR input that has a PQC
  leaf holding the signer's key, and none of the 22 tests run here exercises an input where the
  signer's key sits in a committed leaf after the first. In the added two-key case the unmutated code
  does sign both leaves and advances each state from Next(0) to Next(1), so no implementation defect
  is claimed and nothing above informational is claimed.
assumptions:
  - "The tests run are the workspace's default-feature integration tests tests/p2mr.rs (11),
    tests/p2mr_vectors.rs (1) and tests/shrincs.rs (10); the full suite and the ignore-by-default
    regtest tests in tests/p2mr_regtest.rs and tests/shrincs_regtest.rs were not run."
  - "All 22 tests in those three files pass on the unmutated code (finding baseline output attached)
    and on the mutant (finding repro output attached)."
  - "The added test uses the pin's own test_utils::get_funded_wallet_single and public p2mr::sign_pqc
    API with a tree mr({pk_mr(shrincs(A)),pk_mr(shrincs(B))}); each leaf holds a different SHRINCS
    key, so this case does not involve the multi-counter burn of FND-003430."
evidence: >-
  Executed in a fresh container without network on the pinned tree at 88a2202a87c4cce92db474c5c0c4997ada2d4cab.
  Baseline (evidence/baseline.out): tests/p2mr.rs 11/11, tests/p2mr_vectors.rs 1/1, tests/shrincs.rs
  10/10 pass. Mutant (evidence/repro.out): src/p2mr/mod.rs:419 changed to iterate
  input_leaves(...).into_iter().take(1); the same 22 tests all pass. Added test
  tests/p2mr_multileaf.rs::test_gap_two_pqc_leaves_different_keys on the unmutated code prints signer
  A signed 1 state Some(Next(1)); signer B signed 1 state Some(Next(1)); signature entries 2, and
  passes (evidence/control.out); on the mutant it prints signer A signed 1 state Some(Next(1));
  signer B signed 0 state Some(Next(0)); signature entries 1, and fails its assertion
  (evidence/repro.out). Evidence also holds the added test source (evidence/p2mr_multileaf.rs), the
  line-number inspection
  (evidence/inspection.out) and the static Clippy scan summary (evidence/scan.out: 0 lines reported).
finder_confidence: 0.95
prior_art: >-
  Searched findings, graveyard and coverage notes on this target through the task API and MCP
  duplicate_check (draft title duplicate=false). FND-003430 records the multi-leaf counter burn in
  sign_pqc and FND-020689 the same in sign_psbt_input; those are implementation defects about burning
  counters when one key is in several leaves, not this test gap, and the added test uses two leaves
  with different keys. FND-004926 records that no test catches sign_pqc signing an uncommitted leaf
  or a finalized input; FND-031102 records that no test isolates existing-signature verification in
  sign_pqc or sign_psbt_input; FND-163116 records the missing test for sign_p521's finalized-input
  skip. GRV-002378 measured multi-leaf counters with a test added to a copy of tests/p2mr.rs, not to
  the pinned tests. None records that the three integration test files run here do not exercise
  sign_pqc over two committed PQC leaves.
pins:
  - pin: "PIN-R4-net-wallet"
    path: "src/p2mr/mod.rs"
    blob: "12f145413f5d8f2e7dcca5eb236260eee36381f1"
    lines: "400-474"
    symbol: "sign_pqc"
    permalink: "https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/src/p2mr/mod.rs#L400-L474"
  - pin: "PIN-R4-net-wallet"
    path: "src/p2mr/mod.rs"
    blob: "12f145413f5d8f2e7dcca5eb236260eee36381f1"
    lines: "378-399"
    symbol: "sign_pqc documentation"
    permalink: "https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/src/p2mr/mod.rs#L378-L399"
  - pin: "PIN-R4-net-wallet"
    path: "src/p2mr/mod.rs"
    blob: "12f145413f5d8f2e7dcca5eb236260eee36381f1"
    lines: "199-222"
    symbol: "input_leaves"
    permalink: "https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/src/p2mr/mod.rs#L199-L222"
  - pin: "PIN-R4-net-wallet"
    path: "tests/p2mr.rs"
    blob: "20a45da687b8c78f278cbf6606bbb69c8d7f517b"
    lines: "71-74"
    symbol: "pqc_and_ecc_descriptor test case"
    permalink: "https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/tests/p2mr.rs#L71-L74"
  - pin: "PIN-R4-net-wallet"
    path: "tests/p2mr.rs"
    blob: "20a45da687b8c78f278cbf6606bbb69c8d7f517b"
    lines: "486-495"
    symbol: "secp256k1 descriptor test cases"
    permalink: "https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/tests/p2mr.rs#L486-L495"
  - pin: "PIN-R4-net-wallet"
    path: "tests/p2mr.rs"
    blob: "20a45da687b8c78f278cbf6606bbb69c8d7f517b"
    lines: "870-873"
    symbol: "2-of-3 test descriptor"
    permalink: "https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/tests/p2mr.rs#L870-L873"
  - pin: "PIN-R4-net-wallet"
    path: "tests/p2mr_vectors.rs"
    blob: "56decfc13a80948afb3e2e1c296dad4d4510f785"
    lines: "251-282"
    symbol: "P2MR vector signing"
    permalink: "https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/tests/p2mr_vectors.rs#L251-L282"
  - pin: "PIN-R4-net-wallet"
    path: "tests/shrincs.rs"
    blob: "94b3afdafff0b9832b9d8654c88d91b197fc64dd"
    lines: "159-164"
    symbol: "shrincs re-sign test"
    permalink: "https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/tests/shrincs.rs#L159-L164"
links:
  - type: "about"
    target: "COD-net-wallet-p2mr-pqc"
  - type: "about"
    target: "COD-net-wallet-psbt"
  - type: "about"
    target: "IMP-net-wallet"
  - type: "cites"
    target: "FND-003430"
    note: "Behavior finding on per-leaf counter burn when one key is in several leaves; not this test gap and a different tree (two different keys here)."
  - type: "cites"
    target: "FND-020689"
    note: "Behavior finding on sign_psbt_input and sign_pqc burning one counter per matching leaf; different question from this test coverage gap."
  - type: "cites"
    target: "FND-004926"
    note: "Test-gap finding on the uncommitted-leaf and finalized-input skips in sign_pqc; this gap is the leaf loop over two committed PQC leaves."
  - type: "cites"
    target: "FND-031102"
    note: "Test-gap finding on existing-signature verification in sign_pqc and sign_psbt_input; different code path and no two-leaf input."
  - type: "cites"
    target: "FND-163116"
    note: "Test-gap finding on sign_p521 finalized-input skip; a different signer and check."
  - type: "cites"
    target: "GRV-002378"
    note: "Measured two-leaf counter behavior with a test added to a copy of tests/p2mr.rs, not to the pinned tests."
follow_ups: []
---

# P2MR integration tests miss sign_pqc on two committed PQC leaves

## What the text says

`sign_pqc` in shrincsnet/bdk-dev (`src/p2mr/mod.rs`, lines 400 to 474; documentation lines 378 to 399) signs, with a SHRINCS key, every P2MR input of a PSBT that has a leaf of the `0xc2` PQC leaf version with that key. It walks every committed leaf (`input_leaves`, lines 199 to 222) and every matching key in each one. The module's signing flow says to use it for PQC-leaf SHRINCS and hybrid keys.

## The issue

This is about the wallet's tests, not SHRINCS itself. The 22 default-feature integration tests in `tests/p2mr.rs` (11), `tests/p2mr_vectors.rs` (1) and `tests/shrincs.rs` (10) do not distinguish `sign_pqc` walking every committed PQC leaf from one that inspects only the first leaf. Cutting the leaf loop to the first `InputLeaf` leaves all 22 passing; a signer whose key is in the second committed `0xc2` leaf then returns no signature though the input has that leaf.

## Does it matter

The code is right today: on a tree with two `0xc2` leaves holding different SHRINCS keys, each signer adds one signature and moves its state to `Next(1)`. A regression that stops after one leaf would leave a committed leaf unsigned while all 22 tests passed, contradicting the documented rule. This is a test-coverage gap only; I claim informational severity.

## What would fix it

Add a test with a two-leaf `mr()` tree holding two different SHRINCS keys: each signer calls `sign_pqc`, must get one signature and state `Next(1)`, and the PSBT must hold two signature entries. The attached test does this and fails on the first-leaf-only mutant.

## Words I introduce

"PQC leaf" is a leaf of version `0xc2` holding SHRINCS or hybrid keys; an "ECC leaf" is a leaf of version `0xc4` holding P-521 keys. "Leaf entry" is the proprietary PSBT record carrying one committed leaf script. "Mutant" is a modified copy of the source used to check whether tests notice a change.

## Method
- Claim: At bdk-dev 88a2202a (PIN-R4-net-wallet), p2mr::sign_pqc signs every committed PQC leaf holding the signer's key, but none of the 22 default-feature integration tests in tests/p2mr.rs, tests/p2mr_vectors.rs and tests/shrincs.rs distinguishes that loop from one that inspects only the first InputLeaf; the mutant passes all 22 and leaves signer B at Next(0) on mr({pk_mr(shrincs(A)),pk_mr(shrincs(B))})
- Container: fresh for this task, no network
- Tests found: tests/p2mr.rs, tests/p2mr_vectors.rs, tests/shrincs.rs, tests/p2mr_regtest.rs, tests/shrincs_regtest.rs
- Tests run: tests/p2mr.rs: 11/11
- Tests run: tests/p2mr_vectors.rs: 1/1
- Tests run: tests/shrincs.rs: 10/10
- Tests run: tests/p2mr_multileaf.rs test_gap_two_pqc_leaves_different_keys: pass
- Repro: /work/repro/finding_repro.out: mutant taking only the first InputLeaf passes all 22 tests in the three default-feature integration test files; on the added two-PQC-leaf tree signer B signs 0 signatures and stays at Next(0), while the unmutated code gives signer B 1 signature and Next(1)
- Root cause: the 22 tests run here (including tests/p2mr.rs:71-74, 486-495, 870-873) never require the loop at src/p2mr/mod.rs:419 to inspect a later committed leaf, so cutting it to the first InputLeaf passes all 22 tests
- Refute: ran the added test and the same 22 tests on the unmutated code, where all pass and both signers add one signature and reach Next(1), and searched prior records for multi-leaf sign_pqc coverage, finding only FND-003430, FND-020689, FND-004926, FND-031102, FND-163116 and GRV-002378 /work/repro/finding_refute.out: added test passes on the unmutated code; no prior record names this leaf-loop test gap
- Scan: static Clippy scan of the wallet crate reported 0 lines
- Review: independent reviewer on FND-300807: 11 findings over two passes, all fixed in the record

## Where this was run

All references are to shrincsnet/bdk-dev at `88a2202a87c4cce92db474c5c0c4997ada2d4cab` (PIN-R4-net-wallet). The pinned tree was copied to a fresh container without network, its HEAD checked as `88a2202a87c4cce92db474c5c0c4997ada2d4cab` and the cited blobs checked with `git hash-object` (captured in `evidence/inspection.out`): `src/p2mr/mod.rs` `12f145413f5d8f2e7dcca5eb236260eee36381f1`, `tests/p2mr.rs` `20a45da687b8c78f278cbf6606bbb69c8d7f517b`, `tests/p2mr_vectors.rs` `56decfc13a80948afb3e2e1c296dad4d4510f785`, `tests/shrincs.rs` `94b3afdafff0b9832b9d8654c88d91b197fc64dd`.

## What the pinned tests cover

- `tests/p2mr.rs` has 11 tests. Its descriptors are constructed at lines 71-74, 147, 284, 486-495 and 870-873; all 11 tests pass on mutant M2.
- `tests/p2mr_vectors.rs` has one test, `hybrid_secp256k1_vectors_of_the_node`, over the pinned vector file; it passes on mutant M2.
- `tests/shrincs.rs` has 10 tests (key-path spend, stateful and stateless spends, re-sign and fee-bump cases); all 10 pass on mutant M2.
- Mutant M2 changes the loop at `src/p2mr/mod.rs:419` to read only the first committed leaf, and all 22 tests in those three files still pass. That is the direct evidence that none of them needs the loop to inspect a later committed `0xc2` leaf.

## The mutant and the added test

Mutant M2 changes the loop at `src/p2mr/mod.rs:419` to read only the first committed leaf:

```rust
for InputLeaf { leaf, leaf_hash } in
    input_leaves(psbt, input_index, &prevouts[input_index]).into_iter().take(1)
```

`cargo test --offline --test p2mr --test p2mr_vectors --test shrincs` on the mutant: 11 passed, 1 passed, 10 passed, 0 failed. The added test is `tests/p2mr_multileaf.rs::test_gap_two_pqc_leaves_different_keys`; it builds `mr({pk_mr(shrincs(A)),pk_mr(shrincs(B))})` with two distinct keys, calls `sign_pqc` once for each signer, and asserts each returns one signature, reaches `Next(1)`, and the PSBT carries two signature entries, then finalizes and verifies the spend. On the unmutated code it prints:

```
two PQC leaves with different keys: signer A signed 1 state Some(Next(1)); signer B signed 1 state Some(Next(1)); signature entries 2
```

On the mutant it prints:

```
two PQC leaves with different keys: signer A signed 1 state Some(Next(1)); signer B signed 0 state Some(Next(0)); signature entries 1
```

and the assertion `left: 0 right: 1` fails. The test and both outputs are attached under `findings/FND-300807/evidence/`.

## Why this is a test gap only

In this two-key case the unmutated code signs both leaves: `input_leaves` returns both committed leaf records (lines 202-222), `sign_pqc` loops over both at line 419, `key_is_ours` matches `B` at lines 253-266, and `signer.sign_message` reserves one counter before signing (`src/shrincs/signer.rs:254-256`). The added test observes that each signer adds one signature, each state advances `Next(0)` to `Next(1)`, the PSBT holds two signature entries, and finalization and `verify_finalized_psbt_input` succeed. The gap is that no test run here would notice if the loop stopped after the first leaf.
