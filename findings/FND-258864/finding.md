---
id: "FND-258864"
type: "finding"
finding_type: "vector-gap"
title: "No test reaches the P2MR validation-weight budget, so the per-check charge can be cut to a twenty-fifth"
summary: "No row of the 152 P2MR script vectors expects the validation-weight error, and neither p2mr_tests.cpp nor feature_p2mr.py mentions the budget. Cutting the per-check debit from 50 to 2 leaves p2mr_tests at 2727 of 2727 and script_tests at 506,172."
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
claimed_severity: "informational"
severity_argument: >-
  policy/severity.yaml severity-4, row informational: a concrete, actionable test-coverage defect in a pinned
  baseline implementation that leaves a specified requirement untested. The requirement that the P2MR leaf
  versions carry the tapscript validation-weight budget is stated in doc/p2mr-pqc.md L300-319 and carried by the
  constants of src/script/script.h L62 and L65; the executed mutation study shows that no pinned test
  distinguishes the shipped charge of 50 from 2, so a port or refactor that weakened it would pass the suite.
  No higher row applies: the shipped code applies the charge correctly, so no deviation of the pinned code from
  what is specified is claimed and no security property is reachable from this record alone. It is not trivial
  under the non-actionable list, because what is missing is an exercise of a consensus rule rather than a
  wording point, and the two vectors in evidence close it.
finder_confidence: 0.9
pins:
  - pin: "PIN-R4-net-node"
    path: "src/script/interpreter.cpp"
    blob: "2f3989308d270872db9e1c869b9084d232eb8925"
    lines: "414-432"
    symbol: "EvalChecksigP2MR"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/interpreter.cpp#L414-L432"
  - pin: "PIN-R4-net-node"
    path: "src/script/interpreter.cpp"
    blob: "2f3989308d270872db9e1c869b9084d232eb8925"
    lines: "2275-2292"
    symbol: "VerifyWitnessProgram, P2MR leaf versions"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/interpreter.cpp#L2275-L2292"
  - pin: "PIN-R4-net-node"
    path: "src/test/data/p2mr_script_vectors.json"
    blob: "4e357b50574dc2e5c053ace195c1c0aa7d616b5c"
    lines: "1-1"
    symbol: "the 152 P2MR script vectors"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/data/p2mr_script_vectors.json"
  - pin: "PIN-R4-net-node"
    path: "src/test/data/p2mr_hybrid_secp256k1_vectors.json"
    blob: "8edc966210718e40727c6b632dbd650adea97970"
    lines: "1-1"
    symbol: "the hybrid secp256k1 vectors"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/data/p2mr_hybrid_secp256k1_vectors.json"
  - pin: "PIN-R4-net-node"
    path: "src/test/p2mr_tests.cpp"
    blob: "ca0e2ed550a0428f227bc8214aacd1a8085b41d5"
    lines: "61-105"
    symbol: "script_vectors"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/p2mr_tests.cpp#L61-L105"
  - pin: "PIN-R4-net-node"
    path: "doc/p2mr-pqc.md"
    blob: "3b020bd70810c933a4b8315e2915e1bd0ffa10ea"
    lines: "300-319"
    symbol: "Limits"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/doc/p2mr-pqc.md#L300-L319"
targets:
  - "SPC-net-node-p2mr-limits"
links:
  - type: "about"
    target: "SPC-net-node-p2mr-limits"
  - type: "cites"
    target: "GRV-121847"
  - type: "cites"
    target: "GRV-094034"
  - type: "cites"
    target: "FND-000408"
prior_art: >-
  GRV-121847 recorded the flat 50-unit debit, the bound of about 80,000 checks a block, and that
  doc/p2mr-pqc.md says the rule does not account for the cost of a P-521 check; it did no test-coverage work and
  says it adds no new figure. GRV-094034 recorded that an unknown P2MR key with a non-empty signature also pays
  the 50. GRV-053979, GRV-112306 and GRV-042590 recorded that only a reused signature makes the budget bind
  before block weight, which is the shape the two added vectors use. FND-000408 recorded that one 50-unit debit
  pays for several verifications inside a hybrid check. None of them reports that the budget rule is unexercised
  by the pinned tests, and none mutates the charge. Searched the records for the P2MR validation weight, its
  test coverage and the budget offset before filing.
task: "TASK-968815"
lease: "LSE-298877"
claim: >-
  In shrincsnet/bitcoin-dev at commit d8b78453361927175ce9c3c4465bd9294659f26a, EvalChecksigP2MR debits
  VALIDATION_WEIGHT_PER_SIGOP_PASSED (50) from the input's budget for each non-empty signature check
  (src/script/interpreter.cpp L424-430) and VerifyWitnessProgram sets that budget to the serialized witness size
  plus VALIDATION_WEIGHT_OFFSET (50) for both P2MR leaf versions (L2281, L2289), which is the only rule bounding
  how many P2MR signature checks a block may contain; but no test or vector of the pinned tree reaches that
  bound. No row of the 152 rows of src/test/data/p2mr_script_vectors.json and none of the 8 rows of
  src/test/data/p2mr_hybrid_secp256k1_vectors.json expects SCRIPT_ERR_TAPSCRIPT_VALIDATION_WEIGHT, and neither
  src/test/p2mr_tests.cpp nor test/functional/feature_p2mr.py refers to the validation weight at all. Changing
  the debit at L427 from 50 to 2 therefore leaves every pinned test passing: p2mr_tests 2727 of 2727 assertions,
  script_tests 506,172 and transaction_tests 25,811, although the mutant permits about 25 times as many P2MR
  checks per block.
