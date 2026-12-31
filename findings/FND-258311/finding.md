---
id: "FND-258311"
type: "finding"
title: "No 0xc2 test vector runs OP_SIZE on a witness item above 520 bytes, the length check the notes rely on"
summary: "In bitcoin-dev d8b78453 no leaf script of either P2MR vector file holds OP_SIZE or OP_EQUALVERIFY, though 102 of the 160 rows are leaf version 0xc2 and 87 carry an item above 520 bytes. Capping OP_SIZE at 520 in interpreter.cpp L992 leaves all 777 unit test cases passing."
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
task: "TASK-973202"
lease: "LSE-298171"
finding_type: "vector-gap"
claimed_severity: "informational"
severity_argument: "Informational under policy/severity.yaml ('A concrete, actionable clarity, documentation, or test-coverage defect in a pinned upstream specification, proof, or baseline implementation ... that can plausibly confuse an implementer or leave a specified requirement untested'): the requirement that a 0xc2 leaf script can read the length of a witness item above 520 bytes is stated in the pinned notes (appendices/d-hybrids.md L104) and built into the pinned channel script (scripts/channel/one_time_key.py L41), and no pinned test exercises it, as the executed mutation shows. The pinned node computes the length correctly, so no security property is broken and nothing above informational is claimed."
claim: "In shrincsnet/bitcoin-dev at commit d8b78453361927175ce9c3c4465bd9294659f26a, no leaf script in src/test/data/p2mr_script_vectors.json (152 rows) or src/test/data/p2mr_hybrid_secp256k1_vectors.json (8 rows) contains OP_SIZE (0x82) or OP_EQUALVERIFY (0x88), although 102 of the 160 rows spend through leaf version 0xc2 and 87 carry a witness item larger than MAX_SCRIPT_ELEMENT_SIZE (520), the largest 4129 bytes. Consequently the behaviour of OP_SIZE on an element between 521 and MAX_P2MR_PQC_SCRIPT_ELEMENT_SIZE (6000) bytes, which appendices/d-hybrids.md L104 of the pinned notes states the PQC leaves must support and which scripts/channel/one_time_key.py L41 builds as OP_SIZE, a push of 549, OP_EQUALVERIFY inside a 0xc2 leaf, is untested: replacing src/script/interpreter.cpp L992 with a version that caps the reported length at 520 leaves all 777 test cases of test_bitcoin passing, while a test that calls EvalScript at SigVersion::P2MR_PQC on elements of 521, 549, 660, 854, 5777 and 6000 bytes fails on that mutant and passes on the pin as pinned."
targets:
  - "SPC-net-node-p2mr-vectors"
  - "SPC-net-node-p2mr-limits"
  - "SPC-anthropic-000011-extensions"
pins:
  - pin: "PIN-R4-net-node"
    path: "src/test/data/p2mr_script_vectors.json"
    blob: "4e357b50574dc2e5c053ace195c1c0aa7d616b5c"
    lines: "1-1"
    symbol: "the 152 P2MR script vectors; no leaf script holds OP_SIZE or OP_EQUALVERIFY"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/data/p2mr_script_vectors.json#L1"
  - pin: "PIN-R4-net-node"
    path: "src/test/data/p2mr_hybrid_secp256k1_vectors.json"
    blob: "8edc966210718e40727c6b632dbd650adea97970"
    lines: "1-1"
    symbol: "the 8 hybrid vectors; no leaf script holds OP_SIZE or OP_EQUALVERIFY"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/data/p2mr_hybrid_secp256k1_vectors.json#L1"
  - pin: "PIN-R4-net-node"
    path: "src/script/interpreter.cpp"
    blob: "2f3989308d270872db9e1c869b9084d232eb8925"
    lines: "987-994"
    symbol: "case OP_SIZE; L992 pushes CScriptNum of the top element's size"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/interpreter.cpp#L987-L994"
  - pin: "PIN-R4-net-node"
    path: "src/script/interpreter.h"
    blob: "edd2912195585fd0d795dcefb7c6104d75c8eff9"
    lines: "286-295"
    symbol: "the 0xc2 element rule and MAX_P2MR_PQC_SCRIPT_ELEMENT_SIZE = 6000"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/interpreter.h#L286-L295"
  - pin: "PIN-R4-net-node"
    path: "src/test/p2mr_tests.cpp"
    blob: "ca0e2ed550a0428f227bc8214aacd1a8085b41d5"
    lines: "60-105"
    symbol: "BOOST_AUTO_TEST_CASE(script_vectors), the only consumer of the script vectors"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/p2mr_tests.cpp#L60-L105"
  - pin: "PIN-R4-anthropic-000011"
    path: "notes/000011-bitcoin-upgrade/appendices/d-hybrids.md"
    blob: "9db0b04f6aa39c13104f1c10f5b6ba608e0532c4"
    lines: "96-104"
    symbol: "Bounding the size in script"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000011-bitcoin-upgrade/appendices/d-hybrids.md#L96-L104"
  - pin: "PIN-R4-anthropic-000011"
    path: "notes/000011-bitcoin-upgrade/scripts/channel/one_time_key.py"
    blob: "1bc9ca422c4b82884ba6dd7ae12a44793eb9db8a"
    lines: "34-48"
    symbol: "leaf_hash; the derived-key leaf begins with OP_SIZE, a push of 549, OP_EQUALVERIFY"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000011-bitcoin-upgrade/scripts/channel/one_time_key.py#L34-L48"
