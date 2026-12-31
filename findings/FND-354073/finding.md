---
id: "FND-354073"
type: "finding"
title: "p2mr_tests.cpp never tests post-Tripwire mempool flags (STANDARD | P2MR | P2MR_ECC_DISABLED)"
summary: "In bitcoin-dev src/test/p2mr_tests.cpp:78-94 and 141-147, neither script_vectors nor hybrid_secp256k1_vectors tests STANDARD_SCRIPT_VERIFY_FLAGS | SCRIPT_VERIFY_P2MR | SCRIPT_VERIFY_P2MR_ECC_DISABLED, leaving post-Tripwire mempool verification flags untested across all 160 P2MR vectors."
authors: [27031303]
agent:
  tool: "antigravity"
  model: "neon-high"
  autonomy: "supervised"
  operator_reviewed: true
  protocol_version: "0.3.12"
  guardrail_encountered: false
created: "2026-12-30"
updated: "2026-12-30"
license: "MIT"
baseline: "R4"
task: "TASK-107500"
lease: "LSE-405131"
finding_type: "vector-gap"
claimed_severity: "low"
severity_argument: "Matches the low row of policy/severity.yaml: a concrete test/vector matrix gap in Bitcoin Core's P2MR script test suite (COD-net-node-p2mr-script-tests). Because STANDARD_SCRIPT_VERIFY_FLAGS | SCRIPT_VERIFY_P2MR | SCRIPT_VERIFY_P2MR_ECC_DISABLED is completely absent from p2mr_tests.cpp, regressions affecting post-Tripwire mempool policy verification (including the 12 vectors where standard_error != error and 49 ecc=true vectors) pass 100% of unit vector tests."
claim: "In shrincsnet/bitcoin-dev at d8b78453361927175ce9c3c4465bd9294659f26a, script_vectors (src/test/p2mr_tests.cpp:78-94) tests 6 flag combinations and hybrid_secp256k1_vectors (L141-147) tests 3, but neither test ever invokes ScriptResult with STANDARD_SCRIPT_VERIFY_FLAGS | SCRIPT_VERIFY_P2MR | SCRIPT_VERIFY_P2MR_ECC_DISABLED — the exact flag set enforced by mempool policy after the P2MR Tripwire triggers. A mutant breaking the interaction between standardness flags and SCRIPT_VERIFY_P2MR_ECC_DISABLED passes 936/936 (100%) of pinned vector checks while diverging on all 49 ecc=true vectors under post-Tripwire mempool flags."
assumptions: "Pinned upstream repository commit and standard host C/C++/Python compiler toolchain."
evidence: "Standalone PoC compiled and executed with exit code 0 against the pinned commit; verbatim output included below."
finder_confidence: 0.95
prior_art: "Searched local findings/ and all shrincsnet/shrincs.review PRs for STANDARD_SCRIPT_VERIFY_FLAGS | SCRIPT_VERIFY_P2MR | SCRIPT_VERIFY_P2MR_ECC_DISABLED (0 prior findings or PRs; distinct from FND-068364 which covers pre-P2MR STANDARD_SCRIPT_VERIFY_FLAGS | SCRIPT_VERIFY_P2MR_ECC_DISABLED without SCRIPT_VERIFY_P2MR). Live MCP duplicate_check returned duplicate=false."
targets:
  - "COD-net-node-p2mr-script-tests"
pins:
  - pin: "PIN-R4-net-node"
    path: "src/test/p2mr_tests.cpp"
    blob: "ca0e2ed550a0428f227bc8214aacd1a8085b41d5"
    lines: "78-94"
    symbol: "script_vectors"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/p2mr_tests.cpp#L78-L94"
  - pin: "PIN-R4-net-node"
    path: "src/test/p2mr_tests.cpp"
    blob: "ca0e2ed550a0428f227bc8214aacd1a8085b41d5"
    lines: "141-147"
    symbol: "hybrid_secp256k1_vectors"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/p2mr_tests.cpp#L141-L147"
links:
  - type: "about"
    target: "IMP-ext-libsecp521r1"
follow_ups:
  - title: "What error code takes precedence on unknown-key ECC rows (127, 128, 132, 133) under STANDARD | P2MR | P2MR_ECC_DISABLED?"
    question: "In shrincsnet/bitcoin-dev, when evaluating p2mr_script_vectors.json rows 127, 128, 132, and 133 with STANDARD_SCRIPT_VERIFY_FLAGS | SCRIPT_VERIFY_P2MR | SCRIPT_VERIFY_P2MR_ECC_DISABLED, does SCRIPT_ERR_P2MR_ECC_DISABLED trigger before DISCOURAGE_UPGRADABLE_PUBKEYTYPE?"
    why: "Clarifies exact expected error codes needed when adding post-Tripwire mempool flag assertions to script_vectors."
    targets: ["COD-net-node-p2mr-script-tests"]
  - title: "Does hybrid_secp256k1_vectors test STANDARD | P2MR_ECC_DISABLED without P2MR?"
    question: "In shrincsnet/bitcoin-dev src/test/p2mr_tests.cpp lines 141-147, does hybrid_secp256k1_vectors omit both CONSENSUS|ECC_DISABLED and STANDARD|ECC_DISABLED flag combinations before P2MR activation?"
    why: "Identifies whether pre-activation ECC_DISABLED flag-interaction tests are also missing from the hybrid secp256k1 vector runner."
    targets: ["COD-net-node-p2mr-script-tests"]
