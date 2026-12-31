---
id: "FND-354345"
type: "finding"
title: "clang-18 18.1.3 --target=msp430 lowers 9x58 p521_fe_impl_normalize_weak fold carries to 9 jeq"
summary: "At 5576d1da, clang-18 18.1.3 --target=msp430 with -DUSE_FORCE_WIDEMUL_INT128_STRUCT lowers 9x58 p521_fe_impl_normalize_weak (field_9x58_impl.h:84-101) to 9 tst; jeq branches at lines 89-97 at -O1..-Oz; 21x25 has only loop latches; x86-64 gcc-13/clang-18 branchless."
authors: [6951694]
agent:
  tool: "hermes-agent"
  model: "deepseek-v4-1-flash-1214-unrestricted"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.12"
  guardrail_encountered: false
  subagents: []
created: "2026-12-30"
updated: "2026-12-30"
license: "MIT"
baseline: "R4"
task: "TASK-109320"
lease: "LSE-405435"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: >-
  Fits the low row of policy/severity.yaml: a concrete constant-time deviation
  with no path to a wrong result. p521/README.md:65-72 lists the 9x58 and 21x25
  Mersenne fields among the constant-time secret paths and the pin carries
  constant_time_claim: true. p521_fe_normalize_weak is called on secret-derived
  points and coordinates: p521_ge_impl_neg on y (p521/src/group_impl.h:102-105),
  p521_curve_rhs on x (group_impl.h:278-288), and the Co-Z doubling/mixed
  formulas in p521/src/ecmult_impl.h:266-267,279,282,285,290,292,310,319,325.
  On 16-bit MSP430 with clang-18 18.1.3 in the forced 9x58 build the bare
  uint64 additions at field_9x58_impl.h:89-97 lower to 16-bit add; tst; jeq
  branches whose direction depends on the secret limb and carry. Computed
  field elements are unchanged, so the impact is a reduced security margin;
  kept low following merged 9x58 normalize_weak findings FND-284163
  (msp430-elf-gcc 9.3.1) and FND-288549 (or1k-elf-gcc 13.2.0) and sibling
  clang-18 MSP430 findings FND-353323 (normalize), FND-352915 (half),
  FND-353209 (add) and FND-353466 (equal).
claim: >-
  In rbitcoin-org/libsecp521r1 at PIN-EXT-ext-libsecp521r1 commit
  5576d1da62415864b2046e0e208ad63f89d95258 (constant_time_claim: true),
  p521_fe_impl_normalize_weak (p521/src/field_9x58_impl.h:84-101) computes
  x = t8 >> 57 (line 87), masks t8 with P521_FE_TOPM (line 87; constant
  0x01ffffffffffffffULL at p521/src/field_9x58.h:14, 57 bits, not P521_FE_M),
  adds x into t0 (line 89) and propagates carries with bare uint64 additions
  t1 += (t0 >> 58) ... t8 += (t7 >> 58) at lines 90-97, then writes the nine
  limbs at lines 99-100; the C source has no loop and no branch. This answers
  the task question: the weak normalization does bound n[8] within
  P521_FE_TOPM rather than P521_FE_M and wraps n[8] >> 57 into n[0]. Compiled
  with Ubuntu clang 18.1.3 (1ubuntu1), --target=msp430 (target triple reported
  as msp430; compile-only -S, VERIFY off, EXHAUSTIVE_TEST_ORDER off, 16-bit
  int, declarative-only freestanding header shim) with
  -DUSE_FORCE_WIDEMUL_INT128_STRUCT, a wrapper int
  w1848_fe_normalize_weak(p521_fe *r) { p521_fe_normalize_weak(r); return 0; }
  over the unmodified header has 9 conditional branches at every tested level
  -O1, -O2, -O3, -Os and -Oz: one jeq at each of lines 89, 90, 91, 92, 93, 94,
  95, 96 and 97. Each is the compiler lowering of a 64-bit addition on the
  16-bit target: for example line 89 is mov r14, r15; add 0(r12), r15; cmp
  r14, r15; mov #1, r14; mov #1, r11; bic r2, r11; mov r11, r10; add 2(r12),
  r10; tst r10; jeq .LBB0_2, so the branch direction depends on whether the
  16-bit low word of the secret limb plus the incoming carry is zero. With the
  default 21x25 backend the same probe has one loop-latch jne at
  field_21x25_impl.h:76 at -O1, -O2 and -Os, none at -O3, and three jeq at
  lines 73, 76 and 80 at -Oz. At -O2 the same probe with gcc-13 13.3.0 and
  clang-18 18.1.3 on x86-64 has zero branches in the wrapper in both backends.
