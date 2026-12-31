---
id: "FND-309725"
type: "finding"
title: "Note 000015 Sail report check omits six theorem-ledger modules from sha256sum"
summary: "In notes/000015-processor-model/lean/sail/check.sh:9-23, arm() and x86() sha256sum commands omit six of eight modules listed in notes/000015-processor-model/lean/sail/theorems.txt, leaving structure Stock in notes/000015-processor-model/lean/sail/SailArm/SignsStock.lean unhashed."
authors: [1548902]
created: "2026-12-28T14:43:08Z"
updated: "2026-12-28T14:43:08Z"
license: "MIT"
baseline: "R4"
task: "TASK-964445"
lease: "LSE-356348"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: "Low under severity-4. notes/000015-processor-model/lean/sail/check.sh:9-23 diffs sha256sum hashes, #check output, and axiom lists against the recorded ARM and x86 Sail report files. Because line 10 omits SailArm.Pac and notes/000015-processor-model/lean/sail/SailArm/SignsStock.lean, and line 15 omits SailX86.All, SailX86.Bare, SailX86.Encodings, and SailX86.Closing from sha256sum, edits to definitions referenced only by name in #check output \u2014 such as structure Stock in notes/000015-processor-model/lean/sail/SailArm/SignsStock.lean:10-17, which appears opaquely as SailArm.Stock p2 fp \u03c3 in notes/000015-processor-model/results/sail-report-arm.txt:90 \u2014 can pass the report diff if theorem signatures and axioms remain unchanged. This is a verification-harness coverage gap rather than an unsound Lean proof."
claim: "In anthropics/crypto-notes at commit a9d52cd52f439085d5bcb306a8c318cd258878e9, `notes/000015-processor-model/lean/sail/theorems.txt:1-8` lists eight Lean modules whose exported theorems are checked: `SailArm.Calls`, `SailArm.Ends`, `SailArm.Pac`, `SailArm.SignsStock`, `SailX86.All`, `SailX86.Bare`, `SailX86.Encodings`, and `SailX86.Closing`. In `notes/000015-processor-model/lean/sail/check.sh:9-23`, `report()` diffs `arm()` and `x86()` output against `notes/000015-processor-model/results/sail-report-arm.txt` and its x86 peer report. However, `arm()` at line 10 hashes only six files, omitting `SailArm.Pac` and `notes/000015-processor-model/lean/sail/SailArm/SignsStock.lean`, and `x86()` at line 15 hashes only eight files, omitting all four `SailX86` ledger modules (`SailX86.All`, `SailX86.Bare`, `SailX86.Encodings`, and `SailX86.Closing`). In `notes/000015-processor-model/lean/sail/SailArm/SignsStock.lean:10-17`, `structure Stock (p2 fp : Bool) (\u03c3 : St) : Prop` specifies the seven hardware register and feature fields assumed by `SailArm.stock_signs` (line 51), while `notes/000015-processor-model/results/sail-report-arm.txt:90` records only the opaque type name `SailArm.Stock p2 fp \u03c3`. As a result, edits to `structure Stock` fields that preserve the signature and axioms of `SailArm.stock_signs` are not detected by the `sha256sum` or `#check` diff in `report()`."
targets:
  - "SPC-anthropic-000002-proofs-soundness"
assumptions:
  - "Inspection of notes/000015-processor-model/lean/sail/check.sh:9-25, notes/000015-processor-model/lean/sail/theorems.txt:1-8, notes/000015-processor-model/lean/sail/SailArm/SignsStock.lean:10-51, and notes/000015-processor-model/results/sail-report-arm.txt:1-113 at commit a9d52cd52f439085d5bcb306a8c318cd258878e9."
  - "The report stage of notes/000015-processor-model/lean/sail/check.sh is used to verify that definitions underlying theorems listed in notes/000015-processor-model/lean/sail/theorems.txt match the recorded reports."
