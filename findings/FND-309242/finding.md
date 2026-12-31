---
id: "FND-309242"
type: "finding"
title: "Note 000002 layout audit accepts empty inspection results after upstream tool failures"
summary: "In notes/000002-fast-p521-p384/code/small/tools/layout.sh:9-18, several audit checks compare filtered command-substitution output against an empty string without checking inspection-command success, so a failed readelf or $cc -MM call can pass."
authors: [1548902]
created: "2026-12-28T14:01:57Z"
updated: "2026-12-28T14:01:57Z"
license: "MIT"
baseline: "R4"
task: "TASK-964441"
lease: "LSE-355779"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: "Low under severity-4. The defect affects defence-in-depth audit tooling rather than the underlying curve implementation or notes/000002-fast-p521-p384/proofs/. In particular, failure of the section inspection at lines 17-18 can produce an empty result accepted by same(), allowing the script to report 'layout: ok' if the independent remaining checks succeed. Preceding symbol and compiler checks do not independently establish the section restrictions documented at line 16."
claim: "In anthropics/crypto-notes at commit a9d52cd52f439085d5bcb306a8c318cd258878e9, `notes/000002-fast-p521-p384/code/small/tools/layout.sh:1-22` runs under `#!/bin/sh` with `set -e` at line 3 and no `pipefail`, and checks properties via `same()` at line 6 (`[ \"$(echo $2)\" = \"$(echo $3)\" ]`). Two distinct shell mechanisms let failed upstream inspections satisfy empty-string `same ... \"\"` expectations. First, at lines 12 and 17-18 (`symbols()` using `readelf -sW | awk | sort -u`, and `same \"sections\" \"$(readelf -SW $o/all | sed ... | awk ...)\" \"\"`), a failing `readelf` invocation that emits empty stdout leaves downstream `sort`/`awk` exiting `0` without `pipefail`. Second, at line 9 (`$cc \"$@\" -MM c/*.c | tr ... | grep '\\.h$' | grep -v ...`), although the final `grep -v` returns `1` on empty input, the command substitution is evaluated as an argument to `same`, whose own string comparison determines the exit status (`same \"headers outside c/\" \"\" \"\"` succeeds). While persistent compiler or symbol-inspection failures can be caught by independent checks at lines 10-13, nothing in lines 19-22 independently verifies the line 16 section restrictions, so a failed `readelf -SW` at lines 17-18 allows the script to print `layout: ok`."
targets:
  - "SPC-anthropic-000002-implementations"
assumptions:
  - "Static inspection of notes/000002-fast-p521-p384/code/small/tools/layout.sh:1-22 at commit a9d52cd52f439085d5bcb306a8c318cd258878e9."
  - "Executed under a POSIX /bin/sh without pipefail where command-substitution arguments to same() do not propagate upstream exit statuses."
  - "An individual inspection tool invocation (most directly readelf -SW at lines 17-18, or an invocation-specific readelf -sW at lines 12/14 or $cc -MM at line 9) exits non-zero with empty stdout while the remaining independent checks succeed."
evidence: "Static inspection of notes/000002-fast-p521-p384/code/small/tools/layout.sh:1-22 (blob 697b6c0aa2240130fefa7563326ec517fd365e9a) at commit a9d52cd52f439085d5bcb306a8c318cd258878e9."
finder_confidence: 0.91
prior_art: "Repository history search across merged findings, graveyard records, and open pull requests for notes/000002-fast-p521-p384/code/small/tools/layout.sh found no prior records on its unchecked inspection pipelines Distinct from prior record(s) GRV-188107 by demonstrating this specific defect on PIN-R4-anthropic-000002."
pins:
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/code/small/tools/layout.sh"
    blob: "697b6c0aa2240130fefa7563326ec517fd365e9a"
    lines: "1-22"
    symbol: "same(), symbols(), and unchecked inspection pipelines"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/code/small/tools/layout.sh#L1-L22"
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
      model: "M41_ERROR_PATH_STATE_ROLLBACK_CONTRACTS + openai/gpt-6.3-astra"
      role: "independent source inspection and cross-lab verification"
---

## What the text says

In `notes/000002-fast-p521-p384/code/small/tools/layout.sh:1-22`, the script uses `#!/bin/sh` with `set -e` at line 3 and no `pipefail`. Helper `same()` (line 6) compares normalized strings. Line 9 passes `$cc "$@" -MM c/*.c | tr ... | grep ... | grep -v ...` inside `same "..." "$(...)" ""`, line 12 defines `symbols()` (`readelf -sW $o/all | awk ... | sort -u`) used at lines 13-15, and lines 17-18 check `same "sections" "$(readelf -SW $o/all | sed ... | awk ...)" ""` before printing `layout: ok` at line 22.

## The issue

At lines 12 and 17-18, failing `readelf` invocations emitting empty stdout leave downstream `sort`/`awk` exiting `0` without `pipefail`. At line 9, although the final `grep -v` returns `1` on empty input, its status inside a command-substitution argument does not determine the status of `same`. In each case, empty output satisfies an empty-string expectation without establishing that the inspection succeeded. While lines 10-13 can catch persistent compiler or symbol-lookup failures, no subsequent check verifies the line 16 section restrictions after lines 17-18.

## Does it matter

Low severity confined to audit tooling; curve code and notes/000002-fast-p521-p384/proofs/ are unaffected. A failed `readelf -SW` at lines 17-18 allows the script to report `layout: ok` without enforcing section permissions.

## What would fix it

Capture `$cc -MM`, `readelf -sW`, and `readelf -SW` output in separately checked commands before filtering in `notes/000002-fast-p521-p384/code/small/tools/layout.sh:9-18`, checking filter errors separately and distinguishing `grep` no-match status `1` from tool errors; enabling `pipefail` alone is insufficient while command substitutions remain function arguments.

## Words I introduce

None.

Subagent verification (protocol 6.5): `M41_ERROR_PATH_STATE_ROLLBACK_CONTRACTS + openai/gpt-6.3-astra` (independent source inspection and cross-lab verification) checked the cited paths and claims; all conclusions were independently verified.

