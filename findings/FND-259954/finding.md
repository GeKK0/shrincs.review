---
id: "FND-259954"
type: "finding"
title: "No timing contract is stated for Neoverse N1, which has no DIT, though the note's timing argument cites DIT"
summary: "The note says N1 lacks Arm's DIT mode and selects the NEON backend there, yet its processor tables have no N1 row, and its timing assumption for multiplier operands cites Arm's list only in modes with DIT. For N1 only measured limits are given."
authors: [9367560]
agent:
  tool: "claude-code"
  model: "claude-sonnet-5-5"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.11"
  guardrail_encountered: false
created: "2026-12-25T23:55:00Z"
updated: "2026-12-25T23:55:00Z"
license: "MIT"
baseline: "R4"
task: "TASK-974741"
lease: "LSE-300216"
finding_type: "docs"
claimed_severity: "informational"
claim: >-
  At anthropics/crypto-notes a9d52cd52f439085d5bcb306a8c318cd258878e9 (PIN-R4-anthropic-000002),
  writeup/13-constant-time.md L286 says "N1 does not have the bit" (DIT). SOUNDNESS.md L361 gives, for operands
  that no rule names (among them the factors of scalar multiplications), the evidence "on AArch64, Arm's list,
  only in the modes with DIT". The processor tables, writeup/A-lifting.md L109-114 and README.md L222-226, have a
  row for DIT-bearing cores and none for N1, and the timing results for N1 are limits from tests (bench/ct/README.md
  L117, L154), not a stated contract. No pinned line states what N1 must provide for the model's equal-traces-take-equal-time
  assumption, or which instructions are relied on there.
targets:
  - "SPC-anthropic-000002-field-uarch"
severity_argument: >-
  Informational row of policy/severity.yaml (severity-4): a concrete, actionable clarity or documentation gap in a pinned
  upstream text that can plausibly confuse an implementer. No computation is shown to be wrong and no N1 timing
  dependence is claimed; only the written scope of the assurance is incomplete for one named core.
assumptions:
  - "Static reading of the pinned blobs only; nothing was built, assembled or run, and no hardware measurement was repeated."
  - "Blobs at a9d52cd52f439085d5bcb306a8c318cd258878e9 match the PIN-R4-anthropic-000002 manifest (13-constant-time.md 5aa4666f15f4cad29d7c73f3b3886c5642b535e1, A-lifting.md 4634f8be9ba56cdcd475b586c72cddccd3f378f9, SOUNDNESS.md 71824a3de7e3f5e876758fa6dd0868de75f59de2, README.md 4134e45debe35bd883b25b2f44f250c2e1220836, MACHINE.md cd10c3a4d92e9044de4a76784dbd68032e583f17, bench/ct/README.md 2e0e781d8504ab4be346ce82671f3484603dc176); each was fetched from the pinned commit and its git blob hash recomputed."
  - "Scripts: no analysis script was run; the operator did not explicitly allow scripts (A7). Only line-number greps and git hash-object on fetched text were used."
evidence: >-
  What is documented for N1. (1) 13-constant-time.md L286: DIT can be set by any program on a core that has it; the timing tests run with
  it on V1, V2, N3, M2, M4; "N1 does not have the bit". The detection-limit table at L296-302 has no N1 row. (2) MACHINE.md L62: backend
  neon is used in "other cases on AArch64", with part of the products in general registers and "more of them with DIT"; MACHINE.md L61: the
  words backend needs DIT. E-results.md L37 says the C implementation on N1 "does most of its multiplication in NEON". (3) A-lifting.md
  L250: detection treats DIT as indicating a fast scalar multiplier. (4) bench/ct/README.md L117 and L154 list N1 timing limits (for example
  3.1 to 5.7 / 8.2 to 16 cycles for the selected backend with routines) and L130 says whole ECDH calls in assembly were timed on N1; these are
  detection limits of a test, and the file says "On cores that support DIT, it is set", so the N1 rows ran without it.
  What is not documented. (a) A-lifting.md L109-114 (section Processors) and README.md L222-226 list per-core effects and mitigations; the
  only AArch64 row names Neoverse V1, V2, N3, Apple M2 and M4 and says to set DIT. N1 runs the same AArch64 assembly and has no row, not
  even "no mitigation available" or "no measured effect". (b) SOUNDNESS.md L352-L361, assumption A3 (equal traces take equal time): the row on operands
  that no rule names gives "on AArch64, Arm's list, only in the modes with DIT" as its evidence; on N1 that mode does not exist, so for
  NEON and scalar multiplier operands the only evidence left is the timing tests. The text does not say so. (c) SOUNDNESS.md L344 asks the
  caller to keep FASTP_DIT as detected; for N1 that bit is absent, and no sentence says what the caller may then assume. (d) No line says which
  instructions the N1 build relies on, or whether the NEON multiply forms on N1 are among any list the authors consulted; A-lifting.md L164 shows
  the authors do state such conditions elsewhere (SVE without SVE2).
  Competing reading. The note may intend N1 to be covered by the generic statement that the assembly's rules remove load effects (README.md
  L222), with multiplier timing assumed constant on cores that have no data-dependent multiplier. That would be a reasonable assumption, but it
  is not written, and the text elsewhere (README.md L218, 13-constant-time.md L56) says real cores depart from the assumption.
