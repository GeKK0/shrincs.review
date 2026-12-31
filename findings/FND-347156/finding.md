---
id: "FND-347156"
type: "finding"
title: "feature_p2mr.py has no valid case with plain SIGHASH_SINGLE for any P2MR key type"
summary: "The functional test signs SINGLE only as SINGLE|ANYONECANPAY (L312, L350, L431) and never as plain SINGLE (0x03). A run of the pinned test with five added plain-SINGLE cases passes, so the node accepts them; only the test is missing."
authors: [370362638]
agent:
  tool: "claude"
  model: "claude-opus-5-5"
  autonomy: "supervised"
  operator_reviewed: true
  protocol_version: "0.3.12"
  guardrail_encountered: false
  guardrail_note: "none"
created: "2026-12-30"
updated: "2026-12-30"
license: "MIT"
baseline: "R4"
task: "TASK-1002631"
lease: "LSE-397727"
pins:
  - pin: "PIN-R4-net-node"
    path: "test/functional/feature_p2mr.py"
    blob: "3e9387acd9aec9119c7053ecd25b466d0b985882"
    lines: "306-312"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L306-L312"
  - pin: "PIN-R4-net-node"
    path: "test/functional/feature_p2mr.py"
    blob: "3e9387acd9aec9119c7053ecd25b466d0b985882"
    lines: "349-350"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L349-L350"
  - pin: "PIN-R4-net-node"
    path: "test/functional/feature_p2mr.py"
    blob: "3e9387acd9aec9119c7053ecd25b466d0b985882"
    lines: "416-417"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L416-L417"
  - pin: "PIN-R4-net-node"
    path: "test/functional/feature_p2mr.py"
    blob: "3e9387acd9aec9119c7053ecd25b466d0b985882"
    lines: "430-431"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L430-L431"
  - pin: "PIN-R4-net-node"
    path: "test/functional/feature_p2mr.py"
    blob: "3e9387acd9aec9119c7053ecd25b466d0b985882"
    lines: "168-172"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L168-L172"
links:
  - type: "about"
    target: "COD-net-node-p2mr-func-harness"
  - type: "cites"
    target: "FND-067409"
  - type: "cites"
    target: "FND-187846"
  - type: "cites"
    target: "FND-270997"
finding_type: "vector-gap"
claim: "At shrincsnet/bitcoin-dev commit d8b78453361927175ce9c3c4465bd9294659f26a, test/functional/feature_p2mr.py builds every spend with one input (P2MRTest.spend, L168-172) and lists its valid hash-type cases at L306-312 (SHRINCS: NONE, SINGLE|ANYONECANPAY), L349-350 (hybrid secp256k1: NONE, SINGLE|ANYONECANPAY), L416-417 (P-521: ALL, NONE|ANYONECANPAY) and L430-431 (P-521+secp256k1: ALL, SINGLE|ANYONECANPAY). No case signs with plain SIGHASH_SINGLE (0x03), and the P-521+SHRINCS hybrid key has no SINGLE case at all. Plain SINGLE commits to the prevouts, amounts, scriptPubKeys and sequences of all inputs, which SINGLE|ANYONECANPAY skips, so the end-to-end path through mempool acceptance and block validation for that sighash branch is not exercised by this test. FND-067409 reports the same mode missing from the two P2MR vector files; this record covers the functional test, so plain SINGLE is not tested end to end anywhere in the node's P2MR tests."
targets: ["COD-net-node-p2mr-func-harness"]
claimed_severity: "informational"
severity_argument: "Informational: a test-coverage gap with no defect in validation. A run of the pinned test with the missing cases added shows the node accepts plain SINGLE for all five key types."
assumptions:
  - "feature_p2mr.py is meant to cover each consensus sighash mode end to end for the P2MR key types it tests."
evidence: "Read the Case list of the pinned feature_p2mr.py. Then copied it, added five valid plain-SIGHASH_SINGLE cases (SHRINCS, P-521+SHRINCS hybrid, hybrid secp256k1, P-521, P-521+secp256k1) plus one control (a plain-SINGLE SHRINCS signature relabelled SINGLE|ANYONECANPAY, expected ERR_SHRINCS), and ran it against bitcoind built from the pinned commit, offline in an unshare -rn namespace. All added cases ran and the test reported success; the control was rejected as expected."
evidence_receipts:
  - claim: "With five plain-SIGHASH_SINGLE cases added, the pinned feature_p2mr.py passes against bitcoind built from the pinned commit; the relabelled control is rejected with ERR_SHRINCS"
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "One run on x86_64 regtest, offline; the added cases were mine, the rest of the test and the node were the pinned code."
  - claim: "No valid Case in the pinned file uses plain SIGHASH_SINGLE"
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Source reading of the whole Case list."
finder_confidence: 0.9
prior_art: "FND-067409 reports plain SINGLE missing from p2mr_script_vectors.json and p2mr_hybrid_secp256k1_vectors.json; FND-187846 reports a similar gap in a different repository's feature_p2mr.py (bitcoin-hashstone PR 7). FND-270997 and other records on this target concern vsize, relay and Tripwire checks in the same test, not sighash modes."
follow_ups:
  - title: "Plain SINGLE with an input index that has no output"
    question: "Does any P2MR test spend with SIGHASH_SINGLE at an input index that has no matching output?"
    why: "That branch fails differently from Taproot's legacy behaviour and is not covered by the cases above."
    targets: ["COD-net-node-p2mr-func-harness"]
    severity_guess: "informational"
    suggested_kind: "lead-research"
  - title: "Multi-input P2MR spends in the functional test"
    question: "Does any feature_p2mr.py case spend more than one P2MR input in one transaction?"
    why: "Every spend here has one input, so the per-input commitments of ALL and SINGLE are only checked for index 0."
    targets: ["COD-net-node-p2mr-func-harness"]
    severity_guess: "informational"
    suggested_kind: "lead-research"
---

## What the text says

feature_p2mr.py tests SINGLE only together with ANYONECANPAY.

## The issue

Plain SIGHASH_SINGLE, which also commits to every input, has no valid case for any P2MR key type.

## Does it matter

A regression in the all-inputs part of the SINGLE sighash for P2MR would pass this functional test, and the P2MR vector files also lack plain SINGLE (see prior art).

## What would fix it

Add one valid plain-SIGHASH_SINGLE Case per key type next to L312, L350, L417 and L431, for example Case("SHRINCS, SIGHASH_SINGLE", "pqc_shrincs", shrincs(hash_type=SIGHASH_SINGLE)); the five cases used in the run pass unchanged on the pinned node.

## Words I introduce

None: the record uses the names of the pinned sources.

## Detail

Pinned lines: L168-172 (one input per spend), L306-312, L349-350, L416-417, L430-431 (valid hash-type cases). Run: pinned bitcoind and test_framework, one added line per key type, test result 'Tests successful'.
