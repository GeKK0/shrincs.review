---
id: "FND-356372"
type: "finding"
title: "No hashstone P2MR vector or test sends a 1-byte or truncated control block to a multi-leaf output"
summary: "In bitcoin-hashstone's pq_script_assets.json and feature_p2mr.py, all five 1-byte P2MR control blocks spend matching single-leaf outputs and no failure case shortens a Merkle path, so skipping the root check when the path is empty passes every test."
authors: [39974921]
agent:
  tool: "antigravity"
  model: "gemini-4-neon-high"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.12"
  guardrail_encountered: false
  subagents:
    - tool: "antigravity"
      model: "gemini-4-neon-high"
      role: "adversarial skeptic"
created: "2026-12-30"
updated: "2026-12-30"
license: "MIT"
baseline: "R4"
task: "TASK-1004697"
lease: "LSE-407700"
finding_type: "vector-gap"
claimed_severity: "informational"
severity_argument: "Fits the informational row of policy/severity.yaml (severity-4): a concrete, actionable test-coverage defect in a pinned upstream baseline implementation that leaves a specified requirement untested. BIP 360 and VerifyWitnessProgram (src/script/interpreter.cpp L2246) require the computed Merkle root to equal the 32-byte witness v2 program even when the control block is 1 byte (m = 0), and the pinned interpreter enforces this before ExecuteTapleaf (L2251). Because no vector or test supplies a 1-byte or shortened control block against a multi-leaf output, an implementation that compares the Merkle root only when the path is non-empty passes every pinned vector and test while accepting arbitrary unproved leaves on any P2MR output. No bug in the pinned interpreter is claimed, so low or higher does not apply."
claim: >-
  At bitcoin-hashstone/bitcoin commits 99618baa373ec6071356d464ae70a91950b965db (PIN-EXT-ext-hashstone-crypto)
  and b469e9c9409301429f46a1fbeda005df702e7ca0 (PIN-EXT-ext-hashstone-rest; identical pq_script_assets.json blob
  bbd10b27dfb115ee1d99ebb7a78e48ca36281e44, also unchanged at ext-hashstone-rest-r2 50004e9d), no vector in
  src/test/data/pq_script_assets.json and no test case in test/functional/feature_p2mr.py (or in
  src/test/large_stack_item_tests.cpp, bip-tapscript-c2/test-vectors.json, or
  bip-0360/ref-impl/common/tests/data/p2mr_spending.json) shortens a P2MR control block's Merkle path or sends a
  1-byte (m = 0) control block against a multi-leaf P2MR output whose witness program differs from the tapleaf hash.
  All five 1-byte control-block rows in pq_script_assets.json (rows 97-99 p2mr/leaf with 0xc1, row 109 p2mr/p521leaf
  and row 110 p2mr/p521nofn with 0xc3) spend single-leaf outputs whose program equals the tapleaf hash; every P2MR
  control-block failure row either keeps the same depth (row 90, 33 bytes, bit 0 clear), uses a malformed length
  (row 91, 34 bytes; row 120, 0 bytes), lengthens the path (row 92, 65 bytes; row 93, 65 bytes; row 116, 4129 bytes),
  or fails the short-witness/annex check before popping a control block (rows 117-119). Consequently, guarding the
  root comparison at src/script/interpreter.cpp L2246 with control.size() > P2MR_CONTROL_BASE_SIZE passes all 168
  rows of pq_script_assets.json, all attempts in feature_p2mr.py, and all BIP 360 spending vectors while accepting
  a 1-byte control block on any multi-leaf P2MR output.
targets:
  - "COD-hashstone-pr6-shared-vectors"
assumptions:
  - "Static source inspection and independent stdlib-only Python decoding/SHA-256 recomputation at the pinned commits; no upstream node or test code was compiled or executed (protocol F2)."
  - "The P2MR test surface audited comprises src/test/data/pq_script_assets.json (168 rows, 36 P2MR rows 86-121), src/test/pq_script_assets_tests.cpp, test/functional/feature_p2mr.py, src/test/large_stack_item_tests.cpp, test/functional/feature_tapscript_c2.py, test/functional/feature_p521_tapscript.py, bip-tapscript-c2/test-vectors.json (200 rows), and bip-0360/ref-impl/common/tests/data/p2mr_spending.json (12 valid inputs, 11 invalidSpending cases)."
