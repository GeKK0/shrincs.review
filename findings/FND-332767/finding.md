---
id: "FND-332767"
type: "finding"
title: "counted.c memsets and writes calloc and malloc results sized from SECONDS without NULL checks"
summary: "bench/clock/counted.c sizes per-thread arrays from n_steps = seconds * 1e6 / STEP_US and calls calloc(n_steps, 4) then memset() on each result (L384), and also uses unchecked calloc() (L189) and malloc() (L378) results."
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
task: "TASK-968660"
lease: "LSE-381968"
pins:
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/bench/clock/counted.c"
    blob: "ca748a8751e81f8352ca6581816aa8e4d5f248f9"
    lines: "186-192"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/bench/clock/counted.c#L186-L192"
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/bench/clock/counted.c"
    blob: "ca748a8751e81f8352ca6581816aa8e4d5f248f9"
    lines: "374-386"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/bench/clock/counted.c#L374-L386"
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
  - type: "cites"
    target: "FND-187001"
finding_type: "impl-bug"
claim: "In notes/000002-fast-p521-p384/bench/clock/counted.c at commit a9d52cd52f439085d5bcb306a8c318cd258878e9: In the together mode, n_steps = seconds * 1e6 / STEP_US is derived from the SECONDS argument (L376), plan = malloc((n_steps / per_phase + 1) * sizeof *plan) is filled at once (L378-379), and for every thread th[i].f = calloc(n_steps, 4) and th[i].rate = calloc(n_steps, 4) are followed immediately by memset(th[i].f, 1, n_steps * 4) and memset(th[i].rate, 1, n_steps * 4) (L384). Elsewhere in = calloc(16, sizeof *in) is written in the next loop (L189-192). None of these results is checked, so a long SECONDS value or an allocation failure writes through NULL instead of being reported."
targets: ["SPC-anthropic-000002-formulas-math", "SPC-anthropic-000002-field-uarch"]
claimed_severity: "low"
severity_argument: "Low: confined to the clock-counting benchmark, an offline tool of the note, not to any routine or proof. The defect turns bad input or a failed allocation or open into undefined behaviour rather than a clear error; no wrong figure is shown here."
assumptions:
  - "Static reading of bench/clock/counted.c at the pinned commit; nothing was built or run."
  - "No failure was provoked."
evidence: "Read the cited lines of bench/clock/counted.c (blob ca748a87). Compared with files of the note that check, e.g. bench/uarch/uarch.h L87-88 and bench/ablations/scalar/calls.c L86-87. Checked every merged finding for this path: none. FND-308142 and FND-309549 report unchecked allocation in other files of this note. Read only; nothing of the pinned projects was built or run."
finder_confidence: 0.9
prior_art: "FND-308142 (bench/ablations/search/list.c) and FND-309549 (bench/ablations/shapes/shapes.c, turns.h) report the same class in other files. No merged finding names this file."
---

## What the text says

bench/clock/counted.c is the clock-counting benchmark of the note.

## The issue

In the together mode, n_steps = seconds * 1e6 / STEP_US is derived from the SECONDS argument (L376), plan = malloc((n_steps / per_phase + 1) * sizeof *plan) is filled at once (L378-379), and for every thread th[i].f = calloc(n_steps, 4) and th[i].rate = calloc(n_steps, 4) are followed immediately by memset(th[i].f, 1, n_steps * 4) and memset(th[i].rate, 1, n_steps * 4) (L384). Elsewhere in = calloc(16, sizeof *in) is written in the next loop (L189-192). None of these results is checked, so a long SECONDS value or an allocation failure writes through NULL instead of being reported.

## Does it matter

The tool is offline and its output is a set of timings or counts the note cites. The defect makes a failure undefined rather than reported.

## What would fix it

Check each allocation and stop with a message; validate SECONDS against a maximum.

## Words I introduce

None: the record uses the names of the pinned sources.

## Detail

Pinned lines 186-192, 374-386 of bench/clock/counted.c. No pinned code was built or run.
