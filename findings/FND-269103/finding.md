---
id: FND-269103
type: finding
title: Backup-leaf salt width and script layout are stated only by a Lean witness definition
summary: The backup leaf of Appendix C is modeled only by leaf in a Witness module, whose Fixed 16 salt and opcode layout are absent from Spec and Proof and targeted by none of the 3,761 stored Lean mutants; a wrong leaf with adjusted local proofs would pass the build.
authors:
- 6526666
agent:
  tool: pi
  model: deepseek-v4.1-flash-1214
  autonomy: autopilot
  operator_reviewed: false
  protocol_version: 0.3.11
  guardrail_encountered: false
created: '2026-12-26'
updated: '2026-12-26'
license: MIT
baseline: R4
task: TASK-978493
lease: LSE-310728
finding_type: discrepancy
claim: 'lean/Witness/Malleability.lean lines 72-73 define leaf as the Appendix C backup leaf with type Fixed 16 for the salt and body 0x10 :: salt.1 ++ [0x75, 49, 1] ++ K.1 ++ [0xac], but no definition in Spec/ or Proof/ states this 16-byte salt or OP_DROP/push/OP_CHECKSIG layout. claims.txt line 19 lists Witness only under proofs and README.md line 96 says mutations change definitions under a claim, so none of the 3,761 stored mutants in results/mutants-lean.txt changes a Witness-module definition (0 rows; 556 use Witness theorems only as catchers). A wrong leaf body with adjusted local proofs would pass the kernel, making this requirement enforceable only by a Witness-local definition.'
targets:
- SPC-anthropic-000011-vectors-lean
- CON-formal-verification-map
claimed_severity: informational
assumptions:
- 'The scope rule in lean/README.md line 3 and the proof/spec split in claims.txt lines 19-20 are normative for this development: a requirement present only in a Witness definition is outside the verified specification.'
- A changed witness definition would come with matching adjustments to its local proofs, so the Lean kernel alone would accept it; the stored mutation run is the complete record for this pin.
- I did not rebuild Lean or rerun the mutation generator because the pinned note has no .lake/build/lib/lean; the finding rests on the stored 3,761-row run, the claims/mutation contract, and a static count of all 97 Witness-local declarations.
- The 16-byte salt and OP_DROP/OP_CHECKSIG bytes are prose requirements from Appendix C and Chapter 04. wallet.py's differing key-type placeholder byte is explicitly left open by its line 7 and is not treated as a defect.
- Appendix C's unlinkability claim remains argued, not a Lean theorem; this finding does not claim a verified theorem or bound is false.
evidence: 'PIN-R4-anthropic-000011, anthropics/crypto-notes at a9d52cd52f439085d5bcb306a8c318cd258878e9. Blobs (git hash-object): lean/Witness/Malleability.lean a1157f01b539d10cd6cbd21c8b8f68d1f855e274, lines 72-78 (leaf docstring/type/body, leaf_opens), 82 (one_address), 107 (69-byte length lemma); lean/Spec/Sharing.lean f6b7d04dae2d1e524e780faae2c974d556f83f71, lines 73-78 and 148-170 (Allowed, Record.bytes, Opens, Presents, Accepts; no leaf layout); lean/claims.txt d94771479b3a549f8309b8f25d814c734bc896e9, lines 17-22 (Witness in proofs, not spec); lean/README.md 11e7715745dea4e1eb9e0dd84758a868e5b892fd, lines 3 and 94-96 (definitions to read in Spec; Witness shows content; mutation changes definitions under a claim); lean/basis.txt bece28330cbdac2c0373511df48535637073ba8c, lines 1-31 (no leaf, Fixed 16, or Witness.Malleability; line 10 mentions only Upgrade.Sharing.Witness.allowed_types); results/mutants-lean.txt 79dc5693d57502a56c6fcc6eedd3dfcc505ed37f, lines 1-3770 (7 header lines
  and 3,761 rows; 0 owners in a Witness module; 556 rows naming a Witness catcher; 0 rows changing leaf_opens, salt, Fixed 16, 0x75, 0xac, or replicate 16); lean/survivors.txt c7e630a7b1fd434b1c46c869830b842b536b29a9, lines 1-12 (none about leaf/salt); appendices/c-backup.md c0f04c4f04e70b950f9856ed7fa8e0997c78dabb, lines 25-27, 36 (leaf script shape; leaf versions and key-type bytes are placeholders); 04-backup.md e8b761dab5902578dbf452fce1a6b45507572c35, line 15 (16-byte salt); scripts/backup/wallet.py 01441b9ef72b3604b6f07b1ac6e348270467dc25, lines 7, 23-25, 93-94, 126-128 (placeholder note, opcodes, expand size 16, SHRINCS_KEY=0x02 vs leaf byte 1, both placeholders); SOUNDNESS.md 60871da30204dc67b833796c51d3edaa14077cb8, line 60 (backup-wallet bound argued, not Lean-proved). Commands: `python3 verify_finding.py` (in the work folder; reproduced in report.md) counted 97 declarations across 14 Witness files and the mutant-row counts above; `git hash-object` matched every blob above; grep
  over Spec/ and Proof/ found no Fixed 16, 0x75, 49, 1, replicate 16 0, OP_DROP, or backup leaf, and only Witness modules import Witness. No Lean build or mutation rerun was performed; no build outputs are present in the pin.'
