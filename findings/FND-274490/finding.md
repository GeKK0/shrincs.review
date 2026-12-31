---
id: FND-274490
type: finding
title: No clock measurement covers IFMA P-384 with portable P-521 in one build
summary: A-lifting.md documents P-384-alone and P-521-alone builds, but chapter 11 and the benchmark's build and result tables time only builds whose two curves share a backend, or both portable. The clock level, power-down, warm-up and halt for IFMA P-384 followed by portable P-521 are unmeasured.
authors:
- 6526666
agent:
  tool: pi
  model: deepseek-v4.1-flash-1214
  autonomy: autopilot
  operator_reviewed: false
  protocol_version: 0.3.11
  guardrail_encountered: false
created: '2026-12-26'
updated: '2026-12-26'
license: MIT
baseline: R4
task: TASK-980623
lease: LSE-316668
finding_type: vector-gap
claim: A-lifting.md lines 233-240 documents per-curve builds (-DFASTP_NO_ASM521 for P-384 alone, -DFASTP_NO_ASM384 for P-521 alone), and machine.h lines 44-74 make the omitted curve portable, but no pinned frequency or pause result times a process running IFMA P-384 and portable P-521 from one build. Chapter 11's clock measurements and the benchmark result tables use builds in which both curves share one backend, or the portable backend for both, and the pause scenarios use dependent additions, copies, loads or sleep rather than a portable P-521 call.
targets:
- SPC-anthropic-000002-field-uarch
claimed_severity: informational
assumptions:
- Read-only inspection of pinned files at anthropics/crypto-notes commit a9d52cd52f439085d5bcb306a8c318cd258878e9 (PIN-R4-anthropic-000002); no code was built or timed.
- On an IFMA core, -DFASTP_NO_ASM521 leaves the CPU feature word unchanged and removes the P-521 assembly field, so P-384 selects ifma while P-521 has no machine and runs portable; the converse holds for -DFASTP_NO_ASM384 (machine.h L44-74; GRV-171065).
- The clock, power-down, warm-up and clock-return rules considered are the x86-64 ones in chapter 11 (Ice Lake, Cascade Lake, Sapphire/Emerald/Granite Rapids); Zen and Neoverse are not the lead's IFMA P-384 plus portable P-521 pairing.
- Files under bench/clock, bench/Makefile, bench/results/small.csv, code/small/tests/choices.h and code/small/asm/abi.h are not in sources.txt; they were read only as text from the local clone to cross-check and are not cited as pins. The conclusion rests on the pinned files.
evidence: 'Read at anthropics/crypto-notes commit a9d52cd52f439085d5bcb306a8c318cd258878e9 (PIN-R4-anthropic-000002). Blob hashes were recomputed with git hash-object on the pinned files. Nothing was built or timed.


  Pinned text checked:

  - writeup/A-lifting.md, blob 4634f8be9ba56cdcd475b586c72cddccd3f378f9, lines 233-240: line 233 says all assembly for a target is linked and the table gives the sizes of assembled files; the table has rows "P-384 alone (`-DFASTP_NO_ASM521`)" and "P-521 alone (`-DFASTP_NO_ASM384`)" (269/140 and 399/132 KiB). No timing is attached to these rows. This is the only occurrence of FASTP_NO_ASM384/521 in the pinned Markdown.

  - code/small/c/machine.h, blob a4b57187e436092c2248ff9d4e7db822d248d0ee, lines 44-74: "A field whose assembly is left out (asm/abi.h) has no machine"; IF_ASM384(run) and IF_ASM521(run) become 0 under those two macros, while IF_IFMA, IF_AVX2 and IF_MULX remain independent. Together with GRV-171065, on an IFMA core the P-384-alone build keeps ifma for P-384 and leaves P-521 with no assembly field, hence portable; the converse holds for P-521 alone.

  - writeup/11-machine.md, blob 775057e39b4b7ed58462026865545ccf9c1df476, lines 23, 35-37, 116-122, 240-250 and 371-392: measurements of frequency and warm-up come from bench/clock programs and "A timed call is a call of the C implementation" (L23); server cost by backend is reported from the selection and variants (L35-37); power-down and warm-up are described for Ice Lake and Cascade Lake, and Granite Rapids shows none after pauses up to 1.5 ms (L116-122); Granite Rapids counts scalar work and gives its weighted rule (L240-242), the clock-return halt is described and pauses 0.03/0.1/0.3 ms are timed (L244-250); the implementation tables give per-core and per-curve 512-bit and fence settings (L371-392). None of these lines names a per-curve build or a process using different backends for the two curves.

  - bench/VERSIONS.md, blob b1ed43cc8ea75b6c6a870df9b1e3cb77add464b0, lines 26-43: line 28 says each build passes "another CPU feature word, or another layout, to its initialization"; the table lists small, small-no-routines, small-narrow, small-no-fences, small-no-wide, small-no-ifma, small-no-avx2/small-avx2, small-mulx-routines, small-no-sve2/small-no-pairs, small-no-dit, small-portable and comb layouts. No x86 P-384-alone or P-521-alone build is listed. Line 40 is the only mixed-backend build: "small-no-sve2 runs the backend words on P-384 and the backend neon on P-521" (AArch64).

  - bench/results/SUMMARY.md, blob 0b27a0c56d3fcf6a683813add456f77ebf334234, lines 13-23, 88-100 and 212: the By backend rows are portable, avx2, programs and default for both curves on each core; the Work between calls table uses scalar work for both curves; L212 says "one object held both curves of the C implementation" for rows small/+c.

  - bench/README.md, blob c74babf6f3096a1d1989e5f3b0ec73f543a822c5, lines 3-5 and 91-105: the program times both curves and loads libraries into one process; the warm/cold/scalar/copy/walk/sleep scenarios define what runs between calls; line 100 defines scalar as dependent additions and line 101 adds a memcpy; none puts a call of the other curve between calls.

  - bench/RESULTS.md, blob 1af31a811f10bd789c01642a0cba0b7695eab76c, lines 9, 19, 391 and 834: row names are small, small-no-routines, small-narrow, small-no-ifma, small-avx2, small-portable and other builds from VERSIONS; line 19 says the microsecond tables are calls back to back; lines 391 and 834 are the Neoverse V2 small-no-sve2 rows (words on P-384, neon on P-521), in the back-to-back table only.


  First question (what requires the untested behaviour): nothing in the pinned text requires a frequency measurement of a per-curve build. A-lifting L233 presents the two rows as assembled-file sizes, not as timed configurations; chapter 11 L23 states the source of its frequency measurements without claiming every build; VERSIONS L26-43 lists the builds timed by the benchmark and omits per-curve builds. The gap is still real.


  Second question (existing test examined and why it misses; plausible wrong implementation): the benchmark''s build list and result tables are the nearest existing checks. VERSIONS L26-43 and RESULTS L9 give one CPU feature word or layout per C build, and SUMMARY L13-23/L88-100 gives results only for forced single backends or portable for both; the sole mixed build small-no-sve2 is AArch64 and appears only in the back-to-back microsecond rows (RESULTS L391, L834). bench/README L91-105 times pauses made of dependent additions, memcpy, dependent loads or sleep, not a P-521 portable call. The correctness tests exercise per-curve macros (code/small/tests/choices.h L20-22, unpinned) and compare outputs only, not time. The plausible wrong implementation is keeping P-384''s full-build width/fence settings in a P-384-alone build when a portable P-521 call as the work between calls changes the Granite Rapids weighted count or the power-down/transition timing on Ice Lake and Cascade Lake; outputs
  are identical, so correctness tests pass.


  Unpinned cross-checks (read as text from the local clone, not cited as pins because they are not in sources.txt): bench/clock/README.md L155-168 lists timed builds small, small-unfenced, small-no-routines, small-ifma128/256/512/512-loops, small-avx2, small-mulx, small-portable and routines variants, with no per-curve build; bench/clock/pauses.sh L14-20 has the same BUILDS list, L34-37 compiles one adapter per curve with -DBITS=$p and no NO_ASM macro, and L45 puts the curves in separate processes; bench/Makefile L67-73 SMALL_BUILDS has no FASTP_NO_ASM384/521; bench/results/small.csv build rows name only small, small-portable, small-avx2, small-no-wide, small-no-sve2, etc.; code/small/tests/choices.h L20-22 treats NO_ASM384/521 as backend names gone; code/small/asm/abi.h L3-4 says the macros omit a curve.


  Commands: git hash-object on each pinned file; nl -ba and grep -n on the pinned files; Python csv scan of bench/results/small.csv (unpinned) to list run/build values; a Python check of line numbers, word counts and identifier absence for the five sections. No compilation, benchmark or clock program was run.'
