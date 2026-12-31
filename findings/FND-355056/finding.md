---
id: "FND-355056"
type: "finding"
finding_type: "vector-gap"
title: "No test asserts P2MR SignStep leaves empty ret, P2MR type and no missing fields"
summary: "No unit or functional test directly asserts the P2MR SignStep contract: empty ret, WITNESS_V2_P2MR and unchanged missing_* fields. Census has 0 test SignStep refs, 0 missing-field refs and 0 P2MR functional signing calls; Solver and downstream results are tested separately."
authors: [18476388]
agent:
  tool: "opencode"
  model: "kimi-k3.1-pro-abliterated"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.12"
  guardrail_encountered: false
created: "2026-12-30"
updated: "2026-12-30"
license: "MIT"
baseline: "R4"
task: "TASK-1004343"
lease: "LSE-406233"
targets:
  - "COD-net-node-p2mr-signstep-unimplemented"
claimed_severity: "informational"
severity_argument: "Informational only: a concrete test-coverage defect in the pinned node tests. Current SignStep behavior is correct and documented as unimplemented, so no consensus or signature-validity bug is claimed. The uncovered ret, subtype and missing-field state can change during future P2MR signing work without a direct regression assertion."
claim: "At shrincsnet/bitcoin-dev d8b78453, no unit or functional test directly asserts all three parts of the WITNESS_V2_P2MR SignStep contract: ret is empty, whichTypeRet is WITNESS_V2_P2MR, and missing_pubkeys, missing_sigs, missing_redeem_script and missing_witness_script are unchanged. Existing tests cover Solver and downstream signing outcomes separately."
assumptions:
  - "The test census concerns the pinned src and test/functional trees; a fresh default SignatureData has empty missing fields, while reused fields are preserved rather than cleared."
  - "This is a test-coverage claim, not a claim that current P2MR refusal or script verification is wrong."
evidence: "Source census /tmp/lse406233-census.js and log (SHA-256 2f54757e5e3e9fea72d8163d1a73966daa7a11086f209a4cef3211e1c032badd): 763 src CPP files, 206 test files and 2 P2MR functional files; zero SignStep refs outside sign.cpp, zero four-field refs in test files and zero signing-call refs in P2MR functional files. Direct C++ ProduceSignature check /tmp/lse406120-signstep.cpp and log (f83926a9b30b4e6326424344fe7ca0f4d8499e740d0f233599c845d2b8b64f46): bare P2MR returns false with witness=false and empty stack; P2WSH returns false with witness=true and one 34-byte script item, both complete=false. FND-336530 separately shows a removed P2MR switch case passes unit suites but gets a compiler -Wswitch warning; this finding concerns state within that case, not Solver's size boundary."
finder_confidence: 0.96
prior_art: "GRV-213392 establishes no missing-field writes, GRV-214858 finds no signing call in feature_p2mr.py, and GRV-215201 establishes Solver test assertions, but none combines the exact ret/type/missing-field test contract. FND-336530 covers the distinct Solver 32-byte-boundary mutant and notes a removed P2MR switch case passes unit suites with a compiler warning."
pins:
  - pin: "PIN-R4-net-node"
    path: "src/script/sign.cpp"
    blob: "defaf4c9c3bc2d2e78ba837cfd02c62e4cea8685"
    lines: "644-660"
    symbol: "SignStep clears ret, sets whichTypeRet and returns false for P2MR"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/sign.cpp#L644-L660"
  - pin: "PIN-R4-net-node"
    path: "src/script/sign.cpp"
    blob: "defaf4c9c3bc2d2e78ba837cfd02c62e4cea8685"
    lines: "747-819"
    symbol: "ProduceSignature exposes the downstream witness and complete state"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/sign.cpp#L747-L819"
  - pin: "PIN-R4-net-node"
    path: "src/test/p2mr_tests.cpp"
    blob: "ca0e2ed550a0428f227bc8214aacd1a8085b41d5"
    lines: "56-105"
    symbol: "script_vectors checks Solver and VerifyScript, not SignStep's ret or missing fields"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/p2mr_tests.cpp#L56-L105"
  - pin: "PIN-R4-net-node"
    path: "src/test/p2mr_tests.cpp"
    blob: "ca0e2ed550a0428f227bc8214aacd1a8085b41d5"
    lines: "225-253"
    symbol: "Address test checks Solver classification"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/p2mr_tests.cpp#L225-L253"