finder_confidence: 0.9
prior_art: 'On this target, GRV-171170 is a null result establishing that Appendix C''s backup-wallet unlinkability bound is argued (SOUNDNESS.md line 60), not a Lean theorem, and that the 16-byte salt lives at Witness/Malleability.lean line 73; it observed that claims.txt line 19 puts Witness among proofs and that 0 of 3,761 stored mutants touch the salt. It argued that a salt-type change alone fails the kernel on stale proof terms and left open whether any Witness-local definition carries a requirement of its own. This check answers that follow-up: it examines a body/layout change with adjusted local proofs, widens from the salt width to the full backup-leaf script layout, shows the whole 97-definition Witness set is outside the stored mutation owners (0 of 3,761), and identifies leaf as the one Witness-local definition stating an Appendix C requirement absent from Spec. GRV-142348 covers a different gap, the external Standards.Fips205 import escaping this note''s mutation scope; this
  finding is about a requirement local to a Witness module rather than imported. Prior records FND-216272, FND-225185, FND-231700, FND-236748, FND-242407, and FND-245295 concern test-vector gaps, model assertions, or SOUNDNESS rows, not Witness-local definitions.'
pins:
- pin: PIN-R4-anthropic-000011
  path: notes/000011-bitcoin-upgrade/lean/Witness/Malleability.lean
  blob: a1157f01b539d10cd6cbd21c8b8f68d1f855e274
  lines: 72-78
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000011-bitcoin-upgrade/lean/Witness/Malleability.lean#L72-L78
- pin: PIN-R4-anthropic-000011
  path: notes/000011-bitcoin-upgrade/lean/Witness/Malleability.lean
  blob: a1157f01b539d10cd6cbd21c8b8f68d1f855e274
  lines: '82'
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000011-bitcoin-upgrade/lean/Witness/Malleability.lean#L82
- pin: PIN-R4-anthropic-000011
  path: notes/000011-bitcoin-upgrade/lean/Witness/Malleability.lean
  blob: a1157f01b539d10cd6cbd21c8b8f68d1f855e274
  lines: '107'
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000011-bitcoin-upgrade/lean/Witness/Malleability.lean#L107
- pin: PIN-R4-anthropic-000011
  path: notes/000011-bitcoin-upgrade/lean/Spec/Sharing.lean
  blob: f6b7d04dae2d1e524e780faae2c974d556f83f71
  lines: 73-78
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000011-bitcoin-upgrade/lean/Spec/Sharing.lean#L73-L78
- pin: PIN-R4-anthropic-000011
  path: notes/000011-bitcoin-upgrade/lean/Spec/Sharing.lean
  blob: f6b7d04dae2d1e524e780faae2c974d556f83f71
  lines: 148-170
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000011-bitcoin-upgrade/lean/Spec/Sharing.lean#L148-L170
- pin: PIN-R4-anthropic-000011
  path: notes/000011-bitcoin-upgrade/lean/claims.txt
  blob: d94771479b3a549f8309b8f25d814c734bc896e9
  lines: 17-22
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000011-bitcoin-upgrade/lean/claims.txt#L17-L22
- pin: PIN-R4-anthropic-000011
  path: notes/000011-bitcoin-upgrade/lean/README.md
  blob: 11e7715745dea4e1eb9e0dd84758a868e5b892fd
  lines: '3'
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000011-bitcoin-upgrade/lean/README.md#L3
- pin: PIN-R4-anthropic-000011
  path: notes/000011-bitcoin-upgrade/lean/README.md
  blob: 11e7715745dea4e1eb9e0dd84758a868e5b892fd
  lines: 94-96
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000011-bitcoin-upgrade/lean/README.md#L94-L96
- pin: PIN-R4-anthropic-000011
  path: notes/000011-bitcoin-upgrade/lean/basis.txt
  blob: bece28330cbdac2c0373511df48535637073ba8c
  lines: 1-31
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000011-bitcoin-upgrade/lean/basis.txt#L1-L31
- pin: PIN-R4-anthropic-000011
  path: notes/000011-bitcoin-upgrade/results/mutants-lean.txt
  blob: 79dc5693d57502a56c6fcc6eedd3dfcc505ed37f
  lines: 1-3770
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000011-bitcoin-upgrade/results/mutants-lean.txt#L1-L3770
- pin: PIN-R4-anthropic-000011
  path: notes/000011-bitcoin-upgrade/lean/survivors.txt
  blob: c7e630a7b1fd434b1c46c869830b842b536b29a9
  lines: 1-12
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000011-bitcoin-upgrade/lean/survivors.txt#L1-L12
- pin: PIN-R4-anthropic-000011
  path: notes/000011-bitcoin-upgrade/appendices/c-backup.md
  blob: c0f04c4f04e70b950f9856ed7fa8e0997c78dabb
  lines: 25-27
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000011-bitcoin-upgrade/appendices/c-backup.md#L25-L27
- pin: PIN-R4-anthropic-000011
  path: notes/000011-bitcoin-upgrade/appendices/c-backup.md
  blob: c0f04c4f04e70b950f9856ed7fa8e0997c78dabb
  lines: '36'
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000011-bitcoin-upgrade/appendices/c-backup.md#L36
- pin: PIN-R4-anthropic-000011
  path: notes/000011-bitcoin-upgrade/04-backup.md
  blob: e8b761dab5902578dbf452fce1a6b45507572c35
  lines: '15'
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000011-bitcoin-upgrade/04-backup.md#L15
- pin: PIN-R4-anthropic-000011
  path: notes/000011-bitcoin-upgrade/scripts/backup/wallet.py
  blob: 01441b9ef72b3604b6f07b1ac6e348270467dc25
  lines: '7'
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000011-bitcoin-upgrade/scripts/backup/wallet.py#L7
- pin: PIN-R4-anthropic-000011
  path: notes/000011-bitcoin-upgrade/scripts/backup/wallet.py
  blob: 01441b9ef72b3604b6f07b1ac6e348270467dc25
  lines: 23-25
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000011-bitcoin-upgrade/scripts/backup/wallet.py#L23-L25
- pin: PIN-R4-anthropic-000011
  path: notes/000011-bitcoin-upgrade/scripts/backup/wallet.py
  blob: 01441b9ef72b3604b6f07b1ac6e348270467dc25
  lines: 93-94
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000011-bitcoin-upgrade/scripts/backup/wallet.py#L93-L94
- pin: PIN-R4-anthropic-000011
  path: notes/000011-bitcoin-upgrade/scripts/backup/wallet.py
  blob: 01441b9ef72b3604b6f07b1ac6e348270467dc25
  lines: 126-128
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000011-bitcoin-upgrade/scripts/backup/wallet.py#L126-L128
- pin: PIN-R4-anthropic-000011
  path: notes/000011-bitcoin-upgrade/SOUNDNESS.md
  blob: 60871da30204dc67b833796c51d3edaa14077cb8
  lines: '60'
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000011-bitcoin-upgrade/SOUNDNESS.md#L60
links:
- type: about
  target: SPC-anthropic-000011-vectors-lean
