---
id: "FND-354305"
type: "finding"
title: "msp430 clang-18 9x58: p521_fe_impl_normalize_weak limb folds become nine secret branches"
summary: "At 5576d1da, clang-18 18.1.3 --target=msp430 with -DUSE_FORCE_WIDEMUL_INT128_STRUCT lowers 9x58 p521_fe_impl_normalize_weak (field_9x58_impl.h:84-101) to nine tst; jeq branches at lines 89-97 at -O1..-Oz; 21x25 has only loop latches; x86-64 gcc-13/clang-18 branchless."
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
task: "TASK-109973"
lease: "LSE-405389"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: >-
  Fits the low row of policy/severity.yaml: a concrete constant-time deviation
  with no path to a wrong result. p521/README.md:65-72 lists the 9x58 and 21x25
  Mersenne fields among the constant-time secret paths and the pin carries
  constant_time_claim: true. p521_fe_normalize_weak is called on group
  coordinates in p521/src/group_impl.h (lines 104, 250, 284, 359, 361) and on
  points in p521/src/ecmult_impl.h (lines 266-267, 279-292, 310-325, 376-377),
  and p521_gej_impl_neg (group_impl.h:437-443) calls it on y before negating.
  On 16-bit MSP430 with clang-18 18.1.3 in the forced 9x58 build
  (-DUSE_FORCE_WIDEMUL_INT128_STRUCT, src/util.h:315-318) the bare uint64
  additions at field_9x58_impl.h:89-97 lower to 16-bit add; tst; jeq branches
  whose direction depends on the secret limb word and carry. Computed field
  elements are unchanged, so the impact is a reduced security margin; kept low
  following merged 9x58 normalization findings FND-284163 (msp430-elf-gcc) and
  FND-353323 (clang-18 msp430 normalize).
claim: >-
  In rbitcoin-org/libsecp521r1 at PIN-EXT-ext-libsecp521r1 commit
  5576d1da62415864b2046e0e208ad63f89d95258 (constant_time_claim: true),
  p521_fe_impl_normalize_weak (p521/src/field_9x58_impl.h:84-101) folds bits
  above 521 and carries with bare uint64 additions at lines 89-97 (t0 += x;
  then t1 += (t0 >> 58) ... t8 += (t7 >> 58)) and writes the nine limbs back
  at lines 99-100; the C source has no loop and no branch. Compiled with Ubuntu
  clang 18.1.3 (1ubuntu1), --target=msp430 (compile-only -S, VERIFY off,
  EXHAUSTIVE_TEST_ORDER off, 16-bit int, declarative-only freestanding header
  shim) with -DUSE_FORCE_WIDEMUL_INT128_STRUCT, a wrapper void
  w1857_fe_normalize_weak(p521_fe *r) { p521_fe_normalize_weak(r); } over the
  unmodified header has nine conditional branches at every tested level -O1,
  -O2, -O3, -Os and -Oz, one at each of lines 89, 90, 91, 92, 93, 94, 95, 96
  and 97. Each is the compiler lowering of a 64-bit addition on the 16-bit
  target: for example line 89 is add 2(r12), r10; tst r10; jeq .LBB0_2, and
  the other sites are the same add; tst; jeq sequence on the low 16-bit word
  of the secret limb plus the incoming carry, so the branch direction depends
  on whether that 16-bit sum is zero. With the default 21x25 backend the same
  probe has only the loop-latch jne at field_21x25_impl.h:76 at -O1..-Os (and
  three loop branches at lines 73, 76, 80 at -Oz); at -O2, gcc-13 13.3.0 and
  clang-18 x86-64 have zero branches in the wrapper for both widths.
targets:
  - "IMP-ext-libsecp521r1"
  - "COD-ext-libsecp521r1-field-safegcd"
