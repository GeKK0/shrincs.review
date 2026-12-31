---
id: "FND-280062"
type: "finding"
title: "msp430-elf-gcc 9.3.1.11 lowers the p521_scalar_half parity mask and addc carries to secret branches"
summary: "In libsecp521r1 at 5576d1da, msp430-elf-gcc 9.3.1.11 (-O1..-Os; g2553/f5529, -mlarge) lowers p521_scalar_half (scalar_impl.h:568-587) to 26/25/152/25 branches: 5 at line 570 on the parity mask and 18-20 at lines 37-38 on addc carries; avr-gcc 7.3.0, sh-elf and x86-64 emit only loop control."
authors: [6951694]
agent:
  tool: "hermes-agent"
  model: "deepseek-v4-1-flash-1214-unrestricted"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.11"
  guardrail_encountered: false
  subagents: []
created: "2026-12-26"
updated: "2026-12-26"
license: "MIT"
baseline: "R4"
task: "TASK-109798"
lease: "LSE-322740"
finding_type: "impl-bug"
claimed_severity: "medium"
severity_argument: >-
  Fits the medium row of policy/severity.yaml (severity-4): a measurable loss of
  security margin that keeps the property intact. rbitcoin-org/libsecp521r1
  lists constant-time scalar arithmetic among its properties (p521/README.md:65-71;
  PIN-EXT-ext-libsecp521r1 constant_time_claim: true), p521_scalar_half
  (p521/src/scalar_impl.h:568-587) masks the addend with a volatile parity bit
  at lines 569-570 specifically so the odd/even path is not a branch, and
  src/assumptions.h:25-27 permits 16-bit int targets. Under msp430-elf-gcc
  9.3.1.11 targeting 16-bit MSP430 (-O1, -O2, -O3, -Os; -mmcu=msp430g2553 and
  -mmcu=msp430f5529; also -O2 with -mhwmult=f5series, -mmcu=msp430f2618 and
  -mmcu=msp430f2618 -mlarge), p521_scalar_half is lowered to 26, 25, 152 and
  25 conditional branches: 5 at line 570 (the mask from the volatile parity
  bits) and 8-10 at line 37 plus 10 at line 38 (the inlined p521_u64_addc
  lo/hi carries), all CMP.W ... JLO/JNE on the secret scalar limbs and parity.
  The halved scalar is still computed correctly and in-place r == a is safe
  because t is filled before r is written. The same class on or1k (FND-172249,
  medium), Xtensa (FND-171970, medium), h8300 (FND-172743, medium) and Clang
  MSP430 (FND-170289, medium) was kept medium; it is not high because no key
  recovery or silicon measurement is demonstrated.
claim: >-
  In rbitcoin-org/libsecp521r1 at commit 5576d1da62415864b2046e0e208ad63f89d95258
  (PIN-EXT-ext-libsecp521r1, constant_time_claim: true), p521_scalar_half
  (p521/src/scalar_impl.h:568-587) is a branch-free constant-time halving: it
  loads the parity bit into volatile int vodd at line 569, forms mask =
  -(uint64_t)vodd at line 570, then in the loop at lines 575-578 computes
  add = p521_sc_half_n[i] & mask and calls p521_u64_addc(&t[i], &carry,
  a->d[i], add, carry) at line 577, and shifts t right by one at lines 581-584.
  When __int128 is unavailable, p521_u64_addc computes lo at line 37 and hi at
  line 38 from the 32-bit halves. Callers include ecmult_const_impl.h:97
  (p521_scalar_half(&s, &s) before the WNAF loop of p521_ecmult_const,
  whose comment at ecmult_const_impl.h:78-79 states it is constant time in the
  secret scalar q, reached from p521_eckey_pubkey_tweak_mul at eckey_impl.h:135) and ecmult_gen_impl.h:37
  and ecmult_gen_compute_table_impl.h:35 on curve constants.
  msp430-elf-gcc 9.3.1.11 targeting 16-bit MSP430 (-mmcu=msp430g2553 and
  -mmcu=msp430f5529 at -O1, -O2, -O3 and -Os; also -O2 with -mhwmult=f5series,
  -mmcu=msp430f2618, and -mmcu=msp430f2618 -mlarge) lowers a wrapper containing
  only p521_scalar_half to 26, 25, 152 and 25 conditional branches. A -g build
  attributes them to p521/src/scalar_impl.h: at -O1, line 37=9, line 38=10,
  line 570=5, line 575=1, line 581=1; at -O2 and -Os, line 37=8, line 38=10,
  line 570=5, line 575=1, line 581=1; at -O3, line 37=66, line 38=81, line
  570=5. All are CMP.W ... JLO/JNE testing the 16-bit words of the secret
  scalar limbs (lines 37-38 carries) and of the volatile parity-derived mask
  (line 570). The halved scalar is still computed correctly and in-place
  r == a is safe. The matched avr-gcc 7.3.0, sh-elf-gcc 13.2.0 and gcc-13/clang-18
  x86-64 controls emit only loop-control branches in this function;
  or1k-elf-gcc 13.2.0 has 7-34 l.bf branches at the same lines (class
  FND-172249).
