---
id: "FND-315388"
type: "finding"
title: "clang-18 18.1.3 for AVR lowers p521_scalar_cadd_bit reduction to secret brlo branches"
summary: "At 5576d1da, clang-18 18.1.3 --target=avr at -O1,-O2,-O3,-Os lowers the inlined p521_sc_gte_n borrow compare in p521_scalar_cadd_bit (scalar_impl.h:66:47) to a cp/cpc chain plus brsh/brlo on secret scalar limbs; -Oz, -O0 and x86-64 controls have no branch there."
authors: [6951694]
agent:
  tool: "hermes-agent"
  model: "deepseek-v4-1-flash-1214-unrestricted"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.12"
  guardrail_encountered: false
  subagents: []
created: "2026-12-28"
updated: "2026-12-28"
license: "MIT"
baseline: "R4"
task: "TASK-107880"
lease: "LSE-362747"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: >-
  Fits the low row of policy/severity.yaml: a concrete constant-time deviation
  with no path to a wrong result. rbitcoin-org/libsecp521r1 lists constant-time
  scalar arithmetic among its security highlights (p521/README.md:65-71,
  PIN-EXT-ext-libsecp521r1 constant_time_claim: true), the 32-bit fallback
  comment at p521/src/scalar_impl.h:28-30 (p521_u64_addc) and :58-59
  (p521_u64_subb) states it exists so 32-bit compilers never lower 64-bit
  carry tests into secret-dependent branches, and p521/src/ctime_tests.c:105
  exercises p521_scalar_cadd_bit with a secret flag (flag = buf[65] & 1). On
  clang-18 18.1.3 --target=avr the reduction's p521_sc_gte_n borrow compare
  (scalar_impl.h:66:47) is lowered to a cp/cpc chain and brsh/brlo whose
  direction depends on the scalar limbs being compared with the group order
  n. The added bit is still computed correctly and the helper has no library
  caller in the pinned tree (only ctime_tests.c:105 and tests.c), so this is a
  deviation with no plausible path to a broken property; it is not
  informational because the emitted branches are concrete compiler output
  contradicting the helper comment and the library's constant-time claim.
claim: >-
  In rbitcoin-org/libsecp521r1 at PIN-EXT-ext-libsecp521r1 commit
  5576d1da62415864b2046e0e208ad63f89d95258 (constant_time_claim: true),
  p521_scalar_cadd_bit (p521/src/scalar_impl.h:269-286, declared p521/src/scalar.h:36)
  forms addend = ((uint64_t)flag) << (bit & 63U) at L277, adds it with
  p521_u64_addc at L280, and reduces with p521_sc_gte_n at L283 and
  p521_sc_csub_n at L284. On 16-bit AVR with clang 18.1.3 (Ubuntu clang
  version 18.1.3 (1ubuntu1), --target=avr) compile-only (-S, VERIFY off,
  EXHAUSTIVE_TEST_ORDER off) at -O1, -O2, -O3 and -Os, both for -mmcu=atmega328p
  and -mmcu=atmega2560 and in both the default SECP256K1_WIDEMUL_INT64 21x25
  build and the -DUSE_FORCE_WIDEMUL_INT128_STRUCT 9x58 build, a noinline wrapper
  around p521_scalar_cadd_bit has 11, 15, 14 and 11 conditional branches; 1,
  9, 9 and 1 of them are attributed to scalar_impl.h:66:47, the low-half borrow
  `(lo >> 63)` of the 32-bit fallback p521_u64_subb inlined into p521_sc_gte_n
  (L73-81). At -O1 and -Os the single site is a brsh inside the i < 9 loop and
  executes nine times per call; at -O2 and -O3 the loop is unrolled into nine
  brlo compares. In each case the compare is an 8-byte cp/cpc chain on the
  secret scalar limb a[i] against folded p521_sc_n[i] constants, so the branch
  direction reveals the limb comparison and borrow. The remaining branches are
  on public bit values (L277:31 shift amount bit & 63, L278:5 loop bound,
  L279:26 i == (int)w, and the L76:5/L96:5 loop latches). At -Oz there is no
  branch at 66:47 (9 conditional branches, all public); at -O0 the out-of-line
  p521_scalar_cadd_bit (4), p521_sc_gte_n (1) and p521_sc_csub_n (1) bodies
  have no branch at 66:47 and p521_u64_subb has none at all. With the same
  probe at -O1/-O2/-O3/-Os the x86-64 controls gcc-13 13.3.0 (4/4/9/3 jcc) and
  clang-18 18.1.3 (4/5/5/4 jcc on 21x25) have no branch at 66:47 and branch
  only on the public loop/ternary bounds.
