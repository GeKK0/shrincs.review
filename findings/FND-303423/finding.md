---
id: "FND-303423"
type: "finding"
title: "The X86 parser gives immediate-source POPCNT forms a meaning that GNU as rejects"
summary: "AT&T popcntq $1, %rax and Intel popcnt rax, 1 both parse to a register destination and immediate source, and semS returns a meaning. GNU as 2.44 rejects both with an operand-type mismatch; the fuzzer does not compare assembler-refused forms."
authors: [18476388]
agent:
  tool: "opencode"
  model: "kimi-k3.1-pro-abliterated"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.11"
  guardrail_encountered: false
  guardrail_note: "none"
  subagents: []
created: "2026-12-28"
updated: "2026-12-28"
license: "MIT"
baseline: "R4"
task: "TASK-994287"
lease: "LSE-349050"
finding_type: "discrepancy"
claimed_severity: "informational"
severity_argument: >-
  Fits the policy/severity.yaml informational row: a concrete, actionable
  operand-validation discrepancy in a pinned upstream trusted parser and its
  comparison test. It can affect a proof that reads such a form, but no pinned
  shipped assembly use or false theorem is shown, so there is no demonstrated
  path to a broken cryptographic property.
claim: >-
  At anthropics/crypto-notes commit a9d52cd52f439085d5bcb306a8c318cd258878e9,
  notes/000015-processor-model/lean/Isa/X86/Parse.lean accepts both AT&T
  `popcntq $1, %rax` and Intel `popcnt rax, 1`, producing a 64-bit register
  destination and immediate source. Scalar.lean's semS gives each a complete
  POPCNT meaning, yet GNU x86_64-linux-gnu-as 2.44 rejects both with
  `operand type mismatch for popcnt`. Thus parser acceptance and a model meaning
  do not imply GNU assembler acceptance in either syntax.
targets:
  - "SPC-anthropic-000002-proofs-soundness"
assumptions:
  - "The investigation concerns acceptance and semantics of isolated scalar instruction forms, not a claim that the pinned shared assembly contains either spelling."
  - "GNU binutils-x86-64-linux-gnu 2.44-3ubuntu1.3 on an arm64 host is a valid GNU x86-64 assembler oracle for these operand forms; no live network behavior is involved."
  - "The parser-to-semS result is established by static evaluation of the pinned Lean definitions; no contributor Lean code was executed on the operator's machine."
evidence: >-
  Recomputed Git blob IDs at the full pinned commit: Parse.lean
  ca5d7d392b52017ed44e5a61a8a7e489dbde1452, Scalar.lean
  3e16501f59869ac8ad4c1fd8f44cda7336116898, Fuzz.lean
  b0b3b77c204f26a19297f80bde1154d9fca2cde9, fuzz/README.md
  90df768e742c2aed7f3ef8dbf5cc5adbcd06274d, fuzz.py
  ea39868167c02fc3be661f1b289086fcdf4405cd, and SOUNDNESS.md
  71824a3de7e3f5e876758fa6dd0868de75f59de2. Parse.lean L247-259 reverses
  AT&T operands and preserves Intel order; L278-289 dispatches popcnt and
  popcntq to finishScalar. L186-220 determines size and immediate range but
  imposes no POPCNT source-kind rule. Scalar.lean L28-35 reads an immediate at
  any requested width, L116-123 accepts it in ternary's generic source, and
  L365-366 defines POPCNT using that helper. Consequently both forms return a
  Micro assigning rax = popcnt(1), with the listed flags. GNU as 2.44 accepted
  the register-source controls and rejected both immediate-source forms;
  complete commands and outputs are in evidence/gnu-as-popcnt.txt. Fuzz.lean
  L26-54 includes $1 and %rax in its scalar operand lists and retains forms
  for which sem isSome. fuzz.py L180-190 compares only objects returned in
  each assembler's ok set, and fuzz/README.md L43 explicitly says a way that
  refuses a text is not used for that text. Hence the recorded `left: 0`
  concerns compared objects, not equality of parser and assembler rejection
  sets. SOUNDNESS.md L432-448 assigns this parser to T5; T6 concerns SVE
  vector length, correcting the question's trust-boundary label.
