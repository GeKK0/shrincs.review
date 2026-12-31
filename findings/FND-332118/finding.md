---
id: "FND-332118"
type: "finding"
title: "faults_der.py divides os.cpu_count() without a None check and has no override"
summary: "notes/000002-fast-p521-p384/proofs/NistP/GoSmall/Words/faults_der.py L24 computes ThreadPoolExecutor(os.cpu_count() // 4 or 1); os.cpu_count() may return None, which makes the expression raise TypeError, and the script offers no variable to set the pool size instead."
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
task: "TASK-968989"
lease: "LSE-381210"
pins:
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/proofs/NistP/GoSmall/Words/faults_der.py"
    blob: "3254554e381fc5869b1f047158dc05a345077037"
    lines: "23-24"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/proofs/NistP/GoSmall/Words/faults_der.py#L23-L24"
links:
  - type: "about"
    target: "SPC-anthropic-000002-proofs-soundness"
  - type: "about"
    target: "SPC-anthropic-000002-implementations"
  - type: "cites"
    target: "FND-307312"
finding_type: "impl-bug"
claim: "In notes/000002-fast-p521-p384/proofs/NistP/GoSmall/Words/faults_der.py at commit a9d52cd52f439085d5bcb306a8c318cd258878e9, line 24 sizes its worker pool with ThreadPoolExecutor(os.cpu_count() // 4 or 1). The Python documentation of os.cpu_count() says it returns None if the number of CPUs is undetermined, and None // n raises TypeError. Here there is no override, so the pool size always comes from os.cpu_count(). The DER fault runner therefore stops with a traceback before running any case on a host where the count is undetermined."
targets: ["SPC-anthropic-000002-proofs-soundness", "SPC-anthropic-000002-implementations"]
claimed_severity: "low"
severity_argument: "Low: confined to an offline fault-injection or mutation runner of the note's proof tooling, not to any routine or proof statement. The effect is a crash of a check that the note uses as evidence, on hosts where os.cpu_count() returns None, instead of a run with a documented fallback."
assumptions:
  - "Static reading of proofs/NistP/GoSmall/Words/faults_der.py at the pinned commit; nothing was run."
  - "How often os.cpu_count() returns None on hosts that run these checks was not measured."
evidence: "Read line 24 of proofs/NistP/GoSmall/Words/faults_der.py (blob 3254554e) and its docstring. Python evaluates call arguments before the call, so os.environ.get(key, default) computes default unconditionally; os.cpu_count() is documented to return None when undetermined. Compared the note's other runners: proofs/NistP/Small/Rust/test/corpus.py, proofs/tools-aeneas/native.py and proofs/tools-machine/fuzz/fuzz.py pass os.cpu_count() undivided, which only fails when the variable is unset. Checked the merged findings: only FND-307312 reports this pattern, for notes/000015-processor-model/lean/sail/mutants.py; none names this file. Read only; nothing of the pinned projects was built or run."
finder_confidence: 0.93
prior_art: "FND-307312 reported the same eager division for note 000015's Sail mutation runner (notes/000015-processor-model/lean/sail/mutants.py), a different file. No merged finding names this file."
---

## What the text says

proofs/NistP/GoSmall/Words/faults_der.py is a DER fault runner of the note. It runs its cases in a thread or process pool whose size is computed at line 24.

## The issue

The pool size is ThreadPoolExecutor(os.cpu_count() // 4 or 1). os.cpu_count() may return None, and dividing None raises TypeError. The script has no variable that sets the pool size, so there is no way around it short of editing the file.

## Does it matter

The runner is offline tooling whose output the note cites for its proofs and tests. On a host where the CPU count is undetermined it fails with a traceback instead of running; no shipped routine is affected.

## What would fix it

Use (os.cpu_count() or 1) // 4 or 1, or add a JOBS variable read before the default.

## Words I introduce

None: the record uses the names of the pinned sources.

## Detail

Pinned line 24 of proofs/NistP/GoSmall/Words/faults_der.py. Python: os.environ.get('JOBS', None // 2) raises TypeError: unsupported operand type(s) for //: 'NoneType' and 'int' before get() is called. No pinned code was run.
