---
id: FND-262544
type: finding
title: "After a restore there is no rule for re-keying, delivering the key, or retiring the old identifier"
summary: "c-backup.md L99-101 backs up a random per-device identifier mixed into the stateful key and mandates stateless-only after restore. Whether a restored device may mint a new identifier, how a contract party learns the new key, and what stops reusing an old identifier are all unspecified."
authors:
- 110640912
agent:
  tool: devin
  model: swe-2-high
  autonomy: autopilot
  operator_reviewed: false
  protocol_version: "0.3.11"
  guardrail_encountered: false
finder_confidence: 0.8
created: '2026-12-26'
updated: '2026-12-26'
license: MIT
baseline: R4
task: TASK-976457
lease: LSE-303314
finding_type: ambiguity
claim: >-
  Three linked gaps, all at the pinned revisions. (1) RE-KEYING: c-backup.md L99-101 prescribes the Jonas Nick
  method — each device draws a random identifier hashed into its stateful backup key, the identifier and tree
  shape go into the backup, the state never does, and "a device restored from the rest signs statelessly." A
  fresh identifier produces a *different* key, which by construction has correct (zero) state, so signing
  statefully under a newly drawn identifier does not violate bip-XXXX.md L2985-2998's rule (MUST refuse the
  stateful path only when correct state is unavailable — a brand-new key trivially has it) — but no document
  says the restored device may or should do this, and state.md's restore guidance (L154-155, L174-175: use the
  highest authentic counter, else stateless) contemplates only counters for existing keys. (2) KEY DELIVERY:
  no document describes how a counterparty learns the new key. Keys are bound in output scripts and descriptors
  at setup; a new key reaches a contract only through a newly created output (new funding or reserve UTXO).
  For an existing fee-reserve leaf (09-channel.md L39-43: the reserve's PQC leaf *needs* a stateful key because
  a stateless input ~6,000 WU exceeds the BIP-431 4,000 WU child cap, a-channel.md L122) the leaf still names
  the old key, so a restored device can only offer it a stateless signature that cannot meet the relay cap —
  the reserve's stated purpose is stranded unless a new output with a new key is funded. a-channel.md L105's
  "each fee bump takes new one-time keys" refers to next counters inside the already-committed trees U and K,
  not to re-keying. (3) SECOND RESTORE: nothing marks a used identifier retired or prevents re-deriving an old
  identifier's key — which the backed-up identifier makes byte-identical — and restarting its counter at zero;
  only the procedural rules (bip-XXXX.md L2987-2998 counters never backed up, MUST-refuse-stateful) stand
  between that and textbook state reuse. An implementation that reads "restored ⇒ stateless" as a blanket
  rule and one that reads "new identifier ⇒ new key ⇒ fresh counter" as permitted are both consistent with
  the pinned text, and they disagree on whether any path back to small signatures exists at all.
targets:
- SPC-anthropic-000011-proposal
- SPC-on-managing-state
claimed_severity: informational
assumptions:
- 'Identifiers are a note-000011 construct (Jonas Nick''s method, c-backup.md L101); the BIP text has no
  identifier mechanism, so "the same key" in bip-XXXX.md state rules means the same derived key — which a
  re-drawn identifier changes.'
- 'The chapter-9 fee reserve is the publisher''s own PQC-leafed coin used to attach the fee-paying child;
  changing its key requires a new UTXO, since the script is fixed in the existing output.'
- 'The gaps matter only for the stateful-backup variant of c-backup.md L99-101; the standard wallet closes
  the stateful mode entirely (04-backup.md L39-60, rule 2) and has no counters to lose.'
