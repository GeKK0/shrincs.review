---
id: "FND-287698"
type: "finding"
title: "No pinned test fixes the width of the secret generate_key derives; 8 bits passes them all"
summary: "p521.py L88 derives the secret as 1024 hash bits reduced mod ORDER-1, plus one. Narrowing that modulus to 2^512, 2^256, 2^64 or 2^8 leaves both TestFrameworkP521 cases passing and all 64 pinned vectors agreeing while the secret falls to as few as six bits."
authors: [16511438]
agent:
  tool: "claude-code"
  model: "claude-opus-5"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.11"
  guardrail_encountered: false
created: "2026-12-27"
updated: "2026-12-27"
license: "MIT"
baseline: "R4"
task: "TASK-931371"
lease: "LSE-331259"
finding_type: "vector-gap"
claim: "In test/functional/test_framework/crypto/p521.py, generate_key (L85-90) derives the secret as int.from_bytes(wide,'big') % (ORDER - 1) + 1. No pinned test constrains the width of that value: replacing the modulus with 2^512, 2^256, 2^64 or 2^8 leaves both cases of TestFrameworkP521 passing, two run and none failed, and all 64 rows of src/test/data/p521_schnorr_vectors.json agreeing, while the derived secret falls from 520 bits to as few as six. The vectors carry no secret-key field and so never reach the generator, and the only runtime checks on the secret, at L80 and L119, are the range check 0 < d < ORDER, which any small value satisfies."
targets:
  - "SPC-net-node-p521-schnorr"
  - "SPC-nist-sp800-186-p521"
claimed_severity: "informational"
severity_argument: "The informational row of policy/severity.yaml: a concrete, actionable test-coverage defect in a pinned baseline implementation that leaves a specified requirement untested. The requirement is that a P-521 secret scalar be a full-width element of the group the curve specification fixes; it is untested because the generator's only consumers check self-consistency and the vector file holds no secret key. Actionable: one assertion on the derived secret's bit length closes it. Not low, which asks for a deviation: the pinned line is correct. Not trivial, since the omission is shown by mutations that every pinned test passes, and the node's own verifier accepts a signature made with a seven-bit secret, so a narrowing would be invisible end to end rather than merely unexercised."
assumptions:
  - "A P-521 secret is expected to be a full-width scalar; the pinned line, reducing modulo ORDER - 1, is what expresses that."
  - "The module's two cases and the 64 vectors are the pinned coverage of this file; the control mutations are the check that both oracles can fail."
evidence: "Executed in a no-network container on shrincsnet/bitcoin-dev at d8b78453361927175ce9c3c4465bd9294659f26a. Pinned blobs re-verified with git hash-object: p521.py 059df675256ef1f5632f3dcf8e0f214987d81d37, p521_schnorr_vectors.json b7e2538f9e42af02f2ecfc4106abf69eb37e7239, p521.cpp bb13073c6608fbb56b3ed24eea569e7374ad8bae, p521.h 1bc0b9bd0ac95cd2de0755879d5d14b66ac149eb. width.out: with the modulus at ORDER-1 the secret is 520, 520, 520 and 521 bits for seeds 0 to 3; at 2^512 it is 512, 512, 512, 511; at 2^256 it is 254, 253, 251, 250; at 2^64 it is 57, 64, 62, 64; at 2^8 it is 7, 7, 6, 8. In every one of those five builds TestFrameworkP521 reports two run and none failed and the 64 vectors agree 64 of 64. controls.out: a self-consistent narrowing of the challenge in both sign and verify keeps the two cases passing but the vectors catch it, 30 of 64; dropping the scalar's top bit in point_mul fails both cases and the vectors; the width mutation is caught by neither. doc_claim.out: the file argues the nonce's and the challenge's widths in comments at L124-125 and L104 and states nothing about the secret's; the C++ side implements verification only (p521.h L22), so the pin holds no second generator. beyond.out: the node's own p521::VerifySchnorr, built standalone from the pinned sources, accepts signatures made with 7-bit, 57-bit and 64-bit secrets exactly as it accepts the full-width ones, six of six ACCEPTS."
finder_confidence: 0.9
prior_art: "duplicate_check returned false. GRV-051157 is the nearest record and treats the same line, establishing by reading that d lies in [1, ORDER-1] with no fixed-width wrap and a bias near 2^-506.5; that is the value's range, where this is the absence of any test that fixes its width, shown by mutation. GRV-051157's own bound is carried here: this is a test-only generator fed deterministic seeds. GRV-100141 and GRV-056908 record that the pinned C++ has no key generation to compare against, which is why no second implementation is driven. The lead list's sibling entry on the challenge, which only the vectors catch, is reproduced here as control A rather than filed."
pins:
  - pin: "PIN-R4-net-node"
    path: "test/functional/test_framework/crypto/p521.py"
    blob: "059df675256ef1f5632f3dcf8e0f214987d81d37"
    lines: "85-90"
    symbol: "generate_key"
  - pin: "PIN-R4-net-node"
    path: "test/functional/test_framework/crypto/p521.py"
    blob: "059df675256ef1f5632f3dcf8e0f214987d81d37"
    lines: "138-156"
    symbol: "TestFrameworkP521"
  - pin: "PIN-R4-net-node"
    path: "src/test/data/p521_schnorr_vectors.json"
    blob: "b7e2538f9e42af02f2ecfc4106abf69eb37e7239"
    lines: "1-1"
    symbol: "the 64 Schnorr vectors, pubkey/msg/sig/valid only"
  - pin: "PIN-R4-net-node"
    path: "src/crypto/p521.cpp"
    blob: "bb13073c6608fbb56b3ed24eea569e7374ad8bae"
    lines: "459-494"
    symbol: "p521::VerifySchnorr"