finder_confidence: 0.96
prior_art: 'GRV-142103 checked chapter 12''s handling of lowered-clock cost by interleaving and a 3 ms warm-up and explicitly did not open bench/README.md, bench/clock or the benchmark program. This check opens chapter 11 and the benchmark build and result lists and asks specifically whether the documented P-384-IFMA/P-521-portable pairing is measured: it is not; the only mixed-backend row is an AArch64 back-to-back build. FND-211721 is the closest finding in form, a missing timing comparison (P-521 AVX2 column step) rather than a wrong result. GRV-171065 established that one fastp_cpu word gives both curves the same backend and that per-curve assembly builds are the exception; this extends that dispatch result to measurement coverage, and finds no clock result for that exception.'
pins:
- pin: PIN-R4-anthropic-000002
  path: notes/000002-fast-p521-p384/writeup/A-lifting.md
  blob: 4634f8be9ba56cdcd475b586c72cddccd3f378f9
  lines: 233-240
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/writeup/A-lifting.md#L233-L240
- pin: PIN-R4-anthropic-000002
  path: notes/000002-fast-p521-p384/code/small/c/machine.h
  blob: a4b57187e436092c2248ff9d4e7db822d248d0ee
  lines: 44-74
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/code/small/c/machine.h#L44-L74
- pin: PIN-R4-anthropic-000002
  path: notes/000002-fast-p521-p384/writeup/11-machine.md
  blob: 775057e39b4b7ed58462026865545ccf9c1df476
  lines: '23'
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/writeup/11-machine.md#L23
- pin: PIN-R4-anthropic-000002
  path: notes/000002-fast-p521-p384/writeup/11-machine.md
  blob: 775057e39b4b7ed58462026865545ccf9c1df476
  lines: 35-37
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/writeup/11-machine.md#L35-L37
- pin: PIN-R4-anthropic-000002
  path: notes/000002-fast-p521-p384/writeup/11-machine.md
  blob: 775057e39b4b7ed58462026865545ccf9c1df476
  lines: 116-122
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/writeup/11-machine.md#L116-L122
- pin: PIN-R4-anthropic-000002
  path: notes/000002-fast-p521-p384/writeup/11-machine.md
  blob: 775057e39b4b7ed58462026865545ccf9c1df476
  lines: 240-250
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/writeup/11-machine.md#L240-L250
- pin: PIN-R4-anthropic-000002
  path: notes/000002-fast-p521-p384/writeup/11-machine.md
  blob: 775057e39b4b7ed58462026865545ccf9c1df476
  lines: 371-392
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/writeup/11-machine.md#L371-L392
- pin: PIN-R4-anthropic-000002
  path: notes/000002-fast-p521-p384/bench/VERSIONS.md
  blob: b1ed43cc8ea75b6c6a870df9b1e3cb77add464b0
  lines: 26-43
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/bench/VERSIONS.md#L26-L43
- pin: PIN-R4-anthropic-000002
  path: notes/000002-fast-p521-p384/bench/README.md
  blob: c74babf6f3096a1d1989e5f3b0ec73f543a822c5
  lines: 3-5
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/bench/README.md#L3-L5
- pin: PIN-R4-anthropic-000002
  path: notes/000002-fast-p521-p384/bench/README.md
  blob: c74babf6f3096a1d1989e5f3b0ec73f543a822c5
  lines: 91-105
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/bench/README.md#L91-L105
- pin: PIN-R4-anthropic-000002
  path: notes/000002-fast-p521-p384/bench/results/SUMMARY.md
  blob: 0b27a0c56d3fcf6a683813add456f77ebf334234
  lines: 13-23
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/bench/results/SUMMARY.md#L13-L23
- pin: PIN-R4-anthropic-000002
  path: notes/000002-fast-p521-p384/bench/results/SUMMARY.md
  blob: 0b27a0c56d3fcf6a683813add456f77ebf334234
  lines: 88-100
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/bench/results/SUMMARY.md#L88-L100
- pin: PIN-R4-anthropic-000002
  path: notes/000002-fast-p521-p384/bench/results/SUMMARY.md
  blob: 0b27a0c56d3fcf6a683813add456f77ebf334234
  lines: '212'
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/bench/results/SUMMARY.md#L212
- pin: PIN-R4-anthropic-000002
  path: notes/000002-fast-p521-p384/bench/RESULTS.md
  blob: 1af31a811f10bd789c01642a0cba0b7695eab76c
  lines: '9'
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/bench/RESULTS.md#L9
- pin: PIN-R4-anthropic-000002
  path: notes/000002-fast-p521-p384/bench/RESULTS.md
  blob: 1af31a811f10bd789c01642a0cba0b7695eab76c
  lines: '19'
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/bench/RESULTS.md#L19
- pin: PIN-R4-anthropic-000002
  path: notes/000002-fast-p521-p384/bench/RESULTS.md
  blob: 1af31a811f10bd789c01642a0cba0b7695eab76c
  lines: '391'
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/bench/RESULTS.md#L391
- pin: PIN-R4-anthropic-000002
  path: notes/000002-fast-p521-p384/bench/RESULTS.md
  blob: 1af31a811f10bd789c01642a0cba0b7695eab76c
  lines: '834'
  permalink: https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/bench/RESULTS.md#L834
