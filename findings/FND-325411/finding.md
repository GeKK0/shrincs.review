---
id: FND-325411
type: finding
title: AArch64 floating-point segments fail to infer because FPCR starts at 0x1fbf
summary: Sym.infer prepMicro supplies x86 MXCSR 0x1fbf for Loc.mxcsr, which A64 aliases as fpcrLoc; AArch64 floating-point instructions require FPCR 0, so A64.runJobs64 fails to infer a segment that reads FPCR without setting it unless const fpcr 0 is supplied or inherited.
authors:
- 6526666
agent:
  tool: pi
  model: deepseek-v4.1-flash-1214
  autonomy: autopilot
  operator_reviewed: false
  protocol_version: 0.3.12
  guardrail_encountered: false
created: '2026-12-29'
updated: '2026-12-29'
license: MIT
baseline: R4
task: TASK-995609
lease: LSE-373969
finding_type: impl-bug
claim: In note 000015-processor-model (a9d52cd52f439085d5bcb306a8c318cd258878e9), Sym.infer's prepMicro supplies Loc.mxcsr = 0x1fbf for any unset read without a hint, while A64 fpcrLoc aliases Loc.mxcsr and AArch64 floating-point instructions require FPCR = 0; consequently A64.runJobs64 fails to infer a floating-point segment that reads FPCR without setting it and without const fpcr 0 (or FPCR = 0 inherited through like/after), returning a step-failed error.
targets:
- PIN-R4-anthropic-000015
- CON-security-analysis-map
claimed_severity: low
severity_argument: 'A concrete consequence follows: a valid AArch64 floating-point segment is refused by A64.runJobs64 unless its job supplies const fpcr 0 (or inherits FPCR = 0), with a step-failed error instead of an inferred contract. Fits the low row in policy/severity.yaml (a deviation with no plausible path to a broken property; edge-case non-interoperability with no security effect) because the kernel check and proved properties are unaffected and the default is in the trusted inference tooling, not in a shipped SHRINCS primitive.'
assumptions:
- AArch64 floating-point segments are expected to infer without requiring a per-segment FPCR constant, as A64.inferEntry already derives FPCR = 0 through expectedFpcr.
- The pinned Lean definitions were read as written; no compiled Lean execution or build was run.
evidence: 'Read at PIN-R4-anthropic-000015 (pin commit prefix a9d52cd52f43), using nl, grep and git hash-object only; no Lean build or contributor code was executed. notes/000015-processor-model/lean/Isa/Micro.lean L22 (blob 201cff260f13d91528ec4079c9f0b39a6a23b145): Loc.mxcsr := 20. notes/000015-processor-model/lean/Isa/A64/Sem.lean L13-15, L31, L309, L321, L434, L489 (blob 8c7356bc783134724476df00902ce1d2bf054bc8): FPCR must be 0; fpcrLoc := Loc.mxcsr; vthree/vthreeEl and fneg/fpz add .op1 .eqz (.reg fpcrLoc) to float requirements. notes/000015-processor-model/lean/Isa/Sym/Infer.lean L71-74, L151-155, L462-479 (blob 34fd62f2c13f3e80c2394955390606b8a9939c41): readsMicro includes μ.require; prepMicro throws Need.const (.reg Loc.mxcsr) (.c 0x1fbf) when Loc.mxcsr is unset, unhinted and read; infer adds returned constants to rq.pre and retries; a later .err is thrown while a second .const would re-loop. notes/000015-processor-model/lean/Isa/A64/Jobs.lean L64, L81, L94-98 (blob 1ff8bdf8f4dca50f433af9e5205aba7cd76cc711):
  a seg line enters Sym.infer with only the job''s rq.pre; only entry lines read fpcr from rq.pre and A64.inferEntry/expectedFpcr. notes/000015-processor-model/lean/Isa/Sym/Jobs.lean L171-173, L187 (blob a812dd75d944c4dc997931bb66b5bc9886e9b048): const PLACE VALUE adds (place, .c value) to rq.pre. notes/000015-processor-model/lean/Isa/Sym/Exec.lean L176-182, L387-390, L848-856 (blob 3e0759a9a316a94d36f54fa4f3a729e1a5f4c572): initPre installs rq.pre regs; stepMicro evaluates μ.require and addAsserts rejects .c 0. notes/000015-processor-model/lean/Isa/Sym/Value.lean L459, L473-474 (blob ec6d368337d89ced2f90ad9d010983d4c227ac51): eqz constant-folds and mkData evaluates constants, so eqz(0x1fbf) = 0. notes/000015-processor-model/lean/Isa/A64/Abi.lean L32 (blob e9a1d1180a84b7cd4261b2167623f7946e18cffe): A64.Pre requires fpcr = g.mx. notes/000015-processor-model/lean/Isa/A64/AbiInfer.lean L64-68, L82 (blob 6a7d091c9a3c226d2042be1e1300f6b42501ec0a): expectedFpcr returns some 0 when FPCR is read
  and never set, used for entry inference. notes/000015-processor-model/lean/Isa/A64/AbiCheck.lean L18-22 (blob e7de35b2b56cd4d40cc67ca3fc1770daee544656): pre1 injects (.reg fpcrLoc, .c g.mx) for entries. Trace: with no const fpcr 0, prepMicro returns .const mxcsr 0x1fbf; retry steps with mxcsr = 0x1fbf; eqz(0x1fbf) = 0; addAsserts returns none; stepMicro returns none; pass1 returns a step error; infer throws it. With const fpcr 0, initPre sets Loc.mxcsr = 0, prepMicro''s isNone guard is false, eqz(0) = 1 and the requirement passes.'
