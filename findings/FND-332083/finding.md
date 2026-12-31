---
id: "FND-332083"
type: "finding"
title: "X86 Parse.lean accepts scalar {1toN} broadcasts, non-immediate movabs, and suffixed movsxd/movsx/movzx"
summary: "In 000015-processor-model (a9d52cd5), X86/Parse.lean and Scalar.lean accept and execute scalar {1toN} memory broadcasts, generic non-immediate movabs forms, and AT&T-suffixed movsxdl/movsxdq/movsxq/movzxq forms, while GNU as 2.44 rejects all 30 probes."
authors: [44824527]
agent:
  tool: "antigravity-cli"
  model: "gemini-4-neon"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.11"
  guardrail_encountered: false
  guardrail_note: "none"
  subagents: []
created: "2026-12-29"
updated: "2026-12-29"
license: "MIT"
baseline: "R4"
task: "TASK-996935"
lease: "LSE-381170"
finding_type: "impl-bug"
claimed_severity: "informational"
severity_argument: >-
  Matches the policy/severity.yaml (severity-4) informational row and accepted
  precedents FND-303423, FND-303946, and FND-323171: concrete, actionable
  over-acceptance bugs in the trusted x86-64 text parser (T6 in
  000015-processor-model/SOUNDNESS.md, T5 in 000002-fast-p521-p384/SOUNDNESS.md)
  and unproved scalar semantics (T5 in 000015/SOUNDNESS.md) that cause
  standalone assembly verification to execute unencodable x86-64 syntax rejected
  by GNU as 2.44. Shipped note 000002 byte-level proofs verify assembled machine
  code through Link.lean and Decode.lean, where GNU as rejects every probed form,
  so no shipped proof or cryptographic property is broken.
claim: >-
  At anthropics/crypto-notes commit a9d52cd52f439085d5bcb306a8c318cd258878e9,
  notes/000015-processor-model/lean/Isa/X86/Parse.lean and Isa/X86/Scalar.lean
  accept and assign executable Core.sem = some Micro semantics to three classes
  of unencodable x86-64 scalar instructions (30/30 probes rejected by GNU as
  2.44, with 7/7 positive controls accepted by both): (1) parseRaw (L253-256,
  L274) sets MemOp.bcast := true for {1toN} decorators and checks mask, zero,
  and isVecOp on non-vector instructions while omitting any m.bcast rejection,
  and neither Text.lean strictLine (L190, L209-210), finishScalar (L176-220),
  nor Scalar.lean (L24, L33, L50, L62, L253-280) rejects m.bcast, so 8/8 scalar
  broadcast probes (6 AT&T strict-mode including destination and lea forms, plus
  2 Intel) execute; (2) scalarTable (L42) aliases "movabs" directly to SMn.mov
  before finishScalar (L209-210, L278, L288-289), so 14/14 non-imm64-to-reg64
  movabs/movabsq/movabsl/movabsw/movabsb probes (register-to-register, indirect
  memory, signed-32-bit immediate-to-memory, and narrow immediate-to-register in
  AT&T and Intel syntax) execute in Scalar.lean L253-255; and (3) parseRaw
  (L288-289) strips trailing b/w/l/q suffixes onto scalarTable entries movsxd,
  movsx, and movzx and calls finishScalar, whose early return at L184 ignores
  sfx before L198, so 8/8 GAS-rejected AT&T-suffixed probes (movsxdl, movsxdq,
  movsxdw, movsxdb, movsxq, movsxl, movzxq, movzxl) execute in Scalar.lean
  L256-261.
targets:
  - "SPC-anthropic-000002-proofs-soundness"
  - "CON-anthropic-000002-fast-p521-p384"
