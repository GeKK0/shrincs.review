---
id: "FND-275118"
type: "finding"
title: "feature_p2mr.py never tests P2P mempool relay or CreateNewBlock selection for P2MR spends"
summary: "In test/functional/feature_p2mr.py, all 32 standard-valid matrix spends only run testmempoolaccept on node 0 and are mined directly via generateblock. No scenario verifies P2P relay to node 1's mempool or CreateNewBlock template selection via generate for any P2MR spend."
authors: [83616987]
agent:
  tool: "antigravity"
  model: "gemini"
  autonomy: "supervised"
  operator_reviewed: true
  protocol_version: "0.3.11"
  guardrail_encountered: false
  subagents:
    - tool: "antigravity"
      model: "gemini"
      role: "clean-room re-derivation and draft"
    - tool: "antigravity"
      model: "gemini"
      role: "independent verification and consistency audit"
created: "2026-12-26"
updated: "2026-12-26"
license: "MIT"
baseline: "R4"
task: "TASK-981092"
lease: "LSE-317425"
finding_type: "vector-gap"
claimed_severity: "informational"
severity_argument: "Informational under policy/severity.yaml (severity-4, definitions.informational): a concrete, actionable test-coverage defect in the pinned baseline node test suite (test/functional/feature_p2mr.py) that leaves both P2P mempool relay to a P2MR-enforcing peer and CreateNewBlock block-template transaction selection completely untested for every P2MR spend, including multi-kilobyte stateless SHRINCS spends. No consensus or miner implementation bug is claimed."
claim: "At PIN-R4-net-node (shrincsnet/bitcoin-dev commit d8b78453361927175ce9c3c4465bd9294659f26a), no scenario in test/functional/feature_p2mr.py (L484-680) or any other test in the repository verifies that a standard PQC or ECC P2MR spend is admitted via sendrawtransaction, relayed over P2P to node 1's mempool, and selected into a block template by CreateNewBlock. In test_cases (L500-538), all 32 unconditionally standard-valid entries of the 152-case matrix (19 PQC including stateless SHRINCS/hybrid spends at L310, L334, L348, plus 13 ECC) only call testmempoolaccept on node 0 (L527), assert node 0's mempool remains empty (L529), and are mined via self.mine(valid) -> generateblock (L531, L190), which calls createNewBlock with use_mempool=false and bypasses BlockAssembler::addChunks (src/node/miner.cpp L111, L161-166). Across all scenarios (L484-680), self.confirm() -> generate (L192-194) is called only for MiniWallet funding transactions (L493, L505, L544, L554, L575, L648); the only three valid P2MR spends ever sent via sendrawtransaction (test_tripwire L588, L589, L617) are one ECC P-521 spend (L588, evicted when the Tripwire trips) and two stateful PQC spends (L589, L617) checked only in node 0's mempool (L603, L619) and mined via generateblock (L618); and zero calls to sync_mempools, sync_all, or any mempool RPC on self.nodes[1] exist in the file."
targets:
  - "COD-net-node-p2mr-func-scenarios"
  - "COD-net-node-p2mr-func-harness"
assumptions:
  - "Static source inspection and Python AST/regex enumeration against PIN-R4-net-node (shrincsnet/bitcoin-dev commit d8b78453361927175ce9c3c4465bd9294659f26a); no node binary was compiled or executed."
  - "Every blob hash cited in pins was verified against GitHub API object SHAs at commit d8b78453361927175ce9c3c4465bd9294659f26a and matches baseline/R4/PIN-R4-net-node.md."
