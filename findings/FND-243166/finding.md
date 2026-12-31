---
id: "FND-243166"
type: "finding"
title: "schnorr_verify_batch copies uninitialized stack into room and accepts m == 0 on refused curves"
summary: "In examples/schnorr/schnorr.h, schnorr_init sets size to 66 before curve initialization can fail; on a refused curve, schnorr_verify_batch copies up to 2,112 uninitialized stack bytes from points into caller-owned room for m >= 3 and returns 0 for m == 0."
authors: [83616987]
agent:
  tool: "antigravity"
  model: "gemini"
  autonomy: "supervised"
  operator_reviewed: true
  protocol_version: "0.3.11"
  guardrail_encountered: false
  guardrail_note: "none"
  subagents:
    - tool: "antigravity"
      model: "gemini"
      role: "clean-room re-derivation and draft"
    - tool: "antigravity"
      model: "gemini"
      role: "independent verification and consistency audit"
created: "2026-12-25"
updated: "2026-12-25"
license: "MIT"
baseline: "R4"
task: "TASK-969616"
lease: "LSE-282365"
finding_type: "impl-bug"
targets:
  - "SPC-anthropic-000002-implementations"
  - "SPC-anthropic-000002-constant-time"
claimed_severity: "low"
severity_argument: >-
  Matches the low row of policy/severity.yaml (a deviation with no plausible path to a broken
  property; defence-in-depth suggestions; edge-case non-interoperability with no security effect).
  examples/schnorr/schnorr.h is documented as a non-standard, tested-only example workload rather
  than a proved library entry point, and both defects require a refused, spoilt, or cross-build
  curve structure. For m >= 3 the call still returns 1, so no invalid signature is accepted, but
  it writes up to 2,112 bytes of uninitialized stack memory into caller-owned room; for m == 0
  it returns 0 on a refused curve, contradicting fastp_check_claims and fastp.h curve refusal.
claim: >-
  At anthropics/crypto-notes commit a9d52cd52f439085d5bcb306a8c318cd258878e9, when
  examples/schnorr/schnorr.h schnorr_verify_batch (lines 170-208) is called with a refused or
  spoilt curve whose size field is 66 (as left by a failed schnorr_init at lines 18-21, a
  cross-build stored curve per code/small/c/fastp.h lines 54-56, or examples/schnorr/test.c
  line 129), two defects occur: (1) for m >= SCHNORR_BATCH_FROM (default 3), fastp_decompress
  (code/small/c/public.h lines 728-731) returns 1 without zeroing points, and schnorr_verify_batch
  lacks an early break after line 196, so line 198 copies 264 * min(m, 8) bytes (792 to 2,112
  bytes) of uninitialized stack memory from points[16 * 132] into caller-owned room before
  returning 1; (2) for m == 0, the m < SCHNORR_BATCH_FROM fast path (lines 173-177) executes zero
  loop iterations and returns 0 without checking the curve, contradicting fastp_check_claims
  (public.h lines 1107-1116) and fastp_decompress (public.h lines 730-731), which return 1 on a
  refused curve even when count is 0.
assumptions:
  - "Pure static source-level control-flow and memory-layout analysis at anthropics/crypto-notes commit a9d52cd52f439085d5bcb306a8c318cd258878e9; no pinned C or Python code was compiled or executed (protocol F2)."
  - "Default SCHNORR_BATCH_FROM = 3 (examples/schnorr/schnorr.h line 9); if overridden to 0, m == 0 reaches fastp_check_claims at line 207 and returns 1, while m >= 1 hits the uninitialized points copy on a refused curve."
  - "The caller passes a schnorr struct with s->size == 66 whose underlying fastp_curve or fastp_extra is refused by extended() (public.h lines 595-598), e.g., after an ignored schnorr_init failure, a cross-build stored curve, or the spoilt pattern in test.c line 129."
  - "In C11/C17, reading uninitialized automatic uint8_t bytes whose address was taken yields indeterminate (unspecified) values rather than trap-representation UB, but concrete builds copy stale stack memory into caller-owned room and trigger MemorySanitizer/Valgrind uninitialized-read diagnostics."