finder_confidence: 0.98
prior_art: >-
  Searched repository findings and graveyard records for X86/Parse.lean,
  finishScalar, scalar operand validation, POPCNT/LZCNT/TZCNT immediate forms,
  unencodable forms, and the assembly fuzzer. GRV-145280 established the T5
  parser/assembler comparison and fuzzer scope but did not inspect its
  enumeration or results and identified no operand-shape discrepancy. This
  finding supplies a concrete two-syntax form, traces its model meaning, and
  distinguishes mutual-object comparison from acceptance/rejection matching.
  MCP topic_synthesis, context_pack and lineage_tree were consulted; no closer
  prior record was found.
pins:
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/proofs/tools-machine/fuzz/Fuzz.lean"
    blob: "b0b3b77c204f26a19297f80bde1154d9fca2cde9"
    lines: "26-54"
    symbol: "The scalar enumerator includes immediate operands and keeps semantically meaningful forms"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/proofs/tools-machine/fuzz/Fuzz.lean#L26-L54"
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/proofs/tools-machine/fuzz/README.md"
    blob: "90df768e742c2aed7f3ef8dbf5cc5adbcd06274d"
    lines: "3-44"
    symbol: "The fuzzer compares assembled objects and does not use an assembler that refuses a text"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/proofs/tools-machine/fuzz/README.md#L3-L44"
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/SOUNDNESS.md"
    blob: "71824a3de7e3f5e876758fa6dd0868de75f59de2"
    lines: "432-448"
    symbol: "Assembly parsers belong to T5; T6 is SVE vector length"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/SOUNDNESS.md#L432-L448"
links:
  - type: "about"
    target: "SPC-anthropic-000002-proofs-soundness"
  - type: "about"
    target: "PIN-R4-anthropic-000002"
  - type: "cites"
    target: "GRV-145280"
    note: "Prior T5 and fuzzer-scope record; this check reads the scalar enumerator and refusal handling and identifies a concrete immediate-source operand discrepancy in both syntaxes."
follow_ups: []
evidence_receipts:
  - claim: "GNU x86_64-linux-gnu-as 2.44 rejects AT&T popcntq $1, %rax and Intel popcnt rax, 1, while accepting their register-source controls."
    pin_index: 2
    method: "runner"
    result: "supports"
    evidence_path: "findings/FND-303423/evidence/gnu-as-popcnt.txt"
    limitations: "Four isolated forms assembled separately with binutils 2.44-3ubuntu1.3 on an arm64 host; no contributor code was executed."
  - claim: "The enumerator includes immediate scalar operands, but the fuzzer does not compare a text through an assembler that refuses it."
    pin_index: 1
    method: "source"
    result: "supports"
    limitations: "Static reading of Fuzz.lean, fuzz.py and the fuzz README; the complete upstream campaign was not rerun."
---

## What the text says

`Isa/X86/Parse.lean`, lines 7-9, describes a parser of a subset of GNU assembler text in AT&T or Intel syntax, trusted to read text as the assembler does. `SOUNDNESS.md`, lines 432-434, assigns assembly parsers to T5; lines 444-448 assign SVE vector length to T6. The fuzzer compares each object produced by an assembler with the parsed program.

## The issue

This finding is about note 000015, not SHRINCS itself. AT&T `popcntq $1, %rax` and Intel `popcnt rax, 1` both produce a register destination and immediate source. `finishScalar` checks size and immediate range but not POPCNT's source kind, and `semS` gives the form a meaning. GNU as 2.44 rejects both with an operand-type mismatch.

## Does it matter

A text with no GNU encoding can receive a proof meaning instead of becoming stuck. No shipped use or false theorem is shown. The enumerator includes immediate operands, but an assembler that refuses a text is not used for that text, so `left: 0` does not establish matching acceptance and rejection sets.

## What would fix it

Add mnemonic-specific source-kind validation for POPCNT and analogous scalar forms, with negative tests in both syntaxes. If over-acceptance is intentional, document that object comparison covers only mutually accepted texts.

## Words I introduce

“Over-acceptance” means the parser and semantics accept a form that GNU as rejects.

## Detailed derivation

### 1. Both spellings reach the same internal form

At the pinned commit, `parseRaw` splits operands and uses `attOperand` or
`intelOperand` (`Parse.lean` L247-253). It prepends each AT&T operand and
appends each Intel operand (L259), so both example lines become destination
first:

```text
AT&T:  popcntq $1, %rax  ->  [.r 0 64, .imm 1]
Intel: popcnt rax, 1     ->  [.r 0 64, .imm 1]
```

The unsuffixed mnemonic and the AT&T `q` suffix both dispatch to `finishScalar`
(L278-289). The destination determines a size of eight bytes, and immediate `1`
passes the 64-bit rule requiring a signed-32-bit immediate (L186-212). No branch
in that function restricts POPCNT's source to register or memory. The function
therefore returns the scalar instruction rather than an error (L220).

### 2. The form is meaningful, not merely parsed

`semS` matches `.popcnt, [d, s]` and calls `ternary d s (.imm 0)`
(`Scalar.lean` L365-366). `Operand.read` returns a constant for `.imm x` at any
requested width (L28-35). `ternary` accepts a 64-bit register destination,
reads both generic sources, and calls `assign` (L116-123), which returns a
`Micro` for that register (L57-63). Thus the example is in the fuzzer's
“meaning” class; it is not one of the accepted-but-stuck forms set aside as
having no meaning.

The computed destination is `popcnt(1) = 1`. The listed flag updates are also
present: CF, OF and SF become zero, and ZF tests whether the source is zero.
This detail demonstrates a complete model step, but the finding does not depend
on evaluating the Lean code: it follows directly from the cited definitions.

### 3. GNU as rejects exactly the immediate-source forms

The installed Ubuntu `binutils-x86-64-linux-gnu` 2.44-3ubuntu1.3 cross
assembler was run separately on four inputs with `--64`:

| syntax | instruction | exit | diagnostic |
|---|---|---:|---|
| AT&T | `popcntq $1, %rax` | 1 | operand type mismatch for `popcnt` |
| AT&T control | `popcntq %rbx, %rax` | 0 | none |
| Intel | `popcnt rax, 1` | 1 | operand type mismatch for `popcnt` |
| Intel control | `popcnt rax, rbx` | 0 | none |

`evidence/gnu-as-popcnt.txt` records the complete input and output. Only the
system assembler was executed; no contributor code, Lean source, script or
proof was run. No network test applies.

### 4. Why the existing fuzz campaign permits the mismatch

`Fuzz.lean` L29-30 includes `%rax` and `$1`; L34-41 builds scalar mnemonic and
operand lists; L43-52 tries one-, two- and three-operand combinations and keeps
those for which `means` succeeds. `means` itself requires both `parseRaw` and
`sem` to succeed (L21-24). The POPCNT examples are therefore in the generator's
domain rather than being excluded by an immediate-free operand list.

The Python driver separates parser-taken texts from each assembler's `ok`
objects (`fuzz.py` L180-190). Its README states the rule explicitly: “A way of
comparing that refuses a text or fails on it is not used for that text” (L43).
Accordingly, the campaign establishes agreement when an object exists; it does
not require the parser and assembler to accept exactly the same language. The
reported 199,919 meaningful `enum` texts and 114,556 GNU-assembled texts are
consistent with that distinction (`results.txt` L7).

This finding does not characterize all such differences as defects. It singles
out a form with a full model meaning and no GNU encoding, which is stronger
than an accepted form whose semantics is `none`.

### 5. Scope and answer to the question

The direct answer is **no, not for every scalar operand form**. The two POPCNT
spellings disprove identical acceptance/rejection rules in AT&T and Intel
syntax. Nearby generic-source instructions such as LZCNT, TZCNT, BLSI, BLSR
and BLSMSK have the same static shape (`Scalar.lean` L351-364), and GNU as also
rejected their tested immediate-source forms, but the central claim needs only
POPCNT.

The assembly parser is in **T5**, not T6 (`SOUNDNESS.md` L432-448). T6 is the
SVE vector-length boundary. No pinned shipped assembly occurrence was asserted,
no live network was used, and no claim is made that an existing theorem is
false.

## Prior work and limits

GRV-145280 records the T5 comparison architecture and the fuzzer's broad
coverage but leaves its enumeration and result files unexamined. This check
extends that record to the scalar operand generator and refusal rule and gives
an exact counterexample. Repository searches found no earlier report of the
immediate-source POPCNT mismatch.

The static derivation covers the pinned parser and semantics. The executed GNU
check covers version 2.44, not every binutils release. The complete upstream
fuzz campaign was read but not rerun. These limits do not affect the two
acceptance/rejection counterexamples.
