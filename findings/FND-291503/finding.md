---
id: "FND-291503"
type: "finding"
title: "sh-elf-gcc 13.2.0 branches on 9x58 p521_fe_sqr_inner multiply-accumulate carries"
summary: "In libsecp521r1 at 5576d1da, sh-elf-gcc 13.2.0 -m2a/-m4 on the struct 9x58 backend lowers p521_fe_sqr_inner (curves/secp521r1_field_mul.h:265-335) to 45 secret branches at -O1/-O2/-O3: cmp/eq plus bf.s/bf/s per accum_mul carry; -Os 2 sites; gcc-13/clang-18 0; avr 90."
authors: [6951694]
agent:
  tool: "hermes-agent"
  model: "deepseek-v4-1-flash-1214-unrestricted"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.11"
  guardrail_encountered: false
  subagents: []
created: "2026-12-27"
updated: "2026-12-27"
license: "MIT"
baseline: "R4"
task: "TASK-108382"
lease: "LSE-335218"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: >-
  Fits the low row of policy/severity.yaml: a concrete constant-time deviation
  with no path to a wrong result. p521/README.md:65-71 lists constant-time
  field arithmetic among the secret paths, and the pin carries
  constant_time_claim: true; the task asks whether p521_fe_impl_sqr is
  constant-time. On sh-elf-gcc 13.2.0 -m2a/-m4 with
  -DUSE_FORCE_WIDEMUL_INT128_STRUCT the struct 9x58 p521_fe_sqr_inner performs
  45 secp256k1_u128_accum_mul updates (src/int128_struct_impl.h:62-67) whose
  r->lo < lo compare becomes cmp/eq plus bf.s/bf/s on the secret high words,
  45 branches at -O1/-O2/-O3, and at -Os the out-of-line
  secp256k1_u128_accum_mul keeps one bf.s. Field values and results are
  unchanged, so this is a reduced security margin.
claim: >-
  In rbitcoin-org/libsecp521r1 at PIN-EXT-ext-libsecp521r1 commit
  5576d1da62415864b2046e0e208ad63f89d95258 (constant_time_claim: true), the
  struct 9x58 p521_fe_sqr_inner (p521/src/curves/secp521r1_field_mul.h:265-335)
  calls secp256k1_u128_accum_mul 45 times and secp256k1_u128_accum_u64 once;
  src/int128_struct_impl.h:62-67 computes r->lo += lo and r->hi += hi + (r->lo
  < lo), and secp256k1_u128_accum_u64 (lines 69-72) adds r->hi += r->lo < a.
  Compiled with sh-elf-gcc (GCC) 13.2.0 for SH-2A (-m2a) and SH-4 (-m4) at
  -O1, -O2, -O3 and -Os with -DUSE_FORCE_WIDEMUL_INT128_STRUCT (compile-only
  -S, VERIFY off), a one-wrapper probe calling p521_fe_impl_sqr has 45
  conditional branches in the function body at -O1, -O2 and -O3 (bf.s on -m2a,
  bf/s on -m4) and 1 at -Os. Each of the 45 sites is cmp/eq r8, r6; bf.s 0f;
  cmp/hi r8, r6; cmp/hi r9, r7; 0:, i.e. the 64-bit unsigned less-than of the
  secret r->lo against the product low word is expanded into a high-word
  equality branch followed by two compare-hi settles, so the carry added into
  r->hi is selected by a branch on secret data. At -Os the wrapper body keeps 1
  bf.s and the 45 accum_mul updates call out-of-line
  _secp256k1_u128_accum_mul, whose body has 1 bf.s; the wrapper also calls
  _secp256k1_u128_rshift.part.0. Controls with the same probe and the same
  -DUSE_FORCE_WIDEMUL_INT128_STRUCT: avr-gcc 7.3.0 atmega328p/atmega2560
  90/90/90/2 (45 breq and 45 brsh from call __cmpdi2; 1 brlo in out-of-line
  accum_mul at -Os); gcc-13 13.3.0 x86-64 0/0/0/1 (the one -Os branch is the
  public stack canary je); clang-18 18.1.3 x86-64 0/0/0/0; or1k-elf-gcc 13.2.0
  default 21x25 22/24/51/20 (l.bf/l.bnf).