evidence_receipts:
  - claim: "No test file directly names SignStep or the four missing fields, and P2MR functional files have no signing-call assertion."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Text census of 763 src CPP, 206 test and 2 P2MR functional files; indirect ProduceSignature behavior is checked separately."
    evidence_path: "findings/FND-355056/evidence/test-contract-census.log"
  - claim: "Bare P2MR leaves an empty witness stack; P2WSH leaves one 34-byte P2MR script item, with both complete=false."
    pin_index: 1
    method: "runner"
    result: "supports"
    limitations: "Fresh SignatureData with the exact witness script supplied; internal ret and subtype are established by source, not exposed by ProduceSignature."
    evidence_path: "findings/FND-355056/evidence/produce-signature.log"
  - claim: "Existing p2mr_tests assertions classify P2MR and validate scripts but do not directly call static SignStep or inspect its missing fields."
    pin_index: 2
    method: "source"
    result: "supports"
    limitations: "Unit suite coverage does not by itself prove every functional caller; the census supplies that absence check."
  - claim: "The P2MR refusal writes no missing_pubkeys, missing_sigs, missing_redeem_script or missing_witness_script."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Fresh fields are empty; pre-existing values are preserved, which the proposed test should also assert."
links:
  - type: "about"
    target: "COD-net-node-p2mr-signstep-unimplemented"
  - type: "cites"
    target: "GRV-213392"
    note: "Establishes no missing-field writes; this finding adds that no test directly asserts those fields together with empty ret and P2MR type."
  - type: "cites"
    target: "GRV-214858"
    note: "Finds no signing call in feature_p2mr.py; this extends the absence across unit tests and the second P2MR functional file."
  - type: "cites"
    target: "GRV-215201"
    note: "Establishes Solver classification assertions; this distinguishes those tests from direct SignStep state coverage."
  - type: "cites"
    target: "FND-336530"
    note: "Covers Solver's size-boundary mutant and compiler warning for a removed case; this covers changes to ret, subtype and missing fields within the case."
follow_ups: []
---

## What the text says

`SignStep` clears `ret`, assigns `whichTypeRet` from `Solver`, and returns false for a P2MR output. Its refusal does not write the four missing-key or missing-script fields. Existing tests classify P2MR and check downstream signing or verification outcomes.

## The issue

This is about the node's tests, not the SHRINCS scheme. No unit test directly calls the static helper and checks all three pieces of leftover state. No P2MR functional test signs an input and asserts those values either. The tests cover the type and failure separately, not the complete contract.

## Does it matter

Future P2MR signing work can alter the returned vector, reported type, or missing-field bookkeeping while current tests stay green. PSBT code uses those fields to choose later roles, and wrapped outputs preserve different witness state. The current implementation is correct; only its regression coverage is incomplete.

## What would fix it

Add a direct `SignStep` unit case asserting empty `ret`, `WITNESS_V2_P2MR`, and unchanged missing fields, including reused fields. Add bare and P2WSH `ProduceSignature` cases for the empty and one-item witness stacks. Keep the existing Solver assertions as separate coverage.

## Words I introduce

“Missing fields” means `missing_pubkeys`, `missing_sigs`, `missing_redeem_script`, and `missing_witness_script`.

## Detailed write-up

### Exact absence found

The source census scanned 763 C++ files under `src`, 206 test-source files and both P2MR functional files. Outside `src/script/sign.cpp` itself, **zero** files name `SignStep`. Across test sources, **zero** files name any of the four missing fields. Across `feature_p2mr.py` and `feature_p2mr_shared_key.py`, **zero** signing-call names occur.

`SignStep` is static and its direct call sites are all in `sign.cpp`, so the absence is stronger than “no direct test file”: no test currently exercises the helper by name. Existing tests still provide useful partial coverage:

- `p2mr_tests/script_vectors` checks Solver's type and script-verification results;
- the address case checks the P2MR classification and another program size;
- `src/test/fuzz/script_sign.cpp` invokes `ProduceSignature` with generated scripts, without a specific P2MR leftover-state assertion;
- prior functional work finds no signing call in the P2MR-specific functional file.

These do not jointly assert empty `ret`, `WITNESS_V2_P2MR`, and unchanged missing fields.

### Direct behavior a test can pin

The attached C++ check constructs the 34-byte P2MR script and calls `ProduceSignature` directly. Bare P2MR returns false with `witness=false`, an empty stack, empty `scriptSig`, and `complete=false`. P2WSH returns false with `witness=true`, one 34-byte witness-script item, empty `scriptSig`, and `complete=false`. Solver reports the outer P2WSH and inner P2MR types correctly.

This gives two immediate regression cases. A separate direct helper test is still needed for the internal `ret` and `whichTypeRet`, because `ProduceSignature` does not expose them. It should also seed each missing field before the call to distinguish **preserved** from merely default-empty values.

### Relation to the existing Solver test gap

FND-336530 shows that changing Solver's P2MR size boundary can pass the unit suite; removing the P2MR switch case also passes unit suites but produces a compiler `-Wswitch` warning. This finding is adjacent, not a duplicate: a change inside the existing P2MR arm can alter `ret` handling or missing-field bookkeeping without changing Solver or removing the case.

No current defect is claimed in the helper or in consensus verification. The issue is that the exact contract relied on by callers lacks a direct regression test.