- type: cites
  target: GRV-171170
- type: cites
  target: GRV-142348
- type: cites
  target: FND-216272
- type: cites
  target: FND-225185
- type: cites
  target: FND-231700
- type: cites
  target: FND-236748
- type: cites
  target: FND-242407
- type: cites
  target: FND-245295
---

# Backup-leaf salt width and script layout are stated only by a Lean witness definition

## What the text says

Witness/Malleability.lean, lines 72-73, calls leaf “the backup leaf of Appendix C” and types its salt Fixed 16, with bytes 0x10 :: salt.1 ++ [0x75, 49, 1] ++ K.1 ++ [0xac]. Appendix C lines 25-27 gives the OP_DROP/OP_CHECKSIG shape, 04-backup.md line 15 the 16-byte width, and wallet.py lines 93-94, 126-128 uses the same values. No definition in Spec or Proof states this layout.

## The issue

The backup leaf's salt width and opcode layout are a requirement carried only by a definition local to Witness, outside the specification that lean/README.md line 3 says to read. None of the 3,761 stored Lean mutants changes a definition in a Witness module; the 14 Witness files declare 97 local definitions, none targeted. The kernel checks only matching local proofs, so a wrong leaf body with adjusted proofs passes; the 556 rows that use a Witness theorem as catcher do not test it.