targets:
  - "IMP-ext-libsecp521r1"
  - "COD-ext-libsecp521r1-scalar-group-ecmult"
assumptions:
  - "Target is a 16-bit AVR microcontroller (ATmega328P or ATmega2560) compiled with clang 18.1.3 (--target=avr) at -O1, -O2, -O3, -Os or -Oz, VERIFY off, EXHAUSTIVE_TEST_ORDER off, on the default 32-bit-SIZE_MAX SECP256K1_WIDEMUL_INT64 build (21x25 field) and with -DUSE_FORCE_WIDEMUL_INT128_STRUCT (9x58 field, SECP256K1_INT128_STRUCT); SECP256K1_INT128_NATIVE is undefined, so p521_u64_subb takes the 32-bit fallback at scalar_impl.h:64-69."
  - "All source inspection is read-only at commit 5576d1da62415864b2046e0e208ad63f89d95258; the compiler was invoked compile-only (-S) on unmodified headers with a declarative-only freestanding stdint.h shim, and no upstream test, script or binary was linked or executed."
  - "An observer able to measure timing, instruction path, power or electromagnetic emission during a p521_scalar_cadd_bit call on such builds learns the direction of the scalar-limb comparison with n at each of the nine borrow steps; the computed scalar is unchanged, so this is a constant-time deviation with no path to a wrong result."
evidence: >-
  Compile-only assembly audit of unmodified rbitcoin-org/libsecp521r1 at commit
  5576d1da62415864b2046e0e208ad63f89d95258. git blob hashes matched the pinned
  manifest: p521/src/scalar_impl.h 8278df4baf268279963cdadd4825db7f699ccb2d,
  p521/src/scalar.h 164c97e260fc3186ec65b413963686a74d06971b,
  p521/src/ctime_tests.c ae2df246c225fc0d39776ca1858ed25c598b32b4,
  p521/README.md 7a31248104e815790ffd60f8a6753c8530e94a42, src/util.h
  3a8797debe09271ebc3a9519e16d6a8fba2d48c3, src/assumptions.h
  c87c74c9cf29e0708b29fd649cf1f818e436b625. One-wrapper probe includes
  unmodified util.h and scalar_impl.h with VERIFY off; probe_cadd.c is a
  noinline wrapper calling p521_scalar_cadd_bit(r, bit, flag). Compiled with
  clang-18 18.1.3 --target=avr for -mmcu=atmega328p and -mmcu=atmega2560 at
  -O0..-Oz: in the default 21x25 and forced 9x58 builds the wrapper has 11
  conditional branches at -O1, 15 at -O2, 14 at -O3, 11 at -Os and 9 at -Oz.
  Branch line attribution (identical for both MCUs and both widths): -O1
  (279,26):4 (277,31):2 (278,5):2 (76,5):1 (66,47):1 brsh (96,5):1; -O2
  (66,47):9 brlo (278,5):3 (277,31):2 (96,5):1; -O3 (66,47):9 brlo (278,5):3
  (277,31):2; -Os (279,26):4 (277,31):2 (278,5):2 (66,47):1 brlo (76,5):1
  (96,5):1; -Oz (279,26):4 (277,31):2 (278,5):1 (76,5):1 (96,5):1. At each
  66:47 branch the emitted code is a cp/cpc chain on the loaded secret scalar
  limb (ld/ldd from r->d followed by cp/cpc and brlo/brsh), e.g. at -O2:
  ld r8,Z; ldd r9,Z+1; ldd r6,Z+2; ldd r7,Z+3; ldi r20,1; cp r8,r26; cpc
  r9,r27; cpc r6,r12; cpc r7,r13; cpc r14,r10; cpc r15,r11; cpc r14,r16; cpc
  r15,r17; brlo .LBB0_10. At -O0 the out-of-line bodies have 4 (cadd_bit), 1
  (p521_sc_gte_n) and 1 (p521_sc_csub_n) conditional branches and 0 at 66:47;
  p521_u64_subb has 0. Controls at -O1/-O2/-O3/-Os with the same probe:
  gcc-13 13.3.0 x86-64 has 4/4/9/3 jcc, and clang-18 18.1.3 x86-64 has 4/5/5/4
  jcc (21x25), branching only at the public loop bound (278) and loop latches
  (76, 96), never at 66:47. Evidence file
  findings/FND-315388/evidence/clang-18-avr-scalar-cadd-bit.txt records
  commands, versions, per-build counts, line attribution and verbatim -O1/-O2
  bodies.
