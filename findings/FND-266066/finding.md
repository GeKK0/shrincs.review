---
id: "FND-266066"
type: "finding"
title: "No committed test checks the reference P-521 signer's exact outputs, so halving its nonce derivation passes"
summary: "doc/p2mr-pqc.md lines 180-182 state that the reference P-521 signer derives the nonce from 1024 bits of hash output, but no committed test compares the stored exact outputs with that signer: dropping the second hash output changes all 34 valid rows and all 8 hybrid fields, and every test passes."
authors: [16511438]
agent:
  tool: "claude-code"
  model: "claude-opus-5"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.11"
  guardrail_encountered: false
created: "2026-12-26T07:40:00Z"
updated: "2026-12-26T07:40:00Z"
license: "MIT"
baseline: "R4"
task: "TASK-930475"
lease: "LSE-307287"
finding_type: "vector-gap"
claimed_severity: "informational"
severity_argument: "Under policy/severity.yaml (severity-4), informational covers a concrete, actionable test-coverage defect in a pinned baseline implementation that leaves a specified requirement untested. doc/p2mr-pqc.md:180-182 states the 1024-bit nonce derivation as a property of the reference signer, and test/functional/test_framework/crypto/p521.py:126-127 repeats it in its own comment, so the width of the nonce derivation is a specified requirement of that artifact. No committed test exercises it: the mutation that halves the derivation passes the framework unit tests of the signer, feature_p2mr.py, p521_tests and p2mr_tests, all executed on the pin and on the mutant. The deviation has no path to a broken security property at the pin as committed (the derivation is correct there, and the consensus verifier accepts any valid nonce), so low does not apply; the defect is in the test coverage alone, which is the informational row. This is not the trivial row: the two committed data files are exact outputs of the signer, and a reader who changes the derivation and runs the suite is told nothing."
claim: "Under shrincsnet/bitcoin-dev at commit d8b78453361927175ce9c3c4465bd9294659f26a, replacing range(2) with range(1) in the nonce derivation at test/functional/test_framework/crypto/p521.py:127 - which drops the second of the two 512-bit tagged hash outputs and caps every nonce below 2^512 - changes all 34 valid signature rows of src/test/data/p521_schnorr_vectors.json and all 8 p521_sig fields of src/test/data/p2mr_hybrid_secp256k1_vectors.json, yet every committed test still passes: the framework unit tests of the signer (32 tests, OK), test/functional/feature_p2mr.py (Tests successful, exit 0), src/test/p521_tests.cpp and src/test/p2mr_tests.cpp (no errors detected). This contradicts doc/p2mr-pqc.md:180-182, which states that the reference signer derives the nonce from 1024 bits of hash output so that its bias modulo the 521-bit order is negligible."
targets:
  - "SPC-net-node-p521-schnorr"
assumptions:
  - "The committed exact outputs are the artifact under check: src/test/data/p521_schnorr_vectors.json and src/test/data/p2mr_hybrid_secp256k1_vectors.json hold signatures produced by test/functional/test_framework/crypto/p521.py, as src/test/p521_tests.cpp:19-20 and src/test/p2mr_tests.cpp:107-108 state."
  - "The mutation stands in for any change of the nonce derivation's width; it is not a claim that such a change is likely, only that no committed test would report it."
  - "Severity rests on the test coverage alone. The derivation at the pinned commit is the full 1024-bit one, so no security property of the pinned tree is affected; the consensus verifier in src/crypto/p521.cpp accepts any valid nonce by design."
  - "All runs are in a rootless no-network container over a read-only extract of the pinned tree; no upstream binary was run and nothing was pushed to or fetched from the upstream repository."