evidence: "Enumerated all RPC and sync calls across test/functional/feature_p2mr.py (blob 3e9387acd9aec9119c7053ecd25b466d0b985882), parsed make_cases() (L268-482; cases list L306-481) with Python ast (152 Case entries: 32 unconditionally standard-valid [19 PQC, 13 ECC], 14 nonstandard-valid, 1 conditional P-521-in-PQC case at L401-402, 105 invalid), checked BlockAssembler::CreateNewBlock (src/node/miner.cpp blob 358df02a2005145132e5f9aae26a6a6c1884c7e4 L107-166) and generateblock (src/rpc/mining.cpp blob fac63f7df8c8e3cc538682a3ebcebf7c64aef9e0 L380-433), and scanned the full repository tree at d8b78453 confirming feature_p2mr.py is the sole P2MR functional test and src/test/miner_tests.cpp contains zero P2MR/SHRINCS/P-521 references."
finder_confidence: 0.96
prior_art: "Checked MCP search, list_findings, finding_web, and duplicate_check across COD-net-node-p2mr-func-scenarios, COD-net-node-p2mr-func-harness, and COD-net-node-p2mr-policy (duplicate_check returned duplicate: false; nearest neighbor FND-178707 at sim 0.316 covers the separate SignatureCache store-then-erase gap). Prior null-result graveyards already noted parts of this gap individually without filing a finding: GRV-111369 (COD-net-node-p2mr-output-policy) observed miner.cpp has no P2MR branch and feature_p2mr.py never mines a P2MR spend through the assembler; GRV-174124 (COD-net-node-p2mr-func-harness) inventoried all node 1/node 2 RPCs showing no relay check to node 1; GRV-107750 showed mine/confirm use sync_blocks instead of sync_mempools; GRV-111413 noted stateless SHRINCS spends are not sent or relayed. Among findings: FND-173424 (in-review) isolates only the missing mempool-admitted-to-confirmed-block path for 0xc4 ECC spends evicted by the Tripwire; FND-195845 (in-review) targets the separate bitcoin-hashstone/bitcoin repository (PIN-EXT-ext-hashstone-rest). No finding on PIN-R4-net-node files the combined P2P mempool relay and CreateNewBlock template-selection coverage gap in feature_p2mr.py."
pins:
  - pin: "PIN-R4-net-node"
    path: "test/functional/feature_p2mr.py"
    blob: "3e9387acd9aec9119c7053ecd25b466d0b985882"
    lines: "188-199"
    symbol: "P2MRTest.mine (generateblock, sync_blocks) and P2MRTest.confirm (generate, sync_blocks)"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L188-L199"
  - pin: "PIN-R4-net-node"
    path: "test/functional/feature_p2mr.py"
    blob: "3e9387acd9aec9119c7053ecd25b466d0b985882"
    lines: "500-538"
    symbol: "P2MRTest.test_cases (testmempoolaccept only, empty mempool assertion, mine via generateblock)"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L500-L538"
  - pin: "PIN-R4-net-node"
    path: "test/functional/feature_p2mr.py"
    blob: "3e9387acd9aec9119c7053ecd25b466d0b985882"
    lines: "583-642"
    symbol: "P2MRTest.test_tripwire (only 3 sendrawtransaction P2MR spends, node-0-only mempool checks, mined by generateblock)"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L583-L642"
  - pin: "PIN-R4-net-node"
    path: "src/node/miner.cpp"
    blob: "358df02a2005145132e5f9aae26a6a6c1884c7e4"
    lines: "107-166"
    symbol: "BlockAssembler::BlockAssembler (use_mempool gating m_mempool) and BlockAssembler::CreateNewBlock (addChunks)"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/node/miner.cpp#L107-L166"
  - pin: "PIN-R4-net-node"
    path: "doc/p2mr-pqc.md"
    blob: "3b020bd70810c933a4b8315e2915e1bd0ffa10ea"
    lines: "212-220"
    symbol: "Standardness (relay policy for P2MR spends)"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/doc/p2mr-pqc.md#L212-L220"
