---
id: "FND-333233"
type: "finding"
title: "OpenSSL baseline adapter writes through unchecked calloc results in prepare()"
summary: "bench/baselines/libcrypto.c prepare() and fe_prepare() allocate their state and per-item arrays with calloc() (L55, L61, L191-192) and write through them at once without NULL checks."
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
task: "TASK-976888"
lease: "LSE-382536"
pins:
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/bench/baselines/libcrypto.c"
    blob: "598777653adda5f41f2812cbc2770417fcdd7acc"
    lines: "53-66"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/bench/baselines/libcrypto.c#L53-L66"
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/bench/baselines/libcrypto.c"
    blob: "598777653adda5f41f2812cbc2770417fcdd7acc"
    lines: "188-196"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/bench/baselines/libcrypto.c#L188-L196"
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
claim: "In notes/000002-fast-p521-p384/bench/baselines/libcrypto.c at commit a9d52cd52f439085d5bcb306a8c318cd258878e9: prepare() does struct state *s = calloc(1, sizeof *s); s->in = in, ... (L55-56) and later s->item = calloc(n, sizeof *s->item) followed by writes to s->item[i] in the loop (L61-66); fe_prepare() does s = calloc(1, sizeof *s); s->len = ..., s->fe = calloc(n, sizeof *s->fe) and fills s->fe[i][w] byte by byte (L191-196). None of these results is checked, so a large batch n or memory pressure makes the baseline adapter used for the note's OpenSSL comparison write through NULL."
targets: ["SPC-anthropic-000002-formulas-math", "SPC-anthropic-000002-implementations"]
claimed_severity: "low"
severity_argument: "Low: confined to the OpenSSL baseline adapter, an offline tool of the note, not to any routine or proof. The defect turns bad input or a failed allocation or open into undefined behaviour rather than a clear error; no wrong figure is shown here."
assumptions:
  - "Static reading of bench/baselines/libcrypto.c at the pinned commit; nothing was built or run."
  - "No failure was provoked."
evidence: "Read the cited lines of bench/baselines/libcrypto.c (blob 59877765). Compared with files of the note that check, e.g. bench/uarch/uarch.h L87-88 and bench/ablations/scalar/calls.c L86-87. Checked every merged finding for this path: none. FND-308142 and FND-309549 report unchecked allocation in other files of this note. Read only; nothing of the pinned projects was built or run."
finder_confidence: 0.9
prior_art: "FND-308142 (bench/ablations/search/list.c) and FND-309549 (bench/ablations/shapes/shapes.c, turns.h) report the same class in other files. No merged finding names this file."
---

## What the text says

bench/baselines/libcrypto.c is the OpenSSL baseline adapter of the note.

## The issue

prepare() does struct state *s = calloc(1, sizeof *s); s->in = in, ... (L55-56) and later s->item = calloc(n, sizeof *s->item) followed by writes to s->item[i] in the loop (L61-66); fe_prepare() does s = calloc(1, sizeof *s); s->len = ..., s->fe = calloc(n, sizeof *s->fe) and fills s->fe[i][w] byte by byte (L191-196). None of these results is checked, so a large batch n or memory pressure makes the baseline adapter used for the note's OpenSSL comparison write through NULL.

## Does it matter

The tool is offline and its output is a set of timings or counts the note cites. The defect makes a failure undefined rather than reported.

## What would fix it

Check each calloc() and return NULL so that the harness reports the failure.

## Words I introduce

None: the record uses the names of the pinned sources.

## Detail

Pinned lines 53-66, 188-196 of bench/baselines/libcrypto.c. No pinned code was built or run.