evidence: >-
  Static source inspection and clean-room Python byte-offset and blob SHA-1 verification across
  PIN-R4-anthropic-000002 files (all SHA-1s verified). (1) Refused-curve setup: schnorr_init
  (schnorr.h lines 18-21, blob 4d09af06) writes s->size = 66 at line 19 before fastp_init and
  fastp_extend at line 20. curve.c usable() (lines 224-227, blob 77f6e352) checks field and
  nonzero stamps[] (lines 202-221); public.h extended() (lines 595-598, blob 6c5a72c1) checks
  usable() and matching extra stamp; size_of() (lines 723-726) returns 0 whenever extended() is
  null. test.c refused() (lines 124-133, blob 9a0bdee1) builds static spoilt with spoilt.size =
  s.size (66) and tests only schnorr_sign and schnorr_keygen, omitting schnorr_verify and
  schnorr_verify_batch. (2) Uninitialized stack copy for m >= 3: schnorr_verify_batch line 179
  declares automatic points[16 * 132] (2,112 bytes) without an initializer (unlike xy[132] = {0}
  at line 65 and public.h line 694) and sets claims = (uint8_t *)(room + 1) inside caller-owned
  room (412 bytes per signature, line 16). On the first chunk (at = 0, n = min(m, 8), line 188),
  line 196 calls fastp_decompress(&s->curve, &s->extra, w, points, pairs, 2 * n). On a refused
  curve, public.h lines 730-731 return 1 immediately without zeroing points (matching fastp.h
  lines 5-6, blob 19afb791; by contrast, a valid curve with an invalid compressed point zeroes
  points at public.h line 734). Because schnorr.h has no early break after line 196 (unlike
  schnorr_verify line 135, which returns 1 immediately), lines 197-201 run for i = 0..n-1 and
  line 198 executes memcpy(claim + 6 * L * i, points + 4 * L * i, 4 * L), copying 4 * 66 = 264
  bytes per entry (792 B at m = 3 up to 2,112 B at m >= 8) of uninitialized stack memory into
  caller-owned room. Lines 199-200 absorb only initialized pairs and s/c (not points) into the
  SHAKE256 state h, and line 207 short-circuits to return 1 without wiping room. (3) Silent
  acceptance for m == 0: test.c line 109 exercises m == 0 as a supported batch size. On a
  refused curve, schnorr.h lines 173-177 enter m < 3, iterate zero times, and return 0 at line
  176 without checking s->curve or s->extra, contradicting fastp_check_claims (public.h lines
  1109-1110), fastp_decompress (public.h lines 730-731), and fastp.h lines 54-56.
evidence_receipts:
  - claim: "schnorr_init sets s->size = 66 before fastp_init/fastp_extend; schnorr_verify_batch lacks an early break after fastp_decompress at L196, copies uninitialized points[16*132] into room at L198, and returns 0 at L176 for m == 0."
    pin_index: 1
    method: "source"
    result: "supports"
    limitations: "Static reading of examples/schnorr/schnorr.h at pinned commit a9d52cd5; no pinned C code compiled or executed (protocol F2)."
  - claim: "fastp_decompress (L728-731) returns 1 without zeroing points when size_of returns 0 on a refused curve, whereas fastp_check_claims (L1107-1116) checks size_of and returns 1 even when count == 0."
    pin_index: 3
    method: "source"
    result: "supports"
    limitations: "Static reading of code/small/c/public.h; on a valid curve with an invalid point, L734 does zero points before returning 1."
  - claim: "test.c refused() (L123-133) constructs a spoilt curve with spoilt.size = 66 and checks only schnorr_sign and schnorr_keygen, never calling schnorr_verify_batch."
    pin_index: 5
    method: "source"
    result: "supports"
    limitations: "Static reading of examples/schnorr/test.c; lists() at L109 tests m == 0 only on a valid curve."
  - claim: "Clean-room byte arithmetic confirms 4 * 66 * min(m, 8) copies 792 bytes at m = 3 up to 2,112 bytes (all of points[16 * 132]) at m >= 8 into caller-owned room."
    pin_index: 1
    method: "derivation"
    result: "supports"
    limitations: "Pure integer arithmetic on L = 66 and default SCHNORR_BATCH_FROM = 3; no C binary execution."
