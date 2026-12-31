---
id: "FND-295490"
type: "finding"
title: "sh-elf-gcc 13.2.0 lowers the p521_scalar_is_one equality to a secret tst and bf branch"
summary: "In libsecp521r1 at 5576d1da, sh-elf-gcc 13.2.0 -m2a and -m4 lower p521_scalar_is_one (scalar_impl.h:496-503) to tst plus bf on the accumulated limb OR at -O1, -O2, -O3 and -Os (2/2/1/2 body branches; the -O3 branch is the secret one); gcc-13 and clang-18 x86-64 are branchless here."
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
task: "TASK-103178"
lease: "LSE-339419"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: >-
  Fits the low row of policy/severity.yaml: a concrete constant-time deviation
  with no path to a wrong result. p521/README.md:65-71 lists constant-time
  scalar arithmetic among the secret paths and the pin carries
  constant_time_claim: true. p521_scalar_is_one (scalar_impl.h:496-503) sets
  acc = a->d[0] ^ 1ULL at line 500, ORs a->d[1..8] into acc at line 501 and
  returns acc == 0 at line 502, with no branch, && or || in the C source. On
  sh-elf-gcc 13.2.0 with -m2a and -m4 the acc == 0 equality lowers to a tst
  plus bf (bf.s) branch on the accumulated secret OR at -O1, -O2, -O3 and -Os,
  so the branch outcome reveals whether the limb OR is zero. In the pinned tree
  p521_scalar_is_one is called only from tests (tests.c:291, 311, 313, 379 and
  tests_exhaustive_order_impl.h:86, 102) and declared in scalar.h:43, so the
  deviation is in the scalar comparison helper itself with defence-in-depth
  impact; values and results are unchanged. Kept low following the merged
  avr-gcc 7.3.0 finding FND-290867 and the or1k-elf-gcc 13.2.0 finding
  FND-294359 for the same helper.
claim: >-
  In rbitcoin-org/libsecp521r1 at PIN-EXT-ext-libsecp521r1 commit
  5576d1da62415864b2046e0e208ad63f89d95258 (constant_time_claim: true),
  p521_scalar_is_one (p521/src/scalar_impl.h:496-503) declares uint64_t acc,
  sets acc = a->d[0] ^ 1ULL at line 500, ORs a->d[1..8] into acc in the loop at
  line 501 and returns acc == 0 at line 502; p521_scalar is 9 x uint64_t
  (scalar.h:17-20) and the C source has no &&, ||, early return or other
  branch. Compiled with sh-elf-gcc (GCC) 13.2.0 for SH-2A (-m2a) and SH-4
  (-m4) at -O1, -O2, -O3 and -Os (compile-only -S, VERIFY off, default 21x25
  backend on the 32-bit target), a one-wrapper probe calling p521_scalar_is_one
  has 2, 2, 1 and 2 conditional branches in its body with -m2a and the same
  2, 2, 1 and 2 with -m4. At -O1, -O2 and -Os one branch is the public pointer
  loop latch dt r6 (or dt r1 at -Os); bf.s .L2 (bf/s .L2 with -m4), and the
  other is the secret equality test tst r7,r7; bf .L4 on the accumulated OR of
  the upper 32-bit halves in r7. At -O3 the loop is unrolled and the single
  remaining branch is that secret test (tst r2,r2; bf.s .L2 in -m2a, bf .L2 in
  -m4). When the high-word OR is nonzero the branch is taken with T = 0 and
  movt r0 returns 0; when it is zero the fall-through tests the low-word OR
  branchlessly with tst r1,r1 (tst r3,r3 at -O3) before movt r0. A
  -DUSE_FORCE_WIDEMUL_INT128_STRUCT -O2 build (9x58) has the same 2 branches
  (latch plus tst r7,r7; bf .L4) with -m2a and -m4. Controls with the same
  probe: gcc-13 13.3.0 x86-64 -O2 has 1 branch, the public pointer loop latch
  (cmpq %rdi, %rax; jne .L2), with branchless testq %rdx, %rdx; sete %al;
  clang-18 18.1.3 x86-64 -O2 has 0 branches (SSE2 por reduction then sete);
  sh4-linux-gnu-gcc 13.3.0 has 2/2/1/2 branches with the same secret tst/bf
  shape; or1k-elf-gcc 13.2.0 has 2/2/1/2 with a secret l.sfeq plus l.bf (open
  FND-294359); avr-gcc 7.3.0 has 2/2/1/2 with call __cmpdi2_s8 plus breq
  (merged FND-290867). This differs from the source-level null GRV-078895,
  which does not inspect compiler lowering.
