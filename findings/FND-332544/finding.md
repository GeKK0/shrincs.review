---
id: "FND-332544"
type: "finding"
title: "reload.c validates PASSES and RUNS but not CALLS before an unchecked malloc(4 * calls)"
summary: "bench/uarch/reload.c checks PASSES and RUNS ranges (L151) but takes CALLS with an unchecked atoi(argv[2]) (L146) and calls malloc(4 * calls * sizeof *v) at L154 in int arithmetic without a NULL check."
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
task: "TASK-968320"
lease: "LSE-381701"
pins:
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/bench/uarch/reload.c"
    blob: "58a24275cb7e83772bb713a3a52f045fc10fc649"
    lines: "144-156"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/bench/uarch/reload.c#L144-L156"
links:
  - type: "about"
    target: "SPC-anthropic-000002-constant-time"
  - type: "about"
    target: "SPC-anthropic-000002-field-uarch"
  - type: "cites"
    target: "FND-308142"
  - type: "cites"
    target: "FND-309549"
  - type: "cites"
    target: "FND-189287"
finding_type: "impl-bug"
claim: "In notes/000002-fast-p521-p384/bench/uarch/reload.c at commit a9d52cd52f439085d5bcb306a8c318cd258878e9: main() at L146 sets int calls = atoi(argv[2]); L151 rejects passes outside 1..40 and runs outside 1..127, but calls is never checked. At L154 it calls malloc(4 * calls * sizeof *v): 4 * calls is formed in int, so a large CALLS overflows and a negative one converts to a huge size_t, and the result is used by the form loop without a NULL check. A bad CALLS therefore crashes the reload benchmark or corrupts memory, although the same function validates its other two counts."
targets: ["SPC-anthropic-000002-constant-time", "SPC-anthropic-000002-field-uarch"]
claimed_severity: "low"
severity_argument: "Low: confined to the store-reload timing benchmark, an offline tool, not to any routine. Bad input or an allocation failure becomes a crash or memory corruption instead of an error message; the benchmark's figures are cited by the note, but no wrong figure is shown here."
assumptions:
  - "Static reading of bench/uarch/reload.c at the pinned commit; nothing was built or run."
  - "No allocation failure was provoked."
evidence: "Read the cited lines of bench/uarch/reload.c (blob 58a24275). Compared with files of the note that do check, e.g. bench/uarch/uarch.h L87-88 (mmap checked) and bench/ablations/scalar/calls.c L86-87 (fopen checked). Checked every merged finding for this path: none. FND-308142 and FND-309549 report unchecked allocation in other files of this note. Read only; nothing of the pinned projects was built or run."
finder_confidence: 0.9
prior_art: "FND-308142 (unchecked realloc in bench/ablations/search/list.c) and FND-309549 (unchecked aligned_alloc in bench/ablations/shapes/shapes.c and turns.h) cover other files. No merged finding names this file."
---

## What the text says

bench/uarch/reload.c is the store-reload timing benchmark of the note.

## The issue

main() at L146 sets int calls = atoi(argv[2]); L151 rejects passes outside 1..40 and runs outside 1..127, but calls is never checked. At L154 it calls malloc(4 * calls * sizeof *v): 4 * calls is formed in int, so a large CALLS overflows and a negative one converts to a huge size_t, and the result is used by the form loop without a NULL check. A bad CALLS therefore crashes the reload benchmark or corrupts memory, although the same function validates its other two counts.

## Does it matter

The tool is offline and its output is a set of timings. The defect turns a bad argument or a refused allocation into undefined behaviour rather than a clear failure.

## What would fix it

Validate CALLS like PASSES and RUNS, compute the size in size_t and check malloc().

## Words I introduce

None: the record uses the names of the pinned sources.

## Detail

Pinned lines 144-156 of bench/uarch/reload.c. No pinned code was built or run.
