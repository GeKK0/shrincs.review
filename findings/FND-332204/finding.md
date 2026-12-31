---
id: "FND-332204"
type: "finding"
title: "reach.c writes code into an unchecked executable mmap"
summary: "bench/clock/reach.c L29 maps an RWX region with mmap() and, without comparing the result with MAP_FAILED, writes call/nop/FMA sequences into it with memset() and memcpy() at L33-37."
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
task: "TASK-968663"
lease: "LSE-381297"
pins:
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/bench/clock/reach.c"
    blob: "ecd73abbe5408e575a244280830dc0d7842de385"
    lines: "29-38"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/bench/clock/reach.c#L29-L38"
links:
  - type: "about"
    target: "SPC-anthropic-000002-field-uarch"
  - type: "about"
    target: "SPC-anthropic-000002-implementations"
  - type: "about"
    target: "SPC-anthropic-000002-proofs-soundness"
  - type: "cites"
    target: "FND-308005"
finding_type: "impl-bug"
claim: "In notes/000002-fast-p521-p384/bench/clock/reach.c at commit a9d52cd52f439085d5bcb306a8c318cd258878e9: At line 29 main() calls mmap(0, N * ROOM, PROT_READ | PROT_WRITE | PROT_EXEC, ...) and stores the result in code. Nothing checks it against MAP_FAILED; the loop at L30-38 computes p = code + i * ROOM and calls memset(p, 0xcc, ROOM) and several memcpy() calls into it. Where writable-and-executable anonymous mappings are refused (for example under an SELinux or PaX policy that denies execmem), mmap() returns MAP_FAILED and the benchmark writes through (void *)-1 plus an offset instead of reporting the refusal."
targets: ["SPC-anthropic-000002-field-uarch", "SPC-anthropic-000002-implementations", "SPC-anthropic-000002-proofs-soundness"]
claimed_severity: "low"
severity_argument: "Low: confined to the clock-reach benchmark, a test or benchmark tool, not to any shipped routine or proof statement. The effect is a crash or writes through an invalid pointer on hosts that refuse the mapping or allocation, instead of a clear failure; no wrong result has been observed."
assumptions:
  - "Static reading of notes/000002-fast-p521-p384/bench/clock/reach.c at the pinned commit; nothing was built or run."
  - "Hosts that refuse these mappings were not tested."
evidence: "Read the cited lines of notes/000002-fast-p521-p384/bench/clock/reach.c (blob ecd73abb) and every use of the mapping that follows them. Compared with files of the same notes that do check: bench/uarch/uarch.h L87-88 and bench/ct/marked.c L97-98 and L309-310 test MAP_FAILED. Checked every merged finding for this path: none. Read only; nothing of the pinned projects was built or run."
finder_confidence: 0.92
prior_art: "Related findings on other files: FND-308005 and FND-308008 (unchecked mmap failure sentinels in other benchmark files of this note). No merged finding names this file."
---

## What the text says

notes/000002-fast-p521-p384/bench/clock/reach.c is the clock-reach benchmark. It sets up memory with mmap() before doing its work.

## The issue

At line 29 main() calls mmap(0, N * ROOM, PROT_READ | PROT_WRITE | PROT_EXEC, ...) and stores the result in code. Nothing checks it against MAP_FAILED; the loop at L30-38 computes p = code + i * ROOM and calls memset(p, 0xcc, ROOM) and several memcpy() calls into it. Where writable-and-executable anonymous mappings are refused (for example under an SELinux or PaX policy that denies execmem), mmap() returns MAP_FAILED and the benchmark writes through (void *)-1 plus an offset instead of reporting the refusal.

## Does it matter

The tool's verdict or timing is evidence the notes rely on. A refused mapping turns into undefined behaviour instead of a reported failure, so a run on such a host can fault in an unrelated place or, for the guard and oracle tests, produce a misleading outcome.

## What would fix it

Compare code with MAP_FAILED and exit with a message, as bench/uarch/uarch.h L87-88 does for its own executable mapping.

## Words I introduce

None: the record uses the names of the pinned sources.

## Detail

Pinned lines 29-38 of notes/000002-fast-p521-p384/bench/clock/reach.c. No pinned code was built or run.