targets:
  - "IMP-ext-libsecp521r1"
  - "COD-ext-libsecp521r1-scalar-group-ecmult"
assumptions:
  - "Target is an SH-2A or SH-4 processor compiled with sh-elf-gcc 13.2.0 at -O1, -O2, -O3 or -Os, VERIFY off, with the default 21x25 field backend selected on the 32-bit target."
  - "All source inspection is read-only at commit 5576d1da62415864b2046e0e208ad63f89d95258; the compiler was invoked compile-only (-S) on unmodified headers with a declarative-only freestanding libc header shim, and no upstream test, script or binary was linked or executed."
  - "An observer able to measure timing, instruction count, branch predictor state or power during a call of p521_scalar_is_one learns whether the accumulated limb OR is zero; returned values and results are unchanged."
evidence: >-
  Compile-only assembly audit of unmodified rbitcoin-org/libsecp521r1 at
  commit 5576d1da62415864b2046e0e208ad63f89d95258. git blob hashes matched the
  pinned manifest: p521/src/scalar_impl.h
  8278df4baf268279963cdadd4825db7f699ccb2d, p521/src/scalar.h
  164c97e260fc3186ec65b413963686a74d06971b, p521/src/p521_impl.h
  96863a2cd061c76388cd4fe181b1edc6cbefa648, p521/README.md
  7a31248104e815790ffd60f8a6753c8530e94a42, src/util.h
  3a8797debe09271ebc3a9519e16d6a8fba2d48c3. The wrapper probe includes
  unmodified field.h, field_impl.h, scalar.h, scalar_impl.h, group.h and
  group_impl.h with VERIFY off. sh-elf-gcc 13.2.0 -m2a/-m4 -S: f_sione
  (p521_scalar_is_one) has 2/2/1/2 branches at -O1/-O2/-O3/-Os for both CPUs,
  with one secret tst r7,r7; bf .L4 at -O1/-O2/-Os (tst r6,r6 at -m2a -Os) and
  one secret tst r2,r2; bf.s .L2 at -O3; -DUSE_FORCE_WIDEMUL_INT128_STRUCT -O2
  gives 2 with the same secret test. Controls: gcc-13 13.3.0 -O2 has 1 public
  loop latch and testq/sete; clang-18 18.1.3 -O2 has 0 branches; sh4-linux-gnu
  -gcc 13.3.0 has 2/2/1/2 with the same secret test; or1k-elf-gcc 13.2.0
  2/2/1/2 with l.sfeq/l.bf; avr-gcc 7.3.0 2/2/1/2 with __cmpdi2_s8/breq.
  Evidence file findings/FND-295490/evidence/sh-13.2.0-scalar_is_one.txt
  records commands, versions, the branch table, verbatim -m2a and -m4 bodies
  at -O1/-O2/-O3/-Os, the 9x58 build and the gcc-13/clang-18/or1k/avr controls.