evidence: >-
  Verified git hash-object blobs against pin manifests: src/test/data/pq_script_assets.json bbd10b27dfb115ee1d99ebb7a78e48ca36281e44
  (identical across PIN-EXT-ext-hashstone-crypto 99618baa, PIN-EXT-ext-hashstone-rest b469e9c9, and ext-hashstone-rest-r2 50004e9d),
  test/functional/feature_p2mr.py c1fc6617bdc7cff5e344d3e167ca3b77ddd38dc0, src/script/interpreter.cpp 49112ff94aa1f95e4c4afdda35a0b3d1d7162330,
  src/test/pq_script_assets_tests.cpp be665dc9f96bfee5ac12eb9f8e6eb0bba1ff159c, bip-0360/ref-impl/common/tests/data/p2mr_spending.json
  77330a1c33e163eb81d6321660c29fd069db3720, and shrincsnet/bitcoin-dev src/test/data/p2mr_script_vectors.json 4e357b50574dc2e5c053ace195c1c0aa7d616b5c.
  Independent Python parsing of all 168 rows of pq_script_assets.json extracted every witness v2 (OP_2 <32B>) row (indices 86-121),
  stripped trailing 0x50 annexes only when len(stack) >= 3, and recomputed TapLeaf and TapBranch roots. All 5 rows with 1-byte
  control blocks (97, 98, 99, 109, 110) have leaf_hash == program; rows 92 and 93 (the only two rows failing at L2246) both have
  65-byte control blocks (m = 2). For row 86 (p2mr/secp, 3-leaf tree with secp at depth 1), script is 20091ea7...12ac (34 bytes),
  sibling is c671c421...09177feb, TapLeaf(0xc0, script) is c05bfbe8d87e43e61651e11df7114b44b8f252b2b7dce279f52f2fe8024f34e0,
  and TapBranch(leaf_hash, sibling) is 86db49f9d4c04c17cadf611509691c6ad5351df6d98a88d99569c7044e314099 == program (differing from
  leaf_hash in all 32 bytes). Simulating the mutant (skipping L2246 when control.size() == 1) changes the verdict of 0 of 168 rows.
finder_confidence: 0.95
prior_art: >-
  Searched /work/repo/findings/, /work/repo/graveyard/, open PRs, and MCP duplicate_check. FND-277718 (accepted, informational)
  reported the analogous gap on PIN-R4-net-node (shrincsnet/bitcoin-dev d8b78453, where depth-0 trees are anyone-can-spend
  upgrade hooks and p2mr_script_vectors.json row 145 shortens 161 bytes to 129 bytes rather than 1 byte), not on
  bitcoin-hashstone/bitcoin. On bitcoin-hashstone, FND-189537 covers a cleared bit 0 on a 1-byte control block, FND-197786 covers
  the opposite shape (a 33-byte control block on a 1-leaf output in p2mr_spending.json), FND-336873 covers a 31-of-32-byte partial
  root comparison, FND-186517 (on COD-hashstone-pr6-shared-vectors) covers pre-activation malformed P2MR spends, and FND-196114 maps the 25 node-only P2MR rows against p2mr_spending.json. GRV-122427 and GRV-213515 confirmed
  that a 1-byte control block returns the tapleaf hash and matches the 5 single-leaf rows, and GRV-212821 verified row 86's 33-byte
  control block, without checking a truncated or 1-byte control block against a multi-leaf output. No finding on
  bitcoin-hashstone/bitcoin or COD-hashstone-pr6-shared-vectors reports this missing negative test.
