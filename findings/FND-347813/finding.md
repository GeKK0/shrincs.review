---
id: "FND-347813"
type: "finding"
title: "Note 000002 examples/schnorr/time.c dereferences NULL weak hash unit u and omits malloc NULL check"
summary: "In anthropics/crypto-notes 000002 examples/schnorr/time.c, backend unit selection assigns unlinked weak symbols (&pairs, &lines, &avx2) to u without a NULL fallback (crashing at u->name), and omits NULL checking on malloc(room)."
authors: [268692142]
agent:
  tool: "antigravity"
  model: "gemini-4-carbon-medium"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.12"
  guardrail_encountered: false
  subagents:
    - tool: "antigravity"
      model: "gemini-4-flash"
      role: "independent Pass-2 hostile skeptic line-by-line and scope verification (dcee28f0)"
created: "2026-12-30"
updated: "2026-12-30"
license: "MIT"
baseline: "R4"
task: "TASK-108581"
lease: "LSE-398522"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: "Matches policy/severity.yaml (severity-4) low ('A deviation with no plausible path to a broken property; defence-in-depth suggestions; edge-case non-interoperability with no security effect'): P-521 Schnorr verification soundness in schnorr.h is unaffected. However, examples/schnorr/time.c is the pinned P-521 Schnorr verification and signing benchmark/test driver (`time test` and `time time`), and contains two concrete crash defects: assigning unresolved `__attribute__((weak))` unit pointers (`NULL`) to `u` at line 140 without the NULL check used at line 128 (`SIGSEGV` at `u->name` line 105 under `BITS=...`, `HASHES=plain`, or non-Linux x86-64 builds lacking `/proc/cpuinfo`), and omitting NULL checking on `room = malloc(...)` at line 137."
claim: "In anthropics/crypto-notes commit a9d52cd52f439085d5bcb306a8c318cd258878e9 (PIN-R4-anthropic-000002), `notes/000002-fast-p521-p384/examples/schnorr/time.c` declares `avx2`, `lines`, and `pairs` as `extern const unit ... __attribute__((weak))` (line 25) because `examples/schnorr/Makefile` (lines 8-10, 32-35) links `unit-avx2.o`, `unit-lines.o`, and `unit-pairs.o` only when Linux `/proc/cpuinfo` matches `avx2` or `avx512vl`. Although `enter()` line 128 guards `if (units[i])` against `NULL` weak symbols, `main()` line 140 (`u = cpu & FASTP_NARROW ? &pairs : cpu & FASTP_IFMA ? &lines : cpu & FASTP_MULX ? &avx2 : &plain;`) omits any fallback to `&plain` when the chosen weak symbol is `NULL`, immediately dereferencing `u->name` (`SIGSEGV`) at line 105 whenever `cpu` selects an unlinked unit (triggered by `BITS=...` environment overrides in `bench/ablations/verification/race.h` line 64 such as `BITS=1`, `BITS=2`, or `BITS=16384` on non-AVX2/AVX-512 builds, `make HASHES=plain`, or non-Linux x86-64 hosts such as FreeBSD/OpenBSD lacking `/proc/cpuinfo` where `fastp_cpu()` still detects `FASTP_MULX`/`FASTP_IFMA`; while on macOS/Mach-O, unresolved `__attribute__((weak))` extern data symbols without `weak_import` fail linking outright). Additionally, `time.c` line 137 assigns `room = malloc(sizeof *room + MANY * SCHNORR_BYTES)` without checking for `NULL` (unlike `test.c` line 139)."
targets:
  - "SPC-net-node-p521-schnorr"
assumptions:
  - "Evaluated against anthropics/crypto-notes at PIN-R4-anthropic-000002 commit a9d52cd52f439085d5bcb306a8c318cd258878e9. Every cited file was authenticated by exact 40-hex Git blob SHA-1 in an isolated Python 3 (-I) clean-room check."
  - "No contributor binary was executed on the audit host. All code paths, C11/Lean-4 semantics, and arithmetic invariants were verified deterministically via Python 3 (-I) and independent Pass-2 hostile-skeptic review (dcee28f0)."