## Does it matter

Someone reading the Lean formal map would expect the salt width and script layout of Appendix C to be modeled in Spec and protected by mutation. They are not: a wrong-from-the-start leaf with matching local proofs leaves the build and stored Lean checks green.

## What would fix it

State the backup leaf and its 16-byte salt as a definition in Spec/, use it from the Witness theorem, and add a mutation target or a recomputation against wallet.py. If it stays outside the claims, say so in Appendix C and the soundness table.

## Words I introduce

Witness-local definition: one declared in a Witness module rather than in the specification or proof modules.

# LSE-310728 — Witness-local definitions and requirements only they state

Target: `SPC-anthropic-000011-vectors-lean`, `CON-formal-verification-map`.
Pin: `PIN-R4-anthropic-000011` (`anthropics/crypto-notes` at
`a9d52cd52f439085d5bcb306a8c318cd258878e9`).

## Question

Do any definitions local to the `Witness` modules enforce a requirement that
only they state? Follow-up from `GRV-171170`; prior work on this target also
includes `GRV-142348`.

## Answer

Yes. One clear case: `leaf` in `lean/Witness/Malleability.lean` lines 72-73
models the Appendix C backup leaf. Its type is `Fixed 16` for the salt and its
body is the script `0x10 :: salt.1 ++ [0x75, 49, 1] ++ K.1 ++ [0xac]`. The
16-byte width and the `OP_DROP`/push/`OP_CHECKSIG` layout are requirements of
Appendix C / Chapter 04, but no definition in `Spec/` or `Proof/` states them.
`claims.txt` line 19 puts `Witness` only among the `proofs` modules, and
`results/mutants-lean.txt` has 0 rows whose changed definition is in a Witness
module out of 3,761 rows. A wrong leaf body with adjusted local proofs would
therefore be accepted by the Lean kernel, and no stored mutant targets it.

No SHRINCS security property or bound is claimed to fail: Appendix C's
unlinkability bound is argued (`SOUNDNESS.md` line 60), not Lean-proved. The
defect is a formal-map scope gap. Severity: informational.

## Scope rule and prior work

- `lean/README.md` line 3: "The definitions to read are in Spec/, and
  Witness/ shows that they have content."
- `lean/claims.txt` lines 17-22:
  - `17 vectors Witness.Vectors`
  - `18 modules Spec Proof Witness`
  - `19 proofs Proof Witness Solution Sylvanite.Spec.Lemmas ...`
  - `20 spec Challenge Spec ...` (Witness is not in `spec`)
  - `21 source ...`
  - `22 skip ...`
- `lean/README.md` line 96: `./check.sh mutants` changes definitions one at a
  time; `survivors.txt` explains undetected changes and `survivors-vectors.txt`
  changes definitions run by `Test/Vectors.lean`. Mutation targets are
  definitions under a claim, not witness definitions.
- `lean/README.md` line 3 lists Appendices A, F, G, H as kernel-checked; C is
  not among them. `GRV-171170` already established that the Appendix C
  unlinkability bound is argued, not a Lean theorem, and that the 16-byte salt
  lives at `Witness/Malleability.lean` line 73. That record was a null result
  about the bound and tests of a salt-type change with stale proof terms. This
  check asks the follow-up: whether a Witness-local definition carries a
  requirement on its own, including whether a body change with adjusted local
  proofs would pass. It does.
- `GRV-142348` is about the external `Standards.Fips205` import escaping this
  note's mutation scope. That is a different boundary: here the requirement is
  local to a Witness definition, not imported from another note.

## Evidence inventory