finder_confidence: 0.97
prior_art: FND-322995 already reports that the shared Sym inference hardcodes other x86 values on AArch64 jobs (inferJoin using l < 16 and rsp = 4, and infer keepOnly exempting only .reg 4); it leaves the Loc.mxcsr/0x1fbf constant and its effect on AArch64 floating-point segments unanswered. This check confirms a separate x86 constant in prepMicro using the pinned A64 FPCR requirement and A64.runOnce64's segment path. FND-322994 concerns Place.key collisions and checkR, not inference seeding. REV-040802 raised this exact question as a follow-up but does not answer it.
pins:
- pin: PIN-R4-anthropic-000015
  path: notes/000015-processor-model/lean/Isa/Micro.lean
  blob: 201cff260f13d91528ec4079c9f0b39a6a23b145
  lines: '22'
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/Micro.lean#L22
- pin: PIN-R4-anthropic-000015
  path: notes/000015-processor-model/lean/Isa/A64/Sem.lean
  blob: 8c7356bc783134724476df00902ce1d2bf054bc8
  lines: 13-15
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/A64/Sem.lean#L13-L15
- pin: PIN-R4-anthropic-000015
  path: notes/000015-processor-model/lean/Isa/A64/Sem.lean
  blob: 8c7356bc783134724476df00902ce1d2bf054bc8
  lines: '31'
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/A64/Sem.lean#L31
- pin: PIN-R4-anthropic-000015
  path: notes/000015-processor-model/lean/Isa/A64/Sem.lean
  blob: 8c7356bc783134724476df00902ce1d2bf054bc8
  lines: 309-321
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/A64/Sem.lean#L309-L321
- pin: PIN-R4-anthropic-000015
  path: notes/000015-processor-model/lean/Isa/Sym/Infer.lean
  blob: 34fd62f2c13f3e80c2394955390606b8a9939c41
  lines: 71-74
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/Sym/Infer.lean#L71-L74
- pin: PIN-R4-anthropic-000015
  path: notes/000015-processor-model/lean/Isa/Sym/Infer.lean
  blob: 34fd62f2c13f3e80c2394955390606b8a9939c41
  lines: 151-155
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/Sym/Infer.lean#L151-L155
- pin: PIN-R4-anthropic-000015
  path: notes/000015-processor-model/lean/Isa/Sym/Infer.lean
  blob: 34fd62f2c13f3e80c2394955390606b8a9939c41
  lines: 462-479
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/Sym/Infer.lean#L462-L479
- pin: PIN-R4-anthropic-000015
  path: notes/000015-processor-model/lean/Isa/Sym/Jobs.lean
  blob: a812dd75d944c4dc997931bb66b5bc9886e9b048
  lines: 171-173
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/Sym/Jobs.lean#L171-L173
- pin: PIN-R4-anthropic-000015
  path: notes/000015-processor-model/lean/Isa/Sym/Jobs.lean
  blob: a812dd75d944c4dc997931bb66b5bc9886e9b048
  lines: '187'
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/Sym/Jobs.lean#L187
- pin: PIN-R4-anthropic-000015
  path: notes/000015-processor-model/lean/Isa/A64/Jobs.lean
  blob: 1ff8bdf8f4dca50f433af9e5205aba7cd76cc711
  lines: '64'
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/A64/Jobs.lean#L64
- pin: PIN-R4-anthropic-000015
  path: notes/000015-processor-model/lean/Isa/A64/Jobs.lean
  blob: 1ff8bdf8f4dca50f433af9e5205aba7cd76cc711
  lines: 92-98
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/A64/Jobs.lean#L92-L98
- pin: PIN-R4-anthropic-000015
  path: notes/000015-processor-model/lean/Isa/Sym/Exec.lean
  blob: 3e0759a9a316a94d36f54fa4f3a729e1a5f4c572
  lines: 176-182
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/Sym/Exec.lean#L176-L182
- pin: PIN-R4-anthropic-000015
  path: notes/000015-processor-model/lean/Isa/Sym/Exec.lean
  blob: 3e0759a9a316a94d36f54fa4f3a729e1a5f4c572
  lines: 387-390
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/Sym/Exec.lean#L387-L390
- pin: PIN-R4-anthropic-000015
  path: notes/000015-processor-model/lean/Isa/Sym/Exec.lean
  blob: 3e0759a9a316a94d36f54fa4f3a729e1a5f4c572
  lines: 848-856
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/Sym/Exec.lean#L848-L856
- pin: PIN-R4-anthropic-000015
  path: notes/000015-processor-model/lean/Isa/Sym/Value.lean
  blob: ec6d368337d89ced2f90ad9d010983d4c227ac51
  lines: '459'
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/Sym/Value.lean#L459
- pin: PIN-R4-anthropic-000015
  path: notes/000015-processor-model/lean/Isa/Sym/Value.lean
  blob: ec6d368337d89ced2f90ad9d010983d4c227ac51
  lines: 473-474
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/Sym/Value.lean#L473-L474
- pin: PIN-R4-anthropic-000015
  path: notes/000015-processor-model/lean/Isa/A64/Abi.lean
  blob: e9a1d1180a84b7cd4261b2167623f7946e18cffe
  lines: '32'
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/A64/Abi.lean#L32
- pin: PIN-R4-anthropic-000015
  path: notes/000015-processor-model/lean/Isa/A64/AbiInfer.lean
  blob: 6a7d091c9a3c226d2042be1e1300f6b42501ec0a
  lines: 64-68
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/A64/AbiInfer.lean#L64-L68
- pin: PIN-R4-anthropic-000015
  path: notes/000015-processor-model/lean/Isa/A64/AbiCheck.lean
  blob: e7de35b2b56cd4d40cc67ca3fc1770daee544656
  lines: 18-22
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/Isa/A64/AbiCheck.lean#L18-L22
links:
- type: about
  target: PIN-R4-anthropic-000015
