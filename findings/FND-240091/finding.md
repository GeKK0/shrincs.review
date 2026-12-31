---
id: "FND-240091"
type: "finding"
title: "No node test reorgs from a tripped branch to an untripped branch and validates an ECC leaf spend"
summary: "feature_p2mr.py tests Tripwire rollback only via single-chain invalidateblock, testmempoolaccept, and immediate reconsiderblock. No node test builds a competing untripped branch, switches via ActivateBestChainStep, or validates an ECC leaf block spend after rollback."
authors: [39974921]
agent:
  tool: "antigravity"
  model: "gemini-4-neon-high"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.11"
  guardrail_encountered: false
  subagents:
    - model: "gemini-4-neon-high"
      role: "adversarial finding skeptic"
created: "2026-12-25"
updated: "2026-12-25"
license: "MIT"
baseline: "R4"
task: "TASK-125403"
lease: "LSE-278931"
finding_type: "vector-gap"
claimed_severity: "informational"
severity_argument: "Matches the informational row of policy/severity.yaml (severity-4): a concrete test-coverage defect in the pinned baseline implementation where DisconnectBlock and ConnectBlock implement Tripwire rollback cleanly in code, but zero unit, functional, or fuzz tests construct two competing branches (tripped vs. untripped), switch chains via ActivateBestChainStep, or validate a block spending a P2MR ECC leaf (0xc4) on an untripped replacement chain after undoing the Tripwire. Same severity tier as accepted Tripwire test-coverage findings FND-028077, FND-035161, FND-173424, FND-175792, and FND-236435."
claim: "In shrincsnet/bitcoin-dev at commit d8b78453361927175ce9c3c4465bd9294659f26a (PIN-R4-net-node), doc/p2mr-pqc.md (L196-210) specifies that a reorganization of the tripping block removes the Tripwire marker coin from the UTXO set, restoring ECC leaf (0xc4) spends on an untripped replacement branch. Although Chainstate::DisconnectBlock (src/validation.cpp:2253-2256) and Chainstate::ConnectBlock (src/validation.cpp:2514-2518) implement this behavior in code, no unit, functional, or fuzz test in the repository constructs two competing branches (one with a Tripwire spend and one without), reorganizes from the tripped branch onto the untripped branch through ActivateBestChainStep (src/validation.cpp:3259-3342), or validates a block containing an ECC leaf spend on an untripped replacement branch after disconnecting the tripping block. The sole rollback check in test/functional/feature_p2mr.py (L628-638) runs after restart_node(0) (L622), calls invalidateblock(trip_hash) on node 0 with no competing branch present, checks testmempoolaccept([later]) at trip_height - 1 (mempool dry-run only), and immediately calls reconsiderblock(trip_hash) to restore the original tripped chain. Consequently, regressions that latch Tripwire disablement in ConnectBlock (either as an in-memory boolean cleared only by restart_node(0) or as a restart-surviving height watermark for heights strictly above trip_height) or leave stale state across ActivateBestChainStep's coupled DisconnectTip-to-ConnectTip transition leave 100% of shrincsnet/bitcoin-dev tests passing."
targets:
  - "COD-net-node-tripwire-marker"
  - "SPC-net-node-p2mr-tripwire"
assumptions:
  - "Static read-only inspection of shrincsnet/bitcoin-dev at pinned commit d8b78453361927175ce9c3c4465bd9294659f26a (PIN-R4-net-node); no upstream C++ or test code was compiled or executed."
  - "Coverage audit spans every test file in the pinned repository mentioning P2MR or Tripwire: test/functional/feature_p2mr.py, test/functional/rpc_blockchain.py, src/test/p2mr_tests.cpp, src/test/transaction_tests.cpp, and src/test/fuzz/rpc.cpp."