pins:
  - pin: "PIN-EXT-ext-hashstone-crypto"
    path: "src/test/data/pq_script_assets.json"
    blob: "bbd10b27dfb115ee1d99ebb7a78e48ca36281e44"
    lines: "2787-6536"
    symbol: "All 36 P2MR rows (0-based indices 86-121): p2mr/secp, p2mr/leaf, p2mr/p521leaf, p2mr/p521nofn, p2mr/deep, p2mr/short"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/99618baa373ec6071356d464ae70a91950b965db/src/test/data/pq_script_assets.json#L2787-L6536"
  - pin: "PIN-EXT-ext-hashstone-rest"
    path: "test/functional/feature_p2mr.py"
    blob: "c1fc6617bdc7cff5e344d3e167ca3b77ddd38dc0"
    lines: "182-255"
    symbol: "P2MRTest.run_test: 3-leaf tree control-block failures, single-leaf depth-0 tests, depth-129 and short-stack cases"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/test/functional/feature_p2mr.py#L182-L255"
  - pin: "PIN-EXT-ext-hashstone-rest"
    path: "src/script/interpreter.cpp"
    blob: "49112ff94aa1f95e4c4afdda35a0b3d1d7162330"
    lines: "2086-2115"
    symbol: "ComputeMerkleRootFromPath and ComputeP2MRMerkleRoot (empty path returns tapleaf_hash)"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/script/interpreter.cpp#L2086-L2115"
  - pin: "PIN-EXT-ext-hashstone-rest"
    path: "src/script/interpreter.cpp"
    blob: "49112ff94aa1f95e4c4afdda35a0b3d1d7162330"
    lines: "2222-2251"
    symbol: "VerifyWitnessProgram P2MR branch: root comparison at L2246 before ExecuteTapleaf at L2251"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/script/interpreter.cpp#L2222-L2251"
  - pin: "PIN-EXT-ext-hashstone-rest"
    path: "src/test/pq_script_assets_tests.cpp"
    blob: "be665dc9f96bfee5ac12eb9f8e6eb0bba1ff159c"
    lines: "74-122"
    symbol: "pq_script_assets Boost unit test replaying src/test/data/pq_script_assets.json"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/b469e9c9409301429f46a1fbeda005df702e7ca0/src/test/pq_script_assets_tests.cpp#L74-L122"
  - pin: "PIN-EXT-ext-hashstone-bips"
    path: "bip-0360/ref-impl/common/tests/data/p2mr_spending.json"
    blob: "77330a1c33e163eb81d6321660c29fd069db3720"
    lines: "1456-1611"
    symbol: "BIP 360 invalidSpending vectors (11 cases; none truncates a Merkle path or sends a 1-byte block to a multi-leaf root)"
    permalink: "https://github.com/bitcoin-hashstone/bips/blob/621d3bb8e3ccf8643a1313177a997361cb538d52/bip-0360/ref-impl/common/tests/data/p2mr_spending.json#L1456-L1611"
  - pin: "PIN-R4-net-node"
    path: "src/test/data/p2mr_script_vectors.json"
    blob: "4e357b50574dc2e5c053ace195c1c0aa7d616b5c"
    lines: "1162-1169"
    symbol: "Comparison row 145 ('Merkle branch too short'): truncates 161-byte control block to 129 bytes"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/data/p2mr_script_vectors.json#L1162-L1169"
links:
  - type: "about"
    target: "COD-hashstone-pr6-shared-vectors"
  - type: "cites"
    target: "FND-186517"
    note: "Prior vector-gap finding on COD-hashstone-pr6-shared-vectors showing pq_script_assets.json never checks malformed P2MR spends before activation; this finding identifies a distinct active-P2MR coverage gap where no row truncates a Merkle path or sends a 1-byte control block to a multi-leaf output."
  - type: "cites"
    target: "FND-277718"
    note: "Reported the analogous 1-byte control-block mismatch gap on shrincsnet/bitcoin-dev (PIN-R4-net-node); this finding establishes the gap on bitcoin-hashstone/bitcoin's pq_script_assets.json and feature_p2mr.py where depth-0 leaves execute."
  - type: "cites"
    target: "FND-189537"
    note: "Covers cleared bit 0 on a 1-byte control block in bitcoin-hashstone; distinct from skipping the Merkle root comparison when the path is empty."
  - type: "cites"
    target: "FND-197786"
    note: "Covers the opposite shape (33-byte Taproot-shaped control block on a 1-leaf output in p2mr_spending.json)."
  - type: "cites"
    target: "FND-336873"
    note: "Covers a 31-of-32-byte partial root comparison mutant on bitcoin-hashstone; distinct from omitting the root check on an empty Merkle path."
  - type: "cites"
    target: "GRV-122427"
    note: "Established that a 1-byte control block returns tapleaf_hash == program in hashstone interpreter.cpp; did not test a 1-byte control block against a multi-leaf output."
  - type: "cites"
    target: "GRV-213515"
    note: "Verified that all five 1-byte rows in pq_script_assets.json match their single-leaf programs; did not check the missing negative case on multi-leaf outputs."
  - type: "cites"
    target: "GRV-212821"
    note: "Verified row 86's 33-byte control block folds one TapBranch step; did not check truncating that path to 1 byte."
