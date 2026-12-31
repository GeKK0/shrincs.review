---
id: "FND-333773"
type: "finding"
title: "Hashstone secp521r1 keypair_sec and keypair_pub still clear the output before copying from the keypair"
summary: "The hashstone r2 subtree reads input before clearing output in ec_pubkey_parse and tweak_add, but extrakeys keypair_sec (L64-71) and keypair_pub (L73-80) still memset the output and then memcpy from the keypair, so an overlapping output returns 1 with zeroed or shifted bytes."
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
task: "TASK-104019"
lease: "LSE-383166"
pins:
  - pin: "PIN-EXT-ext-hashstone-crypto-r2"
    path: "src/secp521r1/p521/src/modules/extrakeys/main_impl.h"
    blob: "41418cce31e593560750a6a9d3eb15fc3b1f0168"
    lines: "64-80"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/ef3f209768f628f0eea45066aed37f47af6f518e/src/secp521r1/p521/src/modules/extrakeys/main_impl.h#L64-L80"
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
links:
  - type: "about"
    target: "IMP-ext-libsecp521r1"
  - type: "about"
    target: "COD-hashstone-pr6-p521-subtree"
  - type: "cites"
    target: "FND-322726"
  - type: "cites"
    target: "FND-307677"
finding_type: "impl-bug"
claim: "At bitcoin-hashstone/bitcoin commit ef3f209768f628f0eea45066aed37f47af6f518e, src/secp521r1/p521/src/p521_impl.h reorders two entry points against accidental overlap: ec_pubkey_parse parses before memset(pubkey) (L297-300, comment: overlap must not turn a packed66 input into the valid point (0, +sqrt(b))), and ec_pubkey_tweak_add applies tweak66 before memset(pubkey) (L729-733, comment: overlap must not turn the tweak into zero and return success). In the same pinned subtree, src/secp521r1/p521/src/modules/extrakeys/main_impl.h keeps the clear-first order: secp521r1_keypair_sec does memset(seckey66, 0, 66) (L67) and then memcpy(seckey66, &keypair->data[0], 66) (L69); secp521r1_keypair_pub does memset(pubkey, 0, sizeof(*pubkey)) (L76) and then memcpy(pubkey->data, &keypair->data[66], 132) (L78). Both return 1 unconditionally. If seckey66 is keypair->data, the memset wipes the secret half of the keypair and the call returns 1 with 66 zero bytes; for any partial overlap the memcpy source is partly cleared, and memcpy over overlapping objects is itself undefined (C11 7.24.2.1p2). keypair_pub behaves the same for a pubkey that overlaps keypair->data[66..197]."
targets: ["IMP-ext-libsecp521r1", "COD-hashstone-pr6-p521-subtree"]
claimed_severity: "low"
severity_argument: "Low: callers that pass separate buffers are unaffected, and Bitcoin Core verification does not call these functions. The defect is an incomplete application of the subtree's own overlap fix: two getters of the pinned extrakeys module return success with destroyed output and destroy the keypair, where the reordered siblings no longer do."
assumptions:
  - "Static reading of the pinned p521_impl.h and extrakeys/main_impl.h; the overlap outcome follows from memset/memcpy semantics. Nothing was built or run."
evidence: "Read keypair_sec, keypair_pub and keypair_create in extrakeys/main_impl.h (L40-80) and the reordered ec_pubkey_parse (L288-307) and ec_pubkey_tweak_add (L722-738) in p521_impl.h. Checked merged findings on PIN-EXT-ext-hashstone-crypto-r2: FND-307677 and FND-308183 cover tweak_mul and FND-194447 adaptor_extract; none covers keypair_sec or keypair_pub on this pin. Read only; nothing of the pinned projects was built or run."
finder_confidence: 0.85
prior_art: "FND-322726 reports the keypair_sec overlap on the upstream libsecp521r1 pin (PIN-EXT-ext-libsecp521r1); this finding is on the separately pinned hashstone r2 subtree, which already carries overlap fixes for other entry points. FND-307677 is the r2 precedent for an entry point the fix missed (tweak_mul)."
follow_ups:
  - title: "Other clear-first entry points in the r2 subtree"
    question: "Which other public entry points of the pinned hashstone r2 secp521r1 subtree (for example ec_pubkey_combine and keypair_create) still clear their output before reading an input that may overlap it, and what does each return on overlap?"
    why: "The subtree reordered only some entry points; a full list shows whether the overlap fix is complete."
    targets: ["IMP-ext-libsecp521r1"]
    severity_guess: "informational"
    suggested_kind: "lead-research"
  - title: "Overlap test coverage for r2 getters"
    question: "Does any test of the hashstone r2 subtree or p521_tests.cpp call keypair_sec or keypair_pub with an output that overlaps the keypair?"
    why: "A test would pin the order and catch a regression in the getters."
    targets: ["IMP-ext-libsecp521r1"]
    severity_guess: "informational"
    suggested_kind: "lead-research"
---

## What the text says

The r2 subtree treats accidental overlap between input and output as a case to handle: its comments in ec_pubkey_parse and ec_pubkey_tweak_add say the input is read first so that overlap cannot yield a wrong result with success.

## The issue

keypair_sec and keypair_pub were not reordered. They clear the output and then copy from the keypair, so an overlapping output reads its own cleared bytes, the call returns 1, and the keypair's secret or public half is overwritten.

## Does it matter

A wrong secret key or public key returned with success is silent; an all-zero or shifted secret from keypair_sec is not the key in the keypair. The subtree's own fix shows that this case is in scope, but it was applied to only some entry points.

## What would fix it

Copy into a local 66-byte (or 132-byte) buffer first, then write the output, or use memmove after validating, matching the order already used in ec_pubkey_parse and ec_pubkey_tweak_add. Add a test that calls keypair_sec with seckey66 == keypair->data.

## Words I introduce

None: the record uses the names of the pinned sources.

## Detail

Pinned lines: extrakeys/main_impl.h L64-71 (keypair_sec: memset L67, memcpy L69, return 1) and L73-80 (keypair_pub: memset L76, memcpy L78, return 1); p521_impl.h L288-307 and L722-738 (reordered siblings with overlap comments). No pinned code was built or run.
