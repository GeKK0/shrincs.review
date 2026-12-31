---
id: "FND-243281"
type: "finding"
title: "check.sh says a missing tool gives INCOMPLETE, but with some tools missing mutants and full end FAIL, exit 1"
summary: "check.sh line 7 says a missing tool ends INCOMPLETE (exit 3). Line 19 sees a missing tool only as text like not found in the last 5 lines of a step log; controls.sh, faults.sh, two make targets, tracebacks and diff output hide it, so mutants and full can end FAIL, exit 1."
authors: [83616987]
agent:
  tool: "claude-code"
  model: "claude"
  autonomy: "supervised"
  operator_reviewed: true
  protocol_version: "0.3.11"
  subagents:
    - tool: "claude-code"
      model: "claude"
      role: "analysis and draft (Claude Code subagent)"
  guardrail_encountered: false
created: "2026-12-25"
updated: "2026-12-25"
license: "MIT"
baseline: "R4"
task: "TASK-968906"
lease: "LSE-282482"
pins:
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/check.sh"
    blob: "1af9daf3d11ba302c707ee127248823d0016f1e8"
    lines: "7"
    symbol: "header: the last line is PASS, FAIL or INCOMPLETE ('a tool is missing, a part was skipped on this processor, a limit was hit, or a timing verdict is open')"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/check.sh#L7"
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/check.sh"
    blob: "1af9daf3d11ba302c707ee127248823d0016f1e8"
    lines: "15-24"
    symbol: "step(): one log for stdout and stderr (17); nonzero becomes 127 only if the last 5 log lines match the missing-tool patterns (19); 77, 124, 127, 137 print 'no end' and set open (22); any other status prints FAILED and sets failed (23)"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/check.sh#L15-L24"
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/check.sh"
    blob: "1af9daf3d11ba302c707ee127248823d0016f1e8"
    lines: "109-122"
    symbol: "mutants level: controls.sh (110), Sail mutants (111), test_tools.py and test_compare.py (112-113), Schnorr faults (114), verification faults (115), steptaint (117-119)"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/check.sh#L109-L122"
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/check.sh"
    blob: "1af9daf3d11ba302c707ee127248823d0016f1e8"
    lines: "139-141"
    symbol: "failed gives FAIL and exit 1 before open gives INCOMPLETE and exit 3; else PASS"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/check.sh#L139-L141"
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/check.sh"
    blob: "1af9daf3d11ba302c707ee127248823d0016f1e8"
    lines: "83-85"
    symbol: "full level: make check-$t for taint, cpus and the other targets (83-84); make check-rust-cpus on x86-64 (85)"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/check.sh#L83-L85"
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/check.sh"
    blob: "1af9daf3d11ba302c707ee127248823d0016f1e8"
    lines: "102"
    symbol: "full level: step formulas bash tools/verify.sh"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/check.sh#L102"
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/README.md"
    blob: "4134e45debe35bd883b25b2f44f250c2e1220836"
    lines: "252"
    symbol: "'The last line reads PASS, FAIL or INCOMPLETE.'"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/README.md#L252"
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/SOUNDNESS.md"
    blob: "71824a3de7e3f5e876758fa6dd0868de75f59de2"
    lines: "657"
    symbol: "check.sh runs the checks at five levels 'and ends with PASS, FAIL or INCOMPLETE'"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/SOUNDNESS.md#L657"
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/SOUNDNESS.md"
    blob: "71824a3de7e3f5e876758fa6dd0868de75f59de2"
    lines: "677"
    symbol: "17 controls of controls.sh; five need x86-64 and are skipped elsewhere; one also needs AVX-512 IFMA and qemu-aarch64, another also needs Charon and Aeneas"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/SOUNDNESS.md#L677"
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/REQUIREMENTS.md"
    blob: "f63c7d3e8aae6d53a46eb065126df3bfebe269b1"
    lines: "69"
    symbol: "Charon and Aeneas 'are required to check that translation'"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/REQUIREMENTS.md#L69"
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/REQUIREMENTS.md"
    blob: "f63c7d3e8aae6d53a46eb065126df3bfebe269b1"
    lines: "90"
    symbol: "the cross compiler and qemu-user for check-cpus; qemu-user for check-rust-cpus"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/REQUIREMENTS.md#L90"
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/proofs/NistP/GoSmall/README.md"
    blob: "a068e6a4bfa019c0254225d51afa8ac7c7826284"
    lines: "201"
    symbol: "the first stage needs Go, binutils, qemu-aarch64 and a core with AVX-512 IFMA; 'refused needs the same except binutils'"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/proofs/NistP/GoSmall/README.md#L201"
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/examples/schnorr/faults.sh"
    blob: "ec9377b09c69578132bd72eb7ddc14fef0c4eee9"
    lines: "12-17"
    symbol: "no valgrind prints 'skipped, needs valgrind' and goes on (12); each fault is built with make's stderr sent to /dev/null, and a failed build prints 'does not build' and exits 1 (17)"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/examples/schnorr/faults.sh#L12-L17"
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/examples/schnorr/Makefile"
    blob: "e1bd5a4ec5fbae28b3bd11d5184d057b97cbfc69"
    lines: "27-38"
    symbol: "cases.txt is made by python3 (27-28) and the library by make in code/small (29-30); faults needs both, then runs faults.sh (37-38)"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/examples/schnorr/Makefile#L27-L38"
links:
  - type: "about"
    target: "SPC-anthropic-000002-proofs-soundness"
  - type: "about"
    target: "SPC-anthropic-000002-implementations"
  - type: "cites"
    target: "FND-221469"
    note: "Same step() path and lines 139-141, different mechanism and verdict, not a duplicate: it reports that the non-x86 other pattern of lines 13-14 does not match the mutants level's own x86 skip lines, so a clean AArch64 run exits 3 INCOMPLETE instead of PASS. This record is about a missing tool on any host, hidden from the line 19 test, giving FAIL and exit 1 instead of INCOMPLETE."
  - type: "cites"
    target: "GRV-142862"
    note: "Null result on the same exit codes: FAIL exits 1, INCOMPLETE exits 3, and missing AVX-512 IFMA or ADX sets open through on(). It describes the L19 rewrite to 127 but does not trace a step whose tool is absent."
  - type: "cites"
    target: "GRV-146269"
    note: "Null result saying L19's remap makes host limitations land in open rather than failed; this record shows steps where a missing tool lands in failed."