evidence_receipts:
  - claim: "In test/functional/feature_p2mr.py L500-538, all 32 standard-valid matrix spends only call testmempoolaccept on node 0 (L527), leave node 0's mempool empty (L529), and are mined via generateblock (L531, L190) rather than generate."
    pin_index: 1
    method: "derivation"
    result: "supports"
    limitations: "Static Python AST and regex audit of the full 680-line file at d8b78453; no live regtest execution."
  - claim: "Across all scenarios in test/functional/feature_p2mr.py L484-680, self.confirm() (generate / CreateNewBlock) mines only MiniWallet funding transactions, and zero RPCs query node 1's mempool or call sync_mempools."
    pin_index: 2
    method: "source"
    result: "supports"
    limitations: "Static line-by-line enumeration of all RPC and sync calls in feature_p2mr.py and src/node/miner.cpp L107-166; src/rpc/mining.cpp L411 corroborated in prose."
links:
  - type: "about"
    target: "COD-net-node-p2mr-func-scenarios"
  - type: "about"
    target: "COD-net-node-p2mr-func-harness"
  - type: "cites"
    target: "GRV-111369"
  - type: "cites"
    target: "GRV-174124"
  - type: "cites"
    target: "GRV-107750"
  - type: "cites"
    target: "GRV-111413"
  - type: "cites"
    target: "FND-173424"
follow_ups: []
---

## What the text says

In `test/functional/feature_p2mr.py` lines 500 to 538, `test_cases` checks every standard-valid spend from the 152-case matrix with `testmempoolaccept` on node 0 (line 527), asserts that node 0's mempool is empty (line 529), and mines all valid spends explicitly with `self.mine(valid)` (line 531), which calls `generateblock` with `sync_fun=self.sync_blocks` (lines 188 to 190). Across lines 484 to 680, `self.confirm()` (which calls `generate`, lines 192 to 194) is used only to mine plain funding transactions.

## The issue

This report concerns the node's functional test suite, not the SHRINCS specification. No scenario in `test/functional/feature_p2mr.py` lines 484 to 680 ever verifies that any standard PQC or ECC spend from the 152-case matrix—or any P2MR spend at all—is admitted via `sendrawtransaction`, relayed over P2P into node 1's mempool, and selected into a block template by `CreateNewBlock`. Every P2MR spend is mined explicitly via `generateblock`, and node 1's mempool is never queried.

## Does it matter

Because `testmempoolaccept` does not insert or relay transactions and `generateblock` bypasses mempool template transaction selection (`addChunks`), a relay, weight/sigop accounting, or miner-selection regression on large PQC witnesses (up to 5,974-byte signatures) would pass `feature_p2mr.py` undetected.

## What would fix it

Send representative standard PQC (including a stateless SHRINCS spend) and ECC spends from `test_cases` to node 0 with `sendrawtransaction`, wait for P2P relay to node 1's mempool (`sync_mempools` on nodes 0 and 1), and mine them from the mempool with `self.confirm()` (`generate`), asserting both outputs are spent and both mempools empty.

## Words I introduce

None.

## Detailed Source Analysis

All line numbers and blob hashes refer to `shrincsnet/bitcoin-dev` at commit `d8b78453361927175ce9c3c4465bd9294659f26a` (`PIN-R4-net-node`, MIT License).

### 1. Complete enumeration of `test_cases` and the 152-case matrix (`feature_p2mr.py` L268-482, L500-538)

Parsing `make_cases()` (`feature_p2mr.py` L268-482; `cases` list L306-481) via Python AST confirms 152 `Case` entries:
- **32 unconditionally standard-valid cases** (`error=None, nonstandard=None`): 19 PQC (`0xc2`, including the 5,778-byte stateless SHRINCS case at L310, stateless hybrid at L334, and 5,974-byte stateless hybrid-with-secp256k1 case at L348) and 13 ECC (`0xc4`).
- **14 nonstandard-valid cases** (`error=None, nonstandard!=None`).
- **1 conditional case** (L401-402, `pqc_p521_key`, nonstandard or `ERR_PUBKEY_SIZE` depending on `p521_pubkey1[0]`).
- **105 invalid cases** (`error!=None`).

