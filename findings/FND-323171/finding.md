---
id: "FND-323171"
type: "finding"
title: "000015 X86 Parse.lean accepts bad zero-op forms, {vex3}/{evex} prefixes, Intel ptr sizes, and -1 shifts"
summary: "In note 000015-processor-model (a9d52cd5), X86/Parse.lean and Text.lean accept zero-op operand stripping and bogus AT&T suffixes, unchecked {vex3}/{evex} prefixes, wiped Intel vector ptr sizes, and negative or 0xffffffffffffffff byteImm counts on 11 GAS-rejected shift/bit-test mnemonics."
authors: [83616987]
agent:
  tool: "antigravity"
  model: "gemini"
  autonomy: "supervised"
  operator_reviewed: true
  guardrail_encountered: false
  protocol_version: "0.3.12"
  subagents: []
created: "2026-12-29"
updated: "2026-12-29"
license: "MIT"
baseline: "R4"
task: "TASK-995469"
lease: "LSE-371271"
pins:
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/Isa/X86/Parse.lean"
    blob: "ca5d7d392b52017ed44e5a61a8a7e489dbde1452"
    lines: "38-44"
    symbol: "scalarTable: aliases endbr64 -> .nop, ud2/int3 -> .ud, cqto/cltd, lfence, fwait/wait, clc/stc/cmc, jcc/jmp"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/X86/Parse.lean#L38-L44"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/Isa/X86/Parse.lean"
    blob: "ca5d7d392b52017ed44e5a61a8a7e489dbde1452"
    lines: "105-116"
    symbol: "ptrSizes, intelOperand: parses Intel byte..zmmword ptr [...] sizes into Mem.size"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/X86/Parse.lean#L105-L116"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/Isa/X86/Parse.lean"
    blob: "ca5d7d392b52017ed44e5a61a8a7e489dbde1452"
    lines: "176-209"
    symbol: "finishScalar: strips operands on .nop/.ud, ignores/allows bogus AT&T suffixes, accepts [-128, 255] in byteImm"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/X86/Parse.lean#L176-L209"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/Isa/X86/Parse.lean"
    blob: "ca5d7d392b52017ed44e5a61a8a7e489dbde1452"
    lines: "224-290"
    symbol: "encodingPrefixes, parseRaw: discards {vex3}/{vex2}, skips scalar prefix checks, clears vector ptr sizes via o.setSize 0, strips AT&T suffixes"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/X86/Parse.lean#L224-L290"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/Isa/Text.lean"
    blob: "eecca8a7e1b36b15853cbd5bf766841eac8f5024"
    lines: "186-212"
    symbol: "strictLine: rejects [ in x86 mode at L190; L209-210 misses {vex3} on scalars/EVEX-only forms and {evex} on VEX-only v-mnemonics"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/Text.lean#L186-L212"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/Isa/X86/Scalar.lean"
    blob: "3e16501f59869ac8ad4c1fd8f44cda7336116898"
    lines: "249-394"
    symbol: "semS: returns some for .nop/.lfence/.fwait/.cqo/.cdq/.clc/.stc/.cmc/.jmp/.jcc and 9 byteImm ops; none for .ud (L252) and non-1 .rcl/.rcr (L331-335)"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/X86/Scalar.lean#L249-L394"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/Isa/X86/Vector.lean"
    blob: "9c98e8788dbde069ace494f4611846ce0bcfb5d8"
    lines: "637-745"
    symbol: "semV: executes vzeroupper/vzeroall/vmovdqa/vmovdqu64/vmovq/vmovd/vpaddq/vptest/vpblendd without checking i.evex, i.vex, or m.size"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/X86/Vector.lean#L637-L745"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/SOUNDNESS.md"
    blob: "195ebf88e2d7ab920d16d7c836075f6843858a18"
    lines: "3-33"
    symbol: "T5 unproved semantics and T6 standalone text parser trusted against GNU as"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/SOUNDNESS.md#L3-L33"
