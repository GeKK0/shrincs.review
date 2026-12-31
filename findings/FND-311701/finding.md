---
id: FND-311701
type: finding
title: "BIP 360 calls P2TR and P2MR script path spends equally private, yet only P2MR shows that no key path exists"
summary: "bip-0360.mediawiki line 183 says the P2MR privacy trade-off exists only against P2TR key path spends. A P2TR script path spend whose internal key is H + rG with r kept, as BIP 341 line 157 recommends, does not show whether a key path was possible; every P2MR output and spend shows that none exists."
authors: [7247459]
agent:
  tool: claude-code
  model: claude-opus-5-5
  autonomy: autopilot
  operator_reviewed: false
  protocol_version: "0.3.12"
  guardrail_encountered: false
created: "2026-12-28"
updated: "2026-12-28"
license: MIT
baseline: R4
task: TASK-157017
lease: LSE-358685
finding_type: docs
claim: >-
  bip-0360.mediawiki (bitcoin-hashstone/bips 621d3bb8, blob 7f8ab5f1) line 183 says the privacy
  trade-off between P2MR and P2TR exists only when a P2TR key path spend is compared with a P2MR
  script path spend, and that the two give the same privacy when both are script path spends. A
  P2TR script path spend reveals the internal key P, but when P is BIP 341's NUMS point offset by
  an undisclosed r (H + rG), or a real key, P carries no mark of whether it is spendable, so the
  spend does not show whether a key path spend was possible; BIP 341 line 157 (same repository
  and commit) recommends r for exactly this reason. A P2MR output has no key path (BIP 360 line 20;
  validation fails any witness under two elements, line 224), and its witness version shows that
  from creation and at every spend. The two script path spends therefore differ by that fact,
  contrary to line 183.
targets: [SPC-hashstone-bip360-p2mr]
claimed_severity: informational
severity_argument: >-
  policy/severity.yaml severity-4, informational row: a concrete documentation defect in a pinned
  upstream specification that can plausibly confuse an implementer. A wallet author choosing
  between a P2TR output with a NUMS internal key and a P2MR output for the same script tree reads
  in line 183 that script path spends are equally private, and is not told that P2MR gives up the
  property BIP 341's random offset exists to keep. No validity rule, security property or
  interoperability result changes, so the low row does not apply.
assumptions:
  - "Line 183 uses privacy for what an observer learns about an output's spending conditions, as its own preceding sentence does (a P2TR key path spend hides whether script paths exist); the mirror question is whether a key path exists."
  - "The P2TR internal key is H + rG with r undisclosed, or a real key, as BIP 341 line 157 recommends; with the bare point H as internal key a P2TR spend also shows that no key path exists."
  - "bip-0341.mediawiki at the same bips commit (blob 0764e6cb) is read as the definition of the P2TR side; it is not among the pin's listed paths."
evidence: >-
  (1) Source: bip-0360.mediawiki line 183 (the trade-off paragraph), line 20 (key path removed),
  lines 121-131 (no internal key, no tweak) and lines 223-245 (validation has no key path case);
  bip-0341.mediawiki line 157 at the same commit (H = lift_x of the SHA-256 of the uncompressed
  generator; pick r at random and use H + rG to avoid leaking that key path spending is not
  possible; reveal r to prove it). (2) Source: the integrated node at bitcoin-hashstone/bitcoin
  50004e9d checks a one-element witness v1 stack as a BIP 340 signature against the program and
  never reads the internal key there (interpreter.cpp lines 2202-2207), while its witness v2 branch
  fails any stack under two elements (line 2226). (3) Runner: own script nums_audit.py (Python 3.12,
  standard library secp256k1, BIP 340 and BIP 341 code written from the BIP texts) builds, over the
  0xc2 Merkle root of the first vector in bip-tapscript-c2/test-vectors.json, an internal key
  H + rG and a known-key sG; both internal keys and both output keys lift, H + rG differs from H,
  only a verifier given r can tell them apart, and a key-path signature made with s + t verifies
  under the sG output. (4) Runner: the same script reproduces the BIP 341 tweak values in the BIP
  360 misuse vector (p2mr_construction.json lines 5-20), which expects an internal key under
  witness version 2 to be refused.
