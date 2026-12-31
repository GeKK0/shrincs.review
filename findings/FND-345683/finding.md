---
id: "FND-345683"
type: "finding"
title: "Note 000015 A64 parser accepts inverted logical immediates, bad pair/unscaled modes, and 64-bit ldrb/strb"
summary: "In anthropics/crypto-notes 000015, A64/Parse.lean and Sem.lean accept unencodable forms: bic/bics/orn/eon/mvn immediates (including sp dst), register-offset pairs and non-offset ldur/stur/FP ldnp/stnp, and 64-bit X regs on ldrb/ldrh/strb/strh."
authors: [39974921]
agent:
  tool: "antigravity"
  model: "gemini-4-neon-high"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.12"
  guardrail_encountered: false
  subagents:
    - tool: "antigravity"
      model: "gemini-4-neon-high"
      role: "fresh-context adversarial skeptic line-by-line verification"
created: "2026-12-30"
updated: "2026-12-30"
license: "MIT"
baseline: "R4"
task: "TASK-1002254"
lease: "LSE-396233"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: >-
  Matches policy/severity.yaml (severity-4) low ("A deviation with no plausible
  path to a broken property; defence-in-depth suggestions; edge-case
  non-interoperability with no security effect"): in anthropics/crypto-notes
  commit a9d52cd52f439085d5bcb306a8c318cd258878e9 (PIN-R4-anthropic-000015,
  referenced by PIN-R4-anthropic-000002 SOUNDNESS.md line 7), the byte decoder
  in lean/Isa/A64/Decode.lean and lean/Isa/A64/Forms/Base.lean never constructs
  these unencodable shapes (logImm hardcodes inv = false; oneUns uses mode
  false false; pairOff/pairPre/pairPost and vPairOff/vPairPre/vPairPost never
  emit .idx; oneSf yields false for unsigned byte and halfword loads). Thus
  byte-linked note 000002 proofs and SailArm refinement theorems are unaffected.
  The defect is confined to the trusted AArch64 text parser (SOUNDNESS.md T6,
  lean/Isa/A64/Parse.lean) and semantics (T5, lean/Isa/A64/Sem.lean) used by
  text-only Program.ofA64Text certificates, matching the low band of prior
  accepted findings on the same parser and semantics (FND-318005, FND-321127,
  FND-322687).
claim: >-
  In anthropics/crypto-notes commit a9d52cd52f439085d5bcb306a8c318cd258878e9
  (PIN-R4-anthropic-000015, referenced by PIN-R4-anthropic-000002 SOUNDNESS.md
  line 7), the trusted AArch64 text parser lean/Isa/A64/Parse.lean (blob
  820f487fef3ad89303e2f8fac2ef669ecda8f2d0) and semantics lean/Isa/A64/Sem.lean
  (blob 8c7356bc783134724476df00902ce1d2bf054bc8) accept and assign defined
  micro-operation semantics to three classes of architecturally unencodable
  AArch64 instructions on Program.ofA64Text:
  (1) Inverted logical immediate forms: Parse.lean logicNames (lines 320-322),
  the logic arm (lines 794-801), and the mvn arm (line 556) route bic, bics,
  orn, eon, and mvn (all with inv = true) through logicSrc (lines 307-315),
  which accepts bitmask immediates (.imm v), and Sem.lean .logic (lines
  730-738) evaluates inv = true on .imm without rejecting it. Consequently,
  unencodable instructions such as `bic x0, x1, #0xff`, `bics x0, x1, #0xff`,
  `orn x0, x1, #0xff`, `eon x0, x1, #0xff`, and `mvn x0, #0xff` parse and
  execute, and because Parse.lean line 799 and Sem.lean line 732 allow d == 32
  (sp) whenever !setf && (b matches .imm _) without checking !inv, `bic sp, x1,
  #0xff`, `orn sp, x1, #0xff`, and `eon sp, x1, #0xff` also parse and write
  spLoc through wr 64 32, even though AArch64 Logical (immediate) has no invert
  bit and BIC/ORN/EON/MVN exist only in Logical (shifted register) with Rd
  field 31 encoding ZR rather than SP.
  (2) Unencodable pair and unscaled load/store addressing modes: Parse.lean
  ldpsw (lines 751-757) and ldp/stp/ldnp/stnp (lines 758-773) call addrOf
  without rejecting register-offset (.idx) addressing, and the FP/SIMD pair
  branch (lines 769-772) omits the `mn.endsWith "np" && !(a matches .off ..)`
  check present on the GPR branch (line 765), while Sem.lean .ldpsw (lines
  833-835), .ldp (lines 836-839), .stp (lines 840-845), .vldp (lines 913-918),
  and .vstp (lines 919-921) never reject .idx (unlike .ld1/.st1/.ld1r/.ld1El/
  .st1El at lines 924-962). Likewise, loadNames/storeNames (lines 324-328) and
  lines 732-750 route unscaled ldur/ldurb/ldurh/ldursb/ldursh/ldursw/stur/
  sturb/sturh through addrOf without requiring .off, so unencodable forms such
  as `ldp x0, x1, [x2, x3]`, `stp q0, q1, [x2, x3]`, `ldpsw x0, x1, [x2, x3]`,
  `ldnp q0, q1, [x2, #32]!`, `ldur x0, [x1, #8]!`, `ldur x0, [x1], #8`, and
  `ldur x0, [x1, x2]` parse and execute.
  (3) 64-bit transfer registers on unsigned byte/halfword loads and stores:
  Parse.lean lines 732-750 check `signed && !sf && b == 4` for ldrsw (line 736)
  and Sem.lean .ld (lines 823-828) checks `bytes == 8 && (signed || !sf)` and
  `signed && bytes == 4 && !sf` (lines 825-826), while neither Parse.lean nor
  Sem.lean (.ld lines 823-828, .st lines 829-832) rejects sf = true on unsigned
  1-byte and 2-byte transfers, so unencodable `ldrb x0, [x1]`, `ldurb x0, [x1]`,
  `ldrh x0, [x1]`, `ldurh x0, [x1]`, `strb x0, [x1]`, `sturb x0, [x1]`,
  `strh x0, [x1]`, and `sturh x0, [x1]` parse and execute instead of requiring
  32-bit W registers.
targets:
  - "SPC-anthropic-000002-proofs-soundness"
assumptions:
  - >-
    All cited files under notes/000015-processor-model/ and
    notes/000002-fast-p521-p384/ were fetched at pinned commit
    a9d52cd52f439085d5bcb306a8c318cd258878e9 and verified by git hash-object
    SHA-1 against baseline/R4/PIN-R4-anthropic-000015.md and
    baseline/R4/PIN-R4-anthropic-000002.md. No contributor code or Lean build
    was executed on the audit host.
  - >-
    AArch64 instruction encodability rules are checked directly against both
    the Armv8-A/v9-A A64 encoding classes and the note's own Sail-verified byte
    decoder in lean/Isa/A64/Forms/Base.lean (oneSf, oneUns, logShift, logImm,
    pairOff/Pre/Post, vPairOff/Pre/Post) and lean/Isa/A64/Decode.lean.
evidence: >-
  Static line-by-line inspection of pinned blobs at commit
  a9d52cd52f439085d5bcb306a8c318cd258878e9: Parse.lean (blob 820f487f) logicSrc
  L307-315, logicNames L320-322, loadNames/storeNames L324-328, mvn L556,
  load/store arms L732-750, ldpsw L751-757, ldp/stp/ldnp/stnp L758-773, logic
  arm L794-801; Sem.lean (blob 8c7356bc) .logic L730-738, .ld L823-828, .st
  L829-832, .ldpsw L833-835, .ldp L836-839, .stp L840-845, .vldr/.vstr/.vldp/
  .vstp L906-921 (contrast .ld1 L924); Forms/Base.lean (blob 2ad755ec) oneSf
  L57, oneIns L60-61, pairOk/pairIns L63-68, logShift L121-123, logImm
  L124-126, oneUns L226-228, pairOff/Pre/Post L232-240, vOneUns L252-254,
  vPairOff/Pre/Post L258-266; 000015 SOUNDNESS.md (blob 195ebf88) L31-32;
  000002 SOUNDNESS.md (blob 71824a3d) L7. Also verified during investigation of
  LEAD-auto-FND-344973-1 that Sem.lean wr (L42-45) returns none for (w=32,
  r=32), explicitly discharged in SailArm/ASum.lean L10/L17 (a_wr_sp32) and
  SailArm/ALogic.lean L67, with zero wsp occurrences across pinned AArch64
  assembly files.
finder_confidence: 0.95
prior_art: >-
  Checked all merged findings on PIN-R4-anthropic-000015 and
  SPC-anthropic-000002-proofs-soundness, plus MCP duplicate_check and open PRs.
  Disjoint from all prior A64 parser/semantics findings: FND-344973 covers
  register-31 SP/XZR conflation (xzr dst on addsub/logic imm, sp as 2-op load
  index, xzr on SVE zdupGen) and its follow-up LEAD-auto-FND-344973-2 asks
  about mov/mvn rejecting valid sp; FND-321127 covers unaligned movz/movn
  shifts, p8-p15 SVE predicates, and register-offset option/scale checks;
  FND-318005 covers SVE dup/dupm/mov immediate bounds; FND-322687 covers NEON
  vlongEl/1d permute/ld1/st1; FND-303945 and FND-305501 cover wildcard GPR
  widths in 37 match arms (not loadNames/storeNames unsigned byte/halfword X
  registers); FND-306741 and FND-306743 cover negative immediate/shift
  saturation.
pins:
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/SOUNDNESS.md"
    blob: "71824a3de7e3f5e876758fa6dd0868de75f59de2"
    lines: "7-7"
    symbol: "assembly theorems stated in the note 000015 processor model"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/SOUNDNESS.md#L7-L7"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/SOUNDNESS.md"
    blob: "195ebf88e2d7ab920d16d7c836075f6843858a18"
    lines: "31-32"
    symbol: "trusted base T5 (instruction meanings) and T6 (text parser)"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/SOUNDNESS.md#L31-L32"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/Isa/A64/Parse.lean"
    blob: "820f487fef3ad89303e2f8fac2ef669ecda8f2d0"
    lines: "307-328"
    symbol: "logicSrc, logicNames (bic/bics/orn/eon inv=true), loadNames and storeNames (ldur/stur/ldrb/ldrh/strb/strh)"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/A64/Parse.lean#L307-L328"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/Isa/A64/Parse.lean"
    blob: "820f487fef3ad89303e2f8fac2ef669ecda8f2d0"
    lines: "556-556"
    symbol: "mvn arm passing logicSrc (including immediate operands) to .logic .orr false true"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/A64/Parse.lean#L556-L556"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/Isa/A64/Parse.lean"
    blob: "820f487fef3ad89303e2f8fac2ef669ecda8f2d0"
    lines: "732-773"
    symbol: "loadNames/storeNames, ldpsw, and ldp/stp/ldnp/stnp arms accepting 64-bit byte/halfword regs, .idx pairs, and non-.off ldur/stur/FP ldnp/stnp"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/A64/Parse.lean#L732-L773"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/Isa/A64/Parse.lean"
    blob: "820f487fef3ad89303e2f8fac2ef669ecda8f2d0"
    lines: "794-801"
    symbol: "logicNames arm accepting immediate operands and sp destinations for bic/bics/orn/eon"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/A64/Parse.lean#L794-L801"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/Isa/A64/Sem.lean"
    blob: "8c7356bc783134724476df00902ce1d2bf054bc8"
    lines: "730-738"
    symbol: "Sem.lean .logic evaluating inv = true on .imm and permitting d == 32 (sp) on inverted immediates"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/A64/Sem.lean#L730-L738"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/Isa/A64/Sem.lean"
    blob: "8c7356bc783134724476df00902ce1d2bf054bc8"
    lines: "823-845"
    symbol: "Sem.lean .ld, .st, .ldpsw, .ldp, .stp omitting unsigned byte/halfword sf check and .idx rejection on pairs"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/A64/Sem.lean#L823-L845"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/Isa/A64/Sem.lean"
    blob: "8c7356bc783134724476df00902ce1d2bf054bc8"
    lines: "913-925"
    symbol: "Sem.lean .vldp and .vstp accepting .idx in contrast to .ld1 line 924"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/A64/Sem.lean#L913-L925"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/Isa/A64/Forms/Base.lean"
    blob: "2ad755ec5b7dffab55071d3edacc94e72db28ae8"
    lines: "57-68"
    symbol: "Decoder oneSf/oneIns and pairOk/pairIns confirming Wt-only unsigned byte/halfword loads and non-indexed pairs"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/A64/Forms/Base.lean#L57-L68"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/Isa/A64/Forms/Base.lean"
    blob: "2ad755ec5b7dffab55071d3edacc94e72db28ae8"
    lines: "121-126"
    symbol: "Decoder logShift vs logImm hardcoding inv = false for logical immediates"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/A64/Forms/Base.lean#L121-L126"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/Isa/A64/Forms/Base.lean"
    blob: "2ad755ec5b7dffab55071d3edacc94e72db28ae8"
    lines: "226-266"
    symbol: "Decoder oneUns, pairOff/Pre/Post, vOneUns, and vPairOff/Pre/Post using immediate offset modes only"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/A64/Forms/Base.lean#L226-L266"
links:
  - type: "about"
    target: "SPC-anthropic-000002-proofs-soundness"
  - type: "cites"
    target: "FND-344973"
    note: "Parent finding covers register-31 SP/XZR conflation; this finding extends the same A64 parser and semantics audit to unencodable inverted logical immediates, pair/unscaled addressing modes, and 64-bit byte/halfword transfers, while documenting the fail-closed wr 32 32 answer to LEAD-auto-FND-344973-1."
  - type: "cites"
    target: "FND-321127"
    note: "Same A64 Parse.lean and Sem.lean, distinct sites: unaligned movz/movn shifts, p8-p15 predicates, and register-offset option/scale checks do not cover inverted logical immediates, pair/unscaled modes, or byte/halfword register widths."
  - type: "cites"
    target: "FND-305501"
    note: "Covers mixed W/X source widths across 37 match arms; does not cover 64-bit X registers on unsigned byte/halfword load/store instructions."
follow_ups:
  - title: "Does A64 Parse.lean accept out-of-range or unaligned immediate offsets on ldr, str, ldp, stp, and ldur?"
    question: >-
      In notes/000015-processor-model at a9d52cd5, A64/Parse.lean parseAddr and
      addrOf validate immediate offsets only with `v.natAbs < 2 ^ 31` (line 98).
      Do ldr, str, ldp, stp, ldur, and stur therefore accept negative, unaligned,
      or out-of-range immediate offsets (such as `ldr x0, [x1, #3]` or `ldur x0,
      [x1, #4096]` or `ldp x0, x1, [x2, #10000]`) that AArch64 cannot encode, and
      does Sem.lean Addr.eval evaluate them without range or alignment checks?
    why: >-
      If neither Parse.lean nor Sem.lean enforces the 9-bit signed unscaled,
      7-bit scaled pair, or 12-bit unsigned scaled offset ranges, text-only
      certificates accept memory offsets that no AArch64 assembler can emit.
    targets: ["SPC-anthropic-000002-proofs-soundness"]
    severity_guess: "low"
    suggested_kind: "lead-research"
  - title: "Does A64 Parse.lean accept arbitrary prefetch hint names on prfm?"
    question: >-
      In notes/000015-processor-model at a9d52cd5, A64/Parse.lean line 648
      matches `| "prfm", [.name _, t] => do one (.prfm (← addrOf [t]))` without
      validating the prefetch operation name or the addressing mode (beyond
      Sem.lean lines 882-884 rejecting write-back via `!wb.isEmpty` at line
      884). Does the parser accept unknown prefetch hint identifiers (e.g.,
      `prfm bogus, [x0]`) and arbitrary offsets as no-ops on text-only
      certificates?
    why: >-
      Checks whether the prfm text parser arm omits architectural operand
      validation on the trusted T6 parser path.
    targets: ["SPC-anthropic-000002-proofs-soundness"]
    severity_guess: "informational"
    suggested_kind: "lead-research"
---
## What the text says

In note 000015 of `anthropics/crypto-notes`, `A64/Parse.lean` (trusted parser T6) and `A64/Sem.lean` (semantics T5) read AArch64 assembly text and refuse unsupported forms, while the Sail-verified byte decoder (`A64/Forms/Base.lean`) enforces AArch64 encoding rules on 32-bit machine words.

## The issue

The text parser and semantics accept and evaluate three classes of unencodable AArch64 instructions:
1. Inverted bitwise ops (`bic`, `bics`, `orn`, `eon`, `mvn`) accept bitmask immediates—and `bic`/`orn`/`eon sp, x1, #0xff` write the stack pointer—although AArch64 encodes them only with shifted registers and no stack-pointer destination.
2. Pair loads/stores (`ldp`, `stp`, `ldpsw`, and vector `ldp`/`stp`/`ldnp`/`stnp`) accept register-offset addressing (`[x2, x3]`), vector `ldnp`/`stnp` accept write-back, and unscaled `ldur*`/`stur*` accept pre/post-index and register-offset modes.
3. Unsigned byte/halfword transfers (`ldrb`, `ldurb`, `ldrh`, `ldurh`, `strb`, `sturb`, `strh`, `sturh`) accept 64-bit `X` registers instead of requiring 32-bit `W` registers.

## Does it matter

Low implementation bug in the trusted parser and semantics. The Sail-verified byte decoder never emits these shapes, so byte-linked note 000002 proofs are untouched; only text-only `Program.ofA64Text` certificates accept these assembler-rejected instructions.

## What would fix it

Reject inverted logical immediates in `Parse.lean` and `Sem.lean`; reject register-offset addressing on pairs and non-offset modes on `ldur*`/`stur*` and vector `ldnp`/`stnp`; and require 32-bit `W` transfer registers on unsigned byte/halfword loads and stores.

## Words I introduce

- inverted logical instructions: `bic`, `bics`, `orn`, `eon`, and the `mvn` alias of `orn`, whose AArch64 encodings invert the shifted register operand (`N = 1`) and have no immediate form.
- register-offset addressing (`.idx`): the `[base, index{, extend #shift}]` memory operand form, which AArch64 provides for single-register `ldr`/`str` but not for pair `ldp`/`stp`/`ldpsw` or unscaled `ldur`/`stur`.

## Detail

All cited blobs were fetched at commit `a9d52cd52f439085d5bcb306a8c318cd258878e9` and verified by `git hash-object` against `baseline/R4/PIN-R4-anthropic-000015.md` and `baseline/R4/PIN-R4-anthropic-000002.md`. No contributor code or Lean proof was executed.

### 1. Inverted logical immediates (`bic`, `bics`, `orn`, `eon`, `mvn`)

- **`lean/Isa/A64/Parse.lean` (blob `820f487f`):**
  - `logicNames` (lines 320–322) maps `bic`, `bics`, `orn`, and `eon` with `inv = true`.
  - The three-operand logical arm (lines 794–801) parses the third operand via `logicSrc sf rest` (lines 307–315), which accepts `[.imm v]` whenever `0 ≤ v` and `bitmaskOk w v`. Line 799 checks `if d == 32 && (setf || !(b matches .imm _)) then throw "sp"` and emits `.logic op setf inv sf d (← noSp n) b` without checking `inv`.
  - The `mvn` arm (line 556) likewise passes `logicSrc sf rest` directly into `.logic .orr false true sf (← noSp d) 31 (...)`.
- **`lean/Isa/A64/Sem.lean` (blob `8c7356bc`, lines 730–738):**
  - `.logic op setf inv sf d n b` checks only `if n == 32 || (d == 32 && (setf || !(b matches .imm _))) then none` (line 732) and `if setf && op != .and then none` (line 737). It never rejects `inv && (b matches .imm _)`, inverts the immediate via `if inv then (E.not c).trunc w else c` (line 735), and writes via `wr w d v` (line 738).
- **Concrete accepted unencodable forms:**
  - `bic x0, x1, #0xff` -> `.logic .and false true true 0 1 (.imm 0xff)` -> writes `x1 & ~0xff` to `x0`.
  - `bics x0, x1, #0xff` -> `.logic .and true true true 0 1 (.imm 0xff)` -> writes `x1 & ~0xff` to `x0` and sets NZCV.
  - `orn x0, x1, #0xff`, `eon x0, x1, #0xff` -> evaluate `x1 | ~0xff` and `x1 ^ ~0xff`.
  - `mvn x0, #0xff` -> `.logic .orr false true true 0 31 (.imm 0xff)` -> writes `~0xff` to `x0` (in A64, `MVN` is strictly an alias of `ORN` shifted register; inverted immediate moves use `MOVN` or `MOV`).
  - `bic sp, x1, #0xff`, `orn sp, x1, #0xff`, `eon sp, x1, #0xff` -> pass both line 799 of `Parse.lean` and line 732 of `Sem.lean` (`d == 32`, `setf == false`, `b matches .imm _`), then write `spLoc` via `wr 64 32 v`.
- **Byte-decoder contrast (`lean/Isa/A64/Forms/Base.lean`, blob `2ad755ec`, lines 121–126):**
  - `logShift` (lines 121–123) sets `inv = (N == 1#1)` with `.reg` and `Rd.toNat` (never 32). `logImm` (lines 124–126) hardcodes `inv = false`, matching `Decode.lean` lines 33–36 (`and_log_imm`, `ands_log_imm`, `orr_log_imm`, `eor_log_imm`).

### 2. Unencodable pair (`ldp`, `stp`, `ldpsw`, `ldnp`, `stnp`) and unscaled (`ldur*`, `stur*`) addressing modes

- **Pair loads/stores (`Parse.lean` lines 751–773; `Sem.lean` lines 833–845, 913–921):**
  - `ldpsw` (lines 751–757) passes `addrOf rest` directly to `.ldpsw` without excluding `.idx`.
  - `ldp`/`stp`/`ldnp`/`stnp` on GPRs (lines 761–768) check `if mn.endsWith "np" && !(a matches .off ..) then throw "ldnp"` (line 765), which still allows `.idx` on `ldp`/`stp`.
  - `ldp`/`stp`/`ldnp`/`stnp` on FP/SIMD registers (lines 769–772) omit even the `mn.endsWith "np"` check, accepting `.pre` and `.post` on `ldnp`/`stnp` (`ldnp q0, q1, [x2, #32]!`, `stnp d0, d1, [x2], #16`) as well as `.idx` on all four (`ldp q0, q1, [x2, x3]`, `stp d0, d1, [x2, x3]`).
  - In `Sem.lean`, `.ldpsw` (lines 833–835), `.ldp` (lines 836–839), `.stp` (lines 840–845), `.vldp` (lines 913–918), and `.vstp` (lines 919–921) never guard against `.idx`—unlike `.ld1`, `.st1`, `.ld1r`, `.ld1El`, and `.st1El` (lines 924, 945, 950, 956, 962), which explicitly check `if let .idx .. := a then none`.
- **Unscaled loads/stores (`Parse.lean` lines 324–328, 732–750):**
  - `loadNames` and `storeNames` include `ldur`, `ldurb`, `ldurh`, `ldursb`, `ldursh`, `ldursw`, `stur`, `sturb`, and `sturh` alongside `ldr*`/`str*`. Lines 732–750 pass `addrOf rest` straight into `.ld`/`.st`/`.vldr`/`.vstr` with no `.off`-only check for `ldur*`/`stur*`, so `ldur x0, [x1, #8]!`, `ldur x0, [x1], #8`, `ldur x0, [x1, x2]`, `stur x0, [x1, #8]!`, and `ldur q0, [x1, x2]` parse and execute with write-back or register-offset addressing.
- **Byte-decoder contrast (`Forms/Base.lean` lines 63–68, 226–240, 252–266):**
  - `oneUns` (lines 226–228) and `vOneUns` (lines 252–254) construct only `mode false false` (`.off`, 9-bit signed immediate). `pairOff`/`pairPre`/`pairPost` (lines 232–240) and `vPairOff`/`vPairPre`/`vPairPost` (lines 258–266) construct only immediate `mode` addresses, never `.idx`.

### 3. 64-bit `X` transfer registers on unsigned byte/halfword loads and stores

- **`Parse.lean` (lines 324–328, 732–750) and `Sem.lean` (lines 823–832):**
  - On loads, `Parse.lean` line 736 checks only `if signed && !sf && b == 4 then throw "ldrsw"`, and `Sem.lean` lines 825–826 check only `if bytes == 8 && (signed || !sf) then none` and `if signed && bytes == 4 && !sf then none`. Neither rejects `!signed && (bytes == 1 || bytes == 2) && sf`.
  - On stores, `Parse.lean` lines 744–746 ignore `sf` whenever `bytes != 0` (`strb`/`sturb`/`strh`/`sturh`), dropping `sf` when constructing `.st b (← noSp t) (← addrOf rest)`, and `Sem.lean` lines 829–832 do not carry `sf`.
  - Thus `ldrb x0, [x1]`, `ldurb x0, [x1]`, `ldrh x0, [x1]`, `ldurh x0, [x1]`, `strb x0, [x1]`, `sturb x0, [x1]`, `strh x0, [x1]`, and `sturh x0, [x1]` parse and execute cleanly, even though AArch64 encodes only 32-bit `<Wt>` transfer registers for unsigned byte and halfword loads/stores.
- **Byte-decoder contrast (`Forms/Base.lean` lines 57–61):**
  - `oneSf` evaluates `size == 3#2` when `opc` bit 1 is 0 (unsigned load), so `size = 0#2` (byte) and `size = 1#2` (halfword) always decode with `sf = false`.

### 4. Note on original follow-up question (`LEAD-auto-FND-344973-1`)

While auditing `A64/Sem.lean` `wr` (lines 42–45) and `logic`/`addsub` for `LEAD-auto-FND-344973-1`, we confirmed that `wr 32 32 v = none` is an intentional, fail-closed modeling restriction:
- Every 32-bit `wsp`-destination `add`/`sub`/`mov` (register) and `and`/`orr`/`eor` immediate form that passes `Parse.lean` (or decodes via `Forms/Base.lean` `addImm`/`addExt`/`logImm` with `sf = 0`, `Rd = 31`) evaluates `wr 32 32 v = none` in `Sem.lean` and receives no meaning (while `mov wsp, #imm` is rejected earlier at `Parse.lean` line 548 by `noSp`).
- `lean/sail/SailArm/ASum.lean` (lines 10 and 17) explicitly proves `theorem a_wr_sp32 : wr 32 32 v = none := rfl` and uses it in `xAddImm`, `xAddExt`, and `SailArm/ALogic.lean` line 67 (`xLogImm`) to discharge the 32-bit `wsp` case vacuously under `lean/sail/README.md` line 30 ("States where our model faults or gives no meaning").
- A scan of all pinned AArch64 assembly and byte corpora (`notes/000002-fast-p521-p384/code/parts/machine_aarch64.{1,2}`, `go/{invert,trios,words}_arm64.s`, `notes/000015-processor-model/test/a64/{any,encodings,hand,sve,used}.txt`, `test/bytes/a64.txt`, and `DecodeTest.lean`) found zero `wsp` references and zero 32-bit SP-destination encodings.

Thus the fail-closed `wr 32 32` refusal itself is not a defect; the three silent-acceptance defects in Sections 1–3 above are the genuine implementation bugs found in the same `A64/Parse.lean` and `A64/Sem.lean` paths.