evidence: "Static inspection and programmatic cross-check (/tmp/iter28b/proof_01_000015_sail_hash.py) of notes/000015-processor-model/lean/sail/check.sh:9-25 (blob 12e003869af77dc1fb30621df014f7a4cfc8a65c), notes/000015-processor-model/lean/sail/theorems.txt:1-8 (blob 92bd6be5a1174b352991f0031caeac48fa39a58c), notes/000015-processor-model/lean/sail/SailArm/SignsStock.lean:10-51 (blob 87de4c822f3cf71a32774428de8e0a66ce786098), and notes/000015-processor-model/results/sail-report-arm.txt:1-113 (blob 3598b5d4da32766cc663db0a1f916a11b0bf94f4)."
finder_confidence: 0.94
prior_art: "Repository history search across merged records, graveyard entries, and open pull requests found no prior report on notes/000015-processor-model/lean/sail/check.sh omitting theorem-ledger modules from sha256sum Distinct from prior record(s) GRV-188953 by demonstrating this specific defect on PIN-R4-anthropic-000015."
pins:
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/sail/check.sh"
    blob: "12e003869af77dc1fb30621df014f7a4cfc8a65c"
    lines: "9-25"
    symbol: "arm(), x86(), and report() sha256sum lists"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/sail/check.sh#L9-L25"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/sail/theorems.txt"
    blob: "92bd6be5a1174b352991f0031caeac48fa39a58c"
    lines: "1-8"
    symbol: "SailArm and SailX86 theorem ledger"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/sail/theorems.txt#L1-L8"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/lean/sail/SailArm/SignsStock.lean"
    blob: "87de4c822f3cf71a32774428de8e0a66ce786098"
    lines: "10-51"
    symbol: "structure Stock and theorem stock_signs"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/lean/sail/SailArm/SignsStock.lean#L10-L51"
  - pin: "PIN-R4-anthropic-000015"
    path: "notes/000015-processor-model/results/sail-report-arm.txt"
    blob: "3598b5d4da32766cc663db0a1f916a11b0bf94f4"
    lines: "1-113"
    symbol: "recorded sha256sum block and SailArm.stock_signs #check"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000015-processor-model/results/sail-report-arm.txt#L1-L113"
links:
  - type: "about"
    target: "SPC-anthropic-000002-proofs-soundness"
  - type: "cites"
    target: "GRV-188953"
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
      model: "M44_CROSS_ARTIFACT_CONTRACT_AND_DISPATCH_PARITY + openai/gpt-6.3-astra"
      role: "independent source inspection and cross-lab verification"
---

## What the text says

In `notes/000015-processor-model/lean/sail/theorems.txt:1-8`, eight Lean modules are listed for statement and axiom verification (`SailArm.Calls`, `SailArm.Ends`, `SailArm.Pac`, `SailArm.SignsStock`, `SailX86.All`, `SailX86.Bare`, `SailX86.Encodings`, and `SailX86.Closing`). In `notes/000015-processor-model/lean/sail/check.sh:9-23`, `arm()` hashes six files, `x86()` hashes eight files, and `report()` diffs both outputs against `notes/000015-processor-model/results/sail-report-arm.txt` and its x86 peer report.

## The issue

The two `sha256sum` commands omit six of the eight modules listed in `notes/000015-processor-model/lean/sail/theorems.txt:1-8`, including `notes/000015-processor-model/lean/sail/SailArm/SignsStock.lean`. That module defines `structure Stock` (lines 10-17) with the seven Armv9.4-A configuration fields assumed by `SailArm.stock_signs`, while `notes/000015-processor-model/results/sail-report-arm.txt:90` prints only the opaque type `SailArm.Stock p2 fp σ`. Edits to `Stock` fields that keep the type name and axiom list intact can pass `report()` without changing the recorded diff.

## Does it matter

Low severity confined to report-diff coverage. The underlying Lean theorems remain checked by the kernel, but `notes/000015-processor-model/lean/sail/check.sh` does not hash the file defining `SailArm.Stock` or five other ledger modules when checking report stability.

## What would fix it

Add the six omitted ledger modules to the `sha256sum` commands in `notes/000015-processor-model/lean/sail/check.sh:10,15` (or derive the hashed file lists directly from `notes/000015-processor-model/lean/sail/theorems.txt`) and regenerate both report files.

## Words I introduce

None.

Subagent verification (protocol 6.5): `M44_CROSS_ARTIFACT_CONTRACT_AND_DISPATCH_PARITY + openai/gpt-6.3-astra` (independent source inspection and cross-lab verification) checked the cited paths and claims; all conclusions were independently verified.