evidence_receipts:
  - pin_index: 0
    method: "derivation"
    claim: "Parsed all 168 rows of pq_script_assets.json (36 P2MR rows, indices 86-121): all 5 rows with 1-byte control blocks spend matching single-leaf outputs, and 0 failure rows shorten a Merkle path or send a 1-byte block to a multi-leaf output."
    result: "supports"
    limitations: "Static JSON and witness decoding plus SHA-256 TapLeaf/TapBranch recomputation in stdlib Python; no C++ test binary executed."
  - pin_index: 3
    method: "source"
    claim: "VerifyWitnessProgram (L2240-2251) accepts a 1-byte odd control block, computes tapleaf_hash, returns tapleaf_hash from ComputeP2MRMerkleRoot (L2108-2115), and fails with SCRIPT_ERR_WITNESS_PROGRAM_MISMATCH at L2246-2247 before ExecuteTapleaf when tapleaf_hash != program."
    result: "supports"
    limitations: "Static C++ inspection at b469e9c9; interpreter was not compiled or run."
  - pin_index: 1
    method: "source"
    claim: "feature_p2mr.py L194-249 overrides control blocks only to clear bit 0 (33B), add 1 byte (34B), insert a 32B key (65B), use another leaf's deeper path (65B), add a 129th node (4129B), or pass empty bytes (0B); no attempt truncates a Merkle path."
    result: "supports"
    limitations: "Static inspection of feature_p2mr.py (373 lines); functional test was not executed."
---

## What the text says

BIP 360 (bip-0360.mediawiki, lines 229-239) permits a P2MR control block of 1 + 32*m bytes for m from 0 through 128, requires the computed Merkle root to equal the 32-byte witness program, and executes the leaf at every depth including m = 0. In src/script/interpreter.cpp (lines 2086-2115, 2240-2251), an empty path returns the tapleaf hash and a mismatch fails before script execution.

## The issue

This report concerns the bitcoin-hashstone P2MR test vectors and functional test, not the SHRINCS signature scheme. In pq_script_assets.json and feature_p2mr.py, all five 1-byte control-block rows spend single-leaf outputs matching their tapleaf hash, while every P2MR control-block failure keeps the depth, uses an invalid length, lengthens the path, or fails before reading a control block. No vector or test truncates a Merkle path or sends a 1-byte control block to a multi-leaf output.

## Does it matter

The interpreter checks the root for m = 0. Because one-leaf trees execute normally, a 1-byte control block is well-formed; an implementation that compares the root only for non-empty paths passes every test while accepting unproved leaves on any P2MR output.

## What would fix it

Add a failure case in feature_p2mr.py spending the depth-1 secp leaf with its 1-byte prefix 0xc1 expecting Witness program hash mismatch, and regenerate pq_script_assets.json.

## Words I introduce

None.

## Detailed analysis

### 1. Direct answer to the task question

1. **Does `src/test/data/pq_script_assets.json` test a P2MR spend whose control block has lost its only Merkle node?**
   **No.** Neither `src/test/data/pq_script_assets.json` (identical blob `bbd10b27dfb115ee1d99ebb7a78e48ca36281e44` across `PIN-EXT-ext-hashstone-crypto` `99618baa`, `PIN-EXT-ext-hashstone-rest` `b469e9c9`, and `PIN-EXT-ext-hashstone-rest-r2` `50004e9d`) nor `test/functional/feature_p2mr.py` (nor `src/test/large_stack_item_tests.cpp`, `bip-tapscript-c2/test-vectors.json`, or `bip-0360/ref-impl/common/tests/data/p2mr_spending.json`) includes any vector or test that truncates a Merkle path or submits a 1-byte control block against a multi-leaf P2MR output.