finding_type: "discrepancy"
claim: "In anthropics/crypto-notes a9d52cd5 (notes/000002-fast-p521-p384), check.sh L7 says the last line is INCOMPLETE when 'a tool is missing', and L140 exits 3 for INCOMPLETE. step() turns a nonzero status into 127, printed as 'no end', only if the last 5 lines of the step's log match L19's patterns (Error 127, not found at the end of a line, no such command, is not installed, a line starting INCOMPLETE). Any other nonzero status prints FAILED (L23), and L139 then prints FAIL and exits 1 before INCOMPLETE is considered. For these steps a missing tool leaves no such line in the last 5, so the level ends FAIL, exit 1, contrary to L7: mutants L110, where controls.sh sends each control's output to its own log and prints only FAILS (controls.sh L10-11), when python3, go, qemu-aarch64, Charon or Aeneas is missing inside a control; L111, the Sail mutants, whose tail is diff output, with python3 or lake missing; L113, test_compare.py, with lake missing (FileNotFoundError traceback); L114, the Schnorr faults, with no C compiler after a full build (faults.sh L17 sends make's stderr to /dev/null); L119 with cargo missing; full L102 with lake missing; and full L84 (make check-cpus) and L85 (make check-rust-cpus), whose recipes send the command's stderr to /dev/null before exit 1, with qemu-user, or for L85 cargo, missing. Lake at L110, python3 at L102 and L118, and valgrind at check-taint and faults.sh L12 give INCOMPLETE as L7 says."
targets: ["SPC-anthropic-000002-proofs-soundness", "SPC-anthropic-000002-implementations"]
claimed_severity: "low"
severity_argument: "Low (policy/severity.yaml low: 'A deviation with no plausible path to a broken property'). The script breaks its own documented contract for its verdict and exit status: L7 gives INCOMPLETE for a missing tool and L140 exits 3 for it, but these runs print FAIL and exit 1, the same verdict and status as a run in which a planted fault was not refused (L5, L23, L139). It fails closed: no run of a traced step prints PASS for a missing tool, and no cryptographic result changes. Informational is the floor if a reviewer judges it a documentation slip, since one fix is to reword L7."
assumptions:
  - "Each row's level verdict assumes the level's other steps pass; the table gives each step's own result."
  - "The pinned scripts print the same kind of message as the stand-ins of the reproduction script for an absent program (bash 'command not found', dash 'not found', a Python FileNotFoundError traceback, GNU make 'Error 1' after a command whose stderr is dropped). Rows L110, L114, L84 and L85 do not depend on that wording, since the message never reaches check.sh's log."
  - "The L114 compiler row assumes the build folder of an earlier full run, as check.sh L5 says the mutants level runs 'after full'."
  - "The L84 check-cpus row assumes the cross compilers are present and qemu-user is not; with a cross compiler missing, its 'not found' line reaches the log and the step ends no end."
evidence: "Read at a9d52cd52f439085d5bcb306a8c318cd258878e9 with git show, under notes/000002-fast-p521-p384: check.sh L1-141 (blob 1af9daf3); README.md L245-252 (4134e45d); SOUNDNESS.md L655-679 (71824a3d); REQUIREMENTS.md L60-72, L90 (f63c7d3e); proofs/NistP/GoSmall/README.md L197-201 (a068e6a4); examples/schnorr/faults.sh L1-40 (ec9377b0); examples/schnorr/Makefile L20-40 (e1bd5a4e). Outside the pin's listed paths, at the same commit: proofs/tools-machine/controls.sh L1-32 (ae18302c); proofs/tools-aeneas/controls.sh L1-8, L48-51 (522756ca); proofs/NistP/GoSmall/check.sh L1-8, L38-41, gate/refused.py L7, Trace/record.py L185; proofs/sail/check.sh L1-19 (3cdd905d) and mutants.py L1-7; formulas/tools/test_compare.py L1-12 (2f10d00a), verify.sh L1-11 (86e1f529), compare_lean.py L675-684; code/small/Makefile L89-92, L146, L150-154, L257-259 (44a2b2fc); bench/ct/steptaint/mutants.py L58 (0b27de17); bench/ablations/verification/faults.sh, bench/ct/steptaint/run.sh and small.sh. git grep at the pin over the note for INCOMPLETE and for missing-tool wording: only check.sh L7 speaks of a missing tool, and README.md L252 and SOUNDNESS.md L657 list the three verdicts with no exit status. The reproduction script (own stdlib model) pulls L13, L18, L19 and L22 out of check.sh at run time, captures the messages of bash, dash, GNU make, diff and Python for an absent program from stand-ins of its own, and classifies each step's log tail. Nothing pinned was built or run."
evidence_receipts:
  - claim: "check.sh L19 turns a nonzero step status into 127 only when the last 5 log lines match its patterns; L23 prints FAILED otherwise; L139-141 print FAIL and exit 1 before INCOMPLETE and exit 3."
    pin_index: 1
    method: "source"
    result: "supports"
    limitations: "The script pulls the patterns, the tail length and the no-end statuses out of the pinned lines at run time and prints them."
  - claim: "With python3, go, qemu-aarch64, Charon or Aeneas missing inside a control, mutants L110 ends FAILED, because controls.sh keeps each control's output in its own log and prints only FAILS lines."
    pin_index: 2
    method: "derivation"
    result: "supports"
    limitations: "controls.sh L10-11 and L32 are outside the pin's listed paths. That such a control exits nonzero is inferred from set -e and check=True in the scripts it runs; the controls were not run."
  - claim: "With the real messages of bash, dash, make, diff and Python for an absent program, the model gives FAILED for mutants L111, L113 (lake), L114 (compiler), L119 (cargo) and full L84 (qemu-user), L85 and L102 (lake), and no end for the other rows."
    pin_index: 3
    method: "derivation"
    result: "supports"
    limitations: "Messages captured from stand-ins on the drafting host (bash 5.2, dash, GNU Make 4.3, Python 3.13), not from the pinned scripts; other steps of each level are assumed to pass."