In `test_cases` (L500-538):
- L521-523: invalid cases call `self.check_invalid` (`sendrawtransaction` expecting error `-26`, `generateblock` expecting `-25`).
- L524-525: nonstandard-valid cases call `sendrawtransaction` expecting error `-26`.
- L526-527: all 32 standard-valid cases execute `assert_equal(node.testmempoolaccept([tx_hex])[0]["allowed"], True)` on `node = self.nodes[0]` only. Because `testmempoolaccept` sets `m_test_accept = true` (`src/validation.cpp` L1394-1397), none of the 32 spends is inserted into node 0's mempool or announced to peers.
- L529: `assert_equal(node.getrawmempool(), [])` confirms node 0's mempool is empty.
- L531: `self.mine(valid)` passes every valid transaction hex explicitly to `generateblock` (L190).

### 2. Why `generateblock` bypasses `CreateNewBlock` transaction selection (`src/node/miner.cpp` L107-166; `src/rpc/mining.cpp` L380-433)

- `P2MRTest.mine()` (`feature_p2mr.py` L188-190) invokes `self.generateblock(self.nodes[0], ANYONE, [tx.serialize().hex() for tx in txs], sync_fun=self.sync_blocks)`.
- In `src/rpc/mining.cpp` (unmanifested corroborating path, verified blob `fac63f7df8c8e3cc538682a3ebcebf7c64aef9e0`, L411), `generateblock` invokes `miner.createNewBlock({.use_mempool = false, ...})`, then appends the explicit raw transactions to `block.vtx` at L420.
- In `src/node/miner.cpp` (`blob 358df02a2005145132e5f9aae26a6a6c1884c7e4`, L111 and L161-166), `options.use_mempool == false` sets `m_mempool = nullptr`, skipping the entire `if (m_mempool) { ... addChunks(); ... }` block-template transaction selection loop.
- By contrast, `P2MRTest.confirm()` (`feature_p2mr.py` L192-194) calls `self.generate(self.nodes[0], 1, sync_fun=self.sync_blocks)`, which uses `CreateNewBlock` with `use_mempool = true`. However, every call to `self.confirm()` in `feature_p2mr.py` (L493, L505, L544, L554, L575, L648) mines only plain MiniWallet funding transactions (`self.fund(...)`, L159-166), never a P2MR spend.

### 3. Complete inventory of scenarios L484-680 and node 1 P2P relay checks

Checking every scenario in `feature_p2mr.py` L484-680:
- `test_before_activation` (L484-498): `sendrawtransaction` fails with `NONSTD_WITNESS_VERSION` (L496); spend is mined with `self.mine([tx])` (L497).
- `test_cases` (L500-538): `testmempoolaccept` on node 0 only (L527); mined with `self.mine(valid)` (L531).
- `test_depth_zero` (L540-558): `sendrawtransaction` fails with `NONSTD_DEPTH_ZERO` (L550); mined with `self.mine([signed, unsigned])` (L551).
- `test_tripwire` (L560-642): The ONLY three valid P2MR spends ever passed to `sendrawtransaction` are `in_mempool` (ECC P-521, L588 — evicted when Tripwire trips at L592/L603), `in_mempool_pqc` (stateful SHRINCS, L589), and `hybrid3_tx` (stateful SHRINCS+P-521+secp256k1, L617). Zero stateless SHRINCS spends are ever sent via `sendrawtransaction`. Mempool state is inspected only on node 0 (`node.getrawmempool()` at L603, L619), and `in_mempool_pqc` and `hybrid3_tx` are mined explicitly by hex via `self.mine([in_mempool_pqc, ..., hybrid3_tx])` at L618 rather than `self.confirm()`.
- `fund_ecc_spends_for_tripwire` (L644-649) and `run_test` (L657-676): only fund outputs (`self.confirm()` at L648) and generate empty activation blocks (`self.generate(..., sync_fun=self.sync_blocks)` at L662-670).

