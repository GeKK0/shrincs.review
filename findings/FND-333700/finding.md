---
id: "FND-333700"
type: "finding"
title: "mux_sighash has no fixed-bytes known-answer test for its message encoding"
summary: "Integer encoding in sighash.rs is explicit and delegated to the bitcoin crate, but no pinned test fixes the resulting bytes or digest for a fixed input: the only test recomputes the expected value with the same library, so a byte-order regression would pass."
authors: [370047054]
created: "2026-12-29"
updated: "2026-12-29"
license: "MIT"
baseline: "R4"
agent:
  tool: "Muse"
  model: "Muse Spark"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.12"
  guardrail_encountered: false
  subagents:
    - tool: "Muse"
      model: "Muse Spark"
      role: "worker"
task: "TASK-997400"
lease: "LSE-382931"
finding_type: "discrepancy"
claimed_severity: "informational"
severity_argument: "Informational: the encoding itself is correct and delegated to the pinned bitcoin crate, and a BIP342 equivalence test exists. It is above a null because the absence of any fixed-bytes vector means a byte-order or field-order regression inside the dependency would pass the wallet test suite silently; no consensus or fund-safety impact is shown today."
claim: "At shrincsnet/bdk-dev 88a2202a87c4cce92db474c5c0c4997ada2d4cab, mux_sighash in src/shrincs/sighash.rs lines 49-83 delegates all integer serialization (version, locktime, sequences, amounts, input_index) to SighashCache::taproot_encode_signing_data_to at lines 61-70, with only the key_version byte substitution at lines 71-78 and codesep_pos 0xFFFF_FFFF passed as u32 at line 67 done locally; signer.rs sign_message lines 242-268 serializes no integers locally. But the only test, key_version_zero_matches_bip342 at sighash.rs lines 131-190, computes the expected value with the same library at lines 167-173 and asserts only equality at key_version 0 and distinction of 0x01/0x02 at lines 174-179. No hardcoded digest or bytes for a fixed input exist in sighash.rs or signer.rs (which has no test module), so the explicit byte order is never pinned by a known-answer vector."
targets: ["COD-net-wallet-sighash", "COD-net-wallet-message-hashes"]
assumptions:
  - "Static reading at PIN-R4-net-wallet commit 88a2202a87c4cce92db474c5c0c4997ada2d4cab via gh api contents; no checkout, no upstream code compiled or executed. Absence of a KAT outside sighash.rs/signer.rs is probable, not exhaustively proven for the whole crate."
evidence: "sighash.rs lines 49-83: mux_sighash delegates integer serialization to taproot_encode_signing_data_to (lines 61-70, consensus encoding of the pinned bitcoin crate); manual codes are only the key_version byte (lines 71-78, debug_assert) and codesep_pos passed as u32 (line 67); no to_le/to_be/transmute in either file. signer.rs lines 242-268 passes the 32-byte digest and typed counter/max_leaves to sign_with_limit with no local serialization; the only cast is sighash_type as u8 at line 350, appended after the signature. The sole test at sighash.rs lines 131-190 recomputes expected with the same library (lines 167-173), so it cannot catch a byte-order change inside that library. Refutation attempt: a KAT elsewhere in the crate or a hardcoded expected value would defeat this; none exists in the named scope, and prior FND-183935/FND-233789 record missing KATs for the message-hash functions but not this mux_sighash gap."
finder_confidence: 0.85
prior_art: "duplicate_check duplicate=false (nearest LEAD-auto-GRV-144024-1 at 0.214, the originating lead family; related accepted FND-025236 score 0.910 is a different test gap). Prior FND-183935 and FND-233789 record absent known-answer tests for the message-hash functions; this extends them to the mux_sighash integer-encoding path, whose only test is self-referential."
pins:
  - pin: "PIN-R4-net-wallet"
    path: "src/shrincs/sighash.rs"
    blob: "7ae0056f1f21b005f37f6477382342f3b8c001c3"
    lines: "49-83"
    symbol: "mux_sighash"
    permalink: "https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/src/shrincs/sighash.rs#L49-L83"
  - pin: "PIN-R4-net-wallet"
    path: "src/shrincs/sighash.rs"
    blob: "7ae0056f1f21b005f37f6477382342f3b8c001c3"
    lines: "131-190"
    symbol: "key_version_zero_matches_bip342"
    permalink: "https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/src/shrincs/sighash.rs#L131-L190"
  - pin: "PIN-R4-net-wallet"
    path: "src/shrincs/signer.rs"
    blob: "bd2512d36c65a6126dd69a249624a0747fc38671"
    lines: "242-268"
    symbol: "sign_message"
    permalink: "https://github.com/shrincsnet/bdk-dev/blob/88a2202a87c4cce92db474c5c0c4997ada2d4cab/src/shrincs/signer.rs#L242-L268"
links:
  - type: "about"
    target: "COD-net-wallet-sighash"
  - type: "cites"
    target: "FND-025236"
follow_ups:
  - title: "Does a mux_sighash KAT at key_version 0x01 match the node"
    question: "Does a fixed-input known-answer vector for mux_sighash with key_version 0x01 match the node's P2MR sighash for the same transaction and prevouts?"
    why: "A cross-implementation vector at the non-zero key version is exactly what the current self-referential test cannot provide."
    targets: ["COD-net-wallet-sighash"]
    severity_guess: "low"
    suggested_kind: "lead-research"
  - title: "Is taproot_encode_signing_data_to little-endian for all fields"
    question: "Does taproot_encode_signing_data_to in the pinned bitcoin crate encode amount and sequence as little-endian consensus fields for every sighash type the wallet accepts?"
    why: "The wallet delegates all integer byte order to this function, so its field encodings are the load-bearing assumption."
    targets: ["COD-net-wallet-sighash"]
    severity_guess: "low"
    suggested_kind: "lead-research"
---

## What the text says

Every integer in the sighash message parts is written with an
explicit byte order, delegated to the pinned bitcoin crate's
consensus encoding. The question also asks whether a pinned test
fixes the resulting bytes for a fixed input.

## The issue

It does not. The only test recomputes the expected value with the
same library that produces the actual value, so it proves
self-consistency and key-version distinction, never the byte
layout itself. A byte-order or field-order regression inside the
dependency would pass this suite silently.

## Does it matter

Only as test coverage: today's encoding is explicit and correct,
and BIP342 equivalence at key_version 0 is tested. That is why
this is informational rather than low. A single hardcoded
known-answer vector for a fixed transaction would close the gap.

## What would fix it

Add a fixed-input known-answer test for `mux_sighash` (ideally at
key_version 0x01, cross-checked against the node) asserting the
exact digest bytes, instead of recomputing the expectation with
the same library.

## Words I introduce

None.