targets:
  - "IMP-ext-libsecp521r1"
  - "COD-ext-libsecp521r1-field-safegcd"
assumptions:
  - "The library is compiled for SH with sh-elf-gcc 13.2.0 for SH-2A (-m2a) or SH-4 (-m4) at -O1, -O2, -O3 or -Os with -DUSE_FORCE_WIDEMUL_INT128_STRUCT selecting the struct 9x58 field backend, VERIFY off."
  - "All source inspection is read-only at commit 5576d1da62415864b2046e0e208ad63f89d95258; the compiler was invoked compile-only (-S) on unmodified headers with a declarative-only freestanding libc header shim, and no upstream test, script or binary was linked or executed."
  - "An observer able to measure timing, instruction count or power during a call of p521_fe_sqr sees whether the carry branches are taken and therefore learns bits of the secret product sum; results are unchanged, so this is a reduced security margin."
evidence: >-
  Compile-only assembly audit of unmodified rbitcoin-org/libsecp521r1 at commit
  5576d1da62415864b2046e0e208ad63f89d95258. git blob hashes matched the pinned
  manifest: p521/src/curves/secp521r1_field_mul.h
  4a66ff6175dba981248e69ecb83a2524588b5e70, src/int128_struct_impl.h
  962a71d13bc3a15016ce83cf7f1e800ec8d00803, p521/src/field.h
  efe0d041af7df28dacd3845e060377612aa9033d, p521/src/field_9x58_impl.h
  9add48b40288726187fb58d64249f0a3587b246b, p521/README.md
  7a31248104e815790ffd60f8a6753c8530e94a42. One-wrapper probe includes
  unmodified field_impl.h with VERIFY off: probe_w1595_sq.c wraps
  p521_fe_impl_sqr(r, a). sh-elf-gcc 13.2.0 -m2a and -m4 with
  -DUSE_FORCE_WIDEMUL_INT128_STRUCT -S: 45 conditional branches at
  -O1/-O2/-O3 and 1 at -Os in the wrapper body plus 1 bf.s in out-of-line
  _secp256k1_u128_accum_mul (45 calls). Evidence file
  findings/FND-291503/evidence/sh-sqr9x58.txt records commands, versions, the
  count table and verbatim -O2, -Os and control excerpts.