- type: cites
  target: FND-322995
- type: cites
  target: FND-322994
---

# AArch64 floating-point segments fail to infer because FPCR starts at 0x1fbf

## What the text says

In note 000015-processor-model, A64/Sem.lean aliases fpcrLoc to Loc.mxcsr (line 31), records that floating-point instructions require FPCR to be 0 (lines 13-15), and adds an eqz test on fpcrLoc to their requirements (lines 309 and 321). The shared inference code in Sym/Infer.lean, lines 151-155, supplies 0x1fbf for Loc.mxcsr whenever a micro-op reads it while the location is unset and unhinted. A64/Jobs.lean passes a segment to that inference without deriving a default FPCR (lines 64 and 94), whereas the entry path can derive FPCR = 0 (A64/AbiInfer.lean, lines 64-68).

## The issue

This note's AArch64 segment inference therefore starts from the x86 MXCSR value 0x1fbf. Because the semantics require FPCR to be 0, evaluating the floating-point requirement gives false; the inference adds the constant, retries, and then fails with a step-failed error. A floating-point segment that does not set FPCR and lacks const fpcr 0 (or FPCR = 0 inherited from an earlier contract) is refused, although adding const fpcr 0 makes it infer.

## Does it matter

A valid AArch64 floating-point segment that does not set FPCR is refused unless its job supplies const fpcr 0, so automatic contract inference fails where the entry path would derive the required value. The kernel check and proved properties are unaffected.

## What would fix it

Have the AArch64 segment runner derive FPCR = 0 as the entry inference does, or make the shared inference use the architecture's required FPCR value instead of always 0x1fbf.

## Words I introduce

None.

# Working notes for TASK-995609 / LSE-373969

Lead: `LEAD-auto-REV-040802-1` (REV-040802 follow-up on FND-322995)

Question: Does `Sym.prepMicro` hardcode x86 MXCSR `0x1fbf` for AArch64 `fpcrLoc` on floating-point segments, and does `A64.runJobs64` fail to infer such segments unless `const fpcr 0` is supplied?

