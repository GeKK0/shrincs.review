---
id: "FND-239627"
type: "finding"
title: "No node test creates and spends a Tripwire output in the same block"
summary: "ConnectBlock reads the mutable per-block coins view inside the transaction loop after earlier transactions run UpdateCoins so intra-block Tripwire funding and spends trip it. Every node test confirms Tripwire outputs in a prior block first, leaving pre-block lookups uncaught."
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
task: "TASK-122074"
lease: "LSE-278384"
finding_type: "vector-gap"
claimed_severity: "informational"
severity_argument: "Matches the informational row of policy/severity.yaml (severity-4): a concrete test-coverage defect in the pinned baseline implementation where Chainstate::ConnectBlock enforces intra-block Tripwire detection via the mutable per-block coins view updated after each transaction, but zero unit or functional tests fund and spend a Tripwire output in the same block, leaving consensus-breaking mutations (reading CoinsTip() or hoisting the Tripwire scan before the transaction loop) completely undetected by the test suite. Same severity tier as accepted test-coverage findings FND-028077, FND-030874, FND-035161, FND-207424, and FND-236435."
claim: "In shrincsnet/bitcoin-dev at commit d8b78453361927175ce9c3c4465bd9294659f26a (PIN-R4-net-node), Chainstate::ConnectBlock (src/validation.cpp:2556-2648) detects a Tripwire spend by reading view.AccessCoin(txin.prevout).out.scriptPubKey == tripwire_script (L2628-2635) inside the block.vtx loop before UpdateCoins (L2641), so a non-coinbase transaction creating a Tripwire output followed by a later transaction in the same block spending it trips the Tripwire and records GetP2MRTripwireMarker() at pindex->nHeight (L2643-2644). However, no unit test, functional test, or fuzz target in shrincsnet/bitcoin-dev creates and spends a Tripwire output within the same block: the only test that triggers the Tripwire in ConnectBlock (test/functional/feature_p2mr.py:574-592) always confirms the Tripwire funding transaction in a prior block (self.confirm() at L575) before mining the Tripwire spend in a subsequent block (L592). Replacing view.AccessCoin(txin.prevout) at src/validation.cpp:2630 with CoinsTip().AccessCoin(txin.prevout), or hoisting the Tripwire scan (L2628-2635) into a pre-loop pass before UpdateCoins runs, leaves 100% of shrincsnet/bitcoin-dev unit and functional tests passing while silently failing to trip the Tripwire on any valid block that funds and spends a Tripwire output in the same block."
targets:
  - "COD-net-node-tripwire-marker"
assumptions:
  - "Static read-only inspection of shrincsnet/bitcoin-dev at pinned commit d8b78453361927175ce9c3c4465bd9294659f26a (PIN-R4-net-node); no upstream C++ or test code was compiled or executed."
  - "Assessment covers all P2MR and Tripwire tests in the pinned repository: test/functional/feature_p2mr.py, src/test/p2mr_tests.cpp, src/test/transaction_tests.cpp, and test/functional/rpc_blockchain.py."
