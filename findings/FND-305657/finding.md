---
id: "FND-305657"
type: "finding"
title: "A64 CrossCheck 12 SplitMix64 states never hit zero for cbz/cbnz or valid msr fpcr"
summary: "In note 000015-processor-model A64/CrossCheck.lean (L54-82), all 12 fixed SplitMix64 states yield 0/31 zero GPRs (cbz matches nop, cbnz matches b) and 0/31 valid msr fpcr inputs (vacuous none/none agreement at L79), while 14/31 GPRs never satisfy msr fpsr."
authors: [83616987]
agent:
  tool: "antigravity"
  model: "gemini"
  autonomy: "supervised"
  operator_reviewed: true
  guardrail_encountered: false
  protocol_version: "0.3.12"
created: "2026-12-28"
updated: "2026-12-28"
license: "MIT"
baseline: "R4"
task: "TASK-994460"
lease: "LSE-351632"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: "Fits low in policy/severity.yaml: a concrete test-oracle coverage defect in the AArch64 assembly cross-checker (A64/CrossCheck.lean:12-13 explicitly states it is a test, not part of any formal Lean proof), while difftest64 (test/a64/run.c:27) separately tests zero via edge() and tbz/tbnz/b.cc remain covered."
claim: >-
  In anthropics/crypto-notes note 000015-processor-model (a9d52cd52f439085d5bcb306a8c318cd258878e9),
  lean/Isa/A64/CrossCheck.lean agree (L54-82) checks instruction equivalence on 12 fixed SplitMix64
  states (stateOf seed rip for seed in 0..11) and accepts | none, none => true (L79). Evaluating
  mix(seed, xLoc n) with xLoc n = 32 + 8*n + 7 (A64/Sem.lean:23) across all 12 seeds and all 31
  GPRs (x0..x30) yields 0/31 registers ever equal to 0 (64-bit or 32-bit), 0/31 registers ever
  satisfying msr fpcr require (a & ~0x07c00000) == 0 (A64/Sem.lean:898), and 14/31 registers never
  satisfying msr fpsr require a.ext 28 4 == 0 (A64/Sem.lean:900). Consequently, cbz agrees with nop,
  cbnz agrees with b, and msr fpcr, x1 (hand.txt:420) agrees vacuously on none/none.
assumptions:
  - "Assembly parser validation relies on A64/CrossCheck.lean (xcheck64) to catch misparsed cbz, cbnz, msr fpcr, or msr fpsr instructions."
evidence: "Exact Python evaluation of mix(seed, 32 + 8*n + 7) across seeds 0..11 and all 31 GPRs against A64/CrossCheck.lean L54-82 and A64/Sem.lean L23, L857-862, L898-900."
evidence_receipts:
  - claim: "Exact SplitMix64 evaluation of mix(seed, 32+8*n+7) over seeds 0..11 and x0..x30 yields 0/31 64-bit zeros, 0/31 32-bit zeros, 0/31 msr fpcr valid inputs ((a & ~0x07c00000)==0), and 14/31 GPRs never passing msr fpsr (a.ext 28 4 == 0)."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Direct exact integer evaluation of the SplitMix64 formula from A64/CrossCheck.lean:54-66 and require predicates from A64/Sem.lean:898-900; does not break any formal Lean proof."
finder_confidence: 0.99
prior_art: "Checked live MCP duplicate_check and GitHub PR search (0 overlaps). Distinct from FND-304281 (A64/CrossCheck.lean PF_W and nm symbol type omissions) and FND-296434 (A64/Sem.lean FPSR on SVE2 sqrdmulh)."
targets: ["SPC-anthropic-000002-proofs-soundness", "CON-anthropic-000002-fast-p521-p384", "PIN-R4-anthropic-000015"]
pins:
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/Isa/A64/CrossCheck.lean"
    blob: "8207a406a312240d3ab9f4842da8e529f1f411f6"
    lines: "54-82"
    symbol: "mix, stateOf, agree"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/A64/CrossCheck.lean#L54-L82"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/Isa/A64/Sem.lean"
    blob: "8c7356bc783134724476df00902ce1d2bf054bc8"
    lines: "23-31"
    symbol: "xLoc, spLoc, fpsrLoc, fpcrLoc"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/A64/Sem.lean#L23-L31"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/Isa/A64/Sem.lean"
    blob: "8c7356bc783134724476df00902ce1d2bf054bc8"
    lines: "857-900"
    symbol: "cbz, msr fpcr, msr fpsr"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/A64/Sem.lean#L857-L900"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/test/a64/hand.txt"
    blob: "12addd0cfed7277c538b3a99be169100898f2d58"
    lines: "419-420"
    symbol: "msr fpcr, x1"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/test/a64/hand.txt#L419-L420"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/test/a64/run.c"
    blob: "8becbe4e4650b824c8cbc840a8b8ba69f94900b1"
    lines: "26-28"
    symbol: "edge() zero-value test contrast"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/test/a64/run.c#L26-L28"
