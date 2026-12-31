---
id: "FND-241416"
type: "finding"
title: "No node test spends a Tripwire output at a non-first input, leaving ConnectBlock's vin loop untested"
summary: "ConnectBlock scans every input of each non-coinbase transaction for a P2MR Tripwire spend, but every pinned Tripwire test transaction has one input (index 0). Mutating the loop to inspect only vin[0] leaves all tests passing while missing multi-input triggers."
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
task: "TASK-119274"
lease: "LSE-280416"
finding_type: "vector-gap"
claimed_severity: "informational"
severity_argument: "Matches the informational row of policy/severity.yaml (severity-4): a concrete, actionable test-coverage defect in the pinned baseline implementation. ConnectBlock itself correctly loops over every input in tx.vin, so there is no current runtime failure, but zero unit or functional tests connect a multi-input transaction whose Tripwire spend appears at input index 1 or later. A single-line regression restricting the scan to tx.vin[0] passes every pinned test while silently failing to record the Tripwire marker and causing a consensus split on subsequent 0xc4 spends. Same severity tier as accepted Tripwire test-coverage findings FND-028077, FND-030874, FND-035161, FND-207424, and FND-236435."
claim: "In shrincsnet/bitcoin-dev at commit d8b78453361927175ce9c3c4465bd9294659f26a (PIN-R4-net-node), Chainstate::ConnectBlock (src/validation.cpp:2628-2635) iterates over every CTxIn in tx.vin of each non-coinbase transaction to detect a spend of tripwire_script and set trips_tripwire = true. However, every Tripwire spend constructed or connected in the pinned test suite has strictly one input (index 0): test/functional/feature_p2mr.py Signer.sighash (L126-136) hardcodes input index 0 with a one-element spent-output list, P2MRTest.spend (L168-186) hardcodes a single-element tx.vin, P2MRTest.test_tripwire (L574-601) mines only one single-input Tripwire transaction, and neither src/test/p2mr_tests.cpp (L255-287) nor test/functional/rpc_blockchain.py (L482-490) calls ConnectBlock on a Tripwire spend. Mutating src/validation.cpp:2629-2634 to inspect only tx.vin[0] (for example, moving break out of the if block onto line 2633) leaves 100% of pinned unit and functional tests passing while failing to trip the Tripwire when a transaction spends a Tripwire output at vin[1] or later."
targets:
  - "COD-net-node-tripwire-marker"
assumptions:
  - "Static read-only inspection of shrincsnet/bitcoin-dev at pinned commit d8b78453361927175ce9c3c4465bd9294659f26a (PIN-R4-net-node); no upstream C++ or test code was compiled or executed."
  - "Assessment covers the entire P2MR and Tripwire test surface in the pinned repository: test/functional/feature_p2mr.py, src/test/p2mr_tests.cpp, src/test/data/p2mr_script_vectors.json, src/test/data/p2mr_hybrid_secp256k1_vectors.json, src/test/transaction_tests.cpp, and test/functional/rpc_blockchain.py."