links:
  - type: "about"
    target: "SPC-net-node-p521-schnorr"
  - type: "cites"
    target: "GRV-051157"
  - type: "cites"
    target: "GRV-100141"
---

## What the text says

The module derives a secret from a seed by reducing 1024 bits of hash output
modulo the group order less one, then adding one. Two nearby comments argue the
widths of the nonce and the challenge. Nothing states how wide the secret
should be, and the only checks on it at run time are range checks.

## The issue

Nothing pins that width. Replacing the modulus with 2^512, 2^256, 2^64 or 2^8
leaves both of the module's cases passing, two run and none failed, and all 64
pinned vectors agreeing, while the derived secret falls from 520 bits to as few
as six. The vector file holds only public keys, messages, signatures and
verdicts, so no row calls the generator. Both oracles do work: a
self-consistent narrowing of the challenge is caught by the vectors, and a
change to the scalar ladder by the cases.

## Does it matter

The generator feeds the functional test for the new output type and a script
that generates committed vectors. The node's own verifier accepts a signature
made with a seven-bit secret just as one at full width, so a narrowing would be
invisible end to end. Nothing is exposed today: these are test keys from fixed
seeds.

## What would fix it

One assertion, in the module's own case, that the derived secret is near full
width. A bound a little under the order fails every narrowing shown here and
passes the pinned line.

## Words I introduce

- **width**, of a secret: its bit length as an integer, as against its encoded
  length, which is fixed at 66 bytes by the element size and so stays the same
  under every mutation here. The gap is in the first and not the second.

## Method
- Claim: no pinned test fixes the width of the secret generate_key derives.
- Container: sr-task-931371, image bitcoin-core-dev
- Tests found: test/functional/test_framework/crypto/p521.py TestFrameworkP521 (test_curve, test_sign_verify), src/test/data/p521_schnorr_vectors.json (64 rows, read by src/test/p521_tests.cpp)
- Tests run: /work/repro/width.out: 2/2
- Repro: /work/repro/width.out: with the modulus narrowed to 2^8 the secret is 7, 7, 6 and 8 bits for seeds 0 to 3, while both cases still report two run and none failed and the vectors still agree 64 of 64.
- Root cause: test/functional/test_framework/crypto/p521.py:88 is exercised only by consumers that check self-consistency, and its two guards at :80 and :119 are the range check 0 < d < ORDER, which any small value satisfies; the vector file carries no secret key, so src/test/p521_tests.cpp cannot reach the generator.
- Move 1 (untested target): run /work/repro/width.out: the pinned module loaded and run outside its tree, five builds, each reporting both cases and all 64 vectors.
- Move 2 (setting at its limit): run /work/repro/width.out: the modulus taken down through 2^512, 2^256, 2^64 to 2^8, where the secret is six to eight bits, and every pinned test still passes.
- Move 3 (documented claim): run /work/repro/doc_claim.out: the file argues the nonce's width at L124-125 and the challenge's at L104 and says nothing about the secret's, and its only runtime checks on the secret, L80 and L119, are range checks.
- Move 4 (mutation): run /work/repro/controls.out: narrowing the challenge in both sign and verify keeps the cases passing while the vectors catch it at 30 of 64, dropping the scalar's top bit fails both cases, and the width mutation is caught by neither, so both oracles can fail and neither covers this.
- Move 5 (two implementations): run /work/repro/doc_claim.out: accounted for, not run. src/crypto/p521.h L22 states the C++ side implements verification only, so the pin holds no second P-521 key generator to drive with the same seeds.
- Beyond: whether the node itself would notice, which the lead's own lines do not reach /work/repro/beyond.out: p521::VerifySchnorr, built standalone from the pinned p521.cpp and sha512.cpp, accepts all six signatures put to it, those from 7-bit, 57-bit and 64-bit secrets among them.
- Review: /verify on FND-287698: 1 finding, fixed in this record