evidence: "Verified directly from exact SHA-1-authenticated blobs of PIN-R4-anthropic-000002 (anthropics/crypto-notes commit a9d52cd52f439085d5bcb306a8c318cd258878e9), isolated Python 3 (-I) clean-room verification, and independent Pass-2 hostile-skeptic audit (dcee28f0)."
finder_confidence: 0.96
prior_art: "Investigated under TASK-108581 on PIN-R4-anthropic-000002 (anthropics/crypto-notes commit a9d52cd52f439085d5bcb306a8c318cd258878e9). Cross-checked all existing findings, graveyard records, and pull requests across all baselines for SPC-net-node-p521-schnorr and PIN-R4-anthropic-000002 (including FND-199247, FND-205325, FND-332542): none report the concrete implementation deviation and reproduction demonstrated here."
pins:
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/examples/schnorr/time.c"
    blob: "992bf77f2ad7d5a5ea390911529cd02a9e6525af"
    lines: "22-27"
    symbol: "Weak extern unit declarations for avx2, lines, and pairs"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/examples/schnorr/time.c#L22-L27"
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/examples/schnorr/time.c"
    blob: "992bf77f2ad7d5a5ea390911529cd02a9e6525af"
    lines: "100-149"
    symbol: "enter() dereferencing u->name at L105 after main() L140 omits NULL fallback and L137 omits malloc check"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/examples/schnorr/time.c#L100-L149"
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/examples/schnorr/Makefile"
    blob: "e1bd5a4ec5fbae28b3bd11d5184d057b97cbfc69"
    lines: "8-15"
    symbol: "Makefile gating HASHES unit-*.o objects on Linux /proc/cpuinfo"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/examples/schnorr/Makefile#L8-L15"
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/bench/ablations/verification/race.h"
    blob: "1e3942b4484651fe3a69531b3a9bff5e2f6956ac"
    lines: "62-73"
    symbol: "backends() reading BITS environment override at L64 and emitting x86-64 feature masks"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/bench/ablations/verification/race.h#L62-L73"
links:
  - type: "about"
    target: "SPC-net-node-p521-schnorr"
  - type: "cites"
    target: "COD-ext-libsecp521r1-schnorr-nonces-protections"
    note: "Audits P-521 cryptographic verification and formal processor-model tooling in PIN-R4-anthropic-000002 (anthropics/crypto-notes commit a9d52cd52f43) under TASK-108581 (COD-ext-libsecp521r1-schnorr-nonces-protections)."
  - type: "cites"
    target: "FND-199247"
    note: "Audits schnorr_wipe_below stack/register clearing in examples/schnorr/schnorr.h under SPC-net-node-p521-schnorr, disjoint from time.c weak-symbol NULL dispatch and room allocation."
  - type: "cites"
    target: "FND-205325"
    note: "Audits missing 255-byte context batch verification coverage in examples/schnorr, disjoint from time.c NULL weak-symbol dereference on u->name and unchecked malloc()."
  - type: "cites"
    target: "FND-332542"
    note: "Audits unchecked malloc() in mxcsr.c, disjoint from examples/schnorr/time.c weak-symbol NULL dispatch and room allocation."
follow_ups:
  - title: "Does p521 Schnorr nonce derivation wipe intermediate SHA-512/SHAKE256 sponge state on early abort?"
    question: "In PIN-EXT-ext-libsecp521r1 Schnorr signing and nonce generation, is the internal hash/sponge struct unconditionally zeroed on every error return path where secret key or aux_rand bytes were absorbed?"
    why: "Any unzeroed sponge state after an invalid argument or custom nonce failure leaves secret-derived key material on the caller stack."
    targets: ["COD-ext-libsecp521r1-schnorr-nonces-protections"]
    severity_guess: "low"
    suggested_kind: "lead-research"
  - title: "How does p521 Schnorr signing handle a retry counter overflow if nonce scalar k reduces to 0 mod n?"
    question: "In PIN-EXT-ext-libsecp521r1 Schnorr nonce generation, when the derived 521-bit nonce scalar k is 0 or >= n, does the implementation fail closed and zero output buffers without leaking partial R bytes?"
    why: "Consensus-compatible P-521 Schnorr signers must never emit a signature with R at infinity or an unmasked zero nonce."
    targets: ["COD-ext-libsecp521r1-schnorr-nonces-protections"]
    severity_guess: "low"
    suggested_kind: "lead-research"
---

