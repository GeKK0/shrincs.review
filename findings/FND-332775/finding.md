---
id: "FND-332775"
type: "finding"
title: "clock.c memsets unchecked malloc results that its own sampler later treats as possibly NULL"
summary: "bench/clock/clock.c reserve() calls malloc(CAP * 4 * 4) twice per cell and memset()s both results at once (L184-185); the sampler at L177 tests !x->clock, a NULL case the memset has already made fatal."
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
task: "TASK-975617"
lease: "LSE-381976"
pins:
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/bench/clock/clock.c"
    blob: "14c9ec8e451d90971beb285833ca55c5e3b8c65e"
    lines: "170-186"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/bench/clock/clock.c#L170-L186"
links:
  - type: "about"
    target: "SPC-anthropic-000002-field-uarch"
  - type: "about"
    target: "SPC-anthropic-000002-formulas-math"
  - type: "cites"
    target: "FND-308142"
  - type: "cites"
    target: "FND-309549"
  - type: "cites"
    target: "FND-189287"
  - type: "cites"
    target: "FND-187001"
finding_type: "impl-bug"
claim: "In notes/000002-fast-p521-p384/bench/clock/clock.c at commit a9d52cd52f439085d5bcb306a8c318cd258878e9: reserve() loops over cases and bins and does cells[c][b].clock = malloc(CAP * 4 * 4), cells[c][b].rate = malloc(CAP * 4 * 4); followed by memset(cells[c][b].clock, 0, CAP * 16), memset(cells[c][b].rate, 0, CAP * 16); (L184-185) without checking malloc(). The recording function at L177 returns early when !x->clock, so the code expects a cell without storage, but an allocation failure in reserve() already writes through NULL before that check can apply."
targets: ["SPC-anthropic-000002-field-uarch", "SPC-anthropic-000002-formulas-math"]
claimed_severity: "low"
severity_argument: "Low: confined to the clock benchmark, an offline tool of the note, not to any routine or proof. The defect turns bad input or a failed allocation or open into undefined behaviour rather than a clear error; no wrong figure is shown here."
assumptions:
  - "Static reading of bench/clock/clock.c at the pinned commit; nothing was built or run."
  - "No failure was provoked."
evidence: "Read the cited lines of bench/clock/clock.c (blob 14c9ec8e). Compared with files of the note that check, e.g. bench/uarch/uarch.h L87-88 and bench/ablations/scalar/calls.c L86-87. Checked every merged finding for this path: none. FND-308142 and FND-309549 report unchecked allocation in other files of this note. Read only; nothing of the pinned projects was built or run."
finder_confidence: 0.9
prior_art: "FND-308142 (bench/ablations/search/list.c) and FND-309549 (bench/ablations/shapes/shapes.c, turns.h) report the same class in other files. No merged finding names this file."
---

## What the text says

bench/clock/clock.c is the clock benchmark of the note.

## The issue

reserve() loops over cases and bins and does cells[c][b].clock = malloc(CAP * 4 * 4), cells[c][b].rate = malloc(CAP * 4 * 4); followed by memset(cells[c][b].clock, 0, CAP * 16), memset(cells[c][b].rate, 0, CAP * 16); (L184-185) without checking malloc(). The recording function at L177 returns early when !x->clock, so the code expects a cell without storage, but an allocation failure in reserve() already writes through NULL before that check can apply.

## Does it matter

The tool is offline and its output is a set of timings or counts the note cites. The defect makes a failure undefined rather than reported.

## What would fix it

Check both malloc() results in reserve() and leave the cell empty (the case L177 handles) or stop with a message.

## Words I introduce

None: the record uses the names of the pinned sources.

## Detail

Pinned lines 170-186 of bench/clock/clock.c. No pinned code was built or run.