assumptions:
  - "Target is a 16-bit MSP430 processor compiled with clang-18 18.1.3 (--target=msp430) at -O1, -O2, -O3, -Os or -Oz, VERIFY off, EXHAUSTIVE_TEST_ORDER off, with -DUSE_FORCE_WIDEMUL_INT128_STRUCT selecting the 9x58 backend; the default build selects 21x25."
  - "All source inspection is read-only at commit 5576d1da62415864b2046e0e208ad63f89d95258; the compiler was invoked compile-only (-S) on unmodified headers with a declarative-only freestanding libc header shim, and no upstream test, script or binary was linked or executed."
  - "An observer able to measure timing, instruction count, branch predictor state or power during p521_fe_impl_normalize_weak learns whether each 16-bit addition of a secret limb word and an incoming carry wrapped to zero; the computed field element is unchanged."
evidence: >-
  Compile-only assembly audit of unmodified rbitcoin-org/libsecp521r1 at
  commit 5576d1da62415864b2046e0e208ad63f89d95258. git hash-object matched the
  pinned manifest: p521/src/field_9x58_impl.h
  9add48b40288726187fb58d64249f0a3587b246b, p521/src/field_21x25_impl.h
  0ba766e7357c1d18aebd5e841677ca7de5f9924e, p521/src/field_impl.h
  9f6f1c1bad342f4ead756bc1c4dcf19c797b9d46,
  p521/src/group_impl.h e4879a33d4acb762f2fd5531d3a1b34d925a21b7,
  p521/src/ecmult_impl.h 013586ad1456fa80b01f699955f872480ee61c04 and
  p521/README.md 7a31248104e815790ffd60f8a6753c8530e94a42. clang-18 18.1.3
  --target=msp430 -S -DUSE_FORCE_WIDEMUL_INT128_STRUCT: the
  w1857_fe_normalize_weak wrapper has nine branches at lines 89-97 at
  -O1..-Oz; the 21x25 default has only loop latches at field_21x25_impl.h:76.
  Evidence file
  findings/FND-354305/evidence/clang-18-msp430-9x58-normalize-weak.txt records
  commands, compiler versions, the per-level and per-backend branch table,
  verbatim -O2 9x58 and 21x25 wrapper excerpts and the controls.
evidence_receipts:
  - claim: "p521_fe_impl_normalize_weak (field_9x58_impl.h:84-101) performs bare uint64 additions at lines 89-97 and writes the limbs at lines 99-100; the C source has no loop and no branch."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned field_9x58_impl.h header."
  - claim: "clang-18 18.1.3 --target=msp430 with -DUSE_FORCE_WIDEMUL_INT128_STRUCT emits nine tst; jeq branches in the wrapper at lines 89-97 at -O1..-Oz; the 21x25 default has only loop latches; gcc-13 and clang-18 x86-64 have zero branches."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Compile-only assembly (-S) of unmodified headers through one wrapper probe; no execution, simulation or dynamic branch count was made."
    evidence_path: "findings/FND-354305/evidence/clang-18-msp430-9x58-normalize-weak.txt"
  - claim: "p521_fe_normalize_weak is called on group coordinates at group_impl.h lines 104, 250, 284, 359 and 361, and on points at ecmult_impl.h lines 266-267, 279-292, 310-325 and 376-377."
    pin_index: 4
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned call sites; whether each caller's input is secret at the call site is not independently established here."
  - claim: "p521/README.md:65-72 lists the 9x58 and 21x25 Mersenne fields and constant-time secret paths, and the pin carries constant_time_claim: true."
    pin_index: 3
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned README and manifest."
finder_confidence: 0.9
prior_art: "Checked merged records on main and open PRs with MCP search on clang msp430 normalize_weak 9x58 secret branches and p521_fe_impl_normalize_weak; gh pr list --state all for 'clang-18 msp430 normalize_weak', 'msp430 normalize_weak', 'msp430 9x58 clang-18' and 'msp430 to_storage'; the state-dir packets and wNNN progress notes; and duplicate_check on the finding title and both follow-up titles. FND-353323 (merged, clang-18 18.1.3 MSP430 9x58) covers p521_fe_impl_normalize at field_9x58_impl.h:50-58 and 67-75 only, and its follow-up LEAD-auto-FND-353323-2 asks whether normalize_weak and normalizes_to_zero lower the same way; FND-353466 (merged, clang-18 MSP430) covers p521_fe_equal and the normalizes_to_zero fold at lines 145-153; FND-284163 (merged, msp430-elf-gcc 9.3.1) covers 9x58 normalize_weak and p521_gej_neg on GCC, not clang; FND-170289 (merged, clang 19.1.7 MSP430) and FND-171169 (merged, clang 19.1.7 MSP430) cover scalar carry/borrow helpers and mul/sqr inner kernels; FND-352915, FND-353209, FND-353313 and FND-352923 are clang-18 MSP430 9x58 half, add, negate_unchecked and cond_negate; GRV-193669 records clang MSP430 9x58 normalize_weak as unmeasured on a host without Clang. None reports clang-18 18.1.3 --target=msp430 9x58 p521_fe_impl_normalize_weak lowering."
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/field_9x58_impl.h"
    blob: "9add48b40288726187fb58d64249f0a3587b246b"
    lines: "84-101"
    symbol: "p521_fe_impl_normalize_weak"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h#L84-L101"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/field_21x25_impl.h"
    blob: "0ba766e7357c1d18aebd5e841677ca7de5f9924e"
    lines: "70-82"
    symbol: "p521_fe_impl_normalize_weak 21x25 control"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_21x25_impl.h#L70-L82"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/field_impl.h"
    blob: "9f6f1c1bad342f4ead756bc1c4dcf19c797b9d46"
    lines: "95-101"
    symbol: "p521_fe_impl_normalize_weak declaration and p521_fe_normalize_weak wrapper"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_impl.h#L95-L101"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/README.md"
    blob: "7a31248104e815790ffd60f8a6753c8530e94a42"
    lines: "65-72"
    symbol: "Constant-time secret paths"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/README.md#L65-L72"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/group_impl.h"
    blob: "e4879a33d4acb762f2fd5531d3a1b34d925a21b7"
    lines: "102-106"
    symbol: "p521_ge_impl_neg calls p521_fe_normalize_weak at line 104"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/group_impl.h#L102-L106"
