---
id: "FND-331966"
type: "finding"
title: "Step tracer reads objdump output without a popen check and copies A64 lines into a 200-byte buffer"
summary: "step_test.c read_listing() passes popen()'s result to fgets() without a NULL check and keeps listing lines of up to 299 bytes, and step_a64.h decode() copies each line with unchecked strcpy into char text[200]."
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
task: "TASK-975181"
lease: "LSE-381013"
pins:
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/code/small/tests/step_test.c"
    blob: "59a975284ae17a793aa94ca0970ed8636cb63647"
    lines: "599-620"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/code/small/tests/step_test.c#L599-L620"
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/code/small/tests/step_a64.h"
    blob: "b71588fb289a3dda94f09de7b6a8cf25e080bba7"
    lines: "1-5"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/code/small/tests/step_a64.h#L1-L5"
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/code/small/tests/step_a64.h"
    blob: "b71588fb289a3dda94f09de7b6a8cf25e080bba7"
    lines: "47-48"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/code/small/tests/step_a64.h#L47-L48"
links:
  - type: "about"
    target: "SPC-anthropic-000002-constant-time"
  - type: "about"
    target: "SPC-anthropic-000002-implementations"
  - type: "cites"
    target: "FND-307354"
finding_type: "impl-bug"
claim: "In notes/000002-fast-p521-p384/code/small/tests/step_test.c at commit a9d52cd52f439085d5bcb306a8c318cd258878e9, read_listing() (L599-620) runs objdump through popen() at L606 and passes the FILE pointer straight to fgets() at L607 and pclose() at L619 with no NULL check; the two calloc() results at L603-604 are not checked either. It reads lines into char line[300] and stores strdup(line + n) for each instruction (L615), so an instruction text can be up to 299 - n bytes. On AArch64, decode() in code/small/tests/step_a64.h L47-48 copies that text with strcpy() into char text[200] without a length check, so any listing line whose text after the address exceeds 199 bytes overflows the stack buffer. The x86 decoder uses char text[300] (step_x86.h L79) and is not affected by the size mismatch."
targets: ["SPC-anthropic-000002-constant-time", "SPC-anthropic-000002-implementations"]
claimed_severity: "low"
severity_argument: "Low: confined to the step-by-step constant-time tracer used by check-steps and check-signing, not to any routine. A missing objdump or a failed fork makes popen() return NULL and the tracer crash instead of reporting; an over-long A64 line (long symbol names in a <...> annotation) would corrupt the stack of a checker whose verdict the note relies on. No such line was observed at the pin."
assumptions:
  - "Static reading of the two pinned files; nothing was built or run."
  - "Whether any objdump line of the pinned build exceeds 199 characters after the address was not measured."
evidence: "Read read_listing() (L599-620) in step_test.c and decode() (L47-48) in step_a64.h, and the DUMP macro (step_a64.h L3: objdump -d --no-show-raw-insn -M no-aliases /proc/%d/exe). Compared the buffer sizes: fgets into line[300], strdup(line + n), strcpy into text[200] (A64) versus text[300] (x86, step_x86.h L79). Checked the merged findings: none names step_test.c's listing reader or step_a64.h's decode buffer; FND-307354 is the same class in another driver (routine_mutants.c). Read only; nothing of the pinned projects was built or run."
finder_confidence: 0.9
prior_art: "FND-307354 reported unbounded strcpy and unchecked popen in code/small/tests/routine_mutants.c, a different driver; FND-231979 concerns check.sh timing and only mentions step_test.c. No merged finding covers this reader or decoder."
---

## What the text says

The note's step tracer single-steps the C implementation and checks each executed instruction against rules for secret data. It learns what each address holds by reading an objdump listing of its own executable, and on AArch64 decodes each listed instruction from a copy of its text.

## The issue

The listing is opened with popen() and read with fgets() without checking that popen() succeeded. Lines are read into a 300-byte buffer and kept as is, but the AArch64 decoder copies each kept text into a 200-byte stack array with strcpy(). Texts between 200 and about 290 bytes therefore overflow that array; the x86 decoder's array is 300 bytes and does not have this mismatch.

## Does it matter

The tracer is a verification tool whose pass is evidence for the note's constant-time claims. A crash on a host without objdump, or silent stack corruption on an unusually long line, undermines that evidence rather than any shipped routine; no wrong verdict is shown here.

## What would fix it

Check popen() and the two calloc() results and fail with a message; in decode() use snprintf(text, sizeof text, "%s", o->text) or size text like line, as step_x86.h does.

## Words I introduce

None: the record uses the names of the pinned sources.

## Detail

Pinned lines: step_test.c L601 (char line[300]), L603-604 (calloc unchecked), L606-607 (popen unchecked, fgets), L615 (strdup(line + n)); step_a64.h L3 (DUMP), L47-48 (char text[200], strcpy). No pinned code was built or run.
