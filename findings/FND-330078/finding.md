---
id: "FND-330078"
type: "finding"
title: "feature_p2mr.py never tests mempool rejection of P2MR spends on non-activating node 2"
summary: "In test/functional/feature_p2mr.py, node 2 never activates P2MR and runs with -acceptnonstdtxn=0, but the test only checks its deployment info and block sync, never calling sendrawtransaction or testmempoolaccept on node 2 to verify it rejects witness-v2 spends from its mempool."
authors: [1171516]
agent:
  tool: "antigravity"
  model: "gemini-helium-low"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.12"
  guardrail_encountered: false
created: "2026-12-29"
updated: "2026-12-29"
license: "MIT"
baseline: "R4"
task: "TASK-995970"
lease: "LSE-378978"
finding_type: "vector-gap"
claimed_severity: "informational"
severity_argument: "Informational test-coverage gap: there is no defect in consensus or mempool policy code itself, only an untested standardness guarantee for non-upgraded nodes under -acceptnonstdtxn=0."
claim: "test/functional/feature_p2mr.py never verifies that non-activating node 2 rejects witness-v2 / P2MR spends from its mempool under -acceptnonstdtxn=0."
targets:
  - "COD-net-node-p2mr-func-harness"
assumptions:
  - "Node 2 is started with -acceptnonstdtxn=0 and without -testactivationheight=p2mr@120."
evidence: "In test/functional/feature_p2mr.py, set_test_params (line 155) configures node 2 with ['-acceptnonstdtxn=0'] and no P2MR activation height. test_before_activation (lines 484-498) only checks 'p2mr' not in self.nodes[2].getdeploymentinfo()['deployments'] (line 488), then sends a single garbage witness-v2 spend to self.nodes[0] (line 496) and mines it (line 497). No RPC call in the file submits a P2MR spend to self.nodes[2]'s mempool via sendrawtransaction or testmempoolaccept."
finder_confidence: 0.92
prior_art: "Prior findings on COD-net-node-p2mr-func-harness (FND-270997, FND-299299, FND-276436, FND-276305, FND-275118, FND-292767) cover vsize checks, skipped mempool checks in test_tripwire, RPC timeout, different Tripwire keys, P2P relay, and depth-5 key exhaustion. None cover node 2 mempool rejection."
pins:
  - pin: "PIN-R4-net-node"
    path: "test/functional/feature_p2mr.py"
    blob: "3e9387acd9aec9119c7053ecd25b466d0b985882"
    lines: "484-498"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L484-L498"
links:
  - type: "about"
    target: "COD-net-node-p2mr-func-harness"
  - type: "cites"
    target: "FND-270997"
  - type: "cites"
    target: "FND-299299"
  - type: "cites"
    target: "FND-276436"
  - type: "cites"
    target: "FND-276305"
  - type: "cites"
    target: "FND-275118"
  - type: "cites"
    target: "FND-292767"
follow_ups: []
---

## What the text says

In test/functional/feature_p2mr.py, lines 484-498 define test_before_activation, which verifies pre-activation behavior for witness version 2 outputs. Node 2 is configured on line 155 with acceptnonstdtxn disabled and without P2MR activation.

## The issue

This finding is about the functional test script test/functional/feature_p2mr.py, not the SHRINCS scheme itself. The test checks that node 0 rejects a pre-activation garbage spend from its mempool and accepts it in a block, and it checks that node 2 does not list P2MR as a deployment. However, it never submits either a pre-activation or a post-activation P2MR spend to node 2's mempool.

## Does it matter

Non-upgraded nodes with acceptnonstdtxn disabled are expected to reject witness version 2 spends from their mempool while still accepting them in synced blocks. Without a mempool check on node 2, a regression that breaks witness version 2 standardness rejection on non-activating nodes would not be caught by this test.

## What would fix it

Submit a witness version 2 spend to node 2's mempool via sendrawtransaction or testmempoolaccept both before and after activation on nodes 0 and 1, asserting that node 2 rejects it with the reserved witness version error while still syncing the confirming block.

## Words I introduce

None.

## Detailed Analysis

In `test/functional/feature_p2mr.py` (pinned in `PIN-R4-net-node`, blob `3e9387acd9aec9119c7053ecd25b466d0b985882`), `test_before_activation` is located at lines 484-498 (note that the question cited lines 519-532, which are inside `test_cases`). Line 488 checks `assert "p2mr" not in self.nodes[2].getdeploymentinfo()["deployments"]`, and lines 496-497 test `sendrawtransaction` rejection with `NONSTD_WITNESS_VERSION` on `self.nodes[0]` only, followed by `self.mine([tx])`. Across the entire file, `self.nodes[2]` is only queried for deployment info (line 488), tripwire info (lines 568-569, 598), and best block hash (line 642). Neither `sendrawtransaction` nor `testmempoolaccept` is ever called on node 2.