links:
  - type: "about"
    target: "SPC-net-node-p2mr-vectors"
  - type: "about"
    target: "SPC-net-node-p2mr-limits"
  - type: "about"
    target: "SPC-anthropic-000011-extensions"
  - type: "cites"
    target: "GRV-043921"
  - type: "cites"
    target: "GRV-042138"
assumptions:
  - "A reader takes the two pinned vector files as the coverage of 0xc2 script execution, as src/test/p2mr_tests.cpp L58-59 invites by calling them the spends of test/functional/feature_p2mr.py checked against a node."
  - "The pinned notes' channel and hybrid designs are built on a 0xc2 leaf whose script reads the length of a signature above 520 bytes, as appendices/d-hybrids.md L104 states and scripts/channel/one_time_key.py L41 builds."
  - "Everything was run in a rootless container with no network, on the pinned tree extracted from the pin commit; no prebuilt upstream binary was run and no live network was touched."
prior_art: "Searched the records for OP_SIZE, OP_EQUALVERIFY, the 520-byte limit and the 6000-byte ceiling on this target. GRV-043921 (accepted) counts and classifies rows of p2mr_script_vectors.json for annex coverage; GRV-042138 (accepted) records that the hybrid file alone does not test the size rule and that p2mr_script_vectors.json covers it elsewhere in the same pin. Both read the files for element sizes; neither looks at which opcodes the leaf scripts execute, and neither runs a mutation. GRV-129570 reports that OP_SIZE on a shared stack item is O(1) and uncharged, but in the hashstone pin and on another target. GRV-108578 and GRV-041183 cover the 6000-byte push boundary, not OP_SIZE. This finding adds the opcode census of both files and the executed mutation that shows no pinned test notices a wrong length above 520 bytes."
evidence: "All runs are in a rootless no-network container on the pinned tree of shrincsnet/bitcoin-dev d8b78453361927175ce9c3c4465bd9294659f26a. (1) findings/FND-258311/evidence/scan_vectors.py decodes every spend of both vector files, takes the leaf script and control block from the witness and lists every opcode; its output, findings/FND-258311/evidence/scan_vectors.out, gives 152 + 8 rows, 102 of leaf version 0xc2, 87 with a witness item above 520 bytes, and 0 rows whose leaf script holds OP_SIZE or OP_EQUALVERIFY. (2) findings/FND-258311/evidence/op_size_pqc_test.cpp adds one BOOST test case to src/test/p2mr_tests.cpp that calls EvalScript at SigVersion::P2MR_PQC with the script OP_SIZE, the length pushed, OP_EQUALVERIFY on elements of 1, 519, 520, 521, 549, 660, 854, 5777 and 6000 bytes; all nine pass on the pin as pinned. (3) The mutation of src/script/interpreter.cpp L992 to cap the reported length at MAX_SCRIPT_ELEMENT_SIZE leaves every one of the 777 test cases of test_bitcoin passing, while the six lengths above 520 fail with SCRIPT_ERR_EQUALVERIFY and the three at or below 520 still pass. (4) findings/FND-258311/evidence/clean_rerun.out repeats (2) and (3) from a second extract of the pin commit with only the test file changed, with the same results. test/functional/feature_p2mr.py was not run: it needs a bitcoind build, and a grep of it at the pin finds no OP_SIZE."
finder_confidence: 0.9
follow_ups:
  - title: "Does any P2MR vector execute a general opcode other than a key push and a signature check?"
    question: "At bitcoin-dev d8b78453, every leaf script of src/test/data/p2mr_script_vectors.json and src/test/data/p2mr_hybrid_secp256k1_vectors.json is a key push followed by a signature-checking opcode. Does any pinned vector, in either file or in test/functional/feature_p2mr.py, execute arithmetic, stack or hashing opcodes inside a 0xc2 or 0xc4 leaf, so that the element-size rules of those leaf versions are exercised by more than the pushes themselves?"
    why: "The leaf versions raise the element limit to 6000 bytes for every opcode, not only for pushes, and this finding shows the length-reading path is untested; the same may hold for the hashing and stack opcodes the notes' scripts use."
    targets: ["SPC-net-node-p2mr-vectors", "SPC-net-node-p2mr-limits"]
    severity_guess: "informational"
    suggested_kind: "lead-research"