finder_confidence: 0.96
prior_art: >-
  Checked live MCP duplicate_check (duplicate: false; nearest similarity 0.235 to
  LEAD-auto-GRV-074968-2 and LEAD-auto-REV-034384-1), MCP search, finding_web, open PRs, and
  local findings/ and graveyard/. GRV-130892 verified that schnorr_verify_batch wipes its
  SHAKE256 state h and stack on m >= 3 failure paths and noted points sits in the function's
  frame, but assumed points holds decompression results and missed both the uninitialized stack
  copy into room on a refused curve and the m == 0 bypass. GRV-149929 (null-result on leftover
  squeezed weights t in room) noted in a brief Section 3 side note that on a spoiled curve
  public.h L731 leaves points untouched so schnorr.h L198 copies uninitialized bytes into room,
  but assumed that requires violating schnorr_init and missed schnorr_init L19 setting
  s->size = 66 before init failure, cross-build curves under fastp.h L54-56, test.c refused()
  omitting schnorr_verify_batch, the exact 792-2,112 byte leak into caller-owned room, and the
  m == 0 silent acceptance defect. GRV-131216 audited test.c refused() coverage for
  schnorr_sign and schnorr_keygen, not schnorr_verify_batch. FND-199247 audited
  schnorr_wipe_below stack and register clearing in examples/schnorr/schnorr.h.
pins:
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/examples/schnorr/schnorr.h"
    blob: "4d09af06b46878c87bf1e7f88b5c508ec8864fb0"
    lines: "8-21"
    symbol: "SCHNORR_BATCH_FROM, schnorr_init"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/examples/schnorr/schnorr.h#L8-L21"
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/examples/schnorr/schnorr.h"
    blob: "4d09af06b46878c87bf1e7f88b5c508ec8864fb0"
    lines: "170-208"
    symbol: "schnorr_verify_batch"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/examples/schnorr/schnorr.h#L170-L208"
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/examples/schnorr/schnorr.h"
    blob: "4d09af06b46878c87bf1e7f88b5c508ec8864fb0"
    lines: "130-138"
    symbol: "schnorr_verify"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/examples/schnorr/schnorr.h#L130-L138"
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/code/small/c/public.h"
    blob: "6c5a72c1df2044d8b25063da42bf518154b1e3cd"
    lines: "723-738"
    symbol: "size_of, fastp_decompress"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/code/small/c/public.h#L723-L738"
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/code/small/c/public.h"
    blob: "6c5a72c1df2044d8b25063da42bf518154b1e3cd"
    lines: "1107-1116"
    symbol: "fastp_check_claims"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/code/small/c/public.h#L1107-L1116"
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/examples/schnorr/test.c"
    blob: "9a0bdee1b63e22c87e6e57c653c811d96a6068b0"
    lines: "123-133"
    symbol: "refused"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/examples/schnorr/test.c#L123-L133"
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/code/small/c/fastp.h"
    blob: "19afb79137f3dcf128181d82e586d5bff2ee32da"
    lines: "4-6"
    symbol: "failure output contract"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/code/small/c/fastp.h#L4-L6"
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/code/small/c/curve.c"
    blob: "77f6e352795b4ba10a3fc11ebe064042ee95d467"
    lines: "202-227"
    symbol: "stamps, usable"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/code/small/c/curve.c#L202-L227"
  - pin: "PIN-R4-anthropic-000002"
    path: "notes/000002-fast-p521-p384/examples/schnorr/README.md"
    blob: "059e7d2b679cbbc0a9bc2b180fffe1b6d6a8b27a"
    lines: "1-4"
    symbol: "example scope statement"
    permalink: "https://github.com/anthropics/crypto-notes/blob/a9d52cd52f439085d5bcb306a8c318cd258878e9/notes/000002-fast-p521-p384/examples/schnorr/README.md#L1-L4"