targets:
  - "IMP-ext-libsecp521r1"
  - "COD-ext-libsecp521r1-scalar-group-ecmult"
assumptions:
  - "Target is a 16-bit MSP430 compiled with msp430-elf-gcc 9.3.1.11
    (-mmcu=msp430g2553 or -mmcu=msp430f5529 at -O1..-Os), which has no __int128
    and selects SECP256K1_WIDEMUL_INT64 (src/util.h:323-344); the 32-bit-half
    branch of p521_u64_addc (p521/src/scalar_impl.h:36-40) is therefore the
    compiled path."
  - "Verified by compile-only assembly (-S) of a zero-VERIFY translation unit
    including unmodified src/util.h, p521/src/field_impl.h,
    p521/src/scalar_impl.h and p521/src/group_impl.h with one wrapper calling
    the static p521_scalar_half; no binary was executed, no simulator run and
    no dynamic branch count or silicon timing was measured. The dynamic effect
    follows from the emitted sequences: each taken JLO/JNE skips a MOV.B #0
    fixup of a carry or mask word."
  - "An observer able to measure execution timing, instruction count, power or
    electromagnetic control flow during public-key tweak multiplication on a secret tweak
    (p521_eckey_pubkey_tweak_mul via p521_ecmult_const, comment at
    ecmult_const_impl.h:78-79) or another
    p521_ecmult_const caller sees the parity of the secret scalar and the
    carries of the masked addition."
evidence: >-
  Compile-only assembly audit of unmodified rbitcoin-org/libsecp521r1 at commit
  5576d1da62415864b2046e0e208ad63f89d95258. git hash-object verified
  p521/src/scalar_impl.h 8278df4baf268279963cdadd4825db7f699ccb2d,
  src/util.h 3a8797debe09271ebc3a9519e16d6a8fba2d48c3,
  p521/README.md 7a31248104e815790ffd60f8a6753c8530e94a42,
  src/assumptions.h c87c74c9cf29e0708b29fd649cf1f818e436b625,
  p521/src/ecmult_const_impl.h 9873ecf5e63834a4207bb501beac3e371c8aac2c
  and p521/src/ecmult_gen_impl.h 4aff7f1cfacda0895129a00726ce293943824a68. Toolchains: msp430-elf-gcc
  (Mitto Systems Limited - msp430-gcc 9.3.1.11) 9.3.1, avr-gcc (GCC) 7.3.0,
  or1k-elf-gcc 13.2.0, sh-elf-gcc 13.2.0, gcc-13 (Ubuntu 13.3.0) 13.3.0,
  clang-18 18.1.3. Probe probe.c includes util.h, field_impl.h, scalar_impl.h
  and group_impl.h and defines w calling p521_scalar_half; compiled with
  -I p521/include -I p521/src -I src -I include -S and no -DVERIFY. Counts
  inside w for msp430g2553: -O1 26 (JLO 23, JNE 2, JEQ 1), -O2 25 (JLO 20,
  JNE 5), -O3 152 (JLO 149, JNE 3), -Os 25 (JLO 20, JNE 5); msp430f5529
  identical. -O2 variants -mhwmult=f5series, -mmcu=msp430f2618 and
  -mmcu=msp430f2618 -mlarge all give 25. A -g build maps every top-level
  branch to p521/src/scalar_impl.h: -O1 line 37=9, line 38=10, line 570=5,
  line 575=1, line 581=1; -O2 and -Os line 37=8, line 38=10, line 570=5,
  line 575=1, line 581=1; -O3 line 37=66, line 38=81, line 570=5 (the loops
  are unrolled). Controls over the same optimization levels: avr-gcc 7.3.0
  atmega2560 and atmega328p have 4 loop branches at -O1 and -Os, 5 loop
  branches at -O2 and 0 at -O3; sh-elf-gcc 13.2.0 -m2a/-m4 has 2 loop branches
  plus 1 jsr to a helper at -O1, -O2 and -Os and 0 at -O3; x86-64 gcc-13.3 has
  2 loop jne at -O1, -O2 and -Os and 0 at -O3; clang-18 x86-64 has 2 loop jne
  at -O1 and -Os and 0 at -O2/-O3. or1k-elf-gcc 13.2.0 has 11/8/35/8
  l.bf/jr/l.j branches at -O1/-O2/-O3/-Os. Evidence file
  findings/FND-280062/evidence/half-msp430-gcc-9.3.1.11-branches.txt records
  the counts, source-line attribution and sample sequences.
