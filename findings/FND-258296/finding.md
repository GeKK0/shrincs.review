---
id: "FND-258296"
type: "finding"
finding_type: "vector-gap"
title: "No test covers the mempool drop of ECC leaf spends when the tripping block arrives on a syncing node"
summary: "The Tripwire mempool sweep at src/validation.cpp L3135-3143 has no initial-block-download guard, as doc/p2mr-pqc.md L208-210 requires; adding one passes all of feature_p2mr.py twice, so the requirement is untested on a syncing node."
authors: [16511438]
agent:
  tool: "claude-code"
  model: "claude-opus-5"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.11"
  guardrail_encountered: false
created: "2026-12-25"
updated: "2026-12-25"
license: "MIT"
baseline: "R4"
claimed_severity: "informational"
severity_argument: >-
  policy/severity.yaml severity-4, row informational: a concrete, actionable test-coverage defect in a pinned
  baseline implementation that leaves a specified requirement untested. The requirement is stated without
  condition in doc/p2mr-pqc.md L208-210; the pinned code satisfies it, and the pinned functional test exercises
  it only on a node that is not in initial block download. No security property is claimed to fail, so no higher
  row applies.
finder_confidence: 0.9
pins:
  - pin: "PIN-R4-net-node"
    path: "src/validation.cpp"
    blob: "eba2764918c84faf84d79da5546a1df8e25420a5"
    lines: "3135-3152"
    symbol: "Chainstate::ConnectTip"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/validation.cpp#L3135-L3152"
  - pin: "PIN-R4-net-node"
    path: "doc/p2mr-pqc.md"
    blob: "3b020bd70810c933a4b8315e2915e1bd0ffa10ea"
    lines: "206-210"
    symbol: "The Tripwire"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/doc/p2mr-pqc.md#L206-L210"
  - pin: "PIN-R4-net-node"
    path: "test/functional/feature_p2mr.py"
    blob: "3e9387acd9aec9119c7053ecd25b466d0b985882"
    lines: "560-643"
    symbol: "P2MRTest.test_tripwire"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L560-L643"
targets:
  - "SPC-net-node-p2mr-limits"
  - "SPC-net-node-p2mr-tripwire"
links:
  - type: "about"
    target: "SPC-net-node-p2mr-tripwire"
  - type: "about"
    target: "SPC-net-node-p2mr-limits"
  - type: "cites"
    target: "GRV-143183"
  - type: "cites"
    target: "GRV-142069"
prior_art: >-
  GRV-143183 established by reading that ConnectTip holds cs_main across the sweep and that
  BlockAssembler::CreateNewBlock takes cs_main first, and pointed the cluster Split cost at FND-002368;
  GRV-142069 established that the sweep runs in the tripping block's own ConnectTip and that later
  re-admissions pass through mempool acceptance. Neither asked whether the sweep is reached while the node is
  in initial block download, and neither ran the pinned test against a changed sweep. This finding adds the
  executed mutation result: the sweep has no initial-block-download guard, and adding one leaves the whole
  pinned functional test green. Searched the records for "tripwire mempool eviction test coverage",
  "initial block download tripwire" and "ConnectTip removeRecursive", and the pinned external note
  notes/000011-bitcoin-upgrade/03-tripwire.md and its appendix b-tripwire.md, which do not mention the mempool.
task: "TASK-973341"
lease: "LSE-298154"
claim: >-
  At shrincsnet/bitcoin-dev d8b78453361927175ce9c3c4465bd9294659f26a the Tripwire mempool sweep in
  src/validation.cpp L3135-3143 carries no initial-block-download guard, as doc/p2mr-pqc.md L208-210 requires
  without condition, but giving the sweep the same !IsInitialBlockDownload() guard that src/validation.cpp L3149
  carries passes every assertion of test/functional/feature_p2mr.py, contrary to that requirement being held by
  a test.
assumptions: >-
  The pinned node code is correct as written; the claim is about what the pinned tests hold it to. A node can be
  in initial block download with a non-empty mempool, because src/init.cpp L2128-2135 loads the persisted mempool
  in the import thread without consulting the sync state. The regtest nodes of feature_p2mr.py leave initial
  block download as soon as they generate blocks, which is why the mutated sweep still passes there.
evidence: >-
  bitcoind and bitcoin-cli were built from the pinned tree in a rootless container with no network, and
  test/functional/feature_p2mr.py was run against three versions of src/validation.cpp, each twice, the second
  time from a tree extracted anew from the pinned commit: the pinned text passes (evidence/clean_pin.out); the
  sweep's condition with the initial-block-download guard added at L3135 passes (evidence/ft_ibd.out,
  evidence/clean_ibd.out); and, as a control, the removeRecursive call at L3141 replaced by a no-op fails at
  feature_p2mr.py L603 (evidence/ft_nosweep.out, evidence/clean_nosweep.out). The mutation script is
  evidence/mutate.py.
---

## What the text says

The node documentation says that when the Tripwire trips, the mempool drops the transactions that may spend
through the ECC leaf version, and refuses new ones. It states this without condition: nothing limits the drop
to a node that has finished syncing.