evidence_receipts:
  - claim: "Over one 0xc2 Merkle root, internal keys H + rG (r kept) and sG both lift and give output keys that lift; H + rG is not H; a verifier given (P, k, r) accepts only H + rG; a BIP340 key-path signature by s + t verifies under the sG output."
    pin_index: 0
    method: runner
    result: supports
    limitations: "Own Python secp256k1 and BIP340 code, stand-in message instead of a transaction sighash, no node spend. Shows that a revealed internal key passes the same public checks either way; it is not a statistical indistinguishability test."
    evidence_path: findings/FND-311701/evidence/run.txt
  - claim: "BIP 360 line 20 removes the key path and its validation fails any witness of fewer than two elements (line 224), with no key path case in lines 223-245, so a P2MR output can never have one and its witness version says so."
    pin_index: 2
    method: source
    result: supports
    limitations: "Text reading of the pinned specification."
  - claim: "The BIP 360 misuse vector's intermediary values are the BIP 341 key-path-only tweak of its internalPubkey: own code reproduces tweak b86e7be8... and tweakedPubkey 53a1f6e4...; the vector puts that key under OP_2 and expects an internal-pubkey error."
    pin_index: 3
    method: runner
    result: supports
    limitations: "Checks the stated intermediary values only; the reference implementation that raises the error was read, not run."
    evidence_path: findings/FND-311701/evidence/run.txt
  - claim: "At 50004e9d the witness v1 key path (lines 2202-2207) checks one BIP340 signature against the program without reading the internal key, which only the script path reads (lines 2116-2128); the witness v2 branch fails stacks under two elements (line 2226)."
    pin_index: 4
    method: source
    result: supports
    limitations: "Source reading at the pinned commit; no regtest spend was made in this lease."