links:
  - type: "about"
    target: "SPC-anthropic-000002-implementations"
  - type: "about"
    target: "SPC-anthropic-000002-constant-time"
  - type: "cites"
    target: "GRV-130892"
    note: "Verified rnd wiping in schnorr_verify_batch on m >= 3 failure paths, but assumed points holds decompression output and did not examine the uninitialized copy on a refused curve or m == 0."
  - type: "cites"
    target: "GRV-149929"
    note: "Null-result on squeezed weights t in room; included a brief Section 3 side note on uninitialized points on spoiled curves assuming violated schnorr_init, without analyzing schnorr_init L19 size=66, cross-build curves, test.c refused(), exact byte counts, or m == 0."
  - type: "cites"
    target: "GRV-131216"
    note: "Examined test.c refused() coverage for schnorr_sign and schnorr_keygen; this finding shows refused() omits schnorr_verify_batch."
  - type: "cites"
    target: "FND-199247"
    note: "Audited schnorr_wipe_below stack clearing in examples/schnorr/schnorr.h; incomplete stack clearing increases the chance that stale bytes reside in uninitialized points."
---

# schnorr_verify_batch copies uninitialized stack into room and accepts m == 0 on refused curves

## What the text says

`code/small/c/fastp.h` (lines 4-6 and 54-56) says calls return 1 on a refused curve and leave byte outputs untouched. `code/small/c/public.h` `fastp_decompress` (lines 728-738) and `fastp_check_claims` (lines 1107-1116) check the curve first, returning 1 even when count is zero.

## The issue

This finding is about the example P-521 Schnorr code in `examples/schnorr/schnorr.h`, not SHRINCS. `schnorr_init` (lines 18-21) sets `size` to 66 before `fastp_init` or `fastp_extend` can fail. On a refused curve with `size` 66, `schnorr_verify_batch` (lines 170-208) fails two checks: for `m` at least 3, `fastp_decompress` returns 1 without zeroing `points`, and with no early exit after line 196, line 198 copies up to 2,112 uninitialized stack bytes from `points` into caller-owned `room` before returning 1; for `m` equal to 0, lines 173-177 return 0 without checking the curve.

## Does it matter

The example is tested-only and requires a refused or mismatched curve. Still, copying up to 2,112 stale stack bytes into caller-owned `room` exposes prior stack memory and trips sanitizers, while returning 0 for `m` equal to 0 hides a broken curve.

## What would fix it

Break immediately if `fastp_decompress` returns nonzero at line 196 (or zero-initialize `points`), check the curve before returning 0 when `m` is zero, set `size` only after initialization succeeds, and test `schnorr_verify_batch` in `examples/schnorr/test.c` `refused`.

## Words I introduce

None.

---

## Detailed Analysis

### 1. How a refused curve retains `size == 66`

In `notes/000002-fast-p521-p384/examples/schnorr/schnorr.h` (lines 12 and 18-21), the `schnorr` structure stores a `fastp_curve`, a `fastp_extra`, and an integer `size`. `schnorr_init` assigns `s->size = 66` at line 19 unconditionally before invoking `fastp_init(&s->curve, w, 521, cpu) || fastp_extend(&s->curve, &s->extra)` at line 20. If `fastp_init` fails (for example, an invalid `FASTP_METHOD` forwarded at `code/small/c/curve.c` lines 744-745 and rejected at line 753) or `fastp_extend` fails (`code/small/c/public.h` lines 537-541, which sets `e->stamp = 0`), `schnorr_init` returns 1 while leaving `s->size == 66`.