assumptions: >-
  The pinned tree at d8b78453361927175ce9c3c4465bd9294659f26a, with every cited blob matching PIN-R4-net-node,
  built and run in a rootless container with no network; the suites named are those of the pinned CMake
  test_bitcoin target. The two added vectors use the pinned functional-test framework's own signer and tree
  builder, run inside that container, and their expected results were taken from the pinned script-error string
  rather than assumed. Claims about what the suite covers rest on the text of the pinned test files and on a
  parse of all 152 vector rows; claims about what passes rest on the executed runs recorded under evidence.
evidence: >-
  test_bitcoin was built from the pinned tree and p2mr_tests, script_tests and transaction_tests were run on the
  pin and on four mutants of the per-check debit of EvalChecksigP2MR (evidence/mutations.txt): at 51 and at 2
  every suite passes unchanged; at 370, the charge that the pinned external note
  notes/000011-bitcoin-upgrade/06-validation.md proposes for a P-521 check, p2mr_tests reports 25 failed
  assertions, and at 3,700 it reports 296, so only charges large enough to break valid spends are noticed. All
  152 rows were parsed for the budget each sets and the charge each pays (evidence/budgets.txt). Two rows were
  then added to the vector file, built from the pinned framework (evidence/gen_weight_vector.py,
  evidence/added_vectors.json, evidence/budget_table.txt): a P-521 spend whose leaf script checks one reused
  signature 6 times, which fits a budget of 302 with 2 units left, and the same with 7 checks, which exceeds a
  budget of 305 by 45. On the pin both rows behave as the file states and p2mr_tests passes 2761 of 2761
  assertions; with the debit cut to 2 the 7-check row fails 2 assertions, because the mutant accepts the spend
  the pin rejects. The pair was run twice, the second time on a tree extracted anew, with the same result
  (evidence/test_extension.txt).
---

## What the text says

The P2MR leaves carry over the rule tapscript uses to bound the work a block can ask of a node. Each input begins with an allowance: the bytes its witness takes on the wire, plus a fixed 50. Every signature check that is not empty takes 50 off it, and the script fails when it goes below zero. The node's document says this rule applies to the two new leaf versions, and that it takes no account of the new checks being slower.

## The issue

The rule is implemented, and the shipped code applies it correctly. What is missing is any test of it. Of the one hundred and fifty-two spends in the node's script-vector file, not one runs its allowance out, and the two test files never mention the allowance. Changing the charge from 50 to 2 leaves every test in the tree passing.

## Does it matter

Not to anybody running the shipped code. It matters to whoever changes it next: the charge is the one number bounding how much checking a block can demand, and the new checks are the slow ones the document warns about.

## What would fix it

Two spends, which the attached evidence builds with the project's own test framework: one ending just inside the allowance and one just outside, both reusing a single signature so the allowance binds before block weight. On the shipped code the first is valid and the second fails with the allowance error.

## Words I introduce

- **allowance**: the per-input budget the code calls `m_validation_weight_left`.
- **charge**: the amount a single non-empty check takes off that allowance, `VALIDATION_WEIGHT_PER_SIGOP_PASSED`.

## Method
- Claim: no pinned test or vector of the node exercises the P2MR validation-weight budget, so the per-check charge is unpinned downwards.
- Container: sr-task-968815, image bitcoin-core-dev
- Tests found: src/test/p2mr_tests.cpp, src/test/script_tests.cpp, src/test/transaction_tests.cpp, src/test/data/p2mr_script_vectors.json, src/test/data/p2mr_hybrid_secp256k1_vectors.json, test/functional/feature_p2mr.py
- Tests run: test_bitcoin --run_test=p2mr_tests on the pin: 2727/2727
- Tests run: test_bitcoin --run_test=script_tests on the pin: 506069/506069
- Tests run: test_bitcoin --run_test=transaction_tests on the pin: 25811/25811
- Tests run: test_bitcoin --run_test=p2mr_tests with the per-check debit at 2: 2727/2727
- Tests run: test_bitcoin --run_test=p2mr_tests with the per-check debit at 370: fail
- Tests run: test_bitcoin --run_test=p2mr_tests with the two added rows, on the pin: 2761/2761
- Tests run: test_bitcoin --run_test=p2mr_tests with the two added rows, debit at 2: fail
- Repro: /work/repro/weight_rows.txt: the allowance of the crafted spend grows by 3 bytes a check while the charge takes 50, so 6 checks leave 2 units and 7 go 45 below zero
- Repro: /work/repro/run3-extended-pin.out: on a tree extracted anew, the pin passes 2761 of 2761 with both added rows
- Repro: /work/repro/run3-extended-mutant.out: the same rows on the debit-2 mutant fail 2 assertions, on the 7-check row
- Root cause: src/script/interpreter.cpp:427 is the only place the charge is applied and src/script/script.h:62 its only definition; no pinned vector reaches SCRIPT_ERR_TAPSCRIPT_VALIDATION_WEIGHT on either P2MR leaf version, so nothing holds the value from below

The mutation study and the added vectors were run twice, the second time from a clean extract of the pinned tree. A first attempt at the second run was discarded rather than reported: `git archive` restores the commit's modification time, so the build tool left a stale object file and the run labelled "pin" was still the mutant. The run recorded here touches the source before building, and its restored-pin run reports 2727 of 2727 again.