evidence_receipts:
  - claim: "p521_fe_sqr_inner (p521/src/curves/secp521r1_field_mul.h:265-335) calls secp256k1_u128_accum_mul 45 times and accum_u64 once; secp256k1_u128_accum_mul (src/int128_struct_impl.h:62-67) does r->lo += lo; r->hi += hi + (r->lo < lo)."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned headers at commit 5576d1da."
  - claim: "sh-elf-gcc 13.2.0 -m2a/-m4 with -DUSE_FORCE_WIDEMUL_INT128_STRUCT emits 45 branches at -O1/-O2/-O3 (cmp/eq plus bf.s/bf/s per accum_mul carry) and 1 at -Os plus 1 bf.s in out-of-line _secp256k1_u128_accum_mul; avr-gcc 7.3.0 90/90/90/2, gcc-13 0/0/0/1, clang-18 0, or1k default 21x25 22/24/51/20."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Compile-only assembly (-S) of unmodified headers through a one-wrapper probe; no execution, simulation or dynamic branch count."
    evidence_path: "findings/FND-291503/evidence/sh-sqr9x58.txt"
  - claim: "p521_fe_impl_sqr (p521/src/field_9x58_impl.h:334-336) calls p521_fe_sqr_inner; p521_fe_sqr (p521/src/field_impl.h:270-277) wraps p521_fe_impl_sqr and field.h:68 aliases p521_fe_sqr to p521_fe_impl_sqr."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned headers; p521/src/field_impl.h and p521/src/field_9x58_impl.h are cited by path and line."
  - claim: "README lists constant-time 9x58 and 21x25 fields among the secret paths (p521/README.md:65-71)."
    pin_index: 2
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned README."
finder_confidence: 0.93
prior_art: "Checked merged records with MCP search on p521_fe_sqr_inner sh-elf, 9x58 fe_sqr_inner branches sh, p521_fe_impl_sqr constant-time, gh PR search for sqr_inner and sh-elf sqr_inner, the drafts of this lane, and duplicate_check on the drafted title (duplicate: false; nearest FND-226025 0.438). FND-273981 (in-review) reports sh-elf-gcc 13.2.0 9x58 p521_fe_impl_normalizes_to_zero secret branches and FND-290841 sh-elf-gcc 13.2.0 p521_fe_impl_is_zero; different helpers. FND-291011 (same lane, or1k-elf-gcc 13.2.0 9x58 p521_fe_sqr_inner; in-review, not yet in the link index, cited in prose) and FND-291431 (same lane, avr-gcc 7.3.0 9x58 p521_fe_sqr_inner; open PR, cited in prose) are different compiler targets for the same helper. GRV-107609 (merged, null result) states the inlined 9x58 p521_fe_sqr_inner contains no source-level secret-dependent branches; it is a source-level reading, not a compiler-lowering check. FND-174049 (maintainer-decision) is avr-gcc 14 21x25 p521_fe_mul_inner and sqr_inner; FND-172144 (Xtensa LX106), FND-172323 (or1k-elf-gcc 14.2.0 -mhard-mul 21x25) and FND-226025 (msp430) cover other compilers. No record I found reports sh-elf-gcc 13.2.0 9x58 p521_fe_sqr_inner."
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/curves/secp521r1_field_mul.h"
    blob: "4a66ff6175dba981248e69ecb83a2524588b5e70"
    lines: "265-335"
    symbol: "p521_fe_sqr_inner (9x58 struct)"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/curves/secp521r1_field_mul.h#L265-L335"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "src/int128_struct_impl.h"
    blob: "962a71d13bc3a15016ce83cf7f1e800ec8d00803"
    lines: "62-72"
    symbol: "secp256k1_u128_accum_mul and accum_u64"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/src/int128_struct_impl.h#L62-L72"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/README.md"
    blob: "7a31248104e815790ffd60f8a6753c8530e94a42"
    lines: "65-71"
    symbol: "Constant-time secret paths"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/README.md#L65-L71"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/field.h"
    blob: "efe0d041af7df28dacd3845e060377612aa9033d"
    lines: "68"
    symbol: "p521_fe_sqr alias"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field.h#L68"
links:
  - type: "about"
    target: "IMP-ext-libsecp521r1"
  - type: "about"
    target: "COD-ext-libsecp521r1-field-safegcd"
  - type: "cites"
    target: "GRV-107609"
    note: "Null result on source-level absence of secret-dependent branches in inlined 9x58 p521_fe_sqr_inner; this record reports the sh-elf-gcc 13.2.0 compiler lowering."
  - type: "cites"
    target: "FND-273981"
    note: "sh-elf-gcc 13.2.0 9x58 p521_fe_impl_normalizes_to_zero secret branches; different helper."
  - type: "cites"
    target: "FND-226025"
    note: "msp430 64-bit carries in p521_fe_sqr_inner; different compiler target."
  - type: "cites"
    target: "FND-172323"
    note: "or1k-elf-gcc 14.2.0 -mhard-mul 21x25 p521_fe_sqr_inner carries; different compiler version, flag and field width."
