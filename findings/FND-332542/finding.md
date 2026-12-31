---
id: "FND-332542"
type: "finding"
title: "mxcsr.c allocates 4 * CALLS samples from an unvalidated atoi() without checking malloc()"
summary: "bench/uarch/mxcsr.c takes CALLS with atoi(argv[2]) (L89), computes malloc(4 * calls * sizeof *v) at L94 in int before widening, and uses the result without a NULL check, so a negative, zero or very large CALLS leads to writes through NULL or a wrapped size."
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
task: "TASK-968314"
lease: "LSE-381699"
pins:
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/bench/uarch/mxcsr.c"
    blob: "3821297fec3de07bd3e0b448969e4389fa0480af"
    lines: "85-95"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/bench/uarch/mxcsr.c#L85-L95"
links:
  - type: "about"
    target: "SPC-anthropic-000002-formulas-math"
  - type: "about"
    target: "SPC-anthropic-000002-field-uarch"
  - type: "cites"
    target: "FND-308142"
  - type: "cites"
    target: "FND-309549"
  - type: "cites"
    target: "FND-189287"
finding_type: "impl-bug"
claim: "In notes/000002-fast-p521-p384/bench/uarch/mxcsr.c at commit a9d52cd52f439085d5bcb306a8c318cd258878e9: main() at L89 sets int calls = atoi(argv[2]) with no range check and at L94 calls malloc(4 * calls * sizeof *v). The product 4 * calls is formed in int, so calls above 536,870,911 overflows (undefined behaviour) and a negative calls becomes a huge size_t after conversion; malloc() then returns NULL, which is not checked before the sample loop writes into v. A non-numeric CALLS gives 0 and a zero-size allocation. The benchmark therefore crashes or writes out of bounds instead of rejecting a bad argument."
targets: ["SPC-anthropic-000002-formulas-math", "SPC-anthropic-000002-field-uarch"]
claimed_severity: "low"
severity_argument: "Low: confined to the MXCSR timing benchmark, an offline tool, not to any routine. Bad input or an allocation failure becomes a crash or memory corruption instead of an error message; the benchmark's figures are cited by the note, but no wrong figure is shown here."
assumptions:
  - "Static reading of bench/uarch/mxcsr.c at the pinned commit; nothing was built or run."
  - "No allocation failure was provoked."
evidence: "Read the cited lines of bench/uarch/mxcsr.c (blob 3821297f). Compared with files of the note that do check, e.g. bench/uarch/uarch.h L87-88 (mmap checked) and bench/ablations/scalar/calls.c L86-87 (fopen checked). Checked every merged finding for this path: none. FND-308142 and FND-309549 report unchecked allocation in other files of this note. Read only; nothing of the pinned projects was built or run."
finder_confidence: 0.9
prior_art: "FND-308142 (unchecked realloc in bench/ablations/search/list.c) and FND-309549 (unchecked aligned_alloc in bench/ablations/shapes/shapes.c and turns.h) cover other files. No merged finding names this file."
---

## What the text says

bench/uarch/mxcsr.c is the MXCSR timing benchmark of the note.

## The issue

main() at L89 sets int calls = atoi(argv[2]) with no range check and at L94 calls malloc(4 * calls * sizeof *v). The product 4 * calls is formed in int, so calls above 536,870,911 overflows (undefined behaviour) and a negative calls becomes a huge size_t after conversion; malloc() then returns NULL, which is not checked before the sample loop writes into v. A non-numeric CALLS gives 0 and a zero-size allocation. The benchmark therefore crashes or writes out of bounds instead of rejecting a bad argument.

## Does it matter

The tool is offline and its output is a set of timings. The defect turns a bad argument or a refused allocation into undefined behaviour rather than a clear failure.

## What would fix it

Parse CALLS with strtol and a range check, compute the size in size_t, and check malloc() before use.

## Words I introduce

None: the record uses the names of the pinned sources.

## Detail

Pinned lines 85-95 of bench/uarch/mxcsr.c. No pinned code was built or run.