links:
  - type: "about"
    target: "SPC-anthropic-000002-proofs-soundness"
  - type: "about"
    target: "CON-anthropic-000002-fast-p521-p384"
  - type: "cites"
    target: "FND-304281"
  - type: "cites"
    target: "FND-296434"
---

## What the text says

In `notes/000015-processor-model/lean/Isa/A64/CrossCheck.lean` (lines 54–82), `agree` checks that a parsed instruction matches its disassembled instruction on 12 fixed random states (`stateOf seed rip` for `seed` in `0..11`). Line 79 accepts two faulting steps (`| none, none => true`) as agreeing.

## The issue

This issue is in the AArch64 cross-check test harness of note `000015-processor-model`, not in the SHRINCS scheme itself. Because `stateOf` fills `x0` through `x30` straight from `mix seed l` (lines 60–66), none of the 12 states ever sets any of the 31 general registers to zero (64-bit or 32-bit), and none ever sets a valid `FPCR` value satisfying `(a & ~0x07c00000) == 0` (`A64/Sem.lean`, line 898). Fourteen of the 31 registers also never satisfy `msr fpsr`'s guard (line 900). Thus `cbz` agrees with `nop`, `cbnz` agrees with `b`, and `msr fpcr` faults on all 12 states and passes vacuously at line 79.

## Does it matter

Impact is low: line 12–13 notes this is a test, not part of any proof, and `test/a64/run.c` (line 27) tests zero separately via `edge()`. Still, `xcheck64` cannot distinguish `cbz` from `nop`, `cbnz` from `b`, or mismatched `msr fpcr` operands (`used.txt`, lines 364–367; `hand.txt`, line 420).

## What would fix it

Add edge states to `stateOf` (an all-zero register state and an `FPCR`-masked state) and require at least one non-faulting step in `agree`.

## Words I introduce

None.

---

## Detailed Technical Evidence

For general register `n` in `0..30`, `xLoc n = Loc.v n 7 = 32 + 8*n + 7`, so `(l - 32) % 8 == 7`. Across all `12 * 31 = 372` `(seed, reg)` pairs:
- **64-bit zero hits (`v == 0`):** `0/31` (`x1` minimum is `0x0b41b6157218097c`).
- **32-bit zero hits (`(v & 0xffffffff) == 0`):** `0/31`.
- **`msr fpcr` `require` hits (`(v & ~0x07c00000) == 0`, `A64/Sem.lean:898`):** `0/31` — every `msr fpcr, xN` (including `msr fpcr, x1` at `test/a64/hand.txt:420`) returns `none` on all 12 seeds and vacuously passes line 79.
- **`msr fpsr` `require` misses (`((v >> 28) & 0xf) != 0` on all 12 seeds, `A64/Sem.lean:900`):** `14/31` registers (`x2, x3, x6, x10, x11, x16, x18, x21, x22, x25, x26, x27, x29, x30`).

## Reproduction Script

```python
M64 = (1 << 64) - 1

def mix(s, i):
    z = (s * 0x9e3779b97f4a7c15 + i * 0xbf58476d1ce4e5b9 + 0x94d049bb133111eb) & M64
    z = ((z ^ (z >> 30)) * 0xbf58476d1ce4e5b9) & M64
    z = ((z ^ (z >> 27)) * 0x94d049bb133111eb) & M64
    return (z ^ (z >> 31)) & M64

z64, z32, fpcr_ok, fpsr_never = [], [], [], []
for n in range(31):
    loc = 32 + 8 * n + 7
    vals = [mix(seed, loc) for seed in range(12)]
    if any(v == 0 for v in vals): z64.append(n)
    if any((v & 0xffffffff) == 0 for v in vals): z32.append(n)
    if any((v & (~0x07c00000 & M64)) == 0 for v in vals): fpcr_ok.append(n)
    if not any(((v >> 28) & 0xf) == 0 for v in vals): fpsr_never.append(n)

assert len(z64) == 0 and len(z32) == 0 and len(fpcr_ok) == 0 and len(fpsr_never) == 14
print(f"z64={len(z64)}/31 z32={len(z32)}/31 fpcr_ok={len(fpcr_ok)}/31 fpsr_never={len(fpsr_never)}/31 {fpsr_never}")
```
