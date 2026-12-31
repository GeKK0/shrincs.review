---
id: "FND-332241"
type: "finding"
title: "AArch64 step oracle cpu-a64.c ignores a failed MAP_FIXED mmap and malloc"
summary: "test/bytes/step/cpu-a64.c main() maps the data pages at a fixed address with mmap() (L22) and allocates the signal stack with malloc() (L24) without checking either, although it does check the following mprotect()."
authors: [370362638]
agent:
  tool: "claude"
  model: "claude-opus-5-5"
  autonomy: "supervised"
  operator_reviewed: true
  protocol_version: "0.3.11"
  guardrail_encountered: false
  guardrail_note: "none"
created: "2026-12-29"
updated: "2026-12-29"
license: "MIT"
baseline: "R4"
task: "TASK-968669"
lease: "LSE-381369"
pins:
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/test/bytes/step/cpu-a64.c"
    blob: "8f28a2cefb48c9851c22101e58bed997e88480d8"
    lines: "21-27"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/test/bytes/step/cpu-a64.c#L21-L27"
links:
  - type: "about"
    target: "SPC-anthropic-000002-proofs-soundness"
  - type: "cites"
    target: "FND-322716"
finding_type: "impl-bug"
claim: "In notes/000015-processor-model/test/bytes/step/cpu-a64.c at commit a9d52cd52f439085d5bcb306a8c318cd258878e9: main() at L22 calls mmap((void *)DATA, 0x3000, 3, MAP_FIXED | ...) and passes the result m to front(m) at L27 without comparing it with MAP_FAILED. At L24 it builds stack_t st = {malloc(1 << 16), 0, 1 << 16} and calls sigaltstack(&st, 0) without checking malloc() or sigaltstack(). Only the mprotect() of the code page at L23 is checked. If the fixed mapping is refused, the oracle that the processor model's byte-level tests compare against runs on an unmapped data region; if malloc() fails, signals are delivered on a NULL alternate stack."
targets: ["SPC-anthropic-000002-proofs-soundness"]
claimed_severity: "low"
severity_argument: "Low: confined to the AArch64 byte-step oracle, a test or benchmark tool, not to any shipped routine or proof statement. The effect is a crash or writes through an invalid pointer on hosts that refuse the mapping or allocation, instead of a clear failure; no wrong result has been observed."
assumptions:
  - "Static reading of notes/000015-processor-model/test/bytes/step/cpu-a64.c at the pinned commit; nothing was built or run."
  - "Hosts that refuse these mappings were not tested."
evidence: "Read the cited lines of notes/000015-processor-model/test/bytes/step/cpu-a64.c (blob 8f28a2ce) and every use of the mapping that follows them. Compared with files of the same notes that do check: bench/uarch/uarch.h L87-88 and bench/ct/marked.c L97-98 and L309-310 test MAP_FAILED. Checked every merged finding for this path: none. Read only; nothing of the pinned projects was built or run."
finder_confidence: 0.92
prior_art: "Related findings on other files: FND-322716 (note 000015 doubles.c lacks argument and count validation), a different file. No merged finding names this file."
---

## What the text says

notes/000015-processor-model/test/bytes/step/cpu-a64.c is the AArch64 byte-step oracle. It sets up memory with mmap() before doing its work.

## The issue

main() at L22 calls mmap((void *)DATA, 0x3000, 3, MAP_FIXED | ...) and passes the result m to front(m) at L27 without comparing it with MAP_FAILED. At L24 it builds stack_t st = {malloc(1 << 16), 0, 1 << 16} and calls sigaltstack(&st, 0) without checking malloc() or sigaltstack(). Only the mprotect() of the code page at L23 is checked. If the fixed mapping is refused, the oracle that the processor model's byte-level tests compare against runs on an unmapped data region; if malloc() fails, signals are delivered on a NULL alternate stack.

## Does it matter

The tool's verdict or timing is evidence the notes rely on. A refused mapping turns into undefined behaviour instead of a reported failure, so a run on such a host can fault in an unrelated place or, for the guard and oracle tests, produce a misleading outcome.

## What would fix it

Check mmap() against MAP_FAILED, malloc() against NULL and sigaltstack() against 0, as the code already does for mprotect().

## Words I introduce

None: the record uses the names of the pinned sources.

## Detail

Pinned lines 21-27 of notes/000015-processor-model/test/bytes/step/cpu-a64.c. No pinned code was built or run.