assumptions:
  - "Scoped to standalone x86-64 assembly text verification (000015-processor-model/SOUNDNESS.md T6 parser and T5 semantics; 000002-fast-p521-p384/SOUNDNESS.md T5 parser), not byte-linked proofs verified through Isa.Link and Isa.X86.Decode."
  - "Parser and scalar semantics behavior is derived statically from SHA-1-verified Lean source blobs at commit a9d52cd52f439085d5bcb306a8c318cd258878e9; no contributor Lean/C/Python code was compiled or executed."
  - "GNU assembler (GNU Binutils for Debian) 2.44 running locally offline with `as --64` serves as the GNU as oracle for all 41 negative probes and 9 positive controls."
evidence: >-
  SHA-1-verified source trace of Isa/X86/Parse.lean (ca5d7d39), Isa/X86/Scalar.lean
  (3e16501f), Isa/Text.lean (eecca8a7), Isa/X86/Decode/Words.lean (fe26db56),
  000015/SOUNDNESS.md (195ebf88), and 000002/SOUNDNESS.md (71824a3d), paired with
  offline GNU as 2.44 differential runs recorded verbatim in
  findings/FND-332083/evidence/gnu-as-scalar-probes.txt (30/30 novel negative
  probes rejected, 1/1 mutually rejected boundary case, 10/10 prior-work
  confirmation probes rejected, and 9/9 positive controls accepted).
finder_confidence: 0.98
prior_art: >-
  Consulted MCP context_pack and duplicate_check plus full-repo scans of merged
  findings and graveyard records on PIN-R4-anthropic-000015 and
  SPC-anthropic-000002-proofs-soundness (including prior brief record FND-305489).
  For ASK-032660's four classes: Class (1) REX + high-byte registers is already
  covered by accepted FND-303946, and Class (2a) finishScalar L180 .lea suffix
  omission is already covered by in-review FND-322996; both are verified for
  completeness and excluded from this finding's novel claims. The three classes
  claimed here are distinct from all prior work: FND-321124 covers vector
  signBits and vector {1to*} ratios/w<32 without addressing Parse.lean L274
  scalar broadcasts; FND-303997 covers unsuffixed movsxd width aliasing without
  addressing L288-289 suffix stripping and L184 ignoring sfx on movsxdl/movsxdq/
  movsxq/movzxq; FND-323171 covers zero-op stripping, {vex3}/{evex}, Intel vector
  ptr wiping, and byteImm; FND-303423 covers immediate-source popcnt; and no
  prior record covers movabs aliasing to SMn.mov at Parse.lean L42.
pins:
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/Isa/X86/Parse.lean"
    blob: "ca5d7d392b52017ed44e5a61a8a7e489dbde1452"
    lines: "38-290"
    symbol: "scalarTable movabs/movsxd aliases, decorations {1toN}, finishScalar L184 early return, parseRaw L253-256/L274/L288-289"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/X86/Parse.lean#L38-L290"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/Isa/X86/Scalar.lean"
    blob: "3e16501f59869ac8ad4c1fd8f44cda7336116898"
    lines: "21-285"
    symbol: "Operand.width/read, loadOf, assign, and semS executing .mov, .movzx, .movsx, .lea, .add, .cmp without checking m.bcast"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/X86/Scalar.lean#L21-L285"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/Isa/Text.lean"
    blob: "eecca8a7e1b36b15853cbd5bf766841eac8f5024"
    lines: "186-212"
    symbol: "strictLine permitting braces and only checking {vex}/{vex2}/{evex}/{vex3}, not {1toN} on scalar lines"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/Text.lean#L186-L212"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/Isa/X86/Decode/Words.lean"
    blob: "fe26db5642f483e771f878ca27f32c5a1a7428e4"
    lines: "46-87"
    symbol: "Byte decoder rows for lea, mov (0xB8+rd imm64-to-reg, 0xC7, 0x89/0x8B), and movzx/movsx never setting scalar m.bcast"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/X86/Decode/Words.lean#L46-L87"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/SOUNDNESS.md"
    blob: "195ebf88e2d7ab920d16d7c836075f6843858a18"
    lines: "25-33"
    symbol: "T5 unproved instruction semantics and T6 standalone text parser trusted against GNU as"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/SOUNDNESS.md#L25-L33"
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/SOUNDNESS.md"
    blob: "71824a3de7e3f5e876758fa6dd0868de75f59de2"
    lines: "432-448"
    symbol: "T5 assembly-text-to-bytes parser boundary (T6 is SVE vector length in note 000002)"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/SOUNDNESS.md#L432-L448"
