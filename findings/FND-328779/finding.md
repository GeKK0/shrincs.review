---
id: "FND-328779"
type: "finding"
title: "No test creates Silent Payments outputs for two distinct scan keys, leaving the counter restart untested"
summary: "The sender sorts recipients by scan key and restarts the output counter k at 0 for each new scan key. Every test call of the sender uses one scan key, at most two recipients sharing it, and the fuzz harness never calls the sender, so the restart and per-group shared secret never run."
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
task: "TASK-105697"
lease: "LSE-377552"
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/modules/silentpayments/main_impl.h"
    blob: "6c109d312c71c08a3f45acb6a9fe7493c84b7fb6"
    lines: "255-285"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modules/silentpayments/main_impl.h#L255-L285"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/modules/silentpayments/main_impl.h"
    blob: "6c109d312c71c08a3f45acb6a9fe7493c84b7fb6"
    lines: "28-47"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modules/silentpayments/main_impl.h#L28-L47"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/test_verify.c"
    blob: "1fb434483a53abc660fb0ad4d2fd02f4a6713806"
    lines: "495-560"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/test_verify.c#L495-L560"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/test_verify.c"
    blob: "1fb434483a53abc660fb0ad4d2fd02f4a6713806"
    lines: "580-620"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/test_verify.c#L580-L620"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/ctime_tests.c"
    blob: "ae2df246c225fc0d39776ca1858ed25c598b32b4"
    lines: "385-395"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/ctime_tests.c#L385-L395"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/fuzz/fuzz_p521.c"
    blob: "6c75db8d26b8f794849b686633cebd1f22950f40"
    lines: "59-282"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/fuzz/fuzz_p521.c#L59-L282"
links:
  - type: "about"
    target: "IMP-ext-libsecp521r1"
  - type: "cites"
    target: "GRV-110620"
finding_type: "vector-gap"
claim: "In the pinned library, secp521r1_silentpayments_sender_create_outputs sorts the recipients, then for each recipient whose scan key differs from the previous one recomputes the shared secret and resets k to 0, and otherwise increments k. All four calls of this function in the pinned tests pass recipients that share one scan key (one recipient, or two with the same scan key and different spend keys), the constant-time test passes one recipient, and the only fuzz harness has no case that calls the sender. Hence the branch that starts a second group, its reset of k, and the dependence of correct grouping on the sort order are never executed by any test."
targets: ["IMP-ext-libsecp521r1"]
claimed_severity: "informational"
severity_argument: "Informational: a test-coverage gap with no observed wrong output. A defect on this path, such as not resetting k or grouping by a different order, would give a recipient with a second scan key outputs it cannot find, while every shipped test still passes; nothing at the pin shows such a defect."
assumptions:
  - "The restart rule follows the Silent Payments design that k counts outputs per scan key."
  - "Tests outside the pinned repository are not counted."
evidence: "Read the sender loop and the sort comparator, and searched the pinned tree for every caller of the sender: test_verify.c L522, L593 and L611 and ctime_tests.c L392 and L525. Each passes either one recipient or two recipients built with the same scan_pk (test_verify.c L516-517). The fuzz harness's eight selectors call no sender function. Prior null result GRV-110620 (by another contributor) noted that no test uses two scan keys; this record restates it as a coverage defect with the exact callers and the code path left unexecuted. Read only; nothing of the pinned projects was built or run."
finder_confidence: 0.9
prior_art: "GRV-110620 is a prior null result on this exact point and stopped at noting the gap; this record confirms it at the pin, lists every caller, and states what a missing test leaves unchecked. No prior finding covers it."
follow_ups:
  - title: "Does any scan test pay two distinct scan keys in one transaction and check each finds only its own outputs?"
    question: "The scan tests here use one scan key per transaction."
    why: "The sender and scanner must agree on k per group."
    targets: ["IMP-ext-libsecp521r1"]
    severity_guess: "informational"
    suggested_kind: "lead-research"
  - title: "Does any test reach the RECIPIENT_GROUP_LIMIT check on the sender side?"
    question: "main_impl.h checks k against the group limit before each output."
    why: "The limit is tested on the scan side only."
    targets: ["IMP-ext-libsecp521r1"]
    severity_guess: "informational"
    suggested_kind: "lead-research"
---

## What the text says

The library implements the sender side of Silent Payments: from the sender's input keys it derives one output key per recipient. Recipients that share a scan key form a group, and inside a group a counter k numbers the outputs, starting again at 0 for the next group.

## The issue

The code sorts the recipients and starts a new group whenever the scan key changes, recomputing the shared secret and setting k back to 0. But every test hands the sender recipients with one and the same scan key, and the fuzzing harness never calls the sender. So the step that starts a second group has never run in any test.

## Does it matter

If that step went wrong, for example if k were not reset or the groups were formed in a different order than the recipient scans in, a payment to a second recipient would go to an output that recipient never finds. All shipped tests would still pass, because none has two scan keys.

## What would fix it

Add a test with at least three recipients over two distinct scan keys, in an interleaved input order, that scans with each scan key and checks that every output is found with the expected k; optionally add the sender to the fuzz harness with a selector that builds recipients from fuzz input.

## Words I introduce

None: the record uses the names of the pinned sources.

## Detail

Pinned lines: sender loop main_impl.h L255-285 (sort L255, new-group test L259, shared secret and k = 0 L268-269, k++ L284); sort L28-47. Callers: test_verify.c L516-522 (two recipients, both scan_pk), L593, L611; ctime_tests.c L392, L525 (one recipient); fuzz_p521.c L59-282 (no sender call). No pinned code was built or run.
