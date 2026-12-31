---
id: "FND-353323"
type: "finding"
title: "clang-18 18.1.3 --target=msp430 lowers 9x58 p521_fe_impl_normalize carries to secret branches"
summary: "At 5576d1da, clang-18 18.1.3 --target=msp430 with -DUSE_FORCE_WIDEMUL_INT128_STRUCT lowers 9x58 p521_fe_impl_normalize (field_9x58_impl.h:43-82) to 18 tst; jeq branches at lines 50-58 and 67-75 at -O1..-Oz; 21x25 has only loop latches; x86-64 gcc-13/clang-18 branchless."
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
task: "TASK-109004"
lease: "LSE-404299"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: >-
  Fits the low row of policy/severity.yaml: a concrete constant-time deviation
  with no path to a wrong result. p521/README.md:65-72 lists the 9x58 and 21x25
  Mersenne fields and constant-time scalar arithmetic among the constant-time
  secret paths and the pin carries constant_time_claim: true. p521_fe_normalize
  is called on secret-derived points at p521/src/modules/schnorrsig/main_impl.h:319-322
  on check_T and T after constant-time multiplication of secret t, and at
  p521/src/modules/silentpayments/main_impl.h:81-82; ECDSA signing also calls it
  (ecdsa_impl.h:193-194, not listed in the pin path manifest). On 16-bit MSP430 with clang-18 18.1.3 in the forced 9x58 build the
  bare uint64 additions at field_9x58_impl.h:50-58 and 67-75 lower to 16-bit
  add; tst; jeq branches whose direction depends on the secret limb word and
  carry. Computed field elements are unchanged, so the impact is a reduced
  security margin; kept low following merged 9x58 normalization findings
  FND-284163 and FND-275867 and the other-target clang normalize findings
  FND-297623 and FND-298264.
claim: >-
  In rbitcoin-org/libsecp521r1 at PIN-EXT-ext-libsecp521r1 commit
  5576d1da62415864b2046e0e208ad63f89d95258 (constant_time_claim: true),
  p521_fe_impl_normalize (p521/src/field_9x58_impl.h:43-82) folds bits above
  521 and carries with bare uint64 additions at lines 50-58 (t0 += x; then
  t1 += (t0 >> 58) ... t8 += (t7 >> 58)) and at lines 67-75 (t0 += x; then the
  same chain), forms the final reduction bit x at line 64, and writes the nine
  limbs back at lines 80-81; the C source has no loop and no branch. Compiled
  with Ubuntu clang 18.1.3 (1ubuntu1), --target=msp430-unknown-none-elf
  (compile-only -S, VERIFY off, EXHAUSTIVE_TEST_ORDER off, 16-bit int,
  declarative-only freestanding header shim) with
  -DUSE_FORCE_WIDEMUL_INT128_STRUCT, a wrapper void w1783_fe2_normalize(p521_fe
  *r) { p521_fe_impl_normalize(r); } over the unmodified header has 18
  conditional branches at every tested level -O1, -O2, -O3, -Os and -Oz: nine
  at lines 50,51,52,53,54,55,56,57,58 and nine at lines 67,68,69,70,71,72,73,74,75.
  Each is the compiler lowering of a 64-bit addition on the 16-bit target: for
  example line 50 is add 2(r12), r13; mov r13, 22(r1); tst r13; jeq .LBB0_2, and
  the other sites are the same add; tst; jeq sequence on the low 16-bit word of
  the secret limb plus the incoming carry, so the branch direction depends on
  whether that 16-bit sum is zero. At -O2 the wrapper has the same 18 branches
  at those lines; at -Oz the helper is out of line and the same 18 appear in
  p521_fe_impl_normalize. With the default 21x25 backend the same probe has only
  two loop-latch jne branches at field_21x25_impl.h lines 49 and 59 at
  -O1,-O2,-Os and no branch at -O3; with the same probe at -O2, gcc-13 13.3.0
  and clang-18 x86-64 have zero branches in the wrapper.
targets:
  - "IMP-ext-libsecp521r1"
  - "COD-ext-libsecp521r1-scalar-group-ecmult"
