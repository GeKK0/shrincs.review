---
id: "FND-332770"
type: "finding"
title: "executed-counts step.c passes an unchecked fopen() result to fwrite()"
summary: "writeup/arguments/executed-counts/step.c main() opens the trace output with fopen(argv[4], \"wb\") (L56) and calls fwrite(..., file) and fclose(file) (L57) without checking that fopen() succeeded."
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
task: "TASK-968969"
lease: "LSE-381971"
pins:
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/writeup/arguments/executed-counts/step.c"
    blob: "eb575b43d7806711e75499029f0d88614383aeaf"
    lines: "38-58"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/writeup/arguments/executed-counts/step.c#L38-L58"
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
claim: "In notes/000002-fast-p521-p384/writeup/arguments/executed-counts/step.c at commit a9d52cd52f439085d5bcb306a8c318cd258878e9: After single-stepping the routine and comparing its result, main() runs FILE *file = fopen(argv[4], \"wb\"); return fwrite(trace, 8, steps, file) != steps || fclose(file); (L56-57). If the output path cannot be created (a missing directory, a read-only tree, a full disk), fopen() returns NULL and fwrite() and fclose() are called with a NULL stream, which is undefined behaviour and in glibc a crash, instead of a clean non-zero exit with a message."
targets: ["SPC-anthropic-000002-formulas-math", "SPC-anthropic-000002-proofs-soundness"]
claimed_severity: "low"
severity_argument: "Low: confined to the step tracer of the executed-counts argument, an offline tool of the note, not to any routine or proof. The defect turns bad input or a failed allocation or open into undefined behaviour rather than a clear error; no wrong figure is shown here."
assumptions:
  - "Static reading of writeup/arguments/executed-counts/step.c at the pinned commit; nothing was built or run."
  - "No failure was provoked."
evidence: "Read the cited lines of writeup/arguments/executed-counts/step.c (blob eb575b43). Compared with files of the note that check, e.g. bench/uarch/uarch.h L87-88 and bench/ablations/scalar/calls.c L86-87. Checked every merged finding for this path: none. FND-308142 and FND-309549 report unchecked allocation in other files of this note. Read only; nothing of the pinned projects was built or run."
finder_confidence: 0.9
prior_art: "FND-308142 (bench/ablations/search/list.c) and FND-309549 (bench/ablations/shapes/shapes.c, turns.h) report the same class in other files. No merged finding names this file."
---

## What the text says

writeup/arguments/executed-counts/step.c is the step tracer of the executed-counts argument of the note.

## The issue

After single-stepping the routine and comparing its result, main() runs FILE *file = fopen(argv[4], "wb"); return fwrite(trace, 8, steps, file) != steps || fclose(file); (L56-57). If the output path cannot be created (a missing directory, a read-only tree, a full disk), fopen() returns NULL and fwrite() and fclose() are called with a NULL stream, which is undefined behaviour and in glibc a crash, instead of a clean non-zero exit with a message.

## Does it matter

The tool is offline and its output is a set of timings or counts the note cites. The defect makes a failure undefined rather than reported.

## What would fix it

Check fopen() and report the path, then check fwrite() and fclose() as now.

## Words I introduce

None: the record uses the names of the pinned sources.

## Detail

Pinned lines 38-58 of writeup/arguments/executed-counts/step.c. No pinned code was built or run.
