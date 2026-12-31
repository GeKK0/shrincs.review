---
id: "FND-332541"
type: "finding"
title: "bench.c writes through unchecked aligned_alloc and realloc results sized from -L or sysfs"
summary: "bench/bench.c sizes its eviction and pointer-walk buffers from the L2 size (user -L or sysfs), calls aligned_alloc() at L608 and L610 and writes them at once, and grows sample arrays with a = realloc(a, ...) at L673, all without NULL checks."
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
task: "TASK-971172"
lease: "LSE-381698"
pins:
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/bench/bench.c"
    blob: "b8654e196c031bff8d9c2c31b93a2f4856255e73"
    lines: "598-615"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/bench/bench.c#L598-L615"
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/bench/bench.c"
    blob: "b8654e196c031bff8d9c2c31b93a2f4856255e73"
    lines: "669-675"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/bench/bench.c#L669-L675"
links:
  - type: "about"
    target: "SPC-anthropic-000002-implementations"
  - type: "about"
    target: "SPC-anthropic-000002-field-uarch"
  - type: "cites"
    target: "FND-308142"
  - type: "cites"
    target: "FND-309549"
  - type: "cites"
    target: "FND-189287"
finding_type: "impl-bug"
claim: "In notes/000002-fast-p521-p384/bench/bench.c at commit a9d52cd52f439085d5bcb306a8c318cd258878e9: The cache set-up at L600-611 takes the L2 size in KiB from -L or from /sys/.../index2/size, sets evict_bytes = 2 * l2 and walk_bytes = lines * 64, calls aligned_alloc(4096, evict_bytes) at L608 and memset()s the result at L609, then calls aligned_alloc(4096, walk_bytes) at L610 and stores pointers into it at L611-612. Neither result is checked, and walk_bytes = (l2 / 128) * 64 need not be a multiple of 4096 as C11 7.22.3.1 requires of aligned_alloc. add() at L671-675 grows the sample array with a->v = realloc(a->v, ...) and writes a->v[a->n++] without checking, losing the old block and writing through NULL on failure. A large -L value or an allocation failure therefore crashes the main benchmark instead of reporting."
targets: ["SPC-anthropic-000002-implementations", "SPC-anthropic-000002-field-uarch"]
claimed_severity: "low"
severity_argument: "Low: confined to the main benchmark driver, an offline tool, not to any routine. Bad input or an allocation failure becomes a crash or memory corruption instead of an error message; the benchmark's figures are cited by the note, but no wrong figure is shown here."
assumptions:
  - "Static reading of bench/bench.c at the pinned commit; nothing was built or run."
  - "No allocation failure was provoked."
evidence: "Read the cited lines of bench/bench.c (blob b8654e19). Compared with files of the note that do check, e.g. bench/uarch/uarch.h L87-88 (mmap checked) and bench/ablations/scalar/calls.c L86-87 (fopen checked). Checked every merged finding for this path: none. FND-308142 and FND-309549 report unchecked allocation in other files of this note. Read only; nothing of the pinned projects was built or run."
finder_confidence: 0.9
prior_art: "FND-308142 (unchecked realloc in bench/ablations/search/list.c) and FND-309549 (unchecked aligned_alloc in bench/ablations/shapes/shapes.c and turns.h) cover other files. No merged finding names this file."
---

## What the text says

bench/bench.c is the main benchmark driver of the note.

## The issue

The cache set-up at L600-611 takes the L2 size in KiB from -L or from /sys/.../index2/size, sets evict_bytes = 2 * l2 and walk_bytes = lines * 64, calls aligned_alloc(4096, evict_bytes) at L608 and memset()s the result at L609, then calls aligned_alloc(4096, walk_bytes) at L610 and stores pointers into it at L611-612. Neither result is checked, and walk_bytes = (l2 / 128) * 64 need not be a multiple of 4096 as C11 7.22.3.1 requires of aligned_alloc. add() at L671-675 grows the sample array with a->v = realloc(a->v, ...) and writes a->v[a->n++] without checking, losing the old block and writing through NULL on failure. A large -L value or an allocation failure therefore crashes the main benchmark instead of reporting.

## Does it matter

The tool is offline and its output is a set of timings. The defect turns a bad argument or a refused allocation into undefined behaviour rather than a clear failure.

## What would fix it

Check both aligned_alloc() results and round walk_bytes up to a multiple of 4096; in add(), realloc into a temporary and stop with a message on NULL.

## Words I introduce

None: the record uses the names of the pinned sources.

## Detail

Pinned lines 598-615, 669-675 of bench/bench.c. No pinned code was built or run.