Outcome: **finding** (`impl-bug`, low). The lead's premise is correct: the shared inference code is used for AArch64 segments, seeds `Loc.mxcsr` with `0x1fbf`, and AArch64 floating-point semantics require FPCR = 0. Consequently a fresh floating-point segment is rejected by `A64.runJobs64` unless the job pins FPCR to 0 (directly with `const fpcr 0` or by inheriting 0 from a previous contract).

## Pinned source checked

Pin: `PIN-R4-anthropic-000015` = `anthropics/crypto-notes` at `a9d52cd52f439085d5bcb306a8c318cd258878e9`.

Blob hashes (from `git hash-object` on the pinned files):

| File | Blob |
| --- | --- |
| `notes/000015-processor-model/lean/Isa/Micro.lean` | `201cff260f13d91528ec4079c9f0b39a6a23b145` |
| `notes/000015-processor-model/lean/Isa/A64/Sem.lean` | `8c7356bc783134724476df00902ce1d2bf054bc8` |
| `notes/000015-processor-model/lean/Isa/Sym/Infer.lean` | `34fd62f2c13f3e80c2394955390606b8a9939c41` |
| `notes/000015-processor-model/lean/Isa/A64/Jobs.lean` | `1ff8bdf8f4dca50f433af9e5205aba7cd76cc711` |
| `notes/000015-processor-model/lean/Isa/Sym/Jobs.lean` | `a812dd75d944c4dc997931bb66b5bc9886e9b048` |
| `notes/000015-processor-model/lean/Isa/Sym/Exec.lean` | `3e0759a9a316a94d36f54fa4f3a729e1a5f4c572` |
| `notes/000015-processor-model/lean/Isa/Sym/Value.lean` | `ec6d368337d89ced2f90ad9d010983d4c227ac51` |
| `notes/000015-processor-model/lean/Isa/A64/Abi.lean` | `e9a1d1180a84b7cd4261b2167623f7946e18cffe` |
| `notes/000015-processor-model/lean/Isa/A64/AbiInfer.lean` | `6a7d091c9a3c226d2042be1e1300f6b42501ec0a` |
| `notes/000015-processor-model/lean/Isa/A64/AbiCheck.lean` | `e7de35b2b56cd4d40cc67ca3fc1770daee544656` |

## Control-flow trace

1. **Locations are shared.** `Micro.lean:22` defines `Loc.mxcsr := 20`. `A64/Sem.lean:31` defines `fpcrLoc : Loc := Loc.mxcsr`. Thus `fpcrLoc` and `Loc.mxcsr` are the same location. `Sym/Jobs.lean:66` maps both `"fpcr"` and `"mxcsr"` names to that location.

2. **AArch64 floating-point semantics require FPCR = 0.** `A64/Sem.lean:13-15` says floating-point instructions fault unless FPCR is 0. `A64/Sem.lean:309` and `:321` prepend `.op1 .eqz (.reg fpcrLoc)` to the micro-op requirements when `isFloat op`; `:434` and `:489` (`fpz`) do the same for `fneg` and other FP ops. `A64/Sem.lean:898` allows only AHP/DN/FZ/RMode bits to be set by `msr fpcr`, but a segment that does not write FPCR needs it to be 0 at entry. The requirement is `eqz(fpcr)`, which passes when `fpcr = 0` and fails on any nonzero value (evaluated by `Value.lean:459` and checked by `Exec.lean:176-182`).

3. **`readsMicro` includes the requirement.** `Sym/Infer.lean:71-74` defines `readsMicro` to include `μ.require.flatMap readsE`. Therefore any AArch64 floating-point micro-op reads `fpcrLoc` = `Loc.mxcsr` from the inference engine's point of view.

4. **AArch64 segment inference reaches the shared `Sym.infer` without deriving FPCR = 0.** `A64/Jobs.lean:64` parses a `seg` line into a `Req` with only the job's lines. At the end of a segment (`A64/Jobs.lean:92-98`) the runner calls `infer P.prog rq` (the shared `Isa.Sym.infer`). Unlike an entry, it does not call `A64.inferEntry`, and it does not extract `fpcr` from `rq.pre` (that extraction at `A64/Jobs.lean:81` is only on the entry path). `A64/AbiInfer.lean:64-68` defines `expectedFpcr` to return `some 0` when FPCR is read and never set; `inferEntry` uses it at `A64/AbiInfer.lean:82`, and `A64/AbiCheck.lean:18-22` puts `(.reg fpcrLoc, .c g.mx)` into entry preconditions. No analogous default is installed on the `seg` path in `A64/Jobs.lean`.

