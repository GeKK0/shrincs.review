---
id: "FND-331709"
type: "finding"
title: "public-input benchmark qsort comparator in bench_public.c returns nonzero for equal samples"
summary: "notes/000002-fast-p521-p384/code/small/tools/bench_public.c defines less() at L21 returning 1 whenever the first double is not smaller, so it returns 1 for equal values in both orders, and passes it to qsort() at L39, contrary to the C comparison-function contract."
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
task: "TASK-968993"
lease: "LSE-380741"
pins:
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/code/small/tools/bench_public.c"
    blob: "32a2d9948df20f07a6c861bd8fa71ce6761c50c8"
    lines: "21-45"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/code/small/tools/bench_public.c#L21-L45"
links:
  - type: "about"
    target: "SPC-anthropic-000002-implementations"
  - type: "about"
    target: "SPC-anthropic-000002-field-uarch"
  - type: "cites"
    target: "FND-308009"
  - type: "cites"
    target: "FND-307687"
  - type: "cites"
    target: "FND-307688"
finding_type: "impl-bug"
claim: "In notes/000002-fast-p521-p384/code/small/tools/bench_public.c at commit a9d52cd52f439085d5bcb306a8c318cd258878e9, less() at line 21 returns -1 when the first double is smaller than the second and 1 otherwise. For two equal timings it returns 1 in both argument orders, and less(a, a) is 1. It is passed to qsort() at line 39 in the public-input benchmark's TIME macro, which sorts 101 run times to print the median t[RUNS / 2]. ISO C11 7.22.5 requires the comparison function to return zero for elements that compare equal and to be consistent, so with tied samples the call has no portable ordering guarantee."
targets: ["SPC-anthropic-000002-implementations", "SPC-anthropic-000002-field-uarch"]
claimed_severity: "low"
severity_argument: "Low: confined to an offline benchmark of the note, not to any P-384 or P-521 routine. Equal timings are plausible with integer nanosecond or tick counts, and with a non-conforming comparator a qsort implementation may order or, in principle, read elements incorrectly; no wrong printed value has been observed. Other benchmarks of the same note already use the conforming (x > y) - (x < y) form, so the fix is local."
assumptions:
  - "Static reading of code/small/tools/bench_public.c at the pinned commit; nothing was built or run."
  - "Whether ties occur in a given run depends on the timer resolution and was not measured."
evidence: "Read less() (L21) and its qsort() call (L39) in code/small/tools/bench_public.c (blob 32a2d994). Searched the note for every qsort comparator: bench/clock/clock.c, counted.c, rows.c, bench/uarch/probes.c, x86_prices.c, uarch.h, bench/bench.c and bench/ct/count.c use (x > y) - (x < y), while code/small/tests/bench.c, code/small/tools/bench_public.c, bench/tuning/wait.c and bench/uarch/a64_dit.c use the ? -1 : 1 form. Checked every merged finding for this path with a qsort or comparator mention: none. Read only; nothing of the pinned projects was built or run."
finder_confidence: 0.95
prior_art: "The same defect was accepted for other files of this note: FND-308009 (bench/uarch/a64_wake.c), FND-307687 (code/small/tools/order/search.c) and FND-307688 (bench/ablations/turns.h). No merged finding names this file's comparator; this record covers this file only."
---

## What the text says

code/small/tools/bench_public.c times public-input benchmark runs and sorts the samples with qsort() using a comparison function less() defined at line 21.

## The issue

less() returns -1 if the first value is smaller and 1 otherwise. For two equal samples it therefore says each is greater than the other, and it says a sample is greater than itself. The C standard requires zero for equal elements and a consistent order, so qsort() is called outside its contract whenever two timings tie.

## Does it matter

The tool is an offline benchmark and its result is a printed median or quantile, so no cryptographic output depends on it. The practical effect is that the sort is not guaranteed by the language when ties occur, which a different libc may handle differently; the fix costs one line.

## What would fix it

Return (x > y) - (x < y) from less() after loading both values, as the note's other benchmarks do.

## Words I introduce

None: the record uses the names of the pinned sources.

## Detail

Pinned lines: less() at L21, qsort() at L39 of code/small/tools/bench_public.c. Tie example: less(&x, &x) returns 1 because x < x is false. No pinned code was built or run.
