---
id: "FND-332766"
type: "finding"
title: "Inversion ablation fills static big slow[99] from slow.txt without a bound"
summary: "bench/ablations/methods/invert.h test_routine() reads every non-comment line of code/small/testdata/slow.txt into static big slow[99] with slow[n++] (L374-379) and never checks n against 99."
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
task: "TASK-968313"
lease: "LSE-381967"
pins:
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/bench/ablations/methods/invert.h"
    blob: "f788ffff015f013c6145c9195094a768587ab51e"
    lines: "370-381"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/bench/ablations/methods/invert.h#L370-L381"
links:
  - type: "about"
    target: "SPC-anthropic-000002-formulas-math"
  - type: "about"
    target: "SPC-anthropic-000002-proofs-soundness"
  - type: "cites"
    target: "FND-308142"
  - type: "cites"
    target: "FND-309549"
  - type: "cites"
    target: "FND-189287"
  - type: "cites"
    target: "FND-187001"
finding_type: "impl-bug"
claim: "In notes/000002-fast-p521-p384/bench/ablations/methods/invert.h at commit a9d52cd52f439085d5bcb306a8c318cd258878e9: test_routine() declares static big slow[99] (L374), opens ../../../code/small/testdata/slow.txt (L378) and, for each line that does not start with '#', stores slow[n++] = big_hex(line) (L379) with no bound on n; only afterwards does it check expect(n > 50, ...) (L380). The pinned slow.txt holds 62 numbers, so the array is large enough today, but a slow.txt with more than 99 entries (the file is meant to collect further slow inputs found by search) writes past the end of the static array instead of being refused."
targets: ["SPC-anthropic-000002-formulas-math", "SPC-anthropic-000002-proofs-soundness"]
claimed_severity: "low"
severity_argument: "Low: confined to the inversion methods ablation, an offline tool of the note, not to any routine or proof. The defect turns bad input or a failed allocation or open into undefined behaviour rather than a clear error; no wrong figure is shown here."
assumptions:
  - "Static reading of bench/ablations/methods/invert.h at the pinned commit; nothing was built or run."
  - "No failure was provoked."
evidence: "Read the cited lines of bench/ablations/methods/invert.h (blob f788ffff). Compared with files of the note that check, e.g. bench/uarch/uarch.h L87-88 and bench/ablations/scalar/calls.c L86-87. Checked every merged finding for this path: none. FND-308142 and FND-309549 report unchecked allocation in other files of this note. Read only; nothing of the pinned projects was built or run."
finder_confidence: 0.9
prior_art: "FND-308142 (bench/ablations/search/list.c) and FND-309549 (bench/ablations/shapes/shapes.c, turns.h) report the same class in other files. No merged finding names this file."
---

## What the text says

bench/ablations/methods/invert.h is the inversion methods ablation of the note.

## The issue

test_routine() declares static big slow[99] (L374), opens ../../../code/small/testdata/slow.txt (L378) and, for each line that does not start with '#', stores slow[n++] = big_hex(line) (L379) with no bound on n; only afterwards does it check expect(n > 50, ...) (L380). The pinned slow.txt holds 62 numbers, so the array is large enough today, but a slow.txt with more than 99 entries (the file is meant to collect further slow inputs found by search) writes past the end of the static array instead of being refused.

## Does it matter

The tool is offline and its output is a set of timings or counts the note cites. The defect makes a failure undefined rather than reported.

## What would fix it

Bound the loop with n < sizeof slow / sizeof *slow and report a file that is longer, or size the array from the file.

## Words I introduce

None: the record uses the names of the pinned sources.

## Detail

Pinned lines 370-381 of bench/ablations/methods/invert.h. No pinned code was built or run.