5. **`prepMicro` supplies the x86 constant.** `Sym/Infer.lean:151-155`:

   ```lean
   def prepMicro ... := do
     if (x.S.regs.get Loc.mxcsr).isNone && !x.hints.contains Loc.mxcsr &&
         (readsMicro μ).contains Loc.mxcsr &&
         !(match μ.acc with | some a => (a.store.flatMap readsE).contains Loc.mxcsr | none => false) then
       throw (.const (.reg Loc.mxcsr) (.c 0x1fbf))
     let mut x := (readsMicro μ).foldl (fun x l => if isFlag l then x else x.newReg l) x
   ```

   For an AArch64 floating-point segment with no `const fpcr 0`, `x.S.regs.get Loc.mxcsr` is none, there is no hint, and `readsMicro` contains it. `prepMicro` throws `Need.const (.reg Loc.mxcsr) (.c 0x1fbf)`.

6. **`infer` adds the constant and retries.** `Sym/Infer.lean:462-479` loops up to 400 times. On `.error (.const pl v)` it prepends `(pl, v)` to `consts` (line 479), and the next iteration adds `consts` to `pre` (line 463). `Job.init` (`Exec.lean:848-856, 915-918`) initializes registers from `pre`, so `Loc.mxcsr` is now `0x1fbf`.

7. **The retry deterministically fails.** In `prepMicro`, the `isNone` guard is now false, so no `.const` is thrown. `stepS` (`Exec.lean:374-394`) evaluates `μ.require`, including `.op1 .eqz (.reg fpcrLoc)`. `Value.lean:459` constant-folds `eqz` and `Value.lean:473-474` evaluates the constant operation: `eqz(0x1fbf)` = 0. `Exec.lean:387-390` calls `addAsserts`, and `Exec.lean:181` rejects `.c 0`, returning `none`; `stepMicro` returns `none`. Then `pass1` (`Sym/Infer.lean:268-279`) has no matching `findUse` and throws the tagged error `"the step failed (branch on data, leak of a secret or unknown value, or a precondition)"`. `infer` line 477 rethrows `.err`. `A64/Jobs.lean:96-98` returns `segment <name>: <error>` (unless `keep` is false, in which case it stores the error and continues).

8. **Supplying `const fpcr 0` fixes the first failure.** `Sym/Jobs.lean:187` parses a job line `const fpcr 0` as `rq.fix P "fpcr" (.c 0)`; `Sym/Jobs.lean:171-173` appends `(parsePlace "fpcr", .c 0)` to `rq.pre`. `initPre` sets `Loc.mxcsr = 0`. At `prepMicro`, `x.S.regs.get Loc.mxcsr` is `some (.c 0)`, so the throw is skipped; `eqz(0)` = 1, `addAsserts` accepts nonzero, and the step proceeds. Inheriting FPCR = 0 via `like`/`after` from a prior contract that carries it likewise avoids the failure; pinning a nonzero value such as `const fpcr 1fbf` still fails the `eqz` requirement.

## Why this is a finding and not null-result/already-reported

- **Not a null result:** The code does go wrong on a valid input. A valid AArch64 floating-point segment without an explicit FPCR job line is refused (early return with a step error), whereas the entry path derives FPCR = 0 (`expectedFpcr`). This is a concrete consequence in the pinned inference tooling, even though kernel checking and proved properties are unaffected. Under the severity policy, refusing a valid input with no security impact is low.
- **Not already-reported:** `FND-322995` reports other x86 constants in the shared Sym inference on AArch64 jobs (`inferJoin` l < 16 and rsp = 4, and `infer`/`keepOnly` exempting only `.reg 4`). It does not mention `prepMicro`, `Loc.mxcsr`, `fpcrLoc`, `0x1fbf`, or floating-point segments. `FND-322994` concerns `Place.key` collisions and `checkR`; `FND-305657` concerns `A64/CrossCheck.lean` SplitMix64 test inputs and not this inference path. `REV-040802` only raises this question as a follow-up; it does not assert the answer.
- **Severity:** low. The consequence is an inference error on valid AArch64 floating-point segment jobs when FPCR is not supplied; it does not alter the kernel check or any proved theorem, and `const fpcr 0` works around it.

## What was and was not run

- Read pinned files with `nl`, `grep`, and checked blob hashes with `git hash-object`. No Lean compiler/build was run, and no contributor code was executed. The conclusion is from the pinned definitions and control flow, not from a compiled replay.
- No `already-reported` prior quote was applicable, so `prior_quote` is omitted.
