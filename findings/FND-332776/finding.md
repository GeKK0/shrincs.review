---
id: "FND-332776"
type: "finding"
title: "Benchmark adapter small.c writes through unchecked calloc results in prepare()"
summary: "bench/small.c prepare() allocates its state with calloc(1, sizeof *s) and its signature arrays with calloc(n * EACH, ...) or calloc(n, ...) (L61, L66, L73) and writes through them at once without NULL checks."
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
task: "TASK-975974"
lease: "LSE-381977"
pins:
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/bench/small.c"
    blob: "ac0845db28455dd0b6087259f3d95580289b0969"
    lines: "59-80"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/bench/small.c#L59-L80"
links:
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
claim: "In notes/000002-fast-p521-p384/bench/small.c at commit a9d52cd52f439085d5bcb306a8c318cd258878e9: prepare() does struct state *s = calloc(1, sizeof *s); and s->in = in, s->n = n (L61-63), then for verify_table s->sig = calloc(n * EACH, sizeof *s->sig) and for verify_one s->sig = calloc(n, sizeof *s->sig), and passes s->sig[...] to fastp_sign() as an output (L66-69, L73-76). None of the calloc() results is checked, so a batch size n large enough for the allocation to fail, or memory pressure, makes the adapter write through NULL inside the benchmark harness."
targets: ["SPC-anthropic-000002-implementations"]
claimed_severity: "low"
severity_argument: "Low: confined to the C benchmark adapter, an offline tool of the note, not to any routine or proof. The defect turns bad input or a failed allocation or open into undefined behaviour rather than a clear error; no wrong figure is shown here."
assumptions:
  - "Static reading of bench/small.c at the pinned commit; nothing was built or run."
  - "No failure was provoked."
evidence: "Read the cited lines of bench/small.c (blob ac0845db). Compared with files of the note that check, e.g. bench/uarch/uarch.h L87-88 and bench/ablations/scalar/calls.c L86-87. Checked every merged finding for this path: none. FND-308142 and FND-309549 report unchecked allocation in other files of this note. Read only; nothing of the pinned projects was built or run."
finder_confidence: 0.9
prior_art: "FND-308142 (bench/ablations/search/list.c) and FND-309549 (bench/ablations/shapes/shapes.c, turns.h) report the same class in other files. No merged finding names this file."
---

## What the text says

bench/small.c is the C benchmark adapter of the note.

## The issue

prepare() does struct state *s = calloc(1, sizeof *s); and s->in = in, s->n = n (L61-63), then for verify_table s->sig = calloc(n * EACH, sizeof *s->sig) and for verify_one s->sig = calloc(n, sizeof *s->sig), and passes s->sig[...] to fastp_sign() as an output (L66-69, L73-76). None of the calloc() results is checked, so a batch size n large enough for the allocation to fail, or memory pressure, makes the adapter write through NULL inside the benchmark harness.

## Does it matter

The tool is offline and its output is a set of timings or counts the note cites. The defect makes a failure undefined rather than reported.

## What would fix it

Check each calloc() and return NULL or a failure flag that the harness reports.

## Words I introduce

None: the record uses the names of the pinned sources.

## Detail

Pinned lines 59-80 of bench/small.c. No pinned code was built or run.
