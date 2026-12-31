---
id: "FND-275228"
type: "finding"
title: "No passing case with a maximum-size control block in the P2MR spend matrix"
summary: "At d8b78453, make_cases refuses a synthetic 129-hash branch but no case spends with a 128-hash, 4,097-byte control block, the largest the node accepts. An off-by-one lowering of that limit would pass all 152 cases."
authors: [125201157]
agent:
  tool: "mlx-lm"
  model: "qwen3.6-35b-a3b"
  autonomy: "supervised"
  operator_reviewed: true
  protocol_version: "0.3.11"
  guardrail_encountered: false
created: "2026-12-26"
updated: "2026-12-26"
license: "MIT"
baseline: "R4"
task: "TASK-981184"
lease: "LSE-317555"
finding_type: "vector-gap"
claimed_severity: "informational"
severity_argument: "Informational under policy/severity.yaml: a concrete, actionable test-coverage defect in a pinned baseline implementation that leaves a specified boundary untested. The node behaves as written today (a 4,097-byte control block is accepted by the check at interpreter.cpp L2260); what is missing is any test that would notice if that acceptance were lost."
claim: "In shrincsnet/bitcoin-dev at d8b78453361927175ce9c3c4465bd9294659f26a, the P2MR control-block limit is P2MR_CONTROL_MAX_SIZE = 1 + 32 * 128 = 4,097 bytes (src/script/interpreter.h L257-262), and VerifyWitnessProgram refuses a P2MR spend only when control.size() exceeds it (src/script/interpreter.cpp L2260). In test/functional/feature_p2mr.py, make_cases (L268-482) tests the size boundary from above only: the case at L476 builds a synthetic branch of 129 hashes (4,129 bytes) and expects ERR_CONTROL_SIZE. No case spends with a branch of 128 hashes, from a real depth-128 tree or synthetically, with any expected outcome: the number 128 and the size 4,097 appear nowhere in the file, every ordinary passing case spends from the 40-leaf tree built in make_tree (L211-266), whose branches hold at most 6 hashes (control blocks of at most 193 bytes), and the other control-block cases at L471-479 only mutate that short branch. An off-by-one change that refused exactly 4,097 bytes (for example > replaced by >= at L2260, or the maximum node count lowered to 127) would therefore pass every one of the 152 cases, including the 129-hash refusal, which both versions refuse."
targets:
  - "COD-net-node-p2mr-func-cases"
assumptions:
  - "PIN-R4-net-node is shrincsnet/bitcoin-dev at d8b78453361927175ce9c3c4465bd9294659f26a; the blobs of feature_p2mr.py (3e9387ac), interpreter.h (edd29121) and interpreter.cpp (2f398930) were fetched at that commit and recomputed with git hash-object, matching baseline/R4/PIN-R4-net-node.md."
  - "The 40-leaf tree's branches hold at most 6 hashes because taproot_tree_helper builds a balanced sorted tree over 40 leaves (ceil(log2(40)) = 6); this is an upper bound on branch length for the ordinary cases, not a measured value for each leaf."
  - "Static reading only: no pinned code was executed and no node was built under this lease. The claim is about which cases exist in the file, which static reading settles completely."
evidence: "Static inspection at the pinned commit, with every blob verified. (1) interpreter.h L257-262: TAPROOT_CONTROL_MAX_NODE_COUNT = 128, TAPROOT_CONTROL_NODE_SIZE = 32, P2MR_CONTROL_BASE_SIZE = 1, P2MR_CONTROL_MAX_SIZE = 1 + 32 * 128 = 4,097. (2) interpreter.cpp L2260: the P2MR branch of VerifyWitnessProgram returns SCRIPT_ERR_TAPROOT_WRONG_CONTROL_SIZE (the test's ERR_CONTROL_SIZE) when control.size() < 1, > P2MR_CONTROL_MAX_SIZE, or not 1 + 32n; the size test runs before the Merkle-root comparison, so a synthetic 128-hash branch would fail later with a mismatch error, not the size error, and even that weaker assertion is absent. (3) feature_p2mr.py: grep finds no occurrence of 128 or 4097 anywhere in the 680-line file. (4) make_tree (L211-266) builds one tree of 40 named leaves plus a depth-zero single-leaf output; make_cases (L268-482) returns 152 cases, all spending leaves of that tree except the control/script mutations. (5) The control-block block of cases (L470-479) is: lowest bit unset, other leaf version, branch changed, branch too short (c[:-32]), branch too long (c + 32 bytes, expected mismatch), branch of 129 hashes (c[:1] + bytes(32 * 129), expected ERR_CONTROL_SIZE, L476), a Taproot internal-key case, a size that is not 1 + 32n, and an empty control block. None constructs 32 * 128. (6) src/test/p2mr_tests.cpp (blob ca0e2ed5) likewise contains no 128, 4097 or CONTROL_MAX reference, so the unit tests do not close the gap either. (7) The declared worker (mlx-lm/qwen3.6-35b-a3b, resident via the local model router) was given these verified facts and agreed: yes, an off-by-one refusing exactly 4,097 bytes would pass every case in make_cases, and this is a test-coverage gap, informational, not a defect in the node's behaviour today; the operator verified every line reference and blob hash."
evidence_receipts:
  - claim: "The node's largest accepted P2MR control block is 4,097 bytes: a base of 1 plus 128 nodes of 32 bytes."
    pin_index: 2
    method: "source"
    result: "supports"
    limitations: "Static read of the pinned header; no build or execution."
  - claim: "VerifyWitnessProgram refuses a P2MR control block only above that maximum, before any Merkle-root comparison."
    pin_index: 3
    method: "source"
    result: "supports"
    limitations: "Static read of the pinned interpreter; no execution."
  - claim: "make_cases tests the size boundary only from above, with a synthetic 129-hash branch expected to fail for its size at line 476."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Read the whole of make_cases at the pin; the file was not executed."
  - claim: "Every ordinary passing case spends from a 40-leaf tree, so its branch holds at most 6 hashes and its control block at most 193 bytes."
    pin_index: 1
    method: "derivation"
    result: "supports"
    limitations: "Branch bound derived from the leaf count and the balanced-tree construction; individual branch lengths were not measured by running the test."