finder_confidence: 0.8
prior_art: "FND-221469 (in review, claimed low), the record whose lead this task follows, reports another fault on the same step() path and lines 139-141: line 14's non-x86 other pattern does not match the mutants level's own x86 skip lines, so a clean AArch64 run exits 3 INCOMPLETE instead of PASS. Its body notes that faults.sh L12's valgrind skip is a 'genuine missing tool, should be INCOMPLETE', which this record's model agrees with. This record differs in mechanism (the L19 tail test, and output hidden by controls.sh, faults.sh, make recipes, tracebacks and diff), in condition (a missing tool, on any host) and in the wrong verdict (FAIL and exit 1 instead of INCOMPLETE and exit 3); a fix for either leaves the other open. GRV-142862 (null result) audits the same exit codes and the on() skips for missing AVX-512 IFMA or ADX, and describes the L19 rewrite; it does not trace a step whose tool is absent. GRV-146269 (null result) says that line 19 remaps such a failure \"so host limitations land in open rather than failed\"; this record shows steps where a missing tool lands in failed. MCP search with a fixed query set (the question's key terms, both target nodes, check.sh step status 127 not found pattern, tools-machine/controls.sh, sail/check.sh mutants, formulas/tools/test_compare.py, examples/schnorr/faults.sh) and duplicate_check (duplicate only through this task's own subject lead): no record states that a missing tool makes check.sh print FAIL."
follow_ups: []
---

# check.sh says a missing tool gives INCOMPLETE, but with some tools missing mutants and full end FAIL, exit 1

## What the text says

check.sh, the P-521 and P-384 note's check script, says on line 7: "The last line is PASS, FAIL or INCOMPLETE (a tool is missing, a part was skipped on this processor, a limit was hit, or a timing verdict is open)." Lines 139-141 exit 1 after FAIL and 3 after INCOMPLETE.

## The issue

This is about the note's check script, not SHRINCS. check.sh counts a failed step as "no end" (giving INCOMPLETE) only when text such as "not found" is in its last five output lines (line 19). Several steps hide that text. proofs/tools-machine/controls.sh keeps each control's output in its own log and prints only "FAILS"; the Schnorr fault script and two make targets discard the message; Python words it differently, and the Sail mutants diff pushes it out. So with python3, lake, go, qemu-aarch64, Charon, Aeneas, cargo, qemu-user or the C compiler missing, the mutants or full level can end FAIL, exit 1.

## Does it matter

A little: a missing tool never gives PASS. But a reader or a CI job cannot tell a missing tool from an accepted fault from check.sh's output and exit status alone (the cause is only in a control's own log). For the fault script and the make targets it is printed nowhere. No text says FAIL is meant.

## What would fix it

Widen line 19's test, for example by having the controls and fault scripts exit 77, which line 22 already reads as "no end", when a tool is absent; or have them print the "not found" line; or reword line 7.

## Words I introduce

- **Step:** one command that check.sh runs through its step function (lines 15-26), with stdout and stderr in one log; check.sh prints "ok", "partly", "no end" or "FAILED" for it.
- **Accepted fault:** a planted fault that a check did not refuse; the mutants level's faults "have to be refused" (check.sh line 5), and a step that finds one exits nonzero and prints FAILED.
- **Stand-in:** a small script of our own that calls a program which is not installed, used to capture the exact message that bash, sh, make or Python prints for it.

## Technical details

All lines are in `anthropics/crypto-notes` at `a9d52cd52f439085d5bcb306a8c318cd258878e9`, under `notes/000002-fast-p521-p384/`. The pin record lists `check.sh`, `README.md`, `SOUNDNESS.md`, `REQUIREMENTS.md`, `proofs/NistP/GoSmall/README.md`, `examples/schnorr/faults.sh` and `examples/schnorr/Makefile`; the other files named below are at the same commit but outside the pin's listed paths, so they are cited here and not pinned. Results in the tables are printed by the script under "Reproduction script".

### What check.sh promises

L7 gives the three verdicts and, for INCOMPLETE, the first reason "a tool is missing". L139 prints FAIL and exits 1 when `failed` is set, L140 prints INCOMPLETE and exits 3 when `open` is set, and L141 prints PASS. So FAIL wins over INCOMPLETE. README.md L252 ("The last line reads PASS, FAIL or INCOMPLETE") and SOUNDNESS.md L657 ("ends with PASS, FAIL or INCOMPLETE") list the verdicts and say nothing else about a missing tool. `git grep` at the pin over the note for `INCOMPLETE` finds check.sh L7, L19 and L140, README.md L252, SOUNDNESS.md L657 and a C identifier in `bench/ablations/double-base`; a case-insensitive grep for missing-tool wording (`missing tool`, `tool is missing`, `tools are missing`, `exit 3`) finds only check.sh L7 and L140. No text says that a missing tool may give FAIL.

### How a step is classified

`step()` (L15-24) runs the command in a subshell with stdout and stderr in one temporary log (L17). L19 keeps a nonzero status unless `tail -n 5` of the log matches `Error 127|not found$|no such command|is not installed|^INCOMPLETE`, in which case the status becomes 127. L22 prints "no end" and sets `open` for 77, 124, 127 and 137. L23 prints FAILED and the last 20 log lines for any other nonzero status and sets `failed`. A step whose first word is the absent program gets status 127 from the shell itself.

### Steps that end FAILED for a missing tool

| check.sh line | step | absent tool | last lines of the step's log | check.sh prints |
|---|---|---|---|---|
| mutants L110 | `bash tools-machine/controls.sh` | python3 (lake present); go or qemu-aarch64; Charon or Aeneas | only `as expected: ...` and `FAILS (.lake/controls/<name>.log): <command>` lines (controls.sh L11) | FAILED |
| mutants L111 | `env JOBS=2 bash sail/check.sh mutants` | python3; lake with `BUILT` unset | 106 lines of diff output against the 105 stored lines (sail/check.sh L17) | FAILED |
| mutants L113 | `python3 tools/test_compare.py` | lake with `LEAN` unset | `FileNotFoundError: [Errno 2] No such file or directory: 'lake'` (test_compare.py L11-12, `check=True`) | FAILED |
| mutants L114 | `make faults` in `examples/schnorr` | C compiler, after a full build | `does not build: <first fault>`, then make's `Error 1` (faults.sh L17) | FAILED |
| mutants L119 | `python3 mutants.py build && ...` in `bench/ct/steptaint` | cargo | `FileNotFoundError ... 'cargo'` (mutants.py L58, `check=True`) | FAILED |
| full L84 | `make check-cpus` in `code/small` | qemu-user, cross compilers present | make's echo of the recipe, then `Error 1` (code/small/Makefile L153-154 send stderr to /dev/null, then `exit 1`) | FAILED |
| full L85 | `make check-rust-cpus` in `code/small` | cargo; qemu-user | make's echo of the recipe, then `Error 1` (code/small/Makefile L258-259, `2> /dev/null`, then `grep` and `exit 1`) | FAILED |
| full L102 | `bash tools/verify.sh` in `formulas` | lake | traceback, then `FAILED` (compare_lean.py L680-683 catch only `CalledProcessError`; verify.sh L9-11) | FAILED |