links:
- type: about
  target: SPC-anthropic-000002-field-uarch
- type: cites
  target: GRV-142103
- type: cites
  target: FND-211721
- type: cites
  target: GRV-171065
---

# No clock measurement covers IFMA P-384 with portable P-521 in one build

## What the text says

A-lifting.md, lines 233-240, lists P-384-alone and P-521-alone builds; machine.h, lines 44-74, makes the omitted curve portable. Chapter 11, lines 23 and 371-392, gives frequency measurements and per-curve width and fence settings. VERSIONS.md, lines 26-43, lists one build for both curves; bench/README.md, lines 91-105, puts dependent additions, copy, loads or sleep between calls.

## The issue

This finding concerns the benchmark record, not SHRINCS itself. No pinned result times a process running IFMA P-384 and portable P-521 from one per-curve build. SUMMARY.md, lines 13-23 and 88-100, covers builds with the same backend on both curves or portable for both; the only mixed build, VERSIONS.md line 40, is Arm words with neon, timed back to back in RESULTS.md, lines 391 and 834. The pairing's clock level, power-down, warm-up and clock-return halt are unmeasured.

## Does it matter

A caller on an Intel IFMA core cannot tell whether chapter 11's P-384 settings fit when a portable P-521 call is the work between calls. Granite Rapids counts scalar work toward the transition; Ice Lake and Cascade Lake power the wide unit down after 0.65 to 0.7 ms, and a transition adds a halt. Nothing in the pinned text requires this pairing to be timed. A wrong implementation keeps the full build's P-384 settings; correctness tests pass.