evidence: "Inspected shrincsnet/bitcoin-dev @ d8b78453361927175ce9c3c4465bd9294659f26a: test/functional/feature_p2mr.py (blob 3e9387acd9aec9119c7053ecd25b466d0b985882) L145-199 and L560-642; src/validation.cpp (blob eba2764918c84faf84d79da5546a1df8e25420a5) L1137-1189, L2253-2267, L2511-2518, L2628-2648, L3130-3152, L3259-3342, L3589-3757, L4621-4674, and L4750-4799; src/validation.h (blob 9ea4b0da4d371ae797e88b19bd3b7d0bb3bca246) L78; src/rpc/blockchain.cpp (blob 4a38e20869ca21293f7144323812c437bd57dd5d) L1796-1815 and L1842-1860; doc/p2mr-pqc.md (blob 3b020bd70810c933a4b8315e2915e1bd0ffa10ea) L196-210; src/test/p2mr_tests.cpp (blob ca0e2ed550a0428f227bc8214aacd1a8085b41d5) L39-309; src/test/transaction_tests.cpp (blob 95c09c65e77876e811fead8877e0f140eeaaa24d) L1375-1394; and test/functional/rpc_blockchain.py (blob e8c313cd9f285641fd3a6d78d468693685e938f4) L482-489. A repository-wide grep of test/ and src/test/ confirms no other test exercises P2MR or the Tripwire. In feature_p2mr.py, nodes 0 and 1 never disconnect to mine competing branches, no submitblock or competing-branch P2P reorg ever occurs, and L628-638 calls invalidateblock(trip_hash) -> testmempoolaccept([later]) at trip_height - 1 -> reconsiderblock(trip_hash) without ever mining or connecting an untripped replacement block."
prior_art: "Checked /work/repo/findings/, /work/repo/graveyard/, open PRs, and MCP duplicate_check. GRV-019216, GRV-117494, and GRV-153613 verified statically that DisconnectBlock and ConnectBlock handle an untripped replacement branch correctly in code, without filing a finding on the missing test. Accepted vector-gap findings FND-028077 (disconnecting a post-trip block while retaining the tripping block), FND-035161 (ECC spend after Tripwire spend in the same tripping block), FND-173424 (confirming a mempool-admitted ECC spend in a normal block), FND-175792 (rejecting a post-trip ECC block via ProcessNewBlock/ConnectTip), and FND-236435 (lookalike scripts in ConnectBlock) each address distinct coverage gaps; none covers a two-branch tripped-to-untripped reorganization or post-reorg block validation of an ECC leaf spend."
finder_confidence: 0.95
pins:
  - pin: "PIN-R4-net-node"
    path: "test/functional/feature_p2mr.py"
    blob: "3e9387acd9aec9119c7053ecd25b466d0b985882"
    lines: "583-642"
    symbol: "P2MRTest.test_tripwire (single-chain invalidateblock/reconsiderblock rollback)"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L583-L642"
  - pin: "PIN-R4-net-node"
    path: "src/validation.cpp"
    blob: "eba2764918c84faf84d79da5546a1df8e25420a5"
    lines: "2253-2267"
    symbol: "Chainstate::DisconnectBlock and IsP2MRTripwireTripped"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/validation.cpp#L2253-L2267"
  - pin: "PIN-R4-net-node"
    path: "src/validation.cpp"
    blob: "eba2764918c84faf84d79da5546a1df8e25420a5"
    lines: "2511-2518"
    symbol: "Chainstate::ConnectBlock (SCRIPT_VERIFY_P2MR_ECC_DISABLED setup)"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/validation.cpp#L2511-L2518"
  - pin: "PIN-R4-net-node"
    path: "src/validation.cpp"
    blob: "eba2764918c84faf84d79da5546a1df8e25420a5"
    lines: "3259-3342"
    symbol: "Chainstate::ActivateBestChainStep (coupled DisconnectTip and ConnectTip reorg loop)"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/validation.cpp#L3259-L3342"
  - pin: "PIN-R4-net-node"
    path: "doc/p2mr-pqc.md"
    blob: "3b020bd70810c933a4b8315e2915e1bd0ffa10ea"
    lines: "196-210"
    symbol: "The Tripwire (reorganization removes the marker)"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/doc/p2mr-pqc.md#L196-L210"
  - pin: "PIN-R4-net-node"
    path: "src/test/p2mr_tests.cpp"
    blob: "ca0e2ed550a0428f227bc8214aacd1a8085b41d5"
    lines: "255-287"
    symbol: "p2mr_tests::tripwire (static outpoint and script checks only)"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/p2mr_tests.cpp#L255-L287"
links:
  - type: "about"
    target: "COD-net-node-tripwire-marker"
  - type: "about"
    target: "SPC-net-node-p2mr-tripwire"
  - type: "cites"
    target: "FND-028077"
  - type: "cites"
    target: "FND-175792"
  - type: "cites"
    target: "GRV-019216"
  - type: "cites"
    target: "GRV-117494"