evidence: "Inspected shrincsnet/bitcoin-dev @ d8b78453361927175ce9c3c4465bd9294659f26a: src/validation.cpp (blob eba2764918c84faf84d79da5546a1df8e25420a5) L2253-2267, L2511-2518, L2556-2648, L3003-3009, L3090-3111, L4748-4820; src/validation.h (blob 9ea4b0da4d371ae797e88b19bd3b7d0bb3bca246) L77-78, L694-699, L789-790; doc/p2mr-pqc.md (blob 3b020bd70810c933a4b8315e2915e1bd0ffa10ea) L184-210; test/functional/feature_p2mr.py (blob 3e9387acd9aec9119c7053ecd25b466d0b985882) L145-195, L560-643; src/test/p2mr_tests.cpp (blob ca0e2ed550a0428f227bc8214aacd1a8085b41d5) L255-309; src/test/transaction_tests.cpp (blob 95c09c65e77876e811fead8877e0f140eeaaa24d) L1375-1394; and test/functional/rpc_blockchain.py L482-489. In feature_p2mr.py, test_tripwire calls self.fund([script, script] + ...) at L574 followed immediately by self.confirm() at L575, flushing the Tripwire outputs into CoinsTip() at block trip_height - 1 before spending tripwires[0] in a later block at L592. No other test in the repository spends a Tripwire output in ConnectBlock."
prior_art: "Checked /work/repo/findings/, /work/repo/graveyard/, open GitHub PRs, and MCP duplicate_check. GRV-100317 verified statically that ConnectBlock detects intra-block tx_i -> tx_j Tripwire funding-and-spend chains via UpdateCoins on view, without identifying or filing the missing test coverage. GRV-007320 answered TASK-122074's direct DisconnectBlock DIRTY/FRESH coins-cache question (verified independently in Detailed Analysis below). Sibling vector-gap findings on COD-net-node-tripwire-marker cover distinct branches: FND-028077 (DisconnectBlock keeping marker on later block), FND-030874 (pre-activation p2mr_active guard), FND-035161 (same-block 0xc4 spend placed after the Tripwire spend), FND-207424 (fScriptChecks=false path), and FND-236435 (P2SH/bare/non-v2 lookalike scripts). None covers intra-block Tripwire output creation and spend."
finder_confidence: 0.95
pins:
  - pin: "PIN-R4-net-node"
    path: "src/validation.cpp"
    blob: "eba2764918c84faf84d79da5546a1df8e25420a5"
    lines: "2556-2648"
    symbol: "Chainstate::ConnectBlock (transaction loop, view.AccessCoin Tripwire check, UpdateCoins, marker insertion)"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/validation.cpp#L2556-L2648"
  - pin: "PIN-R4-net-node"
    path: "src/validation.cpp"
    blob: "eba2764918c84faf84d79da5546a1df8e25420a5"
    lines: "3090-3111"
    symbol: "Chainstate::ConnectTip (per-block CoinsViewOverlay and post-ConnectBlock Flush to CoinsTip)"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/validation.cpp#L3090-L3111"
  - pin: "PIN-R4-net-node"
    path: "src/validation.cpp"
    blob: "eba2764918c84faf84d79da5546a1df8e25420a5"
    lines: "2253-2267"
    symbol: "Chainstate::DisconnectBlock and IsP2MRTripwireTripped"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/validation.cpp#L2253-L2267"
  - pin: "PIN-R4-net-node"
    path: "test/functional/feature_p2mr.py"
    blob: "3e9387acd9aec9119c7053ecd25b466d0b985882"
    lines: "560-601"
    symbol: "P2MRTest::test_tripwire (prior-block confirmation of Tripwire outputs before spend)"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L560-L601"
  - pin: "PIN-R4-net-node"
    path: "src/test/p2mr_tests.cpp"
    blob: "ca0e2ed550a0428f227bc8214aacd1a8085b41d5"
    lines: "255-309"
    symbol: "p2mr_tests::tripwire and may_spend_ecc_leaf"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/p2mr_tests.cpp#L255-L309"
  - pin: "PIN-R4-net-node"
    path: "doc/p2mr-pqc.md"
    blob: "3b020bd70810c933a4b8315e2915e1bd0ffa10ea"
    lines: "184-210"
    symbol: "The Tripwire"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/doc/p2mr-pqc.md#L184-L210"
evidence_receipts:
  - claim: "ConnectBlock checks view.AccessCoin(txin.prevout).out.scriptPubKey == tripwire_script inside the block.vtx loop after earlier transactions execute UpdateCoins on view."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Static source reading only; no C++ compilation or regtest execution."
  - claim: "feature_p2mr.py test_tripwire calls self.fund([script, script] + ...) at line 574 and self.confirm() at line 575, confirming the Tripwire outputs in a prior block before mining the Tripwire spend at line 592."
    pin_index: 3
    method: "source"
    result: "supports"
    limitations: "Static inspection of test/functional/feature_p2mr.py and all other test files mentioning P2MR or Tripwire."
  - claim: "p2mr_tests.cpp unit tests check key derivation, script construction, marker outpoint, and MaySpendP2MREccLeaf only, never calling ConnectBlock."
    pin_index: 4
    method: "source"
    result: "supports"
    limitations: "Static inspection of src/test/p2mr_tests.cpp only."
