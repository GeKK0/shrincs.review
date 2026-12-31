---
id: "FND-258141"
type: "finding"
title: "No test holds the three-element lower bound of the annex check in IsWitnessStandard"
summary: "The only spend with an annex in feature_p2mr.py has four witness elements. Raising the annex test of IsWitnessStandard from three elements to four leaves that whole test passing and relays the shortest witness with an annex, which doc/p2mr-pqc.md says is not relayed. Run twice."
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
task: "TASK-950003"
lease: "LSE-297951"
finding_type: "vector-gap"
claim: "At shrincsnet/bitcoin-dev d8b78453361927175ce9c3c4465bd9294659f26a, changing the annex test of IsWitnessStandard (src/policy/policy.cpp L327) from stack.size() >= 3 to stack.size() >= 4 leaves every pinned test passing: test/functional/feature_p2mr.py reports Tests successful and the mempool then accepts a three-element Pay-to-Merkle-Root witness [script, control block, 0x50], although doc/p2mr-pqc.md L212-217 states that a spend with an annex is valid in a block but not relayed. The pinned suite has one spend with an annex (feature_p2mr.py L313) and its witness has four elements, so the lower bound of the check is untested."
targets:
  - "SPC-net-node-p2mr-spending"
  - "SPC-net-node-p2mr-overview"
claimed_severity: "informational"
severity_argument: "policy/severity.yaml severity-4, row informational: a concrete, actionable test-coverage defect in a pinned baseline implementation that leaves a specified requirement untested. The requirement is doc/p2mr-pqc.md L212-217 (a spend with an annex is not relayed) together with L49-50 (an annex needs three or more elements); the untested part is the lower bound, three elements. The node as pinned behaves correctly, so no security property is touched and no row above informational applies. It is not in the non_actionable_trivial list: a concrete coverage gap is named, with the executed mutation that no pinned test catches and the test that catches it."
assumptions:
  - "Executed in the task's own container (image bitcoin-core-dev, no network) on the tree of d8b78453, with src/policy/policy.cpp blob 5b73ce16 and src/policy/policy.h blob a852f629 checked with git hash-object before and after the work."
  - "bitcoind was built from that tree with cmake (Release, wallet, GUI, unit tests, bench and fuzz binary off); the pinned unit tests were not built, and src/test/p2mr_tests.cpp cannot reach this branch in any case, because it runs the vectors through script verification flags only (p2mr_tests.cpp L83), never through IsWitnessStandard."
  - "A test covers this branch only if it sends a Pay-to-Merkle-Root input through relay policy (sendrawtransaction or testmempoolaccept) and checks the verdict; a block submission exercises consensus alone."
  - "The three-element annex witness used as the control needs a leaf script that succeeds on an empty stack, so that the only thing between the spend and the mempool is the annex check; OP_TRUE in a two-leaf tree gives that."