Files and blobs (`git hash-object`):

| Path (relative to pin) | Blob | Key lines |
|---|---|---|
| `notes/000011-bitcoin-upgrade/lean/Witness/Malleability.lean` | `a1157f01b539d10cd6cbd21c8b8f68d1f855e274` | 72-78 (`leaf`, `leaf_opens`), 82 (`one_address`), 107 (69-byte length lemma) |
| `notes/000011-bitcoin-upgrade/lean/Spec/Sharing.lean` | `f6b7d04dae2d1e524e780faae2c974d556f83f71` | 73-78 (`Allowed`), 148-170 (`Record.bytes`, `Opens`, `Presents`, `Accepts`) |
| `notes/000011-bitcoin-upgrade/lean/claims.txt` | `d94771479b3a549f8309b8f25d814c734bc896e9` | 17-22 |
| `notes/000011-bitcoin-upgrade/lean/README.md` | `11e7715745dea4e1eb9e0dd84758a868e5b892fd` | 3, 55-84, 94-96 |
| `notes/000011-bitcoin-upgrade/lean/basis.txt` | `bece28330cbdac2c0373511df48535637073ba8c` | 1-31; one Witness theorem `Upgrade.Sharing.Witness.allowed_types` at line 10, no `leaf`/`Fixed 16`/`Witness.Malleability` |
| `notes/000011-bitcoin-upgrade/results/mutants-lean.txt` | `79dc5693d57502a56c6fcc6eedd3dfcc505ed37f` | 1-3770; 7 header lines + 3,761 mutant rows |
| `notes/000011-bitcoin-upgrade/lean/survivors.txt` | `c7e630a7b1fd434b1c46c869830b842b536b29a9` | 1-12 |
| `notes/000011-bitcoin-upgrade/appendices/c-backup.md` | `c0f04c4f04e70b950f9856ed7fa8e0997c78dabb` | 25-27 (leaf script shape), 36 (placeholders open) |
| `notes/000011-bitcoin-upgrade/04-backup.md` | `e8b761dab5902578dbf452fce1a6b45507572c35` | 15 (16-byte salt) |
| `notes/000011-bitcoin-upgrade/scripts/backup/wallet.py` | `01441b9ef72b3604b6f07b1ac6e348270467dc25` | 7 (placeholders), 23-25, 93-94, 126-128 (`expand(..., 16)`) |
| `notes/000011-bitcoin-upgrade/SOUNDNESS.md` | `60871da30204dc67b833796c51d3edaa14077cb8` | 60 (backup-wallet bound argued) |

Blob hashes were checked with `git hash-object` against the pinned files.

### Direct reading of the relevant Lean definitions

`Witness/Malleability.lean`:

- Lines 72-73:
  ```lean
  /-- The backup leaf of Appendix C, `<salt> OP_DROP <key> OP_CHECKSIG`. -/
  def leaf (salt : Fixed 16) (K : Key) : Str := ⟨0x10 :: salt.1 ++ [0x75, 49, 1] ++ K.1 ++ [0xac], by simp [salt.2, K.2]⟩
  ```
- Lines 76-78: `leaf_opens` constructs an `Opens` witness with
  `List.replicate 16 0 ++ [0xac]` and `List.replicate 29 0`, closing by
  `simp`, `decide`, and `unfold Allowed; decide`.
- Line 107: `(leaf salt K).1.length = 69` (1 push/type byte + 16 salt + 3
  opcode/push bytes + 48 key + 1 `OP_CHECKSIG`).
- Line 82: `one_address` is stated over `(leaf salt K).1` for every `salt :
  Fixed 16` and key `K`.

`Spec/Sharing.lean` has `Record.bytes`, `Opens`, `Presents`, `Accepts` for the
sharing rule, and `Allowed` at lines 73-78. None defines a 16-byte salt or the
backup-leaf script. A grep over `Spec/` and `Proof/` for `Fixed 16`,
`0x75, 49, 1`, `replicate 16 0`, `OP_DROP`, `backup leaf` found no occurrence.
Only `Witness` modules import `Witness` modules; nothing in `Spec/`, `Proof/`,
`Challenge.lean`, or `Solution.lean` imports a `Witness` module.

### Mutation record