links:
  - type: "about"
    target: "IMP-ext-libsecp521r1"
  - type: "about"
    target: "COD-ext-libsecp521r1-field-safegcd"
  - type: "cites"
    target: "FND-353323"
    note: "clang-18 18.1.3 MSP430 9x58 p521_fe_impl_normalize carries; sibling function, different lines."
  - type: "cites"
    target: "FND-284163"
    note: "msp430-elf-gcc 9.3.1 9x58 normalize_weak and gej_neg branches; different compiler."
  - type: "cites"
    target: "FND-353466"
    note: "clang-18 MSP430 p521_fe_equal and the normalizes_to_zero fold at lines 145-153; different function."
  - type: "cites"
    target: "FND-170289"
    note: "Clang 19.1.7 MSP430 p521_u64_addc/add3/subb and p521_mul64 lowering; scalar helpers, not this field function."
  - type: "cites"
    target: "GRV-193669"
    note: "null result that clang MSP430 9x58 normalize_weak/gej_neg was unmeasured on a host without Clang."
follow_ups:
  - title: "Does clang-22.1.8 msp430 emit nine secret branches in the 9x58 normalize_weak fold chain?"
    question: "Does clang 22.1.8 on msp430 still turn the weak normalization's 64-bit limb adds into nine conditional branches?"
    why: "FND-353323's own follow-ups ask about clang 22 and about normalize_weak separately; no record gives the clang 22 MSP430 9x58 normalize_weak lowering, and clang 22 is not installed on this host."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-field-safegcd"]
    severity_guess: low
  - title: "Does clang-18 18.1.3 --target=sparc lower 9x58 p521_fe_impl_normalize_weak to secret branches?"
    question: "Does the SPARC V8 clang-18 build of the same 9x58 weak normalization emit conditional branches on limb words?"
    why: "Sibling clang-18 SPARC findings (FND-352877 is_zero, FND-353347 is_high) show secret branches on 32-bit SPARC targets; the 9x58 field normalize_weak fold has not been measured on SPARC."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-field-safegcd"]
    severity_guess: low
---