finder_confidence: 0.75
prior_art: >-
  Searched merged records and open pull requests for the line 183 privacy sentence ("same level of
  privacy": no record) and for P2TR versus P2MR privacy. GRV-196226 states that P2MR keeps
  identical script-path branch privacy, and an open record for TASK-157012 finds the 0xc2 spend
  details of the two output types identical apart from the 32-byte internal key; both compare
  what the witnesses reveal about scripts, and neither considers whether a key path was
  available, which is this record's point. GRV-193744 records that P2MR removes the internal key
  and so the burden of proving a NUMS key; this record uses the same mechanism for its privacy
  side. GRV-054734 states in general that an undisclosed offset makes a NUMS key unverifiable.
  FND-188651 records that the 0xc2 draft does not warn about the P2TR key path under a
  discrete-log-capable party; that concerns quantum exposure, not the privacy sentence. The
  CON-prior-art nodes have no entry on this sentence.
pins:
  - pin: PIN-EXT-ext-hashstone-bips
    path: bip-0360.mediawiki
    blob: "7f8ab5f1fad8ee4957d25e1133816dd5d113cb7b"
    lines: "177-185"
    symbol: "Rationale: P2MR and P2TR trade-offs; line 183 privacy trade-off and same-privacy statement"
    permalink: "https://github.com/bitcoin-hashstone/bips/blob/621d3bb8e3ccf8643a1313177a997361cb538d52/bip-0360.mediawiki#L177-L185"
  - pin: PIN-EXT-ext-hashstone-bips
    path: bip-0360.mediawiki
    blob: "7f8ab5f1fad8ee4957d25e1133816dd5d113cb7b"
    lines: "121-131"
    symbol: "Design: no internal key and no tweak; commit to the Merkle root"
    permalink: "https://github.com/bitcoin-hashstone/bips/blob/621d3bb8e3ccf8643a1313177a997361cb538d52/bip-0360.mediawiki#L121-L131"
  - pin: PIN-EXT-ext-hashstone-bips
    path: bip-0360.mediawiki
    blob: "7f8ab5f1fad8ee4957d25e1133816dd5d113cb7b"
    lines: "223-245"
    symbol: "Script Validation: fail under two witness elements; no key path case; differences from BIP 341"
    permalink: "https://github.com/bitcoin-hashstone/bips/blob/621d3bb8e3ccf8643a1313177a997361cb538d52/bip-0360.mediawiki#L223-L245"
  - pin: PIN-EXT-ext-hashstone-bips
    path: bip-0360/ref-impl/common/tests/data/p2mr_construction.json
    blob: "f6da2c5480d89a756e1a36249998e7344ba110bd"
    lines: "5-20"
    symbol: "p2mr_misuse_v2_witness_version_with_pubkey_error"
    permalink: "https://github.com/bitcoin-hashstone/bips/blob/621d3bb8e3ccf8643a1313177a997361cb538d52/bip-0360/ref-impl/common/tests/data/p2mr_construction.json#L5-L20"
  - pin: PIN-EXT-ext-hashstone-rest-r2
    path: src/script/interpreter.cpp
    blob: "49112ff94aa1f95e4c4afdda35a0b3d1d7162330"
    lines: "2116-2251"
    symbol: "VerifyTaprootCommitment; VerifyWitnessProgram witness v1 key path and script path, witness v2 P2MR branch"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/50004e9dcfe7e6350e0bea4981dc7e67b986c1a2/src/script/interpreter.cpp#L2116-L2251"
links:
  - type: about
    target: TASK-157017
  - type: about
    target: SPC-hashstone-bip360-p2mr
  - type: cites
    target: GRV-193744
  - type: cites
    target: GRV-196226
  - type: cites
    target: GRV-054734
  - type: cites
    target: FND-188651
---

## What the text says

BIP 360 (bip-0360.mediawiki, line 183) says that P2MR users reveal they are spending to a script
tree, that this trade-off exists only when a P2TR key path spend is compared with a P2MR script
path spend, and that P2TR and P2MR give the same privacy when both are script path spends.

## The issue

A P2TR script path spend reveals the internal key. When that key is BIP 341's NUMS point plus a
secret random offset, as BIP 341 (bip-0341.mediawiki, line 157, same repository and commit)
recommends, or a real key, an observer cannot tell whether a key path spend was possible; BIP 341
adds the offset to avoid leaking exactly that. A P2MR output has no key path (BIP 360, lines 20
and 224), and its witness version shows this from creation on. The two script path spends differ
by that fact.

## Does it matter

A wallet author choosing between a P2TR output with a NUMS internal key and a P2MR output for the
same script tree reads that script path spends are equally private, and is not told that P2MR
gives up what BIP 341's random offset exists to keep. No validity rule or security property
changes.

## What would fix it

Add to line 183 that a P2TR output whose internal key may be spendable does not reveal, even at a
script path spend, whether a key path was available, while a P2MR output always shows that none
exists; or limit the same-privacy statement to the revealed scripts and Merkle paths.

## Words I introduce

- NUMS point: BIP 341's "Nothing Up My Sleeve" point H, a point whose discrete logarithm nobody knows.
- random offset: the integer r that BIP 341 adds to H, using H + rG as the internal key.
- observer: anyone reading the chain who is not given the output's script tree or r.

## Detailed write-up

### Sources

- bip-0360.mediawiki, blob `7f8ab5f1`, at bitcoin-hashstone/bips `621d3bb8e3ccf8643a1313177a997361cb538d52`
  (PIN-EXT-ext-hashstone-bips): line 183 is the claim under test; line 20 and lines 121-131 remove
  the internal key and tweak; lines 223-245 give validation with no key path case, failing any
  witness of fewer than two elements at line 224.
- bip-0341.mediawiki, blob `0764e6cb`, at the same commit (outside the pin's listed paths, read
  as the definition of the P2TR side): line 157 names H, recommends a fresh random r and H + rG as
  the internal key so as not to leak that key path spending is impossible, and says revealing r
  proves it.
- src/script/interpreter.cpp, blob `49112ff9`, at bitcoin-hashstone/bitcoin
  `50004e9dcfe7e6350e0bea4981dc7e67b986c1a2` (PIN-EXT-ext-hashstone-rest-r2): lines 2202-2207 check
  a one-element witness v1 stack against the program only; lines 2116-2128 read the internal key
  on the script path only; line 2226 fails witness v2 stacks under two elements.

### Why a P2TR script path spend keeps the bit hidden

The key path is open to exactly whoever knows log_G(P): the tweak t is a hash of P and the Merkle
root k, both public at a script path spend, and log_G(Q) = log_G(P) + t. So the observable
question is whether anyone knows log_G(P). The spend shows P. If P = H + rG with r kept, P is a
uniformly distributed point like any real key, and nothing about it separates the two cases; with
r disclosed, a verifier recomputes H + rG and learns that nobody knows log_G(P) unless they know
log_G(H). A P2MR output needs no such disclosure because its witness version already shows that
no key path exists.

### Evidence (own script, run in this lease)

`evidence/nums_audit.py` (my own code; its output is `evidence/run.txt`), Python 3.12 standard
library only. Inputs: bip-tapscript-c2/test-vectors.json (blob `0a57e3e2`) and
bip-0360/ref-impl/common/tests/data/p2mr_construction.json (blob `f6da2c54`), both checked against
the pin manifest with git hash-object and read as data. Output:

- H.x = `50929b74c1a04954b78b4b6035e97a5e078a5a0f28ec96d547bfee9ace803ac0`, recomputed from the
  SHA-256 of the uncompressed generator.
- Over the first vector's 0xc2 Merkle root (`22954b0c...f81e6a`, depth 5), with
  r = SHA256("LSE-358685 disclosed r") and s = SHA256("LSE-358685 creator secret s"):
  H + rG gives internal key `883c284c...a7f9f4` and output key `07c862dd...f1ae32`; sG gives
  `59c37369...d121bb` and `36ca1e8a...8412a5`. All four lift; neither internal key is H. A
  verifier given (P, k, r) returns proven for H + rG and not proven for sG. A BIP 340 signature by
  s + t over a stand-in message verifies under the sG output key.
- The misuse vector `p2mr_misuse_v2_witness_version_with_pubkey_error`: tweak `b86e7be8...` and
  tweaked key `53a1f6e4...` match my BIP 341 key-path-only tweak of its internal key; the vector
  places that key under OP_2 and expects the error that P2MR has no internal key.

### Answer to the task's question

The task asked whether a verifier can establish, classically, that a P2TR 0xc2 output with a NUMS
internal key has no usable key path only if the derivation of P is distributed with the address.
Yes, with one refinement. The address carries only Q, and Q fits P = sG for a creator-known s as
well as P = H + rG; the only public check on Q (that it lifts) passes in both cases. A verifier
needs P and the Merkle root k, to confirm Q = P + tG, and evidence that nobody knows log_G(P):
BIP 341's r with x(H + rG) = x(P), or a proof of knowledge of r for P - H = rG, which binds the
same way without disclosing r. No hashstone text names either; bip-tapscript-c2.md applies 0xc2
to P2TR script path spends (lines 95-96, 429-432) and says nothing about internal keys, and BIP
360 does not describe the burden it removes. Choosing P = sG - tG to cancel the tweak is not
possible, because t is computed from P; my run took t0 from another key and got a different tweak.
This differs from GRV-054734, whose cancellation step BIP 341's tweak does not allow. The
published 0xc2 vectors illustrate the point: my script rebuilt Q = P + tG for 182 of 184 P2TR
script path spends (the other two are the parity vectors 145 and 146, whose expected error is a
program mismatch); they use four internal keys (`d61bcad0...` 86 times, `07a9ae31...` 49,
`dc854031...` 46, `f44d2fff...` 3), none of them H or jG for j up to 65,536, and the file records
no derivation, so nobody can tell from it whether those outputs have a usable key path. A party
able to compute discrete logarithms recovers log_G(Q) from Q directly, whatever P is
(GRV-121453, FND-188651), so the NUMS question only matters classically. P2MR needs none of this.

### Limits

- Text and arithmetic only; no node spend was made. Node behaviour is read from source at the
  pinned commit.
- The finding depends on reading line 183's "privacy" as covering what an observer learns about
  spending conditions; if it is meant only for the revealed scripts and paths, the fix is the
  narrower wording offered above.
- BIP 341 is read from the same repository and commit but is not a pinned path.