With any one of these, and the level's other steps passing, the level prints FAIL and exits 1. In the controls row, controls.sh L5-6 first builds with lake, then L9 skips a control only when its architecture differs, and L10-11 run each control with stdout and stderr in `.lake/controls/<name>.log`, print `FAILS (<log>): <command>` for any nonzero exit, and set `bad`; L32 exits with it. SOUNDNESS.md L677 says that one x86-64 control "also needs AVX-512 IFMA and qemu-aarch64, and another also needs Charon and Aeneas"; GoSmall README L201 says the `refused` stage (controls.sh L24) needs Go and qemu-aarch64, and REQUIREMENTS.md L69 says Charon and Aeneas "are required to check that translation" (controls.sh L30 runs `tools-aeneas/controls.sh`, whose L4 sets `bad=1` when a failing run names no reason). Ten of the 17 controls start with `python3` or `lake env python3`. REQUIREMENTS.md L90 names qemu-user for `check-cpus` and `check-rust-cpus`.

### Steps that report a missing tool as line 7 says

| check.sh line | absent tool | last lines of the step's log | check.sh prints |
|---|---|---|---|
| mutants L110 | lake | bash's `lake: command not found` (controls.sh L6 redirects only stdout) | no end |
| mutants L112, L113 | python3 | `command not found`, status 127 | no end |
| mutants L114 | valgrind | `skipped, needs valgrind: ...` (faults.sh L12) | partly |
| mutants L114 | python3, no `build/cases.txt` yet | `/bin/sh: 1: python3: not found`, `Error 127` (Makefile L27-28) | no end |
| mutants L115 | clang or gcc | `sh: 1: clang: not found` | no end |
| mutants L117, L118 | python3 or cargo | `not found` as the last line | no end |
| mutants L119 | python3 | `sh: 1: python3: not found` | no end |
| full L31-35, L91, L98 | the step's first word (python3, go, lake) | `command not found`, status 127 | no end |
| full L84 | valgrind (`check-taint`) | `/bin/sh: 1: valgrind: not found`, then `Error 1` (code/small/Makefile L90 keeps stderr) | no end |
| full L102 | python3 | four `command not found` lines, then `FAILED` | no end |

The other full-level steps (L36, the other `check-*` targets of L84, L86-90, L92-93, L96-97, L99-101, L103-108 and the experiments of L38-66) were not traced, and this record makes no claim on them.

### Consequence

For the controls (L110), a reader or a CI job cannot tell a missing tool from an accepted fault from check.sh's output and exit status alone (the cause is only in `.lake/controls/<name>.log`). For the Schnorr faults (L114) and `check-cpus` and `check-rust-cpus` (L84-85), the cause is in no log: faults.sh L17 and code/small/Makefile L154 and L259 send the message to /dev/null. For the Sail mutants (L111) the `not found` line or the traceback is at the head of a 106-line diff, outside the 20 lines L23 prints. For L113, L119 and L102 the 20 printed lines include the `FileNotFoundError` line naming the tool, but the step still counts as FAILED and the level as FAIL with exit 1, the verdict and status of a fault that was not refused.

### Stand-in method

Nothing pinned was built or run. To avoid guessing the messages, the script runs stand-ins of its own that call a name not on `PATH` (checked with `shutil.which`): `bash -c`, `sh -c` (dash), Python's `subprocess.run(..., check=True)`, and GNU make with recipes of the same shapes as the pinned ones (through the shell; a loop that keeps stderr; a loop with `2> /dev/null || exit 1`; one with `2> /dev/null | grep ... || exit 1`; a line that exits 1). It also runs `diff - stored.txt` with empty input against the stored Sail record (`proofs/sail/results/mutants-x86.txt` then `-arm.txt`, 105 lines). It replaces the absent name by the tool's name and keeps the stand-in's own file names and line numbers, since L19 reads only how a line ends. It then applies the patterns it pulled from check.sh L19 to the last 5 lines of each step's log, built from those messages and from pinned text (controls.sh's 17 commands and log names, faults.sh's rows, the stored Sail record). It also checks that the pinned recipe lines of `check-cpus`, `check-rust-cpus` and `check-taint`, which make echoes, contain none of the patterns.

### What would fix it

Any one of these: widen L19's test or pass a dedicated status through, for example 77, which L22 already reads as "no end", from controls.sh, tools-aeneas/controls.sh, faults.sh and the make recipes when a tool is absent; have controls.sh copy a failing control's last lines into its own output and let faults.sh and the two make targets keep the "not found" line; check for the needed tools in `step()` before a step runs; or reword L7 to say that a missing tool can also give FAIL.

### Limits

- Nothing pinned was built or run. Each row is a reading of the pinned scripts, classified by the model; the exact messages of the pinned scripts are inferred from the stand-ins (bash 5.2, dash, GNU Make 4.3 and Python 3.13 on the drafting host). Rows L110, L114, L84 and L85 do not depend on the wording, since the message never reaches check.sh's log.
- That a control needing go, qemu-aarch64, Charon or Aeneas exits nonzero when the tool is absent is inferred from `set -eo pipefail` (GoSmall check.sh L6), `check=True` (gate/refused.py L7 runs `go build`; Trace/record.py L185 runs `go test` with `-exec qemu-aarch64`) and tools-aeneas/controls.sh L4. The controls were not run. That every control fails with python3 missing is inferred; one failing control is enough.
- For L85 with qemu-user missing, that cargo's error about the runner goes to stderr, which the recipe drops, is inferred.
- The L114 compiler row assumes the build folder of an earlier full run.
- (inferred) An x86-64 host without AVX-512 IFMA likely also ends FAIL at L110: controls.sh L9 skips a control only by architecture, and the GoSmall `refused` control (L24) needs a core with AVX-512 IFMA (GoSmall README L201, SOUNDNESS.md L677). L7 promises INCOMPLETE when "a part was skipped on this processor". This was not traced.

### Relation to earlier records