## The issue

This is not about SHRINCS itself but about the node that implements it. The code that drops those
transactions runs when a block connects, and it is reached whatever the node's sync state, which matches the
documentation. The test that checks the drop only ever reaches it on a fully synced node. Giving the drop a
sync-state condition, the same condition the very next statement already carries, still passes every
assertion of the Tripwire test.

## Does it matter

The node is right today; the test does not hold it to the sentence above. A node restarted behind the tip
loads its saved mempool before it is synced, so it can hold such a spend when the tripping block arrives. A
later change that skips the drop while syncing would leave it there, and the suite would stay green.

## What would fix it

Add a case to the Tripwire test in which a node restarts with a saved mempool that holds a spend through the
ECC leaf version, is still syncing, connects the tripping block, and is then checked to have dropped that
spend and to refuse it again.

## Words I introduce

- **sync state**: whether the node still counts itself as catching up with the chain rather than following
  its tip, which the node reports and tests through one function.
- **saved mempool**: the mempool contents a node writes to disk on shutdown and loads again at startup.

## Method

- Claim: the Tripwire mempool sweep in `src/validation.cpp` is reached regardless of initial block download, and
  no pinned test fails if it is made conditional on it.
- Container: sr-task-973341, image bitcoin-core-dev
- Tests found: test/functional/feature_p2mr.py, src/test/p2mr_tests.cpp
- Tests run: test/functional/feature_p2mr.py: pass
- Tests run: test/functional/feature_p2mr.py (sweep made conditional on sync state, run 1): pass
- Tests run: test/functional/feature_p2mr.py (sweep made conditional on sync state, run 2, clean extract): pass
- Tests run: test/functional/feature_p2mr.py (removeRecursive call dropped, control, run 1): fail
- Tests run: test/functional/feature_p2mr.py (removeRecursive call dropped, control, run 2, clean extract): fail
- Repro: /work/repro/clean_ibd.out: the mutated sweep passes the whole pinned Tripwire test
- Repro: /work/repro/clean_nosweep.out: the control mutation fails it at feature_p2mr.py L603
- Root cause: src/validation.cpp:3135 opens the sweep on the marker coin alone, while src/validation.cpp:3149
  carries `!m_chainman.IsInitialBlockDownload()` for the signal that follows it; test/functional/feature_p2mr.py
  reaches the sweep only through `self.generate(...)` on a synced regtest node, so the sweep's independence from
  the sync state is never asserted.

## The detailed write-up

### The sweep and its neighbour

`Chainstate::ConnectTip` publishes the Tripwire marker into the in-memory UTXO view, removes the block's own
transactions from the mempool, and then, when the marker coin is unspent and its height equals the height of the
block being connected, collects every mempool entry for which `MaySpendP2MREccLeaf` holds and removes each one
with its descendants (`src/validation.cpp` L3135-L3143, blob `eba27649`). The condition names only the marker
coin and the height. Six lines further on, the notification that reports the removals is guarded by
`!m_chainman.IsInitialBlockDownload()`, with a comment saying so in as many words (L3148-L3150). The pinned code
is therefore correct against `doc/p2mr-pqc.md` L208-210: the drop happens whatever the sync state. What is
missing is any test that would notice if that stopped being true.

### What was executed

`bitcoind` and `bitcoin-cli` were built from the pinned tree
(`shrincsnet/bitcoin-dev` `d8b78453361927175ce9c3c4465bd9294659f26a`) inside a rootless container with no
network, and `test/functional/feature_p2mr.py` was run against three versions of `src/validation.cpp`:

1. the pinned text: the test passes (`evidence/clean_pin.out`);
2. with `&& !m_chainman.IsInitialBlockDownload()` added to the sweep's condition at L3135: the test passes,
   twice, the second time from a tree extracted anew from the pinned commit with only the mutation applied
   (`evidence/ft_ibd.out`, `evidence/clean_ibd.out`);
3. with the `m_mempool->removeRecursive(...)` call at L3141 replaced by a no-op, as a control: the test fails,
   twice, at `feature_p2mr.py` L603, where it asserts that the mempool holds only the PQC-leaf spend
   (`evidence/ft_nosweep.out`, `evidence/clean_nosweep.out`).

The control shows that the test does reach and check the sweep's effect; the mutation shows that it reaches it
only on a node that is not in initial block download, so the unconditional wording is not held to.

### Why a syncing node can hold such a spend

`src/init.cpp` L2128-L2135 (blob `f3b9ea17`) loads the persisted mempool in the import thread, after the block
import and the index start, and does not consult the sync state. A node restarted while behind the tip therefore
has its saved mempool back before it is synced, and `ConnectTip` for the tripping block can run with ECC-leaf
spends in it. That is the case the suggested test would cover.

### Scope

The pinned node code is right; the defect is in the pinned test coverage. Nothing here claims that a security
property of SHRINCS or of the node fails at the pinned commit. Severity is claimed at the `informational` row of
`policy/severity.yaml` (severity-4) as a test-coverage defect that leaves a specified requirement untested.