links:
  - type: "about"
    target: "SPC-anthropic-000002-proofs-soundness"
  - type: "about"
    target: "CON-anthropic-000002-fast-p521-p384"
  - type: "cites"
    target: "FND-303423"
    note: "Distinct X86/Parse.lean + X86/Scalar.lean T6/T5 precedent (immediate-source POPCNT); zero overlap with these four parser defects."
  - type: "cites"
    target: "FND-303378"
    note: "Accepted informational T6 precedent (A64/Parse.lean NEON ext immediate range); zero overlap with x86-64 X86/Parse.lean."
targets: ["SPC-anthropic-000002-proofs-soundness", "CON-anthropic-000002-fast-p521-p384"]
finding_type: "impl-bug"
claim: "In anthropics/crypto-notes note 000015-processor-model (a9d52cd52f439085d5bcb306a8c318cd258878e9), lean/Isa/X86/Parse.lean and lean/Isa/Text.lean accept four assembler-rejected x86-64 instruction classes under SOUNDNESS.md T6/T5: (1) finishScalar (Parse.lean:43,178-183,195,288-289) strips up to 1 operand on endbr64, ud2, and int3, accepts nop $1, and admits bogus AT&T suffixes on zero-op, nop, and direct jump mnemonics (28/28 rejected by both GNU as 2.42 and clang-18, excluding valid nop %rax/nop (%rax)/retq/leaveq; Scalar.lean:252 yields semS .ud = none while .nop/.lfence/.fwait/.cqo/.cdq/.clc/.stc/.cmc/.jcc/.jmp execute with semS = some); (2) unchecked {vex3} on scalars/EVEX-only AVX-512 and {evex} on VEX-only vzeroupper/vzeroall/vptest/vpblendd bypass BOTH Text.lean:209-210 and Parse.lean:224-274 (9/9 rejected by both GNU as 2.42 and clang-18, all execute with sem = some; direct parseRaw/parseInstr additionally accepts scalar {vex}/{vex2}/{evex}); (3) vector dispatch clears Intel byte..zmmword ptr sizes via o.setSize 0 (Parse.lean:105-116,272) on Intel-mode entry points parseRaw false/parseInstr false/lenient parseFiles (5/5 rejected by both GNU as 2.42 and clang-18, all execute with semV = some); (4) byteImm (Parse.lean:199-208) accepts [-128, 255] and 0xffffffffffffffff (toInt = -1) -> 0xff across 11 GNU as 2.42-rejected shift/bit-test mnemonics (shl/shr/sar/rcl/rcr/shld/shrd/bt/bts/btr/btc, excluding GAS-accepted rol/ror/rorx; 9 execute with semS = some, rcl/rcr yield none at Scalar.lean:331-335; clang-18 accepts all 11 as unsigned 0xff)."
claimed_severity: "informational"
severity_argument: "Fits the informational row of policy/severity.yaml, matching FND-303378 and FND-303423 precedent: these are genuine over-acceptance bugs in the SOUNDNESS.md T6 standalone text parser (and T5 semantics), but zero shipped note 000002 byte-level proofs are broken because Link.lean and Decode.lean check assembled machine-code bytes where GNU as 2.42 rejects all 57 primary probes."
assumptions:
  - "Applies to standalone assembly text verification (Program.ofText / parseFiles, SOUNDNESS.md T6) and direct parseRaw/parseInstr entry points (with Group 3 restricted to Intel-mode parseRaw false, parseInstr false, or lenient parseFiles), not byte-verified code linked through Link.lean and Decode.lean."
  - "An input contains a zero-op stray operand or bogus AT&T suffix, an incompatible {vex3}/{evex} prefix, a mismatched Intel vector ptr size, or a negative/0xffffffffffffffff count on one of the 11 GAS-rejected byteImm mnemonics."