evidence: "Executed, not read. Container sr-task-950003 (image bitcoin-core-dev, --network none), pinned tree extracted from the repository at d8b78453 and its blobs checked. (1) Baseline: test/functional/feature_p2mr.py on the pinned tree, Tests successful, exit 0. (2) One line changed, src/policy/policy.cpp L327, stack.size() >= 3 to stack.size() >= 4, bitcoind rebuilt: feature_p2mr.py again Tests successful, exit 0, so no pinned test notices the change. (3) The added test evidence/p2mr_leading_50.py builds the shortest witness that carries an annex, three elements, through a leaf whose script is OP_TRUE in a two-leaf tree: on the pinned tree the mempool refuses it with bad-witness-nonstandard; with the changed line the mempool accepts it (reject-reason absent, allowed true), so the spend would be relayed. (4) Both results were obtained twice, the second time from a tree extracted anew with only the added test copied in, and with the pinned blobs rechecked: evidence/mutation_and_runs.txt holds the eight runs. The same added test also records the answer to the question this lease came from, in evidence/sweep.txt."
finder_confidence: 0.85
prior_art: "Searched the records for IsWitnessStandard, the annex and one-byte control blocks. FND-204980 (with REV-036235) names the same kind of gap on another tree, bitcoin-hashstone/bitcoin b469e9c9, for a one-element witness and a lone element starting 0x50, by static reading; it states that the two-element annex bound there is held by feature_taproot and leaves the one-element bound open, and says nothing about the three-element bound of this tree's P2MR check. GRV-129148 observes, again on that other tree and again by reading, that a three-element stack ending in an annex is not exercised for Pay-to-Merkle-Root; this record shows it for the pinned signet node by running the change and the test that catches it. GRV-054408 settles that the annex is the last element and that the check needs three elements, in consensus only, and says standardness was not done. GRV-111377 records that doc/p2mr-pqc.md states the threshold and the 197-byte boundary. FND-038834 covers the consensus annex precondition at two elements, a different line. None of them adds or demands a relay test at the three-element bound."
pins:
  - pin: "PIN-R4-net-node"
    path: "src/policy/policy.cpp"
    blob: "5b73ce16ea5c0997fbb3f04a478d46bb83a5b9b1"
    lines: "327-330"
    symbol: "IsWitnessStandard, the annex test of the P2MR branch"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/policy/policy.cpp#L327-L330"
  - pin: "PIN-R4-net-node"
    path: "test/functional/feature_p2mr.py"
    blob: "3e9387acd9aec9119c7053ecd25b466d0b985882"
    lines: "313"
    symbol: "the only spend with an annex, four witness elements"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L313"
  - pin: "PIN-R4-net-node"
    path: "doc/p2mr-pqc.md"
    blob: "3b020bd70810c933a4b8315e2915e1bd0ffa10ea"
    lines: "212-217"
    symbol: "Standardness: a spend with an annex is valid in a block but not relayed"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/doc/p2mr-pqc.md#L212-L217"
links:
  - type: "about"
    target: "SPC-net-node-p2mr-spending"
  - type: "cites"
    target: "FND-204980"
  - type: "cites"
    target: "GRV-129148"
  - type: "cites"
    target: "GRV-054408"
---

# The shortest witness with an annex is refused by no test

## What the text says

doc/p2mr-pqc.md, under Spending, says the witness of a Pay-to-Merkle-Root spend is stack elements, then the script, then the control block, and that if there are three or more elements and the last starts with 0x50, it is the annex. Under Standardness it says a spend with an annex is valid in a block but not relayed. The node applies that in IsWitnessStandard, src/policy/policy.cpp lines 327 to 330, once the witness has at least three elements.

## The issue

This is about the node that runs the signet, not about SHRINCS itself. Nothing in the tree holds the lower bound of that rule. test/functional/feature_p2mr.py has a single spend with an annex, and its witness has four elements: a signature, the script, the control block and the annex. Raise the bound from three elements to four, rebuild, and the whole functional test still passes, while the shortest witness that can carry an annex, three elements long, is relayed.

## Does it matter

A bound that no test holds can be moved by a later change without anything failing, and the node would then relay a spend the document says it does not relay. The node as it stands is right; the missing piece is the test that keeps it right.

## What would fix it

Add to test/functional/feature_p2mr.py a spend whose witness is exactly the script, the control block and a one-byte annex, through a leaf whose script needs no stack elements, and check that the mempool refuses it as a nonstandard witness.

## Words I introduce

None.

## Method
- Claim: in the pinned node a three-item P2MR witness whose first item starts with 0x50 and whose last item is a one-byte 0xc3 or 0xc5 control block carries no annex, so the policy annex rule does not reject it, and the look beside that question asks whether any pinned test holds the three-element lower bound of that rule.
- Container: sr-task-950003, image bitcoin-core-dev
- Tests found: test/functional/feature_p2mr.py, src/test/p2mr_tests.cpp, src/test/data/p2mr_script_vectors.json, src/test/script_tests.cpp, src/test/fuzz/transaction.cpp, src/test/fuzz/coins_view.cpp
- Tests run: test/functional/feature_p2mr.py on the pinned tree: pass
- Tests run: test/functional/feature_p2mr.py with policy.cpp L327 changed to stack.size() >= 4: pass
- Tests run: test/functional/feature_p2mr.py with that change, from a tree extracted anew: pass
- Tests run: /work/repro/p2mr_leading_50.py: pass
- Tests run: the added test p2mr_leading_50.py with policy.cpp L327 changed to stack.size() >= 4: fail
- Repro: /work/repro/mutation_and_runs.txt: the eight runs; the changed line passes every pinned test and the added test refuses it, twice, the second time from a tree extracted anew
- Repro: /work/repro/clean_mutant.out: with the changed line the mempool accepts the three-element annex witness (the added test reports it as not refused)
- Repro: /work/repro/clean_pin.out: on the pinned tree the same witness is refused with bad-witness-nonstandard
- Repro: /work/repro/sweep.txt: 27 witness shapes through the mempool, which answer the question this lease came from
- Root cause: src/policy/policy.cpp:327, the annex test of the P2MR branch, holds the lower bound of three elements that doc/p2mr-pqc.md:49-50 and :212-217 state, and test/functional/feature_p2mr.py:313, the only spend with an annex, uses four witness elements, so no test fails when that bound moves up.