FND-221469 (in review, claimed low) reports, in its own words, that check.sh's "non-x86 `other` pattern at lines 13-14 does not match the skip lines its own mutants branch emits", so that on AArch64 "a clean `./check.sh mutants` run sets open=1 at line 21 and exits 3 INCOMPLETE at lines 139-141 instead of PASS". It shares `step()` and L139-141 with this record, but its mechanism is the L13-14 filter of L18, its condition is a clean run on AArch64, and its wrong verdict is INCOMPLETE where PASS is due. This record's mechanism is the L19 tail test, with the cause hidden by controls.sh, faults.sh, make recipes, tracebacks and diff output; its condition is a missing tool on any host; and its wrong verdict is FAIL and exit 1 where INCOMPLETE and exit 3 are due. Fixing either leaves the other open. FND-221469's body calls the valgrind skip at faults.sh L12 a "genuine missing tool, should be INCOMPLETE"; the model agrees for that row. GRV-142862 (null result) audits the same exit codes and finds that missing AVX-512 IFMA or ADX sets `open` through `on()`; it describes the L19 rewrite to 127 but does not trace a step whose tool is absent. GRV-146269 (null result) says that line 19 remaps a failure whose log tail shows a missing tool "so host limitations land in open rather than failed"; this record shows steps where a missing tool lands in failed instead.

## Subagent verification

A claude subagent researched and drafted this record, a second claude subagent checked every statement against the pin and its corrections are applied, and the operator checked the key line citations against the pin.

## Reproduction script

Usage: `CRYPTO_NOTES=<clone of anthropics/crypto-notes with a9d52cd5 fetched> python3 -I model.py`. Python standard library only; it needs bash, sh, GNU make and diff for the stand-ins and runs nothing from the pinned tree.