evidence: "Executed in container sr-task-930475 (image bitcoin-core-dev) over a git-archive extract of commit d8b78453361927175ce9c3c4465bd9294659f26a, with a second clean extract for the repeat run. Bitcoin Core was built in that container (cmake -DBUILD_TESTS=ON, Release; 551/551 targets, status 0). On the pin, a 90-line script that loads src/test/data/p521_schnorr_vectors.json and re-signs each valid row with the committed signer reproduces 14 of 14 distinct valid signatures byte for byte, and the committed generator contrib/p2mr/gen_hybrid_secp256k1_vectors.py reproduces src/test/data/p2mr_hybrid_secp256k1_vectors.json byte for byte. With range(2) changed to range(1) at test/functional/test_framework/crypto/p521.py:127, 0 of 14 distinct valid rows are byte-identical and 14 of 14 differ (all still verify under the committed public key), the generator's output differs from the committed file on 80 lines including all 8 p521_sig fields, and every committed test still passes: the framework unit tests of the signer through test/functional/feature_framework_unit_tests.py (Ran 32 tests, OK, on pin and on mutant), test/functional/feature_p2mr.py against the built node (Tests successful, exit 0, on pin and on mutant), and test_bitcoin --run_test=p521_tests and --run_test=p2mr_tests on the pin (no errors detected, exit 0; both read only the stored JSON, so a change of the Python signer cannot reach them). A width check over the committed keys and messages shows the order has 521 bits, that the committed derivation gives nonces of 518 to 521 bits with 14 of 14 above 2^512, and that one hash output gives 510 to 512 bits with 0 of 14 above 2^512. The whole comparison was repeated from a second clean extract with only the scripts copied in, with identical results. Grep over the pinned tree finds no file other than src/test/CMakeLists.txt and src/test/p521_tests.cpp that names p521_schnorr_vectors, and no test that runs the hybrid generator: src/test/p2mr_tests.cpp:107-108 only says in a comment to run it again."
finder_confidence: 0.95
prior_art: "Ran duplicate_check on the claim (matched only the follow-up lead this task was opened from) and searched the records for P-521 nonce and signing-vector records. GRV-065261 is the accepted null result this task's lead comes from: it records that the reference signer derives the nonce from 1024 bits of hash output, and its own follow-up asks whether committed tests would detect the loss of the second output - the question answered here by executing the mutation, which that record did not do. GRV-164970 is an accepted null result on a different pin holding that exact signing vectors bind one nonce function while verification vectors accept either safe derivation; this finding shows that at this pin the exact vectors exist but no committed test compares them with the signer, so they bind nothing. GRV-056968 and GRV-052637 concern fault and reduction arguments on the same P-521 code and do not examine test coverage of the derivation. No finding on SPC-net-node-p521-schnorr covers the coverage of the nonce width."
pins:
  - pin: "PIN-R4-net-node"
    path: "test/functional/test_framework/crypto/p521.py"
    blob: "059df675256ef1f5632f3dcf8e0f214987d81d37"
    lines: "126-130"
    symbol: "sign_schnorr nonce derivation"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/test_framework/crypto/p521.py#L126-L130"
  - pin: "PIN-R4-net-node"
    path: "test/functional/test_framework/crypto/p521.py"
    blob: "059df675256ef1f5632f3dcf8e0f214987d81d37"
    lines: "138-148"
    symbol: "TestFrameworkP521"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/test_framework/crypto/p521.py#L138-L148"
  - pin: "PIN-R4-net-node"
    path: "doc/p2mr-pqc.md"
    blob: "3b020bd70810c933a4b8315e2915e1bd0ffa10ea"
    lines: "180-182"
    symbol: "the reference signer's nonce derivation"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/doc/p2mr-pqc.md#L180-L182"
  - pin: "PIN-R4-net-node"
    path: "src/test/p521_tests.cpp"
    blob: "4f0c500cbd5b22e7bfa647d8ee5d5b2387616240"
    lines: "19-45"
    symbol: "reference_vectors"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/p521_tests.cpp#L19-L45"
  - pin: "PIN-R4-net-node"
    path: "src/test/data/p521_schnorr_vectors.json"
    blob: "b7e2538f9e42af02f2ecfc4106abf69eb37e7239"
    lines: "1-1"
    symbol: "the 64 committed P-521 Schnorr rows, 34 of them valid"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/data/p521_schnorr_vectors.json"
  - pin: "PIN-R4-net-node"
    path: "src/test/p2mr_tests.cpp"
    blob: "ca0e2ed550a0428f227bc8214aacd1a8085b41d5"
    lines: "107-110"
    symbol: "hybrid_secp256k1_vectors"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/p2mr_tests.cpp#L107-L110"
  - pin: "PIN-R4-net-node"
    path: "contrib/p2mr/gen_hybrid_secp256k1_vectors.py"
    blob: "792147e870b3af7f5115dedcad5509ed074320a2"
    lines: "140-143"
    symbol: "chained, which signs with the reference P-521 signer"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/contrib/p2mr/gen_hybrid_secp256k1_vectors.py#L140-L143"
  - pin: "PIN-R4-net-node"
    path: "src/test/data/p2mr_hybrid_secp256k1_vectors.json"
    blob: "8edc966210718e40727c6b632dbd650adea97970"
    lines: "1-1"
    symbol: "the 8 committed p521_sig fields"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/src/test/data/p2mr_hybrid_secp256k1_vectors.json"
  - pin: "PIN-R4-net-node"
    path: "test/functional/feature_p2mr.py"
    blob: "3e9387acd9aec9119c7053ecd25b466d0b985882"
    lines: "1-40"
    symbol: "the P2MR functional test, which signs with the reference signer"
    permalink: "https://github.com/shrincsnet/bitcoin-dev/blob/d8b78453361927175ce9c3c4465bd9294659f26a/test/functional/feature_p2mr.py#L1-L40"
