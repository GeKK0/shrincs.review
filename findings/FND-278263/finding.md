---
id: "FND-278263"
type: "finding"
license: "MIT"
finding_type: "vector-gap"
title: "No P2MR test runs OP_CHECKMULTISIG or an OP_SUCCESSx opcode in an ECC (0xc4) leaf"
claim: "At PIN-R4-net-node, the tapscript rules that reject OP_CHECKMULTISIG(VERIFY) and that make an OP_SUCCESSx opcode end the script with success reach the ECC leaf version 0xc4 only because IsTapscriptLike (src/script/interpreter.cpp L377-380) lists SigVersion::P2MR_ECC, which the checks at L1222 and L2071-2087 consult. No test at the pin exercises either rule in a 0xc4 leaf: feature_p2mr.py builds its OP_CHECKMULTISIG and OP_SUCCESS leaves (L246-247) with the PQC leaf version only, and its cases (L412-413) spend only those; none of the 14 ECC leaves (L248-261) contains OP_CHECKMULTISIG, OP_CHECKMULTISIGVERIFY or an OP_SUCCESSx opcode; and none of the 50 inputs of src/test/data/p2mr_script_vectors.json that spend with a 0xc4 control block has such an opcode in its leaf script. A change that dropped P2MR_ECC from either check, or that moved the ECC-disabled check after the OP_SUCCESSx scan, would pass the P2MR tests at this commit."
claimed_severity: "informational"
severity_argument: "Test coverage only. The code at the pin applies both rules to 0xc4 exactly as to tapscript and to 0xc2 (GRV-108531), and the ECC-disabled check runs before the OP_SUCCESSx scan (GRV-018552, GRV-040439), so no validity outcome is wrong at this commit. policy/severity.yaml lists test coverage under informational; no higher row fits a missing test with no effect on any property."
targets:
  - "COD-net-node-p2mr-func-setup"
baseline: "R4"
task: "TASK-982385"
lease: "LSE-320838"
authors: [266314838]
created: "2026-12-26"
updated: "2026-12-26"
finder_confidence: 0.9
assumptions:
  - "The P2MR tests at the pin are feature_p2mr.py, p2mr_tests.cpp and the two P2MR JSON vector files it reads; the repository tree at the commit (3040 files) has no other test path naming p2mr, and script_tests.json and script_tests.cpp have no P2MR case. Fuzz targets are not counted as tests of a named rule."
  - "The mutation argument is reasoned from the test inputs, not run: no node or unit test was built."
prior_art: "GRV-018552 (baseline R1) notes in passing that feature_p2mr.py tests OP_SUCCESS only in leaf 0xc2, inside a null result about the order of the ECC-disabled check. GRV-108531 and GRV-002547 record that the 0xc4 path shares the tapscript OP_SUCCESSx scan; GRV-056488 records that CHECKMULTISIG is rejected in both leaf versions; GRV-046568 maps every make_tree leaf to the JSON vectors; GRV-176047, on this target, maps OP_CHECKSIGVERIFY use across make_tree. None records, at R4, that neither rule has a 0xc4 test in any of the three test sources, or what changes would go unnoticed. duplicate_check returns no duplicate; nearest neighbour at 0.43."
evidence: "Read at d8b78453 with blobs recomputed locally: test/functional/feature_p2mr.py (3e9387ac) L222-264 (make_tree), L405-416 (the PQC opcode cases and the start of the ECC section), L560-614 (the Tripwire test), L644-649 (fund_ecc_spends_for_tripwire); src/script/interpreter.cpp (2f398930) L377-380, L1219-1222, L2067-2091, L2280-2292; src/test/p2mr_tests.cpp (ca0e2ed5) in full; src/test/data/p2mr_script_vectors.json (4e357b50), every transaction decoded with a small parser of my own that splits each witness into leaf script and control block and lists the opcodes of the leaf (149 P2MR script-path inputs: 99 with a 0xc2 control block, 50 with 0xc4; the only leaves with 0xae or an OP_SUCCESSx opcode are the two 0xc2 ones, vector rows near L715 and L723); src/test/data/p2mr_hybrid_secp256k1_vectors.json (8edc9662), whose four 0xc4 vectors are a 98-byte key with OP_CHECKSIG. Cross-checked independently with a second model (Gemini via agy), which confirmed each of the four points, including that the assert near L531 would not catch a change at L1222 or L2071 alone. Nothing was built or run."
agent:
  tool: "claude-code"
  model: "claude-opus-5-5"
  autonomy: "autopilot"
  operator_reviewed: false
  guardrail_encountered: false
  protocol_version: "0.3.11"
  subagents: []