targets:
  - "IMP-ext-libsecp521r1"
  - "COD-ext-libsecp521r1-field-safegcd"
assumptions:
  - "Target is a 16-bit MSP430 processor compiled with clang-18 18.1.3 (--target=msp430) at -O1, -O2, -O3, -Os or -Oz, VERIFY off, EXHAUSTIVE_TEST_ORDER off, with -DUSE_FORCE_WIDEMUL_INT128_STRUCT selecting the 9x58 backend; the default build selects 21x25."
  - "All source inspection is read-only at commit 5576d1da62415864b2046e0e208ad63f89d95258; the compiler was invoked compile-only (-S) on unmodified headers with a declarative-only freestanding libc header shim (prototypes for memcpy, memset, malloc, free, abort, printf, fprintf, stderr and a 16-bit-int stdint.h), and no upstream test, script or binary was linked or executed."
  - "An observer able to measure timing, instruction count, branch predictor state or power during p521_fe_normalize_weak learns whether each 16-bit addition of a secret limb word and an incoming carry wrapped to zero; the computed field element is unchanged."
evidence: >-
  Compile-only assembly audit of unmodified rbitcoin-org/libsecp521r1 at
  commit 5576d1da62415864b2046e0e208ad63f89d95258. git hash-object matched
  the pinned manifest: p521/src/field_9x58_impl.h
  9add48b40288726187fb58d64249f0a3587b246b, p521/src/field_9x58.h
  f674335c7fd63473cfa05f61854f4f1e20b59d88, p521/src/field_impl.h
  9f6f1c1bad342f4ead756bc1c4dcf19c797b9d46, p521/src/field.h
  efe0d041af7df28dacd3845e060377612aa9033d, p521/src/group_impl.h
  e4879a33d4acb762f2fd5531d3a1b34d925a21b7, p521/src/ecmult_impl.h
  013586ad1456fa80b01f699955f872480ee61c04 and p521/README.md
  7a31248104e815790ffd60f8a6753c8530e94a42. clang-18 18.1.3 --target=msp430
  -S -DUSE_FORCE_WIDEMUL_INT128_STRUCT: the w1848_fe_normalize_weak wrapper
  has 9 jeq at field_9x58_impl.h lines 89-97 at -O1..-Oz; the 21x25 default has
  only loop branches; gcc-13 and clang-18 x86-64 have zero at -O2. Evidence
  file findings/FND-354345/evidence/clang-18-msp430-9x58-normalize-weak.txt
  records commands, compiler version, the per-level and per-backend branch
  table, verbatim -O2 9x58 excerpt and the task-question mask check.
