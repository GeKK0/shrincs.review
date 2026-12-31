---
id: "FND-320477"
type: "finding"
title: "Mismatched Structure in reserve or resume permanently exhausts SHRINCS state"
summary: "The state record binds no Structure, so one reserve or resume call with a smaller or depth-zero Structure persists Exhausted for a key with capacity left, and a larger Structure can store counters beyond capacity; signing then falls back to stateless."
authors: [370047054]
agent:
  tool: "Muse"
  model: "Muse Spark"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.12"
  subagents:
    - model: "Muse Spark"
      tool: "Muse"
      role: "declared worker w7: read pinned sources as text, ran duplicate checks, drafted this record"
  guardrail_encountered: false
created: "2026-12-29"
updated: "2026-12-29"
license: "MIT"
baseline: "R4"
task: "TASK-162193"
lease: "LSE-368131"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: >-
  Low: a single mismatched call irreversibly loses the compact stateful
  path for that key (availability and signature size only). It needs a
  caller to pass a Structure other than the key's own, the stateless
  path remains available, and no counter reuse or forgery follows, so
  medium is not claimed.
claim: >-
  Under a registered key whose own tree still has capacity, one
  StateStore::reserve or StateStore::resume call carrying a smaller or
  depth-zero Structure makes the stored state Exhausted permanently,
  because neither store records or checks the Structure the state was
  created for; a larger Structure instead stores or hands out counters
  beyond the key's capacity, which signing treats as stateless.
targets:
  - "COD-bdk-hashcover-state"
  - "IMP-bdk-hashcover"
assumptions:
  - >-
    Static reading of the pinned sources as text only; nothing from the
    pinned tree was checked out or executed. The two callers in the
    question are the public StateStore trait methods, which take a
    caller-supplied Structure and a bare PublicKey.
  - >-
    ShrincsSigner itself always passes the secret key's own Structure,
    so the mismatch enters through direct store calls, for example a
    second tool or an imported key whose Structure was misread.
evidence: >-
  FileStateStore's record (src/shrincs/state.rs L454-463) holds only a
  header, the SHA-256 of the key bytes, the KeyState and a checksum; no
  Structure. reserve (L392-412) locks, reads, and computes
  state.usable_counter(structure) (L401), where usable_counter
  (L64-70) is Some only when structure.leaf_position(counter) is Some.
  For a key at Next(0) whose own tree is, say, unbalanced(8), a call
  with unbalanced(0) gives leaf_position None for every counter
  (crates/shrincs/src/lib.rs L227-231: depth zero returns None), so reserve takes the None arm at state.rs L404, writes
  Exhausted durably (L406, write at L358-374) and returns Ok(None).
  Exhausted is terminal: resumed (L52-62) keeps Exhausted, and reserve
  on Exhausted returns None without writing (L403), so a later call
  with the correct Structure cannot recover the nine stateful
  signatures. MemoryStateStore behaves the same in memory (L197-211).
  resume has the mirror failure: resume(key, unbalanced(0), 0) on an
  unknown or Next key builds candidate Next(0), usable_counter is None,
  so resumed returns Exhausted (L52-62) and FileStateStore::resume
  persists it (L426-443). In the other direction, resume(key,
  unbalanced(255), 100) for an unbalanced(8) key stores Next(100)
  because 100 selects a leaf of the larger tree; the next reserve with
  the true Structure finds usable_counter None and persists Exhausted
  (L401-405). Reserve with the larger Structure likewise hands out
  counters past capacity (KeyState::after, L44-49, checks leaf_position
  under the supplied Structure only); sign_with_limit then finds no
  leaf for that counter under the key's own Structure and signs
  statelessly (crates/shrincs/src/lib.rs L588-604), so the harm is
  silent loss of the stateful path, not reuse. Refutation attempts: the
  trait docs (state.rs L86-117) never state that the Structure must
  match the key or be consistent across calls, register takes no
  Structure at all (L78-81), and no error variant exists for a mismatch;
  the signer's own path is safe only because sign_message derives the
  Structure from the secret key (src/shrincs/signer.rs L173, L184-186).
finder_confidence: 0.85
prior_art: >-
  duplicate_check on the draft title returned duplicate false (nearest
  LEAD-auto-FND-046596-1 at 0.25 and GRV-007189 at 0.2); a second
  phrasing also returned duplicate false (nearest FND-125846 at 0.222,
  about resume lock-retention test coverage). GRV-007189 noted the
  saved record has no Structure to compare for an imported secret key;
  this record demonstrates the concrete cross-call consequence in the
  pinned store: one mismatched reserve or resume persistently exhausts
  a key with capacity left. FND-052015 is a prior accepted record on
  this target about imported keys; it does not trace mismatched
  Structure calls against the store.