links:
  - type: "about"
    target: "COD-net-node-tripwire-marker"
  - type: "cites"
    target: "GRV-100317"
    note: "Verified statically that ConnectBlock detects intra-block tx_i -> tx_j Tripwire funding-and-spend chains via UpdateCoins on view; this finding identifies the untested mutation gap in the node test suite."
  - type: "cites"
    target: "GRV-007320"
    note: "Verified that DisconnectBlock removes the Tripwire marker via SpendCoin with standard DIRTY/FRESH coins-cache semantics across FlushStateToDisk; confirmed independently in Detailed Analysis."
  - type: "cites"
    target: "FND-035161"
    note: "Accepted vector-gap finding covering same-block 0xc4 spends placed after the Tripwire spend; this finding covers the distinct intra-block Tripwire funding-and-spend dependency on view vs CoinsTip and UpdateCoins loop ordering."
  - type: "cites"
    target: "FND-028077"
    note: "Accepted vector-gap finding covering DisconnectBlock retaining the marker on a later block; distinct from intra-block ConnectBlock UTXO visibility."
  - type: "cites"
    target: "FND-236435"
    note: "Vector-gap finding covering P2SH/bare/non-v2 lookalike scripts against the exact equality check at src/validation.cpp:2630; this finding covers the distinct UTXO-source and loop-ordering requirement for intra-block funding and spending."
follow_ups: []
---

## What the text says

In `shrincsnet/bitcoin-dev`, `doc/p2mr-pqc.md` (lines 196-199) specifies that once P2MR is active, any block spending an output with the Tripwire script trips the Tripwire and disables the ECC leaf version in every later block. `Chainstate::ConnectBlock` (`src/validation.cpp`, lines 2556-2648) processes each transaction against a mutable per-block coins view updated by `UpdateCoins` (line 2641), checking `view.AccessCoin(txin.prevout)` (lines 2628-2635) so a Tripwire output created and spent in the same block still trips it.

## The issue

This finding is about the P2MR Tripwire in the node that deploys SHRINCS, not about SHRINCS itself. No unit or functional test in `shrincsnet/bitcoin-dev` funds and spends a Tripwire output in the same block. The only test triggering the Tripwire in `ConnectBlock` (`test/functional/feature_p2mr.py`, lines 574-592) always confirms the funding transaction in an earlier block before spending it.

## Does it matter

The pinned code handles intra-block funding and spending correctly. Because no test exercises it, a refactor that reads the pre-block UTXO set (`CoinsTip()`) instead of `view`, or moves the scan before the `UpdateCoins` loop, passes every test while silently failing to trip the Tripwire on intra-block funding-and-spend blocks, causing a consensus split.

## What would fix it

In `test/functional/feature_p2mr.py` (`test_tripwire`, lines 560-642), mine a funding transaction paying to the Tripwire script together with its child spending transaction in one block (rolling back all nodes via `invalidateblock` if placed before the existing sequence), and assert `getp2mrtripwireinfo()["tripped"]` becomes `True`.

## Words I introduce

- **intra-block funding-and-spend chain**: two non-coinbase transactions in the same block where the earlier transaction creates an output paying to the Tripwire script and the later transaction spends that output, so the spent coin exists only in the per-block coins view (`view`) and not in the pre-block UTXO set (`CoinsTip()`).
- **pre-block UTXO snapshot**: the chainstate coins cache (`CoinsTip()`) as it stands at the previous block tip before `ConnectTip` flushes the current block's `CoinsViewOverlay`.

---

## Detailed Analysis

### 1. Direct Verification of `TASK-122074` (`DisconnectBlock` Marker Removal and Persistent Coins Flush)

Independently verified `TASK-122074`'s direct question at `PIN-R4-net-node` (`shrincsnet/bitcoin-dev` commit `d8b78453361927175ce9c3c4465bd9294659f26a`):

