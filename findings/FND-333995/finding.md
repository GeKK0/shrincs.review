---
id: "FND-333995"
type: "finding"
title: "Hashstone secp521r1 Schnorr and adaptor signers still zero-fill failed outputs into well-formed signatures"
summary: "The r2 subtree fills failed packed66 serialization with 0xFF because 0x00^66 is a valid point, but schnorrsig_sign (L44, L86), adaptor_presign (L150, L202) and adaptor_adapt (L276, L287) still write 132 zero bytes on failure, which parse as R = (0, +sqrt(b)) and s = 0."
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
task: "TASK-103093"
lease: "LSE-383411"
pins:
  - pin: "PIN-EXT-ext-hashstone-crypto-r2"
    path: "src/secp521r1/p521/src/p521_impl.h"
    blob: "29479f18c197f1da6e1aa32b99e9f9f96c8ca56f"
    lines: "336-348"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/ef3f209768f628f0eea45066aed37f47af6f518e/src/secp521r1/p521/src/p521_impl.h#L336-L348"
  - pin: "PIN-EXT-ext-hashstone-crypto-r2"
    path: "src/secp521r1/p521/src/modules/schnorrsig/main_impl.h"
    blob: "46a54c4ed8c7a70d2532139a04828c2695c5ccf2"
    lines: "29-90"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/ef3f209768f628f0eea45066aed37f47af6f518e/src/secp521r1/p521/src/modules/schnorrsig/main_impl.h#L29-L90"
  - pin: "PIN-EXT-ext-hashstone-crypto-r2"
    path: "src/secp521r1/p521/src/modules/schnorrsig/main_impl.h"
    blob: "46a54c4ed8c7a70d2532139a04828c2695c5ccf2"
    lines: "133-205"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/ef3f209768f628f0eea45066aed37f47af6f518e/src/secp521r1/p521/src/modules/schnorrsig/main_impl.h#L133-L205"
  - pin: "PIN-EXT-ext-hashstone-crypto-r2"
    path: "src/secp521r1/p521/src/modules/schnorrsig/main_impl.h"
    blob: "46a54c4ed8c7a70d2532139a04828c2695c5ccf2"
    lines: "262-293"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/ef3f209768f628f0eea45066aed37f47af6f518e/src/secp521r1/p521/src/modules/schnorrsig/main_impl.h#L262-L293"
  - pin: "PIN-EXT-ext-hashstone-crypto-r2"
    path: "src/secp521r1/p521/src/modules/schnorrsig/main_impl.h"
    blob: "46a54c4ed8c7a70d2532139a04828c2695c5ccf2"
    lines: "105-121"
    permalink: "https://github.com/bitcoin-hashstone/bitcoin/blob/ef3f209768f628f0eea45066aed37f47af6f518e/src/secp521r1/p521/src/modules/schnorrsig/main_impl.h#L105-L121"
links:
  - type: "about"
    target: "IMP-ext-libsecp521r1"
  - type: "about"
    target: "COD-hashstone-pr6-p521-subtree"
  - type: "cites"
    target: "FND-109476"
  - type: "cites"
    target: "FND-333773"
finding_type: "impl-bug"
claim: "At bitcoin-hashstone/bitcoin commit ef3f209768f628f0eea45066aed37f47af6f518e, src/secp521r1/p521/src/p521_impl.h secp521r1_ec_pubkey_serialize fills a failed packed66 output with 0xFF (L342-346), with the comment that 0x00^66 is a valid packed66 P-521 point (0, +sqrt(b)) and that failed output must be unparseable instead. In the same pinned subtree, src/secp521r1/p521/src/modules/schnorrsig/main_impl.h keeps the zero fill for 132-byte signature outputs: secp521r1_schnorrsig_sign does memset(sig132, 0, 132) when keypair_load fails (L43-45) and when signing fails (L85-87); secp521r1_adaptor_presign does memset(presig132, 0, 132) on load failure (L149-151) and on failure (L201-203); secp521r1_adaptor_adapt does memset(sig132, 0, 132) when R does not parse (L275-277) and memczero(sig132, 132, !valid) for an invalid tweak (L287). The first 66 zero bytes are the packed66 encoding the r2 comment calls valid, and the last 66 encode s = 0, which secp521r1_schnorrsig_verify accepts as in range: it parses R with p521_eckey_pubkey_parse_packed (L115) and rejects s only on overflow (L118-120). A failure output of these functions therefore passes the parse and range checks of verify and preverify and is rejected only by the final equation."
targets: ["IMP-ext-libsecp521r1", "COD-hashstone-pr6-p521-subtree"]
claimed_severity: "low"
severity_argument: "Low: every caller that checks the return value is unaffected, and a zero output verifies only if R = -eP (or, for preverify, for a chosen adaptor point). The defect is an incomplete application of the subtree's own rule: failure output of the signing functions stays well-formed, while the pubkey serializer was changed precisely to avoid that."
assumptions:
  - "Static reading of the pinned p521_impl.h and schnorrsig/main_impl.h; nothing was built or run."
evidence: "Read secp521r1_ec_pubkey_serialize in p521_impl.h (L309-348) and schnorrsig_sign, adaptor_presign, adaptor_adapt and schnorrsig_verify in schnorrsig/main_impl.h (L29-293). Checked merged findings on PIN-EXT-ext-hashstone-crypto-r2: none covers the failure fill of the signing functions. Read only; nothing of the pinned projects was built or run."
finder_confidence: 0.85
prior_art: "FND-109476 reports zeroed failure outputs on the upstream libsecp521r1 pin (PIN-EXT-ext-libsecp521r1); this finding is on the separately pinned hashstone r2 subtree, which already fixed the packed66 serializer for the same reason. FND-333773 is a related r2 entry point the subtree's overlap fix missed."
follow_ups:
  - title: "Other zero-filled outputs in the r2 subtree"
    question: "Which other public functions of the pinned hashstone r2 secp521r1 subtree leave a failure output that still parses (for example ecdsa serializers or keypair getters)?"
    why: "A full list shows whether the 0xFF rule is applied consistently."
    targets: ["IMP-ext-libsecp521r1"]
    severity_guess: "informational"
    suggested_kind: "lead-research"
  - title: "Test for failure-output parseability"
    question: "Does any test of the hashstone r2 subtree or p521_tests.cpp check that the failure output of schnorrsig_sign or adaptor_presign does not parse?"
    why: "Such a test would pin the rule the serializer already follows."
    targets: ["IMP-ext-libsecp521r1"]
    severity_guess: "informational"
    suggested_kind: "lead-research"
---

## What the text says

The r2 subtree states that a failure output must not be a valid packed66 encoding, and fills the failed pubkey serialization with 0xFF for that reason.

## The issue

The signing functions were not changed: on failure they write 132 zero bytes, whose R half is the valid point (0, +sqrt(b)) and whose s half is the in-range scalar 0.

## Does it matter

A caller that ignores the return value, or that stores the buffer before checking it, keeps a well-formed signature or presignature instead of an obviously invalid one; the subtree's own fix shows that this case is in scope.

## What would fix it

Fill sig132 and presig132 with 0xFF on every failure path (an R that never parses), as ec_pubkey_serialize already does, and add a test that the failure output of schnorrsig_sign does not parse.

## Words I introduce

None: the record uses the names of the pinned sources.

## Detail

Pinned lines: p521_impl.h L342-346 (0xFF fill and comment); schnorrsig/main_impl.h L43-45, L85-87 (sign), L149-151, L201-203 (presign), L275-277, L287 (adapt), L115-120 (verify accepts R = (0, +sqrt(b)) and s = 0). No pinned code was built or run.
