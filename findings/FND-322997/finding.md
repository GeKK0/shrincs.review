---
id: "FND-322997"
type: "finding"
title: "Note 000015 Observer Shows.urshr and Shows.dot leak unread upper 64-bit lane on 64-bit NEON"
summary: "In anthropics/crypto-notes 000015, Observer.Shows.urshr and Shows.dot unconditionally leak Loc.v _ 1 even on 64-bit NEON arrangements and indexed .4b[0..1] forms that read only lane 0."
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
task: "TASK-163070"
lease: "LSE-371091"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: "Matches policy/severity.yaml (severity-4) low ('A deviation with no plausible path to a broken property; defence-in-depth suggestions; edge-case non-interoperability with no security effect'): over-approximating leaked lanes in `Observer.standard` makes the constant-time checker stricter rather than weaker, so no secret-leaking routine can be falsely accepted in PIN-R4-anthropic-000015. However, it is a concrete low implementation bug in `lean/Isa/Observer.lean` (lines 91-100): unlike `Shows.vectorMul` and `Shows.fmov` (which restrict observations to the active operand width), `Shows.urshr` and `Shows.dot` ignore the 64-bit vs 128-bit arrangement and `.4b[i]` index, unconditionally emitting `A64.lane _ 1` (`Loc.v _ 1`) into `μ.leaks` and causing `Sym.check` (`doLeaks` / `Job.finish`) to abort on `.poison` or falsely fail constant-time checks when the unread upper 64-bit lane holds uninitialized or secret data."
claim: "In anthropics/crypto-notes commit a9d52cd52f439085d5bcb306a8c318cd258878e9 (PIN-R4-anthropic-000015), `Isa.Shows.urshr` (`lean/Isa/Observer.lean` lines 91-94) unconditionally emits `[A64.lane n 0, A64.lane n 1]` and `Isa.Shows.dot` (lines 97-100) unconditionally emits `[A64.lane n 0, A64.lane n 1, A64.lane m 0, A64.lane m 1]` under `Observer.standard` (lines 137-138). However, in `lean/Isa/A64/Sem.lean`, 64-bit NEON `urshr` (`r.bits == 64`, lines 382-398) reads only `lane n 0`, 64-bit `udot`/`sdot` (`q == false`, lines 1025-1029) reads only `lane n 0` and `lane m 0`, and 128-bit indexed `udot`/`sdot` (`.dot _ true _ n m (some i)` with `i ∈ {0, 1}`) reads only `lane m 0` (`bytes 0..7`); leaking unread `Loc.v _ 1` causes `doLeaks` (`lean/Isa/Sym/Exec.lean` lines 364-367) to fail on `.poison` or `Job.finish` (line 926) to reject secret upper lanes."
targets:
  - "SPC-anthropic-000011-proposal"
assumptions:
  - "Evaluated against anthropics/crypto-notes at PIN-R4-anthropic-000015 commit a9d52cd52f439085d5bcb306a8c318cd258878e9. All cited files under notes/000015-processor-model/ were verified by exact git blob SHA-1 in an isolated Python 3 (-I) clean-room check."
  - "No contributor code or binary was compiled or executed on the audit host. All execution traces and counterexamples are derived directly by deterministic substitution into the pinned Lean 4 definitions."
evidence: "Verified directly from exact SHA-1-authenticated source blobs of PIN-R4-anthropic-000015 (commit a9d52cd52f439085d5bcb306a8c318cd258878e9) and deterministic clean-room Python 3 (-I) algebraic and state-machine trace evaluation, plus independent Pass-2 hostile-skeptic audit (7efca9a2)."
finder_confidence: 0.97
prior_art: "Investigated under TASK-163070 on PIN-R4-anthropic-000015 (anthropics/crypto-notes commit a9d52cd52f439085d5bcb306a8c318cd258878e9, notes/000015-processor-model). Cross-checked all existing findings and pull requests on SPC-anthropic-000011-proposal and PIN-R4-anthropic-000015 (including FND-183805, FND-303423): none inspect the specific functions, lines, or execution paths demonstrated in this record."
pins:
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/Isa/Observer.lean"
    blob: "0ad99e899eba8195b03bc44ae5e52c8262e0e49a"
    lines: "91-101"
    symbol: "Shows.urshr and Shows.dot unconditionally leaking upper 64-bit lane 1"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/Observer.lean#L91-L101"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/Isa/Observer.lean"
    blob: "0ad99e899eba8195b03bc44ae5e52c8262e0e49a"
    lines: "134-140"
    symbol: "Observer.standard enabling .urshr and .dot leakage rules"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/Observer.lean#L134-L140"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/Isa/A64/Sem.lean"
    blob: "8c7356bc783134724476df00902ce1d2bf054bc8"
    lines: "382-398"
    symbol: "AArch64 .vshift .urshr reading only r.bits (lane 0 when r.bits == 64)"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/A64/Sem.lean#L382-L398"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/Isa/A64/Sem.lean"
    blob: "8c7356bc783134724476df00902ce1d2bf054bc8"
    lines: "1025-1029"
    symbol: "AArch64 .dot reading only bytes 0..7 when q == false or i in {0, 1}"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/A64/Sem.lean#L1025-L1029"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/Isa/Sym/Exec.lean"
    blob: "3e0759a9a316a94d36f54fa4f3a729e1a5f4c572"
    lines: "364-367"
    symbol: "doLeaks aborting on .poison or recording leaked atoms in S.leaks"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/Sym/Exec.lean#L364-L367"