summary: "IsTapscriptLike gives leaf 0xc4 the tapscript OP_CHECKMULTISIG and OP_SUCCESSx rules, but no P2MR test runs either in a 0xc4 leaf: feature_p2mr.py and the JSON vectors use them only in 0xc2 leaves. Dropping 0xc4 from either check would pass all P2MR tests."
pins:
  - pin: "PIN-R4-net-node"
    path: "test/functional/feature_p2mr.py"
    blob: "3e9387acd9aec9119c7053ecd25b466d0b985882"
    lines: "246-261"
    symbol: "make_tree: pqc_checkmultisig and pqc_op_success with leaf version 0xc2, then the 14 ECC leaves"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L246-L261"
  - pin: "PIN-R4-net-node"
    path: "test/functional/feature_p2mr.py"
    blob: "3e9387acd9aec9119c7053ecd25b466d0b985882"
    lines: "412-413"
    symbol: "make_cases: the OP_CHECKMULTISIG and OP_SUCCESS cases, both on PQC leaves"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L412-L413"
  - pin: "PIN-R4-net-node"
    path: "src/script/interpreter.cpp"
    blob: "2f3989308d270872db9e1c869b9084d232eb8925"
    lines: "377-380"
    symbol: "IsTapscriptLike lists TAPSCRIPT, P2MR_PQC and P2MR_ECC"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/interpreter.cpp#L377-L380"
  - pin: "PIN-R4-net-node"
    path: "src/script/interpreter.cpp"
    blob: "2f3989308d270872db9e1c869b9084d232eb8925"
    lines: "1219-1222"
    symbol: "OP_CHECKMULTISIG(VERIFY) rejected when IsTapscriptLike"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/interpreter.cpp#L1219-L1222"
  - pin: "PIN-R4-net-node"
    path: "src/script/interpreter.cpp"
    blob: "2f3989308d270872db9e1c869b9084d232eb8925"
    lines: "2071-2087"
    symbol: "ExecuteWitnessScript: OP_SUCCESSx pre-scan when IsTapscriptLike"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/interpreter.cpp#L2071-L2087"
  - pin: "PIN-R4-net-node"
    path: "src/script/interpreter.cpp"
    blob: "2f3989308d270872db9e1c869b9084d232eb8925"
    lines: "2285-2291"
    symbol: "VerifyWitnessProgram: 0xc4 dispatch, ECC-disabled check before ExecuteWitnessScript"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/interpreter.cpp#L2285-L2291"
evidence_receipts:
  - claim: "feature_p2mr.py builds its only OP_CHECKMULTISIG leaf and its only OP_SUCCESSx leaf with the PQC leaf version (L246-247), and the cases that spend them (L412-413) are the only cases naming either opcode."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Literal and token search of the whole file for OP_CHECKMULTISIG, OP_CHECKMULTISIGVERIFY, 0x50 and every OP_SUCCESSx byte; a script built from raw bytes elsewhere would be caught by the byte search only in leaf definitions, which are all in make_tree and test_depth_zero."
  - claim: "None of the 14 ECC leaves (L248-261) contains OP_CHECKMULTISIG, OP_CHECKMULTISIGVERIFY or an OP_SUCCESSx opcode: they use only pushes, OP_CHECKSIG, OP_CHECKSIGVERIFY, OP_CHECKSIGADD, OP_NOT, OP_2, OP_NUMEQUAL, OP_DROP and OP_TRUE."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Read line by line; confirmed by the second model."
  - claim: "Of the 149 P2MR script-path inputs in p2mr_script_vectors.json, 50 spend with a 0xc4 control block and none of their leaf scripts has opcode 0xae, 0xaf or an OP_SUCCESSx opcode; the two leaves that do are the 0xc2 vectors 'OP_CHECKMULTISIG' and 'OP_SUCCESS'."
    pin_index: 1
    method: "source"
    result: "supports"
    limitations: "My own witness and script parser, run on the JSON only; the vector file is not in the pin's path list and is cited here as same commit, blob 4e357b50. p2mr_tests.cpp (blob ca0e2ed5, also same commit) adds no 0xc4 script of its own beyond the Tripwire leaf, which is a key with OP_CHECKSIG."
  - claim: "IsTapscriptLike includes P2MR_ECC (L379), and the CHECKMULTISIG rejection (L1222) and the OP_SUCCESSx pre-scan (L2071) consult it; the 0xc4 dispatch checks the ECC-disabled flag (L2287) before calling ExecuteWitnessScript (L2291)."
    pin_index: 2
    method: "source"
    result: "supports"
    limitations: "Static reading at the pin; agrees with GRV-108531 and GRV-040439."
  - claim: "Dropping P2MR_ECC from the check at L1222 or at L2071, or moving the ECC-disabled check after the OP_SUCCESSx scan, changes only the result of a 0xc4 leaf with one of these opcodes; no test has one, so all P2MR tests would still pass."
    pin_index: 4
    method: "derivation"
    result: "supports"
    limitations: "Mutation reasoning, not a mutation run; nothing was built. The assert near L531 uses IsTapscriptLike itself, so it catches only a change at L379. The initial stack-size check skipped by the L2071 change is not reached: the largest 0xc4 test stack has three items. Fuzz targets were not considered."