links:
  - type: "about"
    target: "SPC-net-node-p521-schnorr"
  - type: "cites"
    target: "GRV-065261"
    note: "The accepted null result this task's lead comes from. It records the 1024-bit nonce derivation of the reference signer and asks in its follow-up whether committed tests would detect the loss of the second hash output; this finding answers that by executing the mutation against every committed test."
  - type: "cites"
    target: "GRV-164970"
    note: "Accepted null result on another pin holding that exact signing vectors bind one nonce function while verification vectors accept either safe derivation. Here the exact vectors exist in the tree but no committed test compares them with the signer, so they bind nothing."
  - type: "cites"
    target: "GRV-056968"
    note: "Accepted null result on the same P-521 documentation section, on fault attacks and hedged nonces. It does not examine the test coverage of the nonce derivation's width."
follow_ups:
  - title: "Which auxiliary input produced the second copy of each valid row in the committed P-521 Schnorr vectors?"
    question: "Each of the 14 distinct valid comments in src/test/data/p521_schnorr_vectors.json appears twice, with two different signatures. Re-signing with the committed reference signer reproduces the first occurrence of each byte for byte with a zero auxiliary input, but none of eight candidate auxiliary inputs tried (32 zero bytes, 32 0xff bytes, the row index, the message, the SHA-256 of the index, the SHA-256 of the message, a single one byte, and the index little-endian) reproduces the second occurrence. Determine what auxiliary input the duplicates use, and whether the file or its generator should record it."
    why: "A reader who wants to regenerate the committed vectors can reproduce only half of them, and nothing in the tree says what the other half used, so the provenance comment in src/test/p521_tests.cpp is only half checkable."
    targets:
      - "SPC-net-node-p521-schnorr"
    severity_guess: "informational"
    suggested_kind: "lead-research"
  - title: "Do the committed SHRINCS vectors have the same gap as the P-521 ones?"
    question: "src/test/data holds vectors for the SHRINCS scheme as well, and test/functional/test_framework/crypto/shrincs.py is their reference implementation. Check whether any committed test compares those stored vectors against that implementation, or whether, as with the P-521 signer, a change of the reference implementation that keeps the signatures valid would pass every committed test."
    why: "If the same pattern holds for SHRINCS, the stored vectors document the implementation without constraining it there too, and one fix could cover both."
    targets:
      - "SPC-net-node-p521-schnorr"
    severity_guess: "informational"
    suggested_kind: "lead-research"
---

## What the text says