```python
#!/usr/bin/env python3
# model.py: stdlib model of the status logic of check.sh (note 000002, crypto-notes a9d52cd5)
# for steps of the mutants and full levels when one executable is absent.
# Reads the pinned text with `git show` (data only); builds and runs nothing pinned.
# The status rules are not copied: the script pulls the regular expressions and the status
# list out of check.sh lines 13, 18, 19 and 22 at run time and applies them to log tails.
# Stand-in method: the messages that bash, dash, make, diff and Python print for an absent
# program are captured at run time from tiny stand-ins of our own that call a name not on
# PATH; the name is then replaced by the tool's name. Only a message's ending matters to
# line 19, so the stand-in's own file names and line numbers are kept.
# Usage: CRYPTO_NOTES=<clone with the pin fetched> python3 -I model.py   (needs bash, sh, make, diff)
import os, re, shutil, subprocess, sys, tempfile

GIT = os.environ.get('CRYPTO_NOTES', 'crypto-notes')
COMMIT = 'a9d52cd52f439085d5bcb306a8c318cd258878e9'
BASE = 'notes/000002-fast-p521-p384/'

def pinned(path):
    return subprocess.run(['git', '-C', GIT, 'show', COMMIT + ':' + BASE + path], capture_output=True, text=True, check=True).stdout

def blob(path):
    return subprocess.run(['git', '-C', GIT, 'rev-parse', COMMIT + ':' + BASE + path], capture_output=True, text=True, check=True).stdout.strip()

for p in ('check.sh', 'examples/schnorr/faults.sh', 'examples/schnorr/Makefile', 'proofs/tools-machine/controls.sh', 'code/small/Makefile'):
    print('blob %s %s' % (blob(p)[:8], p))

check = pinned('check.sh').split('\n')
L = lambda n: check[n - 1]
m19 = re.search(r"grep -qE '([^']*)'", L(19)); assert m19, L(19)
NOT_FOUND = re.compile(m19.group(1))
TAIL = int(re.search(r'tail -n (\d+)', L(19)).group(1))
m18 = re.search(r"grep -E '([^']*)'", L(18)); LEFT = re.compile(m18.group(1))
OTHER = re.compile(re.search(r"other='([^']*)'", L(13)).group(1))     # x86-64 value
NO_END = {int(s) for s in re.match(r'\s*([0-9|]+)\)', L(22)).group(1).split('|')}
print('check.sh L19 patterns:', m19.group(1), '| tail lines:', TAIL)
print('check.sh L22 no-end statuses:', sorted(NO_END))
print('check.sh L139-141:', ' / '.join(L(n).strip() for n in (139, 140, 141)))

def classify(status, log):
    lines = log.rstrip('\n').split('\n')
    left = sorted({l for l in lines if LEFT.search(l) and not OTHER.search(l)})
    if status != 0 and any(NOT_FOUND.search(l) for l in lines[-TAIL:]):
        status = 127
    if status == 0:
        return ('partly' if left else 'ok'), status
    return ('no end' if status in NO_END else 'FAILED'), status

# ---- stand-ins: capture real messages for an absent program -------------------------------
ABSENT = 'absent-tool-%d' % os.getpid()
assert shutil.which(ABSENT) is None
tmp = tempfile.mkdtemp()
def run(cmd, stdin=''):
    r = subprocess.run(cmd, cwd=tmp, input=stdin, capture_output=True, text=True)
    return r.returncode, (r.stdout + r.stderr).rstrip('\n')
def make(recipe):
    open(tmp + '/Makefile', 'w').write('t:\n' + ''.join('\t' + l + '\n' for l in recipe))
    st, out = run(['make', '--no-print-directory', 't'])
    return st, out
st_b, BASH = run(['bash', '-c', ABSENT + ' x'])                 # bash: a command not on PATH
st_d, DASH = run(['sh', '-c', ABSENT + ' x'])                   # dash (sh)
st_p, PYTB = run([sys.executable, '-I', '-c', 'import subprocess; subprocess.run([%r, "env"], check=True, capture_output=True)' % ABSENT])
st_ms, MAKE_SH = make([ABSENT + ' x > out.txt'])                # make runs the line through /bin/sh
st_mf, MAKE_FOR = make(['for c in 0 2; do %s -q x $$c || exit 1; done' % ABSENT])        # loop, stderr kept
st_mh, MAKE_HID = make(['for c in a b; do %s -cpu $$c x 2> /dev/null || exit 1; done' % ABSENT])   # stderr dropped
st_mp, MAKE_PIPE = make(["for c in a b; do %s test -q 2> /dev/null | grep 'ok. 1 passed' || exit 1; done" % ABSENT])
st_m1, MAKE_ONE = make(['sh -c "echo does-not-build-line; exit 1"'])     # a recipe line that exits 1
sail = (pinned('proofs/sail/results/mutants-x86.txt') + pinned('proofs/sail/results/mutants-arm.txt'))
open(tmp + '/stored.txt', 'w').write(sail)
st_df, DIFF = run(['diff', '-', 'stored.txt'])                   # empty input against the stored record
shutil.rmtree(tmp)
print('stand-in statuses: bash %d, sh %d, python %d, make via sh %d, make loop %d, make hidden %d, make pipe %d, make exit-1 %d, diff %d'
      % (st_b, st_d, st_p, st_ms, st_mf, st_mh, st_mp, st_m1, st_df))
print('stand-in last lines:')
for name, text in (('bash', BASH), ('sh', DASH), ('python', PYTB), ('make via sh', MAKE_SH), ('make loop', MAKE_FOR), ('make hidden', MAKE_HID)):
    print('  %-12s %s' % (name, text.split('\n')[-1].replace(ABSENT, '<absent>')))
sub = lambda text, tool: text.replace(ABSENT, tool)
mk_err = lambda text: '\n'.join(l for l in text.split('\n') if l.startswith('make: ***'))
print('stored Sail mutants record (x86 then arm), lines: %d; diff of empty input prints %d lines' % (len(sail.rstrip('\n').split('\n')), len(DIFF.split('\n'))))

# ---- pinned text used to build tails --------------------------------------------------------
controls = pinned('proofs/tools-machine/controls.sh').split('\n')
entries = [l.split(None, 1) for l in controls[13:30]]          # controls.sh L14-30
assert len(entries) == 17 and all(a in ('any', 'x86_64') for a, _ in entries)
logname = lambda cmd: '.lake/controls/' + re.sub(r'[^A-Za-z0-9\n]', '-', cmd) + '.log'   # as L10 names it
py_led = [c for _, c in entries if c.split()[0] == 'python3' or c.startswith('lake env python3')]
print('controls.sh entries: %d, run by python3 or lake env python3: %d' % (len(entries), len(py_led)))
ok_but = lambda i: '\n'.join(('FAILS (%s): %s' % (logname(c), c)) if j == i else 'as expected: ' + c for j, (_, c) in enumerate(entries))
fails = lambda cmds: '\n'.join('FAILS (%s): %s' % (logname(c), c) for c in cmds)
faults = pinned('examples/schnorr/faults.sh').split('\n')
first_change = faults[19].split(None, 2)[2]                    # faults.sh L20, the first row
taint_rows = [l.split(None, 2)[2] for l in faults[38:40]]      # faults.sh L39-40, the taint rows
small = pinned('code/small/Makefile').split('\n')
recipes = {'check-cpus': small[150:154], 'check-rust-cpus': small[257:259], 'check-taint': small[89:92]}   # L151-154, L258-259, L90-92
for t, lines in recipes.items():
    print('code/small/Makefile %s recipe lines matching L19: %d of %d' % (t, sum(bool(NOT_FOUND.search(l)) for l in lines), len(lines)))

# (level, check.sh line, step, absent tool, exit status, log tail, basis)
C = [
 ('mutants', 110, 'proofs: bash tools-machine/controls.sh', 'lake', 2, sub(BASH, 'lake'),
  'controls.sh L6 sends only stdout to build.log, tails it and exits 2 (pin); bash message (stand-in)'),
 ('mutants', 110, 'proofs: bash tools-machine/controls.sh', 'python3 (lake present)', 1, fails([c for _, c in entries]),
  'L11 sends each control to its own log and prints FAILS on any nonzero exit; L32 exits 1 (pin); every control failing (inferred)'),
 ('mutants', 110, 'proofs: bash tools-machine/controls.sh', 'go or qemu-aarch64 (one control fails)', 1, ok_but(10),
  'GoSmall README L201 (pin); that control (L24) exits nonzero (inferred); the others assumed to pass'),
 ('mutants', 110, 'proofs: bash tools-machine/controls.sh', 'charon or aeneas', 1, ok_but(16),
  'tools-aeneas/controls.sh L4, L51 (pin); the others assumed to pass'),
 ('mutants', 111, 'proofs: env JOBS=2 bash sail/check.sh mutants', 'python3', st_df, sub(BASH, 'python3') + '\n' + DIFF,
  'sail/check.sh L3 set -euo pipefail, L17 pipes into diff with the stored record (pin); bash and diff output (stand-in)'),
 ('mutants', 111, 'proofs: env JOBS=2 bash sail/check.sh mutants', 'lake (BUILT unset)', st_df, sub(PYTB, 'lake') + '\n' + DIFF,
  'sail/mutants.py L7 runs lake with check=True (pin); traceback and diff (stand-in)'),
 ('mutants', 112, 'formulas: python3 tools/test_tools.py', 'python3', st_b, sub(BASH, 'python3'), 'check.sh L17 runs the command itself (pin)'),
 ('mutants', 113, 'formulas: python3 tools/test_compare.py', 'python3', st_b, sub(BASH, 'python3'), 'as above'),
 ('mutants', 113, 'formulas: python3 tools/test_compare.py', 'lake (LEAN unset)', st_p, sub(PYTB, 'lake'),
  'test_compare.py L11-12 call lake with check=True at import (pin); traceback (stand-in)'),
 ('mutants', 114, 'examples/schnorr: make faults', 'valgrind', 0, '\n'.join('skipped, needs valgrind: ' + c for c in taint_rows), 'faults.sh L12 (pin)'),
 ('mutants', 114, 'examples/schnorr: make faults', 'C compiler, after a full build', st_m1,
  'does not build: %s\n%s' % (first_change, mk_err(MAKE_ONE)), 'faults.sh L17 drops make stderr and exits 1; Makefile L37-38 (pin); make line (stand-in)'),
 ('mutants', 114, 'examples/schnorr: make faults', 'python3, no build/cases.txt yet', st_ms, sub(MAKE_SH, 'python3'),
  'Makefile L27-28 (pin); shell and make lines (stand-in)'),
 ('mutants', 115, 'bench/ablations/verification: sh faults.sh', 'clang or gcc', st_d, sub(DASH, 'clang'), 'faults.sh L3 set -eu, L8 and L11 (pin); dash (stand-in)'),
 ('mutants', 117, 'bench/ct/steptaint: env WORKERS=.. sh run.sh build', 'python3', 2, sub(DASH, 'python3'), 'run.sh L8 exits 2 (pin); dash (stand-in)'),
 ('mutants', 117, 'bench/ct/steptaint: env WORKERS=.. sh run.sh build', 'cargo', 2, sub(DASH, 'cargo'), 'run.sh L5 (pin); dash (stand-in)'),
 ('mutants', 118, 'bench/ct/steptaint: env WORKERS=.. bash small.sh build', 'python3', 2,
  'controls not as expected\n== seeded.py\n' + sub(BASH, 'python3'), 'small.sh L6, L31-33 (pin); bash (stand-in)'),
 ('mutants', 118, 'bench/ct/steptaint: env WORKERS=.. bash small.sh build', 'cargo', 2, sub(BASH, 'cargo'), 'small.sh L10 (pin); bash (stand-in)'),
 ('mutants', 119, "bench/ct/steptaint: sh -c 'python3 mutants.py build && ..'", 'python3', st_d, sub(DASH, 'python3'), 'dash (stand-in)'),
 ('mutants', 119, "bench/ct/steptaint: sh -c 'python3 mutants.py build && ..'", 'cargo', st_p, sub(PYTB, 'cargo'),
  'mutants.py L58 runs cargo with check=True (pin); traceback (stand-in)'),
 ('mutants', 121, "bench/ct/steptaint: echo 'skipped, needs AVX-512 IFMA'", '(host without IFMA)', 0, 'skipped, needs AVX-512 IFMA', 'check.sh L121 (pin)'),
 ('full', 31, 'map: python3 check.py', 'python3', st_b, sub(BASH, 'python3'), 'any step whose first word is the absent tool'),
 ('full', 84, 'code/small: make check-taint', 'valgrind', st_mf, sub(MAKE_FOR, 'valgrind'),
  'code/small/Makefile L90 keeps stderr (outside the list); make and sh (stand-in)'),
 ('full', 84, 'code/small: make check-cpus', 'qemu-x86_64 (cross compilers present)', st_mh, sub(MAKE_HID, 'qemu-x86_64'),
  'code/small/Makefile L153-154: 2> /dev/null || exit 1 (outside the list); make (stand-in)'),
 ('full', 85, 'code/small: make check-rust-cpus', 'cargo', st_mp, sub(MAKE_PIPE, 'cargo'),
  'code/small/Makefile L258-259: 2> /dev/null | grep .. || exit 1 (outside the list); make (stand-in)'),
 ('full', 85, 'code/small: make check-rust-cpus', 'qemu-x86_64', st_mp, sub(MAKE_PIPE, 'cargo'),
  'same tail: the runner error goes to the dropped stderr (inferred)'),
 ('full', 91, 'go: go test -timeout 30m ./...', 'go', st_b, sub(BASH, 'go'), 'as L31'),
 ('full', 98, 'proofs: lake exe cache get', 'lake', st_b, sub(BASH, 'lake'), 'as L31'),
 ('full', 102, 'formulas: bash tools/verify.sh', 'lake', 1, sub(PYTB, 'lake') + '\nFAILED',
  'compare_lean.py L678-683 catch only CalledProcessError; verify.sh L9-11 (pin); traceback (stand-in)'),
 ('full', 102, 'formulas: bash tools/verify.sh', 'python3', 1, '\n'.join([sub(BASH, 'python3')] * 4) + '\nFAILED', 'verify.sh L6-11 (pin); bash (stand-in)'),
]

print()
print('%-7s %-4s %-58s %-40s %-6s %s' % ('level', 'line', 'step', 'absent', 'status', 'check.sh prints'))
res = []
for level, line, step, absent, status, log, basis in C:
    word, st = classify(status, log)
    res.append((level, line, absent, word))
    print('%-7s L%-3d %-58s %-40s %-6s %s (status %d)' % (level, line, step[:58], absent[:40], status, word, st))
print()
print('Steps that end FAILED although the cause is an absent tool:')
for level, line, absent, word in res:
    if word == 'FAILED': print('  %s L%d, absent %s' % (level, line, absent))
print()
def verdict(words):      # lines 139-141: any FAILED gives FAIL, exit 1, before INCOMPLETE is looked at
    if 'FAILED' in words: return 'FAIL, exit 1'
    if {'no end', 'partly'} & set(words): return 'INCOMPLETE, exit 3'
    return 'PASS, exit 0'
scen = {
 'mutants, lake absent (x86-64, IFMA)': [(110, 'lake'), (111, 'lake (BUILT unset)'), (113, 'lake (LEAN unset)')],
 'mutants, python3 absent, lake present': [(110, 'python3 (lake present)'), (111, 'python3'), (112, 'python3'), (113, 'python3'), (117, 'python3'), (118, 'python3'), (119, 'python3')],
 'mutants, valgrind absent': [(114, 'valgrind')],
 'mutants, C compiler absent after a full build': [(114, 'C compiler, after a full build'), (115, 'clang or gcc')],
 'mutants, go or qemu-aarch64 absent': [(110, 'go or qemu-aarch64 (one control fails)')],
 'mutants, charon or aeneas absent': [(110, 'charon or aeneas')],
 'mutants, cargo absent (IFMA host)': [(117, 'cargo'), (118, 'cargo'), (119, 'cargo')],
 'full, lake absent (traced steps only)': [(98, 'lake'), (102, 'lake')],
 'full, python3 absent (traced steps only)': [(31, 'python3'), (102, 'python3')],
 'full, valgrind absent (traced steps only)': [(84, 'valgrind')],
 'full, qemu-x86_64 absent (traced steps only)': [(84, 'qemu-x86_64 (cross compilers present)'), (85, 'qemu-x86_64')],
 'full, cargo absent (traced steps only)': [(85, 'cargo')],
}
look = {(r[1], r[2]): r[3] for r in res}
print('Level verdict, other steps assumed to pass:')
for name, keys in scen.items():
    words = [look[k] for k in keys]
    print('  %-46s %-44s -> %s' % (name, ', '.join('L%d %s' % (k[0], w) for k, w in zip(keys, words)), verdict(words)))
```