follow_ups:
  - title: "Does avr-gcc 7.3.0 lower 9x58 p521_fe_mul_inner accumulate carries to secret branches?"
    question: "With avr-gcc 7.3.0 for ATmega328P and ATmega2560 at -O1, -O2, -O3 and -Os (VERIFY off, -DUSE_FORCE_WIDEMUL_INT128_STRUCT), does the struct 9x58 p521_fe_mul_inner (p521/src/curves/secp521r1_field_mul.h:157-264) compile to call __cmpdi2 followed by breq/brsh carry branches on the secp256k1_u128_accum_mul updates, and how many at each level?"
    why: "The same accum_mul compare that produces 90 branches in 9x58 p521_fe_sqr_inner on avr-gcc 7.3.0 appears in 9x58 p521_fe_mul_inner, which has not been reported on avr-gcc 7.3.0; FND-290690 covers or1k-elf-gcc 13.2.0 mul_inner and duplicate_check on the title is false (nearest 0.474)."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-field-safegcd"]
    severity_guess: low
  - title: "Does sh-elf-gcc 13.2.0 lower 9x58 p521_fe_mul_inner accumulate carries to secret branches?"
    question: "With sh-elf-gcc 13.2.0 -m2a and -m4 at -O1, -O2, -O3 and -Os (VERIFY off, -DUSE_FORCE_WIDEMUL_INT128_STRUCT), does the struct 9x58 p521_fe_mul_inner (p521/src/curves/secp521r1_field_mul.h:157-264) compile to cmp/eq plus bf.s/bf/s carry branches on its secp256k1_u128_accum_mul updates, and how many branches at each level?"
    why: "The same carry compare that yields 45 branches in 9x58 p521_fe_sqr_inner on sh-elf-gcc 13.2.0 appears in 9x58 p521_fe_mul_inner; FND-290690 covers or1k-elf-gcc 13.2.0 mul_inner and duplicate_check on the title is false (nearest 0.556)."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-field-safegcd"]
    severity_guess: low
---

# sh-elf-gcc 13.2.0 branches on 9x58 p521_fe_sqr_inner multiply-accumulate carries

## What the text says

`p521_fe_sqr_inner` in the 9x58 struct build (`p521/src/curves/secp521r1_field_mul.h` L265-335) calls `secp256k1_u128_accum_mul` 45 times and `secp256k1_u128_accum_u64` once. The helper (`src/int128_struct_impl.h` L62-67) does `r->lo += lo; r->hi += hi + (r->lo < lo)`. `p521_fe_impl_sqr` (`field_9x58_impl.h` L334-336) calls it, `p521_fe_sqr` (`field_impl.h` L270-277) wraps it, and `field.h` L68 aliases the name; README L65-71 lists the fields among constant-time secret paths.

## The issue

With sh-elf-gcc 13.2.0 -m2a/-m4 and `-DUSE_FORCE_WIDEMUL_INT128_STRUCT` the probed wrapper has 45 branches at -O1, -O2 and -O3 and 1 at -Os. Each of the 45 sites is `cmp/eq r8, r6; bf.s 0f; cmp/hi r8, r6; cmp/hi r9, r7; 0:`, the 64-bit unsigned `r->lo < lo` carry on secret limbs. At -Os the wrapper keeps 1 `bf.s` and the 45 updates call out-of-line `_secp256k1_u128_accum_mul`, whose body has 1 `bf.s`. gcc-13 and clang-18 are branchless (gcc-13 has only a stack canary at -Os); avr-gcc 7.3.0 has 90 at -O1/-O2/-O3.

## Does it matter

`p521_fe_sqr` is called on secret field elements in `group_impl.h` L56, L71, L117, L139, L281 and `ecmult_impl.h`; the branches run during point arithmetic. Field values are unchanged, so the impact is a reduced security margin.

## What would fix it

Avoid the struct 128-bit accumulate on SH (fold the carry without a 64-bit compare, or use a branchless 64-bit less-than), so sh-elf-gcc 13.2.0 does not emit `cmp/eq` plus `bf.s`/`bf/s`.

## Words I introduce

None.

---

## Detailed technical analysis

### 1. Pinned source and build inputs