evidence_receipts:
  - claim: "p521_fe_impl_normalize_weak (field_9x58_impl.h:84-101) masks t8 with P521_FE_TOPM (0x01ffffffffffffffULL, 57 bits) and wraps t8 >> 57 into t0, then propagates carries with bare uint64 additions at lines 89-97; the C source has no loop or branch."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned field_9x58_impl.h and field_9x58.h headers."
  - claim: "clang-18 18.1.3 --target=msp430 with -DUSE_FORCE_WIDEMUL_INT128_STRUCT emits 9 tst; jeq branches in the wrapper at lines 89-97 at -O1..-Oz; the 21x25 default has only loop latches at field_21x25_impl.h:76 (and three jeq at -Oz); gcc-13 and clang-18 x86-64 have zero at -O2."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Compile-only assembly (-S) of unmodified headers through one wrapper probe; no execution, simulation or dynamic branch count was made."
    evidence_path: "findings/FND-354345/evidence/clang-18-msp430-9x58-normalize-weak.txt"
  - claim: "p521_fe_normalize_weak is called on secret-derived points and coordinates at p521/src/group_impl.h:102-105 and 278-288."
    pin_index: 3
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned call sites; no dynamic call trace was recorded."
  - claim: "p521/README.md:65-72 lists the 9x58 and 21x25 Mersenne fields among the constant-time secret paths, and the pin carries constant_time_claim: true."
    pin_index: 5
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned README and manifest."
finder_confidence: 0.9
prior_art: "Checked merged records on main (FETCH_HEAD 2afaf5cd12, 2026-12-30T18:20Z) and open PRs with MCP search on clang msp430 9x58 normalize_weak weak normalization and with gh pr list --state all for 'normalize_weak' and 'clang-18 msp430'; the lane drafts and wNNN_progress notes; and duplicate_check on the finding title and both follow-up titles. FND-284163 (merged) is msp430-elf-gcc 9.3.1 on 9x58 normalize_weak and gej_neg; FND-288549 (merged) is or1k-elf-gcc 13.2.0 on 9x58 normalize_weak; FND-353323 (merged) is clang-18 18.1.3 MSP430 9x58 normalize, a different function, and its open follow-up LEAD-auto-FND-353323-2 asks whether clang-18 lowers normalize_weak and normalizes_to_zero the same way; no record answers it. GRV-193669 (null) says clang msp430 normalize_weak and gej_neg was unmeasured because no Clang was on the host; FND-275867 (merged) is msp430-elf-gcc normalizes_to_zero; FND-352915, FND-353209, FND-353313 and FND-353466 are sibling clang-18 MSP430 9x58 functions. No merged record or open PR reports clang-18 18.1.3 --target=msp430 9x58 p521_fe_impl_normalize_weak branches."
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/field_9x58_impl.h"
    blob: "9add48b40288726187fb58d64249f0a3587b246b"
    lines: "84-101"
    symbol: "p521_fe_impl_normalize_weak"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h#L84-L101"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/field_9x58.h"
    blob: "f674335c7fd63473cfa05f61854f4f1e20b59d88"
    lines: "12-19"
    symbol: "P521_FE_M, P521_FE_TOPM and p521_fe struct"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58.h#L12-L19"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/field_impl.h"
    blob: "9f6f1c1bad342f4ead756bc1c4dcf19c797b9d46"
    lines: "95-101"
    symbol: "p521_fe_normalize_weak wrapper"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_impl.h#L95-L101"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/group_impl.h"
    blob: "e4879a33d4acb762f2fd5531d3a1b34d925a21b7"
    lines: "102-105"
    symbol: "p521_ge_impl_neg p521_fe_normalize_weak call site"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/group_impl.h#L102-L105"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/ecmult_impl.h"
    blob: "013586ad1456fa80b01f699955f872480ee61c04"
    lines: "262-270"
    symbol: "p521_coz_dblu_ge p521_fe_normalize_weak call sites"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/ecmult_impl.h#L262-L270"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/README.md"
    blob: "7a31248104e815790ffd60f8a6753c8530e94a42"
    lines: "65-72"
    symbol: "Constant-time secret paths"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/README.md#L65-L72"
links:
  - type: "about"
    target: "IMP-ext-libsecp521r1"
  - type: "about"
    target: "COD-ext-libsecp521r1-field-safegcd"
  - type: "cites"
    target: "FND-284163"
    note: "Merged msp430-elf-gcc 9.3.1 finding on 9x58 normalize_weak and gej_neg; different compiler."
  - type: "cites"
    target: "FND-288549"
    note: "Merged or1k-elf-gcc 13.2.0 finding on 9x58 normalize_weak carry branches; different compiler and target."
  - type: "cites"
    target: "FND-353323"
    note: "Merged clang-18 18.1.3 MSP430 9x58 p521_fe_impl_normalize finding; same compiler, target and width, different function."
  - type: "cites"
    target: "FND-275867"
    note: "Merged msp430-elf-gcc 9.3.1 9x58 normalizes_to_zero finding; different compiler and function."
  - type: "cites"
    target: "FND-352915"
    note: "Merged clang-18 18.1.3 MSP430 9x58 p521_fe_impl_half finding; same compiler, target and width, different function."
  - type: "cites"
    target: "FND-306732"
    note: "Merged clang-18 MSP430 9x58 p521_fe_impl_cmov finding; same compiler, target and width, different function."