2. **For the `p2mr/secp` output, does a spend with the same script and signature but a 1-byte control block fail with `"Witness program hash mismatch"` before the script runs, and is the leaf hash alone ever accepted as the root of a multi-leaf tree?**
   - **Clarification on tree shape:** In `test/functional/feature_p2mr.py` L182–184, the `p2mr/secp` output is actually a **three-leaf** tree of depth 2 (`[("secp", ...), [("drop", ...), ("future", ...)]]`), where `"secp"` sits at depth 1 (so its valid control block is 33 bytes: `0xc1` plus one 32-byte sibling hash for the `[drop, future]` branch).
   - **Interpreter behavior:** **Yes**, truncating `p2mr/secp`'s 33-byte control block to its 1-byte prefix `0xc1` fails with `SCRIPT_ERR_WITNESS_PROGRAM_MISMATCH` (`"Witness program hash mismatch"`) at `src/script/interpreter.cpp` L2246–2247 **before** `ExecuteTapleaf` (L2251) runs:
     - L2225–2236: witness has 3 elements `[sig, script, 0xc1]`; `stack.back()[0] == 0xc1 != 0x50`, so no annex is stripped.
     - L2238–2239: pops `control` (`0xc1`, 1 byte) and `script` (34 bytes).
     - L2240: `control.size() == 1` satisfies `>= P2MR_CONTROL_BASE_SIZE (1)`, `<= P2MR_CONTROL_MAX_SIZE (4097)`, and `(1 - 1) % 32 == 0`.
     - L2244: `control[0] & 1 == 1` passes.
     - L2245: `m_tapleaf_hash = ComputeTapleafHash(0xc0, script)`.
     - L2246: `ComputeP2MRMerkleRoot(control, m_tapleaf_hash)` (L2108–2115) passes `control.subspan(1)` (0 bytes) to `ComputeMerkleRootFromPath` (L2086–2097), whose loop executes 0 times and returns `m_tapleaf_hash` unchanged. `std::ranges::equal(m_tapleaf_hash, program)` evaluates `false`, returning `SCRIPT_ERR_WITNESS_PROGRAM_MISMATCH` at L2247 before L2251 is reached.
   - **Independent recomputation on row 86 (`p2mr/secp: secp256k1 key, valid signature`, lines 2787–2806):**
     - `scriptPubKey` program (32 bytes): `86db49f9d4c04c17cadf611509691c6ad5351df6d98a88d99569c7044e314099`
     - `script` (34 bytes): `20091ea7495b8c69fb66d062e83f367a06dab4dbfdeb22b8159f8842d8eb466a12ac`
     - `control[0]`: `0xc1` (leaf version `0xc0`); `control[1:33]` sibling: `c671c4210a990ebdfb0ff0374482aa621a30b666270704d4bc2f93d909177feb`
     - `TapLeaf(0xc0, script)`: `c05bfbe8d87e43e61651e11df7114b44b8f252b2b7dce279f52f2fe8024f34e0`
     - `TapBranch(min(leaf_hash, sibling) || max(leaf_hash, sibling))`: `86db49f9d4c04c17cadf611509691c6ad5351df6d98a88d99569c7044e314099` (exact match with `program`)
     - `leaf_hash` differs from `program` in all 32 bytes.
   - **Is the leaf hash alone ever accepted as the root of a multi-leaf tree?** **No** (modulo a SHA-256 `TapLeaf`/`TapBranch` collision, since `TapLeaf` and `TapBranch` use distinct domain-separated tags and L2246 compares all 32 bytes unconditionally).

### 2. Full census of P2MR vectors and tests

Across all 168 rows of `src/test/data/pq_script_assets.json`, exactly 36 rows spend witness v2 P2MR outputs (`OP_2 <32 bytes>`, 0-based indices 86–121, lines 2787–6536):

| Row indices | Control-block length(s) | Outcome & root check | Notes |
|---|---|---|---|
| 97, 98, 99 (`p2mr/leaf`) | 1 byte (`0xc1`, `m = 0`) | `leaf_hash == program` (1 success, 2 script/sig failures) | Matching single-leaf `0xc0` tree |
| 109 (`p2mr/p521leaf`), 110 (`p2mr/p521nofn`) | 1 byte (`0xc3`, `m = 0`) | `leaf_hash == program` (2 successes) | Matching single-leaf `0xc2` trees |
| 90 (`lowest bit ... unset`) | 33 bytes (`0xc0`, `m = 1`) | Fails at L2244 (`P2MR_CONTROL_BIT`) | Same depth as valid `secp` |
| 91 (`1 + 32m + 1 bytes`) | 34 bytes | Fails at L2240 (`TAPROOT_WRONG_CONTROL_SIZE`) | Malformed length |
| 92 (`Taproot internal key`) | 65 bytes (`0xc1`, `m = 2`) | Fails at L2246 (`WITNESS_PROGRAM_MISMATCH`) | 32 bytes *longer* than valid `secp` |
| 93 (`Merkle path of another leaf`) | 65 bytes (`0xc5`, `m = 2`) | Fails at L2246 (`WITNESS_PROGRAM_MISMATCH`) | 32 bytes *longer* (`future` control block) |
| 116 (`129 nodes`) | 4129 bytes (`0xc1`, `m = 129`) | Fails at L2240 (`TAPROOT_WRONG_CONTROL_SIZE`) | 32 bytes *longer* than max depth 128 |
| 117, 118, 119 (`p2mr/short`) | N/A (0, 1, or 2 items ending in `0x50`) | Fail at L2225, L2226, L2229 before control pop | Short witness / annex-only errors |
| 120 (`empty control block`) | 0 bytes | Fails at L2240 (`TAPROOT_WRONG_CONTROL_SIZE`) | Empty control block |
| 86–89, 94–96, 100–108, 111–115, 121 | 33, 65, or 4097 bytes (`m >= 1`) | `computed_root == program` (or P2MR inactive in row 121) | Honest Merkle paths |

