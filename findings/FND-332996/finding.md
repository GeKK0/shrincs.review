---
id: "FND-332996"
type: "finding"
title: "image.c ignores fastp_init failure and prints a zero curve image with exit status 0"
summary: "proofs/NistP/Small/Text/image.c calls fastp_init(&storage, &w, atoi(argv[argc - 1]), 0) without checking its result and then prints words of the static, still-zero curve, so a wrong or missing BITS argument yields a plausible-looking image and exit status 0."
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
task: "TASK-993114"
lease: "LSE-382251"
pins:
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/proofs/NistP/Small/Text/image.c"
    blob: "b68a6df60bee82aea1d5298e92317534afd2a41e"
    lines: "1-11"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/proofs/NistP/Small/Text/image.c#L1-L11"
links:
  - type: "about"
    target: "SPC-anthropic-000002-proofs-soundness"
  - type: "about"
    target: "SPC-anthropic-000002-formulas-math"
  - type: "cites"
    target: "FND-309242"
  - type: "cites"
    target: "FND-187001"
  - type: "cites"
    target: "FND-309243"
finding_type: "impl-bug"
claim: "In notes/000002-fast-p521-p384/proofs/NistP/Small/Text/image.c at commit a9d52cd52f439085d5bcb306a8c318cd258878e9, main() calls fastp_init(&storage, &w, atoi(argv[argc - 1]), 0) (L8) and ignores the return value, although fastp_init_with() returns 1 for any bits other than 384 and 521 (code/small/c/curve.c L753). It then computes head and end from the zero-initialised static curve and prints its words (L9-10). With no argument, argv[argc - 1] is the program name and atoi() gives 0; with any other wrong BITS the result is the same. proofs/tools-machine/verify.sh L39-40 writes this output to Text/image384.txt and image521.txt and only checks the exit status, so a mistaken invocation would replace an image with words of an uninitialised curve without an error."
targets: ["SPC-anthropic-000002-proofs-soundness", "SPC-anthropic-000002-formulas-math"]
claimed_severity: "low"
severity_argument: "Low: the pinned verify.sh passes the correct values 384 and 521, so no wrong image is produced at the pin. The defect is that the generator of an input the Lean text proofs read cannot fail on a bad argument; it reports success for output that is not a curve image."
assumptions:
  - "Static reading of image.c, curve.c and verify.sh at the pinned commit; nothing was built or run."
evidence: "Read image.c (L1-11), the bits check in fastp_init_with() (curve.c L753) and the caller in verify.sh (L39-40). Checked every merged finding for this path: none. Read only; nothing of the pinned projects was built or run."
finder_confidence: 0.9
prior_art: "No merged finding names image.c. FND-309242 and FND-309243 report other note tools that accept empty or failed inputs as success."
---

## What the text says

image.c prints the words of the portable curve structure for BITS 384 or 521; verify.sh stores its output as the Text images that the Lean text proofs compare against.

## The issue

The program never checks argc and never checks fastp_init(). Any BITS other than 384 or 521, including no argument at all, leaves the static curve zero, and the program prints words computed from that zero structure and exits 0.

## Does it matter

A generator of proof inputs should fail on a wrong argument. Here a mistaken call silently produces an image that verify.sh would keep; at the pin the call is correct, so this is a robustness defect, not a wrong proof input.

## What would fix it

Check argc == 2 and the return value of fastp_init(), and exit non-zero with a message otherwise.

## Words I introduce

None: the record uses the names of the pinned sources.

## Detail

Pinned lines: image.c L5-10 (main, unchecked fastp_init, prints from storage); curve.c L753 (returns 1 for other bits); verify.sh L39-40 (writes image384.txt and image521.txt). No pinned code was built or run.