links:
  - type: "about"
    target: "SPC-anthropic-000011-proposal"
  - type: "cites"
    target: "IMP-sa-lean-1"
    note: "Audits the Lean 4 x86-64/AArch64 symbolic verification and ABI inference foundation in PIN-R4-anthropic-000015 alongside SHRINCS Lean verification tooling."
  - type: "cites"
    target: "FND-183805"
    note: "Audits note 000011 upgrade proposal parameters without inspecting note 000015 X86.finishScalar AT&T suffix checks or Observer.Shows.urshr/dot lane observations."
  - type: "cites"
    target: "FND-303423"
    note: "Audits immediate-source POPCNT in X86/Scalar.lean, disjoint from X86.finishScalar AT&T size suffixes (.lea, .jcc, .nop/.ud, .lfence, .cqo) and Observer.Shows.urshr/dot."
follow_ups: []
---

## What the text says

In note 000015 of `anthropics/crypto-notes`, `Observer.lean` defines operand-value leakage rules under `Observer.standard` (including `Shows.urshr` and `Shows.dot` for AArch64 data-dependent timing rules), restricting other width-parameterized rules like `Shows.vectorMul` and `Shows.fmov` to the lanes actually read.

## The issue

`Shows.urshr` (lines 91–94) and `Shows.dot` (lines 97–100) ignore the NEON arrangement width (`r.bits == 64` vs `128` / `q == false` vs `true`) and indexed element selector (`i : Option Nat`), unconditionally emitting the upper 64-bit lane `A64.lane _ 1` (`Loc.v _ 1`) even on 64-bit `urshr v0.8b, v1.8b, #1`, 64-bit `udot v0.2s, v1.8b, v2.8b`, and indexed `udot v0.4s, v1.16b, v2.4b[0]`.

## Does it matter

Over-approximating leaks cannot accept a non-constant-time program, so security soundness holds. However, `doLeaks` and `Job.finish` in `Sym/Exec.lean` falsely abort (when `Loc.v _ 1` is uninitialized `.poison`) or report spurious secret leaks when `Loc.v _ 1` holds unrelated secret data untouched by the 64-bit operation.

## What would fix it

Emit `A64.lane n 1` in `Shows.urshr` only when `r.bits == 128`, and in `Shows.dot` emit `A64.lane n 1` only when `q == true` and emit only the accessed 32-bit element `(A64.lane m (k / 2)).ext ((k % 2) * 32) 32` when `i = some k` (or `lane m 1` only when `q == true && i.isNone`).

## Words I introduce

None.

## Detail

### 1. Exact Code Comparison (`Observer.lean` vs `A64/Sem.lean`)

In `notes/000015-processor-model/lean/Isa/Observer.lean` (lines 91–100):

```lean
def urshr : List E :=
  match i.mn with
  | .a (.vshift .urshr _ _ _ n _) => [A64.lane n 0, A64.lane n 1]
  | _ => []

def dot : List E :=
  match i.mn with
  | .a (.dot _ _ _ n m _) => [A64.lane n 0, A64.lane n 1, A64.lane m 0, A64.lane m 1]
  | _ => []
```

Compare `notes/000015-processor-model/lean/Isa/A64/Sem.lean`:
- Lines 382–398 (`.vshift .urshr false r d n k` with 64-bit `r ∈ {⟨8, 8⟩, ⟨16, 4⟩, ⟨32, 2⟩}`): `vwrite r d` evaluates only `l = 0` (`l * 64 < 64`), reading solely `lane n 0` (`Loc.v n 0`).
- Lines 1025–1029 (`.dot signed q d n m i`):
  `vwrite ⟨32, if q then 4 else 2⟩ d fun j => (List.range 4).foldl (fun acc t => acc.add (.op2 .mul (byte n (4 * j + t)) (byte m (4 * i.getD j + t)))) (el d 32 j)`
  - When `q == false` (`udot v0.2s, v1.8b, v2.8b`), `j ∈ {0, 1}` accesses bytes `0..7` (`lane n 0` and `lane m 0` only).
  - When `q == true` and `i = some k` with `k ∈ {0, 1}` (`udot v0.4s, v1.16b, v2.4b[0]`), `byte m (4 * k + t)` accesses bytes `0..7` (`lane m 0` only).

### 2. Strict-Mode AArch64 Counterexample & Trace

```asm
#include "fastp_asm_a64.h"
FASTP_TEXT t_obs
FASTP_FUNC f_obs
  ldr q1, [x0]
  ins v1.d[0], x1
  urshr v0.8b, v1.8b, #1
  fmov x0, d0
  movi v1.2d, #0
  ret
FASTP_END f_obs
```

When `[x0]` holds secret words (`not in j.pub`) and `x1` is public (`in j.pub`):
1. `ldr q1, [x0]` loads secret words into `Loc.v 1 0` and `Loc.v 1 1`.
2. `ins v1.d[0], x1` overwrites `Loc.v 1 0` with public `x1`, leaving `Loc.v 1 1` secret.
3. `urshr v0.8b, v1.8b, #1` reads only `Loc.v 1 0` in `A64/Sem.lean`, yet `Shows.urshr` emits `A64.lane 1 1` into `μ.leaks`, causing `doLeaks` (`Sym/Exec.lean:365`) and `Job.finish` (`L926`) to reject `f_obs` for leaking secret `Loc.v 1 1` (or abort immediately in `doLeaks` -> `toAtom` if `Loc.v 1 1` was uninitialized `.poison`).