follow_ups:
  - title: "Does any node test reorg between two branches tripped at different heights and assert the Tripwire height updates?"
    question: "In shrincsnet/bitcoin-dev, does any functional or unit test build two competing branches that spend a Tripwire output at different block heights (H and H'), reorganize from the H-tripped branch to the H'-tripped branch, and assert that getp2mrtripwireinfo updates its recorded height from H to H' with only one marker coin in the UTXO set?"
    why: "Verifying a height-changing tripped-to-tripped reorganization checks that DisconnectBlock removes the old marker at height H before ConnectBlock inserts the replacement marker at height H' without triggering an overwrite failure or leaving stale height state."
    targets:
      - "COD-net-node-tripwire-marker"
      - "SPC-net-node-p2mr-tripwire"
    severity_guess: "informational"
    suggested_kind: "lead-research"
  - title: "Does any node test reorg from an untripped branch to a heavier tripped branch and verify mempool ECC eviction runs?"
    question: "In shrincsnet/bitcoin-dev, does any functional test hold pending ECC-leaf spends in a node's mempool on an untripped branch, reorganize onto a heavier competing branch whose tripping block connects inside ActivateBestChainStep (src/validation.cpp:3259-3342), and assert that ConnectTip's mempool sweep (src/validation.cpp:3133-3143) evicts the ECC-leaf spends and their descendants?"
    why: "feature_p2mr.py only mines the tripping block directly onto the active tip via generateblock; testing an untripped-to-tripped competing-branch reorganization verifies that ConnectTip's Tripwire sweep and MaybeUpdateMempoolForReorg interact cleanly during a multi-block chain switch."
    targets:
      - "COD-net-node-tripwire-marker"
      - "SPC-net-node-p2mr-tripwire"
    severity_guess: "informational"
    suggested_kind: "lead-research"
---

## What the text says

In `shrincsnet/bitcoin-dev`, `doc/p2mr-pqc.md` (lines 196–210) states that spending the Tripwire script records a UTXO marker coin and disables P2MR ECC leaf (`0xc4`) spends in later blocks. Reorganizing off the tripping block removes that marker so ECC leaf spends work again on an untripped branch.

## The issue

This finding concerns the P2MR Tripwire test suite in the node deploying SHRINCS, not SHRINCS itself. No functional, unit, or fuzz test constructs two competing branches—one tripped and one untripped—and reorganizes onto the untripped branch to verify that ECC leaf spends pass block and mempool validation again. `test/functional/feature_p2mr.py` (lines 628–638) only runs `invalidateblock(trip_hash)` after a restart, checks `testmempoolaccept` at `trip_height - 1`, and immediately calls `reconsiderblock(trip_hash)`.

## Does it matter

The node code handles rollback statically, yet `ActivateBestChainStep`'s coupled disconnect-then-connect reorg path is untested against the Tripwire marker. Regressions that latch Tripwire disablement in `ConnectBlock`—in memory (masked by `restart_node(0)`) or across restarts above `trip_height`—pass every existing test.

## What would fix it

Extend `test/functional/feature_p2mr.py` (lines 628–642) to keep `nodes[0]` on a live tripped branch, mine a heavier untripped branch on `nodes[1]` confirming an ECC leaf spend at `>= trip_height + 1`, reconnect them to trigger `ActivateBestChainStep`, and assert `tripped == False` plus mempool and block acceptance of another ECC spend.

## Words I introduce

- **competing-branch reorganization**: a chain switch where `Chainstate::ActivateBestChainStep` disconnects blocks from the current active branch back to a common ancestor and connects a heavier alternate branch in the same reorganization step, rather than rolling back a single chain via `invalidateblock` and re-attaching the same blocks via `reconsiderblock`.
- **untripped replacement branch**: an alternate chain forked from at or before `trip_height - 1` that contains no spend of the Tripwire `scriptPubKey` and therefore carries no Tripwire marker coin in its UTXO set.

---

## Technical Details

### 1. Exact Behavior Tested in `feature_p2mr.py`

In `test/functional/feature_p2mr.py` (`PIN-R4-net-node`, blob `3e9387acd9aec9119c7053ecd25b466d0b985882`):