assumptions:
  - "Target is a 16-bit MSP430 processor compiled with clang-18 18.1.3 (--target=msp430-unknown-none-elf) at -O1, -O2, -O3, -Os or -Oz, VERIFY off, EXHAUSTIVE_TEST_ORDER off, with -DUSE_FORCE_WIDEMUL_INT128_STRUCT selecting the 9x58 backend; the default build selects 21x25."
  - "All source inspection is read-only at commit 5576d1da62415864b2046e0e208ad63f89d95258; the compiler was invoked compile-only (-S) on unmodified headers with a declarative-only freestanding libc header shim (prototypes for memcpy, memset, malloc, free, abort, printf, fprintf, stderr and a 16-bit-int stdint.h), and no upstream test, script or binary was linked or executed."
  - "An observer able to measure timing, instruction count, branch predictor state or power during p521_fe_impl_normalize learns whether each 16-bit addition of a secret limb word and an incoming carry wrapped to zero; the computed field element is unchanged."
evidence: >-
  Compile-only assembly audit of unmodified rbitcoin-org/libsecp521r1 at
  commit 5576d1da62415864b2046e0e208ad63f89d95258. git hash-object matched
  the pinned manifest: p521/src/field_9x58_impl.h
  9add48b40288726187fb58d64249f0a3587b246b, p521/src/field_21x25_impl.h
  0ba766e7357c1d18aebd5e841677ca7de5f9924e, p521/src/field_impl.h
  9f6f1c1bad342f4ead756bc1c4dcf19c797b9d46, p521/README.md
  7a31248104e815790ffd60f8a6753c8530e94a42 and
  p521/src/modules/schnorrsig/main_impl.h
  1388b9f9aba2f0ae14d5b561a090cee6b1fba50e; p521/src/ecdsa_impl.h blob
  f61260705520175d241c32ecf8130f8cc4021869 is not listed in the pin manifest
  and is cited by path and blob in the body. clang-18 18.1.3
  --target=msp430-unknown-none-elf -S -DUSE_FORCE_WIDEMUL_INT128_STRUCT: the
  w1783_fe2_normalize wrapper has 18 branches at lines 50-58 and 67-75 at
  -O1..-Oz; the 21x25 default has only loop latches at lines 49 and 59.
  Evidence file
  findings/FND-353323/evidence/clang-18-msp430-9x58-normalize.txt records
  commands, compiler version, the per-level and per-backend branch table,
  verbatim -O2 9x58 and 21x25 wrapper excerpts and the controls.