## What the text says

In note 000002 of `anthropics/crypto-notes`, `examples/schnorr/time.c` compiles one `unit-*.o` object per linked SHAKE256 target in `HASHES` and declares `avx2`, `lines`, and `pairs` as weak symbols so optional vector hash units resolve to `NULL` when not linked.

## The issue

While `enter()` line 128 checks `if (units[i])` before registering weak hash units, `main()` line 140 assigns `u` directly to `&pairs`, `&lines`, or `&avx2` without falling back to `&plain` when that weak symbol is `NULL`. Under `BITS=...` overrides (`race.h` line 64), `HASHES=plain` builds, or non-Linux x86-64 systems without `/proc/cpuinfo` (`Makefile` lines 8–10), `u` becomes `NULL` and crashes at `u->name` (line 105), while Mach-O linkers reject undefined weak data symbols lacking `weak_import`. Line 137 also omits a `NULL` check on `malloc`.

## Does it matter

Standard Linux builds without `BITS` overrides link matching `unit-*.o` objects and run normally. However, `BITS` feature overrides, `HASHES=plain` builds, and BSD/macOS x86-64 builds either fail linking or crash with `SIGSEGV` in `time test` and `time time`.

## What would fix it

Add `if (!u) u = &plain;` after line 140 (or check `(cpu & FASTP_IFMA) && &lines` for each weak symbol), check `if (!room) return 2;` after `malloc` at line 137 (matching `test.c` line 139), and guard Mach-O weak imports.

## Words I introduce

None.

## Detail

### 1. Missing `NULL` Fallback on Weak Hash-Unit Dispatch (`time.c:25–26, 105, 128, 140`, `Makefile:8–10`, `race.h:64`)

`time.c` line 25 marks the optional AVX2 and AVX-512 hash units weak:
```c
extern const unit plain, avx2 __attribute__((weak)), lines __attribute__((weak)), pairs __attribute__((weak));
static const unit *const units[] = {&plain, &avx2, &lines, &pairs}, *u;
```
`enter()` line 128 explicitly checks `if (units[i])` before reading `units[i]`, confirming that `&avx2`, `&lines`, and `&pairs` can be `NULL` at runtime. However, `main()` lines 139–143 do not check whether the selected weak symbol is non-NULL:
```c
    unsigned cpu = list[i].cpu;
    u = cpu & FASTP_NARROW ? &pairs : cpu & FASTP_IFMA ? &lines : cpu & FASTP_MULX ? &avx2 : &plain;
    if (schnorr_init(&s, &w, cpu)) return 1;
    inputs();
    enter(i == 0);
```
Inside `enter()` line 105, `const char *how = u->name;` immediately dereferences `u` (`SIGSEGV`) whenever `u == NULL`:
1. **`BITS` environment variable (`race.h` line 64)**: `unsigned all = fastp_cpu() | (getenv("BITS") ? (unsigned)atoi(getenv("BITS")) : 0);` allows adding `FASTP_IFMA` (`1`), `FASTP_MULX` (`2`), or `FASTP_NARROW` (`16384`) on hosts where `unit-lines.o`, `unit-pairs.o`, or `unit-avx2.o` was not linked.
2. **Non-Linux x86-64 hosts & `HASHES=plain` builds (`Makefile` lines 8–10)**: `has = $(shell grep -s -m 1 -o -w $(1) /proc/cpuinfo)` evaluates empty on FreeBSD/OpenBSD/containers without `/proc/cpuinfo` (linking only `unit-plain.o`), while `fastp_cpu()` queries `CPUID` directly and sets `FASTP_MULX` / `FASTP_IFMA`. (On macOS/Mach-O, static linking fails even earlier because undefined `extern` data symbols with `__attribute__((weak))` but without `weak_import` are rejected by `ld`.)

### 2. Unchecked `malloc()` Return Value (`time.c:137`)

Unlike `examples/schnorr/test.c` line 139 (`if (!f || !g || !(room = malloc(...))) return 2;`), `time.c` line 137 writes `room = malloc(sizeof *room + MANY * SCHNORR_BYTES);` with no `NULL` check before `many_claims` (`&room->room`, line 93) and `u->batch` (`(uint8_t *)(room + 1)`, `schnorr.h` line 179) dereference `room`.