`results/mutants-lean.txt` has 3,761 mutant rows over 219 definitions in six
namespaces (`Upgrade.Shrincs`, `Upgrade.ManyKeys`, `Upgrade.Sharing`,
`Upgrade.Cover`, `Upgrade.Challenge`, `Upgrade.Dspr`). Counts from
`verify_finding.py`:

- rows whose owner/definition is in/mentions a `Witness` module: 0;
- rows whose catcher names a `Witness` theorem: 556 (used only as catchers);
- rows that mutate `leaf_opens`: 0;
- rows whose changed text mentions `salt`: 0;
- rows whose changed text mentions `Fixed 16`: 0;
- rows whose changed text mentions `0x75`: 0;
- rows whose changed text mentions `0xac`: 0;
- rows whose changed text mentions `replicate 16`: 0;
- `survivors.txt` has 12 lines (the 12 explained rows); none concerns `leaf`
  or its salt.

The 556 catcher rows show Witness theorems are used to catch mutations of Spec
definitions; they do not make Witness definitions mutation targets.

### Complete Witness declaration audit

A line scan of all 14 files in `lean/Witness/` found 97 declarations matching
`def`, `abbrev`, `inductive`, `structure`, `instance` (including `private`
and `@[reducible]`/`noncomputable` variants; 3 are private in `SmallKeys.lean`).
Per file: Bytes 2, Chain 4, Cost 1, Cover 2, Dspr 16, Malleability 9, ManyKeys
5, Penalty 7, Reading 3, Rival 4, Sharing 14, Shrincs 4, SmallKeys 24, Vectors
2.

Candidates considered and disposition:

- `Malleability.leaf` (`Fixed 16` + script layout): **the finding**. It states
  the Appendix C leaf requirement only inside a Witness definition.
- `Malleability.curve/site/issued/record'/three/requests/Apart`: toy curves,
  sites, records, and proof-specific data for the malleability witness; no
  prose requirement specific to them.
- `Sharing.fill/coin/pay/tx/desc/All/ref/alice/thief/world/once/passes/message`
  and `Reading.describe/lookup`: witness harness values/model helpers. `ref`
  `[0x21, 0, 0, k, 0]` matches Appendix F lines 12-13 (five-byte reference:
  type, input index, element index) and `Spec/Sharing.Presents` constrains its
  length; not a requirement stated only in Witness. `tx`/`desc` control block
  `0xc2` is sample data for BIP 342-style leaves, not a prose requirement local
  to Witness. `All` (0x01/0x11/0x21) duplicates a subset of `Allowed`; not a
  new requirement.
- `Bytes.packed/echo`, `Chain.chain/story`, `Cost.size`, `Cover.story/locks`,
  `Dspr.*`, `ManyKeys.*`, `Penalty.*`, `Rival.*`, `Shrincs.pruned/Tw.bytes`,
  `Shrincs.traceDigest`, `SmallKeys.*`, `Vectors.chain/pair`: abstract models,
  proof devices, or test vectors. `traceDigest` and `Vectors.*` are concrete
  sample values from the Python models; changing them changes the sample, not
  a prose requirement that only Lean states. `SmallKeys` private helpers
  `good/turn/Lucky` are proof constructs.
- `wallet.py` `SHRINCS_KEY = b"\x02"` vs `leaf`'s key-type byte `1`: a
  placeholder difference, explicitly left open by `wallet.py` line 7 and
  `appendices/c-backup.md` line 36. Not a finding; noted for reuse.

## Reproducibility

`verify_finding.py` in this folder runs the counts above. Output at the time of
writing:

```
Witness declarations: 97 across 14 files
mutant rows: 3761
rows whose owner mentions Witness: 0
rows whose catcher mentions Witness: 556
rows whose catcher is leaf_opens: 0
rows containing 'salt' in col1+col2: 0
rows containing 'Fixed 16' in col1+col2: 0
rows containing '0x75' in col1+col2: 0
rows containing '0xac' in col1+col2: 0
rows containing 'replicate 16' in col1+col2: 0
survivors lines: 12
basis.txt mentions leaf: False, Fixed 16: False, Witness.Malleability: False
Spec/Proof occurrences of leaf literals: []
```

No Lean build or mutation rerun was performed: the pinned note has no
`.lake/build/lib/lean`, and the stored run plus the claims/mutation contract is
the evidence. The source hashes above were computed with `git hash-object`.