evidence: "Inspected shrincsnet/bitcoin-dev @ d8b78453361927175ce9c3c4465bd9294659f26a: src/validation.cpp (blob eba2764918c84faf84d79da5546a1df8e25420a5) L2508-2518 and L2628-2648; test/functional/feature_p2mr.py (blob 3e9387acd9aec9119c7053ecd25b466d0b985882) L126-136, L168-186, and L560-643; src/test/p2mr_tests.cpp (blob ca0e2ed550a0428f227bc8214aacd1a8085b41d5) L61-214 and L255-309; test/functional/rpc_blockchain.py (blob e8c313cd9f285641fd3a6d78d468693685e938f4) L482-490; src/test/transaction_tests.cpp (blob 95c09c65e77876e811fead8877e0f140eeaaa24d) L1375-1382; doc/p2mr-pqc.md (blob 3b020bd70810c933a4b8315e2915e1bd0ffa10ea) L196-209. Every transaction builder in feature_p2mr.py (only P2MRTest.spend at L170-172) creates a one-element tx.vin list, and no unit test invokes ConnectBlock with a Tripwire spend."
prior_art: "Checked /work/repo/findings/, /work/repo/graveyard/, open PRs, and MCP duplicate_check (duplicate: false, max similarity 0.217). Also verified TASK-119274's direct question against src/rpc/blockchain.cpp (blob 4a38e20869ca21293f7144323812c437bd57dd5d) L3283-3536 and src/validation.cpp L2253-2256: the node's snapshot RPC prints no marker-retention text and retains the marker iff base height >= trip height, matching doc/p2mr-pqc.md L196-208 (the reversed caveat belonged to GRV-042337, already recorded in FND-131593 and GRV-153279). Prior multi-input vector-gap findings cover different functions and subsystems: FND-033493 and FND-173719 cover MaySpendP2MREccLeaf (src/script/p2mr.cpp L45-58) and ConnectTip mempool eviction (src/validation.cpp L3129-3143); FND-176552 covers VerifyWitnessProgram per-input ScriptExecutionData isolation (src/script/interpreter.cpp L2169-2173). Prior ConnectBlock/DisconnectBlock Tripwire vector-gap findings FND-028077 (DisconnectBlock height equality), FND-030874 (pre-activation guard), FND-035161 (same-block post-Tripwire ECC spend), FND-207424 (fScriptChecks=false), and FND-236435 (lookalike scripts) test other branches; none covers ConnectBlock's tx.vin iteration beyond index 0."
finder_confidence: 0.95
pins:
  - pin: "PIN-R4-net-node"
    path: "src/validation.cpp"
    blob: "eba2764918c84faf84d79da5546a1df8e25420a5"
    lines: "2628-2648"
    symbol: "Chainstate::ConnectBlock (Tripwire tx.vin scan and marker insertion)"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/validation.cpp#L2628-L2648"
  - pin: "PIN-R4-net-node"
    path: "test/functional/feature_p2mr.py"
    blob: "3e9387acd9aec9119c7053ecd25b466d0b985882"
    lines: "126-136"
    symbol: "Signer.sighash (hardcoded single spent output and input index 0)"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L126-L136"
  - pin: "PIN-R4-net-node"
    path: "test/functional/feature_p2mr.py"
    blob: "3e9387acd9aec9119c7053ecd25b466d0b985882"
    lines: "168-186"
    symbol: "P2MRTest.spend (hardcoded single-input tx.vin)"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L168-L186"
  - pin: "PIN-R4-net-node"
    path: "test/functional/feature_p2mr.py"
    blob: "3e9387acd9aec9119c7053ecd25b466d0b985882"
    lines: "574-601"
    symbol: "P2MRTest.test_tripwire (single 1-input Tripwire spend mined)"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L574-L601"
  - pin: "PIN-R4-net-node"
    path: "src/test/p2mr_tests.cpp"
    blob: "ca0e2ed550a0428f227bc8214aacd1a8085b41d5"
    lines: "255-287"
    symbol: "tripwire unit test (no ConnectBlock coverage)"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/p2mr_tests.cpp#L255-L287"
  - pin: "PIN-R4-net-node"
    path: "doc/p2mr-pqc.md"
    blob: "3b020bd70810c933a4b8315e2915e1bd0ffa10ea"
    lines: "196-209"
    symbol: "The Tripwire trigger and marker lifecycle specification"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/doc/p2mr-pqc.md#L196-L209"
links:
  - type: "about"
    target: "COD-net-node-tripwire-marker"
  - type: "cites"
    target: "FND-131593"
    note: "Records the reversed snapshot-height caveat in GRV-042337; the pinned node snapshot code itself prints no marker-retention text."
  - type: "cites"
    target: "GRV-153279"
    note: "Confirms rolled-back snapshot retention matches DisconnectBlock height equality and doc/p2mr-pqc.md."
  - type: "cites"
    target: "FND-033493"
    note: "Covers multi-input test blindness in MaySpendP2MREccLeaf (mempool eviction), distinct from ConnectBlock's consensus Tripwire trigger scan."
  - type: "cites"
    target: "FND-176552"
    note: "Covers multi-input test blindness for VerifyWitnessProgram ScriptExecutionData isolation, distinct from ConnectBlock's Tripwire detection loop."
  - type: "cites"
    target: "FND-236435"
    note: "Sibling ConnectBlock Tripwire test-coverage finding covering negative lookalike scriptPubKeys rather than non-first inputs."
follow_ups: []
---

## What the text says

Once P2MR is active, any block spending an output with the Tripwire script trips the Tripwire, recording a marker coin in the UTXO set and disabling elliptic-curve leaf spends in every later block. During block connection, the node loops over every input of each non-coinbase transaction to match the spent locking script against the Tripwire script.

## The issue

Every test in the pinned node repository that spends a Tripwire output uses a single-input transaction (input index zero). Both the functional test's transaction builder and its signing helper hardcode input index zero, and no unit test runs block connection. Because no test puts a Tripwire spend at input index one or later, the input loop is never exercised past its first iteration.

## Does it matter

The production code loops over all inputs correctly today, so there is no runtime consensus bug. However, a one-line regression restricting the scan to the first input passes every unit and functional test while silently failing to trip the Tripwire on multi-input transactions whose Tripwire spend is not at index zero, risking a consensus split on later elliptic-curve spends.