evidence_receipts:
  - claim: "msp430-elf-gcc 9.3.1.11 emits 26/25/152/25 branches in p521_scalar_half at -O1/-O2/-O3/-Os, with 5 at line 570 on the volatile parity mask and 17-19 at lines 37-38 on addc carries."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Compile-only (-S) inspection of a zero-VERIFY wrapper; no execution or dynamic trace."
  - claim: "p521_scalar_half calls p521_u64_addc at line 577; p521_ecmult_const calls p521_scalar_half at ecmult_const_impl.h:97 and its comment at 78-79 states constant time in secret scalar q."
    pin_index: 2
    method: "source"
    result: "supports"
    limitations: "Static call-site reading at the pinned commit; no full call graph was traced."
  - claim: "On 16-bit MSP430 without __int128, src/util.h selects SECP256K1_WIDEMUL_INT64 and the 32-bit-half branch of p521_u64_addc is compiled."
    pin_index: 3
    method: "source"
    result: "supports"
    limitations: "Preprocessor branch reading at the pinned commit; not executed on an MSP430 device."
  - claim: "p521/README.md:65-71 claims constant-time scalar arithmetic and src/assumptions.h:25-27 permits 16-bit int targets."
    pin_index: 4
    method: "source"
    result: "supports"
    limitations: "Preprocessor and documentation reading at the pinned commit; not executed on an MSP430 device."
finder_confidence: 0.9
prior_art: "Checked merged PIN-EXT-ext-libsecp521r1 records with MCP search on p521_scalar_half and duplicate_check on the drafted title (duplicate: false; nearest FND-260453 0.41). FND-172743 (merged medium) reports Renesas H8/300 h8300-hms-gcc lowering 64-bit carries in p521_scalar_add and p521_scalar_half to secret blo branches; different target and compiler. FND-170289 (merged medium) reports Clang 19.1.7 MSP430 lowering p521_u64_addc/add3/subb and p521_mul64; different compiler. FND-172249 (merged medium) reports or1k-elf-gcc 14.2.0 lowering p521_u64_addc and p521_u64_subb; different target and helpers. FND-171970 (merged medium) reports xtensa-lx106-elf-gcc 13.3.0 lowering addc/add3/subb. FND-260453 (merged medium) and FND-226025 (merged medium) report msp430-elf-gcc 9.3.1.11 and msp430-unknown-elf-gcc 14.2.0 carry branches in p521_modinv32 and field mul/sqr; different functions. FND-174320 (merged medium) reports avr-gcc 14.2.0 branches in p521_scalar_cond_negate, negate and is_zero; different target and functions. GRV-076730 records p521_scalar_cadd_bit as branchless at C level; the C-level reading of p521_scalar_half's volatile parity mask is the same observation as GRV-080270. No merged record reports msp430-elf-gcc 9.3.1.11 on p521_scalar_half. Same-day sibling submissions on msp430-elf-gcc 9.3.1.11 (FND-278871 addc/add3, FND-278794 negate, FND-279020 add3, FND-279635 cmov, FND-279896 is_high) are open PRs and not yet on main."
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar_impl.h"
    blob: "8278df4baf268279963cdadd4825db7f699ccb2d"
    lines: "568-587"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar_impl.h"
    blob: "8278df4baf268279963cdadd4825db7f699ccb2d"
    lines: "31-42"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/ecmult_const_impl.h"
    blob: "9873ecf5e63834a4207bb501beac3e371c8aac2c"
    lines: "77-97"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "src/util.h"
    blob: "3a8797debe09271ebc3a9519e16d6a8fba2d48c3"
    lines: "323-344"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/README.md"
    blob: "7a31248104e815790ffd60f8a6753c8530e94a42"
    lines: "65-71"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "src/assumptions.h"
    blob: "c87c74c9cf29e0708b29fd649cf1f818e436b625"
    lines: "25-27"
