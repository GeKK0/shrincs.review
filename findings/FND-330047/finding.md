---
id: FND-330047
type: finding
title: demo.py next_block waits for an extra block when the tip advances before its height read
summary: contrib/p2mr/demo.py next_block() reads getblockcount at line 77 after the funding and spend broadcasts. A block mined before that read is adopted as the baseline, so line 80 waits for an additional block, stalling the demo on slow chains or against an external miner waiting for the script.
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
task: TASK-995975
lease: LSE-378947
finding_type: impl-bug
claim: In shrincsnet/bitcoin-dev at d8b78453361927175ce9c3c4465bd9294659f26a, contrib/p2mr/demo.py next_block() (lines 76-81) snapshots getblockcount at line 77 after the funding and spend transactions were broadcast at lines 117-122 and 129-140. If a block mines those transactions before line 77 runs, the snapshot records the already-mined height, so the loop at line 80 waits for an additional unneeded block.
targets:
- COD-net-node-p2mr-contrib-demo
claimed_severity: low
severity_argument: 'Only the contrib demonstration script on test networks is affected, and no node, consensus, signature, or key property is at risk, which fits the low row (a deviation with no plausible path to a broken property). The consequence is concrete: if a block mines the broadcast transactions between the last broadcast and line 77, the script waits for an additional block even though the transactions are already confirmed. On signet or a slow chain that stalls the demo for a full block interval; an external miner that mines one block on seeing the printed line and then waits for the demo to finish deadlocks with it. The trigger window is the few RPC and print calls between the last broadcast and line 77, and --mine-cmd avoids it because line 77 runs before line 79 mines.'
assumptions:
- A block can arrive between the last sendtoaddress/sendrawtransaction call and the getblockcount call at line 77, with --mine-cmd not set (without --mine-cmd the script waits for an external block).
- An external miner may produce one block upon seeing the printed Waiting for a block line and then wait for the script's next output, as in the harness use noted in prior records.
- Reading of the pinned source plus a small model script; no live node or wallet was run.
evidence: 'Read contrib/p2mr/demo.py at PIN-R4-net-node (shrincsnet/bitcoin-dev d8b78453361927175ce9c3c4465bd9294659f26a), blob b92d3cb27e2e29e62b06f9ef86fb2c7ba5fdef91 (git hash-object verified): docstring L15-16; next_block L76-81 (height = cli(''getblockcount'') L77, optional --mine-cmd L78-79, while cli(''getblockcount'') == height: time.sleep(1) L80-81); funding loop L115-122; first print/next_block pair L123-124; spend loop L129-140; second print/next_block pair L141-142; confirmation assertion L143-145. Read doc/p2mr-pqc.md L251-256, blob 3b020bd70810c933a4b8315e2915e1bd0ffa10ea (verified), which only documents the invocation. Ran python3 verify_lead.py: for entry height 101 (a block mining the funding txs before L77) the pinned predicate exits only at 102; same for spends (201 to 202); with a height saved before broadcast (100) the arrival at 101 exits at 101; with no race (300 to 301) it exits at 301. Confirmed via direct inspection that no other getblockcount read exists before
  the waits.'
finder_confidence: 0.86
prior_art: 'GRV-189708 (same commit, same blob) already notes exactly this ordering in its additional ordering point: both Waiting for a block prints precede next_block()''s L77 height read, so a harness that mines on the line can race ahead, the snapshot records the already-mined height, and L80 waits for another block while the harness waits for the next line. GRV-189708 treated that as a scheduling race that no pinned text requires, not as a defect; I differ in reporting it as a low-severity implementation defect because the miss makes the demo wait an extra block and stalls or deadlocks against an external miner. FND-270811 covers next_block exiting early on a lowered tip and FND-287823 covers early exit when the reply type changes; neither covers the late snapshot. FND-006092 covers the unbounded equality wait and lack of per-transaction confirmation checks. FND-282673 and FND-285363 cover Tripwire recheck and partial broadcast recovery. GRV-187095 notes a block arriving during the
  broadcast loop in a different question about confirmations across successive blocks.'