evidence_receipts:
  - claim: "p521_scalar_is_one (scalar_impl.h:496-503) sets acc = a->d[0] ^ 1ULL at L500, ORs a->d[1..8] into acc at L501 and returns acc == 0 at L502; the C source has no branch or short-circuit."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned header at commit 5576d1da."
  - claim: "sh-elf-gcc 13.2.0 -m2a and -m4 give 2/2/1/2 branches at -O1/-O2/-O3/-Os, one secret tst r7,r7; bf .L4 (tst r6,r6 at -m2a -Os) or tst r2,r2; bf.s .L2 at -O3; 9x58 at -O2 gives 2; gcc-13 has 1 loop latch with testq/sete and clang-18 0 branches."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Compile-only assembly (-S) of unmodified headers through one wrapper probe; no execution, simulation or dynamic branch count."
    evidence_path: "findings/FND-295490/evidence/sh-13.2.0-scalar_is_one.txt"
  - claim: "p521_scalar is 9 x uint64_t and p521_scalar_is_one is declared at scalar.h:43."
    pin_index: 1
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned header lines."
  - claim: "p521_scalar_is_zero (scalar_impl.h:486-494) folds the OR into acc32 before comparing, unlike p521_scalar_is_one."
    pin_index: 2
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned header lines."
  - claim: "p521/README.md:65-71 lists constant-time scalar arithmetic among the constant-time secret paths."
    pin_index: 3
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned README lines."
finder_confidence: 0.93
prior_art: "Checked merged records on main with MCP search on sh-elf p521_scalar_is_one branch and p521_scalar_is_one sh-elf-gcc 13.2.0; gh pr list --state all for 'scalar_is_one', 'is_one in:title' and 'sh-elf in:title'; the lane drafts and w1652/w1655/w1662 progress notes; and duplicate_check on the finding title and both follow-up titles (all duplicate: false; nearest FND-172249 0.33, LEAD-auto-GRV-089018-1 0.39, LEAD-auto-GRV-137918-2 0.54). FND-290867 (merged, avr-gcc 7.3.0) reports p521_scalar_is_one and carries sh-elf-gcc 13.2.0 -m2a/-m4 as a control row 2/2/1/2 '(tst plus bf)' without analyzing its branches; FND-294359 (open PR 218537, or1k-elf-gcc 13.2.0) lists sh-elf as a control with '1 public dt/bf.s loop branch and test tst/movt', which holds only at -O3's count and misses the secret bf at -O1/-O2/-Os; this record is the first that names sh-elf-gcc 13.2.0 p521_scalar_is_one as its own target, the same control-row-to-own-finding step as FND-294986 (open PR 218909) and FND-295354 (open PR 219127), both following the merged or1k/avr target. FND-150889 and FND-174320 cover avr-gcc 14.x scalar_is_zero/negate; GRV-078895 and GRV-149503 answer the source-level constant-time question and leave compiler lowering uninspected."
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar_impl.h"
    blob: "8278df4baf268279963cdadd4825db7f699ccb2d"
    lines: "496-503"
    symbol: "p521_scalar_is_one"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar_impl.h#L496-L503"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar.h"
    blob: "164c97e260fc3186ec65b413963686a74d06971b"
    lines: "42-44"
    symbol: "p521_scalar_is_one declaration at L43"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar.h#L42-L44"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar_impl.h"
    blob: "8278df4baf268279963cdadd4825db7f699ccb2d"
    lines: "486-494"
    symbol: "p521_scalar_is_zero contrast at L486-494"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar_impl.h#L486-L494"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/README.md"
    blob: "7a31248104e815790ffd60f8a6753c8530e94a42"
    lines: "65-71"
    symbol: "Constant-time secret paths"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/README.md#L65-L71"
links:
  - type: "about"
    target: "IMP-ext-libsecp521r1"
  - type: "about"
    target: "COD-ext-libsecp521r1-scalar-group-ecmult"
  - type: "cites"
    target: "GRV-078895"
    note: "Merged source-level null result that p521_scalar_is_one ORs all 9 limbs in constant time; codegen is not inspected there."
  - type: "cites"
    target: "GRV-149503"
    note: "Merged source-level null result on the constant-time scalar zero check and cmov; compiler lowering is not inspected there."
follow_ups:
  - title: "Does clang-18 --target=avr lower the p521_scalar_is_one equality test to a secret branch?"
    question: "With clang-18 18.1.3 --target=avr -mmcu=atmega2560 at -O1, -O2, -O3 and -Os (VERIFY off, EXHAUSTIVE_TEST_ORDER off), does p521_scalar_is_one (p521/src/scalar_impl.h:496-503) lower its acc == 0 return to a conditional branch on the accumulated limb OR, or compute it branchlessly?"
    why: "Merged FND-290867 reports avr-gcc 7.3.0 calling __cmpdi2_s8 plus breq and FND-294359 reports or1k-elf-gcc 13.2.0; the installed clang-18 AVR backend is a different compiler and no record reports its lowering of the p521_scalar_is_one equality."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-scalar-group-ecmult"]
    severity_guess: low
  - title: "Does sh-elf-gcc 13.2.0 fold the p521_scalar_is_zero acc32 halves with a branchless test or a secret bf?"
    question: "With sh-elf-gcc 13.2.0 -m2a and -m4 at -O1, -O2, -O3 and -Os (VERIFY off, default 21x25 backend), does the acc32 fold of p521_scalar_is_zero (p521/src/scalar_impl.h:486-494), (uint32_t)acc | (uint32_t)(acc >> 32) == 0, compile to a branchless test or to a tst plus conditional branch on the folded value, and how many body branches remain at each level?"
    why: "No merged record names sh-elf-gcc 13.2.0 p521_scalar_is_zero as its own target (FND-150889 is avr-gcc 14.x and clang, FND-293825 is or1k-elf-gcc 13.2.0) and the sibling p521_scalar_is_one build on this compiler branches on the accumulated OR, so the acc32 fold of the sibling helper is untested."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-scalar-group-ecmult"]
    severity_guess: low