## What would fix it

Add a functional test mining a two-input transaction where input zero spends an ordinary output and input one spends a funded Tripwire output, then assert that the Tripwire trips at that block height.

## Words I introduce

- **Tripwire**: A special P2MR output locked to an elliptic-curve key with no known secret key; spending it in a block after P2MR activates disables elliptic-curve P2MR spends in all later blocks.
- **Marker coin**: A synthetic zero-value coin inserted into the UTXO set at the height of the tripping block so later blocks and mempool checks know the Tripwire has been tripped.
- **Non-first input**: Any transaction input after index zero (`tx.vin[1]`, `tx.vin[2]`, etc.) in a multi-input transaction.
- **Consensus split**: A state where two nodes disagree on whether a block is valid, causing them to follow incompatible chains.

## Detailed Analysis

### 1. Context Check for `TASK-119274` (Snapshot Reporting vs. `doc/p2mr-pqc.md`)

Static verification of `shrincsnet/bitcoin-dev` at commit `d8b78453361927175ce9c3c4465bd9294659f26a` (`PIN-R4-net-node`) confirms that the node's own snapshot code has no reversed trigger-vs-snapshot height text:

- `CreateRolledBackUTXOSnapshot` (`src/rpc/blockchain.cpp` L3283-3419, blob `4a38e208`) copies `CoinsDB()` (`L3319-3357`), runs `while (block_index->nHeight > target->nHeight)` (`L3369`) calling `DisconnectBlock` (`L3378`), and passes the resulting cursor to `WriteUTXOSnapshot` (`L3459-3536`).
- `DisconnectBlock` (`src/validation.cpp` L2253-2256, blob `eba27649`) removes the marker only when `!marker.IsSpent() && marker.nHeight == static_cast<uint32_t>(pindex->nHeight)`. Hence rolled-back snapshots retain the marker if and only if `target->nHeight >= marker.nHeight`, matching `doc/p2mr-pqc.md` L196-208.
- `WriteUTXOSnapshot` (`src/rpc/blockchain.cpp` L3528-3535) returns only `coins_written`, `base_hash`, `base_height`, `path`, `txoutset_hash`, and `nchaintx` — it prints no trigger height or marker-retention wording. The reversed caveat referenced in `TASK-119274` belonged to contributor record `GRV-042337`, already recorded in `FND-131593` and `GRV-153279`.

### 2. Pinned Production Code (`Chainstate::ConnectBlock`)

In `shrincsnet/bitcoin-dev` at `d8b78453361927175ce9c3c4465bd9294659f26a`, `Chainstate::ConnectBlock` (`src/validation.cpp` L2628-2648, blob `eba2764918c84faf84d79da5546a1df8e25420a5`) detects a Tripwire spend inside the per-transaction loop before `UpdateCoins`:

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

After the transaction loop (`L2643-2648`), if `trips_tripwire && state.IsValid()`, `ConnectBlock` inserts `GetP2MRTripwireMarker()` with `pindex->nHeight` into `view`. In any subsequent block, `ConnectBlock` (`L2516-2518`) sees `IsP2MRTripwireTripped(view) == true` and sets `SCRIPT_VERIFY_P2MR_ECC_DISABLED`.

### 3. Complete Enumeration of the Pinned Test Surface

Inspecting every file in `shrincsnet/bitcoin-dev` (`d8b78453`) that references `tripwire` or `p2mr` confirms that no test connects a multi-input Tripwire spend:

| File (blob SHA) | Lines | What it covers | Multi-input Tripwire spend? |
|---|---|---|---|
| `test/functional/feature_p2mr.py` (`3e9387ac`) | L126-136 | `Signer.sighash` hardcodes `[self.spent]` and input index `0` in `p2mr_sighash(...)`. | No (`input_index = 0` hardcoded). |
| `test/functional/feature_p2mr.py` (`3e9387ac`) | L168-186 | `P2MRTest.spend` is the only `CTransaction` builder in the file (`L170`, `L172`: `tx.vin = [CTxIn(outpoint, nSequence=0xfffffffd)]`, `L184`: one `CTxInWitness`). | No (always `len(tx.vin) == 1`). |
| `test/functional/feature_p2mr.py` (`3e9387ac`) | L574-614 | `test_tripwire` funds `tripwires[0..1]`, attempts one invalid spend (`bad`, L580), mines `trip = self.spend(*tripwires[0], ...)` in `self.mine([in_block, trip])` (`L590-592`), and rejects `tripwires[1]` after the trip (`L613`). | No (`trip` has 1 input, at `vin[0]`). |
| `src/test/p2mr_tests.cpp` (`ca0e2ed5`) | L255-287 | `tripwire` unit test checks `P2MR_TRIPWIRE_NUMS_KEY`, `GetP2MRTripwireScript`, chainparams script, and `GetP2MRTripwireMarker()`. | No (never calls `ConnectBlock`). |
| `src/test/p2mr_tests.cpp` (`ca0e2ed5`) | L61-214, L289-309 | `script_vectors` (`L61-104`) and `hybrid_secp256k1_vectors` (`L109-214`) replay single-input vectors via `VerifyScript`; `may_spend_ecc_leaf` calls `mtx.vin.resize(1)`. | No (never calls `ConnectBlock`). |
| `test/functional/rpc_blockchain.py` (`e8c313cd`) | L482-490 | `_test_getp2mrtripwireinfo` checks `active == False` and `tripped == False` without P2MR active. | No. |
| `src/test/transaction_tests.cpp` (`95c09c65`) | L1375-1382 | Checks `Solver` and `SpendsNonAnchorWitnessProg` on single-input synthetic transactions. | No. |

### 4. Concrete Single-Line Mutation Blindness

Consider a one-line mutation to `src/validation.cpp` L2629-2634 — moving `break;` out of the `if` block from `L2632` to `L2633` (or equivalently replacing the range loop at `L2629` with `const CTxIn& txin = tx.vin[0];`):

```cpp
        if (p2mr_active && !tripwire_tripped && !trips_tripwire && !tx.IsCoinBase()) {
            for (const CTxIn& txin : tx.vin) {
                if (view.AccessCoin(txin.prevout).out.scriptPubKey == tripwire_script) {
                    trips_tripwire = true;
                }
                break; // Mutant: exits after tx.vin[0] even when vin[0] is not the Tripwire
            }
        }
```

- **Effect on pinned tests:** In `feature_p2mr.py:590-592`, `trip.vin` has length 1 and `trip.vin[0]` spends `tripwires[0]`. The first iteration matches `tripwire_script`, sets `trips_tripwire = true`, and exits. All assertions in `test_tripwire`, `p2mr_tests`, `rpc_blockchain.py`, and `transaction_tests` continue to pass.
- **Consensus consequence:** A valid block containing a 2-input transaction where `tx.vin[0]` spends a regular UTXO (e.g., a fee-paying `MiniWallet` output or P2MR output) and `tx.vin[1]` spends the Tripwire output connects on the mutated node with `trips_tripwire == false`. The mutated node omits `GetP2MRTripwireMarker()` from `view` and continues accepting `0xc4` ECC-leaf spends in subsequent blocks, diverging from unmutated nodes.

### 5. Recommended Regression Test

In `test/functional/feature_p2mr.py` inside `P2MRTest.test_tripwire` (either as a dedicated sub-test before mining `trip` and reverting with `invalidateblock`, or by building `trip` itself as a 2-input transaction and adjusting the UTXO-count assertion at `L600` by `-1` for the extra spent input):

1. Build `tx` with `tx.vin = [CTxIn(non_tripwire_outpoint, nSequence=0xfffffffd), CTxIn(tripwires[0][0], nSequence=0xfffffffd)]` and `spent_outputs = [non_tripwire_output, tripwires[0][1]]`.
2. Sign input `0` with `p2mr_sighash(tx, spent_outputs, SIGHASH_ALL, 0, pqc_leaf, key_version=KEY_TYPE_SHRINCS)` (or a `MiniWallet` input) and sign input `1` with `p2mr_sighash(tx, spent_outputs, 0, 1, leaf)`.
3. Mine `tx` in a block and assert `node.getp2mrtripwireinfo()["tripped"] == True` and `node.getp2mrtripwireinfo()["height"] == trip_height`, followed by rejecting a `0xc4` ECC-leaf spend in the next block with `ERR_ECC_DISABLED`.

### 6. Adversarial Skeptic Verification

A fresh-context adversarial skeptic subagent (`gemini-4-neon-high`) independently checked the draft against the pinned `shrincsnet/bitcoin-dev` source (`d8b78453`), `PIN-R4-net-node` paths, all prior findings in `/work/repo/findings/`, and `policy/severity.yaml` (`severity-4`). It returned `PASS`, confirming all seven blob SHAs, line ranges, the single-line mutant, non-duplication, and `informational` calibration; I independently verified and incorporated its three non-blocking precision notes (`CreateRolledBackUTXOSnapshot` start line `L3283`, `hybrid_secp256k1_vectors` span `L109-214`, and the `L600` UTXO-count adjustment when replacing `trip` in-place).