## The question this lease came from, answered

The lease asked about a three-element witness whose first element starts with 0x50 and whose last element is a one-byte control block, 0xc3 or 0xc5. Every line below was produced by sending such a transaction to the mempool of a regtest node built from the pinned tree, with P2MR active and a Tripwire key the test holds (evidence/sweep.txt, evidence/mutation_and_runs.txt).

- The leading element is not taken for an annex. The annex test reads the last element (src/policy/policy.cpp L327, `stack.back()`), exactly as the consensus branch does (src/script/interpreter.cpp L2247). A spend whose first element starts with 0x50 and whose last element is a control block passes that test untouched.
- The witness is nonstandard all the same, but by another rule. A one-byte control block is a tree of a single leaf, and VerifyWitnessProgram refuses it under the standard flags (src/script/interpreter.cpp L2270-2276, SCRIPT_ERR_DISCOURAGE_P2MR_DEPTH_ZERO). The mempool answers `mempool-script-verify-flag-failed (P2MR script trees of a single leaf are reserved for soft-fork upgrades)`, and the same transaction is accepted in a block, as doc/p2mr-pqc.md L57-58 says.
- The leading element does not escape the ECC stack-item check. With the control byte 0xc5 the control block and the script are popped and the element remains in the span, so it is measured against MAX_STANDARD_P2MR_ECC_STACK_ITEM_SIZE (197, src/policy/policy.h L137). Run: a leading element of 0x50 and 196 zero bytes gives the single-leaf refusal, and one of 0x50 and 197 zero bytes gives `bad-witness-nonstandard`, the same answer as a leading element of the same size that does not start with 0x50. With the control byte 0xc3 no size check applies and both sizes give the single-leaf refusal.
- On a tree of two leaves, where the control block is 33 bytes, a three-element witness whose first element starts with 0x50 is relayed (the sweep's `c3-depth1` rows): the element is an ordinary stack element for the script, nothing more.

So: nonstandard, through the single-leaf rule; the leading 0x50 element escapes the annex rule, because that rule reads the last element only; and it does not escape the ECC stack-item size check, which applies whenever the control byte is 0xc5, even for a spend whose script never runs.

## The look beside the question

With the question answered, the mutation move of the pinned line (the user's rule for a pin with executable tests). The annex test at src/policy/policy.cpp L327 states a lower bound of three witness elements. Changing it to four and rebuilding bitcoind leaves test/functional/feature_p2mr.py reporting `Tests successful`, twice, including once from a tree extracted anew. The reason is in the test: its only spend with an annex (feature_p2mr.py L313, `Case("SHRINCS, with an annex", ...)`) attaches the annex to a witness that already has a signature, the script and the control block, so the witness has four elements and the raised bound still catches it. No other spend in the file carries an annex, and the unit test over src/test/data/p2mr_script_vectors.json runs each vector through script verification flags (src/test/p2mr_tests.cpp L83) and never through IsWitnessStandard, so the policy branch is out of its reach.

The added test, evidence/p2mr_leading_50.py, closes that hole in one case: it spends a two-leaf tree through a leaf whose script is OP_TRUE, with the witness `[script, control block, 0x50]`. Nothing but the annex check stands between that spend and the mempool. On the pinned tree the mempool refuses it with `bad-witness-nonstandard`; with the raised bound it accepts it. The test is written in the style of the file it belongs in and uses only the pinned test framework.