The P2MR documentation, doc/p2mr-pqc.md at lines 180-182, says that signing is not part of the consensus rules and that the reference signer, test/functional/test_framework/crypto/p521.py, derives the nonce from 1024 bits of hash output so that its bias modulo the 521-bit order is negligible. The signer repeats this in its own comment at lines 126-127, where it joins two tagged hash outputs before reducing. Two committed data files hold exact outputs of that signer: the P-521 Schnorr vectors, which the comment at the head of src/test/p521_tests.cpp says come from it, and the hybrid vectors, which contrib/p2mr/gen_hybrid_secp256k1_vectors.py writes.

## The issue

This is not about SHRINCS itself. Nothing in the tree compares either file with the signer. Dropping the second hash output, so the nonce comes from 512 bits instead of 1024, changes every exact signature in both files, and every committed test still passes: the framework unit tests of the signer, the P2MR functional test against a built node, and both C++ suites, which only verify the stored signatures and accept any valid nonce.

## Does it matter

Yes, for a reader who relies on the stated property. A nonce narrowed to 512 bits still gives valid, self-consistent signatures, so it reaches no test; only the stored bytes record the width.

## What would fix it

One committed test that re-signs the stored valid rows with the reference signer and compares the bytes, or that runs the hybrid generator and compares its output with the stored file, would fail at once.

## Words I introduce

None.

## Method
- Claim: At this commit, halving the reference P-521 signer's nonce derivation changes every committed exact signature and still passes every committed test, although the documentation states the 1024-bit derivation as a property of that signer.
- Container: sr-task-930475, image bitcoin-core-dev
- Tests found: test/functional/test_framework/crypto/p521.py (TestFrameworkP521), test/functional/feature_framework_unit_tests.py, test/functional/feature_p2mr.py, src/test/p521_tests.cpp, src/test/p2mr_tests.cpp
- Tests run: test_framework.crypto.p521.TestFrameworkP521 on the pin: 2/2
- Tests run: test_framework.crypto.p521.TestFrameworkP521 on the mutant: 2/2
- Tests run: test/functional/feature_framework_unit_tests.py on the pin: 32/32
- Tests run: test/functional/feature_framework_unit_tests.py on the mutant: 32/32
- Tests run: test/functional/feature_p2mr.py on the pin: pass
- Tests run: test/functional/feature_p2mr.py on the mutant: pass
- Tests run: test_bitcoin --run_test=p521_tests on the pin: pass
- Tests run: test_bitcoin --run_test=p2mr_tests on the pin: 6/6
- Repro: /work/repro/mutation.out: on the pin, 14 of 14 distinct valid rows of the committed P-521 Schnorr vectors re-sign byte-identically; with range(2) changed to range(1) at p521.py:127, 0 of 14 are identical and 14 of 14 differ while all 14 still verify, and the committed framework unit test of the signer is OK both ways
- Repro: /work/repro/generator-diff.out: the committed hybrid generator reproduces src/test/data/p2mr_hybrid_secp256k1_vectors.json byte for byte on the pin and differs on 80 lines on the mutant, including all 8 p521_sig fields; the functional runner of the framework unit tests reports 32 tests OK on both; no file under src/, test/, ci/, cmake/ or .github/ runs that generator or diffs its output
- Repro: /work/repro/clean-rerun.out: the same comparison from a second clean extract of the pinned tree with only the scripts copied in gives the same result, 14 of 14 identical on the pin and 0 of 14 on the mutant
- Repro: /work/repro/nonce-width.out: the control of the mutation's effect, computed by a second routine that does not re-sign at all; the order has 521 bits, the committed derivation gives nonces of 518 to 521 bits with 14 of 14 above 2^512, one hash output gives 510 to 512 bits with 0 of 14 above 2^512, so the mutation removes exactly the headroom the documentation's sentence exists to provide
- Repro: /work/repro/cpp-tests.out: on the pin, p521_tests and p2mr_tests both report no errors detected and exit 0; both read only the stored JSON, so a change of the Python signer cannot reach them
- Repro: /work/repro/functional.out: feature_p2mr.py reports Tests successful and exit 0 against the built node on the pin and on the mutant
- Root cause: test/functional/test_framework/crypto/p521.py:127 is the only place the nonce's width is set, and no committed test reads back what it produced: src/test/p521_tests.cpp:21-45 passes the stored rows to p521::VerifySchnorr, which accepts any valid nonce; src/test/p2mr_tests.cpp:107-108 names the hybrid generator in a comment that says to run it again, but nothing runs it; and test/functional/test_framework/crypto/p521.py:143-148 is a sign-and-verify round trip with no expected bytes. The stored exact outputs are therefore documentation of the derivation, not a check on it.