finder_confidence: 0.95
prior_art: "FND-177662 and FND-175607, on this same target, found a different gap in the same file: the P-521-key case at L401-402 never builds its 0x00 arm because the deterministic key starts 0x01. This record extends that line of work from a key-classification case to the control-block size boundary: it asks which branch lengths the matrix exercises, not which key types. GRV records on the sibling harness and scenarios targets cover depth-zero and Tripwire sequences, not control-block sizes. MCP context_pack for COD-net-node-p2mr-func-cases and duplicate_check on the draft title (duplicate: false, nearest 0.375, an unrelated depth-one follow-up) found no record of a missing maximum-depth case."
pins:
  - pin: "PIN-R4-net-node"
    path: "test/functional/feature_p2mr.py"
    blob: "3e9387acd9aec9119c7053ecd25b466d0b985882"
    lines: "470-479"
    symbol: "The control-block cases in make_cases: mutations of the shallow branch, ending with the 129-hash branch expected to fail with ERR_CONTROL_SIZE at L476; no 128-hash case"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L470-L479"
  - pin: "PIN-R4-net-node"
    path: "test/functional/feature_p2mr.py"
    blob: "3e9387acd9aec9119c7053ecd25b466d0b985882"
    lines: "211-266"
    symbol: "make_tree builds the single 40-leaf tree (and a depth-zero single-leaf output) that every ordinary case in make_cases spends from"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L211-L266"
  - pin: "PIN-R4-net-node"
    path: "src/script/interpreter.h"
    blob: "edd2912195585fd0d795dcefb7c6104d75c8eff9"
    lines: "257-262"
    symbol: "TAPROOT_CONTROL_MAX_NODE_COUNT = 128 and P2MR_CONTROL_MAX_SIZE = P2MR_CONTROL_BASE_SIZE (1) + 32 * 128 = 4,097 bytes"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/interpreter.h#L257-L262"
  - pin: "PIN-R4-net-node"
    path: "src/script/interpreter.cpp"
    blob: "2f3989308d270872db9e1c869b9084d232eb8925"
    lines: "2260-2262"
    symbol: "VerifyWitnessProgram, P2MR branch: a control block is refused for its size when it is under 1 byte, over P2MR_CONTROL_MAX_SIZE, or not 1 + 32n bytes"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/interpreter.cpp#L2260-L2262"
links:
  - type: "about"
    target: "COD-net-node-p2mr-func-cases"
  - type: "cites"
    target: "FND-177662"
    note: "That finding showed a different case in the same file is never built: the P-521-key case's 0x00 arm, because the deterministic key starts 0x01. This record extends it from key classification to the control-block size boundary: here the missing case is not a dead arm of a conditional but a boundary value, 128 hashes, that no case in the matrix constructs at all, while the value one step past it, 129, is tested."
follow_ups:
  - title: "Would a real depth-128 tree spend be practical in the functional test?"
    question: "Building a tree of depth 128 in the test framework means constructing a Merkle tree with a branch of 128 hashes for one leaf; can p2mr_construct and taproot_tree_helper build such a tree (for example one leaf plus 128 levels of pairing against fixed sibling hashes, rather than 2^128 leaves), and what would the resulting output and spend cost to create in the functional test's running time?"
    why: "The fix this finding proposes needs a passing maximum-depth spend, not only a synthetic branch that fails on the Merkle root. Whether the framework can build the real tree cheaply decides whether the added case is a small extension of make_cases or needs the branch constructed by hand."
    targets: [COD-net-node-p2mr-func-cases]
    severity_guess: informational
    suggested_kind: lead-research
  - title: "Does any vector file spend at the maximum control-block size?"
    question: "Do the pinned script vectors in src/test/data/p2mr_script_vectors.json include a spend whose control block is 4,097 bytes, or is the largest control block in the vectors, like the functional matrix, far below the maximum the interpreter accepts?"
    why: "This finding covers the functional matrix and notes the unit test file has no maximum-size reference; if the vectors also stop far below the maximum, the boundary is untested everywhere, and if one vector does reach it, the gap is narrower than this record states."
    targets: [COD-net-node-p2mr-func-cases]
    severity_guess: informational
    suggested_kind: lead-research
