---
id: "FND-332774"
type: "finding"
title: "layouts.c writes through unchecked malloc and aligned_alloc results"
summary: "bench/ablations/layouts/layouts.c new_form() dereferences an unchecked malloc() (L128-129), and cut() and singly() copy programs into unchecked aligned_alloc(64, 8 * 4096) buffers (L208-210, L242-246)."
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
task: "TASK-975498"
lease: "LSE-381975"
pins:
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/bench/ablations/layouts/layouts.c"
    blob: "e4db0f3e9125ef11dc4d7825d09757938874de3f"
    lines: "127-132"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/bench/ablations/layouts/layouts.c#L127-L132"
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/bench/ablations/layouts/layouts.c"
    blob: "e4db0f3e9125ef11dc4d7825d09757938874de3f"
    lines: "206-212"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/bench/ablations/layouts/layouts.c#L206-L212"
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/bench/ablations/layouts/layouts.c"
    blob: "e4db0f3e9125ef11dc4d7825d09757938874de3f"
    lines: "238-246"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/bench/ablations/layouts/layouts.c#L238-L246"
links:
  - type: "about"
    target: "SPC-anthropic-000002-formulas-math"
  - type: "about"
    target: "SPC-anthropic-000002-implementations"
  - type: "cites"
    target: "FND-308142"
  - type: "cites"
    target: "FND-309549"
  - type: "cites"
    target: "FND-189287"
  - type: "cites"
    target: "FND-187001"
finding_type: "impl-bug"
claim: "In notes/000002-fast-p521-p384/bench/ablations/layouts/layouts.c at commit a9d52cd52f439085d5bcb306a8c318cd258878e9: new_form() does form *f = malloc(sizeof *f); *f = (form){...} (L128-129) without a NULL check. cut() calls uint64_t *op = aligned_alloc(64, 8 * 4096) and then memcpy(op, f->program, 8 * (size_t)at) and op[at] = END (L208-210), and singly() calls aligned_alloc(64, 8 * 4096) and writes *to++ in a loop over the program (L242-246); neither checks the allocation, and neither checks that the program fits the 4,096 words it copies into."
targets: ["SPC-anthropic-000002-formulas-math", "SPC-anthropic-000002-implementations"]
claimed_severity: "low"
severity_argument: "Low: confined to the layouts ablation, an offline tool of the note, not to any routine or proof. The defect turns bad input or a failed allocation or open into undefined behaviour rather than a clear error; no wrong figure is shown here."
assumptions:
  - "Static reading of bench/ablations/layouts/layouts.c at the pinned commit; nothing was built or run."
  - "No failure was provoked."
evidence: "Read the cited lines of bench/ablations/layouts/layouts.c (blob e4db0f3e). Compared with files of the note that check, e.g. bench/uarch/uarch.h L87-88 and bench/ablations/scalar/calls.c L86-87. Checked every merged finding for this path: none. FND-308142 and FND-309549 report unchecked allocation in other files of this note. Read only; nothing of the pinned projects was built or run."
finder_confidence: 0.9
prior_art: "FND-308142 (bench/ablations/search/list.c) and FND-309549 (bench/ablations/shapes/shapes.c, turns.h) report the same class in other files. No merged finding names this file."
---

## What the text says

bench/ablations/layouts/layouts.c is the layouts ablation of the note.

## The issue

new_form() does form *f = malloc(sizeof *f); *f = (form){...} (L128-129) without a NULL check. cut() calls uint64_t *op = aligned_alloc(64, 8 * 4096) and then memcpy(op, f->program, 8 * (size_t)at) and op[at] = END (L208-210), and singly() calls aligned_alloc(64, 8 * 4096) and writes *to++ in a loop over the program (L242-246); neither checks the allocation, and neither checks that the program fits the 4,096 words it copies into.

## Does it matter

The tool is offline and its output is a set of timings or counts the note cites. The defect makes a failure undefined rather than reported.

## What would fix it

Check every allocation, and bound at and the singly() output by 4096 words or size the buffers from the program length.

## Words I introduce

None: the record uses the names of the pinned sources.

## Detail

Pinned lines 127-132, 206-212, 238-246 of bench/ablations/layouts/layouts.c. No pinned code was built or run.
