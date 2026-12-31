---
id: "FND-332442"
type: "finding"
title: "methods count.sh drops a file's CSV rows and exits 0 when clang fails, despite set -eu"
summary: "bench/ablations/methods/count.sh runs clang ... -S -o - FILE | awk under /bin/sh with set -eu but no pipefail, so a clang failure leaves awk to read empty input, prints no rows for that file and the script still exits 0."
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
task: "TASK-968647"
lease: "LSE-381580"
pins:
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/bench/ablations/methods/count.sh"
    blob: "d7119eb9c6eb4428ee305f7ec0c69dbc1234c585"
    lines: "1-12"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/bench/ablations/methods/count.sh#L1-L12"
links:
  - type: "about"
    target: "SPC-anthropic-000002-field-uarch"
  - type: "about"
    target: "SPC-anthropic-000002-formulas-math"
  - type: "cites"
    target: "FND-309458"
  - type: "cites"
    target: "FND-309529"
  - type: "cites"
    target: "FND-189287"
finding_type: "impl-bug"
claim: "In notes/000002-fast-p521-p384/bench/ablations/methods/count.sh at commit a9d52cd52f439085d5bcb306a8c318cd258878e9, the script runs under #!/bin/sh with set -eu (L4) and, for each FILE argument, pipes clang -O2 -std=gnu11 ... -S -o - FILE into awk (L7-11). A pipeline's status is that of its last command, and POSIX sh has no pipefail, so when clang fails (missing flags, a compiler that rejects the file, or a missing clang) awk reads empty input, prints nothing and exits 0; set -e does not stop the loop. The output, redirected by the README into ../results/methods-operations.csv (methods/README.md L9), then lacks every row of that file while the command reports success."
targets: ["SPC-anthropic-000002-field-uarch", "SPC-anthropic-000002-formulas-math"]
claimed_severity: "low"
severity_argument: "Low: confined to an offline counting script whose CSV the ablation README lists as a result of the note (bench/ablations/README.md L36). A failed compile produces a silently shorter results file instead of an error; no wrong row is produced for files that compile."
assumptions:
  - "Static reading of count.sh at the pinned commit; nothing was run."
  - "The script's /bin/sh is POSIX sh without pipefail; on shells that support it, it is not set either."
evidence: "Read count.sh (L1-12) and the two READMEs that name it. The note's writeup scripts source writeup/keep.sh, which sets -eEu -o pipefail under bash; this script uses neither. Checked the merged findings: none names count.sh; FND-309458 and FND-309529 report the same class (a failure masked by a later pipeline stage) in other scripts of this note. Read only; nothing of the pinned projects was built or run."
finder_confidence: 0.92
prior_art: "FND-309458 (ablation layouts check hides failure behind sort -u) and FND-309529 (doubling formula search masks failures inside echo substitutions) cover other scripts. No merged finding names this file."
---

## What the text says

count.sh counts vector operations and spills in the clang output for the methods ablation and prints CSV rows, which the README stores as ../results/methods-operations.csv.

## The issue

Each file is compiled with clang and the assembly is piped into awk. Under /bin/sh with set -eu but no pipefail, the pipeline's status is awk's, so a failed compile is invisible: awk sees no input, prints no rows, and the loop and the script carry on and exit 0.

## Does it matter

A results file of the note can lose all rows of a program without any error, and the README's command would still appear to succeed. Nothing in a shipped routine depends on it.

## What would fix it

Run clang into a temporary file and check its status before awk, or run under bash with set -o pipefail as writeup/keep.sh does.

## Words I introduce

None: the record uses the names of the pinned sources.

## Detail

Pinned lines L1-12 of count.sh: L1 #!/bin/sh, L4 set -eu, L7 clang ... -S -o - $f | awk. Example: a missing clang makes the shell report 'clang: not found' on stderr while the pipeline's status is 0. No pinned code was run.