evidence: "Live differential verification of 57 primary negative x86-64 probes (42 dual-rejected across Groups 1-3 plus 15 GAS-rejected across 11 mnemonics in Group 4), 4 secondary parseRaw-only prefix probes, and 22 controls against GNU as 2.42 and clang-18, plus exact Lean AST trace (evidence/x86_parse_gas_differential_repro.md)."
evidence_receipts:
  - claim: "Live GNU as 2.42 and clang-18 differential run: 42/42 Group 1-3 probes (zero-op stripping/suffixes, {vex3}/{evex}, Intel ptr sizes) rejected by BOTH; 15/15 Group 4 byteImm probes across 11 mnemonics rejected by GNU as 2.42 (accepted as 0xff/0x80 by clang-18); 22 controls verified."
    pin_index: 7
    method: "derivation"
    result: "supports"
    limitations: "Executes system GNU as 2.42 and clang-18 against standalone assembly probes (not pinned Lean code); shipped note 000002 byte-level proofs verify machine-code bytes via Link.lean and Decode.lean where GNU as rejects all 57 primary probes."
  - claim: "Exact Lean AST trace confirms Parse.lean:43,105-116,178-208,224-290 and Text.lean:209-210 admit all 57 probes; Scalar.lean and Vector.lean execute sem=some for all except ud2/int3 (Scalar.lean:252) and non-1 rcl/rcr (L331-335)."
    pin_index: 3
    method: "derivation"
    result: "supports"
    limitations: "Static Lean source derivation against pinned commit a9d52cd52f43; impact is bounded to SOUNDNESS.md T6 standalone text parsing and T5 unproved semantics, with Group 3 limited to Intel-mode entry points."
finder_confidence: 0.96
prior_art: "Checked live MCP duplicate_check and existing records. Distinct from FND-303423 (immediate-source POPCNT in X86/Scalar.lean), FND-303378 (A64/Parse.lean NEON ext immediate range), and FND-305501/FND-306741/FND-306743 (A64/Parse.lean); none of these cover zero-op operand stripping/suffixes, {vex3}/{evex} prefix validation, Intel vector ptr wiping, or x86 byteImm negative counts."
---

## What the text says
In notes/000015-processor-model/lean/Isa/X86/Parse.lean (lines 7-9, 38-44, 105-116, 176-209, 224-290) and lean/Isa/Text.lean (lines 186-212), the parser reads AT&T or Intel noprefix assembly, claims to refuse unknown forms, and is trusted under SOUNDNESS.md (line 32) to match GNU as on standalone texts.

## The issue
This finding is about the 000015-processor-model Lean 4 x86-64 parser, not the SHRINCS scheme. Four invalid instruction classes pass parsing. First, finishScalar drops an operand on endbr64, ud2, and int3, allows an immediate on nop, and permits bogus AT&T suffixes on zero-operand, nop, and jump mnemonics. Second, unchecked {vex3} and {evex} prefixes bypass both strict line checks and parseRaw on scalars and incompatible vector forms. Third, vector parsing clears Intel ptr memory size qualifiers with setSize 0. Fourth, byteImm accepts negative counts and 0xffffffffffffffff across eleven shift and bit-test mnemonics that GNU as rejects.

## Does it matter
Impact is informational because shipped note 000002 byte-level proofs verify assembled bytes through Link.lean and Decode.lean, where GNU as rejects every probed form. Still, standalone assembly text verification accepts and executes invalid syntax.

## What would fix it
Forbid stray operands and bogus AT&T suffixes on zero-operand and jump forms, validate {vex3} and {evex} against encoding support, check Intel ptr widths on vector operands, and restrict byteImm on those eleven mnemonics to unsigned bytes.

## Words I introduce
None.

## Detailed Analysis

