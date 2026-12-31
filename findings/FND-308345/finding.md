---
id: "FND-308345"
type: "finding"
title: "Scalar DAG writer relies on implicit finalization before GNU as and on output"
summary: "In notes/000002-fast-p521-p384/bench/ablations/scalar/dag.py:314-321, write() writes temporary assembly without closing before invoking as (L315) and writes the output plan unclosed after truncating open() (L321), risking incomplete assembly or lost close errors."
authors: [1548902]
created: "2026-12-28T12:43:29Z"
updated: "2026-12-28T12:43:29Z"
license: "MIT"
baseline: "R4"
task: "TASK-964175"
lease: "LSE-354779"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: "Low under severity-4: offline benchmark-generation reliability defects where missing explicit close boundaries before external assembly and on final output can obscure close-time I/O errors, fail under deferred finalization, or truncate the destination before StopIteration. No cryptographic or security impact is demonstrated."
claim: "In notes/000002-fast-p521-p384/bench/ablations/scalar/dag.py:279-321 (commit a9d52cd52f439085d5bcb306a8c318cd258878e9), `write()` enters `TemporaryDirectory()` at line 314, writes temporary assembly through bare `open(d + \"/a.s\", \"w\").write(...)` at line 315, and immediately invokes `subprocess.run([\"as\", \"-o\", d + \"/a.o\", d + \"/a.s\"], check=True)` on the same line without explicitly flushing or closing the writer. Line 316 disassembles `a.o` via `objdump -dw`, line 317 builds the `code` iterator, and line 321 opens the destination in truncating mode via bare `open(path, \"w\").write(...)` while evaluating `next(code)` inside the write argument. Python does not guarantee immediate finalization of unreachable file objects across implementations, so a runtime with deferred finalization may invoke `as` before buffered assembly bytes are visible. Errors encountered only during implicit flush or close at lines 315 or 321 may also fail to propagate synchronously to the caller. Additionally, if incomplete assembly yields fewer decoded instructions than required, `next(code)` at line 321 can raise `StopIteration` after `path` has already been truncated."
targets:
  - "SPC-anthropic-000002-implementations"
assumptions:
  - "Static inspection of notes/000002-fast-p521-p384/bench/ablations/scalar/dag.py:279-321 at commit a9d52cd52f439085d5bcb306a8c318cd258878e9; no Python script or assembler was executed."
  - "Delayed visibility before `as` applies on Python implementations with deferred finalization; obscured close errors apply when an I/O error occurs during implicit finalization rather than during the explicit `write()` call."
evidence: "Static inspection of notes/000002-fast-p521-p384/bench/ablations/scalar/dag.py:279-321 (blob 555db8cd8f9b4d93702a8e728dd303d1d2a2e9e0)."
finder_confidence: 0.92
prior_art: "Repository history search found no merged finding, graveyard record, or open PR covering notes/000002-fast-p521-p384/bench/ablations/scalar/dag.py Distinct from prior record(s) GRV-188107 by demonstrating this specific defect on PIN-R4-anthropic-000002."
pins:
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/bench/ablations/scalar/dag.py"
    blob: "555db8cd8f9b4d93702a8e728dd303d1d2a2e9e0"
    lines: "279-321"
    symbol: "write"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/bench/ablations/scalar/dag.py#L279-L321"
links:
  - type: "about"
    target: "SPC-anthropic-000002-implementations"
  - type: "cites"
    target: "GRV-188107"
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

In `notes/000002-fast-p521-p384/bench/ablations/scalar/dag.py:279-321`, `write()` enters `TemporaryDirectory()` at line 314, executes bare `open(d + "/a.s", "w").write(...)` immediately followed on line 315 by `subprocess.run(["as", "-o", d + "/a.o", d + "/a.s"], check=True)`, builds the `code` iterator from `objdump` at lines 316-317, and writes the final plan via bare `open(path, "w").write(...)` evaluating `next(code)` at line 321.

## The issue

Neither write explicitly flushes or closes the file handle. Because Python does not guarantee immediate finalization of unreachable file objects across implementations, a runtime with deferred finalization may run `as` at line 315 before buffered assembly bytes are visible. Close-time I/O errors occurring only during implicit finalization at lines 315 or 321 may also fail to propagate synchronously. Moreover, if incomplete assembly yields fewer decoded instructions than required, `next(code)` at line 321 can raise `StopIteration` after `open(path, "w")` has already truncated the destination.

## Does it matter

Low severity: confined to offline benchmark-generation tooling with no demonstrated cryptographic or security impact. Missing close boundaries and eager destination truncation risk assembly failures under deferred finalization, obscured close errors, or truncated plan files.

## What would fix it

Wrap the line 315 temporary assembly write in a `with open(d + "/a.s", "w") as fh:` block before calling `as`, construct the complete output payload before opening `path`, and write `path` inside a `with open(path, "w") as fh:` block.

## Words I introduce

None.

Subagent verification (protocol 6.5): `google/gemini-4-neon-high + openai/gpt-6.3-astra` (independent source inspection and cross-lab verification) checked the cited paths and claims; all conclusions were independently verified.