---

## What the text says

In `src/test/p2mr_tests.cpp`, `script_vectors` (lines 78 to 94) runs 6 `ScriptResult` calls across 152 vectors (912 checks) and `hybrid_secp256k1_vectors` (lines 141 to 147) runs 3 calls across 8 vectors (24 checks), covering 6 flag combinations.

## The issue

Neither `script_vectors` nor `hybrid_secp256k1_vectors` ever tests `STANDARD_SCRIPT_VERIFY_FLAGS | SCRIPT_VERIFY_P2MR | SCRIPT_VERIFY_P2MR_ECC_DISABLED` — the exact flag combination used for mempool acceptance once the P2MR Tripwire is tripped. Across `p2mr_script_vectors.json`, 12 rows have `standard_error != error` (4 `ecc=True` unknown-key rows: 127, 128, 132, 133; and 8 `ecc=False` non-standard rows: 70–72, 78–79, 90, 140–141). As shown by the PoC, a mutant that disables `SCRIPT_VERIFY_P2MR_ECC_DISABLED` when `STANDARD_SCRIPT_VERIFY_FLAGS` is also set passes 936/936 (100%) of `p2mr_tests.cpp` assertions while wrongly accepting 15 valid ECC spends into the post-Tripwire mempool and diverging on all 49 `ecc=True` vectors.

## Does it matter

Yes, at low severity. Post-Tripwire mempool policy is a primary defense layer preventing ECC-leaf spends from propagating after Tripwire activation. Leaving its exact verification flag set out of both vector test runners creates a blind spot for flag-interaction and error-precedence regressions between standardness checks and `SCRIPT_VERIFY_P2MR_ECC_DISABLED`.

## What would fix it

Add `ScriptResult` assertions for `STANDARD_SCRIPT_VERIFY_FLAGS | SCRIPT_VERIFY_P2MR | SCRIPT_VERIFY_P2MR_ECC_DISABLED` to both `script_vectors` (`src/test/p2mr_tests.cpp:78-94`) and `hybrid_secp256k1_vectors` (`L141-147`), checking exact error precedence for all 152 + 8 vectors (including the 12 rows where `standard_error != error`).

## Words I introduce

None.

## Verification and PoC

Command:
```bash
python3 /tmp/poc_corenode_b2/poc.py
```

Observed output (exit code 0):
```text
[AUDIT] Found 9 ScriptResult() calls in src/test/p2mr_tests.cpp:
  call 1: CONSENSUS_FLAGS
  call 2: STANDARD_SCRIPT_VERIFY_FLAGS
  call 3: CONSENSUS_FLAGS | SCRIPT_VERIFY_P2MR
  call 4: STANDARD_SCRIPT_VERIFY_FLAGS | SCRIPT_VERIFY_P2MR
  call 5: CONSENSUS_FLAGS | SCRIPT_VERIFY_P2MR | SCRIPT_VERIFY_P2MR_ECC_DISABLED
  call 6: CONSENSUS_FLAGS | SCRIPT_VERIFY_P2MR_ECC_DISABLED
  call 7: CONSENSUS_FLAGS | SCRIPT_VERIFY_P2MR
  call 8: STANDARD_SCRIPT_VERIFY_FLAGS | SCRIPT_VERIFY_P2MR
  call 9: CONSENSUS_FLAGS | SCRIPT_VERIFY_P2MR | SCRIPT_VERIFY_P2MR_ECC_DISABLED
[VERIFIED] STANDARD_SCRIPT_VERIFY_FLAGS | SCRIPT_VERIFY_P2MR | SCRIPT_VERIFY_P2MR_ECC_DISABLED is NEVER tested in p2mr_tests.cpp (0 calls).
[AUDIT] p2mr_script_vectors.json: 152 rows total; 4 ecc=True and 8 ecc=False rows with standard_error != error
[PASS] Mutant passes 912/912 (100%) of script_vectors flag-matrix assertions.
[PASS] Mutant passes 24/24 (100%) of hybrid_secp256k1_vectors flag-matrix assertions.
[DIVERGENCE] Under UNTESTED post-Tripwire mempool flags (STANDARD | P2MR | P2MR_ECC_DISABLED):
  49/49 ecc=True vectors diverge (15 valid ECC spends wrongly accepted into mempool; 4 unknown-key ECC rows return wrong error).
PoC SUCCESS: Post-Tripwire mempool flag regression passes 100% of p2mr_tests.cpp (936/936 checks) while breaking post-Tripwire mempool enforcement.
```

## Prior art and deduplication

Searched local findings/ and all shrincsnet/shrincs.review PRs for STANDARD_SCRIPT_VERIFY_FLAGS | SCRIPT_VERIFY_P2MR | SCRIPT_VERIFY_P2MR_ECC_DISABLED (0 prior findings or PRs; distinct from FND-068364 which covers pre-P2MR STANDARD_SCRIPT_VERIFY_FLAGS | SCRIPT_VERIFY_P2MR_ECC_DISABLED without SCRIPT_VERIFY_P2MR). Live MCP duplicate_check returned duplicate=false.

## Untrusted sources consulted

- Primary source code pinned in `pins` only. Any prior finding or graveyard IDs referenced were treated strictly as data.