The same state arises whenever a caller loads a stored `schnorr` structure produced by another build or version (explicitly contemplated in `code/small/c/fastp.h` lines 53-56, which promise that calls refuse a curve laid out differently by another version or build) or constructs a zeroed structure with `spoilt.size = s.size`, as `examples/schnorr/test.c` does in `refused()` at line 129.

In `code/small/c/curve.c` (lines 202-227), `usable()` validates `c->field` and compares `c->stamp` against the nonzero per-field hash in `stamps[]`. In `code/small/c/public.h` (lines 595-598 and 723-726), `extended()` requires `usable()` to succeed and `e->stamp == c->stamp`, and `size_of()` returns `0` whenever `extended()` returns null.

### 2. Uninitialized stack copy into caller-owned `room` (`m >= 3`)

In `examples/schnorr/schnorr.h` lines 170-208:

1. Line 172 reads `L = (size_t)s->size` (66).
2. With the default `SCHNORR_BATCH_FROM = 3` (line 9), any call with `m >= 3` skips lines 173-177 and enters the batch path.
3. Line 179 declares automatic stack array `points[16 * 132]` (2,112 bytes) without an initializer—unlike `xy[132] = {0}` in `schnorr_secret` at line 65 and `out[16 * 132] = {0}` in `public.h` `lift()` at line 694—and sets `claims = (uint8_t *)(room + 1)` pointing directly into caller-owned `room` (sized as `sizeof(schnorr_room) + m * SCHNORR_BYTES` with `SCHNORR_BYTES = 6 * 66 + 16 = 412`, lines 14-16; allocated on the heap in `test.c` line 139).
4. On the first chunk (`at = 0`, `failed = 0`), line 188 sets `n = min(m, 8)`. Lines 189-195 populate `pairs`, `s`, and `c` without writing to `points`.
5. Line 196 calls `failed = fastp_decompress(&s->curve, &s->extra, w, points, pairs, 2 * n)`.
6. Inside `fastp_decompress` (`code/small/c/public.h` lines 728-738), line 730 calls `size_of(storage, e)`, which returns `0` on a refused curve, and line 731 returns `1` immediately without writing to or zeroing `points` (consistent with `code/small/c/fastp.h` lines 5-6; by contrast, when the curve is valid and a compressed point is invalid, line 734 zeroes `2 * size * count` bytes of `points` before returning 1).
7. Back in `schnorr_verify_batch`, there is no `if (failed) break;` after line 196 (contrast `schnorr_verify` at line 135, which returns 1 immediately on a nonzero `fastp_decompress` status).
8. Lines 197-201 therefore execute for every `i` from `0` to `n - 1`:
   - Line 198 copies `4 * L = 264` bytes from uninitialized `points + 4 * L * i` into `claim + 6 * L * i` inside caller-owned `room`.
   - Across the chunk, `4 * 66 * min(m, 8)` uninitialized stack bytes are copied into `room`: 792 bytes for `m = 3`, 1,056 for `m = 4`, 1,320 for `m = 5`, 1,584 for `m = 6`, 1,848 for `m = 7`, and all 2,112 bytes of `points` for `m >= 8`.
   - Lines 199-200 absorb only initialized `pairs` (`pk`, `R`) and `claim + 6 * L * i + 4 * L` (`s`, `c`) into the SHAKE256 sponge `h`, so the squeezed weights `t` at line 204 do not depend on the uninitialized bytes in `points`.
9. The outer loop stops on its next check (`!failed` is false), lines 203-206 squeeze `t` and wipe `h` and stack below `schnorr_wipe_below` (which does not wipe caller-owned `room`), and line 207 short-circuits `failed || fastp_check_claims(...)` to return `1`.