- **`DisconnectBlock` removal (`src/validation.cpp:2253-2256`):**
  ```cpp
  if (const Coin& marker{view.AccessCoin(GetP2MRTripwireMarker())}; !marker.IsSpent() && marker.nHeight == static_cast<uint32_t>(pindex->nHeight)) {
      view.SpendCoin(GetP2MRTripwireMarker());
  }
  ```
- **Cache-flag and flush semantics (`src/coins.cpp:144-166, 201-293` and `src/txdb.cpp:135-175`, cited in prose since neither file is in `PIN-R4-net-node` `paths:`):**
  1. `ConnectBlock` (`src/validation.cpp:2644`) adds the marker with `Coin{CTxOut{0, CScript{} << OP_FALSE}, pindex->nHeight, false}` and `possible_overwrite=false`. Since `OP_FALSE` (`0x00`) is not `IsUnspendable()`, `AddCoin` (`src/coins.cpp:80-114`) stores it as a normal coin.
  2. When `DisconnectTip` (`src/validation.cpp:3003-3009`) calls `DisconnectBlock` on a local `CCoinsViewCache` backed by `CoinsTip()` and then `view.Flush()`, `SpendCoin` (`src/coins.cpp:158-163`) marks the fetched entry spent and `DIRTY` (not `FRESH`).
  3. If the marker was never flushed to `CoinsDB` (`FRESH` in `CoinsTip()`), `CCoinsViewCache::BatchWrite` (`src/coins.cpp:241-246`) erases it from `CoinsTip()` outright, and `CoinsDB` never contained it.
  4. If the marker was already flushed to `CoinsDB` (clean or uncached in `CoinsTip()`), `BatchWrite` (`src/coins.cpp:208-230, 247-266`) records a `DIRTY`, spent, non-`FRESH` entry in `CoinsTip()`. The next `FlushStateToDisk` (`CoinsTip().Flush()` or `Sync()`, `src/validation.cpp:2861`) calls `CCoinsViewDB::BatchWrite` (`src/txdb.cpp:166-175`), which executes `batch.Erase(entry)` (`L169-170`) for every `DIRTY` spent entry, removing the marker from persistent `CoinsDB` so a restart after disconnect + flush is untripped.
  5. Note that `test/functional/feature_p2mr.py:622-634` already exercises the flushed-then-disconnected `CoinsDB` erase path: `restart_node(0)` (`L622`) persists the marker to `CoinsDB`, `invalidateblock(trip_hash)` (`L630`) disconnects it, and `gettxoutsetinfo()` (`L633`) calls `ForceFlushStateToDisk(/*wipe_cache=*/false)` (`src/rpc/blockchain.cpp:1117`, blob `4a38e208`) before scanning `CoinsDB` and asserting `txouts == utxos_before`. This confirms `GRV-007320`'s conclusion with no defect in `DisconnectBlock`'s coins-cache deletion mechanics.

### 2. Intra-Block Tripwire Visibility in `Chainstate::ConnectBlock`

In `src/validation.cpp` (`PIN-R4-net-node`, blob `eba2764918c84faf84d79da5546a1df8e25420a5`):

- `ConnectTip` (`L3090-3111`) allocates a per-block `CoinsViewOverlay& view{*m_coins_views->m_connect_block_view}` backed by `CoinsTip()`, calls `ConnectBlock(*block_to_connect, state, pindexNew, view)` (`L3093`, which accepts `CCoinsViewCache& view`), and flushes `view` into `CoinsTip()` only after `ConnectBlock` returns `true` (`L3110`).
- Inside `ConnectBlock`, the main loop `for (unsigned int i = 0; i < block.vtx.size(); i++)` (`L2556-2642`) processes transactions in block order:
  - For each non-coinbase transaction `tx`, `Consensus::CheckTxInputs(tx, tx_state, view, pindex->nHeight, txfee)` (`L2567`) validates inputs against `view`, which already contains outputs written by earlier transactions `0..i-1` in the same block.
  - At `L2628-2635`, before `UpdateCoins`, `ConnectBlock` scans each input of `tx`:
    ```cpp
    if (p2mr_active && !tripwire_tripped && !trips_tripwire && !tx.IsCoinBase()) {
        for (const CTxIn& txin : tx.vin) {
            if (view.AccessCoin(txin.prevout).out.scriptPubKey == tripwire_script) {
                trips_tripwire = true;
                break;
            }
        }
    }
    ```
  - At `L2641`, `UpdateCoins(tx, view, i == 0 ? undoDummy : blockundo.vtxundo.back(), pindex->nHeight)` spends `tx`'s inputs and inserts `tx`'s outputs into `view`.
  - After the loop (`L2643-2644`), if `trips_tripwire && state.IsValid()`, `ConnectBlock` inserts `GetP2MRTripwireMarker()` at `pindex->nHeight`.