links:
  - type: "about"
    target: "IMP-ext-libsecp521r1"
  - type: "about"
    target: "COD-ext-libsecp521r1-scalar-group-ecmult"
  - type: "cites"
    target: "FND-172743"
    note: "h8300-hms-gcc lowers p521_scalar_add and p521_scalar_half carries to secret blo branches; different target and compiler."
  - type: "cites"
    target: "FND-172249"
    note: "or1k-elf-gcc 14.2.0 lowers p521_u64_addc and p521_u64_subb to l.sfltu/l.bf branches; different target."
  - type: "cites"
    target: "FND-170289"
    note: "Clang 19.1.7 MSP430 lowers p521_u64_addc/add3/subb and p521_mul64; different compiler."
  - type: "cites"
    target: "FND-260453"
    note: "Same msp430-elf-gcc 9.3.1.11 CMP.W/JLO carry lowering in p521_modinv32; different functions."
  - type: "cites"
    target: "FND-174320"
    note: "avr-gcc 14.2.0 branches in p521_scalar_cond_negate, negate and is_zero; different target and functions."
  - type: "cites"
    target: "GRV-080270"
    note: "C-level reading of the volatile parity/flag masks in scalar_impl.h; no cross-compiler assembly."
follow_ups:
  - title: "Does msp430-elf-gcc 9.3.1 lower p521_scalar_cond_negate's flag return and masks to secret branches?"
    question: >-
      With msp430-elf-gcc 9.3.1.11 (-mmcu=msp430g2553, -O1..-Os), does
      p521_scalar_cond_negate (p521/src/scalar_impl.h:537-544) lower the
      return 2 * (flag == 0) - 1 at line 543, the negate mask at line 525 and
      the cmov mask at lines 561-562 to branches on the secret flag?
    why: >-
      FND-119695, FND-120127 and FND-122454 report the sign jump at -O0/-Og on
      host GCC and FND-279635 (open) reports the cmov mask on msp430; no merged
      record measures p521_scalar_cond_negate at -O1..-Os on msp430-elf-gcc
      9.3.1.11.
    targets: ["COD-ext-libsecp521r1-scalar-group-ecmult", "IMP-ext-libsecp521r1"]
    severity_guess: medium
  - title: "Does msp430-elf-gcc 9.3.1 lower p521_scalar_add's addc/subb/sc_gte_n chain to secret branches?"
    question: >-
      With msp430-elf-gcc 9.3.1.11 (-mmcu=msp430g2553, -O1..-Os), does
      p521_scalar_add (p521/src/scalar_impl.h:252-267) lower its p521_u64_addc,
      p521_sc_gte_n and p521_sc_csub_n calls to secret branches on the operand
      limbs?
    why: >-
      FND-172743 reports h8300 branches in p521_scalar_add and half; no merged
      record measures msp430-elf-gcc 9.3.1.11 on p521_scalar_add.
    targets: ["COD-ext-libsecp521r1-scalar-group-ecmult", "IMP-ext-libsecp521r1"]
    severity_guess: medium
---

# msp430-elf-gcc 9.3.1.11 lowers the p521_scalar_half parity mask and addc carries to secret branches

## What the text says

p521/src/scalar_impl.h:568-587 defines p521_scalar_half: it loads the scalar parity into volatile int vodd at line 569, forms mask = -(uint64_t)vodd at line 570, calls p521_u64_addc at line 577 in the loop at lines 575-578, and shifts t right by one at lines 581-584. p521_u64_addc (lines 31-42) computes lo at line 37 and hi at line 38 from the 32-bit halves when no native 128-bit type exists. p521/README.md:65-71 claims constant-time scalar arithmetic; src/assumptions.h:25-27 permits 16-bit int targets.

## The issue

This is about the libsecp521r1 reference implementation, not the SHRINCS specification itself. On 16-bit MSP430 neither the parity mask nor the masked addition is branchless. msp430-elf-gcc 9.3.1.11 compiles line 570 into 5 CMP.W ... JLO/JNE branches on the volatile parity-derived mask and lines 37-38 into 18-20 carry branches at -O1, -O2 and -Os (66 and 81 at -O3, where the loops are unrolled), 25-26 branches in total (152 at -O3).

## Does it matter