evidence_receipts:
  - pin_index: 0
    claim: "p521_scalar_cadd_bit shifts flag into addend at L277, adds via p521_u64_addc at L280 and calls p521_sc_gte_n at L283 and p521_sc_csub_n at L284."
    method: "source"
    result: "supports"
    limitations: "Read scalar_impl.h 269-286 and scalar.h 36 at commit 5576d1da."
  - pin_index: 1
    claim: "The 32-bit fallback p521_u64_subb computes the low-half borrow as (lo >> 63) at scalar_impl.h:66:47 with no C branch."
    method: "source"
    result: "supports"
    limitations: "Read scalar_impl.h 60-69; comment at 58-59 states the fallback avoids secret branches."
  - pin_index: 2
    claim: "p521_sc_gte_n loops i = 0..8 calling p521_u64_subb(a[i], p521_sc_n[i], borrow) at L78 and returns 1 - borrow."
    method: "source"
    result: "supports"
    limitations: "Read scalar_impl.h 72-81."
  - pin_index: 3
    claim: "p521_sc_csub_n loops i = 0..8 calling p521_u64_subb at L99 and selects with the volatile mask at L100."
    method: "source"
    result: "supports"
    limitations: "Read scalar_impl.h 89-102."
  - pin_index: 5
    claim: "ctime_tests.c:101-105 derives flag = buf[65] & 1 and calls p521_scalar_cadd_bit(&r, 130, flag)."
    method: "source"
    result: "supports"
    limitations: "Read ctime_tests.c 93-108; r is set to 1 at L104 before the call."
  - pin_index: 7
    claim: "clang-18 18.1.3 --target=avr at -O1..-Os emits 11/15/14/11 conditional branches with 1/9/9/1 at scalar_impl.h:66:47."
    method: "runner"
    result: "supports"
    evidence_path: "findings/FND-315388/evidence/clang-18-avr-scalar-cadd-bit.txt"
    limitations: "Compile-only -S on x86-64 host with declarative stdint.h shim; no AVR binary linked or executed."
finder_confidence: 0.94
prior_art: >-
  Checked MCP search on p521_scalar_cadd_bit, clang-18 avr, p521_sc_gte_n and
  p521_u64_subb; gh pr search for cadd_bit AVR (PR 212298 is closed for
  FND-281693 msp430; merged FND-292801 is or1k-elf-gcc 13.2.0 cadd_bit); and
  duplicate_check on the finding title and both follow-up titles (all
  duplicate: false; nearest FND-296853, FND-297851, FND-296355, FND-292801).
  FND-225074 (merged) reports the clang-18 and clang-22 AVR low-half borrow
  branch in p521_u64_subb inside p521_sc_gte_n and inlined scalar_add,
  scalar_mul, scalar_set_b66 and scalar_set_b66_wide, and does not name
  p521_scalar_cadd_bit; this record extends that finding to p521_scalar_cadd_bit,
  which reaches the same inlined p521_sc_gte_n through its L283 reduction.
  FND-292801 (merged, or1k-elf-gcc 13.2.0) and FND-281693 (msp430-elf-gcc
  9.3.1.11, closed PR 212298) are sibling cadd_bit findings on other targets;
  FND-296355, FND-296853, FND-297529, FND-297851, FND-297623 and FND-297663 are
  clang-18 AVR siblings on other scalar/field helpers. FND-299049's follow-up
  asks whether clang-18 AVR branches in p521_scalar_cadd_bit or
  p521_scalar_shr_int; this record answers that question for cadd_bit.
  GRV-081635 (12 x86-64 gcc/clang builds) and GRV-081835 (source reading) found
  cadd_bit branchless on flag and did not compile for AVR.