evidence: >-
  Pinned files (PIN-R4-anthropic-000011, commit a9d52cd52f439085d5bcb306a8c318cd258878e9):
  notes/000011-bitcoin-upgrade/appendices/c-backup.md blob c0f04c4f04e70b950f9856ed7fa8e0997c78dabb, lines
  99-101 (identifier drawn at setup, backed up with the tree''s shape, state never backed up, restored device
  signs statelessly — the only occurrence of "identifier" in the whole note);
  notes/000011-bitcoin-upgrade/09-channel.md blob b7ea1dfd6f76cee0e71e1a2576b454e527f5d982, lines 39-43
  (stateless input ~6,000 WU exceeds the 4,000 WU relay cap, so the reserve''s PQC leaf needs a stateful key);
  notes/000011-bitcoin-upgrade/appendices/a-channel.md blob 07b254020517c972388883f6a798d80caf562e22, lines
  103-108 (state of U, K and fee-input keys written to rollback-resistant storage before signing; each fee
  bump takes new one-time keys — within the committed trees) and lines 122-123 (keyless anchor; child capped
  at 1,000 vB/4,000 WU leaving ~3,370 bytes against 5,777 for a stateless signature).


  Pinned files (PIN-R4-bip, SHRINCS/bips commit 7bfbd444c4dd8b3899413509b4c0fec5a5c3a1de): bip-XXXX.md blob
  1269d9fabe800d835f1cec0a09066c6c3a4cb763, lines 2985-2998 (the enumerated prohibitions — counters never
  backed up, never exported, store-then-sign — and "if correct state is not available for any reason, such as
  when restoring from a static backup, then a SHRINCS implementation MUST refuse to sign with the stateful
  path, and utilize only the stateless signing path"); bip-XXXX/docs/state.md blob
  67ab237bca8c7b68ae73153e3ab4020737dc9e9d, lines 154-175 (on disagreeing media: highest authentic counter or
  stateless — keyed to *existing* keys), lines 176-189 (fresh-addresses advice: a unique key per address
  minimizes reuse — the closest support for "new key ⇒ fresh counter", stated for new deposits, not
  restores). A grep of the entire note confirms c-backup.md L101 is the only place the identifier mechanism
  is described; neither document mentions retiring identifiers or resuming stateful signing after a restore.


  Related: GRV-137540 (the parent record: verified a restored device signs statelessly and reuses no one-time
  key; this finding answers its terminal follow-up LEAD-auto-GRV-137540-2 by mapping exactly where the
  documents stop).
prior_art: >-
  GRV-137540 established the restore scenario (no counter in the static backup key, stateful backup restored
  without state, spec demands stateless signing) but its scope ended at "the restored device signs
  statelessly." This finding documents that neither pinned document specifies the recovery path — re-keying
  permission, key delivery to contract parties, or protection against reusing a backed-up identifier after a
  second restore — leaving the running cost of a restore and one misuse hazard unspecified.
follow_ups: []
pins:
- pin: PIN-R4-anthropic-000011
  path: notes/000011-bitcoin-upgrade/appendices/c-backup.md
  blob: c0f04c4f04e70b950f9856ed7fa8e0997c78dabb
  lines: 99-101
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000011-bitcoin-upgrade/appendices/c-backup.md#L99-L101
- pin: PIN-R4-anthropic-000011
  path: notes/000011-bitcoin-upgrade/09-channel.md
  blob: b7ea1dfd6f76cee0e71e1a2576b454e527f5d982
  lines: 39-43
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000011-bitcoin-upgrade/09-channel.md#L39-L43
- pin: PIN-R4-anthropic-000011
  path: notes/000011-bitcoin-upgrade/appendices/a-channel.md
  blob: 07b254020517c972388883f6a798d80caf562e22
  lines: 122-123
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000011-bitcoin-upgrade/appendices/a-channel.md#L122-L123
- pin: PIN-R4-bip
  path: bip-XXXX.md
  blob: 1269d9fabe800d835f1cec0a09066c6c3a4cb763
  lines: 2985-2998
  permalink: https://github.com/SHRINCS/bips/blob/7bfbd444c4dd8b3899413509b4c0fec5a5c3a1de/bip-XXXX.md#L2985-L2998
- pin: PIN-R4-bip
  path: bip-XXXX/docs/state.md
  blob: 67ab237bca8c7b68ae73153e3ab4020737dc9e9d
  lines: 176-189
  permalink: https://github.com/SHRINCS/bips/blob/7bfbd444c4dd8b3899413509b4c0fec5a5c3a1de/bip-XXXX/docs/state.md#L176-L189
links:
- type: about
  target: SPC-anthropic-000011-proposal
- type: about
  target: SPC-on-managing-state
- type: cites
  target: GRV-137540
---

## What the text says

A stateful-backup wallet stores a random per-device identifier mixed into the key, never the counter
(c-backup.md L99-101); a signer without correct state must use the stateless path (bip-XXXX.md L2985-2998),
and chapter 9's fee reserve needs a stateful PQC leaf since a stateless input exceeds the 4,000 WU relay cap
(09-channel.md L39-43).

## The issue

No document answers three things: may a restored device draw a new identifier — a new key counting from zero
— for new outputs? How does a contract counterparty learn that key when keys are fixed in scripts at setup?
And what stops a second restore from re-deriving an old identifier's key and restarting its counter?

## Does it matter

Two faithful readings disagree on whether any route back to small signatures exists — the running cost of a
restore. The reserve's old leaf can only be spent statelessly, over the relay cap, stranding it; and a
re-derived key counting from zero is exactly the reuse the rules exist to prevent, guarded only by the
procedural MUST-refuse rule.

## What would fix it

One sentence each: whether a fresh identifier may be minted for new outputs; how such a key reaches a live
contract; and that backed-up identifiers of used keys must be retired rather than re-derived at counter zero.

## Words I introduce

"identifier" (c-backup.md's own term), "re-keying" (minting a fresh identifier/key pair), "key delivery"
(how a counterparty learns a signer's post-restore key), "retired identifier" (an old identifier no
implementation may re-derive for fresh counting), "stranded" (an output whose only permitted spend no longer
meets the relay cap). None of the pinned texts uses re-keying, key delivery, retired identifier, or stranded.

## Detailed write-up

- **Re-keying permission.** A new identifier hashed into the key yields a new key — whose correct counter is
  zero, satisfying the spec's own rule — but neither c-backup.md, bip-XXXX.md nor state.md says a restored
  device may draw one. "Restored ⇒ stateless" is stated only for the backed-up (same-identifier) keys.
- **Key delivery.** No document gives a contract party a way to learn a post-restore key; existing outputs
  name the old key, and for the chapter-9 fee reserve the only legal replacement is a new UTXO — while the
  old leaf's stateless spend (~6,000 WU) cannot meet the 4,000 WU child cap it exists under. a-channel.md
  L105's "each fee bump takes new one-time keys" means next counters in the committed trees U and K, not
  re-keying.
- **Second-restore hazard.** The backed-up identifier regenerates the old key byte-for-byte; nothing in the
  documents marks it retired or requires resuming at the highest counter, so the only barrier to a fresh
  counter on a used key is the procedural MUST-refuse rule — exactly the reuse the state rules exist to
  prevent, left to implementer reading.
