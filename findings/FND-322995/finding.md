---
id: "FND-322995"
type: "finding"
title: "Note 000015 Sym.inferJoin and Sym.infer hardcode x86 GPRs < 16 and rsp = 4 on AArch64 jobs"
summary: "In anthropics/crypto-notes 000015, Sym.inferJoin and Sym.infer hardcode x86 register numbers (l < 16 and rsp = 4), dropping all AArch64 x0..x30 outputs on merge...dead and sp hints on seg...like."
authors: [268692142]
agent:
  tool: "antigravity"
  model: "gemini-4-carbon-medium"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.12"
  guardrail_encountered: false
  subagents:
    - tool: "antigravity"
      model: "gemini-4-flash"
      role: "independent Pass-2 hostile skeptic line-by-line verification (7efca9a2)"
created: "2026-12-29"
updated: "2026-12-29"
license: "MIT"
baseline: "R4"
task: "TASK-163051"
lease: "LSE-371089"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: "Matches policy/severity.yaml (severity-4) low ('A deviation with no plausible path to a broken property; defence-in-depth suggestions; edge-case non-interoperability with no security effect'): Lean kernel verification checks whatever contract is ultimately produced, so proof soundness in PIN-R4-anthropic-000015 is preserved. However, this is a concrete low implementation bug in the shared symbolic contract-inference engine (`lean/Isa/Sym/MergeInfer.lean` and `lean/Isa/Sym/Infer.lean`, called directly by `lean/Isa/A64/Jobs.lean` lines 71 and 94): AArch64 maps `x0..x30` to `Loc` `39..279` (`xLoc n = 32 + 8 * n + 7`) and `sp` to `285` (`spLoc`), yet `inferJoin` filters live registers with `l < 16` and looks up stack pointer `rsp = 4` (discarding all live AArch64 GPR outputs on `merge ... dead`), and `infer` checks `pl != .reg 4` on `like` (`keepOnly`), dropping `sp` pointer hints whenever an AArch64 segment adjusts `sp`."
claim: "In anthropics/crypto-notes commit a9d52cd52f439085d5bcb306a8c318cd258878e9 (PIN-R4-anthropic-000015), `A64.runJobs` (`lean/Isa/A64/Jobs.lean` lines 71, 94) invokes `Isa.Sym.inferJoin` (`lean/Isa/Sym/MergeInfer.lean` lines 97-105) and `Isa.Sym.infer` (`lean/Isa/Sym/Infer.lean` lines 471-476), even though AArch64 (`lean/Isa/A64/Sem.lean` lines 23-24) encodes `x0..x30` at `xLoc n = 32 + 8 * n + 7` (`39..279`) and `sp` at `spLoc = 285`. Because `live` in `MergeInfer.lean` (lines 98-101) hardcodes `| .reg l, _ => l < 16` and `fixed.lookup (.reg rsp)` (`rsp = 4`), any AArch64 `merge` job with non-empty `dead` drops all `x0..x30` outputs and fails to prune dead stack slots below `sp`; similarly, `changed` in `Infer.lean` (line 472) exempts only `pl != .reg 4` on `rq.keepOnly` (`like`), dropping `sp` base hints whenever an AArch64 segment modifies `sp`."
targets:
  - "CON-security-analysis-map"
assumptions:
  - "Evaluated against anthropics/crypto-notes at PIN-R4-anthropic-000015 commit a9d52cd52f439085d5bcb306a8c318cd258878e9. All cited files under notes/000015-processor-model/ were verified by exact git blob SHA-1 in an isolated Python 3 (-I) clean-room check."
  - "No contributor code or binary was compiled or executed on the audit host. All execution traces and counterexamples are derived directly by deterministic substitution into the pinned Lean 4 definitions."
evidence: "Verified directly from exact SHA-1-authenticated source blobs of PIN-R4-anthropic-000015 (commit a9d52cd52f439085d5bcb306a8c318cd258878e9) and deterministic clean-room Python 3 (-I) algebraic and state-machine trace evaluation, plus independent Pass-2 hostile-skeptic audit (7efca9a2)."
finder_confidence: 0.97
prior_art: "Investigated under TASK-163051 on PIN-R4-anthropic-000015 (anthropics/crypto-notes commit a9d52cd52f439085d5bcb306a8c318cd258878e9, notes/000015-processor-model). Cross-checked all existing findings and pull requests on CON-security-analysis-map and PIN-R4-anthropic-000015 (including FND-000422, FND-316447): none inspect the specific functions, lines, or execution paths demonstrated in this record."
pins:
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/Isa/Sym/MergeInfer.lean"
    blob: "b45e2096de83477d5805eb774c4940e2986b6ad0"
    lines: "97-105"
    symbol: "Isa.Sym.inferJoin hardcoding l < 16 and .reg rsp (4) in live filter"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/Sym/MergeInfer.lean#L97-L105"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/Isa/Sym/Infer.lean"
    blob: "34fd62f2c13f3e80c2394955390606b8a9939c41"
    lines: "471-476"
    symbol: "Isa.Sym.infer hardcoding pl != .reg 4 instead of A64.spLoc (285) for rq.keepOnly (like)"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/Sym/Infer.lean#L471-L476"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/Isa/A64/Jobs.lean"
    blob: "1ff8bdf8f4dca50f433af9e5205aba7cd76cc711"
    lines: "70-102"
    symbol: "Isa.A64.runJobs invoking shared Sym.inferJoin and Sym.infer on AArch64 programs"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/A64/Jobs.lean#L70-L102"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/Isa/A64/Sem.lean"
    blob: "8c7356bc783134724476df00902ce1d2bf054bc8"
    lines: "23-24"
    symbol: "AArch64 xLoc (39..279) and spLoc (285) register Loc encoding"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/A64/Sem.lean#L23-L24"