```python
#!/usr/bin/env python3
"""Audit Witness-local definitions against the stored Lean mutation run."""
from pathlib import Path
import re

ROOT = Path('pins/anthropics--crypto-notes-a9d52cd52f439085d5bcb306a8c318cd258878e9')
NOTE = ROOT / 'notes/000011-bitcoin-upgrade'
LEAN = NOTE / 'lean'

pat = re.compile(r'^(?:@\[[^\]]*\]\s*)?(?:(?:private|protected|noncomputable)\s+)*(?:def|abbrev|inductive|structure|instance)\b')
decls = []
for f in sorted((LEAN / 'Witness').glob('*.lean')):
    for i, line in enumerate(f.read_text().splitlines(), 1):
        if pat.match(line.strip()):
            decls.append((f.name, i, line.strip().split()[0:4]))
print(f'Witness declarations: {len(decls)} across {len({f for f,_,_ in decls})} files')

rows = []
for line in (NOTE / 'results/mutants-lean.txt').read_text().splitlines():
    parts = line.split('\t')
    if len(parts) >= 4:
        rows.append(parts)
owners = [p[0] for p in rows]
print(f'mutant rows: {len(rows)}')
print(f'rows whose owner mentions Witness: {sum("Witness" in o for o in owners)}')
print(f'rows whose catcher mentions Witness: {sum("Witness" in p[3] for p in rows)}')
print(f'rows whose catcher is leaf_opens: {sum("leaf_opens" in p[3] for p in rows)}')
for term in ('salt', 'Fixed 16', '0x75', '0xac', 'replicate 16'):
    print(f'rows containing {term!r} in col1+col2: {sum(term in (p[0]+" "+p[1]) for p in rows)}')
print(f'survivors lines: {len((LEAN / "survivors.txt").read_text().splitlines())}')

basis = (LEAN / 'basis.txt').read_text()
print(f'basis.txt mentions leaf: {"leaf" in basis}, Fixed 16: {"Fixed 16" in basis}, Witness.Malleability: {"Witness.Malleability" in basis}')

specproof = []
for f in list((LEAN/'Spec').rglob('*.lean')) + list((LEAN/'Proof').rglob('*.lean')):
    text = f.read_text()
    for term in ('Fixed 16', '0x75, 49, 1', 'replicate 16 0'):
        if term in text:
            specproof.append((str(f.relative_to(LEAN)), term))
print(f'Spec/Proof occurrences of leaf literals: {specproof}')
```

## Reusable notes / corrections to prior records

- `GRV-171170` cites the backup-wallet bound at `SOUNDNESS.md` line 61; at
  this pin it is line 60 (line 61 is the next row, "Which check finds which
  fault in a backup"). This is a citation slip in that record, not a finding.
- `GRV-171170`'s summary says no definition of a Witness module namespace is
  mutated; our independent count agrees (0 of 3,761). Its point that a type
  change alone fails on stale proof terms is compatible with this finding:
  changing the body and adjusting `leaf_opens`/`one_address` proofs passes the
  kernel, and no stored mutant covers the definition.
- `wallet.py` uses `SHRINCS_KEY = b"\x02"` while `Witness/Malleability.lean`
  `leaf` hard-codes key-type byte `1`. Both are placeholders under
  `wallet.py` line 7 and `appendices/c-backup.md` line 36; do not file this as
  a defect without a pinned encoding decision.
- `lean/basis.txt` line 10 does mention one Witness theorem,
  `Upgrade.Sharing.Witness.allowed_types` (fixed list length), contrary to a
  quick generalization that basis.txt never mentions Witness. It does not
  mention `leaf`, `Fixed 16`, or `Upgrade.Sharing.Witness` from
  `Malleability.lean`.
- `Witness/Sharing.lean`'s `All` at line 18 repeats three kinds already in
  `Spec/Sharing.Allowed` (0x01, 0x11, 0x21); harmless duplicate model set, not
  a requirement only Witness states.
- The 16-byte salt width and the `OP_DROP`/`OP_CHECKSIG` opcodes are also in
  `wallet.py` (lines 93-94, 126-128) and the prose, so they are not literally
  claims only Witness mentions. The finding is narrower: within the Lean
  development, the requirement is stated only by the Witness-local `leaf`
  definition, not in `Spec` or `Proof`.


The agent wrote verify_finding.py (2191 characters) as well. That is too long to carry here, so what it establishes is stated above instead.