evidence_receipts:
  - claim: "p521_fe_impl_normalize (field_9x58_impl.h:43-82) performs bare uint64 additions at lines 50-58 and 67-75, forms the reduction bit at line 64 and writes the limbs at lines 80-81; the C source has no loop and no branch."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned field_9x58_impl.h header."
  - claim: "clang-18 18.1.3 --target=msp430 with -DUSE_FORCE_WIDEMUL_INT128_STRUCT emits 18 tst; jeq branches in the wrapper at lines 50-58 and 67-75 at -O1..-Oz; the 21x25 default has only loop latches at lines 49 and 59; gcc-13 and clang-18 x86-64 have zero branches at -O2."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Compile-only assembly (-S) of unmodified headers through one wrapper probe; no execution, simulation or dynamic branch count was made."
    evidence_path: "findings/FND-353323/evidence/clang-18-msp430-9x58-normalize.txt"
  - claim: "p521_fe_normalize is called on secret-derived points at p521/src/modules/schnorrsig/main_impl.h:319-322 and silentpayments/main_impl.h:81-82."
    pin_index: 4
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned call sites; ecdsa_impl.h is not listed in the PIN-EXT-ext-libsecp521r1 path manifest and is cited by path and blob in the body."
  - claim: "p521/README.md:65-72 lists the 9x58 and 21x25 Mersenne fields and constant-time secret paths, and the pin carries constant_time_claim: true."
    pin_index: 3
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned README and manifest."
finder_confidence: 0.9
prior_art: "Checked merged records on main (refs/remotes/upstream/main 694ddb0759) and open PRs with MCP search on clang msp430 9x58 p521_fe_impl_normalize normalizes_to_zero equality branch and constant-time field normalization fold P521_FE_P_LIMBS 2*p to zero; gh pr list --state all for 'clang-18 msp430', 'msp430 normalize', 'msp430 scalar' and 'p521 impl-bug'; the lane drafts and wNNN_progress notes; and duplicate_check on the finding title and both follow-up titles. FND-170289 (merged, clang 19.1.7 MSP430) covers p521_u64_addc/add3/subb and p521_mul64 helpers and does not name p521_fe_impl_normalize; FND-171169 (merged, clang 19.1.7 MSP430) covers p521_fe_sqr_inner and p521_fe_mul_inner; FND-306732 (merged, clang-18 MSP430) is the 9x58 p521_fe_impl_cmov mask; FND-343672 (merged, clang 18 and 22 MSP430) is 9x58 p521_modinv64 update helpers; FND-352915 (merged, clang-18 MSP430 9x58 half) and FND-353209 (open, clang-18 MSP430 9x58 add) are sibling functions on the same compiler and target, and FND-353313 (open, negate_unchecked) is another sibling. FND-275867 (merged, msp430-elf-gcc 9.3.1) and FND-284163 (merged, msp430-elf-gcc 9.3.1) report 9x58 normalize/normalizes_to_zero and normalize_weak on GCC, not clang. FND-297623 and FND-298264 are clang-18 AVR normalize findings. GRV-146273 (clang 14.0.6 msp430-none-elf) found only counter-driven branches in 21x25 normalize and did not test the 9x58 backend; GRV-120554 and GRV-113242 answer normalization at source level. The open follow-up LEAD-auto-FND-171169-2 asks whether Clang MSP430 lowers 64-bit carries in p521_fe_impl_normalize or normalize_weak; no record answers it for clang-18 18.1.3. None reports clang-18 18.1.3 --target=msp430 9x58 p521_fe_impl_normalize lowering."
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/field_9x58_impl.h"
    blob: "9add48b40288726187fb58d64249f0a3587b246b"
    lines: "43-82"
    symbol: "p521_fe_impl_normalize"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h#L43-L82"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/field_21x25_impl.h"
    blob: "0ba766e7357c1d18aebd5e841677ca7de5f9924e"
    lines: "41-69"
    symbol: "p521_fe_impl_normalize 21x25 control"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_21x25_impl.h#L41-L69"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/field_impl.h"
    blob: "9f6f1c1bad342f4ead756bc1c4dcf19c797b9d46"
    lines: "86-94"
    symbol: "p521_fe_impl_normalize declaration and p521_fe_normalize wrapper"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_impl.h#L86-L94"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/README.md"
    blob: "7a31248104e815790ffd60f8a6753c8530e94a42"
    lines: "65-72"
    symbol: "Constant-time secret paths"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/README.md#L65-L72"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/modules/schnorrsig/main_impl.h"
    blob: "1388b9f9aba2f0ae14d5b561a090cee6b1fba50e"
    lines: "313-323"
    symbol: "p521_fe_normalize call sites at L319-322"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modules/schnorrsig/main_impl.h#L313-L323"
links:
  - type: "about"
    target: "IMP-ext-libsecp521r1"
  - type: "about"
    target: "COD-ext-libsecp521r1-scalar-group-ecmult"
  - type: "cites"
    target: "FND-284163"
    note: "msp430-elf-gcc 9.3.1 9x58 normalize_weak/gej_neg branches; different compiler and function."
  - type: "cites"
    target: "FND-275867"
    note: "msp430-elf-gcc 9.3.1 9x58 normalize and normalizes_to_zero branches; different compiler."
  - type: "cites"
    target: "FND-170289"
    note: "Clang 19.1.7 MSP430 helper lowering (p521_u64_addc/add3/subb, p521_mul64); does not name p521_fe_impl_normalize."
  - type: "cites"
    target: "FND-171169"
    note: "Clang 19.1.7 MSP430 p521_fe_sqr_inner and p521_fe_mul_inner carries; different functions."
  - type: "cites"
    target: "GRV-146273"
    note: "clang 14.0.6 msp430-none-elf null result on 21x25 normalize/half/get_bytes; only 21x25 was tested and it found loop branches only."
  - type: "cites"
    target: "GRV-120554"
    note: "Source-level null result that constant-time P-521 zero normalization detects zero and 2*p; codegen is not inspected there."