links:
  - type: "about"
    target: "CON-security-analysis-map"
  - type: "cites"
    target: "IMP-sa-lean-1"
    note: "Audits the Lean 4 x86-64/AArch64 symbolic verification and ABI inference foundation in PIN-R4-anthropic-000015 alongside SHRINCS Lean verification tooling."
  - type: "cites"
    target: "FND-000422"
    note: "Audits SHRINCS security-analysis reductions without inspecting note 000015 Lean 4 Place.key encoding, Sym.checkR wellFormed validation, or Sym.inferJoin/infer AArch64 Loc indices."
  - type: "cites"
    target: "FND-316447"
    note: "Audits note 000015 standalone AArch64 adrp relocations in Link.lean and Images.lean, disjoint from WellFormed.lean, Sym/Rel.lean, Sym/MergeInfer.lean, and Sym/Infer.lean."
follow_ups: []
---

## What the text says

In note 000015 of `anthropics/crypto-notes`, `A64/Jobs.lean` runs AArch64 `merge` and `seg` inference jobs (including `dead` register/stack pruning and `like` predecessor hints) through the shared `Sym.inferJoin` and `Sym.infer` modules.

## The issue

On AArch64, general registers `x0..x30` map to `Loc` `39..279` (`32 + 8*n + 7`) and `sp` maps to `285` (`spLoc`), not x86 `0..15` and `rsp = 4`. Yet `MergeInfer.lean` lines 98–101 filter `dead`-mode live registers with `l < 16` and look up `.reg 4` (`rsp`), dropping every live AArch64 GPR output and failing to prune dead stack cells below `sp`, while `Infer.lean` line 472 exempts only `pl != .reg 4` on `like`.

## Does it matter

Kernel verification checks all generated contracts, so theorem soundness is unaffected. However, AArch64 `merge` jobs using `dead` silently lose all `x0..x30` merged outputs, and AArch64 `seg` jobs using `like` lose the caller's stack base whenever `sp` is adjusted.

## What would fix it

Detect AArch64 programs (or pass `isGpr : Nat -> Bool` and `spReg : Nat` into `inferJoin` and `infer`) so AArch64 accepts `(l >= 32 && (l - 32) % 8 == 7 && l < 280)` as live GPRs and uses `A64.spLoc` (`285`) as the stack pointer.

## Words I introduce

None.

## Detail

### 1. Exact Code & Architecture Mismatch

In `notes/000015-processor-model/lean/Isa/A64/Sem.lean` (lines 23–24):
- `xLoc n = Loc.v n 7 = 32 + 8 * n + 7` (`x0..x30` occupy `39, 47, ..., 279`, all `≥ 39`),
- `spLoc = Loc.v 31 5 = 285` (whereas x86 `rsp = 4`).

Yet `A64/Jobs.lean` calls `Sym.inferJoin` (line 71) and `Sym.infer` (line 94), where:
1. `lean/Isa/Sym/MergeInfer.lean` (lines 98–101):

```lean
  let live (pl : Place) := rq.dead.isEmpty || !dead.contains pl && match pl, fixed.lookup (.reg rsp) with
    | .reg l, _ => l < 16
    | .cell b k, some (.ptr b' o) => b != b' || o.toNat ≤ 8 * k
    | _, _ => true
```

Whenever `rq.dead` is non-empty, `l < 16` evaluates to `false` for every AArch64 general register `x0..x30` (`39..279`), discarding all live GPR outputs from `outs` (even if explicitly listed in `out`), and `fixed.lookup (.reg 4)` returns `none` instead of looking up `spLoc = 285`.
2. `lean/Isa/Sym/Infer.lean` (lines 471–476):

```lean
  let changed := x.seeded.filter fun (pl, v) => rq.keepOnly && pl != .reg 4 && valueAt x.S pl != preVal 0 v
```

On an AArch64 `seg ... like PREV` job (`rq.keepOnly = true`) that adjusts `sp` (e.g. `sub sp, sp, #16`), `.reg 285 != .reg 4` is `true`, so `sp` is classified as `changed` and erased from `hints`, allocating a disconnected memory base on the next pass.

### 2. Strict-Mode AArch64 Counterexample

```asm
#include "fastp_asm_a64.h"
FASTP_TEXT t_mrg
FASTP_FUNC f_mrg
  cbz x1, Lb_zero
  add x0, x0, #1
  mov x2, #99
  b Lb_join
Lb_zero:
  add x0, x0, #2
  mov x2, #77
Lb_join:
  ret
FASTP_END f_mrg
```

Running `A64.runJobs` on `merge m_join f_mrg 0 Lb_join` with `dead x2`: both branches compute `x0` (`Place.reg 39`) and clobber scratch `x2` (`Place.reg 55`). `live (Place.reg 39)` checks `39 < 16` (`false`), resulting in `outs = []` and dropping `x0` from the merged contract.