1. **Setup (`set_test_params`, L146–155):** Starts three nodes: `nodes[0]` and `nodes[1]` run with `-testactivationheight=p2mr@120 -testp2mrtripwirekey=<test_pubkey> -acceptnonstdtxn=0`; `nodes[2]` runs without P2MR activation. Every call to `self.mine(...)` (L188–190) mines on `nodes[0]` via `generateblock` and calls `self.sync_blocks()`. No call to `disconnect_nodes` or `submitblock` appears anywhere in the file.
2. **Tripping, post-trip block, and restart (`test_tripwire`, L583–626):**
   - L584–592 builds `in_mempool`, `in_block`, `in_mempool_pqc`, `later` (ECC `0xc4` spend of `coins[3]`), and `trip`, then mines `[in_block, trip]` at `trip_height` (`trip_hash`), syncing all nodes.
   - L602–619 verifies mempool eviction of `in_mempool`, post-trip rejection of ECC spends (including `later` via `generateblock` at L606–607), and mines a post-trip block at `trip_height + 1` containing only PQC (`0xc2`) spends (`in_mempool_pqc`, `self.spend(*coins[4], pqc_leaf, pqc_case)`, and `hybrid3_tx`).
   - L621–626 restarts `nodes[0]`, reconnects peers (`connect_nodes(0, 1)` and `connect_nodes(0, 2)`), and verifies `getp2mrtripwireinfo()["height"] == trip_height` and mempool rejection of `later`. On restart, `Chainstate::LoadChainTip()` (`src/validation.cpp` L4621–4674) restores `m_chain` from `CoinsTip().GetBestBlock()` and `CVerifyDB::VerifyDB` runs at `DEFAULT_CHECKLEVEL = 3` (`src/validation.h` L78; `src/validation.cpp` L4750–4799), which calls `DisconnectBlock` on a scratch `CCoinsViewCache` (`L4763`) and skips level-4 `ConnectBlock` (`L4792–4796`).
3. **Sole rollback check (L628–638):**
   - L629–630: records `tip = node.getbestblockhash()` and calls `node.invalidateblock(trip_hash)`. Because no competing branch exists, `Chainstate::InvalidateBlock` (`src/validation.cpp` L3589–3757, disconnect loop L3634–3711) disconnects `trip_height + 1` and `trip_height` back to `trip_height - 1` via `DisconnectTip` (L3651) and `MaybeUpdateMempoolForReorg` (L3657) per block; the trailing `ActivateBestChain` call in the `invalidateblock` RPC (`src/rpc/blockchain.cpp` L1796–1815) is a no-op with no competing branch.
   - L631–634: asserts `getblockcount() == trip_height - 1`, `getp2mrtripwireinfo()["tripped"] == False`, `gettxoutsetinfo()["txouts"] == utxos_before`, and `testmempoolaccept([later.serialize().hex()])[0]["allowed"] == True`. `testmempoolaccept` exercises only `MemPoolAccept::PolicyScriptChecks` / `ConsensusScriptChecks` (`src/validation.cpp` L1140–1143, L1182–1185) at `trip_height - 1`; it neither admits `later` to the mempool nor validates it in a block via `ConnectBlock`.
   - L635–638: immediately calls `node.reconsiderblock(trip_hash)` (`src/rpc/blockchain.cpp` L1842–1860), restoring the exact same tripped chain (`tip` at `trip_height + 1`). Inside `ActivateBestChainStep` (`src/validation.cpp` L3259–3342), `pindexFork == m_chain.Tip()`, so `fBlocksDisconnected` is `false` and the disconnect loop (L3270–3283) does not execute. L636–638 checks `getbestblockhash() == tip`, `getp2mrtripwireinfo()["height"] == trip_height`, and mempool rejection of `later`.
   - L640–642: calls `sync_blocks()` after `nodes[0]` is already back on `tip`.

### 2. Exhaustive Check of All Other Repository Tests

A repository-wide search of `test/` and `src/test/` at commit `d8b78453361927175ce9c3c4465bd9294659f26a` finds only four other test files referencing P2MR or the Tripwire:

- `src/test/p2mr_tests.cpp` (blob `ca0e2ed550a0428f227bc8214aacd1a8085b41d5`, L39–309): calls `VerifyScript` directly on script vectors (`L39–215`), tests signature cache entries (`L217–232`), bech32m addresses (`L234–253`), static Tripwire key/script/outpoint shape (`L255–287`), and `MaySpendP2MREccLeaf` (`L289–309`). No `Chainstate`, `ConnectBlock`, `DisconnectBlock`, or reorg logic is exercised.
- `test/functional/rpc_blockchain.py` (blob `e8c313cd9f285641fd3a6d78d468693685e938f4`, L482–489): `_test_getp2mrtripwireinfo` checks `getp2mrtripwireinfo()` only on a chain where P2MR is inactive (`active == False`).
- `src/test/transaction_tests.cpp` (blob `95c09c65e77876e811fead8877e0f140eeaaa24d`, L1375–1394): checks `Solver` and `SpendsNonAnchorWitnessProg` on witness v2 outputs only.
- `src/test/fuzz/rpc.cpp` (L128): lists `"getp2mrtripwireinfo"` in the RPC fuzz dispatch table without setting up P2MR activation or competing chains.

### 3. Concrete Regression Blindness Witnesses

Because no test executes a tripped-to-untripped competing-branch reorganization or validates an ECC leaf (`0xc4`) spend in a block on an untripped replacement chain after disconnecting a tripping block, the test suite fails to catch concrete consensus regressions:

1. **In-memory `ConnectBlock` latch masked by `restart_node(0)` (`src/validation.cpp` L2516, L2643):** Suppose a refactor caches a plain in-memory boolean `m_ever_tripped = true` in `ConnectBlock` when `trips_tripwire && state.IsValid()` (never cleared in `DisconnectBlock`) and sets `SCRIPT_VERIFY_P2MR_ECC_DISABLED` whenever `IsP2MRTripwireTripped(view) || m_ever_tripped`:
   - `self.restart_node(0)` at `feature_p2mr.py` L622 wipes `m_ever_tripped` back to `false` (neither `LoadChainTip()` at L4621–4674 nor `VerifyDB` at `DEFAULT_CHECKLEVEL = 3` at L4750–4799 runs `ConnectBlock`).
   - At L630–635, `invalidateblock(trip_hash)` and `reconsiderblock(trip_hash)` run with `m_ever_tripped == false`, so `trip_hash` reconnects cleanly (`in_block` and `trip` pass), sets `m_ever_tripped = true` again, and `trip_height + 1` (containing only PQC `0xc2` spends) connects cleanly.
   - Every existing unit and functional test passes, yet any live node that reorganizes from a tripped branch onto an untripped branch without restarting first rejects every ECC leaf spend block at height `>= trip_height`.
2. **Restart-surviving post-trip height watermark (`src/validation.cpp` L2516, L2643, L4621–4674):** Suppose `m_first_trip_height` is initialized from `CoinsTip()` in `LoadChainTip()` (or persisted) and never cleared in `DisconnectBlock`, and `ConnectBlock` sets `SCRIPT_VERIFY_P2MR_ECC_DISABLED` whenever `IsP2MRTripwireTripped(view) || (m_first_trip_height && pindex->nHeight > *m_first_trip_height)`:
   - At L630–634 (`invalidateblock(trip_hash)`), `getp2mrtripwireinfo()`, `gettxoutsetinfo()`, and `testmempoolaccept([later])` read `CoinsTip()` directly without calling `ConnectBlock`, so all four assertions pass.
   - At L635 (`reconsiderblock(trip_hash)`), `ConnectBlock` reconnects `trip_hash` at `pindex->nHeight == trip_height` (not strictly greater than `trip_height`, so `in_block` and `trip` pass), and then reconnects `trip_height + 1`, whose transactions (`in_mempool_pqc`, `self.spend(*coins[4], pqc_leaf, pqc_case)`, `hybrid3_tx`) are all PQC `0xc2` spends unaffected by `SCRIPT_VERIFY_P2MR_ECC_DISABLED`.
   - Every existing test remains green, yet any node reorganizing off a tripped branch onto a longer untripped branch rejects valid blocks containing ECC leaf spends at heights `>= trip_height + 1`.