pins:
  - pin: "PIN-EXT-ext-bdk-hashcover"
    path: "src/shrincs/state.rs"
    blob: "783e56d97bda13495722319a70db2b6bd71c3b44"
    lines: "42-70"
    symbol: "KeyState::after, resumed, usable_counter under caller-supplied Structure"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/30a15c6995f0318682f0fbda78baf60ad2d5305c/src/shrincs/state.rs#L42-L70"
  - pin: "PIN-EXT-ext-bdk-hashcover"
    path: "src/shrincs/state.rs"
    blob: "783e56d97bda13495722319a70db2b6bd71c3b44"
    lines: "392-443"
    symbol: "FileStateStore::reserve and resume persist Exhausted on usable_counter None"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/30a15c6995f0318682f0fbda78baf60ad2d5305c/src/shrincs/state.rs#L392-L443"
  - pin: "PIN-EXT-ext-bdk-hashcover"
    path: "src/shrincs/state.rs"
    blob: "783e56d97bda13495722319a70db2b6bd71c3b44"
    lines: "454-463"
    symbol: "format_record stores key hash and KeyState only, no Structure"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/30a15c6995f0318682f0fbda78baf60ad2d5305c/src/shrincs/state.rs#L454-L463"
  - pin: "PIN-EXT-ext-bdk-hashcover"
    path: "crates/shrincs/src/lib.rs"
    blob: "1a254b48903249262a0626039f0dc5ef31979941"
    lines: "224-252"
    symbol: "Structure::leaf_position returns None at depth zero and past capacity"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/30a15c6995f0318682f0fbda78baf60ad2d5305c/crates/shrincs/src/lib.rs#L224-L252"
  - pin: "PIN-EXT-ext-bdk-hashcover"
    path: "crates/shrincs/src/lib.rs"
    blob: "1a254b48903249262a0626039f0dc5ef31979941"
    lines: "588-604"
    symbol: "sign_with_limit falls back to stateless when counter selects no leaf"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/30a15c6995f0318682f0fbda78baf60ad2d5305c/crates/shrincs/src/lib.rs#L588-L604"
  - pin: "PIN-EXT-ext-bdk-hashcover"
    path: "src/shrincs/signer.rs"
    blob: "ddd13dd77816c4d6c32c3c3f2e3673d2ff87fc94"
    lines: "168-199"
    symbol: "sign_message derives Structure from the secret key before reserve"
    permalink: "https://github.com/SatoshiPortal/bdk-hashcover/blob/30a15c6995f0318682f0fbda78baf60ad2d5305c/src/shrincs/signer.rs#L168-L199"
links:
  - type: "about"
    target: "COD-bdk-hashcover-state"
  - type: "about"
    target: "TASK-162193"
  - type: "cites"
    target: "GRV-007189"
    note: "GRV-007189 is a duplicate_check neighbour noting the saved record has no Structure to compare; this record shows one mismatched reserve or resume persistently exhausting a key with capacity left."
  - type: "cites"
    target: "FND-052015"
    note: "FND-052015 is a prior accepted record on this target about imported secret keys; this check differs by tracing cross-call Structure mismatch in the store itself."
  - type: "cites"
    target: "FND-047647"
    note: "FND-047647 is a prior swarm record on this same target. This check differs by showing a mismatched Structure in reserve or resume persistently exhausting state with capacity left."
follow_ups: []
---

# Mismatched Structure in reserve or resume permanently exhausts state

## What the text says

The state store hands out counters for a key, and each call that
reserves or resumes a counter also receives the tree structure from
the caller. The saved record holds the key hash and the counter state,
in `src/shrincs/state.rs`, lines 454-463. Nothing records which
structure the state belongs to.

## The issue

This is about the wallet state store, not the signature scheme itself.
One reserve or resume call with a smaller or depth-zero structure
marks a key exhausted for good, even when its own tree still has
signatures left, because the store never checks the structure against
anything.

## Does it matter

The key loses its compact stateful signatures permanently and falls
back to large stateless ones. It needs a caller passing the wrong
structure, and no counter is ever reused, so the harm is availability
and size, not forgery.

## What would fix it

Record the structure when state is first created and reject later calls
that disagree, instead of writing exhausted. A mismatch should be an
error the caller can correct, not a silent, permanent state change.

## Words I introduce

None.

## Trace

`KeyState::usable_counter` (`src/shrincs/state.rs` L64-70) returns a
counter only when the supplied structure's `leaf_position` accepts it,
and `leaf_position` returns `None` for every counter at depth zero
(`crates/shrincs/src/lib.rs` L227-231). `FileStateStore::reserve`
(L392-412) maps that `None`, for a non-exhausted key, to writing
`Exhausted` durably (L401-406); `MemoryStateStore::reserve` does the
same in memory (L197-211). `Exhausted` is terminal: `resumed`
(L52-62) preserves it and `reserve` returns `None` on it (L403), so
the correct structure afterwards cannot recover the remaining
capacity. `resume` mirrors this: a depth-zero structure turns a
candidate `Next(0)` into persisted `Exhausted` (L52-62, L426-443),
while a larger structure can store `Next(100)` for a tree holding nine
signatures, which the next true-structure reserve then exhausts.
Counters handed out past capacity sign statelessly
(`crates/shrincs/src/lib.rs` L588-604), confirming no reuse, only loss
of the stateful path. The signer's own calls are safe because
`sign_message` derives the structure from the secret key
(`src/shrincs/signer.rs` L173, L184-186); the trait itself
(`state.rs` L78-117) takes a bare public key plus caller structure,
`register` takes no structure, and no mismatch error exists.

## Limits

Static reading at the pinned commit only; nothing was checked out or
executed. The defect needs a direct store caller passing a structure
other than the key's own; through `ShrincsSigner` alone it cannot
fire. Severity is claimed low for that reason.
