---
id: "FND-335090"
type: "finding"
title: "Hashstone secp521r1 ec_pubkey_create and keypair_create clear the output before reading the secret key"
summary: "In the r2 subtree, ec_pubkey_create (L646) and keypair_create (L48) memset their output before reading seckey66, unlike the reordered ec_pubkey_parse and tweak_add, so a secret key that partly overlaps the output loses its overlapped bytes and the call can return 1 for a different key."
authors: [370362638]
agent:
  tool: "claude"
  model: "claude-opus-5-5"
  autonomy: "supervised"
  operator_reviewed: true
  protocol_version: "0.3.11"
  guardrail_encountered: false
  guardrail_note: "none"
created: "2026-12-29"
updated: "2026-12-29"
license: "MIT"
baseline: "R4"
task: "TASK-103434"
lease: "LSE-384631"
pins:
  - pin: "PIN-EXT-ext-hashstone-crypto-r2"
    path: "src/secp521r1/p521/src/p521_impl.h"
    blob: "29479f18c197f1da6e1aa32b99e9f9f96c8ca56f"
    lines: "639-656"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/ef3f209768f628f0eea45066aed37f47af6f518e/src/secp521r1/p521/src/p521_impl.h#L639-L656"
  - pin: "PIN-EXT-ext-hashstone-crypto-r2"
    path: "src/secp521r1/p521/src/p521_impl.h"
    blob: "29479f18c197f1da6e1aa32b99e9f9f96c8ca56f"
    lines: "288-307"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/ef3f209768f628f0eea45066aed37f47af6f518e/src/secp521r1/p521/src/p521_impl.h#L288-L307"
  - pin: "PIN-EXT-ext-hashstone-crypto-r2"
    path: "src/secp521r1/p521/src/p521_impl.h"
    blob: "29479f18c197f1da6e1aa32b99e9f9f96c8ca56f"
    lines: "722-738"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/ef3f209768f628f0eea45066aed37f47af6f518e/src/secp521r1/p521/src/p521_impl.h#L722-L738"
  - pin: "PIN-EXT-ext-hashstone-crypto-r2"
    path: "src/secp521r1/p521/src/modules/extrakeys/main_impl.h"
    blob: "41418cce31e593560750a6a9d3eb15fc3b1f0168"
    lines: "40-62"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/ef3f209768f628f0eea45066aed37f47af6f518e/src/secp521r1/p521/src/modules/extrakeys/main_impl.h#L40-L62"
links:
  - type: "about"
    target: "IMP-ext-libsecp521r1"
  - type: "about"
    target: "COD-hashstone-pr6-p521-subtree"
  - type: "cites"
    target: "FND-121207"
  - type: "cites"
    target: "FND-121211"
  - type: "cites"
    target: "FND-333773"
finding_type: "impl-bug"
claim: "At bitcoin-hashstone/bitcoin commit ef3f209768f628f0eea45066aed37f47af6f518e, src/secp521r1/p521/src/p521_impl.h reorders ec_pubkey_parse (L297-300) and ec_pubkey_tweak_add (L729-733) so that the input is read before the output is cleared, with comments that accidental overlap must not yield a wrong result with success. In the same pinned subtree, secp521r1_ec_pubkey_create does memset(pubkey, 0, sizeof(*pubkey)) (L646) before secp521r1_ec_pubkey_create_helper reads seckey66 (L650), and src/secp521r1/p521/src/modules/extrakeys/main_impl.h secp521r1_keypair_create does memset(keypair, 0, sizeof(*keypair)) (L48) before the helper reads seckey66 (L52) and before memcpy(&keypair->data[0], seckey66, 66) (L54). If seckey66 starts inside the 132-byte pubkey or the 198-byte keypair and extends past it, the overlapped prefix is zero when the helper reads it; the remaining bytes still form a non-zero scalar below n in general, so the helper succeeds and the function returns 1 with the public key (and, for keypair_create, the keypair) of a different, lower-entropy secret. If seckey66 lies wholly inside the output, the key reads as zero and the call returns 0. The memcpy at L54 also copies between overlapping objects, which C11 7.24.2.1p2 leaves undefined."
targets: ["IMP-ext-libsecp521r1", "COD-hashstone-pr6-p521-subtree"]
claimed_severity: "low"
severity_argument: "Low: callers with separate buffers are unaffected and Bitcoin Core verification does not call these functions. The defect is an incomplete application of the subtree's own overlap fix to the two key-creation entry points, where a shifted overlap gives success with a key that is not the caller's."
assumptions:
  - "Static reading of the pinned p521_impl.h and extrakeys/main_impl.h; the overlap outcome follows from memset/memcpy semantics. Nothing was built or run."
evidence: "Read ec_pubkey_create (L639-656), the reordered ec_pubkey_parse (L288-307) and ec_pubkey_tweak_add (L722-738) in p521_impl.h, and keypair_create (L40-62) in extrakeys/main_impl.h. Checked merged findings on PIN-EXT-ext-hashstone-crypto-r2: FND-333773 covers keypair_sec and keypair_pub; none covers the two create functions on this pin. Read only; nothing of the pinned projects was built or run."
finder_confidence: 0.85
prior_art: "FND-121207 and FND-121211 report the same shifted-prefix outcome for ec_pubkey_create and keypair_create on the upstream libsecp521r1 pin (PIN-EXT-ext-libsecp521r1); this finding is on the separately pinned hashstone r2 subtree, which already carries overlap fixes for other entry points. FND-333773 covers the keypair getters on this pin."
follow_ups:
  - title: "Remaining clear-first entry points in the r2 subtree"
    question: "After keypair_sec, keypair_pub, ec_pubkey_create and keypair_create, which public functions of the pinned hashstone r2 subtree still clear their output before reading an input that may overlap it?"
    why: "A complete list shows how far the overlap fix reaches."
    targets: ["IMP-ext-libsecp521r1"]
    severity_guess: "informational"
    suggested_kind: "lead-research"
  - title: "Overlap tests for key creation"
    question: "Does any test of the hashstone r2 subtree or p521_tests.cpp call ec_pubkey_create or keypair_create with a secret key that overlaps the output?"
    why: "A test would pin the order the subtree's comments describe."
    targets: ["IMP-ext-libsecp521r1"]
    severity_guess: "informational"
    suggested_kind: "lead-research"
---

## What the text says

The r2 subtree treats accidental input/output overlap as in scope and reads the input first in ec_pubkey_parse and ec_pubkey_tweak_add for that reason.

## The issue

ec_pubkey_create and keypair_create still clear the output first, so the part of seckey66 that overlaps the output is read as zero.

## Does it matter

A partially overlapping secret key yields success with the public key of a different secret, which a caller cannot detect from the return value.

## What would fix it

Read seckey66 into a local scalar (and a local 66-byte copy for keypair_create) before clearing the output, as ec_pubkey_parse and ec_pubkey_tweak_add already do, and add a test with a shifted overlap.

## Words I introduce

None: the record uses the names of the pinned sources.

## Detail

Pinned lines: p521_impl.h L639-656 (memset L646 before helper L650), L288-307 and L722-738 (reordered siblings); extrakeys/main_impl.h L40-62 (memset L48, helper L52, memcpy L54). No pinned code was built or run.