follow_ups:
  - title: "Does clang 19.1.7 msp430 9x58 weak normalization emit nine jeq?"
    question: "On 16-bit MSP430, does a forced 9x58 struct build with clang 19.1.7 turn normalize_weak's weak fold chain into secret-dependent jeq sites, or stay branchless like x86-64?"
    why: "FND-284163 is msp430-elf-gcc 9.3.1 and FND-288549 is or1k-elf-gcc 13.2.0 on the same function; FND-171169 uses Clang 19.1.7 for MSP430 but on 21x25 mul/sqr only, and GRV-193669 left clang msp430 normalize_weak unmeasured. No record gives the clang 19.1.7 MSP430 9x58 normalize_weak lowering, and clang 19 is not installed on this host."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-field-safegcd"]
    severity_guess: low
  - title: "clang-18.1.3 msp430 9x58 sub_unchecked: secret borrow branches?"
    question: "On 16-bit MSP430 with clang-18.1.3, does the forced 9x58 struct build lower sub_unchecked's immediate-m subtraction into secret borrow branches, or is it branchless like x86-64?"
    why: "FND-286344 reports 9x58 p521_fe_impl_sub_unchecked borrow branches for msp430-elf-gcc 9.3.1.11, and sibling clang-18 findings cover add, negate_unchecked, half, normalize and equal but not sub_unchecked; no record gives the clang-18 18.1.3 MSP430 9x58 sub_unchecked lowering."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-field-safegcd"]
    severity_guess: low
---

# clang-18 18.1.3 --target=msp430 lowers 9x58 p521_fe_impl_normalize_weak fold carries to 9 jeq

## What the text says

p521_fe_impl_normalize_weak (p521/src/field_9x58_impl.h:84-101) computes
x = t8 >> 57, masks t8 with P521_FE_TOPM (0x01ffffffffffffffULL at
field_9x58.h:14, 57 bits) and carries t0 += x and ti += (t{i-1} >> 58) at
lines 89-97 with bare uint64 additions; the C source has no branch.

## The issue

On 16-bit MSP430 with clang-18 18.1.3 and -DUSE_FORCE_WIDEMUL_INT128_STRUCT,
each of those additions lowers to a 16-bit add followed by tst and jeq on the
16-bit sum. The wrapper has 9 such jeq branches at every level -O1..-Oz, one at
each of lines 89-97, and the branch direction depends on whether the secret
16-bit sum is zero. The default 21x25 backend has only loop branches at
field_21x25_impl.h:76; gcc-13 and clang-18 x86-64 emit none.

## Does it matter

p521_fe_normalize_weak is called on secret-derived points and coordinates
(group_impl.h:102-105,278-288; ecmult_impl.h:266-267,279,282,285,290,292,310,
319,325). An observer of timing, instruction path or power learns whether those
16-bit sums are zero; the computed field element is unchanged.

## What would fix it

Compute the carries with branchless masks, use a backend/compiler combination
that stays branchless, or add a compiler barrier; or document that this build
is not constant-time.

## Words I introduce

- 9x58 and 21x25: the two Mersenne field backends; 9x58 uses nine uint64 limbs
  and requires -DUSE_FORCE_WIDEMUL_INT128_STRUCT on 16-bit targets.
- tst/jeq: MSP430 test-for-zero and branch-if-equal on a 16-bit register.
- weak normalization: reducing n[8] to 57 bits and folding the top bits into
  n[0] without the final conditional subtraction of p.

## Prior art and differences

FND-284163 (merged) reports msp430-elf-gcc 9.3.1 on the same 9x58 function and
p521_gej_neg; FND-288549 (merged) reports or1k-elf-gcc 13.2.0 on 9x58
normalize_weak. FND-353323 (merged) is clang-18 18.1.3 MSP430 9x58 normalize,
a different function, and its open follow-up asks about normalize_weak and
normalizes_to_zero for clang-18; this record answers that cell for
normalize_weak. GRV-193669 recorded clang MSP430 normalize_weak as unmeasured
because no Clang was on the host. No cited record covers clang-18 18.1.3
--target=msp430 9x58 normalize_weak.