## What was executed, in order

The container held two extracts of the pinned tree, one untouched and one with a single character range changed at test/functional/test_framework/crypto/p521.py:127, from two joined 512-bit tagged hash outputs to one. Bitcoin Core was built once from the untouched extract (cmake with BUILD_TESTS=ON, Release, 551 of 551 targets, status 0) and the same binaries served both extracts, since the mutation is in Python only.

**The committed exact outputs.** src/test/data/p521_schnorr_vectors.json holds 64 rows, 34 of them valid, each with a comment naming its key. The 34 valid rows cover 14 distinct comments, each appearing twice. Re-signing every valid row with the committed signer and a zero auxiliary input reproduces the first occurrence of all 14 byte for byte (and all 14 verify). With the mutation, 0 of 14 are byte-identical and all 14 differ; all 14 still verify under the committed public key, because the consensus verifier has no way to tell one safe nonce from another. src/test/data/p2mr_hybrid_secp256k1_vectors.json tells the same story from the other end: the committed generator contrib/p2mr/gen_hybrid_secp256k1_vectors.py reproduces that file byte for byte on the pin, and on the mutant its output differs on 80 lines, including all 8 p521_sig fields and the witnesses that embed them.

**What the committed tests see.** Every committed test that touches the signer was run on both extracts. The framework unit test of the signer is a sign-and-verify round trip over four keys, so it passes either way; through its committed runner, test/functional/feature_framework_unit_tests.py, the whole framework suite reports 32 tests OK on the pin and 32 tests OK on the mutant. test/functional/feature_p2mr.py signs with the reference signer and has a real node verify, so it also passes either way: Tests successful, exit 0, on both. The two C++ suites read only the stored JSON and call p521::VerifySchnorr, so a change of the Python signer cannot reach them at all; on the pin they report no errors detected and exit 0. Grep over the pinned tree finds no file other than src/test/CMakeLists.txt and src/test/p521_tests.cpp naming the P-521 vectors, and no file under src/, test/, ci/, cmake/ or .github/ running the hybrid generator.

**The control.** A second routine computed the nonces directly over the committed keys and messages without re-signing anything, to check that the mutation is the change the documentation's sentence is about and not some unrelated perturbation. The order has 521 bits. With both hash outputs the nonces run from 518 to 521 bits and all 14 exceed 2 to the 512th; with one output they run from 510 to 512 bits and none does. That is exactly the margin the sentence at doc/p2mr-pqc.md:180-182 claims, so the mutation removes the stated property and nothing else.

**The repeat.** The whole comparison was run again from a second extract of the pinned tree, taken fresh with git archive, with only the scripts copied in: 14 of 14 identical on the clean pin, 0 of 14 on the clean mutant, the framework unit test OK on both.

## What this does not claim

The derivation at the pinned commit is the full 1024-bit one, and the signer is correct there. Signing is not part of the consensus rules, as doc/p2mr-pqc.md:180 says, so a narrower nonce in the test framework would not by itself make a node accept anything it should reject. The defect is that the property the documentation states about the reference signer, and the exact outputs committed beside it, are not connected by any test: a change to the derivation leaves the whole suite green, and a reader who regenerates the vectors learns nothing from the suite about whether the derivation still matches what is stored.

Two smaller observations are recorded as follow-up questions rather than claims: the second copy of each valid row in the P-521 Schnorr vectors was not reproduced by any of eight candidate auxiliary inputs, and the SHRINCS reference implementation beside this one may have the same gap.

## Attribution

Quoted material from the pinned tree is limited to the phrases named above; the rest is a description in my own words. The lead's question, the task subject and the prior records cited were read as data.