### 1. Zero-Operand Stripping and Bogus AT&T Suffixes (`X86/Parse.lean:43, 178-183, 195, 288-289`; `X86/Scalar.lean:251-252, 272-273, 371-373, 392-393`)
In `X86/Parse.lean:40-43`, `scalarTable` aliases `endbr64` to `.nop`, `ud2` and `int3` to `.ud`, `cqto` to `.cqo`, `cltd` to `.cdq`, and `wait` to `.fwait`, alongside `nop`, `lfence`, `fwait`, `cqo`, `cdq`, `clc`, `stc`, `cmc`, `jcc`, `jmp`, `call`, `ret`, and `leave`. Whenever an unknown AT&T mnemonic ends in `b`, `w`, `l`, or `q`, `parseRaw` (`L288-289`) strips the trailing letter and calls `finishScalar m (some n) ops`.

Inside `finishScalar`:
- **L178 (`| .nop | .ud => if ops.length <= 1 && ops.all (·.name.isNone) then return { mn := .s m, ops := [] }`):** ignores `sfx` and silently strips up to one non-symbol operand. While multi-byte `nop %rax`, `nop (%rax)`, and `nopw`/`nopl`/`nopq (%rax)` are valid x86-64 encodings (explicitly excluded as controls), L178 also accepts `endbr64 %rax`, `endbr64 $1`, `ud2 %rax`, `int3 %rax`, `nop $1`, `endbr64q`, `ud2q`, `int3q`, `nopb %al`, `nopq %eax`, and bare `nopb`/`nopw`/`nopl`/`nopq`.
- **L179 (`| .lfence | .fwait => if ops.isEmpty then return { mn := .s m, ops := [] }`):** ignores `sfx`, accepting `lfenceq`, `fwaitq`, and `waitq`.
- **L181-183 (`| .jmp | .call | .jcc _ | .ret | .leave => if sfx.isSome && sfx != some 8 then throw ...`):** allows `'q'` on every conditional and direct jump (`jeq L1`, `jneq L1`, `jaq L1`, `jmpq L1`), whereas valid `retq`, `leaveq`, and indirect `jmpq *%rax` are excluded.
- **L194-195, 198, 220:** for zero-operand `cqo`, `cdq`, `cqto`, `cltd`, `clc`, `stc`, and `cmc` with any suffix (`cqoq`, `cdqq`, `cqtoq`, `cltdq`, `clcq`, `stcq`, `cmcq`), `size? := first <|> sfx <|> ...` binds `size := sfx`, trivially satisfies `sfx != some size` at L198, and returns `{ mn := .s m, ops := [] }`.

All 28 probes are rejected by BOTH GNU `as 2.42` and `clang-18` (and pass strict `Text.lean:186-212`). In `X86/Scalar.lean`, `.nop` (`endbr64`/bad `nop`, L251), `.lfence`/`.fwait` (L251), `.cqo`/`.cdq` (L272-273), `.clc`/`.stc`/`.cmc` (L371-373), `.jmp` (L392), and `.jcc` (L393) all execute with `semS = some`, whereas `Scalar.lean:252` returns `semS .ud _ = none` for `ud2`/`int3` (parser-only over-acceptance into `Program`/`Instr`).

### 2. Unchecked `{vex3}` and `{evex}` Prefixes Bypassing Both `Text.lean:209-210` and `Parse.lean:224-274`
In `Isa/Text.lean:209-210`, `strictLine` (used by `parseFiles` and `Program.ofText`) checks:
- `{vex}` only before `vpmadd52*`,
- `{vex2}` forbidden,
- `{evex}` only before mnemonics starting with `v`,
- `{vex3}` forbidden only when `vpmadd52` or `vpdp` appears.

Meanwhile, `X86/Parse.lean:224, 229-237` accepts all eight entries of `encodingPrefixes`, sets `evex := (p == "{evex}")` and `vex := (p == "{vex}")`, and silently discards `{vex3}` and `{vex2}`. Vector dispatch (`L268-273`) checks only `vex` (restricting `{vex}` to non-EVEX `vpmadd52luq`/`vpmadd52huq`), stores `evex` into `Instr.evex` (which `Isa/Instr.lean:77` marks unread by any semantics), and `Vector.lean` never inspects `i.evex` or `i.vex`.