# msp430 clang-18 9x58: p521_fe_impl_normalize_weak limb folds become nine secret branches

## What the text says

p521_fe_impl_normalize_weak (p521/src/field_9x58_impl.h:84-101) folds bits
above 521 into limb 0 at line 89 (t0 += x) and propagates carries through
lines 90-97 with bare uint64 additions (t1 += (t0 >> 58), ..., t8 += (t7 >>
58)), masking each source limb with P521_FE_M. The C source has no loop and no
branch in this backend, and lines 99-100 write the nine limbs back.

## The issue

With clang 18.1.3 --target=msp430 in the forced 9x58 build, each of those
64-bit additions is lowered to a 16-bit add followed by tst and jeq on the
16-bit sum. There are nine such branches in the function at every tested
level, one at each of lines 89-97, and the branch direction depends on whether
the secret 16-bit sum is zero.

## Does it matter

p521_fe_normalize_weak is called from p521/src/group_impl.h (lines 104, 250,
284, 359, 361), p521/src/ecmult_impl.h (lines 266-267, 279-292, 310-325,
376-377) and p521_gej_impl_neg (group_impl.h:436-443). Merged records report the same 9x58 lowering on this header. An
observer of timing, instruction path or power learns whether those 16-bit
sums are zero; the computed field element is unchanged.

## What would fix it

Avoid the compiler's 16-bit add; tst; jeq carry idiom for these additions, for
example by computing the carries with a branchless mask, using the 21x25
backend, or adding a compiler barrier; or document that this build is not
constant-time.

## Words I introduce

- 9x58 and 21x25: the two Mersenne field backends; 9x58 uses nine uint64 limbs
  and requires -DUSE_FORCE_WIDEMUL_INT128_STRUCT on 16-bit targets.
- tst/jeq: MSP430 test-for-zero and branch-if-equal on a 16-bit register.
- fold: replacing bits at or above 521 by adding them back at bit 0, since
  2^521 is 1 modulo the field prime.

## Prior art and differences

FND-353323 reports clang-18 18.1.3 msp430 9x58 p521_fe_impl_normalize at lines
50-58 and 67-75; this record is the separate p521_fe_impl_normalize_weak at
lines 89-97, which has two fewer fold passes and no final reduction bit.
FND-353466 reports clang-18 msp430 p521_fe_equal and the normalizes_to_zero
fold at lines 145-153. FND-284163 reports 9x58 normalize_weak and gej_neg on
msp430-elf-gcc 9.3.1. None reports clang-18 --target=msp430 9x58
p521_fe_impl_normalize_weak.

## Scope and method

Compile-only assembly audit of unmodified rbitcoin-org/libsecp521r1 at commit
5576d1da62415864b2046e0e208ad63f89d95258; nothing was linked or executed.
Wrapper void w1857_fe_normalize_weak(p521_fe *r) calls p521_fe_normalize_weak
over the unmodified pinned header with VERIFY off, EXHAUSTIVE_TEST_ORDER off,
-g1, compile-only (-S), 16-bit int.

| clang-18 18.1.3 --target=msp430 | -O1 | -O2 | -O3 | -Os | -Oz |
| --- | --- | --- | --- | --- | --- |
| 9x58 forced, branches in wrapper | 9 | 9 | 9 | 9 | 9 |
| 9x58, branches at lines 89-97 | 9 | 9 | 9 | 9 | 9 |
| 21x25 default, wrapper branches | 1 loop | 1 loop | 1 loop | 1 loop | 3 |

All 9x58 branches are add; tst; jeq on the low 16-bit word, for example line
89: add 2(r12), r10; tst r10; jeq .LBB0_2. The 21x25 branches are the loop
latch at field_21x25_impl.h:76. Controls with the same probe at -O2 for both
widths: gcc-13 13.3.0 and clang-18 x86-64 have 0 branches in the wrapper. The
evidence file
findings/FND-354305/evidence/clang-18-msp430-9x58-normalize-weak.txt records
commands, compiler versions, the branch table, verbatim excerpts and
controls. Only static -S listings were inspected; no dynamic branch count or
timing was measured.