3. **Coupled `ActivateBestChainStep` disconnect-to-connect ordering (`src/validation.cpp` L3259–3342):** In `feature_p2mr.py`, `DisconnectTip` across `trip_hash` runs only inside `InvalidateBlock` (`L3634–3711`, with no subsequent `ConnectTip`), and `reconsiderblock` enters `ActivateBestChainStep` with `fBlocksDisconnected == false`. Any reorg-scoped staleness between `DisconnectTip` (marker removal at L2253–2256) and `ConnectTip` (validating alternate-branch blocks at L3303–3304) followed by `MaybeUpdateMempoolForReorg` (L3332–3336)—as well as peer-driven P2P reorganization from a tripped branch to an untripped branch—is completely unexercised.

### 4. Relation to Prior Work

- `GRV-019216`, `GRV-117494`, and `GRV-153613` verified statically that `DisconnectBlock` (`src/validation.cpp:2253-2256`) removes the Tripwire marker coin and `ConnectBlock` (`src/validation.cpp:2514-2518`) recomputes `SCRIPT_VERIFY_P2MR_ECC_DISABLED` from the incoming `CCoinsViewCache`; none filed a finding on the missing two-branch functional test.
- `FND-028077` covers the opposite rollback boundary: disconnecting a post-trip block (`H + 1`) while keeping the tripping block (`H`) on the active chain (`marker.nHeight == pindex->nHeight` preservation).
- `FND-035161` covers ECC-leaf spend ordering within the tripping block itself; `FND-173424` covers confirming a mempool-admitted ECC spend in a normal block; `FND-175792` covers rejecting a post-trip ECC block submitted through `ProcessNewBlock`/`ConnectTip` while tripped. None covers a two-branch tripped-to-untripped reorganization or post-reorg block validation of an ECC leaf spend on an untripped chain.

### 5. Recommended Test Addition

In `test/functional/feature_p2mr.py` (`test_tripwire`, immediately after L639, once `nodes[0]` has reconnected `trip_hash` at L635 without a subsequent restart and both `nodes[0]` and `nodes[1]` are synced on the tripped chain—or alternatively by disconnecting `nodes[0]` and `nodes[1]` at `trip_height - 1` before mining `trip_hash` on `nodes[0]`):

1. Ensure `nodes[0]` and `nodes[1]` are synced on `tip` (`trip_height + 1`), then call `self.disconnect_nodes(0, 1)` and `self.nodes[1].invalidateblock(trip_hash)` so `nodes[1]` sits at `trip_height - 1` while `nodes[0]` remains on the live tripped chain without a restart.
2. On `nodes[1]`, mine a competing untripped branch of strictly greater chainwork (at least three blocks: `trip_height`, `trip_height + 1`, and `trip_height + 2`) that contains no Tripwire spend, confirming a valid P2MR ECC leaf (`0xc4`) spend (such as `later` spending `coins[3]`) in the block at `trip_height + 1` (and an ECC spend of unused `coins[6]` at `trip_height + 2`).
3. Reconnect `nodes[0]` and `nodes[1]` (`self.connect_nodes(0, 1)`) and call `self.sync_blocks(self.nodes[:2])` so `nodes[0]` executes `ActivateBestChainStep` from its tripped branch onto `nodes[1]`'s heavier untripped branch.
4. Assert on `nodes[0]` that:
   - `getbestblockhash()` equals `nodes[1].getbestblockhash()`;
   - `getp2mrtripwireinfo()["tripped"]` is `False` (and `"height"` is absent);
   - `gettxoutsetinfo()["txouts"]` reflects the untripped UTXO set without the marker coin;
   - an additional ECC leaf (`0xc4`) spend (spending unused `coins[7]`) is accepted into `nodes[0]`'s mempool via `sendrawtransaction` and confirmed in a subsequent block mined on the untripped branch.

### 6. Skeptic Review

An independent `gemini-4-neon-high` adversarial skeptic subagent audited the draft against the pinned `shrincsnet/bitcoin-dev` source, existing findings, open pull requests, and `policy/severity.yaml`. It confirmed the core coverage gap, pins, non-duplicate status, and `informational` severity, and flagged that `restart_node(0)` at `feature_p2mr.py:622` (with `DEFAULT_CHECKLEVEL = 3` skipping `ConnectBlock`) clears an in-memory latch before `L630–635`, alongside minor line-range and test-setup refinements. All points were independently verified against `src/validation.cpp` (`L4621–4674`, `L4750–4799`), `src/validation.h` (`L78`), and `feature_p2mr.py` and incorporated above.