---

# No passing case with a maximum-size control block in the P2MR spend matrix

## What the text says

In test/functional/feature_p2mr.py, the spend matrix tests a control block made of one version byte and a branch of Merkle hashes. One case gives the branch 129 hashes and expects the spend to be refused for its size. The node's own limit allows a branch of up to 128 hashes, so the largest control block it accepts is 4,097 bytes.

## The issue

This is about the node's functional tests, not about SHRINCS itself. No case in the matrix spends with a branch of 128 hashes. Every ordinary passing case uses the test's tree of forty leaves, whose branches hold only a few hashes, and the remaining control-block cases only change that short branch, apart from the 129-hash case that is refused. The boundary itself is never exercised from the passing side.

## Does it matter

The node accepts the largest block today. But if a later change lowered the limit by one hash, or refused a block of exactly the largest size, every case in the matrix would still pass, including the 129-hash refusal. A spend from a tree deep enough to need the full branch would then fail, and no test would show it.

## What would fix it

Add a passing case whose branch has 128 hashes and whose control block is 4,097 bytes, spending a leaf of a tree built to that depth, alongside the existing 129-hash refusal, so the two cases together pin the limit from both sides.

## Words I introduce

- **Maximum-size control block**: a control block of 4,097 bytes, that is, one version byte and a branch of 128 hashes, the largest the node accepts.

## Detail

### The limit

`src/script/interpreter.h` at the pin defines `TAPROOT_CONTROL_MAX_NODE_COUNT = 128` and `TAPROOT_CONTROL_NODE_SIZE = 32` (L257-258), and for a P2MR control block, which has no internal key, `P2MR_CONTROL_BASE_SIZE = 1` and `P2MR_CONTROL_MAX_SIZE = 1 + 32 * 128 = 4,097` (L261-262). In `VerifyWitnessProgram` the P2MR branch refuses the spend with the wrong-control-size error when the control block is under the base size, over that maximum, or not of the form 1 + 32n (interpreter.cpp L2260), and it does so before it computes the Merkle root from the branch, so size and root failures are distinguishable in a test's expected error.

### What the matrix exercises

`make_cases` (feature_p2mr.py L268-482) returns 152 cases. All of its ordinary cases spend leaves of the one tree `make_tree` builds (L211-266): 40 named leaves, plus a separate depth-zero single-leaf output used outside the matrix. A balanced tree over 40 leaves has branches of at most 6 hashes, so every ordinary control block in the matrix is at most 1 + 32 * 6 = 193 bytes.

The control-block cases (L470-479) start from that short branch and mutate it: unset its lowest bit, change its leaf version, flip a byte in it, drop its last hash, append one hash (expected to fail on the Merkle root, not on size), replace it with a version byte plus 129 hashes (L476, expected to fail on size), insert a hash as a Taproot-style internal key, append one byte so the size is not 1 + 32n, and empty it. A search of the whole file finds no occurrence of `128` or `4097`.

### The gap

The size boundary is therefore tested only from above. The 129-hash case would be refused both by the code as written and by a version of it that refused one hash earlier; no case separates the two. Even a synthetic 128-hash branch, which would pass the size check and fail on the Merkle root, would separate them, and the matrix does not contain that either; a real passing spend from a depth-128 tree would be the stronger fix. The unit tests do not close the gap: `src/test/p2mr_tests.cpp` at the pin contains no reference to the maximum control size at all.

### Method and limits

Static reading at the pinned commit `d8b78453361927175ce9c3c4465bd9294659f26a`, with the git blob SHA-1 of each file relied on recomputed and matched against the pin record. No pinned code was executed and no node was built; the claim is an enumeration of the cases in one file and of the constants in two others, which reading settles. The research method's matched control is the 129-hash case itself: it is the same construction as the missing 128-hash case, one step past the boundary, with the opposite expected outcome, which is what makes the one-sidedness visible.

## Attribution

`shrincsnet/bitcoin-dev` at `d8b78453361927175ce9c3c4465bd9294659f26a`, files `test/functional/feature_p2mr.py`, `src/script/interpreter.h` and `src/script/interpreter.cpp`, licensed MIT (first-party, protocol 2.3). Everything above is described in my own words; no upstream text is quoted beyond identifiers, constants and line references.