- Consequently, if non-coinbase `tx_i` (`i >= 1`) creates an output with `tripwire_script` and a later transaction `tx_j` (`j > i`) in the same block spends it, `tx_i`'s output is absent from `CoinsTip()` throughout `ConnectBlock` and present only in `view` after iteration `i`'s `UpdateCoins` (as previously verified statically in `GRV-100317`).

### 3. Audit of Test Coverage Across All `shrincsnet/bitcoin-dev` Tests

Inspecting every file in `shrincsnet/bitcoin-dev` @ `d8b78453` mentioning `p2mr` or `tripwire`:

1. **`test/functional/feature_p2mr.py` (blob `3e9387acd9aec9119c7053ecd25b466d0b985882`)** is the sole test in the repository that activates P2MR (`-testactivationheight=p2mr@120`, `L151`) and connects a block spending a Tripwire output:
   - In `test_tripwire()` (`L560-642`):
     - `L574`: `funded = self.fund([script, script] + [self.tree.scriptPubKey] * 8)` broadcasts one funding transaction paying to two Tripwire outputs and eight P2MR tree outputs.
     - `L575`: `self.confirm()` (`L192-194`, `self.generate(self.nodes[0], 1, ...)`) mines that funding transaction into block `trip_height - 1` and flushes it into `CoinsTip()` on all nodes.
     - `L590-592`: `trip = self.spend(*tripwires[0], leaf, tripwire_case)` and `self.mine([in_block, trip])` spend the already-confirmed `tripwires[0]` output in block `trip_height`.
   - No other method in `feature_p2mr.py` creates or spends a Tripwire output.
2. **`src/test/p2mr_tests.cpp` (blob `ca0e2ed550a0428f227bc8214aacd1a8085b41d5`, `L255-309`):** `tripwire` and `may_spend_ecc_leaf` test `P2MR_TRIPWIRE_NUMS_KEY`, `GetP2MRTripwireScript`, default `p2mr_tripwire_script`, `GetP2MRTripwireMarker`, and `MaySpendP2MREccLeaf` in isolation; neither calls `ConnectBlock`.
3. **`src/test/transaction_tests.cpp` (`L1375-1394`) and `test/functional/rpc_blockchain.py` (`L482-489`):** neither activates P2MR or spends a Tripwire output.
4. **Fuzz targets (`src/test/fuzz/`):** no fuzz target activates P2MR (`P2MRHeight` remains `INT_MAX`).

### 4. Concrete Mutation Blindness

Because every Tripwire spend exercised by the test suite spends an output already confirmed in an earlier block (present in `CoinsTip()` before `ConnectBlock` begins), both of the following consensus-breaking mutations to `src/validation.cpp` pass 100% of `shrincsnet/bitcoin-dev` unit and functional tests:

1. **Reading `CoinsTip()` instead of `view` (`src/validation.cpp:2630`):**
   Replacing `view.AccessCoin(txin.prevout).out.scriptPubKey == tripwire_script` with `CoinsTip().AccessCoin(txin.prevout).out.scriptPubKey == tripwire_script` (`Chainstate::ConnectBlock` at `src/validation.h:789-790` and `Chainstate::CoinsTip()` at `src/validation.h:694-699` are both non-const members with `EXCLUSIVE_LOCKS_REQUIRED(cs_main)`). In `feature_p2mr.py`, `tripwires[0]` is already in `CoinsTip()` at `L592` (and `restart_node(0)` at `L622` runs `VerifyDB` at `DEFAULT_CHECKLEVEL = 3`, `src/validation.h:78`, which disconnects blocks without calling `ConnectBlock`, and `reconsiderblock` at `L635` reconnects `trip_hash` with `tripwires[0]` again present in `CoinsTip()` at `trip_height - 1`). Thus every test stays green, yet any valid block that both funds and spends a Tripwire output fails to find the coin in `CoinsTip()`, leaves `trips_tripwire == false`, and diverges from consensus on the next block containing a `0xc4` ECC spend.