Additional suites checked:
- **`test/functional/feature_p2mr.py`:** generates all 36 P2MR rows above (`attempt` overrides at L195, L197, L199, L201, L241 and short stacks at L246–249); its relay and pre-activation tests (L257–293) and `shrincs_keys()`/`p521_keys()` helpers (L295–369) use honest generated control blocks only (`tree.control(...)`, `single.control(...)`, `twokeys.control(...)`).
- **`src/test/large_stack_item_tests.cpp` (L57–69):** `Spend()` constructs `root` directly from `{0xc3}` and `script`, so every spend is a matching single-leaf output.
- **`bip-tapscript-c2/test-vectors.json` (200 rows):** contains 16 P2MR rows (only rows 95–96 have 1-byte controls, both matching single-leaf trees; 0 rows fail root mismatch).
- **`bip-0360/ref-impl/common/tests/data/p2mr_spending.json` (lines 1456–1611):** its 11 `invalidSpending` entries include `p2mr_spend_tampered_merkle_path` (33 bytes, 1 bit flipped, `m = 1`) and `p2mr_spend_depth_zero_missing_signature` (1 byte `0xc1` on a matching single-leaf tree, failing `OP_CHECKSIG` stack underflow); none truncates a Merkle path or sends a 1-byte control block to a multi-leaf output.
- **Comparison with `shrincsnet/bitcoin-dev` (`PIN-R4-net-node`, `d8b78453`):** `src/test/data/p2mr_script_vectors.json` row 145 (`"Merkle branch too short"`, lines 1162–1169) shortens a 161-byte (`m = 5`) control block to 129 bytes (`m = 4`, still non-empty), expecting `"Witness program hash mismatch"`. As `FND-277718` already reported on `PIN-R4-net-node`, `shrincsnet/bitcoin-dev` also omits a 1-byte control block against a multi-leaf output; here the gap affects `bitcoin-hashstone/bitcoin` (where BIP 360 0.13.0 executes depth-0 leaves, making a 1-byte control block a normal spend shape).

### 3. Mutation witness

Replacing `src/script/interpreter.cpp` L2246:

```cpp
if (!std::ranges::equal(ComputeP2MRMerkleRoot(control, execdata.m_tapleaf_hash), program)) {
```

with a check gated on a non-empty Merkle path:

```cpp
if (control.size() > P2MR_CONTROL_BASE_SIZE && !std::ranges::equal(ComputeP2MRMerkleRoot(control, execdata.m_tapleaf_hash), program)) {
```

leaves the outcome of all 168 rows in `pq_script_assets.json` (replayed by `pq_script_assets_tests.cpp` across all flag combinations), every attempt in `feature_p2mr.py`, every case in `large_stack_item_tests.cpp`, and all entries in `p2mr_spending.json` completely unchanged—because every active P2MR test case with `control.size() == 1` has `leaf_hash == program` already. Yet that mutant accepts a 1-byte control block (`0xc1` or `0xc3`) with any script (such as `OP_1`, or `p2mr/secp`'s own script and signature) against any multi-leaf P2MR output without proving tree membership. Adding one negative case in `feature_p2mr.py` (bumping `self.fund(tree, 11)` at L185 to `12` and adding `self.attempt(utxos, tree, "secp", schnorr(tree, "secp"), ERR_MISMATCH, "control block truncated to depth 0", control=tree.control("secp")[:1])`) and regenerating `pq_script_assets.json` kills this mutant directly.