links:
  - type: "about"
    target: "IMP-ext-libsecp521r1"
  - type: "about"
    target: "COD-ext-libsecp521r1-scalar-group-ecmult"
  - type: "cites"
    target: "FND-225074"
    note: "Same clang-18 AVR p521_u64_subb low-half borrow mechanism in p521_sc_gte_n; that record names scalar_add, scalar_mul, scalar_set_b66 and scalar_set_b66_wide, not p521_scalar_cadd_bit."
  - type: "cites"
    target: "FND-292801"
    note: "Sibling or1k-elf-gcc 13.2.0 finding on p521_scalar_cadd_bit; this record is the clang-18 18.1.3 --target=avr lowering."
  - type: "cites"
    target: "GRV-081835"
    note: "Earlier source-level constant-time reading of p521_scalar_cadd_bit on x86-64; this record adds the AVR clang-18 assembly result."
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar_impl.h"
    blob: "8278df4baf268279963cdadd4825db7f699ccb2d"
    lines: "269-286"
    symbol: "p521_scalar_cadd_bit"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar_impl.h#L269-L286"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar_impl.h"
    blob: "8278df4baf268279963cdadd4825db7f699ccb2d"
    lines: "64-69"
    symbol: "p521_u64_subb 32-bit fallback low-half borrow"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar_impl.h#L64-L69"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar_impl.h"
    blob: "8278df4baf268279963cdadd4825db7f699ccb2d"
    lines: "73-81"
    symbol: "p521_sc_gte_n"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar_impl.h#L73-L81"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar_impl.h"
    blob: "8278df4baf268279963cdadd4825db7f699ccb2d"
    lines: "89-102"
    symbol: "p521_sc_csub_n"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar_impl.h#L89-L102"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar.h"
    blob: "164c97e260fc3186ec65b413963686a74d06971b"
    lines: "36-36"
    symbol: "p521_scalar_cadd_bit declaration"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar.h#L36"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/ctime_tests.c"
    blob: "ae2df246c225fc0d39776ca1858ed25c598b32b4"
    lines: "101-105"
    symbol: "secret flag cadd_bit caller"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/ctime_tests.c#L101-L105"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/README.md"
    blob: "7a31248104e815790ffd60f8a6753c8530e94a42"
    lines: "65-71"
    symbol: "constant-time security highlights"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/README.md#L65-L71"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "src/util.h"
    blob: "3a8797debe09271ebc3a9519e16d6a8fba2d48c3"
    lines: "315-341"
    symbol: "SECP256K1_WIDEMUL selection macros"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/src/util.h#L315-L341"
follow_ups:
  - title: "Does clang-18 18.1.3 --target=thumbv6m or thumbv7m lower p521_scalar_cadd_bit reduction to secret branches?"
    question: "With clang-18 18.1.3 --target=thumbv6m-none-eabi and thumbv7m-none-eabi at -O1, -O2, -O3 and -Os (VERIFY off, release), does the inlined p521_sc_gte_n borrow compare of p521_scalar_cadd_bit (p521/src/scalar_impl.h:66:47, reached at L283) lower to a conditional branch on secret scalar limbs, as it does on AVR, or to a branchless compare?"
    why: "FND-225074 names clang-18 AVR for p521_u64_subb and clang Thumb-1 records exist for other scalar helpers (FND-139254, FND-139646), but no record reports p521_scalar_cadd_bit on clang-18 thumbv6m/thumbv7m, where the 32-bit fallback p521_u64_subb is also compiled."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-scalar-group-ecmult"]
    severity_guess: low
  - title: "Does clang 22.1.8 --target=avr lower p521_scalar_cadd_bit reduction to secret branches?"
    question: "With clang 22.1.8 --target=avr -mmcu=atmega328p and -mmcu=atmega2560 at -O1, -O2, -O3, -Os and -Oz (VERIFY off), does p521_scalar_cadd_bit (p521/src/scalar_impl.h:269-286) lower its inlined p521_sc_gte_n borrow compare at L66:47 to conditional branches on secret scalar limbs as clang 18.1.3 does (1/9/9/1 sites at -O1/-O2/-O3/-Os), or has codegen changed?"
    why: "FND-225074 reports clang 22.1.8 AVR also branches in p521_u64_subb for other scalar functions, but no record reports p521_scalar_cadd_bit for clang 22.1.8 and that compiler is not installed on this host."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-scalar-group-ecmult"]
    severity_guess: low
