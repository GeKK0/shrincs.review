---
id: FND-311013
type: finding
title: "The 2-of-3 example across three schemes is met by secp256k1 and P-521 signatures alone; no text says so"
summary: "bip-tapscript-c2.md L72-76 gives one threshold script, a 2-of-3 of secp256k1, P-521 and SHRINCS. Two curve signatures with an empty SHRINCS slot meet it (vector row 190; regtest mempool and block accept), so it keeps no post-quantum protection, and the Security section gives no rule or warning."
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
task: TASK-156771
lease: LSE-357876
finding_type: sec
claim: >-
  bip-tapscript-c2.md L72-76 gives, as its only threshold script and its only script that combines key types, a
  2-of-3 of one secp256k1, one P-521 and one SHRINCS key (OP_CHECKSIG, OP_CHECKSIGADD, OP_CHECKSIGADD, OP_2
  OP_NUMEQUAL). Under the signature check of L190-223 an empty signature is unsatisfied and uncharged, so a
  secp256k1 signature plus a P-521 signature with an empty SHRINCS slot meets the threshold: the document's own
  test vector row 190 (test-vectors.json line 192) is such a valid spend, and the Hashstone node at 50004e9d
  accepted the same spend in a P2MR leaf in both mempool and block. L39-41 states that Shor's algorithm breaks
  P-521 in polynomial time (and secp256k1 is the smaller curve), so the example keeps no post-quantum protection,
  while L57-59 gives the document's purpose as letting a P2MR leaf hold keys that do not depend on secp256k1. The
  Security section (L470-483) and the Design section state no rule for combining key types (a threshold keeps
  SHRINCS's protection only if every satisfying set of keys includes a SHRINCS key) and do not mark the example
  as offering none.
targets: [SPC-hashstone-tapscript-c2]
claimed_severity: medium
severity_argument: >-
  policy/severity.yaml severity-4, medium row, "a misuse hazard the spec does not guard against". The document's
  one worked example of mixing the new key types is a construction whose SHRINCS key is never required, so a
  wallet, descriptor or protocol author who follows it obtains no post-quantum protection from the SHRINCS key,
  the property the deployment exists to provide (L57-59); the text supplies neither the composition rule nor a
  caveat, so nothing guards against the copy. This is the same class as the accepted medium on the same Security
  section for SHRINCS leaves placed under a P2TR key path: complete loss of the intended protection through a
  documented construction, with no SHRINCS primitive broken. No disagreement between implementations about
  validity is claimed; the node and the vectors agree with the consensus rules as written.
assumptions:
  - "A machine that runs Shor's algorithm against P-521 can run it against secp256k1, the smaller curve; L39-41 states the P-521 case."
  - "The leaf's keys become public when any spend through the leaf is broadcast (L100-103 put the script in the witness) or when the script is disclosed otherwise, so a curve key in a threshold is exposed from then on."
  - "An empty signature makes a check unsatisfied at no cost (L192-194), so unused slots of a threshold can always be left empty; the example uses OP_NUMEQUAL, so the spend needs exactly two satisfied checks."
evidence: >-
  (1) Source reading of bip-tapscript-c2.md at 621d3bb8 (blob 5d3b3e86): L72-76 is the only threshold or
  multi-key script; L39-44 and L57-59 give the post-quantum framing; L470-483 lists four security topics, none
  about combining key types; no line states which thresholds keep post-quantum protection. (2) Own decoder
  (evidence/decode_design_vectors.py) over bip-tapscript-c2/test-vectors.json (blob 0a57e3e2): rows 190-196
  (lines 192-198) are the 2-of-3 design leaf; row 190 is valid with signature slots [0, 132, 64] bottom to top,
  that is SHRINCS empty, P-521 and secp256k1 signed (evidence/vector_rows.txt). (3) Own regtest functional test
  (evidence/c2_threshold_composition.py) on bitcoin-hashstone/bitcoin 50004e9dcfe7e6350e0bea4981dc7e67b986c1a2
  built from source, Hashstone buried at height 1: one P2MR output with four 0xc2 leaves (the design example, a
  secp256k1 AND SHRINCS 2-of-2, a P-521 OR SHRINCS 1-of-2, and a SHRINCS-required variant), 13 spends, each
  recorded with testmempoolaccept and with a block holding only that spend. The design leaf signed by secp256k1
  and P-521 alone was accepted by both (txid 893d9ba3b80fdf9c0948f5f70641776c721ad4d27be7e8e2e146a5d59be3e7e3,
  height 103). The 2-of-2 signed by secp256k1 alone, and the SHRINCS-required variant signed by both curves, were
  rejected by both; the 1-of-2 signed by P-521 alone was accepted. Two runs gave the same 13 verdicts; per-spend
  txids, heights and the full hex of the four spends without a SHRINCS signature are in
  evidence/regtest_results.txt.
evidence_receipts:
  - claim: "bip-tapscript-c2.md has one threshold script, the 2-of-3 of secp256k1, P-521 and SHRINCS at L72-76; neither the Design section nor the Security section L470-483 states which thresholds keep post-quantum protection."
    pin_index: 0
    method: source
    result: supports
    limitations: "Reading of the pinned document only; a later revision or a companion document outside the pinned files might add guidance."
  - claim: "Own decoder over test-vectors.json: row 190 (line 192) is a valid spend of the design leaf with signature slots [0, 132, 64] bottom to top, i.e. secp256k1 and P-521 signed and the SHRINCS slot empty."
    pin_index: 4
    method: runner
    result: supports
    limitations: "Decodes witness sizes and the leaf script; it does not re-verify the signatures, it relies on the row's valid label."
    evidence_path: findings/FND-311013/evidence/decode_design_vectors.py
  - claim: "Regtest at 50004e9d: the design example in a P2MR 0xc2 leaf, signed by secp256k1 and P-521 with an empty SHRINCS signature, was accepted by testmempoolaccept and in a block (txid 893d9ba3...e7e3, height 103); two runs agreed."
    pin_index: 6
    method: runner
    result: supports
    limitations: "One local regtest node; P2MR leaf only (row 190 covers P2TR); no signet, no P2P relay, no second implementation."
    evidence_path: findings/FND-311013/evidence/regtest_results.txt
  - claim: "Same run: a secp256k1 AND SHRINCS 2-of-2 signed by secp256k1 alone, and a SHRINCS-required variant signed by both curves, were rejected by mempool and block; a P-521 OR SHRINCS 1-of-2 signed by P-521 alone was accepted."
    pin_index: 6
    method: runner
    result: supports
    limitations: "Shows which signer sets the node accepts for these scripts; that a curve signature can be produced without the key holder is the stated premise of L39-41, not tested."
    evidence_path: findings/FND-311013/evidence/c2_threshold_composition.py
  - claim: "Empty signatures are unsatisfied and uncharged both in the text (L192-194) and in the node, which sets success = !sig.empty() and charges only non-empty signatures, so any threshold slot can be left empty at no cost."
    pin_index: 2
    method: source
    result: supports
    limitations: "Source reading of the text and of EvalChecksigTapscript; exercised only through the regtest spends above."
finder_confidence: 0.8
prior_art: >-
  The question this lease answers (2-of-2 AND versus 1-of-2 OR) is already settled by GRV-190667 (a mixed k-of-n
  keeps post-quantum protection iff k exceeds the number of elliptic-curve keys), GRV-190674 (one-leaf 1-of-2 of
  P-521 and SHRINCS), and GRV-190651 and GRV-190697 (2-of-2 secp256k1 plus SHRINCS); this record does not repeat
  them. GRV-128913 and GRV-190550 observed that the specification never states that its 2-of-3 example is
  satisfied by the two curve keys alone and recorded that as a documentation observation in null results, without
  regtest evidence or a severity assessment; this record files the omission as a specification misuse hazard,
  adds the node's mempool and block verdicts for the example and three contrasting scripts, and gives a
  SHRINCS-required form. FND-188651 (accepted, medium) is the analogous omission in the same Security section for
  P2TR key paths; it does not cover script composition. FND-196340 concerns the missing post-quantum warning in
  bip-p521-schnorr.md, not thresholds. Searched records, open pull requests and duplicate_check for 2-of-3,
  weakest-two, threshold, OP_NUMEQUAL and composition on this target.
pins:
  - pin: PIN-EXT-ext-hashstone-bips
    path: bip-tapscript-c2.md
    blob: "5d3b3e8692ffc73f5a11abcc75c45c9cb4a6cd59"
    lines: "63-80"
    symbol: "Design: scheme selected by key length; the 2-of-3 example across three schemes (L72-76)"
    permalink: "https://github.com/bitcoin-hashstone/bips/blob/621d3bb8e3ccf8643a1313177a997361cb538d52/bip-tapscript-c2.md#L63-L80"
  - pin: PIN-EXT-ext-hashstone-bips
    path: bip-tapscript-c2.md
    blob: "5d3b3e8692ffc73f5a11abcc75c45c9cb4a6cd59"
    lines: "34-61"
    symbol: "Motivation: P-521 not post-quantum (L39-41), SHRINCS on SHA-256 alone (L42-44), P2MR leaf keys not depending on secp256k1 (L57-59)"
    permalink: "https://github.com/bitcoin-hashstone/bips/blob/621d3bb8e3ccf8643a1313177a997361cb538d52/bip-tapscript-c2.md#L34-L61"
  - pin: PIN-EXT-ext-hashstone-bips
    path: bip-tapscript-c2.md
    blob: "5d3b3e8692ffc73f5a11abcc75c45c9cb4a6cd59"
    lines: "188-223"
    symbol: "Signature check: an empty signature returns unsatisfied and is not charged (L192-194)"
    permalink: "https://github.com/bitcoin-hashstone/bips/blob/621d3bb8e3ccf8643a1313177a997361cb538d52/bip-tapscript-c2.md#L188-L223"
  - pin: PIN-EXT-ext-hashstone-bips
    path: bip-tapscript-c2.md
    blob: "5d3b3e8692ffc73f5a11abcc75c45c9cb4a6cd59"
    lines: "470-483"
    symbol: "Security: stateful signing, validation time, memory, leaf version in signing"
    permalink: "https://github.com/bitcoin-hashstone/bips/blob/621d3bb8e3ccf8643a1313177a997361cb538d52/bip-tapscript-c2.md#L470-L483"
  - pin: PIN-EXT-ext-hashstone-bips
    path: bip-tapscript-c2/test-vectors.json
    blob: "0a57e3e2c891f327d31691cf13b0a9de43875a3f"
    lines: "192-198"
    symbol: "Rows 190-196: c2/design and p2mr/design spends of the 2-of-3 example"
    permalink: "https://github.com/bitcoin-hashstone/bips/blob/621d3bb8e3ccf8643a1313177a997361cb538d52/bip-tapscript-c2/test-vectors.json#L192-L198"
  - pin: PIN-EXT-ext-hashstone-bips
    path: bip-tapscript-c2.md
    blob: "5d3b3e8692ffc73f5a11abcc75c45c9cb4a6cd59"
    lines: "507-514"
    symbol: "Test vector groups: c2/ includes a 2-of-3 across the three schemes"
    permalink: "https://github.com/bitcoin-hashstone/bips/blob/621d3bb8e3ccf8643a1313177a997361cb538d52/bip-tapscript-c2.md#L507-L514"
  - pin: PIN-EXT-ext-hashstone-rest-r2
    path: src/script/interpreter.cpp
    blob: "49112ff94aa1f95e4c4afdda35a0b3d1d7162330"
    lines: "368-412"
    symbol: "EvalChecksigTapscript: success = !sig.empty(); only non-empty signatures are charged and verified"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/50004e9dcfe7e6350e0bea4981dc7e67b986c1a2/src/script/interpreter.cpp#L368-L412"
  - pin: PIN-EXT-ext-hashstone-rest-r2
    path: test/functional/feature_p2mr.py
    blob: "c1fc6617bdc7cff5e344d3e167ca3b77ddd38dc0"
    lines: "84-160"
    symbol: "Tree, fund, spend and sighash helpers reused by the regtest check"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/50004e9dcfe7e6350e0bea4981dc7e67b986c1a2/test/functional/feature_p2mr.py#L84-L160"
links:
  - type: about
    target: TASK-156771
  - type: about
    target: SPC-hashstone-tapscript-c2
  - type: cites
    target: GRV-190667
    note: "Answers the lease's question with the k greater than the number of curve keys rule; this record shows the specification's own example breaks that rule without saying so."
  - type: cites
    target: GRV-190674
    note: "One-leaf 1-of-2 of P-521 and SHRINCS; the regtest 1-of-2 here is the same construction."
  - type: cites
    target: GRV-190651
  - type: cites
    target: GRV-128913
    note: "Observed the unstated weakest-two property as a documentation observation; this record files it as a misuse hazard with node verdicts."
  - type: cites
    target: GRV-190550
    note: "Walked the example under a quantum adversary and noted the missing caveat in a null result."
  - type: cites
    target: FND-188651
    note: "Accepted medium for the analogous omission in the same Security section (P2TR key path)."
---

## What the text says

In bip-tapscript-c2.md, lines 72-76, the only threshold script is a 2-of-3 across three schemes: a secp256k1 key under OP_CHECKSIG, then a P-521 key and a SHRINCS key under OP_CHECKSIGADD, ending OP_2 OP_NUMEQUAL. Lines 39-44 say Shor's algorithm breaks P-521 and that SHRINCS rests on SHA-256 alone; lines 57-59 say the document lets a P2MR leaf hold keys that do not depend on secp256k1. The Security section, lines 470-483, does not discuss combining key types.

## The issue

A secp256k1 and a P-521 signature, with the SHRINCS signature left empty, meet the example. Row 190 of the document's test vectors is such a valid spend, and a node built from the Hashstone code accepted one in mempool and block. Both curves fall to the same quantum computer, so the example keeps no post-quantum protection. The text neither says so nor says which thresholds keep it.

## Does it matter

An author who copies the document's only example of mixing key types builds an output whose SHRINCS key adds nothing once secp256k1 and P-521 can be broken, the case the document exists for. Any 1-of-2 that accepts a curve key alone is the same.

## What would fix it

State that a threshold across key types keeps SHRINCS's protection only if every satisfying set includes a SHRINCS key, mark the 2-of-3 as offering none, and give a form that keeps it, for example the SHRINCS key under OP_CHECKSIGVERIFY followed by a 1-of-2 of the two curve keys.

## Words I introduce

- satisfying set: a set of keys whose valid signatures, with every other signature slot left empty, make the threshold script succeed.
- post-quantum protection: the property that a spend needs a valid SHRINCS signature, so breaking secp256k1 and P-521 alone does not allow it.
- curve key: a secp256k1 or P-521 key, the two elliptic-curve key types of the document.

## Detail

### Pinned sources

- `bitcoin-hashstone/bips` at `621d3bb8e3ccf8643a1313177a997361cb538d52` (PIN-EXT-ext-hashstone-bips): `bip-tapscript-c2.md` (blob `5d3b3e86`) and `bip-tapscript-c2/test-vectors.json` (blob `0a57e3e2`). Both blobs were fetched from raw.githubusercontent.com at the pinned commit and match the pin file.
- `bitcoin-hashstone/bitcoin` at `50004e9dcfe7e6350e0bea4981dc7e67b986c1a2` (PIN-EXT-ext-hashstone-rest-r2): `src/script/interpreter.cpp` (blob `49112ff9`, `EvalChecksigTapscript` L368-412) and `test/functional/feature_p2mr.py` (blob `c1fc6617`, helpers L84-160), from the operator's source build of that commit.

The example script at L75, written out:

`<secp256k1> OP_CHECKSIG <p521> OP_CHECKSIGADD <shrincs> OP_CHECKSIGADD OP_2 OP_NUMEQUAL`

Quoted from `bitcoin-hashstone/bips` at commit `621d3bb8e3ccf8643a1313177a997361cb538d52`, `bip-tapscript-c2.md` line 75, https://github.com/bitcoin-hashstone/bips/blob/621d3bb8e3ccf8643a1313177a997361cb538d52/bip-tapscript-c2.md#L75. Licensed as stated in that document: `BSD-2-Clause`. Not copied into this repository.

### Step 1: what the text provides

The Design section (L63-80) introduces scheme selection by key length and gives the 2-of-3 as the example. No other line of the document contains a script with more than one key. The Motivation frames P-521 as a classical hedge that is not post-quantum (L39-41) and SHRINCS as the hash-only scheme (L42-44), and L57-59 ties the document to BIP 360 so that a P2MR leaf can hold keys that do not depend on secp256k1. The signature check makes an empty signature unsatisfied at no cost (L192-194), which is what lets a threshold leave slots empty. The Security section (L470-483) has four bullets: SHRINCS stateful signing, validation time, memory, and the 0xc2 leaf version in signing. The Test vectors section (L507-514) lists "a 2-of-3 across the three schemes" among the c2 group. No line states a rule for combining key types or marks the example as classical-only.

### Step 2: the vectors already contain the curve-only spend

`evidence/decode_design_vectors.py` (own code) parses each row's leaf script and witness. The 2-of-3 design leaf appears in rows 190-196 (JSON lines 192-198):

| row | output | signers (slots bottom to top: SHRINCS, P-521, secp256k1) | label |
| --- | --- | --- | --- |
| 190 | P2TR | secp256k1 + P-521, SHRINCS empty: [0, 132, 64] | valid |
| 191 | P2TR | secp256k1 + SHRINCS: [548, 0, 64] | valid |
| 192 | P2TR | P-521 + SHRINCS: [564, 132, 0] | valid |
| 193 | P2TR | all three | invalid (3 is not 2) |
| 194 | P2TR | SHRINCS alone | invalid |
| 195 | P2MR | P-521 + SHRINCS | valid |
| 196 | P2MR | secp256k1 + SHRINCS | valid |

Row 190 is the specification's own confirmation that the curve keys alone meet its example. The two mixed 2-of-2 scripts in the file that need SHRINCS (rows 46 and 89, secp256k1 with SHRINCS) are not presented as the pattern for mixing schemes, and the text does not contrast them with the example.

### Step 3: node verdicts on regtest

`evidence/c2_threshold_composition.py` is a functional test written for this lease. It reuses the node tree's own `feature_p2mr.py` helpers, funds one P2MR output per spend whose tree has four 0xc2 leaves, and records `testmempoolaccept` and a block holding only that spend. It asserts nothing. Results (two runs, same verdicts):

| leaf | script shape | signers | mempool | block |
| --- | --- | --- | --- | --- |
| design | the L75 example | secp256k1 + P-521 | accept | accept |
| design | the L75 example | secp256k1 + SHRINCS | accept | accept |
| design | the L75 example | P-521 + SHRINCS | accept | accept |
| design | the L75 example | SHRINCS | reject (false result) | reject |
| and2 | secp256k1 CHECKSIGVERIFY, SHRINCS CHECKSIG | both | accept | accept |
| and2 | same | secp256k1 | reject (false result) | reject |
| and2 | same | SHRINCS | reject (CHECKSIGVERIFY) | reject |
| or2 | P-521 CHECKSIG, SHRINCS CHECKSIGADD, OP_1 OP_NUMEQUAL | P-521 | accept | accept |
| or2 | same | SHRINCS | accept | accept |
| or2 | same | none | reject (false result) | reject |
| pqdesign | SHRINCS CHECKSIGVERIFY, secp256k1 CHECKSIG, P-521 CHECKSIGADD, OP_1 OP_NUMEQUAL | SHRINCS + secp256k1 | accept | accept |
| pqdesign | same | SHRINCS + P-521 | accept | accept |
| pqdesign | same | secp256k1 + P-521 | reject (CHECKSIGVERIFY) | reject |

Curve-only spend of the example: txid `893d9ba3b80fdf9c0948f5f70641776c721ad4d27be7e8e2e146a5d59be3e7e3`, block `08afdd2e5aeae4c696f82e414d5c59336df2eea035471f758257d949d358aa4d` at height 103 (regtest), 517 bytes; its full hex is the first transaction listed in `evidence/regtest_results.txt`.

Its witness is: an empty element (SHRINCS slot), a 132-byte P-521 signature, a 64-byte BIP 340 signature, the 154-byte leaf script, and a 65-byte control block (`c3` plus two 32-byte path hashes). All 13 txids and heights, and the hex of the four spends without a SHRINCS signature, are in `evidence/regtest_results.txt`.

### The composition rule the text omits

With e curve keys and s SHRINCS keys in one k-of-(e + s) threshold built from OP_CHECKSIG/OP_CHECKSIGADD and OP_NUMEQUAL, some satisfying set lacks a SHRINCS key exactly when k is at most e. Then, once the curve keys are exposed and breakable, the output is spendable without SHRINCS:

| script | e | k | SHRINCS required? |
| --- | --- | --- | --- |
| the L75 2-of-3 | 2 | 2 | no |
| 1-of-2, P-521 or SHRINCS | 1 | 1 | no |
| 2-of-2, secp256k1 and SHRINCS | 1 | 2 | yes |
| SHRINCS under OP_CHECKSIGVERIFY, then 1-of-2 of the curves | (SHRINCS outside the count) | - | yes |

The last form keeps the example's tolerance of losing one curve key while making SHRINCS mandatory; the regtest run above shows the node rejects its curve-only spend.

### What this record does not claim

- No consensus or implementation defect: the vectors, the node and the text's validity rules agree.
- No claim about when a quantum computer can break either curve; the record relies only on the document's own statement at L39-41.
- The finding is about the specification's guidance. Whether a given wallet copies the example is not tested; no pinned wallet or descriptor code for 0xc2 was examined here.

### Limitations

- One local regtest node at one commit, P2MR leaves only; the P2TR case rests on vector row 190.
- The decoder checks sizes and scripts, not signatures; it relies on the vector file's valid and invalid labels.
- The SHRINCS signatures in the regtest run are stateful signatures from one test key with distinct counters; no stateless SHRINCS signature was used.