Output:

```
blob 1af9daf3 check.sh
blob ec9377b0 examples/schnorr/faults.sh
blob e1bd5a4e examples/schnorr/Makefile
blob ae18302c proofs/tools-machine/controls.sh
blob 44a2b2fc code/small/Makefile
check.sh L19 patterns: Error 127|not found$|no such command|is not installed|^INCOMPLETE | tail lines: 5
check.sh L22 no-end statuses: [77, 124, 127, 137]
check.sh L139-141: [ $failed = 0 ] || { echo FAIL; exit 1; } / [ $open = 0 ] || { echo INCOMPLETE; exit 3; } / echo PASS
stand-in statuses: bash 127, sh 127, python 1, make via sh 2, make loop 2, make hidden 2, make pipe 2, make exit-1 2, diff 1
stand-in last lines:
  bash         bash: line 1: <absent>: command not found
  sh           sh: 1: <absent>: not found
  python       FileNotFoundError: [Errno 2] No such file or directory: '<absent>'
  make via sh  make: *** [Makefile:2: t] Error 127
  make loop    make: *** [Makefile:2: t] Error 1
  make hidden  make: *** [Makefile:2: t] Error 1
stored Sail mutants record (x86 then arm), lines: 105; diff of empty input prints 106 lines
controls.sh entries: 17, run by python3 or lake env python3: 10
code/small/Makefile check-cpus recipe lines matching L19: 0 of 4
code/small/Makefile check-rust-cpus recipe lines matching L19: 0 of 2
code/small/Makefile check-taint recipe lines matching L19: 0 of 3

level   line step                                                       absent                                   status check.sh prints
mutants L110 proofs: bash tools-machine/controls.sh                     lake                                     2      no end (status 127)
mutants L110 proofs: bash tools-machine/controls.sh                     python3 (lake present)                   1      FAILED (status 1)
mutants L110 proofs: bash tools-machine/controls.sh                     go or qemu-aarch64 (one control fails)   1      FAILED (status 1)
mutants L110 proofs: bash tools-machine/controls.sh                     charon or aeneas                         1      FAILED (status 1)
mutants L111 proofs: env JOBS=2 bash sail/check.sh mutants              python3                                  1      FAILED (status 1)
mutants L111 proofs: env JOBS=2 bash sail/check.sh mutants              lake (BUILT unset)                       1      FAILED (status 1)
mutants L112 formulas: python3 tools/test_tools.py                      python3                                  127    no end (status 127)
mutants L113 formulas: python3 tools/test_compare.py                    python3                                  127    no end (status 127)
mutants L113 formulas: python3 tools/test_compare.py                    lake (LEAN unset)                        1      FAILED (status 1)
mutants L114 examples/schnorr: make faults                              valgrind                                 0      partly (status 0)
mutants L114 examples/schnorr: make faults                              C compiler, after a full build           2      FAILED (status 2)
mutants L114 examples/schnorr: make faults                              python3, no build/cases.txt yet          2      no end (status 127)
mutants L115 bench/ablations/verification: sh faults.sh                 clang or gcc                             127    no end (status 127)
mutants L117 bench/ct/steptaint: env WORKERS=.. sh run.sh build         python3                                  2      no end (status 127)
mutants L117 bench/ct/steptaint: env WORKERS=.. sh run.sh build         cargo                                    2      no end (status 127)
mutants L118 bench/ct/steptaint: env WORKERS=.. bash small.sh build     python3                                  2      no end (status 127)
mutants L118 bench/ct/steptaint: env WORKERS=.. bash small.sh build     cargo                                    2      no end (status 127)
mutants L119 bench/ct/steptaint: sh -c 'python3 mutants.py build && ..' python3                                  127    no end (status 127)
mutants L119 bench/ct/steptaint: sh -c 'python3 mutants.py build && ..' cargo                                    1      FAILED (status 1)
mutants L121 bench/ct/steptaint: echo 'skipped, needs AVX-512 IFMA'     (host without IFMA)                      0      partly (status 0)
full    L31  map: python3 check.py                                      python3                                  127    no end (status 127)
full    L84  code/small: make check-taint                               valgrind                                 2      no end (status 127)
full    L84  code/small: make check-cpus                                qemu-x86_64 (cross compilers present)    2      FAILED (status 2)
full    L85  code/small: make check-rust-cpus                           cargo                                    2      FAILED (status 2)
full    L85  code/small: make check-rust-cpus                           qemu-x86_64                              2      FAILED (status 2)
full    L91  go: go test -timeout 30m ./...                             go                                       127    no end (status 127)
full    L98  proofs: lake exe cache get                                 lake                                     127    no end (status 127)
full    L102 formulas: bash tools/verify.sh                             lake                                     1      FAILED (status 1)
full    L102 formulas: bash tools/verify.sh                             python3                                  1      no end (status 127)

Steps that end FAILED although the cause is an absent tool:
  mutants L110, absent python3 (lake present)
  mutants L110, absent go or qemu-aarch64 (one control fails)
  mutants L110, absent charon or aeneas
  mutants L111, absent python3
  mutants L111, absent lake (BUILT unset)
  mutants L113, absent lake (LEAN unset)
  mutants L114, absent C compiler, after a full build
  mutants L119, absent cargo
  full L84, absent qemu-x86_64 (cross compilers present)
  full L85, absent cargo
  full L85, absent qemu-x86_64
  full L102, absent lake

Level verdict, other steps assumed to pass:
  mutants, lake absent (x86-64, IFMA)            L110 no end, L111 FAILED, L113 FAILED        -> FAIL, exit 1
  mutants, python3 absent, lake present          L110 FAILED, L111 FAILED, L112 no end, L113 no end, L117 no end, L118 no end, L119 no end -> FAIL, exit 1
  mutants, valgrind absent                       L114 partly                                  -> INCOMPLETE, exit 3
  mutants, C compiler absent after a full build  L114 FAILED, L115 no end                     -> FAIL, exit 1
  mutants, go or qemu-aarch64 absent             L110 FAILED                                  -> FAIL, exit 1
  mutants, charon or aeneas absent               L110 FAILED                                  -> FAIL, exit 1
  mutants, cargo absent (IFMA host)              L117 no end, L118 no end, L119 FAILED        -> FAIL, exit 1
  full, lake absent (traced steps only)          L98 no end, L102 FAILED                      -> FAIL, exit 1
  full, python3 absent (traced steps only)       L31 no end, L102 no end                      -> INCOMPLETE, exit 3
  full, valgrind absent (traced steps only)      L84 no end                                   -> INCOMPLETE, exit 3
  full, qemu-x86_64 absent (traced steps only)   L84 FAILED, L85 FAILED                       -> FAIL, exit 1
  full, cargo absent (traced steps only)         L85 FAILED                                   -> FAIL, exit 1
```