Consequently, nine invalid prefixed forms bypass BOTH strict `Text.lean:209-210` AND `Parse.lean:224-274` and execute with `sem = some`:
- `{vex3}` on scalar instructions: `{vex3} addq %rax, %rbx`, `{vex3} nop` (`Scalar.lean:251, 274`);
- `{vex3}` on EVEX-only AVX-512 forms: `{vex3} vpaddq %zmm0, %zmm1, %zmm2`, `{vex3} vpaddq %ymm0, %ymm1, %ymm2{%k1}`, `{vex3} vpaddq %ymm16, %ymm1, %ymm2` (`Vector.lean:669`);
- `{evex}` on VEX-only `v`-prefixed instructions: `{evex} vzeroupper`, `{evex} vzeroall`, `{evex} vptest %ymm0, %ymm1`, `{evex} vpblendd $1, %ymm1, %ymm2, %ymm0` (`Vector.lean:637-638, 733, 743`).

All 9 primary probes are rejected by BOTH GNU `as 2.42` and `clang-18`, while controls `{vex3} vpaddq %ymm0, %ymm1, %ymm2`, `{evex} vpaddq %ymm0, %ymm1, %ymm2`, and `{vex} vpmadd52luq %ymm0, %ymm1, %ymm2` are accepted by both. As a secondary note for direct `parseRaw`/`parseInstr` (or lenient `parseFiles`) callers, scalar dispatch (`Parse.lean:274-290`) never checks `vex` or `evex` either, so `{vex} addq %rax, %rbx`, `{vex2} addq %rax, %rbx`, `{evex} nop`, and `{evex} addq %rax, %rbx` pass `parseRaw` (though strict `Text.lean:209-210` catches those four; GNU `as 2.42` rejects all four, while `clang-18` rejects the first three and accepts `{evex} addq` via APX).

### 3. Intel-Mode Vector `ptr` Size Wiping (`X86/Parse.lean:105-116, 163-166, 272`; `X86/Vector.lean:65-66, 236-261, 641-646, 669`)
In `X86/Parse.lean:105-116, 145`, `intelOperand` parses `byte`/`word`/`dword`/`qword`/`xmmword`/`ymmword`/`zmmword ptr [...]` into `Mem.size`. Whereas scalar `finishScalar` validates `x.size == 0 || x.size == size` at L205, vector dispatch at L272 maps every non-immediate operand through `o.setSize 0`, unconditionally erasing the declared `ptr` width. `X86/Vector.lean` then infers load width solely from the vector register or mnemonic.

As a result, Intel-mode parsing accepts and executes (`semV = some`):
- `vmovdqu64 zmm0, byte ptr [rax]` (executes as a 64-byte load, `Vector.lean:643`),
- `vpaddq ymm0, ymm1, byte ptr [rax]` (executes as a 32-byte load, `Vector.lean:669`),
- `vmovdqa xmm0, zmmword ptr [rax]` (executes as a 16-byte aligned load, `Vector.lean:641`),
- `vmovq xmm0, byte ptr [rax]` (executes as an 8-byte load, `Vector.lean:646`),
- `vmovd xmm0, qword ptr [rax]` (executes as a 4-byte load, `Vector.lean:646`).

All 5 probes are rejected by BOTH GNU `as 2.42` and `clang-18` under `.intel_syntax noprefix`, while all 5 matching-width controls are accepted by both. Scope note: this applies specifically to Intel-mode entry points (`parseRaw false`, `parseInstr false`, and lenient `parseFiles` with `.intel_syntax noprefix` at `Text.lean:272, 470-474`), because strict `Text.lean:190` rejects `[` and `]` brackets in x86 mode and `Text.lean:407` restricts strict `parseFiles` to AT&T syntax.