2. **Hoisting the Tripwire input scan before the transaction loop (`src/validation.cpp:2556`):**
   Moving the `L2628-2635` Tripwire scan out of the `block.vtx` loop into a pre-loop pass over `block.vtx` before any `UpdateCoins` call runs (mirroring the existing pre-loop `block.vtx` pass at `src/validation.cpp:2492-2501`). On `feature_p2mr.py`, `view` already sees the confirmed `tripwires[0]` output from `CoinsTip()` before iteration 0 (even under `VerifyDB` level 4), so all tests pass completely, while any intra-block funding-and-spend chain reads `coinEmpty` (`IsSpent() == true`, empty `scriptPubKey`) for `tx_j`'s input and silently fails to trip the Tripwire.

### 5. Relation to Prior Work

- `GRV-100317` verified statically that `ConnectBlock` handles intra-block `tx_i -> tx_j` Tripwire funding and spending correctly via `UpdateCoins` on `view`, without raising or filing the test-suite coverage gap.
- `GRV-007320` verified `DisconnectBlock`'s `SpendCoin` `DIRTY`/`FRESH` cache behavior across `FlushStateToDisk` (directly addressing `TASK-122074`).
- Accepted sibling `vector-gap` findings on `COD-net-node-tripwire-marker` cover distinct branches: `FND-028077` (`DisconnectBlock` keeping the marker when disconnecting a later block), `FND-030874` (`p2mr_active` guard before activation), `FND-035161` (same-block `0xc4` spend ordered after the Tripwire spend), `FND-207424` (`fScriptChecks == false` path), and `FND-236435` (P2SH/bare/non-v2 lookalike scripts against exact `scriptPubKey` equality). None covers intra-block Tripwire output creation and spending.

### 6. Recommended Test Addition

In `test/functional/feature_p2mr.py` (`test_tripwire`), either as a dedicated subtest or before `L574` with rollback on all nodes:
1. Construct `tx_fund`: a non-coinbase transaction paying `AMOUNT` to `script` (the Tripwire script), NOT confirmed via `self.confirm()` first.
2. Construct `tx_trip`: `self.spend(COutPoint(tx_fund.txid_int, vout_idx), tx_fund.vout[vout_idx], leaf, tripwire_case)`.
3. Mine both together in a single block with `self.mine([tx_fund, tx_trip])`, assert `node.getp2mrtripwireinfo()["tripped"] == True` and `height == node.getblockcount()`, and assert that a subsequent `0xc4` ECC-leaf spend is rejected with `ERR_ECC_DISABLED`.
4. If run before the existing `test_tripwire` sequence, call `n.invalidateblock(block_hash)` on every node in `self.nodes` (since `self.mine` calls `sync_blocks` across all three nodes) before proceeding.

### 7. Adversarial Skeptic Check

A fresh-context adversarial finding skeptic (`gemini-4-neon-high`) checked all pinned lines, blob hashes, `CoinsTip()` callability inside `Chainstate::ConnectBlock`, mutation blindness across `feature_p2mr.py` and `p2mr_tests.cpp`, duplicate overlap across `/work/repo/findings/`, and `severity-4` calibration. It returned `PASS` and flagged three precision improvements that were verified against source and applied: tightening `src/coins.cpp` line ranges in §1 (`201-293` and `208-230, 247-266`), specifying `CCoinsViewCache` for `ConnectBlock`'s `view` parameter and `L184-210` for `doc/p2mr-pqc.md`, and rolling back all nodes via `invalidateblock` if the recommended test runs before the existing `test_tripwire` flow.
