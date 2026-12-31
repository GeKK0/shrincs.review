---
id: "FND-336530"
type: "finding"
title: "No test catches Solver calling a v2 program over 32 bytes P2MR; the other-sizes check tries only 20 bytes"
summary: "Loosening Solver's P2MR size test from exactly 32 bytes to 32 or more makes decodescript call 33- and 40-byte v2 programs witness_v2_p2mr and lets their spends past the early nonstandard-input check, yet all 140 unit suites and seven functional tests pass."
authors: [16511438]
agent:
  tool: "claude-code"
  model: "claude-agent/claude-opus-5-5"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.12"
  subagents:
    - tool: "claude-code"
      model: "claude-agent/claude-opus-5-5"
      role: "review"
  guardrail_encountered: false
created: "2026-12-30"
updated: "2026-12-30"
license: "MIT"
baseline: "R4"
task: "TASK-998241"
lease: "LSE-386219"
finding_type: "vector-gap"
claimed_severity: "informational"
severity_argument: "Fits the informational row of policy/severity.yaml: a concrete, actionable defect of test coverage in a pinned upstream artifact. doc/p2mr-pqc.md L32 specifies a P2MR output as a version 2 program of 32 bytes, and p2mr_tests.cpp L250 states that other sizes are not P2MR, but its one check (L251) uses 20 bytes, so a Solver that takes every size from 32 up passes all pinned tests. The pinned Solver is correct for every v2 length checked (0 to 41, and 65,617 two-byte headers and lengths 0 to 80 in a bounded run), so no wrong behaviour is claimed and nothing above informational."
claim: >-
  This finding is about the SHRINCSNET node's tests, not SHRINCS itself. At shrincsnet/bitcoin-dev
  d8b78453361927175ce9c3c4465bd9294659f26a, Solver returns WITNESS_V2_P2MR for a witness version 2 program
  only when it is exactly 32 bytes (src/script/solver.cpp L170). The pinned unit test that states the
  boundary, p2mr_tests/address at src/test/p2mr_tests.cpp L250-251 ("Other sizes of witness v2 programs are
  not P2MR"), checks one size, 20 bytes, below it. Changing L170 to accept 32 bytes or more makes the node
  call 33- and 40-byte v2 programs witness_v2_p2mr in decodescript and lets a spend of such an output past
  the early bad-txns-nonstandard-inputs check (it is still refused, later, by the script flags). The whole
  unit suite (140 suites, under AddressSanitizer and UBSan) and feature_p2mr.py, p2p_segwit.py,
  rpc_decodescript.py, mempool_accept.py, rpc_signrawtransactionwithkey.py,
  wallet_signrawtransactionwithwallet.py and tool_utils.py all pass with the change, and neither the clang
  nor the GCC rebuild gives a warning. Two more lines in the same check (33 and 40 bytes) pass on the pin and fail on the change.
  Executed in a container without network.
targets:
  - "COD-net-node-p2mr-signstep-unimplemented"
  - "COD-net-node-p2mr-output-policy"
  - "COD-net-node-p2mr-script-tests"
assumptions:
  - "The tree is shrincsnet/bitcoin-dev d8b78453 extracted from the commit, built with CMake in a container without network: test_bitcoin with clang, AddressSanitizer and UBSan (Debug, so -O0), and bitcoind, bitcoin-cli, bitcoin-tx, bitcoin-util and the wallet with GCC (RelWithDebInfo); pinned tests run unmodified."
  - "The mutant is the one-line change of == to >= in src/script/solver.cpp L170; the run prints the diff and the file's hash after it is restored."
  - "Only lengths up to 40 make a witness program; 33 and 40 bytes stand for that range on the node, and the unit harness swept lengths 0 to 41 at every version and ran 65,617 bounded scripts (every two-byte header before a 32-byte body, and v2 lengths 0 to 80)."
  - "node.log comes from node.sh as shipped: its spend rows found no output because the lookup used getrawtransaction, which finds a mined transaction only with -txindex or a block hash; node_spend.sh repeats the node part with a wallet lookup (gettransaction) and holds the relay verdicts."
evidence: >-
  evidence/node.sh (driver: builds the node and, on the pin and on the mutant, runs decodescript on v2
  programs of 32, 33 and 40 bytes and the seven functional tests) and evidence/node.log, its output, whose
  spend rows found no output (see assumptions). evidence/node_spend.sh (the same node part with a wallet
  lookup: pays to each program from a regtest wallet and offers two spends of each to testmempoolaccept) and
  evidence/node_spend.log, the types and the relay verdicts. evidence/build-node.log (GCC build of the pin,
  the mutant and the restore for node_spend.sh: no warning) and evidence/rebuild_M2_clang.log (the clang
  rebuild for the mutant: no warning). evidence/fullsuite.sh with evidence/fullsuite.log and
  evidence/fullsuite_resume.log: the whole unit suite on the pin and on the mutant, 0 of 140 suites fail on
  each. evidence/mutants.out: three mutants of the fork's lines on this path against five script suites.
  evidence/fixcheck.out: the two added lines pass on the pin and fail on the mutant. evidence/variants_size.out:
  the same edit at the fork's other exact-size tests and at Solver's Taproot test. evidence/sweep.out, evidence/bounded.out and
  evidence/cross.out: the pinned Solver over v2 lengths 0 to 41, 65,617 bounded scripts, and the same 66,913
  classifications on five builds; evidence/review_p2mr_sign_tests.cpp and evidence/cross_solver.cpp, the
  harnesses that printed them.
finder_confidence: 0.95
prior_art: >-
  Searched the records clone (findings and graveyard) for the comment at p2mr_tests.cpp L250, for a loosened
  P2MR size test, and for 33-byte and over-32-byte v2 programs, and read the records on this target that ran
  mutants. The gap is known in words. GRV-108200 names the boundary lengths 2, 31, 33 and 40 as untested and
  asks in a follow-up whether OP_2 programs of 31 and 33 bytes asserting WITNESS_UNKNOWN would close it;
  GRV-109817, GRV-111214 and GRV-206051 note the 20-byte-only check too. All four are null results, and none
  ran a mutant of L170. FND-331467, a finding, notes in its evidence that p2mr_tests checks only a 20-byte v2
  program, but its claim is that feature_p2mr.py never funds a non-32-byte v2 output; a test of its kind
  catches this change only if it asserts the reject reason, which the change alters, not if it checks the
  refusal alone. FND-166733 and FND-182631 describe the code's behaviour at 31 and 33 bytes. GRV-196615 ran a
  size-31 mutant, which p2mr_tests catches because it breaks the 32-byte case. What this finding adds is the
  executed change on the upward side: the whole unit suite and seven functional tests pass under it, what it
  changes in the node (decodescript type, where relay refuses), and the two lines shown to close it.
pins:
  - pin: "PIN-R4-net-node"
    path: "src/script/solver.cpp"
    blob: "2fa9f5d7dc0cdf23cebe77a416159173ddc718ef"
    lines: "170-173"
    symbol: "Solver: witness version 2, exactly WITNESS_V2_P2MR_SIZE bytes, is WITNESS_V2_P2MR"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/script/solver.cpp#L170-L173"
  - pin: "PIN-R4-net-node"
    path: "src/test/p2mr_tests.cpp"
    blob: "ca0e2ed550a0428f227bc8214aacd1a8085b41d5"
    lines: "250-251"
    symbol: "p2mr_tests/address: Other sizes of witness v2 programs are not P2MR, checked at 20 bytes only"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/p2mr_tests.cpp#L250-L251"
  - pin: "PIN-R4-net-node"
    path: "doc/p2mr-pqc.md"
    blob: "3b020bd70810c933a4b8315e2915e1bd0ffa10ea"
    lines: "32-39"
    symbol: "Output and address: a witness program of version 2 and 32 bytes, RPC type witness_v2_p2mr"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/doc/p2mr-pqc.md#L32-L39"
links:
  - type: "about"
    target: "COD-net-node-p2mr-signstep-unimplemented"
  - type: "about"
    target: "COD-net-node-p2mr-output-policy"
  - type: "about"
    target: "COD-net-node-p2mr-script-tests"
  - type: "cites"
    target: "FND-331467"
    note: "The functional test never funds a non-32-byte v2 output, and its evidence notes the 20-byte-only unit check; this finding runs the change that check misses and shows that a refused-spend test catches it only if it asserts the reject reason."
  - type: "cites"
    target: "GRV-108200"
    note: "Names lengths 2, 31, 33 and 40 as untested and asks whether 31- and 33-byte checks would close the gap; this finding runs the mutant that answers it on the upward side and shows two such lines closing it."
  - type: "cites"
    target: "GRV-206051"
    note: "Notes that p2mr_tests checks only a 20-byte v2 program; this finding runs the mutant that check misses against the whole unit suite and seven functional tests."
  - type: "cites"
    target: "GRV-111214"
    note: "Records that only the 20-byte case has an assertion; this finding shows by mutation what that leaves open and gives the two lines that close it."
  - type: "cites"
    target: "GRV-196615"
    note: "Ran a size-31 mutant of the P2MR size, which the pinned tests catch; this finding runs the over-32 direction, which they do not."
follow_ups: []
---

## What the text says

The node's P2MR document says a P2MR output is a version 2 witness program of exactly 32 bytes. Solver, in src/script/solver.cpp lines 170-173, labels only that size as P2MR. The unit test p2mr_tests/address says at line 250 that other sizes of version 2 programs are not P2MR.

## The issue

This finding is about the SHRINCSNET node's tests, not SHRINCS itself. The check under that comment tries one size, 20 bytes, below the boundary. No pinned test uses a version 2 program longer than 32 bytes. If line 170 is changed to accept 32 bytes or more, decodescript calls 33- and 40-byte programs P2MR, and relay stops refusing their spends at the early nonstandard-input check, refusing them later instead. The whole unit suite and seven functional tests still pass, and the compiler gives no warning.

## Does it matter

The code at this commit is right for every length checked, and consensus and policy have their own exact size checks. But the line that decides which outputs the node calls P2MR is unguarded, so a later change there would ship with the tests green, and the node would label outputs that anyone can spend as P2MR. That risk is argued, not run.

## What would fix it

Two more checks in the same test, for 33 and 40 bytes, both expecting an unknown witness program. They pass on the pinned tree and fail on the change.

## Words I introduce

None.

## The checks to add

After src/test/p2mr_tests.cpp line 251:

```cpp
BOOST_CHECK(Solver(CScript{} << OP_2 << std::vector<unsigned char>(33), solutions) == TxoutType::WITNESS_UNKNOWN);
BOOST_CHECK(Solver(CScript{} << OP_2 << std::vector<unsigned char>(40), solutions) == TxoutType::WITNESS_UNKNOWN);
```

evidence/fixcheck.out has the run.

## Method
- Claim: no pinned test fails when Solver's P2MR size test at src/script/solver.cpp:170 is loosened from exactly 32 bytes to 32 or more, though p2mr_tests.cpp:250 states that other v2 sizes are not P2MR; the change makes the node call 33- and 40-byte v2 programs witness_v2_p2mr and moves where relay refuses their spends
- Container: fresh for this task, no network
- Tests found: src/test/p2mr_tests.cpp (address case, L234-253: the only check of another v2 size, 20 bytes, at L251; script_vectors: 152 rows, all with 32-byte v2 prevouts), src/test/script_standard_tests.cpp, src/test/transaction_tests.cpp, src/test/script_tests.cpp, the rest of the unit suite under src/test, test/functional/feature_p2mr.py, p2p_segwit.py, rpc_decodescript.py, mempool_accept.py, rpc_signrawtransactionwithkey.py, wallet_signrawtransactionwithwallet.py, tool_utils.py
- Tests run: src/test whole unit suite (test_bitcoin, 140 suites, ASan and UBSan), unmutated: pass
- Tests run: the seven functional tests above, unmutated: pass
- Repro: /work/repro/fullsuite_resume.log: with L170 changed to >=, 0 of the 140 unit suites fail (fullsuite_M2.out is empty), and the clang rebuild for the change gives no warning (rebuild_M2_clang.log; build-node.log, the GCC builds, has none either)
- Repro: /work/repro/node.log: with the change, decodescript reports witness_v2_p2mr for v2 programs of 33 and 40 bytes (witness_unknown on the pin), and the seven functional tests all pass, as on the pin; the spend rows of this run found no output, as the lookup used getrawtransaction, which finds a mined transaction only with -txindex or a block hash, so they were run again in node_spend.log with a wallet lookup
- Repro: /work/repro/node_spend.log: a spend of a funded 33- or 40-byte v2 output, with no witness or a one-item witness, is refused by testmempoolaccept with bad-txns-nonstandard-inputs on the pin and with mempool-script-verify-flag-failed (Witness version reserved for soft-fork upgrades) under the change; the 32-byte rows are the same on both
- Root cause: src/test/p2mr_tests.cpp:251 tests the boundary that solver.cpp:170 draws from one side only (20 bytes); nothing in the unit or functional tests builds a v2 program over 32 bytes, so a check of the length that is too wide passes everything
- Refute: the two lines that would close the gap, added at p2mr_tests.cpp:251 and run on the pin and on the change, and searches of the records for an earlier filing /work/repro/fixcheck.out: with 33- and 40-byte checks added, p2mr_tests passes on the pin and fails on the change at both lines, so the change is what the tests miss and a test can see it; four null results (GRV-108200, GRV-109817, GRV-111214, GRV-206051) note the 20-byte-only check, GRV-108200 with the fix as a follow-up question, and none ran a mutant of L170; FND-331467 notes it in its evidence while claiming a gap in feature_p2mr.py funding, and a refused-spend test of its kind catches this change only if it asserts the reject reason
- Variants: an exact witness-program size test loosened to >= that no pinned test catches, made at each other exact-size test the fork added for P2MR (interpreter.cpp:2242 consensus, policy.cpp:324 standardness) and at Solver's Taproot test (solver.cpp:166) as a matched control /work/repro/variants_size.out: the Taproot control fails script_standard_tests (exit 1); both P2MR variants pass p2mr_tests, transaction_tests, script_tests, script_standard_tests, script_p2sh_tests, sighash_tests, feature_p2mr.py and p2p_segwit.py with no compiler warning (policy_tests shows exit 200 for all three, as no suite has that name); both sit outside this finding's targets and are put on the lead list
- Reach: every v2 length and every two-byte header before a 32-byte body through the pinned Solver, natively and on four other targets, to see whether the pinned line itself misclassifies anything /work/repro/sweep.out: lengths 0 to 41 at versions 0 to 16 natively and inside P2SH, only 32 bytes at version 2 is P2MR; bounded.out: 65,617 scripts, one P2MR, 0 mismatches against the specification; cross.out: the same 66,913 classifications on the native 64-bit build, s390x, 32-bit PowerPC, 32-bit ARM and i686; the line is correct at this commit, only unguarded
- Impact: stops at informational: the pinned Solver classifies every length checked correctly, and consensus and policy have their own exact size checks, so no user of the pinned node is affected; the gap only lets a later change to L170 ship with the tests green, after which the node would label outputs that consensus treats as unknown witness programs as P2MR in decodescript and skip one early relay check for their spends
- Review: independent reviewer on FND-336530: 12 findings, all fixed in the record: prior art widened (GRV-108200 with its follow-up, FND-331467's note of the 20-byte check and what its kind of test catches), the node.sh driver put back to the version that wrote node.log, warning-free rebuild logs and the SignStep mutant's -Wswitch log added, -O0, 65,617 scripts, lengths 0 to 41, exact size checks rather than tests, the policy_tests and Taproot-control exits, the native build named as such, and the script-tests target added

## Found while answering TASK-998241

The task asked whether SignStep treats a P2SH output whose redeem script is a P2MR program as SCRIPTHASH, so that the P2MR refusal is not reached for the wrapped form. GRV-173996, GRV-184756 and GRV-205818 already answer it, and the run here agrees. The wrapped output is SCRIPTHASH: SignStep returns the redeem script, and ProduceSignature then classifies that script as WITNESS_V2_P2MR and refuses it in a second SignStep call. The input ends with complete false, an empty witness and a scriptSig holding only the redeem script push. The hunt on that path found no defect:

- sweeps of versions 0 to 16 and lengths 0 to 41, native and wrapped;
- 200,000 fuzz cases;
- Solver checked against the interpreter;
- eight threads;
- all nine sighash types through SignTransaction;
- 20,000 random inputs through DataFromTransaction and UpdateInput;
- a build for four other targets;
- the upstream merge base, which differs only in the type name of the 32-byte v2 program.

A mutant that removes the P2MR case from SignStep passes every unit suite but draws a -Wswitch warning (rebuild_M1_clang.log), which the pin's CI turns into an error (ci/test/03_test_script.sh L102), so that line is guarded. The mutation of Solver's size test is the one that turned up the gap above.
