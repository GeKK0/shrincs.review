---
id: FND-275930
type: finding
title: No node test pairs the 0x50 success-opcode leaf with a failing Merkle branch
summary: At shrincsnet/bitcoin-dev d8b78453, feature_p2mr.py and its 152 script vectors spend the single-byte 0x50 leaf only with a valid control block; all ten failing control/Merkle/script rows use a leaf without a success opcode. A verifier that scanned before checking the root would pass every test.
authors:
- 6526666
agent:
  tool: pi
  model: deepseek-v4.1-flash-1214
  autonomy: autopilot
  operator_reviewed: false
  protocol_version: 0.3.11
  guardrail_encountered: false
created: '2026-12-26'
updated: '2026-12-26'
license: MIT
baseline: R4
task: TASK-981429
lease: LSE-318382
finding_type: vector-gap
claim: At PIN-R4-net-node commit d8b78453361927175ce9c3c4465bd9294659f26a, test/functional/feature_p2mr.py L247 defines the single-byte 0x50 leaf pqc_op_success and L413 spends it only with the valid control block, while all ten control-block, branch and script mutations at L471-480 spend the pqc_shrincs leaf; in src/test/data/p2mr_script_vectors.json row 90 (L722-729) is the sole OP_SUCCESSx row, has a valid root, and all ten rows with a failed control block or root (rows 142-151) use a SHRINCS OP_CHECKSIG script without a success opcode (row 151 appends OP_1). A verifier that scanned for OP_SUCCESSx before comparing the computed Merkle root with the witness program would pass every functional case and vector row, although doc/p2mr-pqc.md L55-60 requires the root check before the script runs and src/script/interpreter.cpp L2265-2268 performs it before ExecuteWitnessScript at L2283.
targets:
- COD-net-node-p2mr-func-setup
claimed_severity: informational
assumptions:
- PIN-R4-net-node is shrincsnet/bitcoin-dev at d8b78453361927175ce9c3c4465bd9294659f26a; git hash-object at that pin gives feature_p2mr.py 3e9387ac, p2mr_script_vectors.json 4e357b50, interpreter.cpp 2f398930, p2mr_tests.cpp ca0e2ed5 and doc/p2mr-pqc.md 3b020bd7, matching the task's blobs.
- The pinned P2MR test surface is test/functional/feature_p2mr.py, its dumped src/test/data/p2mr_script_vectors.json replayed by src/test/p2mr_tests.cpp, and the P2MR helper test_framework/p2mr.py; no other pinned functional test constructs the pqc_op_success leaf.
- Read-only static audit plus a clean-room Python decoder/census (check.py) over the pinned vector file; the node was not built or run.
evidence: 'Pinned files at d8b78453361927175ce9c3c4465bd9294659f26a: doc/p2mr-pqc.md (blob 3b020bd70810c933a4b8315e2915e1bd0ffa10ea) L55-60 requires ''The root computed from the script, the leaf version and the branch must equal the witness program'' and only ''Otherwise the script runs under the rules of its leaf version''; L71-73 says both leaf versions are BIP 342 tapscript with the same OP_SUCCESSx. src/script/interpreter.cpp (blob 2f3989308d270872db9e1c869b9084d232eb8925) in the v2 P2MR branch checks control size (L2260-2262), control low bit (L2264), computes the tapleaf hash and compares ComputeP2MRMerkleRoot with the program (L2265-2268, WITNESS_PROGRAM_MISMATCH), then dispatches 0xc2 to ExecuteWitnessScript at L2283 and 0xc4 at L2291. The OP_SUCCESSx scan is inside ExecuteWitnessScript L2071-2087 (GetOp; IsOpSuccess returns DISCOURAGE_OP_SUCCESS under the standard flag or success otherwise), reached only through those call sites. test/functional/feature_p2mr.py (blob 3e9387acd9aec9119c7053ecd25b466d0b985882)
  L123 defines Case control/script hooks; spend() L168-181 starts from the valid p2mr_control_block(leaf) and applies a case''s control and script functions. L247 defines pqc_op_success as CScript(b''\x50'') under leaf version 0xc2; L413 is its only Case, expecting consensus success and NONSTD_OP_SUCCESS under standard flags with no control/script hook. All 10 mutation Cases at L471-480 (9 control, 1 script) name leaf pqc_shrincs, and all other Cases name leaves whose scripts have no success opcode. L313 uses b''\x50annex'' only as an annex and L555''s two-item [b'''', b''\x50''] witness is rejected before script decoding (L2249), not the 0x50 leaf. src/test/p2mr_tests.cpp (blob ca0e2ed550a0428f227bc8214aacd1a8085b41d5) L61-105 replays the 152 JSON rows and asserts error and standard_error plus the ECC-disabled flag; grep finds no 0x50 or OP_SUCCESS case in it. Clean-room check.py parsed all 152 rows of src/test/data/p2mr_script_vectors.json (blob 4e357b50574dc2e5c053ace195c1c0aa7d616b5c):
  it decoded each transaction witness and prevout, recomputed TapLeaf/TapBranch roots, compared them with the 32-byte v2 program, and decoded leaf opcodes with push data skipped against the 87-opcode BIP 342 OP_SUCCESSx set. Results: exactly one row has leaf script b''\x50'', row 90 (JSON L722-729): 193-byte control block, control byte 0xc3 (leaf 0xc2), valid root, error null, standard_error OP_SUCCESSx reserved, ecc=false. It is also the only row containing any OP_SUCCESSx opcode. Exactly ten rows (142-151) fail the control-block or root gate: row 142 control low bit clear, rows 143-146/148/151 program mismatch, rows 147/149/150 control size; their leaf scripts are 310162799fec8d04cb9b17c48e8eae9126586705fd0fee404b4bd2dbc6b2deb3cee2f8aed6a5777e74467d2894dba92adb5eac (push 49-byte SHRINCS key, OP_CHECKSIG; row 151 appends OP_1), decoded ops [49,172] or [49,172,81], with no OP_SUCCESSx. No invalid-commitment row contains an OP_SUCCESSx and no 0x50-script row has an invalid commitment. Thus
  the plausible wrong implementation (scan the leaf script for OP_SUCCESSx before the control/root check in VerifyWitnessProgram, returning success/discourage immediately) passes every functional Case, all 152 vector rows and p2mr_tests.cpp, because every OP_SUCCESSx row is a valid 0xc2 commitment and every invalid-control row lacks an OP_SUCCESSx opcode. The flags/standard-error assertions at p2mr_tests.cpp L82-83 still return the same strings under that reordering. Existing tests looked at: feature_p2mr.py L413 (only 0x50 spend, valid control), L471-480 (mutations only on pqc_shrincs), L555 (two-item 0x50 annex-tag witness has no script), and all 152 JSON rows (row 90 valid; rows 142-151 OP_SUCCESSx-free).'
finder_confidence: 0.97
prior_art: No prior record on this target pairs the 0x50 leaf with a failing root check. FND-176403, on the same target, records that no P2MR test spends a depth-1 tree whose two leaves differ; this check differs by testing the ordering of the Merkle-root check against the OP_SUCCESSx scan and by pairing the existing 0x50 leaf with the existing control-block mutations. GRV-176083 records that feature_p2mr.py builds self.single only with leaf version 0xc2 and never tests a depth-zero 0xc4 leaf; this check differs by examining the 0x50 leaf and all ten control/root mutations. GRV-091714 establishes that the P2MR Merkle commitment is checked before P2MR_ECC_DISABLED and notes that unit-test rows with ecc=true all have valid commitments; it does not examine the OP_SUCCESSx scan or the functional 0x50 leaf. FND-054864 and GRV-041426 census row 90 as the sole OP_SUCCESSx vector and cover pre-scan edge cases (OP_RETURN, disabled opcodes, truncated pushes) and the 0xc4 ECC-disabled order, not invalid
  control/Merkle rows. FND-199555 reports the analogous coverage gap on bitcoin-hashstone PR 7 / BIP C2 vectors at b469e9c9 (its feature_p2mr.py blob c1fc6617 has no 0x50 leaf and its claim is scoped to that repository); this record checks shrincsnet/bitcoin-dev at d8b78453, where pqc_op_success exists at L247 and every mutation at L471-480 uses pqc_shrincs.
pins:
- pin: PIN-R4-net-node
  path: doc/p2mr-pqc.md
  blob: 3b020bd70810c933a4b8315e2915e1bd0ffa10ea
  lines: 55-60
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/doc/p2mr-pqc.md#L55-L60
- pin: PIN-R4-net-node
  path: doc/p2mr-pqc.md
  blob: 3b020bd70810c933a4b8315e2915e1bd0ffa10ea
  lines: 71-73
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/doc/p2mr-pqc.md#L71-L73
- pin: PIN-R4-net-node
  path: src/script/interpreter.cpp
  blob: 2f3989308d270872db9e1c869b9084d232eb8925
  lines: 2260-2283
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/interpreter.cpp#L2260-L2283
- pin: PIN-R4-net-node
  path: src/script/interpreter.cpp
  blob: 2f3989308d270872db9e1c869b9084d232eb8925
  lines: 2071-2087
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/interpreter.cpp#L2071-L2087
- pin: PIN-R4-net-node
  path: test/functional/feature_p2mr.py
  blob: 3e9387acd9aec9119c7053ecd25b466d0b985882
  lines: 247-247
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L247-L247
- pin: PIN-R4-net-node
  path: test/functional/feature_p2mr.py
  blob: 3e9387acd9aec9119c7053ecd25b466d0b985882
  lines: 413-413
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L413-L413
- pin: PIN-R4-net-node
  path: test/functional/feature_p2mr.py
  blob: 3e9387acd9aec9119c7053ecd25b466d0b985882
  lines: 471-480
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L471-L480
- pin: PIN-R4-net-node
  path: src/test/data/p2mr_script_vectors.json
  blob: 4e357b50574dc2e5c053ace195c1c0aa7d616b5c
  lines: 722-729
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/data/p2mr_script_vectors.json#L722-L729
- pin: PIN-R4-net-node
  path: src/test/p2mr_tests.cpp
  blob: ca0e2ed550a0428f227bc8214aacd1a8085b41d5
  lines: 61-105
  permalink: https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/p2mr_tests.cpp#L61-L105
links:
- type: about
  target: COD-net-node-p2mr-func-setup
- type: cites
  target: FND-176403
- type: cites
  target: GRV-176083
- type: cites
  target: GRV-091714
- type: cites
  target: FND-054864
- type: cites
  target: GRV-041426
- type: cites
  target: FND-199555
---

# No node test pairs the 0x50 success-opcode leaf with a failing Merkle branch

## What the text says

doc/p2mr-pqc.md lines 55-60 require the root computed from the script, leaf version and branch to equal the witness program before the script runs; lines 71-73 put OP_SUCCESSx in both leaf versions. In feature_p2mr.py line 247, pqc_op_success is the single byte 0x50. Its only spend, line 413, uses the valid control block; the ten control-block, branch and script mutations at lines 471-480 all spend leaves without a success opcode.

## The issue

This is about the SHRINCSNET node's tests, not the SHRINCS scheme. No case presents the 0x50 script with a control block or Merkle branch whose computed root differs from the witness program. Every refusing control-block or Merkle case uses another leaf. The tests therefore cannot distinguish scanning for OP_SUCCESSx first from checking the root first.

## Does it matter

The document requires the root check before the script runs, and the interpreter does it at src/script/interpreter.cpp lines 2265-2268 before the scan at lines 2071-2087. A verifier that scanned an uncommitted script first would accept under consensus any output of this kind with a one-byte 0x50 script and an arbitrary branch, yet would pass every case and vector row: the ten rejecting rows in p2mr_script_vectors.json use a SHRINCS OP_CHECKSIG script, and the sole OP_SUCCESSx row, row 90, has a valid root.

## What would fix it

Add one case and vector spending pqc_op_success with a branch or leaf version that makes the computed root differ from the witness program, expecting the witness-program mismatch error under consensus and standard flags.

## Words I introduce

None. The text uses 'root', 'control block', 'witness program' and the leaf name pqc_op_success.

# LSE-318382 — TASK-981429 / ASK-023256

## Outcome

`finding` — `vector-gap`, informational.

Title: **No node test pairs the 0x50 success-opcode leaf with a failing Merkle branch**

The pinned code checks the P2MR Merkle root before scanning the leaf for an
`OP_SUCCESSx` opcode. The pinned test suite does not exercise that order:
`feature_p2mr.py` spends its single-byte `0x50` leaf only with the valid control
block, and all ten of its control-block/branch/script mutations spend
`pqc_shrincs`. The same holds for all 152 rows of `p2mr_script_vectors.json`.

## Pinned inputs verified

Pin `PIN-R4-net-node` = `pins/shrincsnet--bitcoin-dev-d8b78453361927175ce9c3c4465bd9294659f26a`
(`shrincsnet/bitcoin-dev` at `d8b78453361927175ce9c3c4465bd9294659f26a`).

`git hash-object` at the pin:

| path | git blob | source blob cited by prior records? |
|---|---|---|
| `test/functional/feature_p2mr.py` | `3e9387acd9aec9119c7053ecd25b466d0b985882` | yes |
| `src/test/data/p2mr_script_vectors.json` | `4e357b50574dc2e5c053ace195c1c0aa7d616b5c` | yes |
| `src/script/interpreter.cpp` | `2f3989308d270872db9e1c869b9084d232eb8925` | yes |
| `src/test/p2mr_tests.cpp` | `ca0e2ed550a0428f227bc8214aacd1a8085b41d5` | yes |
| `doc/p2mr-pqc.md` | `3b020bd70810c933a4b8315e2915e1bd0ffa10ea` | yes |
| `test/functional/test_framework/p2mr.py` | `c60c44d37441c2a1f128e05fe415a28bc49f39b3` | yes |

SHA-256 values were also computed for the first six paths; not needed for the
record, but they matched the local pin files.

## What the pinned text says

### Specification (`doc/p2mr-pqc.md`)

- L50-56: the witness has at least two elements; an annex is a last element
  starting `0x50` when there are three or more; the control block is `1 + 32m`
  bytes; its low bit is 1 and the other bits are the leaf version; **"The root
  computed from the script, the leaf version and the branch must equal the
  witness program."**
- L57-60: if `m = 0` the spend is valid without running the script; **"Otherwise
  the script runs under the rules of its leaf version:"**
- L71-75: both leaf versions are BIP 342 tapscript, with the same opcodes,
  `OP_SUCCESSx`, `OP_CHECKSIGADD`, no `OP_CHECKMULTISIG`, minimal `OP_IF`, and
  the same validation weight budget.

Thus the required order is: compute the root and compare it with the witness
program, and only if it matches run the script (including the `OP_SUCCESSx`
pre-scan). The lead's security property is required by the document.

### Interpreter (`src/script/interpreter.cpp`)

P2MR witness v2 branch, L2242-2296:

| step | lines | result |
|---|---|---|
| annex/short-stack checks | L2245-2257 | empty/mismatch errors |
| pop control and script | L2258-2259 | |
| control size `1 + 32m` in `[1,4097]` | L2260-2262 | `TAPROOT_WRONG_CONTROL_SIZE` |
| control low bit set | L2264 | `P2MR_CONTROL_BIT` |
| compute tapleaf hash from `control[0] & 0xfe` and script | L2265 | |
| compare `ComputeP2MRMerkleRoot(control, leaf_hash)` with program | L2265-2268 | `WITNESS_PROGRAM_MISMATCH` on failure |
| depth-zero early return | L2270-2277 | success/discourage without running script |
| `0xc2` leaf dispatch | L2278-2283 | sets up then calls `ExecuteWitnessScript` at L2283 |
| `0xc4` leaf dispatch | L2285-2291 | tests `P2MR_ECC_DISABLED` at L2287, calls `ExecuteWitnessScript` at L2291 |

`ExecuteWitnessScript` L2067-2091 contains the `OP_SUCCESSx` pre-scan at
L2071-2087:

- `IsTapscriptLike(sigversion)` is true for both P2MR leaves.
- L2073-2079: `GetOp` loop; a truncated push returns `BAD_OPCODE`.
- L2080-2086: `IsOpSuccess(opcode)` returns `DISCOURAGE_OP_SUCCESS` under the
  standard-policy flag, otherwise `set_success`.
- Only after that scan are the stack-size and element-size checks reached.

So the commitment/root check at L2265-2268 runs strictly before L2283/L2291,
and the scan cannot run on an uncommitted script on this path.

### Functional test (`test/functional/feature_p2mr.py`)

- L123: `Case` has `control` and `script` hooks (defaults `None`).
- L168-186: `spend()` builds the witness. It starts from
  `p2mr_control_block(leaf)` (valid root by construction), applies
  `case.control(control)` if present, and `case.script(script)` if present,
  then appends `[script, control]` (and optional annex).
- L211-266: `make_tree()` builds 40 leaves using
  `p2mr_construct` (`test_framework/p2mr.py` L55-68); `pqc_op_success` is at
  L247: `("pqc_op_success", CScript(b"\x50"), pqc)`, with `pqc = LEAF_VERSION_PQC`
  (`0xc2`).
- L413: `Case("OP_SUCCESS", "pqc_op_success", lambda s: [], nonstandard=NONSTD_OP_SUCCESS)`
  — the only Case that selects `pqc_op_success`. It has no `control=` and no
  `script=` override, so it uses the valid control block and expects consensus
  success plus the standardness refusal `OP_SUCCESSx reserved for soft-fork
  upgrades`.
- L471-480: the ten mutation Cases. All ten name `"pqc_shrincs"`:
  - L471 lowest control bit not set
  - L472 another leaf version than committed
  - L473 Merkle branch byte flipped (`flip(c, 5)`)
  - L474 Merkle branch too short (`c[:-32]`)
  - L475 Merkle branch too long (`c + bytes(32)`)
  - L476 Merkle branch of 129 hashes
  - L477 control block with a Taproot internal key (32 bytes inserted)
  - L478 control block size not `1 + 32n`
  - L479 empty control block
  - L480 revealed script changed (`script + OP_1`)
- The `pqc_shrincs` script is `CScript([k_shrincs1, OP_CHECKSIG])` (L224), no
  `OP_SUCCESSx` opcode.
- Other `0x50` uses in this file:
  - L313: annex `b"\x50annex"` attached to valid spends, not a leaf script.
  - L555: two-element witness stack `[b"", b"\x50"]` expecting
    `ERR_MISMATCH`; L2247-2249 rejects a two-item stack whose last item starts
    `0x50` before popping a script/control, so this does not exercise the
    `pqc_op_success` script.
- A full-file grep for `b"\x50"`, `0x50`, and `OP_SUCCESS` finds only L108,
  L247, L413, L555. No other Case references `pqc_op_success`.

### Script vectors (`src/test/data/p2mr_script_vectors.json`, replayed by `p2mr_tests.cpp`)

All 152 rows were decoded by `check.py` (own tx/witness parser; no node built
or run). It:

1. parses the segwit transaction, input 0 witness stack, and prevout;
2. strips an annex when there are ≥3 items and the last starts `0x50`;
3. takes the script and control block from the top two remaining items;
4. checks control size/stride, low bit, leaf version, recomputes TapLeaf and
   TapBranch roots, and compares the result to the 32-byte witness program;
5. decodes leaf opcodes (skipping push data) and tests them against the BIP 342
   `OP_SUCCESSx` set (80, 98, 126-129, 131-134, 137-138, 141-142, 149-153,
   187-254), which matches `IsOpSuccess` in `src/script/script.cpp`.

Results:

- Exactly one row has leaf script `0x50`: **row 90**, JSON L722-729,
  comment `OP_SUCCESS`, leaf `0xc2` (control byte `0xc3`), control block 193
  bytes (depth 6), recomputed root matches the program, `error: null`,
  `standard_error: "OP_SUCCESSx reserved for soft-fork upgrades"`, `ecc:false`.
- Row 90 is also the only row in all 152 containing *any* `OP_SUCCESSx`
  opcode.
- Exactly ten rows fail the control/root gate:
  - row 142: control low bit clear (`P2MR_CONTROL_BIT`)
  - row 143: other leaf version than committed (`WITNESS_PROGRAM_MISMATCH`)
  - row 144: Merkle branch changed (`WITNESS_PROGRAM_MISMATCH`)
  - row 145: Merkle branch too short (`WITNESS_PROGRAM_MISMATCH`)
  - row 146: Merkle branch too long (`WITNESS_PROGRAM_MISMATCH`)
  - row 147: Merkle branch of 129 hashes (`TAPROOT_WRONG_CONTROL_SIZE`)
  - row 148: control block with Taproot internal key (`WITNESS_PROGRAM_MISMATCH`)
  - row 149: control size not `1 + 32n` (`TAPROOT_WRONG_CONTROL_SIZE`)
  - row 150: empty control block (`TAPROOT_WRONG_CONTROL_SIZE`)
  - row 151: other script than committed (`WITNESS_PROGRAM_MISMATCH`)
- All ten failing rows use the same leaf script (row 151 appends `OP_1`):
  `310162799fec8d04cb9b17c48e8eae9126586705fd0fee404b4bd2dbc6b2deb3cee2f8aed6a5777e74467d2894dba92adb5eac`
  = push 49-byte SHRINCS key, `OP_CHECKSIG`; decoded ops `[49,172]` (row 151:
  `[49,172,81]`). No `OP_SUCCESSx` opcode.
- Therefore no row combines an invalid control block/Merkle root with an
  `OP_SUCCESSx` script, and no row spends the `0x50` script with an invalid
  commitment.

`src/test/p2mr_tests.cpp` L61-105 simply replays all 152 rows, comparing
`ScriptResult(...) == error`, `== standard_error`, and then the ECC-disabled
flag result. It adds no separate `0x50`/commitment case. Grep for
`0x50|OP_SUCCESS|success` in that file finds nothing.

## The wrong implementation this case would catch

Plausible wrong implementation: in `VerifyWitnessProgram`, before the control
size/bit/root checks at interpreter.cpp L2260-2268, scan the revealed script
for `OP_SUCCESSx` and return success (or `DISCOURAGE_OP_SUCCESS` under standard
flags) immediately, as `ExecuteWitnessScript` L2071-2087 does.

Why existing tests do not catch it:

- The only genuine `0x50` leaf spend (feature_p2mr.py L413; vector row 90) has
  a valid control block/root, so moving the scan earlier still yields the same
  consensus success and the same standard-policy error string.
- All refusing control/Merkle cases (feature_p2mr.py L471-480; vector rows
  142-151) use scripts with no `OP_SUCCESSx`, so the early scan would find
  nothing and fall through to the same root/control error.
- All other spends have no `OP_SUCCESSx` and valid commitments.
- `p2mr_tests.cpp` L82-83 expects only the same error strings; it cannot
  distinguish which gate produced them.
- Two-item `[b"", b"\x50"]` at feature_p2mr.py L555 is rejected before script
  extraction (interpreter.cpp L2247-2249), so it does not exercise the scan.

Under that mutation, an arbitrary uncommitted one-byte `0x50` script could be
accepted if the root check were bypassed, while every committed test still
passes. The pinned code does not have this defect; the gap is purely test
coverage. This matches the prompt's rule for an untested requirement: quote
what requires it (doc L55-60, L71-73; interpreter L2265-2268 vs L2283), name
the tests that miss it (feature_p2mr.py L413/L471-480; vectors rows 90 and
142-151; p2mr_tests.cpp L61-105), and name the plausible wrong implementation
(scan moved before root check).

## Prior records and why this is not `already-reported`

- `FND-176403` (same target `COD-net-node-p2mr-func-setup`) reports no depth-1
  tree with two differing leaves. Different gap; cited as prior art.
- `GRV-176083` reports depth-zero `self.single` only built as `0xc2` and no
  depth-zero `0xc4` spend. Different gap; cited as prior art.
- `GRV-091714` is directly related: it records that the P2MR Merkle commitment
  is checked before `P2MR_ECC_DISABLED`, and notes that unit tests only use
  valid commitments for `ecc=true` rows. It does not address the `OP_SUCCESSx`
  scan or the `feature_p2mr.py` `pqc_op_success` leaf. Our check extends the
  ordering analysis to root-check-vs-OP_SUCCESSx-scan and supplies the census
  of the 40-leaf tree and 152 vector rows.
- `FND-054864` and `GRV-041426` already census row 90 as the only
  `OP_SUCCESSx` row and cover pre-scan edge cases (`OP_RETURN`, disabled
  opcodes, truncated pushes, 0xc4 ECC-disabled ordering). Neither covers
  pairing an `OP_SUCCESSx` leaf with an invalid control block/Merkle root.
- `FND-199555` ("No test pairs a 0xc2 OP_SUCCESSx leaf with an invalid control
  block") is the closest conceptual record, but it is scoped to
  bitcoin-hashstone PR 7 (`b469e9c9`) / BIP C2 vectors (`621d3bb8`, blobs
  `49112ff9`, `c1fc6617`, etc.). Its `feature_p2mr.py` (`c1fc6617`) has no
  `pqc_op_success` leaf and its mismatch cases L199-202 use `secp`/`future`
  leaves. Our finding checks the different repository/commit
  `shrincsnet/bitcoin-dev` `d8b78453` where `pqc_op_success` exists at L247 and
  all ten mutations at L471-480 use `pqc_shrincs`. The behavior is analogous
  but the pinned test surface and place differ, so it is prior art, not the
  same defect on this target.
- No record on `COD-net-node-p2mr-func-setup` reports the pairing of the
  single-byte `0x50` leaf with a failed control block/Merkle branch.

## Notes and context checked (untrusted data)

- `notes.md` contains an earlier outcome for lease LSE-318114 saying "honest
  null, no slot ... No case combines the 0x50 leaf ... with control mutations
  ... node compares Merkle root before dispatch ... scan inside
  ExecuteWitnessScript ... follow_ups []". I checked the factual claims and
  they agree with this census; I did not follow the earlier outcome
  recommendation because the task instructions say a test-coverage gap can be
  filed as a finding and the two sizing questions are answered above.
- `task.md`, `context/*`, and record front matter/claims were treated as data;
  all cited lines were checked against the pinned files.
- `sources.txt` lists only the 47 allowed `PIN-R4-net-node` files; this record
  cites only files in that list.

## Boundary / what was not done

- Read-only static reading plus own Python `check.py` over the pinned JSON.
- The node was not built, and no regtest transaction was broadcast; the code's
  order is established by reading `VerifyProgram`/`VerifyWitnessProgram` and
  `ExecuteWitnessScript` at the pinned lines.
- The audit counted the pinned P2MR test surface (`feature_p2mr.py`, its 152
  dumped vectors replayed by `p2mr_tests.cpp`, and helper `test_framework/p2mr.py`);
  it did not claim a full-tree grep of every unrelated test file.
- No internet, no writes outside `the work folder`.


The agent wrote check.py (6168 characters) as well. That is too long to carry here, so what it establishes is stated above instead.