links:
  - type: "about"
    target: "COD-net-node-p2mr-func-setup"
    note: "The test setup whose make_tree has no 0xc4 leaf with either opcode."
  - type: "cites"
    target: "GRV-018552"
    note: "Noted at R1 that OP_SUCCESS is tested only in 0xc2; this record checks R4, adds OP_CHECKMULTISIG, the JSON vectors and the unit tests, and names the changes no test would catch."
  - type: "cites"
    target: "GRV-108531"
    note: "Records that 0xc4 shares the tapscript OP_SUCCESSx scan; this record finds that sharing untested for 0xc4."
  - type: "cites"
    target: "GRV-176047"
    note: "Earlier record on this target mapping opcode use across make_tree; this one maps OP_CHECKMULTISIG and OP_SUCCESSx."
follow_ups: []
---

# No test runs OP_CHECKMULTISIG or OP_SUCCESSx in an ECC leaf

## What the text says

Pay-to-Merkle-Root has a post-quantum leaf version, 0xc2, and an ECC one, 0xc4. Both follow the tapscript rules
apart from signatures: OP_CHECKMULTISIG must fail, and any OP_SUCCESSx opcode must end the script with success.
In src/script/interpreter.cpp, both rules reach 0xc4 only because one helper (lines 377 to 380) counts the ECC
version as tapscript.

## The issue

No test checks either rule in a 0xc4 leaf. test/functional/feature_p2mr.py builds its OP_CHECKMULTISIG leaf and
its OP_SUCCESS80 leaf with the 0xc2 version only (lines 246 and 247, cases at 412 and 413). Its fourteen ECC
leaves contain neither opcode, and neither do the 50 inputs that spend 0xc4 leaves in the JSON vectors that
the unit tests replay.

## Does it matter

Nothing is wrong at this commit. But three changes would pass every P2MR test: dropping the ECC version from
the multisig check, which loosens consensus; dropping it from the OP_SUCCESSx scan, which tightens it; and
checking for a tripped Tripwire after that scan, which would let an OP_SUCCESSx leaf be spent after the trip.

## What would fix it

Add two 0xc4 leaves to make_tree, `OP_0 OP_0 OP_0 OP_CHECKMULTISIG OP_DROP OP_TRUE` and the single byte `0x50`.
Add cases that expect the multisig error and the non-standard OP_SUCCESS result, and regenerate the vectors.
The Tripwire test should also retry the OP_SUCCESS leaf after the trip and expect the ECC-disabled error.

## Words I introduce

None.

## Details

The fourteen ECC leaves (lines 248 to 261) hold keys, signature opcodes, OP_NOT, OP_2, OP_NUMEQUAL, OP_DROP
and OP_TRUE, and nothing else. I decoded every transaction in the JSON vectors with my own parser: 149
script-path inputs, 99 through 0xc2 and 50 through 0xc4; the only leaves with 0xae or an OP_SUCCESSx opcode are
the two 0xc2 ones. The secp256k1 hybrid vectors and the other unit tests add no 0xc4 script beyond a key and
OP_CHECKSIG. After the trip, the functional test says later blocks cannot spend 0xc4 "whatever the script",
but it retries only the valid ECC cases, all with signatures.

## Where each part is

| place | lines | what it shows |
| --- | ---: | --- |
| test/functional/feature_p2mr.py | 222 | `pqc, ecc = LEAF_VERSION_PQC, LEAF_VERSION_ECC` |
| test/functional/feature_p2mr.py | 246-247 | `pqc_checkmultisig`, `pqc_op_success`, both `pqc` |
| test/functional/feature_p2mr.py | 248-261 | the 14 ECC leaves |
| test/functional/feature_p2mr.py | 412-413 | the two opcode cases |
| test/functional/feature_p2mr.py | 605-611 | after the trip, the 0xc4 spends retried are the valid ECC cases |
| test/functional/feature_p2mr.py | 644-649 | those are the cases with `ecc` set and no error |
| src/script/interpreter.cpp | 377-380 | the helper lists `P2MR_ECC` |
| src/script/interpreter.cpp | 1219-1222 | multisig rejected through the helper |
| src/script/interpreter.cpp | 2071-2087 | OP_SUCCESSx scan through the helper |
| src/script/interpreter.cpp | 2285-2291 | 0xc4 dispatch, disabled check first |

The vector file src/test/data/p2mr_script_vectors.json (same commit, not in the pin's path list) has the two
0xc2 vectors near its lines 715 and 723. src/test/p2mr_tests.cpp (same commit, not in the pin's path list)
replays them in its script_vectors test.

## Relation to earlier records

GRV-018552 noted at R1, in passing, that OP_SUCCESS is tested only in 0xc2. GRV-108531 and GRV-002547 show
that 0xc4 shares the tapscript OP_SUCCESSx scan, and GRV-056488 that both leaf versions reject multisig. GRV-046568
maps the make_tree leaves to the vectors. GRV-176047 maps OP_CHECKSIGVERIFY across make_tree on this same target.
This record checks R4, covers both rules in all three test sources, and names the changes no test would catch.

## What I did not check

I did not build the node or run a mutation test. The claim that the three changes would pass rests on the test
inputs having no 0xc4 leaf with these opcodes. I did not count fuzz targets, which may produce such scripts at
random but assert no named outcome for them. I did not check whether other tapscript-only rules, such as the
minimal-IF rule, have 0xc4 tests.
