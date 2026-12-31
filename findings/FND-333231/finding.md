---
id: "FND-333231"
type: "finding"
title: "orders.c passes unchecked aligned_alloc and malloc results to init and struct stores"
summary: "bench/ablations/orders/orders.c new_curve() hands an unchecked aligned_alloc() result to b->init() and then writes its constants (L58-60), and enter() assigns through an unchecked malloc() (L109-110)."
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
task: "TASK-993148"
lease: "LSE-382534"
pins:
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/bench/ablations/orders/orders.c"
    blob: "2af27e282fbba5b98d034d998aa85bb037a1951e"
    lines: "57-62"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/bench/ablations/orders/orders.c#L57-L62"
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/bench/ablations/orders/orders.c"
    blob: "2af27e282fbba5b98d034d998aa85bb037a1951e"
    lines: "106-112"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/bench/ablations/orders/orders.c#L106-L112"
links:
  - type: "about"
    target: "SPC-anthropic-000002-field-uarch"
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
claim: "In notes/000002-fast-p521-p384/bench/ablations/orders/orders.c at commit a9d52cd52f439085d5bcb306a8c318cd258878e9: new_curve() calls fastp_curve *c = aligned_alloc(64, (sizeof *c + 63) & ~(size_t)63); passes c to b->init(c, &work, bits, ...) and, unless fenced, writes ((curve *)c)->constants[PACE] (L58-60) without checking c. enter() does form *f = malloc(sizeof *f); *f = (form){b, c, op}; (L109-110), again without a NULL check. An allocation failure therefore makes the order ablation write through NULL inside the backend's init or the form store instead of failing with a message."
targets: ["SPC-anthropic-000002-field-uarch", "SPC-anthropic-000002-implementations"]
claimed_severity: "low"
severity_argument: "Low: confined to the order ablation, an offline tool of the note, not to any routine or proof. The defect turns bad input or a failed allocation or open into undefined behaviour rather than a clear error; no wrong figure is shown here."
assumptions:
  - "Static reading of bench/ablations/orders/orders.c at the pinned commit; nothing was built or run."
  - "No failure was provoked."
evidence: "Read the cited lines of bench/ablations/orders/orders.c (blob 2af27e28). Compared with files of the note that check, e.g. bench/uarch/uarch.h L87-88 and bench/ablations/scalar/calls.c L86-87. Checked every merged finding for this path: none. FND-308142 and FND-309549 report unchecked allocation in other files of this note. Read only; nothing of the pinned projects was built or run."
finder_confidence: 0.9
prior_art: "FND-308142 (bench/ablations/search/list.c) and FND-309549 (bench/ablations/shapes/shapes.c, turns.h) report the same class in other files. No merged finding names this file."
---

## What the text says

bench/ablations/orders/orders.c is the order ablation of the note.

## The issue

new_curve() calls fastp_curve *c = aligned_alloc(64, (sizeof *c + 63) & ~(size_t)63); passes c to b->init(c, &work, bits, ...) and, unless fenced, writes ((curve *)c)->constants[PACE] (L58-60) without checking c. enter() does form *f = malloc(sizeof *f); *f = (form){b, c, op}; (L109-110), again without a NULL check. An allocation failure therefore makes the order ablation write through NULL inside the backend's init or the form store instead of failing with a message.

## Does it matter

The tool is offline and its output is a set of timings or counts the note cites. The defect makes a failure undefined rather than reported.

## What would fix it

Check both allocations and abort with a message, as the code already does when init fails.

## Words I introduce

None: the record uses the names of the pinned sources.

## Detail

Pinned lines 57-62, 106-112 of bench/ablations/orders/orders.c. No pinned code was built or run.