---

## What the text says

The hybrids note, under "Bounding the size in script", says a script can stop a cosigner from agreeing a fee and then broadcasting with a longer signature by checking the signature's length with OP_SIZE, and that for this to work the PQC leaves must let a script see a signature's length although it exceeds today's 520-byte limit on the items that scripts handle. The channel note says each leaf with a pre-signature checks that signature's exact length the same way, and the channel script builds that check for a 549-byte signature.

## The issue

This is not about SHRINCS itself but about the node's P2MR test vectors. Of the 152 script vectors and the 8 hybrid vectors, 102 spends use leaf version 0xc2 and 87 carry a witness item above 520 bytes, yet no leaf script in either file contains OP_SIZE or OP_EQUALVERIFY: every leaf is a key push and a signature-checking opcode. The node reports the length correctly, but nothing in its tests would notice if it stopped.

## Does it matter

Capping the reported length at 520 bytes in the interpreter leaves all 777 test cases of the node's unit-test binary passing. The designs that need a script to see a longer length are the two above, so the rule they rest on is the rule nothing tests.

## What would fix it

A vector in the 0xc2 script vectors whose leaf script checks the exact length of a signature longer than 520 bytes, with a companion row that fails on a signature of another length.

## Words I introduce

None.

## Method
- Claim: in bitcoin-dev d8b78453 neither p2mr_script_vectors.json nor p2mr_hybrid_secp256k1_vectors.json has a 0xc2 leaf that executes OP_SIZE then OP_EQUALVERIFY on a witness item over 520 bytes, and OP_SIZE reports the true length for every element up to MAX_P2MR_PQC_SCRIPT_ELEMENT_SIZE 6000.
- Container: sr-973202, image sr-cross
- Tests found: src/test/p2mr_tests.cpp, src/test/data/p2mr_script_vectors.json, src/test/data/p2mr_hybrid_secp256k1_vectors.json, test/functional/feature_p2mr.py, src/test/data/script_tests.json
- Tests run: src/test/p2mr_tests.cpp (test_bitcoin --run_test=p2mr_tests, pin as pinned): pass
- Tests run: src/test/data/script_tests.json (test_bitcoin --run_test=script_tests, pin as pinned): 21/21
- Tests run: test_bitcoin, every case but the added one, with OP_SIZE capped at 520: 777/777
- Tests run: src/test/p2mr_tests.cpp with the added OP_SIZE case, pin as pinned: 9/9
- Tests run: src/test/p2mr_tests.cpp with the added OP_SIZE case, OP_SIZE capped at 520: fail
- Repro: /work/repro/scan_vectors.out: 152 script vectors and 8 hybrid vectors, 102 rows of leaf version 0xc2, 87 rows with a witness item above 520 bytes, 0 rows whose leaf script holds OP_SIZE or OP_EQUALVERIFY
- Repro: /work/repro/clean_rerun.out: from a second extract of d8b78453 with only src/test/p2mr_tests.cpp changed, the nine lengths pass on the pin and the six above 520 fail under the capped OP_SIZE while all 777 other cases pass
- Root cause: src/test/data/p2mr_script_vectors.json:1 and src/test/data/p2mr_hybrid_secp256k1_vectors.json:1 - every leaf script in both files is a public key push followed by a signature-checking opcode, so src/script/interpreter.cpp:992, the only place that reads an element's length, never runs on an element above 520 bytes in any pinned test, although src/script/interpreter.h:286 raises that limit to 6000 for leaf version 0xc2 and the pinned notes build a script on it