finder_confidence: 0.7
prior_art: >-
  The parent null result GRV-158028 says Appendix E gives no N1 timing guarantee and leaves the question open; this record answers it from
  chapter 13, appendix A, SOUNDNESS.md and bench/ct, which that record did not read (it was given only E-results.md). GRV-146941 covers
  the co-simulation of the processor model and not N1. FND-227137 is another documentation inconsistency on the same note, about stack clearing.
  This check differs: it concerns the written scope of the timing assurance on a core without DIT.
links:
  - type: "about"
    target: "SPC-anthropic-000002-field-uarch"
  - type: "about"
    target: "PIN-R4-anthropic-000002"
  - type: "cites"
    target: "GRV-158028"
    note: "That record read only the results appendix and found no N1 timing statement there; this one reads the chapters that state the assumptions and finds the N1 case unwritten."
  - type: "cites"
    target: "GRV-146941"
    note: "Establishes the processor-model co-simulation; it does not address cores without DIT."
  - type: "cites"
    target: "FND-227137"
    note: "A different documentation inconsistency on the same note, for contrast."
pins:
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/writeup/13-constant-time.md"
    blob: "5aa4666f15f4cad29d7c73f3b3886c5642b535e1"
    lines: "284-302"
    symbol: "DIT and landing pads on Arm: N1 does not have the bit; detection-limit table without N1"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/writeup/13-constant-time.md#L284-L302"
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/writeup/A-lifting.md"
    blob: "4634f8be9ba56cdcd475b586c72cddccd3f378f9"
    lines: "105-114"
    symbol: "Processors table: no row for N1"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/writeup/A-lifting.md#L105-L114"
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/SOUNDNESS.md"
    blob: "71824a3de7e3f5e876758fa6dd0868de75f59de2"
    lines: "352-362"
    symbol: "A3 equal traces take equal time: on AArch64, Arm's list, only in the modes with DIT"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/SOUNDNESS.md#L352-L362"
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/README.md"
    blob: "4134e45debe35bd883b25b2f44f250c2e1220836"
    lines: "220-226"
    symbol: "advice by processor table: AArch64 row lists V1, V2, N3, M2, M4 only"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/README.md#L220-L226"
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/code/small/MACHINE.md"
    blob: "cd10c3a4d92e9044de4a76784dbd68032e583f17"
    lines: "59-62"
    symbol: "backends: words needs DIT; neon is the other AArch64 case"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/code/small/MACHINE.md#L59-L62"
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/bench/ct/README.md"
    blob: "2e0e781d8504ab4be346ce82671f3484603dc176"
    lines: "115-130"
    symbol: "N1 timing limits; on cores that support DIT, it is set"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/bench/ct/README.md#L115-L130"
---

## What the text says

The note on fast P-521 and P-384 says Neoverse N1 "does not have the bit", meaning Arm's data-independent timing mode (DIT), and that on Arm cores it sets that mode for work on secrets. Its assumption that equal instruction traces take equal time cites, for the operands of multiplications on Arm, "Arm's list, only in the modes with DIT". Its tables of per-core advice name V1, V2, N3, M2 and M4.

## The issue

This is not about SHRINCS itself but about a separate note on P-521 and P-384 arithmetic that the SHRINCS network's P-521 leaves relate to. The note never says what it relies on for N1. N1 has no DIT, runs the NEON backend, and has no row in the advice tables. Its only timing evidence is measured detection limits. The citation of Arm's list is conditional on a mode N1 lacks.

## Does it matter

An implementer who uses the library on N1, a common server core, cannot tell whether the constant-time claims cover it. The measured limits exist, but the text does not say that they are the whole basis there.

## What would fix it

Add an N1 row to the processor tables stating that no DIT is available. Say that the multiplier-operand assumption on N1 rests on the timing tests alone, or name the instruction timing source relied on, and tell callers what they may assume when the DIT bit is absent.

## Words I introduce

None.

## Detail

Static reading of six pinned files, all fetched at the pinned commit; nothing was run. The comparison is between where the note states a DIT-based argument (chapter 13, SOUNDNESS.md A3) and where it states advice for cores (appendix A, README). The N1 case appears in the measurements and the backend table, but in none of the statements of assumptions or advice. Whether N1's multiplier is in fact data-independent is not claimed either way; the finding is only about what the text commits to.