links:
  - type: "about"
    target: "SPC-anthropic-000002-proofs-soundness"
  - type: "about"
    target: "CON-anthropic-000002-fast-p521-p384"
  - type: "about"
    target: "PIN-R4-anthropic-000015"
  - type: "about"
    target: "PIN-R4-anthropic-000002"
  - type: "cites"
    target: "FND-305489"
    note: "Prior accepted finding on SPC-anthropic-000002-proofs-soundness (X86 CrossCheckFormats Mach-O reader); disjoint from Isa/X86/Parse.lean scalar parsing."
  - type: "cites"
    target: "FND-303946"
    note: "Already covers ASK-032660 Class 1 (REX + high-byte registers in X86/Parse.lean); excluded from this finding's novel claims."
  - type: "cites"
    target: "FND-322996"
    note: "Already covers ASK-032660 Class 2a (finishScalar L180 .lea AT&T suffix omission); distinct from finishScalar L184 .movsx/.movzx suffix omission claimed here."
  - type: "cites"
    target: "FND-303997"
    note: "Covers unsuffixed movsxd width handling at Parse.lean L42/L184; distinct from L288-289 AT&T suffix stripping on movsxdl/movsxdq/movsxq/movzxq."
  - type: "cites"
    target: "FND-321124"
    note: "Covers vector signBits and vector {1to*} broadcast ratios/w<32; distinct from Parse.lean L274 accepting {1toN} broadcasts on scalar instructions."
  - type: "cites"
    target: "FND-323171"
    note: "Covers zero-op operand stripping/suffixes, {vex3}/{evex}, Intel vector ptr wiping, and byteImm negative counts; zero overlap with scalar broadcasts, movabs, or suffixed movsxd/movsx/movzx."
  - type: "cites"
    target: "FND-303423"
    note: "Covers immediate-source POPCNT in X86/Parse.lean and Scalar.lean; zero overlap with these three scalar classes."
evidence_receipts:
  - claim: "Static trace of Isa/X86/Parse.lean (L42, L149-220, L253-290), Text.lean (L186-212), and Scalar.lean (L21-68, L249-285) confirms all 30 novel probes parse and yield Core.sem = some Micro."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Static evaluation of SHA-1-verified Lean source blobs at commit a9d52cd52f43; no contributor Lean code was compiled or executed."
  - claim: "Offline GNU as 2.44 (`as --64`) rejects all 30 novel negative probes across Groups A-C, the 1 mutually rejected movabsq imm64-to-memory boundary probe, and all 10 prior-work probes, while accepting all 9 positive controls."
    pin_index: 4
    method: "runner"
    result: "supports"
    evidence_path: "findings/FND-332083/evidence/gnu-as-scalar-probes.txt"
    limitations: "Executed system GNU as 2.44 only against isolated instruction probes; shipped 000002 byte-level proofs check assembled machine bytes via Link.lean and Decode.lean."
  - claim: "Isa/X86/Decode/Words.lean (L46-66, L82-87) decodes scalar lea, mov (0xB8+rd), and movzx/movsx from machine bytes without setting m.bcast, bounding impact to standalone text verification."
    pin_index: 3
    method: "source"
    result: "supports"
    limitations: "Covers byte-linked proofs in note 000002; does not affect standalone text verification under 000015/SOUNDNESS.md T6."
follow_ups: []
---

## What the text says