## What was run, in order

1. The pinned tree was extracted from commit `d8b78453361927175ce9c3c4465bd9294659f26a` into the task's container (1 GB, rootless, `--network none`). The five pinned blobs cited above were checked with `git hash-object` against `baseline/R1/PIN-R1-net-node.md`, and the two pinned notes files against `baseline/R4/PIN-R4-anthropic-000011.md`; all seven match.

2. `scan_vectors.py` parses every `tx` of `p2mr_script_vectors.json` and every `witness` of `p2mr_hybrid_secp256k1_vectors.json`, takes the control block and the leaf script as the last two witness items, reads the leaf version from the control block's first byte, and walks the leaf script opcode by opcode. Result, from `scan_vectors.out`:

```
--- p2mr_script_vectors.json summary: rows 152, 0xc2 rows 98,
    rows with a witness item over 520 bytes 83,
    rows whose leaf script holds OP_SIZE or OP_EQUALVERIFY 0
--- p2mr_hybrid_secp256k1_vectors.json summary: rows 8, 0xc2 rows 4,
    rows with a witness item over 520 bytes 4,
    rows whose leaf script holds OP_SIZE or OP_EQUALVERIFY 0
ANSWER: rows whose leaf script executes OP_SIZE and OP_EQUALVERIFY on any element: 0
```

3. `test_bitcoin` was built from the pinned tree and run unchanged: `p2mr_tests` and `script_tests` both report `*** No errors detected`.

4. One test case was added to `src/test/p2mr_tests.cpp`, the file that consumes the vectors. It calls `EvalScript` at `SigVersion::P2MR_PQC` with an initial stack of one element of length *n* and the script `OP_SIZE <n> OP_EQUALVERIFY`, so no signature and no Merkle proof are needed:

```
len=1 ok=true  len=519 ok=true  len=520 ok=true  len=521 ok=true
len=549 ok=true  len=660 ok=true  len=854 ok=true
len=5777 ok=true  len=6000 ok=true
```

That answers the second half: the pinned node reports the true length for every element up to the 6000-byte ceiling.

5. The mutation. `src/script/interpreter.cpp` L992 became `CScriptNum bn(std::min<size_t>(stacktop(-1).size(), MAX_SCRIPT_ELEMENT_SIZE));`, so the node misreports every length above 520. Rebuilt, the whole unit-test binary was run with the added case excluded:

```
Running 777 test cases...
*** No errors detected
```

The added case, on the same mutant:

```
len=1 ok=true  len=519 ok=true  len=520 ok=true
len=521 ok=false err=Script failed an OP_EQUALVERIFY operation
len=549 ok=false  len=660 ok=false  len=854 ok=false
len=5777 ok=false  len=6000 ok=false
*** 6 failures are detected
```

So the three lengths at or below 520 are the control: they pass on pin and mutant alike, which places the failure on the lengths the 0xc2 leaf version exists to allow and not on the test itself.

6. Steps 4 and 5 were repeated from a second, clean extract of the pin commit into a separate directory, with only `src/test/p2mr_tests.cpp` changed and `src/script/interpreter.cpp` verified byte-identical to the pinned blob before the mutation. Both results came out the same (`clean_rerun.out`).

## Scope and what was not checked

`test/functional/feature_p2mr.py` was not run: it starts a node and so needs a `bitcoind` build, which the container's memory does not allow beside this build. A grep of it at the pin finds no `OP_SIZE`, so it does not close the gap, but its own coverage of 0xc2 script execution was not measured here. The static scan of `src/script/interpreter.cpp` was not run: the question is about coverage, not about a defect in that file, and the file is correct here. Nothing in this finding claims that the pinned node computes a length wrongly; it does not.

## Prior records on this target

`GRV-043921` counts the rows of `p2mr_script_vectors.json` that carry an annex, and `GRV-042138` records that the hybrid file's eight rows all use exact key sizes so that the size rule is covered elsewhere in the same pin. Both read the files for element sizes. This record differs in reading the leaf scripts' opcodes instead, and in running the mutation that shows the length-reading path untested.
