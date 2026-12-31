---
id: "FND-332117"
type: "finding"
title: "faults.py divides os.cpu_count() eagerly, so setting JOBS cannot avoid a TypeError"
summary: "notes/000002-fast-p521-p384/proofs/NistP/GoSmall/Trace/faults.py L90 computes int(os.environ.get('JOBS', max(1, os.cpu_count() // 2))); Python evaluates the default before get(), and os.cpu_count() may return None, so the script raises TypeError on such hosts even when JOBS is given."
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
task: "TASK-968371"
lease: "LSE-381209"
pins:
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/proofs/NistP/GoSmall/Trace/faults.py"
    blob: "09f965e41d76c8ff096041585f12b07e40884c4f"
    lines: "89-90"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/proofs/NistP/GoSmall/Trace/faults.py#L89-L90"
links:
  - type: "about"
    target: "SPC-anthropic-000002-proofs-soundness"
  - type: "about"
    target: "SPC-anthropic-000002-implementations"
  - type: "cites"
    target: "FND-307312"
finding_type: "impl-bug"
claim: "In notes/000002-fast-p521-p384/proofs/NistP/GoSmall/Trace/faults.py at commit a9d52cd52f439085d5bcb306a8c318cd258878e9, line 90 sizes its worker pool with int(os.environ.get('JOBS', max(1, os.cpu_count() // 2))). The Python documentation of os.cpu_count() says it returns None if the number of CPUs is undetermined, and None // n raises TypeError. Here the default argument of os.environ.get('JOBS', ...) is evaluated before get() runs, so os.cpu_count() // n is computed even when JOBS is set. The Go trace fault runner therefore stops with a traceback before running any case on a host where the count is undetermined."
targets: ["SPC-anthropic-000002-proofs-soundness", "SPC-anthropic-000002-implementations"]
claimed_severity: "low"
severity_argument: "Low: confined to an offline fault-injection or mutation runner of the note's proof tooling, not to any routine or proof statement. The effect is a crash of a check that the note uses as evidence, on hosts where os.cpu_count() returns None, instead of a run with a documented fallback."
assumptions:
  - "Static reading of proofs/NistP/GoSmall/Trace/faults.py at the pinned commit; nothing was run."
  - "How often os.cpu_count() returns None on hosts that run these checks was not measured."
evidence: "Read line 90 of proofs/NistP/GoSmall/Trace/faults.py (blob 09f965e4) and its docstring. Python evaluates call arguments before the call, so os.environ.get(key, default) computes default unconditionally; os.cpu_count() is documented to return None when undetermined. Compared the note's other runners: proofs/NistP/Small/Rust/test/corpus.py, proofs/tools-aeneas/native.py and proofs/tools-machine/fuzz/fuzz.py pass os.cpu_count() undivided, which only fails when the variable is unset. Checked the merged findings: only FND-307312 reports this pattern, for notes/000015-processor-model/lean/sail/mutants.py; none names this file. Read only; nothing of the pinned projects was built or run."
finder_confidence: 0.93
prior_art: "FND-307312 reported the same eager division for note 000015's Sail mutation runner (notes/000015-processor-model/lean/sail/mutants.py), a different file. No merged finding names this file."
---

## What the text says

proofs/NistP/GoSmall/Trace/faults.py is a Go trace fault runner of the note. It runs its cases in a thread or process pool whose size is computed at line 90.

## The issue

The pool size is int(os.environ.get('JOBS', max(1, os.cpu_count() // 2))). os.cpu_count() may return None, and dividing None raises TypeError. Because Python evaluates the default argument of os.environ.get() before the call, the division happens even when JOBS is set, so the variable the script offers for the pool size does not help.

## Does it matter

The runner is offline tooling whose output the note cites for its proofs and tests. On a host where the CPU count is undetermined it fails with a traceback instead of running; no shipped routine is affected.

## What would fix it

Read JOBS first and compute the default only when it is absent, with a fallback for None, for example int(os.environ.get('JOBS') or max(1, (os.cpu_count() or 2) // n)).

## Words I introduce

None: the record uses the names of the pinned sources.

## Detail

Pinned line 90 of proofs/NistP/GoSmall/Trace/faults.py. Python: os.environ.get('JOBS', None // 2) raises TypeError: unsupported operand type(s) for //: 'NoneType' and 'int' before get() is called. No pinned code was run.