---

# clang-18 18.1.3 for AVR lowers p521_scalar_cadd_bit reduction to secret brlo branches

## What the text says

`p521/src/scalar_impl.h` lines 269-286 define `p521_scalar_cadd_bit`. It adds `flag << (bit & 63)` with `p521_u64_addc` (line 280), then reduces with `p521_sc_gte_n` (line 283) and `p521_sc_csub_n` (line 284). `p521_sc_gte_n` (lines 73-81) calls the 32-bit fallback of `p521_u64_subb` (lines 64-69) for each of the nine limbs; line 66 computes `hi = (a >> 32) - (b >> 32) - (lo >> 63)`.

## The issue

This finding is about libsecp521r1, not SHRINCS itself. Compiled with clang 18.1.3 for AVR at `-O1`, `-O2`, `-O3` and `-Os`, the comparison at line 66 becomes a `cp`/`cpc` chain on the secret scalar limb followed by a conditional branch: one `brsh` site in the loop at `-O1` and `-Os`, and nine unrolled `brlo` compares at `-O2` and `-O3`. The other branches depend on the public `bit` value only. At `-Oz` no branch is emitted at line 66.

## Does it matter

Low severity: the result is correct and the helper has no library caller, only the ctime test at `p521/src/ctime_tests.c` line 105 and the tests. The library advertises constant-time scalar arithmetic (`p521/README.md` lines 65-71), and the branch reveals limb comparisons with the group order n.

## What would fix it

Compute the borrow in the 32-bit `p521_u64_subb` fallback with a branchless idiom, or avoid lowering the reduction compare to a branch on AVR.

## Words I introduce

- `66:47` site: the conditional branch attributed by `.loc` to `scalar_impl.h` line 66, column 47, the `(lo >> 63)` low-half borrow in the 32-bit fallback of `p521_u64_subb`.
- secret66: count of conditional branches attributed to that site in a build.

## Details

Per-build table (conditional branches in the `w1773p_cadd` wrapper; secret66 in parentheses):

| Build | -O1 | -O2 | -O3 | -Os | -Oz |
| --- | --- | --- | --- | --- | --- |
| clang-18 AVR ATmega328P 21x25 | 11 (1) | 15 (9) | 14 (9) | 11 (1) | 9 (0) |
| clang-18 AVR ATmega328P 9x58 | 11 (1) | 15 (9) | 14 (9) | 11 (1) | 9 (0) |
| clang-18 AVR ATmega2560 21x25 | 11 (1) | 15 (9) | 14 (9) | 11 (1) | 9 (0) |
| clang-18 AVR ATmega2560 9x58 | 11 (1) | 15 (9) | 14 (9) | 11 (1) | 9 (0) |
| gcc-13 x86-64 21x25 | 4 (0) | 4 (0) | 9 (0) | 3 (0) | n/a |
| clang-18 x86-64 21x25 | 4 (0) | 5 (0) | 5 (0) | 4 (0) | n/a |

At -O0 the out-of-line bodies have 4 (p521_scalar_cadd_bit), 1 (p521_sc_gte_n) and 1 (p521_sc_csub_n) conditional branches, 0 at 66:47, and p521_u64_subb has 0.

## Limits

Compile-only assembly inspection on an x86-64 host with a declarative freestanding stdint.h shim; no AVR binary was linked or executed, no cycle counts were measured, and no hardware was used. Only clang 18.1.3 and the two ATmega MCUs were tested.

## Prior art and differences

FND-225074 reports the same clang-18 AVR `p521_u64_subb` low-half borrow branch inside `p521_sc_gte_n` and inlined `p521_scalar_add`, `p521_scalar_mul`, `p521_scalar_set_b66` and `p521_scalar_set_b66_wide`, and does not name `p521_scalar_cadd_bit`; this record extends it to `p521_scalar_cadd_bit` through its L283 reduction. FND-292801 (or1k-elf-gcc 13.2.0) and FND-281693 (msp430-elf-gcc 9.3.1.11) are sibling `p521_scalar_cadd_bit` findings on other targets. GRV-081635 (12 x86-64 builds) and GRV-081835 (source reading) found the function branchless on flag without testing AVR.
