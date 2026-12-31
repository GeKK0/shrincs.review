---
id: "FND-333230"
type: "finding"
title: "Search trace reader memsets a 4M-cell hash table from an unchecked malloc"
summary: "bench/ablations/search/trace.c tables() allocates the 2^22-cell hash table with malloc((mask + 1) * sizeof *H) (L22) and the reader later memsets it (L41) and probes it (L16-17) without ever checking the allocation."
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
task: "TASK-993115"
lease: "LSE-382533"
pins:
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/bench/ablations/search/trace.c"
    blob: "57f65abca03f848c057c8e5bbb0fe2eee44930dd"
    lines: "13-22"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/bench/ablations/search/trace.c#L13-L22"
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/bench/ablations/search/trace.c"
    blob: "57f65abca03f848c057c8e5bbb0fe2eee44930dd"
    lines: "38-42"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/bench/ablations/search/trace.c#L38-L42"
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
claim: "In notes/000002-fast-p521-p384/bench/ablations/search/trace.c at commit a9d52cd52f439085d5bcb306a8c318cd258878e9: tables() at L22 does if (!H) H = malloc((mask + 1) * sizeof *H) with mask = (1 << 22) - 1 (L13), about 4.2 million cells of 24 bytes, roughly 100 MB. The result is never checked: the reset at L41 calls memset(H, 0, (mask + 1) * sizeof *H) and the lookup at L15-18 reads and writes H[h]. If the allocation fails, the trace reader of the instruction-order search writes through NULL instead of reporting that it lacks memory."
targets: ["SPC-anthropic-000002-formulas-math", "SPC-anthropic-000002-proofs-soundness"]
claimed_severity: "low"
severity_argument: "Low: confined to the instruction-order search's trace reader, an offline tool of the note, not to any routine or proof. The defect turns bad input or a failed allocation or open into undefined behaviour rather than a clear error; no wrong figure is shown here."
assumptions:
  - "Static reading of bench/ablations/search/trace.c at the pinned commit; nothing was built or run."
  - "No failure was provoked."
evidence: "Read the cited lines of bench/ablations/search/trace.c (blob 57f65abc). Compared with files of the note that check, e.g. bench/uarch/uarch.h L87-88 and bench/ablations/scalar/calls.c L86-87. Checked every merged finding for this path: none. FND-308142 and FND-309549 report unchecked allocation in other files of this note. Read only; nothing of the pinned projects was built or run."
finder_confidence: 0.9
prior_art: "FND-308142 (bench/ablations/search/list.c) and FND-309549 (bench/ablations/shapes/shapes.c, turns.h) report the same class in other files. No merged finding names this file."
---

## What the text says

bench/ablations/search/trace.c is the instruction-order search's trace reader of the note.

## The issue

tables() at L22 does if (!H) H = malloc((mask + 1) * sizeof *H) with mask = (1 << 22) - 1 (L13), about 4.2 million cells of 24 bytes, roughly 100 MB. The result is never checked: the reset at L41 calls memset(H, 0, (mask + 1) * sizeof *H) and the lookup at L15-18 reads and writes H[h]. If the allocation fails, the trace reader of the instruction-order search writes through NULL instead of reporting that it lacks memory.

## Does it matter

The tool is offline and its output is a set of timings or counts the note cites. The defect makes a failure undefined rather than reported.

## What would fix it

Check the malloc() result in tables() and stop with a message; calloc() would also make the later memset unnecessary.

## Words I introduce

None: the record uses the names of the pinned sources.

## Detail

Pinned lines 13-22, 38-42 of bench/ablations/search/trace.c. No pinned code was built or run.