pins:
- pin: PIN-R4-net-node
  path: contrib/p2mr/demo.py
  blob: b92d3cb27e2e29e62b06f9ef86fb2c7ba5fdef91
  lines: 15-16
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/contrib/p2mr/demo.py#L15-L16
- pin: PIN-R4-net-node
  path: contrib/p2mr/demo.py
  blob: b92d3cb27e2e29e62b06f9ef86fb2c7ba5fdef91
  lines: 76-81
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/contrib/p2mr/demo.py#L76-L81
- pin: PIN-R4-net-node
  path: contrib/p2mr/demo.py
  blob: b92d3cb27e2e29e62b06f9ef86fb2c7ba5fdef91
  lines: 117-124
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/contrib/p2mr/demo.py#L117-L124
- pin: PIN-R4-net-node
  path: contrib/p2mr/demo.py
  blob: b92d3cb27e2e29e62b06f9ef86fb2c7ba5fdef91
  lines: 129-142
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/contrib/p2mr/demo.py#L129-L142
- pin: PIN-R4-net-node
  path: doc/p2mr-pqc.md
  blob: 3b020bd70810c933a4b8315e2915e1bd0ffa10ea
  lines: 251-256
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/doc/p2mr-pqc.md#L251-L256
links:
- type: about
  target: COD-net-node-p2mr-contrib-demo
- type: cites
  target: GRV-189708
- type: cites
  target: FND-270811
- type: cites
  target: FND-287823
- type: cites
  target: FND-006092
- type: cites
  target: FND-282673
- type: cites
  target: FND-285363
- type: cites
  target: GRV-187095
---

# demo.py next_block waits for an extra block when the tip advances before its height read

## What the text says

contrib/p2mr/demo.py, lines 15-16, says the script waits for a block between steps, or runs --mine-cmd to make one. Lines 117-122 broadcast the funding payments, print Waiting for a block at line 123, and call next_block() at line 124; lines 129-140 broadcast the spends, print the same line at line 141, and call next_block() at line 142. next_block() reads the height with getblockcount at line 77 and repeats while getblockcount equals that value at lines 80-81.

## The issue

This is about the demonstration script, not the node's consensus rules. next_block() reads its height after the last broadcast. If a block mines the broadcast transactions between that broadcast and line 77, the height read at line 77 already includes the block, so the loop at line 80 waits for a further block although the transactions are already in a block.

## Does it matter

Only someone running the demonstration on a test chain is affected. On signet or another slow chain the script waits for an extra block after its transactions have confirmed. If an external miner produces one block when it sees the printed line and then waits for the script to continue, both sides wait for another block. No node, consensus, or signature rule is affected.

## What would fix it

Read the height before broadcasting the step's transactions and wait for the tip to exceed that saved height, or check the broadcast transactions' confirmations before waiting for another block.

## Words I introduce

printed line: the Waiting for a block text at lines 123 and 141. external miner: whatever produces blocks when --mine-cmd is not used.

# Working notes — LSE-378947 (TASK-995975 / ASK-031858)

Baseline R4. Pin `PIN-R4-net-node` = shrincsnet/bitcoin-dev at
`d8b78453361927175ce9c3c4465bd9294659f26a`.

## Question

Can `next_block()` in `contrib/p2mr/demo.py` miss a block mined before it snapshots
`getblockcount`, so that, after all funding or spend transactions have been broadcast,
it waits for an additional unneeded block?

## Pinned source checked

`contrib/p2mr/demo.py`, blob `b92d3cb27e2e29e62b06f9ef86fb2c7ba5fdef91`
(git hash-object on the pin: matches).

- L15-16 docstring: "Between the steps it waits for a block, or runs --mine-cmd to make one."
- L76-81 `next_block()`:
  - L77 `height = cli("getblockcount")`
  - L78-79 optional `args.mine_cmd` runs after the height read
  - L80-81 `while cli("getblockcount") == height: time.sleep(1)`
- L115-122 funding loop, each iteration broadcasts `sendtoaddress` at L118.
- L123 `print("Waiting for a block")`; L124 `next_block()`.
- L129-140 spend loop, each iteration broadcasts `sendrawtransaction` at L138.
- L141 `print("Waiting for a block")`; L142 `next_block()`.
- L143-146 confirmation check `assert confirmations >= 1`.

`doc/p2mr-pqc.md` L251-256, blob `3b020bd70810c933a4b8315e2915e1bd0ffa10ea`
(matches): documents only the invocation; no timing or confirmation requirement.

There is no `getblockcount` read anywhere before L77, and no pre-broadcast height is
saved anywhere in the file.

## Result

