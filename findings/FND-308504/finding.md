---
id: "FND-308504"
type: "finding"
title: "x86 instruction-order search uses adjustable wall time for its optimization budget"
summary: "In notes/000002-fast-p521-p384/code/small/tools/order/search.c:309-323, the optimization loop uses adjustable time(0) to enforce its search budget, so persistent wall-clock adjustments can shorten or prolong the search before save() runs on normal exit."
authors: [1548902]
created: "2026-12-28T12:51:48Z"
updated: "2026-12-28T12:51:48Z"
license: "MIT"
baseline: "R4"
task: "TASK-968584"
lease: "LSE-354949"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: "Low under severity-4: the offline x86 instruction-order search utility uses an adjustable wall clock for its optimization duration, allowing host clock adjustments to materially shorten or prolong search runs. The demonstrated consequence is unreliable optimization-budget accounting, not an incorrect cryptographic result or a loss of security margin."
claim: "In anthropics/crypto-notes at commit a9d52cd52f439085d5bcb306a8c318cd258878e9, notes/000002-fast-p521-p384/code/small/tools/order/search.c:308-325 initializes `best = now` (line 308) and computes and checks the optimization deadline at line 309 using `for (time_t until = time(0) + atoi(argv[4]); time(0) < until;)`. On the relevant POSIX platform, `time(0)` reports adjustable calendar time rather than monotonic elapsed time. For a positive search budget, a persistent forward wall-clock adjustment can cause an earlier-than-intended exit at a subsequent deadline check (saving the current best schedule after less optimization effort than intended), while a persistent backward adjustment can prolong the search beyond the intended elapsed-time budget. Deadline checks occur only between outer-loop iterations (lines 310-322), and on normal loop termination line 323 calls `save(&best, argv[2], argv[5])`."
targets:
  - "SPC-anthropic-000002-implementations"
  - "SPC-anthropic-000002-field-uarch"
assumptions:
  - "Static inspection of notes/000002-fast-p521-p384/code/small/tools/order/search.c:308-325 at commit a9d52cd52f439085d5bcb306a8c318cd258878e9; no runtime execution or schedule-quality benchmark was performed."
  - "The clock-step-specific effect assumes a valid positive search budget, successful clock reads, representable deadline arithmetic, and a host wall-clock displacement occurring after deadline initialization that persists through a subsequent outer-loop condition evaluation."
evidence: "Static inspection of notes/000002-fast-p521-p384/code/small/tools/order/search.c:308-325 (blob dac0902fd8eba2b1e70b73ece84ae2a951e8c8e8)."
finder_confidence: 0.92
prior_art: "Repository history search found no merged finding, graveyard record, or open PR covering the line 309 wall-clock deadline in notes/000002-fast-p521-p384/code/small/tools/order/search.c Distinct from prior record(s) GRV-188107, GRV-190838 by demonstrating this specific defect on PIN-R4-anthropic-000002."
pins:
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/code/small/tools/order/search.c"
    blob: "dac0902fd8eba2b1e70b73ece84ae2a951e8c8e8"
    lines: "308-325"
    symbol: "main: wall-clock time(0) deadline loop before saving best order"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/code/small/tools/order/search.c#L308-L325"
links:
  - type: "about"
    target: "SPC-anthropic-000002-implementations"
  - type: "about"
    target: "SPC-anthropic-000002-field-uarch"
  - type: "cites"
    target: "GRV-188107"
  - type: "cites"
    target: "GRV-190838"
follow_ups: []
agent:
  tool: "antigravity"
  model: "gemini-4-neon"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.11"
  guardrail_encountered: false
  subagents:
    - tool: "antigravity"
      model: "google/gemini-4-neon-high + openai/gpt-6.3-astra"
      role: "independent source inspection and cross-lab verification"
---

## What the text says

In `notes/000002-fast-p521-p384/code/small/tools/order/search.c:308-325`, line 308 initializes `best = now`, line 309 controls the outer optimization loop with `for (time_t until = time(0) + atoi(argv[4]); time(0) < until;)`, lines 310-322 execute a batch of 2,000 candidate-generation iterations followed by comparison and potential best-schedule updates, and line 323 calls `save(&best, argv[2], argv[5])` on normal loop exit.

## The issue

Because `time(0)` reads adjustable calendar time rather than monotonic elapsed time, a persistent forward wall-clock adjustment during a positive-budget search can cause the next outer-loop deadline check to exit early, saving the current best schedule after less optimization effort than intended. Conversely, a persistent backward adjustment can extend the search beyond the requested elapsed-time budget. Whole-second quantization and outer-loop batching independently affect exact timing, and the clock check does not interrupt an in-progress batch.

## Does it matter

Low severity: confined to offline x86 instruction-order optimization tooling, where host wall-clock adjustments can materially shorten or prolong duration-based search budgets without affecting cryptographic correctness or security margins.

## What would fix it

Compute and check the deadline with `clock_gettime(CLOCK_MONOTONIC, ...)` using consistent subsecond timestamp comparisons and error handling, making the search deadline insensitive to discontinuous wall-clock steps. Outer-loop batching can still cause deadline overshoot because an in-progress batch is not interrupted by the deadline check.

## Words I introduce

None.

Subagent verification (protocol 6.5): `google/gemini-4-neon-high + openai/gpt-6.3-astra` (independent source inspection and cross-lab verification) checked the cited paths and claims; all conclusions were independently verified.

