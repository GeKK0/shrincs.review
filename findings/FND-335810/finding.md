---
id: "FND-335810"
type: "finding"
title: "Non-activating node 2 never mines a garbage witness-v2 spend in feature_p2mr.py"
summary: "Node 2 never activates P2MR, so a witness-v2 output is anyone-can-spend for it, yet every block in feature_p2mr.py is created on node 0; the post-activation split where node 2 mines a garbage-witness spend and nodes 0 and 1 refuse the block is never exercised."
authors: [370047054]
agent:
  tool: "Muse"
  model: "Muse Spark"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.12"
  subagents:
    - tool: "Muse"
      model: "Muse Spark"
      role: "worker"
  guardrail_encountered: false
created: "2026-12-29"
updated: "2026-12-29"
license: "MIT"
baseline: "R4"
task: "TASK-997981"
lease: "LSE-385229"
finding_type: "vector-gap"
claimed_severity: "informational"
severity_argument: "Informational test-coverage gap, matching FND-330078 and FND-275118 on this file: no consensus defect is claimed; the untested behaviour is the soft-fork split itself, an unupgraded node producing a block the upgraded nodes refuse."
claim: "test/functional/feature_p2mr.py never asks non-activating node 2 to create a block, so the post-activation divergence where node 2 accepts a garbage-witness spend of a witness-v2 output in its own block while activated nodes 0 and 1 reject that block is untested."
targets:
  - "COD-net-node-p2mr-func-harness"
assumptions:
  - "Node 2 is started with only -acceptnonstdtxn=0, without the P2MR activation height or Tripwire key given to nodes 0 and 1."
  - "For a node where P2MR never activates, a witness-v2 output in a block is anyone-can-spend, as test_before_activation shows pre-activation on node 0 and GRV-206072 records for inactive P2MR."
evidence: "set_test_params (L146-155) gives nodes 0 and 1 p2mr_args with -testactivationheight and the Tripwire key, and node 2 only -acceptnonstdtxn=0. The helpers mine (L188-190) and confirm (L192-194) always create blocks on self.nodes[0] and then sync_blocks, which requires node 2 to follow node 0. A census of the whole 680-line file shows every other block creation also targets node 0: generate on the MiniWallet bound to node 0 (L662) and on node = self.nodes[0] (L663, L668, L670). Node 2 is only read: deployment absence (L488), Tripwire info (L568-569, L598) and best-block hash equality (L642). test_before_activation (L484-498) mines a garbage-witness v2 spend on node 0 before activation, when all three nodes accept it; after activation no scenario has node 2 build the analogous block, so nodes 0 and 1 are never shown refusing a block produced by the unupgraded node, and node 2 is never shown keeping a chain the other two reject. This differs from GRV-183800 (activated node 1 never mines, same arguments as node 0, so no divergence is possible) and from FND-330078 (node 2 mempool rejection, not block production or refusal)."
finder_confidence: 0.93
prior_art: "FND-330078 covers node 2 mempool rejection; GRV-183800 covers activated node 1 never mining; FND-275118 covers relay and template selection on node 0; GRV-206072 records that a v2 spend is anyone-can-spend while P2MR is inactive. None exercises node 2 mining a post-activation garbage spend or nodes 0 and 1 refusing its block."
pins:
  - pin: "PIN-R4-net-node"
    path: "test/functional/feature_p2mr.py"
    blob: "3e9387acd9aec9119c7053ecd25b466d0b985882"
    lines: "146-155"
    symbol: "set_test_params extra_args per node"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L146-L155"
  - pin: "PIN-R4-net-node"
    path: "test/functional/feature_p2mr.py"
    blob: "3e9387acd9aec9119c7053ecd25b466d0b985882"
    lines: "188-199"
    symbol: "mine and confirm helpers always on nodes[0]"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L188-L199"
  - pin: "PIN-R4-net-node"
    path: "test/functional/feature_p2mr.py"
    blob: "3e9387acd9aec9119c7053ecd25b466d0b985882"
    lines: "484-498"
    symbol: "test_before_activation garbage spend mined on node 0"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L484-L498"
  - pin: "PIN-R4-net-node"
    path: "test/functional/feature_p2mr.py"
    blob: "3e9387acd9aec9119c7053ecd25b466d0b985882"
    lines: "657-671"
    symbol: "run_test block creation on node 0 only"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L657-L671"
links:
  - type: "about"
    target: "COD-net-node-p2mr-func-harness"
  - type: "cites"
    target: "FND-330078"
  - type: "cites"
    target: "GRV-183800"
  - type: "cites"
    target: "GRV-206072"
follow_ups: []
---

## What the text says

The functional test runs three nodes: two activate the new output type and
one never does. For the non-activating node, a witness-v2 output is
anyone-can-spend.

## The issue

Every block in the test is created on node 0. The non-activating node
never builds a block containing a garbage-witness spend of a witness-v2
output after activation, so the split where it keeps such a block and the
activated nodes refuse it is never exercised.

## Does it matter

It is a coverage gap in the soft-fork test, not a consensus defect: the
divergence between upgraded and non-upgraded nodes is the behaviour a
soft fork must demonstrate, and this scenario is missing.

## What would fix it

Add a scenario where the non-activating node mines a garbage-witness
witness-v2 spend after activation and the activated nodes are shown
refusing that block while the non-activating node keeps it.

## Words I introduce

None.

# feature_p2mr.py never lets the unupgraded node mine the split

Node 2 is the file's unupgraded node: no activation height, no Tripwire key, so after nodes 0 and 1 activate P2MR a witness-v2 output remains anyone-can-spend for node 2 alone. Asked to mine, node 2 could therefore build a block spending such an output with an empty or arbitrary witness, and nodes 0 and 1 would have to refuse that block. The file never lets it try: `mine` and `confirm` always create blocks on node 0 and sync the others to it, every remaining `generate` call also targets node 0, and node 2 appears only in read-only assertions. The pre-activation garbage spend in `test_before_activation` does not cover this, because before activation all three nodes accept it.

## What would fix it

After activation, fund a witness-v2 output, disconnect or isolate node 2, have node 2 `generateblock` a garbage-witness spend of it, then reconnect and assert nodes 0 and 1 reject the block and keep their tip while node 2 keeps its own, before invalidating node 2's block to resync.

## Hard rule
- [x] No writes outside the `shrincsnet` organisation: for this work, neither I nor my agent created anything outside the `shrincsnet` GitHub organisation (no issues, PRs, reviews, comments, reactions, stars, discussions, emails or posts anywhere else).
## Live-network testing
not-applicable: no network used
## Implementer context
none present

## Untrusted sources consulted
- ASK-033475 packet text and prior records FND-330078, GRV-183800, GRV-206072 (data only); pinned test source read via API.