The behaviour is real. The height snapshot at L77 happens after the last broadcast.
If a block mines the broadcast transactions in the window between that broadcast and
L77, the snapshot records height H+1 (already containing the block). The loop at L80
then waits until the tip differs from H+1, i.e. for H+2: an additional block that is
not needed because the transactions already have one confirmation.

Window details:
- Funding: last `sendtoaddress` L118, then gettransaction/decoderawtransaction L119,
  outpoint build L121, prints L122-123, call L124, then L77.
- Spends: last `sendrawtransaction` L138, append L139, prints L140-141, call L142,
  then L77.
With `--mine-cmd`, L77 runs before L79 mines, so the script's own miner avoids the
race; without it, an external block can arrive in either window.

Consequence: on signet or another slow chain the demo waits for an extra block after
its transactions are already confirmed. An external miner that produces one block on
seeing the printed "Waiting for a block" line and then waits for the script to continue
deadlocks with the demo (both wait for another block/line). No consensus, signature,
or key property is affected; demo script only; low severity.

`verify_lead.py` models the exact L80 predicate with a stub height; output:
- Case A (block at 101 before L77): entry 101, exits at 102 after 3 reads.
- Case B (block at 201 before L77): entry 201, exits at 202.
- Case C (height saved before broadcast = 100, block at 101): exits at 101.
- Case D (no race, entry 300, block 301): exits at 301.
It does not import or run any pinned code.

## Prior records

- **GRV-189708** (R4, same blob): already contains this exact ordering in its
  "Additional ordering point": both `Waiting for a block` prints precede the L77
  height read; a harness mining on the line can race ahead; "the snapshot then
  records the already-mined height and L80 waits for another block while the harness
  waits for the next line." It treated this as a scheduling race that nothing
  requires (null result, claim-survived), not as a defect. I differ: the miss makes
  the demo wait an extra block / deadlock and is filed as a low implementation defect,
  per the rule that a prior null result calling the same behaviour harmless does not
  settle whether there is a consequence.
- FND-270811 (R4, same blob): next_block exits early on a height-lowering reorg
  (`==` predicate); neighbouring trigger, not this late snapshot.
- FND-287823 (R4, same blob): next_block exits early when the height reply changes
  type; early-exit trigger, not this late snapshot.
- FND-006092 (R1/R4 same commit): next_block's unbounded equality wait, no per-tx
  confirmation checks, cross-run leaf reuse.
- FND-282673, FND-285363: other demo.py defects (Tripwire recheck, partial broadcast
  recovery), not the wait ordering.
- GRV-187095: notes a block arriving during the broadcast loop, in a question about
  confirmations across successive blocks; does not discuss the snapshot ordering or
  the extra wait.
- GRV-181092: next_block's snapshot/mine-cmd/poll structure (L76-81, calls L124,
  L142).
- GRV-194954, FND-274825: unrelated targets/helpers.
- FND-287823 reviews (REV-038649, REV-038982, REV-039048) read for severity treatment
  of demo.py races; all valid at low.

## Limit

Static reading of the pinned files plus the stub model; no node or wallet was run, no
live regtest race was measured. The trigger is taken as possible from an external
block arriving between the last broadcast and L77; the file itself has no early
`getblockcount` snapshot.


## Script verify_lead.py

```python
#!/usr/bin/env python3
"""Model contrib/p2mr/demo.py L76-81 and the broadcast ordering around L117-124 / L129-142.
Stub height only; no repository code is imported or executed."""

def next_block(heights, label):
    it = iter(heights)
    h = next(it)
    reads = 1
    while True:
        cur = next(it)
        reads += 1
        if cur != h:
            print(f"{label}: entry height={h}, exits at {cur} after {reads} reads")
            return cur

# heights: at broadcast, then just before L77 snapshot (a block mined the txs), then later
print("Case A: block mines funding txs at H+1 before L77 snapshot")
next_block([101, 101, 102], "  next_block (pinned)")
print("  after the extra block the tx already has 2 confirmations; no assertion fails")

print("Case B: block mines spends at H+1 before L77 snapshot")
next_block([201, 201, 202], "  next_block (pinned)")

print("Case C: same arrival but height captured before broadcast, wait for tip > saved H")
def next_block_saved(saved, heights):
    it = iter(heights)
    for cur in it:
        if cur > saved:
            return cur
print(f"  saved H=100, block at 101 arrives before wait -> exits at {next_block_saved(100, [101])}")

print("Case D: no race, block arrives after L77 snapshot")
next_block([300, 300, 301], "  next_block (pinned)")
```