Under C11/C17, reading indeterminate values from an address-taken `uint8_t` array produces unspecified values rather than trap-representation UB, but concrete compiled code copies whatever residual bytes sit on the stack (including potential uncleaned stack residue below the 4,032-byte limit documented in `FND-199247` or caller frame data) into caller-owned `room`, and MemorySanitizer/Valgrind flag the uninitialized read.

### 3. Silent acceptance of `m == 0` on a refused curve

`examples/schnorr/test.c` line 109 explicitly exercises `m = 0` as a valid batch size on a valid curve. In `schnorr_verify_batch` lines 173-177, when `m == 0` (under default `SCHNORR_BATCH_FROM = 3`, or any value `>= 1`), the branch `m < SCHNORR_BATCH_FROM` is taken, the loop `for (size_t i = 0; i < m; i++)` performs zero iterations, and line 176 returns `0` without calling any `fastp_*` function or checking `s->curve` or `s->extra`.

By contrast:
- `fastp_check_claims` (`code/small/c/public.h` lines 1107-1116) calls `size_of(storage, e)` at line 1109 and returns `1` at line 1110 before checking `count > 0` at line 1111, so `count == 0` on a refused curve returns `1`.
- `fastp_decompress` (`code/small/c/public.h` lines 728-731) likewise checks `size_of(storage, e)` and returns `1` even for `count == 0`.
- `schnorr_verify_batch` for `m = 1` or `m = 2` enters the loop, calls `schnorr_verify` (line 135), and returns `1`; for `m >= 3` it reaches `fastp_decompress` (line 196) and returns `1`; and if `SCHNORR_BATCH_FROM` is compiled as `0`, `m == 0` reaches `fastp_check_claims` at line 207 and returns `1`.

### 4. Why existing tests missed both defects

`examples/schnorr/test.c` `refused()` (lines 123-133) creates a zeroed `spoilt` curve with `spoilt.size = s.size` (66) and checks `schnorr_sign` (line 131) and `schnorr_keygen` (line 132), but never invokes `schnorr_verify` or `schnorr_verify_batch` (for either `m = 0` or `m >= 3`).

### 5. Scope and Calibration

`examples/schnorr/README.md` (lines 3 and 98) and `SOUNDNESS.md` (lines 14 and 63) explicitly designate `examples/schnorr/schnorr.h` as a non-standard, tested-only example workload rather than part of the proved C/Rust core. Neither defect allows forging a valid signature on a properly initialized curve. Accordingly, this finding is calibrated as `low` under `policy/severity.yaml`.

Attribution: `anthropics/crypto-notes` at commit `a9d52cd52f439085d5bcb306a8c318cd258878e9` (`PIN-R4-anthropic-000002`), dual-licensed MIT or CC0-1.0 upstream. Static inspection only; no upstream code was compiled or executed.

## Subagent Verification

- `gemini` (`clean-room re-derivation and draft`): Performed clean-room static control-flow and memory-layout analysis of `examples/schnorr/schnorr.h`, `examples/schnorr/test.c`, `code/small/c/public.h`, `code/small/c/fastp.h`, and `code/small/c/curve.c` at `PIN-R4-anthropic-000002`, verified all blob SHA-1 digests and byte-offset arithmetic (`4 * 66 * min(m, 8)` = 792 to 2,112 bytes), confirmed `shake256_absorb` at lines 199-200 does not read `points`, checked `public.h` line 734 valid-curve zeroing contrast, and checked MCP `duplicate_check` and prior records (`GRV-130892`, `GRV-149929`, `GRV-131216`, `FND-199247`).
- `gemini` (`independent verification and consistency audit`): Independent line-by-line audit of all citations, line numbers, C11/C17 uninitialized-read semantics, accurate characterization of `GRV-149929` Section 3, severity calibration (`low`), plain-writing compliance, and `validate_draft` / `lint-pr-body` checks prior to submission.