follow_ups:
  - title: "Does clang-22.1.8 --target=msp430 lower 9x58 p521_fe_impl_normalize carries to secret branches?"
    question: "With clang 22.1.8 --target=msp430 -DUSE_FORCE_WIDEMUL_INT128_STRUCT at -O1, -O2, -O3, -Os and -Oz (VERIFY off), does p521_fe_impl_normalize (p521/src/field_9x58_impl.h:43-82) lower the bare uint64 additions at lines 50-58 and 67-75 to tst; jeq branches as clang 18.1.3 does, or does clang 22 avoid them?"
    why: "FND-343672 measures clang 18 and 22 for MSP430 modinv64 helpers, and FND-170289 is clang 19.1.7 MSP430 on scalar helpers; no record gives the clang 22 MSP430 9x58 normalize lowering, and clang 22 is not installed on this host."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-scalar-group-ecmult"]
    severity_guess: low
  - title: "Does clang-18 18.1.3 --target=msp430 lower 9x58 normalize_weak and normalizes_to_zero the same way?"
    question: "With clang-18 18.1.3 --target=msp430 -DUSE_FORCE_WIDEMUL_INT128_STRUCT at -O1, -O2, -O3, -Os and -Oz (VERIFY off), do p521_fe_impl_normalize_weak (field_9x58_impl.h:84-101) and p521_fe_impl_normalizes_to_zero (lines 139-157) lower their uint64 additions to tst; jeq branches at lines 89-97 and 145-153 as normalize does at 50-58 and 67-75?"
    why: "The same wrapper probe showed 9 and 9 branches at those lines at -O2, but this record only claims p521_fe_impl_normalize; the sibling functions on the same 9x58 backend and compiler version are not covered by this record or by FND-170289/FND-171169."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-scalar-group-ecmult"]
    severity_guess: low
---

# clang-18 18.1.3 --target=msp430 lowers 9x58 p521_fe_impl_normalize carries to secret branches

## What the text says

p521_fe_impl_normalize (p521/src/field_9x58_impl.h:43-82) folds bits above 521
and carries with bare uint64 additions at lines 50-58 and 67-75, forms the
reduction bit x at line 64, and writes the nine limbs back at lines 80-81. The
C source has no loop and no branch in this backend.

## The issue

With clang 18.1.3 --target=msp430 in the forced 9x58 build, each of those
64-bit additions is lowered to a 16-bit add followed by tst and jeq on the
16-bit sum. There are 18 such branches in the function at every tested level,
nine at lines 50-58 and nine at lines 67-75, and the branch direction depends
on whether the secret 16-bit sum is zero.

## Does it matter

p521_fe_normalize is called on secret-derived points at
modules/schnorrsig/main_impl.h:319-322 after constant-time multiplication of
secret t, and at modules/silentpayments/main_impl.h:81-82. An observer of
timing, instruction path or power learns whether those 16-bit sums are zero;
the computed field element is unchanged.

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

FND-275867 and FND-284163 report 9x58 normalize and normalize_weak on
msp430-elf-gcc 9.3.1; FND-170289 and FND-171169 are clang 19.1.7 MSP430 on
scalar and field multiply helpers; FND-306732 is clang-18 MSP430 9x58 cmov;
FND-297623 and FND-298264 are clang-18 AVR normalize. GRV-146273 is a clang
14.0.6 msp430-null result limited to the 21x25 backend. None reports clang-18
18.1.3 --target=msp430 9x58 p521_fe_impl_normalize.

## Scope and method

Compile-only assembly audit of unmodified rbitcoin-org/libsecp521r1 at commit
5576d1da62415864b2046e0e208ad63f89d95258; nothing was linked or executed.
Wrapper void w1783_fe2_normalize(p521_fe *r) calls p521_fe_impl_normalize(r)
over the unmodified pinned header with VERIFY off, EXHAUSTIVE_TEST_ORDER off,
-g1, compile-only (-S), 16-bit int.

| clang-18 18.1.3 --target=msp430 | -O1 | -O2 | -O3 | -Os | -Oz |
| --- | --- | --- | --- | --- | --- |
| 9x58 forced, branches in wrapper | 18 | 18 | 18 | 18 | 18 |
| 9x58, branches at lines 50-58 and 67-75 | 18 | 18 | 18 | 18 | 18 |
| 21x25 default, wrapper branches | 2 loops | 2 loops | 0 | 2 loops | 4 |

All 9x58 branches are add; tst; jeq on the low 16-bit word, for example line 50:
add 2(r12), r13; mov r13, 22(r1); tst r13; jeq .LBB0_2. The 21x25 branches at
lines 49 and 59 are loop latches. Controls with the same 9x58 probe at -O2:
gcc-13 13.3.0 and clang-18 x86-64 have 0 branches in the wrapper; avr-gcc 7.3.0
has 2, sh-elf-gcc 13.2.0 has 2 at field_9x58_impl.h:64 and or1k-elf-gcc 13.2.0
has 20. The evidence file
findings/FND-353323/evidence/clang-18-msp430-9x58-normalize.txt records
commands, compiler version, the branch table, verbatim excerpts and controls.
Only static -S listings were inspected; no dynamic branch count or timing was
measured.