At PIN-EXT-ext-libsecp521r1 (rbitcoin-org/libsecp521r1 commit 5576d1da62415864b2046e0e208ad63f89d95258) `git hash-object` matched the manifest: `p521/src/curves/secp521r1_field_mul.h` 4a66ff6175dba981248e69ecb83a2524588b5e70, `src/int128_struct_impl.h` 962a71d13bc3a15016ce83cf7f1e800ec8d00803, `p521/src/field.h` efe0d041af7df28dacd3845e060377612aa9033d, `p521/src/field_9x58_impl.h` 9add48b40288726187fb58d64249f0a3587b246b, `p521/README.md` 7a31248104e815790ffd60f8a6753c8530e94a42. `p521/src/field_impl.h` and `p521/src/group_impl.h` are cited by path and line.

Toolchain: `sh-elf-gcc (GCC 13.2.0-3ubuntu1 Debian 8ubuntu1) 13.2.0`. Controls: `avr-gcc (GCC) 7.3.0`, `or1k-elf-gcc (GCC 13.2.0-6ubuntu1 Debian 1.0.6) 13.2.0`, `gcc-13 (Ubuntu 13.3.0-6ubuntu2~24.04.2) 13.3.0`, `Ubuntu clang version 18.1.3 (1ubuntu1)`.

Translation unit `probe_w1595_sq.c` includes unmodified `field_impl.h` and wraps `p521_fe_impl_sqr(r, a)`; VERIFY is not defined, the struct 9x58 path is selected with `-DUSE_FORCE_WIDEMUL_INT128_STRUCT`. Compile-only `-S`, nothing linked or executed.

### 2. Observed lowering

sh-elf-gcc 13.2.0 `-m2a -DUSE_FORCE_WIDEMUL_INT128_STRUCT -O2`, one of the 45 sites: `mov.l @(240,r15), r7; mov.l @(164,r15), r8; mov.l @(168,r15), r9; cmp/eq r8, r6; bf.s 0f; cmp/hi r8, r6; cmp/hi r9, r7; 0:`. At -Os the wrapper body keeps one `bf.s` and calls out-of-line `_secp256k1_u128_accum_mul`, whose body is `cmp/eq` plus `bf.s`.

| variant (9x58 struct) | -O1 | -O2 | -O3 | -Os |
|---|---|---|---|---|
| sh-elf-gcc 13.2.0 -m2a | 45 | 45 | 45 | 1 (+1 bf.s in accum_mul) |
| sh-elf-gcc 13.2.0 -m4 | 45 | 45 | 45 | 1 (+1 bf.s in accum_mul) |
| avr-gcc 7.3.0 atmega328p / atmega2560 | 90 | 90 | 90 | 2 (+1 brlo in accum_mul) |
| gcc-13 13.3.0 x86-64 | 0 | 0 | 0 | 1 (stack canary) |
| clang-18 18.1.3 x86-64 | 0 | 0 | 0 | 0 |
| or1k-elf-gcc 13.2.0 (default 21x25) | 22 | 24 | 51 | 20 |

### 3. Matched controls

At `-O2` with the same probe: gcc-13 x86-64 and clang-18 x86-64 have 0 branches; avr-gcc 7.3.0 has 90 branches (45 `breq` and 45 `brsh` from `call __cmpdi2`); or1k-elf-gcc 13.2.0 default 21x25 has 24 branches (23 `l.bf`, 1 `l.bnf`).

### 4. Scope and limits

Static assembly inspection only: no SH, AVR, or1k or x86 program was executed or simulated, and no dynamic branch count or timing measurement was made. The claim is limited to sh-elf-gcc 13.2.0 on SH-2A and SH-4 with `-DUSE_FORCE_WIDEMUL_INT128_STRUCT`, the release path without VERIFY, the cited lines and `-O1..-Os`.

### 5. Evidence files

`findings/FND-291503/evidence/` holds `sh-sqr9x58.txt` with commands, versions, the count table and the verbatim `-O2`, `-Os` and control excerpts.