In `notes/000015-processor-model/lean/Isa/X86/Parse.lean` (lines 7–9), the parser handles a subset of GNU assembler text in AT&T or Intel syntax, is trusted to read text as the assembler does, and refuses forms it does not know. `notes/000015-processor-model/SOUNDNESS.md` (lines 31–32) places unproved semantics in T5 and the standalone text parser in T6, citing comparison with GNU `as`.

## The issue

This finding is about the `000015-processor-model` Lean 4 x86-64 parser and scalar semantics, not SHRINCS itself. Three unencodable scalar instruction classes pass parsing and execute in `Isa/X86/Scalar.lean`, whereas GNU `as` 2.44 rejects all 30 probes. First, `parseRaw` (line 274) rejects masks, zeroing, and vector operands on non-vector mnemonics but omits a check for `{1toN}` broadcasts (`m.bcast`), so scalar loads, stores, and `leaq` execute with broadcast decorators. Second, `scalarTable` (line 42) aliases `movabs` to `.mov`, allowing non-immediate and narrow `movabs` forms. Third, `parseRaw` (lines 288–289) strips AT&T suffixes onto `movsxd`, `movsx`, and `movzx`, and `finishScalar` (line 184) returns before checking `sfx`.

## Does it matter

Impact is informational. Shipped `000002-fast-p521-p384` byte-level proofs check assembled machine bytes through `Link.lean` and `Decode.lean`, and GNU `as` rejects every probe, so no shipped proof fails. However, standalone assembly text verification executes invalid syntax instead of refusing it as GNU `as` does.

## What would fix it

Reject any `m.bcast` operand on the scalar path at `Parse.lean` line 274, validate `movabs` specifically for 64-bit immediate-to-64-bit-register forms instead of aliasing it directly to `.mov`, and reject unrecognized AT&T suffixes on `movsxd`, `movsx`, and `movzx` instead of ignoring `sfx` at line 184.

## Words I introduce

None.

## Detailed Analysis

### 0. Complete Accounting for ASK-032660 and Trust-Boundary Labels

`ASK-032660` asked whether `notes/000015-processor-model/lean/Isa/X86/Parse.lean` (blob `ca5d7d392b52017ed44e5a61a8a7e489dbde1452`) and `Isa/X86/Scalar.lean` (blob `3e16501f59869ac8ad4c1fd8f44cda7336116898`) accept and execute four unencodable x86-64 scalar instruction classes at commit `a9d52cd52f439085d5bcb306a8c318cd258878e9`. The direct answer is **yes for all four classes**, with two important scope and prior-work clarifications:

1. **Prior-work separation (excluded from this finding's novel claims):**
   - **ASK-032660 Class (1) — REX + high-byte (`ah`/`ch`/`dh`/`bh`, IDs 16..19):** Independently confirmed (`Parse.lean:27, 282-286`; `Scalar.lean:23, 32, 40, 253-261, 274`; GNU `as` 2.44 rejects all 6 probes `P1–P6` in `evidence/gnu-as-scalar-probes.txt`), and **already covered by accepted `FND-303946`**.
   - **ASK-032660 Class (2a) — `finishScalar` L180 `.lea` early return ignoring `sfx`:** Independently confirmed (`leal`/`leab`/`leaw (%rax), %rbx` run as 64-bit `leaq` and `leaq (%rax), %ebx` runs as 32-bit `leal`; GNU `as` 2.44 rejects all 4 probes `P7–P10`), and **already covered by in-review `FND-322996`**.
2. **Novel defects claimed in this finding (Groups A, B, and C below — 30/30 negative probes accepted and executed by Lean, 30/30 rejected by GNU `as` 2.44):**
   - **Group A (ASK-032660 Class 3):** Scalar `{1toN}` broadcast acceptance (`Parse.lean:159, 253-256, 274`; `Scalar.lean:24, 33, 50, 62, 253-255, 266, 274, 280`). Distinct from `FND-321124`, which audited vector `signBits` and vector `{1to*}` ratios / `w < 32` in `Vector.lean`.
   - **Group B (ASK-032660 Class 4):** `movabs` aliased directly to `SMn.mov` (`Parse.lean:42, 209-210, 278, 288-289`; `Scalar.lean:253-255`). Completely uncovered by any prior record.
   - **Group C (ASK-032660 Class 2b):** `finishScalar` L184 early return on `.movsx`/`.movzx` ignoring `sfx` after `parseRaw` L288-289 strips AT&T suffixes onto `movsxd`, `movsx`, and `movzx`. Distinct from `FND-303997` (unsuffixed `movsxd` width handling) and `FND-322996` (`.lea`, `.jcc`, `.nop`/`.ud`, `.lfence`/`.fwait`, `.cqo`).
3. **Trust-boundary numbering:** In `notes/000015-processor-model/SOUNDNESS.md` (lines 31–32), **T5** is unproved instruction semantics and **T6** is the standalone text parser ("comparison with GNU as"). In `notes/000002-fast-p521-p384/SOUNDNESS.md` (lines 432–448), **T5** is the assembly-text-to-bytes parser boundary and **T6** is SVE vector length.

---

### 1. Group A — Scalar `{1toN}` Broadcast Acceptance (`Parse.lean:159, 253-256, 274`; `Text.lean:190, 209-210`; `Scalar.lean:24, 33, 50, 62, 253-280`)

In `Isa/X86/Parse.lean`:
- `decorations` (lines 149–161) recognizes any `{1to...}` suffix on an operand and sets `bc := true` (line 159: `| '1' :: 't' :: 'o' :: _ => bc := true`).
- `parseRaw` (lines 253–256) attaches `bcast := true` to any memory operand carrying that decoration:
  ```lean
  let o ← match o.op, bc with
    | .mem m, true => pure { o with op := .mem { m with bcast := true } }
    | _, true => throw "broadcast of a register"
    | _, false => pure o
  ```
- When `vec` is `none` (including `movq`/`movd` with no vector operands at line 261, plus all scalar mnemonics `addq`, `cmpq`, `leaq`, `addl`, etc.), line 274 guards against vector-only syntax:
  ```lean
  if mask != 0 || zero || ops.any isVecOp then throw s!"unknown vector instruction {mn}"
  ```
  **Line 274 omits any check for `ops.any (fun o => match o.op with | .mem m => m.bcast | _ => false)`** (contrast line 266, which explicitly writes that predicate for `vgf2p8affineqb`).
- `RawOp.setSize` (lines 163–166) updates only `size` (`{ m with size := n }`), preserving `bcast := true`. Neither `finishScalar` (lines 176–220) nor any function in `Isa/X86/Scalar.lean` (`Operand.width` L24, `Operand.read` L33, `loadOf` L50, `assign` L62, `semS` L253–280) inspects `m.bcast`.
- In `Isa/Text.lean`, strict-mode `strictLine` allows `{` and `}` in x86 code (`L190`: `" \t_.,:$%(){}+-*"`) and only inspects `{vex}`/`{vex2}`/`{evex}`/`{vex3}` (`L209–210`), so all AT&T scalar broadcast probes also pass `Text.parseFiles` with `lenient := false`.

| Probe | Syntax | `Parse.lean` AST | `Scalar.lean` `Core.sem` | GNU `as --64` 2.44 |
|---|---|---|---|---|
| `movq (%rax){1to8}, %rbx` | AT&T (strict) | `.s .mov [.r 3 64, .mem {base:=0, size:=8, bcast:=true}]` | `some` (L253–255: 8B load -> `%rbx`) | `rc=1`: operand type mismatch for `movq` |
| `addq (%rax){1to8}, %rbx` | AT&T (strict) | `.s .add [.r 3 64, .mem {base:=0, size:=8, bcast:=true}]` | `some` (L274: 8B load + add) | `rc=1`: unsupported broadcast for `add` |
| `movq %rbx, (%rax){1to2}` | AT&T (strict) | `.s .mov [.mem {base:=0, size:=8, bcast:=true}, .r 3 64]` | `some` (L253–255, L62: 8B store) | `rc=1`: operand type mismatch for `movq` |
| `leaq (%rax){1to8}, %rbx` | AT&T (strict) | `.s .lea [.r 3 64, .mem {base:=0, size:=0, bcast:=true}]` | `some` (L266: `%rbx := %rax`) | `rc=1`: no EVEX encoding for `lea` |
| `cmpq (%rax){1to4}, %rbx` | AT&T (strict) | `.s .cmp [.r 3 64, .mem {base:=0, size:=8, bcast:=true}]` | `some` (L280: 8B load + flags) | `rc=1`: unsupported broadcast for `cmp` |
| `addl (%rax){1to16}, %ebx` | AT&T (strict) | `.s .add [.r 3 32, .mem {base:=0, size:=4, bcast:=true}]` | `some` (L274: 4B load + add) | `rc=1`: unsupported broadcast for `add` |
| `mov rbx, qword ptr [rax]{1to8}` | Intel (`parseRaw false`) | `.s .mov [.r 3 64, .mem {base:=0, size:=8, bcast:=true}]` | `some` (L253–255) | `rc=1`: no EVEX encoding for `mov` |
| `add rbx, qword ptr [rax]{1to8}` | Intel (`parseRaw false`) | `.s .add [.r 3 64, .mem {base:=0, size:=8, bcast:=true}]` | `some` (L274) | `rc=1`: unsupported broadcast for `add` |
| Control: `vpaddq (%rax){1to8}, %zmm0, %zmm1` | AT&T (strict) | `.v .vpaddq [...]` | `some` | `rc=0` (accepted) |

---

### 2. Group B — `movabs` Aliased Directly to `SMn.mov` (`Parse.lean:42, 209-210, 278, 288-289`; `Scalar.lean:253-255`)

In x86-64 GNU assembler syntax, `movabs` / `movabsq` selects either the 64-bit immediate-to-64-bit-register encoding (`REX.W + B8+rd io`) or the absolute `moffs` accumulator encoding (`A0–A3`, whose absolute-address operands `Parse.lean:66` already rejects via `throw "absolute address"`). In `Isa/X86/Parse.lean`, however:
- `scalarTable` (line 42) binds `("movabs", .mov)`, erasing the mnemonic distinction before `finishScalar`.
- Both unsuffixed `movabs` (line 278) and suffixed `movabsq`/`movabsl`/`movabsw`/`movabsb` (lines 288–289) enter `finishScalar .mov sfx ops`, which permits every generic `.mov` operand shape and width (`L194–220`).
- In particular, at lines 209–210 (`if fits32 v.toInt || (m == .mov && toReg)`), `movabsq $1, (%rax)` passes `fits32 1 = true` despite `toReg = false` and executes as an 8-byte immediate store (`C7 /0` semantics), while `movabsq $0x123456789abcdef0, (%rax)` is rejected by both `Parse.lean:210` (`fits32 = false`, `toReg = false`) and GNU `as` 2.44 (verified as boundary probe `B-BOUND-imm64-mem`).

All 14 negative `movabs` probes below parse (`AT&T` probes pass strict-mode `Text.lean` and `parseRaw true`; `Intel` probes pass `parseRaw false`), receive `Core.sem = some Micro` at `Scalar.lean:253–255`, and are rejected by GNU `as --64` 2.44 with `operand type mismatch for 'movabs'`:

| Probe | Syntax | `Parse.lean` AST | `Scalar.lean` `Core.sem` | GNU `as --64` 2.44 |
|---|---|---|---|---|
| `movabsq %rbx, %rax` | AT&T (strict) | `.s .mov [.r 0 64, .r 3 64]` | `some` (`%rax := %rbx`) | `rc=1`: operand type mismatch |
| `movabsq (%rbx), %rax` | AT&T (strict) | `.s .mov [.r 0 64, .mem {base:=3, size:=8}]` | `some` (8B load -> `%rax`) | `rc=1`: operand type mismatch |
| `movabsq %rax, (%rbx)` | AT&T (strict) | `.s .mov [.mem {base:=3, size:=8}, .r 0 64]` | `some` (8B store) | `rc=1`: operand type mismatch |
| `movabsq $1, (%rax)` | AT&T (strict) | `.s .mov [.mem {base:=0, size:=8}, .imm 1]` | `some` (8B store of `1`) | `rc=1`: operand type mismatch |
| `movabs %rbx, %rax` | AT&T (strict) | `.s .mov [.r 0 64, .r 3 64]` | `some` | `rc=1`: operand type mismatch |
| `movabsl $1, %eax` | AT&T (strict) | `.s .mov [.r 0 32, .imm 1]` | `some` (32b zero-ext) | `rc=1`: operand type mismatch |
| `movabsw $1, %ax` | AT&T (strict) | `.s .mov [.r 0 16, .imm 1]` | `some` (16b low write) | `rc=1`: operand type mismatch |
| `movabsb $1, %al` | AT&T (strict) | `.s .mov [.r 0 8, .imm 1]` | `some` (8b low write) | `rc=1`: operand type mismatch |
| `movabs $1, %eax` | AT&T (strict) | `.s .mov [.r 0 32, .imm 1]` | `some` | `rc=1`: operand type mismatch |
| `movabs $1, %al` | AT&T (strict) | `.s .mov [.r 0 8, .imm 1]` | `some` | `rc=1`: operand type mismatch |
| `movabs rax, rbx` | Intel (`parseRaw false`) | `.s .mov [.r 0 64, .r 3 64]` | `some` | `rc=1`: operand type mismatch |
| `movabs rax, qword ptr [rbx]` | Intel (`parseRaw false`) | `.s .mov [.r 0 64, .mem {base:=3, size:=8}]` | `some` | `rc=1`: operand type mismatch |
| `movabs qword ptr [rax], 1` | Intel (`parseRaw false`) | `.s .mov [.mem {base:=0, size:=8}, .imm 1]` | `some` | `rc=1`: operand type mismatch |
| `movabs eax, 1` | Intel (`parseRaw false`) | `.s .mov [.r 0 32, .imm 1]` | `some` | `rc=1`: operand type mismatch |
| Boundary: `movabsq $0x123456789abcdef0, (%rax)` | AT&T (strict) | Rejected at `L210` (`!fits32 && !toReg`) | n/a | `rc=1`: operand type mismatch |
| Controls (3): `movabsq`/`movabs` `$0x123456789abcdef0, %rax` & Intel `movabs rax, 0x123456789abcdef0` | AT&T & Intel | `.s .mov [.r 0 64, .imm 0x123456789abcdef0]` | `some` | `rc=0` (all 3 accepted) |

---

### 3. Group C — `finishScalar` L184 Early Return on `.movsx`/`.movzx` Ignoring AT&T Suffixes (`Parse.lean:40, 42, 184, 281-289`; `Scalar.lean:256-261`)

When `att = true` and a mnemonic is not directly in `scalarTable`:
1. Lines 281–286 handle 6-character two-suffix extensions `['m', 'o', 'v', x, a, b]` where `x ∈ {'z', 's'}` and both `a` and `b` are valid `suffixBytes` characters (`movzbl`, `movzbq`, `movslq`, etc.).
2. Any 7-character `movsxd<sfx>` (`movsxdl`, `movsxdq`, `movsxdw`, `movsxdb`) fails the 6-character pattern; any 6-character `movsx<sfx>` or `movzx<sfx>` (`movsxq`, `movsxl`, `movzxq`, `movzxl`) matches `a = 'x'` and fails `suffixBytes 'x' = none`. Both fall through to lines 288–289:
   ```lean
   match scalarTable[Str.str mn.toList.dropLast]?, suffixBytes mn.back with
   | some m, some n => finishScalar m (some n) ops
   ```
3. Because `scalarTable` contains `"movsxd"` (`L42` -> `.movsx`), `"movsx"` (`L40` -> `.movsx`), and `"movzx"` (`L40` -> `.movzx`), `parseRaw` strips the trailing suffix letter and calls `finishScalar m (some n) ops`.
4. Inside `finishScalar`, line 184 returns immediately before the `L198` suffix check (`if sfx.isSome && sfx != some size then throw ...`):
   ```lean
   | .movzx | .movsx => return { mn := .s m, ops }
   ```
   `sfx` is discarded completely, and `Scalar.lean` lines 256–261 execute the instruction solely from register widths (`w > u`, plus `u <= 16` for `.movzx`).

| Probe (AT&T, strict-mode) | `L288-289` dispatch | `Scalar.lean` `Core.sem` | GNU `as --64` 2.44 |
|---|---|---|---|
| `movsxdl %eax, %rbx` | `finishScalar .movsx (some 4)` | `some` (L259–261: executes as `movslq`) | `rc=1`: invalid instruction suffix for `movsxd` |
| `movsxdq %eax, %rbx` | `finishScalar .movsx (some 8)` | `some` (L259–261: executes as `movslq`) | `rc=1`: invalid instruction suffix for `movsxd` |
| `movsxdw %ax, %rbx` | `finishScalar .movsx (some 2)` | `some` (L259–261: 16->64 sign-ext) | `rc=1`: invalid instruction suffix for `movsxd` |
| `movsxdb %al, %rbx` | `finishScalar .movsx (some 1)` | `some` (L259–261: 8->64 sign-ext) | `rc=1`: invalid instruction suffix for `movsxd` |
| `movsxq %eax, %rbx` | `finishScalar .movsx (some 8)` | `some` (L259–261: executes as `movslq`) | `rc=1`: invalid instruction suffix for `movsx` |
| `movsxl %ax, %ebx` | `finishScalar .movsx (some 4)` | `some` (L259–261: 16->32 sign-ext) | `rc=1`: operand size mismatch for `movsx` |
| `movzxq %al, %rax` | `finishScalar .movzx (some 8)` | `some` (L256–258: 8->64 zero-ext) | `rc=1`: invalid instruction suffix for `movzx` |
| `movzxl %al, %eax` | `finishScalar .movzx (some 4)` | `some` (L256–258: 8->32 zero-ext) | `rc=1`: invalid instruction suffix for `movzx` |
| Controls (3): `movslq %eax, %rbx`, `movzbl %al, %eax`, `movzxb %al, %rax` | `L282-286` / `L288-289` | `some` | `rc=0` (all 3 accepted; legacy GAS `movzxb` excluded from negative set) |

---

### 4. Byte-Level Proofs vs Standalone Text Verification

In `notes/000015-processor-model/lean/Isa/X86/Decode/Words.lean` (blob `fe26db5642f483e771f878ca27f32c5a1a7428e4`), the byte decoder never sets `MemOp.bcast := true` on any scalar memory operand (`L46–66, L82–87`), decodes `0xB8+rd` (`L61–63`) exclusively as register destination + immediate, and decodes `movzx`/`movsx` (`L64–66`) and `movsxd` (`Decode/Rare.lean:37–39`) directly from valid machine-code opcodes. Because note `000002` byte-level proofs check assembled machine code via `Link.lean` and `Decode.lean`, where GNU `as` 2.44 rejects all 30 novel negative probes, zero shipped note `000002` byte-level proofs are invalidated. The discrepancy affects standalone assembly text verification under `000015-processor-model/SOUNDNESS.md` T6/T5.

See `findings/FND-332083/evidence/gnu-as-scalar-probes.txt` for the verbatim offline GNU `as --64` 2.44 output across all 41 negative probes (30 novel + 1 mutually rejected boundary + 10 prior-work confirmations) and 9 positive controls.