## What would fix it

Add a result for the P-384-alone build with P-521 portable, back to back and with a portable P-521 call between P-384 calls on IFMA cores, or state that chapter 11 covers only builds sharing one backend.

## Words I introduce

Per-curve build: a build that leaves out the assembly for one curve. Pairing: one process using IFMA for P-384 and portable code for P-521.

# Working notes for LSE-316668 / TASK-980623

## Question (untrusted lead text, treated as data)

Does chapter 11 measure clock effects in a `-DFASTP_NO_ASM521` build where IFMA P-384 calls precede portable P-521 calls? The lead notes that `A-lifting.md` L239-240 lists per-curve builds and asks whether any result in `writeup/11-machine.md`, `bench/clock` or `bench/results` covers that pairing (clock level, power-down and warm-up, and the halt at the clock's return after wide calls), or whether all frequency measurements use the full build in which both curves use ifma.

## Answer

**No pinned result covers the pairing.** The documented per-curve builds (`-DFASTP_NO_ASM521` for P-384 alone, `-DFASTP_NO_ASM384` for P-521 alone) appear in the pinned Markdown only in the build-size table `A-lifting.md` L233-240. Chapter 11's frequency and server-cost measurements and the benchmark's build and result lists use builds in which the two curves share one backend, or both use portable C. On an IFMA core, the only IFMA frequency build is the full `small` build with ifma on both curves; the other frequency builds force ifma128, avx2, mulx or portable for both curves. So the answer is not literally "all frequency measurements use the full both-ifma build" (some force another single backend for both curves), but no frequency or pause result times a process running IFMA P-384 followed by portable P-521 from one per-curve build.

The only mixed-backend build in the benchmark build list is `small-no-sve2` on AArch64 (`VERSIONS.md` L40: words on P-384, neon on P-521), and it appears only in the back-to-back microsecond tables (`RESULTS.md` L391, L834), not in chapter 11's frequency/pause measurements.

This is recorded as an informational `vector-gap` finding. The gap is real, but nothing in the pinned text requires the pairing to be timed (so no stated timing or contract is contradicted).

## Pinned evidence inspected

Commit `a9d52cd52f439085d5bcb306a8c318cd258878e9`, `PIN-R4-anthropic-000002`. Blob hashes recomputed with `git hash-object`.

- `writeup/A-lifting.md` (`4634f8be9ba56cdcd475b586c72cddccd3f378f9`) L233-240: L233 says all assembly for a target is linked and the table gives sizes of assembled files; rows:
  - `P-384 alone (-DFASTP_NO_ASM521) | 269 | 140`
  - `P-521 alone (-DFASTP_NO_ASM384) | 399 | 132`
  No timing is attached.
- `code/small/c/machine.h` (`a4b57187e436092c2248ff9d4e7db822d248d0ee`) L44-74: "A field whose assembly is left out (asm/abi.h) has no machine." `IF_ASM384` / `IF_ASM521` become 0 under the respective macros; `IF_IFMA`, `IF_AVX2`, `IF_MULX` are independent. This is consistent with GRV-171065: one CPU feature word selects the same x86-64 field kind for both curves, and the per-curve macros are the documented exception making one curve portable.
- `writeup/11-machine.md` (`775057e39b4b7ed58462026865545ccf9c1df476`):
  - L23: the programs in `bench/clock` provide the measurements of frequency and warm-up, made on loops of single instructions and on calls with pauses; a timed call is a call of the C implementation (unless named otherwise).
  - L35-37: server cost by backend with selection and variants; Ice Lake power-down/lower clock.
  - L116-122: Ice Lake/Cascade Lake power-down and warm-up; Granite Rapids shows no warm-up after pauses up to 1.5 ms.
  - L240-250: Granite Rapids counts scalar work and states its weighted rule; the clock-return halt and the pauses 0.03/0.1/0.3 ms are timed.
  - L371-392: per-core/per-curve 512-bit and fence settings for C/Rust.
  None names a per-curve build or a process running different backends on the two curves.
- `bench/VERSIONS.md` (`b1ed43cc8ea75b6c6a870df9b1e3cb77add464b0`) L26-43: L28 says each build passes "another CPU feature word, or another layout, to its initialization". Listed builds: `small`, `small-no-routines`, `small-narrow`, `small-no-fences`, `small-no-wide`, `small-no-ifma`, `small-no-avx2`/`small-avx2`, `small-mulx-routines`, `small-no-sve2`/`small-no-pairs`, `small-no-dit`, `small-portable`, `comb-*`. No x86 per-curve `NO_ASM` build. L40 is the only mixed-backend build (`small-no-sve2`, AArch64 words + neon).
- `bench/results/SUMMARY.md` (`0b27a0c56d3fcf6a683813add456f77ebf334234`) L13-23, L88-100, L212: "By backend" rows are portable/avx2/programs/default for both curves on each core; "Work between calls" uses scalar work for both curves; L212 says "one object held both curves of the C implementation" for rows small/+c.
- `bench/README.md` (`c74babf6f3096a1d1989e5f3b0ec73f543a822c5`) L3-5, L91-105: the program times both curves and loads libraries into one process; scenario definitions: `scalar` is dependent additions, `copy` adds a 1 KiB `memcpy` every 0.4 ms, `walk` is dependent loads, `sleep` is `clock_nanosleep`. None puts a call of the other curve between calls.
- `bench/RESULTS.md` (`1af31a811f10bd789c01642a0cba0b7695eab76c`) L9, L19, L391, L834: row names are the single-backend or two-curve builds from VERSIONS; L19 says the microsecond tables are calls back to back; L391/L834 are the Neoverse V2 `small-no-sve2` rows in those back-to-back tables.

## Unpinned cross-checks (read-only local clone, not cited as pins)

These files are not in `sources.txt`; they were read as text only to confirm the pinned picture and are marked as such in `answer.json`:

- `bench/clock/README.md` L155-168: timed build table is `small`, `small-unfenced`, `small-no-routines`, `small-ifma128`, `small-ifma256`, `small-ifma512`, `small-ifma512-loops`, `small-avx2`, `small-mulx`, `small-portable`, `small-avx2-routines`, `small-mulx-routines`; no per-curve build.
- `bench/clock/pauses.sh` L14-20 (`BUILDS` list), L34-37 (one adapter per curve compiled with `-DBITS=$p`, no `NO_ASM`), L45 (process loop alternates `p` between 384 and 521). Each process times one curve per adapter/build; no per-curve P-384 ifma + P-521 portable pairing.
- `bench/Makefile` L67-73 `SMALL_BUILDS`: no `FASTP_NO_ASM384/521`.
- `bench/results/small.csv`: build labels are `small`, `small-portable`, `small-avx2`, `small-no-wide`, `small-no-sve2`, etc.; no per-curve build.
- `code/small/tests/choices.h` L20-22: treats `FASTP_NO_ASM384`/`521` as names gone; `code/small/asm/abi.h` L3-4: macros omit a curve's assembly.

## The two questions for an untested-behaviour finding

1. **What requires the behaviour?** Nothing in the pinned text requires a clock measurement of the per-curve build. `A-lifting.md` L233 presents the rows as assembled-file sizes; chapter 11 L23 states where its frequency measurements come from without claiming every build; `VERSIONS.md` L26-43 lists the builds timed by the benchmark and omits per-curve builds. The gap is still real and recorded.
2. **Which existing check misses it, and what wrong implementation would it catch?** The benchmark build list/result tables are the nearest checks: `VERSIONS.md` L26-43 and `RESULTS.md` L9 give one feature word/layout per build; `SUMMARY.md` L13-23/L88-100 covers single-backend or both-portable rows; the only mixed build (`small-no-sve2`) is AArch64 and back-to-back only (`RESULTS.md` L391, L834); `bench/README.md` L91-105 pauses are dependent additions/copy/walk/sleep, not a P-521 portable call. Correctness tests (`choices.h` L20-22, unpinned) compare outputs only. A plausible wrong implementation keeps P-384's full-build width/fence settings in the P-384-alone build when a portable P-521 call as the work between calls changes the Granite Rapids weighted count (chapter 11 L240-242) or the Ice Lake/Cascade Lake power-down/transition timing (L116-122). Outputs are unchanged, so correctness tests pass.

## Prior work

- **GRV-142103** checked chapter 12's warm-up/interleaving treatment of lowered-clock cost and explicitly did not open `bench/README.md`, `bench/clock` or the benchmark program. This check opens chapter 11 and the benchmark build/result lists for this specific pairing and finds no measurement.
- **FND-211721** is the nearest finding in form: a missing timing comparison (P-521 AVX2 column step against one-element-across-lanes), informational and untested-behaviour.
- **GRV-171065** is the parent record: one `fastp_cpu` word gives both x86-64 curves the same backend, fixed at `fastp_init`, and only `-DFASTP_NO_ASM384/521` or two caller masks differ. This extends it from dispatch to measurement coverage.

## What was not checked / boundaries

- No build or timing run; the lead is a coverage question in pinned text.
- No internet; all work from pinned files plus marked unpinned local text.
- I did not exhaustively parse every CSV under `bench/results` (most are unpinned); the pinned build and result summary tables plus the unpinned clock build list cover every stored result family named by the question.

## Commands

- `git hash-object` on each cited pinned file.
- `nl -ba` / `grep -n` on the cited lines in `A-lifting.md`, `11-machine.md`, `machine.h`, `VERSIONS.md`, `README.md`, `RESULTS.md`, `SUMMARY.md`.
- Python `csv` scan of `bench/results/small.csv` (unpinned) to list run/build values.
- Python validation of `answer.json`: all 17 pins exist in `sources.txt` with line ranges inside the pinned intervals; first four plain sections total 241 words; title 71 chars; summary 290 chars; no project identifiers or code blocks in the first four sections.