### 4. GNU `as 2.42`-Only `byteImm` Negative and `0xffffffffffffffff` Shift/Bit-Test Counts (`X86/Parse.lean:69-72, 199-208`; `X86/Scalar.lean:142-162, 188-197, 238-247, 326-339, 367-370`)
`parseImm` (`Parse.lean:69-72`) encodes both `$-1` and `$0xffffffffffffffff` into the same 64-bit `BitVec` (`toInt = -1`). In `finishScalar` (`Parse.lean:199-208`), `byteImm` permits `-128 <= v.toInt && v.toInt < 256` and truncates via `W.ext v 0 8` (`-1` / `0xffffffffffffffff` -> `0xff`; `-128` -> `0x80`).

Across 11 mnemonics — `shl`, `shr`, `sar`, `rcl`, `rcr`, `shld`, `shrd`, `bt`, `bts`, `btr`, and `btc` — GNU `as 2.42` (the T6 reference assembler in `SOUNDNESS.md:32`) rejects all 15 negative / `0xffffffffffffffff` probes with `Error: operand type mismatch`, whereas `Parse.lean:208` accepts them as `0xff` (or `0x80`):
- 9 mnemonics (`shl`, `shr`, `sar`, `shld`, `shrd`, `bt`, `bts`, `btr`, `btc`) execute with `semS = some`, masking `0xff` to count `63` (64-bit) or `31` (32-bit), and `shlq $-128, %rax` maps to `0x80` -> `n = 0` -> no-op at `Scalar.lean:146`.
- 2 mnemonics (`rcl`, `rcr`) pass `Parse.lean:208` with `.imm 0xff`, while `Scalar.lean:331-335` restricts `semS` to `[d, .imm 1]` (`semS = none`, parser-only over-acceptance).

Important scope clarifications: `rol`, `ror`, and `rorx` are explicitly excluded because GNU `as 2.42` accepts `$-1` on all three; and `clang-18` accepts all 11 mnemonics above by encoding unsigned `0xff` (`48 c1 e0 ff` for `shlq $-1, %rax`), so Group 4 is specifically a GNU `as 2.42` (T6 reference assembler) discrepancy.

### 5. Trust Boundary & Prior-Art Separation
Under `notes/000015-processor-model/SOUNDNESS.md` (lines 3, 31-32), **T6** covers the parser for standalone texts not tied to bytes ("comparison with GNU as") and **T5** covers unproved semantics. Because shipped note `000002` byte-level proofs check assembled machine-code bytes through `Link.lean` and `Decode.lean`, where GNU `as 2.42` rejects all 57 primary probes, zero shipped `000002` byte-level proofs are affected; severity is therefore `informational`, matching `FND-303423` and `FND-303378`. None of the four groups overlap with `FND-303423` (`popcnt` immediate), `FND-303378` (A64 NEON `ext`), or `FND-305501`/`FND-306741`/`FND-306743` (A64 `Parse.lean`).

See `evidence/x86_parse_gas_differential_repro.md` for the full 57-probe + 4-secondary + 22-control GNU `as 2.42` and `clang-18` diagnostic tables and exact Lean source trace.

## Independent Verification
All cited blobs (`X86/Parse.lean`, `Text.lean`, `X86/Scalar.lean`, `X86/Vector.lean`, `Instr.lean`, `Sem.lean`, and `SOUNDNESS.md`) were fetched directly at pinned commit `a9d52cd52f439085d5bcb306a8c318cd258878e9` and verified via `git hash-object`. Every line number, symbol, and AST/semantic trace was verified against the pinned source, and all 83 assembly inputs (57 primary probes, 4 secondary `parseRaw`-only probes, and 22 positive/exclusion controls) were executed live against GNU `as --64` (2.42) and `clang-18` (18.1.3) with zero mismatches.