---

# sh-elf-gcc 13.2.0 lowers the p521_scalar_is_one equality to a secret tst and bf branch

## What the text says

p521_scalar_is_one (p521/src/scalar_impl.h lines 496-503) sets acc = a->d[0] ^ 1ULL at line 500, ORs a->d[1..8] into acc at line 501 and returns acc == 0 at line 502. The scalar is nine 64-bit words (scalar.h lines 17-20) and the C source has no short-circuit or branch. The task asks whether all nine limbs are inspected in constant time; the source does, and the defect is in the compiler lowering.

## The issue

sh-elf-gcc 13.2.0 on -m2a and -m4 lowers line 502 to a conditional branch on the accumulated limb OR at every level. The wrapper has 2, 2, 1 and 2 branches at -O1..-Os with both CPU options: at -O1/-O2/-Os one is the public loop latch (dt r6, or dt r1 at -Os; bf.s .L2) and one is the secret test tst r7,r7; bf .L4. At -O3 the loop is unrolled and the only branch is tst r2,r2; bf.s .L2 on the high-word OR; a nonzero OR branches with T = 0 and movt r0 returns 0, while a zero OR falls through to a branchless tst of the low-word OR. The 9x58 -O2 build has the same 2 branches. gcc-13 and clang-18 x86-64 are branchless.

## Does it matter

The helper is declared at scalar.h line 43 and called only from tests at this commit, so the impact is defence-in-depth; returned values are unchanged.

## What would fix it

Compute the equality branchlessly, for example a subtract-and-mask whose borrow or sign bit is copied without a branch, or avoid the bf on the accumulator.

## Words I introduce

- bf / bf.s / bf/s: SuperH conditional branch on the T bit (delayed forms).
- tst: sets T from the bitwise AND of the operands; movt rN copies T into rN.
- dt: decrement-and-test on a loop counter; sets T when the counter reaches zero.
- -m2a / -m4: sh-elf-gcc CPU selections for SH-2A and SH-4.
- 21x25 / 9x58: the uint64 Mersenne and uint128 struct field backends; the 32-bit sh-elf target defaults to 21x25.

## Prior art and differences

FND-290867 (merged, avr-gcc 7.3.0) reports p521_scalar_is_one with sh-elf-gcc 13.2.0 as a control row 2/2/1/2 "(tst plus bf)" and does not analyze the branch. FND-294359 (open PR 218537, or1k-elf-gcc 13.2.0) lists sh-elf as a control with "1 public dt/bf.s loop branch and test tst/movt", which describes only the -O3 build; the -O1/-O2/-Os builds have the secret bf on r7. FND-294986 and FND-295354 are the same control-row-to-own-finding step for fe_impl_is_zero. GRV-078895 and GRV-149503 answer the source-level question and leave compiler lowering uninspected.

## Scope and method

Compile-only assembly audit of unmodified rbitcoin-org/libsecp521r1 at commit 5576d1da62415864b2046e0e208ad63f89d95258; nothing was linked or executed. The evidence file findings/FND-295490/evidence/sh-13.2.0-scalar_is_one.txt records commands, compiler versions, the branch table, verbatim -m2a and -m4 bodies at -O1/-O2/-O3/-Os, the 9x58 build and the gcc-13, clang-18, or1k and avr controls. The task pin is the whole-repository PIN-EXT-ext-libsecp521r1; the function is p521/src/scalar_impl.h:496-503 at that commit.
