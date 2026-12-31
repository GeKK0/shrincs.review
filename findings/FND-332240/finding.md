---
id: "FND-332240"
type: "finding"
title: "guard_test.c uses its two mmap results without checking MAP_FAILED"
summary: "code/small/tests/guard_test.c place() adds a page to an unchecked mmap() result (L30) and mprotect()s and writes through it; test_stack() memset()s an unchecked mmap() stack (L214-216)."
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
task: "TASK-968657"
lease: "LSE-381368"
pins:
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/code/small/tests/guard_test.c"
    blob: "b4e2c79820ddfb0b5c4b2bcef78bbb0c3599b6c1"
    lines: "24-36"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/code/small/tests/guard_test.c#L24-L36"
links:
  - type: "about"
    target: "SPC-anthropic-000002-constant-time"
  - type: "about"
    target: "SPC-anthropic-000002-implementations"
  - type: "about"
    target: "SPC-anthropic-000002-proofs-soundness"
  - type: "cites"
    target: "FND-308005"
finding_type: "impl-bug"
claim: "In notes/000002-fast-p521-p384/code/small/tests/guard_test.c at commit a9d52cd52f439085d5bcb306a8c318cd258878e9: place() at L30 sets r->at = (uint8_t *)mmap(0, ROOM + 2 * page, PROT_NONE, ...) + page and then calls mprotect(r->at, ...) and memcpy() or memset() at L32-34 without checking that mmap() succeeded or that mprotect() returned 0. test_stack() at L214 maps a 2 * PAGES * page stack and memset()s it at L216, again without a MAP_FAILED check. If a mapping is refused, the guard test computes pointers from (void *)-1 and faults or writes elsewhere instead of failing with a message, and a fault at that point can be mistaken for the guard-page fault the test is built to provoke."
targets: ["SPC-anthropic-000002-constant-time", "SPC-anthropic-000002-implementations", "SPC-anthropic-000002-proofs-soundness"]
claimed_severity: "low"
severity_argument: "Low: confined to the guard-page test, a test or benchmark tool, not to any shipped routine or proof statement. The effect is a crash or writes through an invalid pointer on hosts that refuse the mapping or allocation, instead of a clear failure; no wrong result has been observed."
assumptions:
  - "Static reading of notes/000002-fast-p521-p384/code/small/tests/guard_test.c at the pinned commit; nothing was built or run."
  - "Hosts that refuse these mappings were not tested."
evidence: "Read the cited lines of notes/000002-fast-p521-p384/code/small/tests/guard_test.c (blob b4e2c798) and every use of the mapping that follows them. Compared with files of the same notes that do check: bench/uarch/uarch.h L87-88 and bench/ct/marked.c L97-98 and L309-310 test MAP_FAILED. Checked every merged finding for this path: none. Read only; nothing of the pinned projects was built or run."
finder_confidence: 0.92
prior_art: "Related findings on other files: FND-308005 and FND-308008 (unchecked mmap results in other files of this note). No merged finding names this file."
---

## What the text says

notes/000002-fast-p521-p384/code/small/tests/guard_test.c is the guard-page test. It sets up memory with mmap() before doing its work.

## The issue

place() at L30 sets r->at = (uint8_t *)mmap(0, ROOM + 2 * page, PROT_NONE, ...) + page and then calls mprotect(r->at, ...) and memcpy() or memset() at L32-34 without checking that mmap() succeeded or that mprotect() returned 0. test_stack() at L214 maps a 2 * PAGES * page stack and memset()s it at L216, again without a MAP_FAILED check. If a mapping is refused, the guard test computes pointers from (void *)-1 and faults or writes elsewhere instead of failing with a message, and a fault at that point can be mistaken for the guard-page fault the test is built to provoke.

## Does it matter

The tool's verdict or timing is evidence the notes rely on. A refused mapping turns into undefined behaviour instead of a reported failure, so a run on such a host can fault in an unrelated place or, for the guard and oracle tests, produce a misleading outcome.

## What would fix it

Check both mmap() results against MAP_FAILED and the mprotect() results, and stop with a distinct message before any guard check.

## Words I introduce

None: the record uses the names of the pinned sources.

## Detail

Pinned lines 24-36 of notes/000002-fast-p521-p384/code/small/tests/guard_test.c. No pinned code was built or run.