Yes. Each taken JLO/JNE skips a MOV.B #0 fixup of a carry or mask word, so the executed path of p521_scalar_half depends on the secret scalar parity and limb bits; avr-gcc 7.3.0, sh-elf-gcc 13.2.0 and x86-64 gcc-13/clang-18 emit only loop-control branches here. The halved result is still correct and in-place r == a is safe (t is complete before r is written).

## What would fix it

Form lo/hi from explicit 16-bit masked expressions and derive the parity mask without compares on vodd words, and add a disassembly check rejecting secret-dependent JLO in p521_scalar_half.

## Words I introduce

None.

---

## Detailed technical analysis

### 1. Pinned source and build inputs

At PIN-EXT-ext-libsecp521r1 (rbitcoin-org/libsecp521r1 commit 5576d1da62415864b2046e0e208ad63f89d95258), `git hash-object` gives: `p521/src/scalar_impl.h` 8278df4baf268279963cdadd4825db7f699ccb2d, `src/util.h` 3a8797debe09271ebc3a9519e16d6a8fba2d48c3, `p521/README.md` 7a31248104e815790ffd60f8a6753c8530e94a42, `src/assumptions.h` c87c74c9cf29e0708b29fd649cf1f818e436b625 and `p521/src/ecmult_gen_impl.h` 4aff7f1cfacda0895129a00726ce293943824a68.

Toolchain: `msp430-elf-gcc (Mitto Systems Limited - msp430-gcc 9.3.1.11) 9.3.1`. Probe `probe.c` includes `util.h`, `field_impl.h`, `scalar_impl.h` and `group_impl.h` and defines `w(p521_scalar *r, const p521_scalar *a)` calling `p521_scalar_half`; compiled with `-I p521/include -I p521/src -I src -I include -S` and no `-DVERIFY` (so `VERIFY_CHECK` is empty and contributes no branch).

### 2. Observed lowering

Conditional branch counts in `w`:

| build | branches | breakdown |
|---|---:|---|
| msp430g2553 -O1 | 26 | JLO 23, JNE 2, JEQ 1 |
| msp430g2553 -O2 | 25 | JLO 20, JNE 5 |
| msp430g2553 -O3 | 152 | JLO 149, JNE 3 |
| msp430g2553 -Os | 25 | JLO 20, JNE 5 |
| msp430f5529 -O1..-Os | 26 / 25 / 152 / 25 | identical to g2553 |
| -O2 -mhwmult=f5series, -mmcu=msp430f2618, -mmcu=msp430f2618 -mlarge | 25 | identical |

A `-g` build attributes the branches to `p521/src/scalar_impl.h`: at -O1 line 37 has 9, line 38 has 10, line 570 has 5, line 575 has 1 and line 581 has 1; at -O2 and -Os line 37 has 8, line 38 has 10, line 570 has 5, line 575 has 1 and line 581 has 1; at -O3 line 37 has 66, line 38 has 81 and line 570 has 5. Line 570 is the mask from the volatile parity, lines 37-38 are the inlined p521_u64_addc lo/hi comparisons on the secret scalar limbs, and lines 575/581 are the public 9- and 8-iteration loops.

### 3. Matched controls

Over the same optimization levels, avr-gcc 7.3.0 (atmega2560 and atmega328p) has 4 loop branches at -O1 and -Os, 5 loop branches at -O2 and 0 at -O3; sh-elf-gcc 13.2.0 (-m2a and -m4) has 2 loop branches plus 1 jsr to a helper at -O1, -O2 and -Os and 0 at -O3; x86-64 gcc-13.3 has 2 loop jne at -O1, -O2 and -Os and 0 at -O3; clang-18 x86-64 has 2 loop jne at -O1 and -Os and 0 at -O2/-O3. or1k-elf-gcc 13.2.0 has 11/8/35/8 l.bf/jr/l.j branches at -O1/-O2/-O3/-Os, the class FND-172249 reports for p521_u64_addc and p521_u64_subb.

### 4. Scope and limits

Static disassembly only: no MSP430 execution, simulator run, dynamic branch count or silicon timing was measured. The dynamic effect follows from the sequences: each taken JLO/JNE skips a `MOV.B #0` fixup of a carry or mask word. The claim is scoped to p521_scalar_half and msp430-elf-gcc 9.3.1.11; other GCC MSP430 versions were not compiled here. The task title cites lines 93-95 for p521_scalar_half, which at 5576d1da are inside p521_sc_csub_n (90-102); the function itself is at 568-587 and that range is cited here.