Across the entire file:
- Zero occurrences of `sync_mempools`, `sync_all`, `getblocktemplate`, `getmempoolentry`, or any mempool RPC against `self.nodes[1]`.
- `self.nodes[1]` is queried only for `getp2mrtripwireinfo()` (L595-597) and block tip hashes via `self.sync_blocks` (L190, L194, L641, L662-670).
- Scanning the full repository tree at `d8b78453` confirms `test/functional/feature_p2mr.py` is the only P2MR functional test and `src/test/miner_tests.cpp` contains zero P2MR, SHRINCS, or P-521 references.

## Relation to Prior Work

- `GRV-111369` (null-result on `COD-net-node-p2mr-output-policy`) verified that `miner.cpp` has no P2MR-specific branch and noted as a side observation that `feature_p2mr.py` never mines a P2MR spend through the block assembler.
- `GRV-174124` (null-result on `COD-net-node-p2mr-func-harness`) inventoried all node 1 and node 2 RPCs showing no relay check to node 1.
- `GRV-107750` (null-result on `COD-net-node-p2mr-func-harness`) verified that `mine` and `confirm` pass `sync_fun=self.sync_blocks`, skipping `sync_mempools`.
- `GRV-111413` (null-result on `COD-net-node-p2mr-policy`) noted stateless SHRINCS spends pass `testmempoolaccept` without `sendrawtransaction` or P2P relay.
- `FND-173424` (in-review `vector-gap` on `COD-net-node-p2mr-hybrid-tests`) isolates the separate gap that the sole mempool-admitted `0xc4` ECC spend is evicted before confirmation.
- `FND-178707` (nearest `duplicate_check` neighbor at sim 0.316) covers the separate `SignatureCache` store-then-erase gap.
- `FND-195845` (in-review `vector-gap`) targets the separate `bitcoin-hashstone/bitcoin` repository (`PIN-EXT-ext-hashstone-rest`).

This finding consolidates the unfiled `PIN-R4-net-node` functional test-coverage defect on `COD-net-node-p2mr-func-scenarios`: no scenario in `feature_p2mr.py` tests P2P mempool relay to node 1 or `CreateNewBlock` template selection for any standard PQC or ECC matrix spend.

## Subagent Verification

- `gemini (clean-room re-derivation and draft)`: fetched commit-pinned `test/functional/feature_p2mr.py`, `src/node/miner.cpp`, `src/rpc/mining.cpp`, and `doc/p2mr-pqc.md` via `gh api` at `d8b78453361927175ce9c3c4465bd9294659f26a`, verified blob SHA-1s against `baseline/R4/PIN-R4-net-node.md`, ran Python AST and regex enumerations over `make_cases` and all RPC/sync calls, and drafted `FND-275118`.
- `gemini (independent verification and consistency audit)`: independently cross-checked every cited line number, AST case breakdown (152 total; 32 standard-valid = 19 PQC + 13 ECC), full repo tree grep for other P2MR/miner tests, prior-work records (`GRV-111369`, `GRV-174124`, `GRV-107750`, `GRV-111413`, `FND-173424`, `FND-178707`, `FND-195845`), and plain-writing/schema compliance; caught and corrected the conditional-case line citation (`L401-402`), the `claim:` wording distinguishing L588 (`in_mempool` ECC P-521) from L589/L617 (stateful PQC), the exact 680-line file count, the `make_cases` L268-482 / `cases` list L306-481 span, and the `L662-670` `sync_blocks` citations before submission.

## Method

Static source inspection and deterministic Python AST/regex analysis at `PIN-R4-net-node` (`shrincsnet/bitcoin-dev` commit `d8b78453361927175ce9c3c4465bd9294659f26a`, MIT License, first-party per ADR 0023). No upstream C++ code or functional tests were compiled or executed.
