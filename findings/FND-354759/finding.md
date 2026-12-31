---
id: "FND-354759"
type: "finding"
title: "clang-18 18.1.3 msp430 9x58 sub2_unchecked: eighteen secret jeq"
summary: "At 5576d1da, clang-18 18.1.3 --target=msp430 with -DUSE_FORCE_WIDEMUL_INT128_STRUCT lowers 9x58 p521_fe_impl_sub2_unchecked (field_9x58_impl.h:306-314) to 18 jeq at -O2/-O3 and 5 at -O1/-Os/-Oz at lines 311/313; 21x25 loop latch; x86-64 branchless."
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
task: "TASK-109929"
lease: "LSE-405893"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: >-
  Fits the low row of policy/severity.yaml: a concrete constant-time deviation
  with no path to a wrong result. p521/README.md:65-72 lists the 9x58 and 21x25
  Mersenne fields among the constant-time secret paths and the pin carries
  constant_time_claim: true. p521_fe_sub2 is used in the group mixed-addition
  formula at p521/src/group_impl.h:493 on secret-derived points, and the
  constant m=1 is enforced by the p521_fe_sub2 macro (field.h:104 through
  ASSERT_INT_CONST_AND_DO). On 16-bit MSP430 with clang-18 18.1.3 in the
  forced 9x58 build the uint64 limb expression a->n[i] + c - (b->n[i] << 1) at
  field_9x58_impl.h:311 and 313 lowers to 16-bit add/cmp plus jeq branches
  whose direction depends on the secret limbs and carries. Computed field
  elements are unchanged, so the impact is a reduced security margin; kept low
  following merged 9x58 sub2 findings FND-284265 (msp430-elf-gcc 9.3.1),
  FND-289640 (or1k-elf-gcc 13.2.0) and FND-304665 (or1k-elf-gcc 13.2.0) and
  sibling clang-18 MSP430 findings FND-352915 (half), FND-353209 (add),
  FND-353323 (normalize) and FND-353466 (equal).
claim: >-
  In rbitcoin-org/libsecp521r1 at PIN-EXT-ext-libsecp521r1 commit
  5576d1da62415864b2046e0e208ad63f89d95258 (constant_time_claim: true),
  p521_fe_impl_sub2_unchecked (p521/src/field_9x58_impl.h:306-314) computes
  k = (uint64_t)(2 * (2 * m + 1)), c = P521_FE_M * k, then
  r->n[i] = a->n[i] + c - (b->n[i] << 1) for i in 0..7 in a loop at line 311
  and r->n[8] = a->n[8] + P521_FE_TOPM * k - (b->n[8] << 1) at line 313; the
  C source has no secret branch. The wrapper p521_fe_sub2_unchecked
  (p521/src/field_impl.h:220-231) checks P521_FE_VERIFY_MAGNITUDE(b, m) at
  line 225 and VERIFY_CHECK(a->magnitude + 2 * m + 1 <= 32) at line 226, which
  rejects a->magnitude == 32 at m == 0 (33 > 32); line 307 gives k = 2 at
  m == 0 and k = 6 at the only caller's m = 1 (group_impl.h:493). Compiled
  with Ubuntu clang 18.1.3 (1ubuntu1), --target=msp430 (target triple reported
  as msp430; compile-only -S, VERIFY off, EXHAUSTIVE_TEST_ORDER off, 16-bit
  int, declarative-only freestanding header shim) with
  -DUSE_FORCE_WIDEMUL_INT128_STRUCT, the wrapper void
  w1848_fe_sub2(p521_fe *r, const p521_fe *a, const p521_fe *b) {
  p521_fe_sub2(r, a, b, 1); } over the unmodified header has 18 conditional
  branches (18 jeq) at -O2 and -O3, all at field_9x58_impl.h line 311 (16) and
  line 313 (2); at -O1, -Os and -Oz it has 5 branches at lines 310 (1), 311
  (2) and 313 (2), jeq except one jne at -Os. For example a -O2 jeq at line
  311 is cmp r6, r15; mov r2, r10; cmp r6, r15; mov r5, r7; jeq .LBB0_2, so
  the branch direction depends on 16-bit partial results of the secret limbs.
  With the default 21x25 backend the same probe has one loop-latch jne at
  field_21x25_impl.h:239 at -O1, -O2, -Os and -Oz and none at -O3. At -O2
  clang-18 18.1.3 on x86-64 has zero branches; gcc-13 13.3.0 has one public
  loop-latch jne at -O2 and none at -O3.
targets:
  - "IMP-ext-libsecp521r1"
  - "COD-ext-libsecp521r1-field-safegcd"
assumptions:
  - "Target is a 16-bit MSP430 processor compiled with clang-18 18.1.3 (--target=msp430) at -O1, -O2, -O3, -Os or -Oz, VERIFY off, EXHAUSTIVE_TEST_ORDER off, with -DUSE_FORCE_WIDEMUL_INT128_STRUCT selecting the 9x58 backend; the default build selects 21x25."
  - "All source inspection is read-only at commit 5576d1da62415864b2046e0e208ad63f89d95258; the compiler was invoked compile-only (-S) on unmodified headers with a declarative-only freestanding libc header shim (prototypes for memcpy, memset, malloc, free, abort, printf, fprintf, stderr and a 16-bit-int stdint.h), and no upstream test, script or binary was linked or executed."
  - "An observer able to measure timing, instruction count, branch predictor state or power during p521_fe_sub2 learns the 16-bit carry/borrow pattern of the secret limbs; the computed field element is unchanged."
evidence: >-
  Compile-only assembly audit of unmodified rbitcoin-org/libsecp521r1 at
  commit 5576d1da62415864b2046e0e208ad63f89d95258. git hash-object matched
  the pinned manifest: p521/src/field_9x58_impl.h
  9add48b40288726187fb58d64249f0a3587b246b, p521/src/field_impl.h
  9f6f1c1bad342f4ead756bc1c4dcf19c797b9d46, p521/src/field.h
  efe0d041af7df28dacd3845e060377612aa9033d, p521/src/group_impl.h
  e4879a33d4acb762f2fd5531d3a1b34d925a21b7, p521/src/field_21x25_impl.h
  0ba766e7357c1d18aebd5e841677ca7de5f9924e and p521/README.md
  7a31248104e815790ffd60f8a6753c8530e94a42. clang-18 18.1.3
  --target=msp430 -S -DUSE_FORCE_WIDEMUL_INT128_STRUCT: the w1848_fe_sub2
  wrapper has 18 jeq at -O2/-O3 and 5 branches at -O1/-Os/-Oz at
  field_9x58_impl.h lines 310-313; the 21x25 default has only one loop latch;
  x86-64 clang-18 has zero. Evidence file
  findings/FND-354759/evidence/clang-18-msp430-9x58-sub2-unchecked.txt records
  commands, compiler version, the per-level and per-backend branch table,
  verbatim -O2 9x58 excerpt and the source-logic check.
evidence_receipts:
  - claim: "p521_fe_impl_sub2_unchecked (field_9x58_impl.h:306-314) computes a->n[i] + c - (b->n[i] << 1) at line 311 and the top limb at line 313 with no secret branch in the C source."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned field_9x58_impl.h header."
  - claim: "clang-18 18.1.3 --target=msp430 with -DUSE_FORCE_WIDEMUL_INT128_STRUCT emits 18 jeq at -O2/-O3 and 5 branches at -O1/-Os/-Oz at field_9x58_impl.h lines 310-313; the 21x25 default has one loop latch at line 239; clang-18 x86-64 has zero at -O2."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Compile-only assembly (-S) of unmodified headers through one wrapper probe with macro-constant m=1; no execution, simulation or dynamic branch count was made."
    evidence_path: "findings/FND-354759/evidence/clang-18-msp430-9x58-sub2-unchecked.txt"
  - claim: "p521_fe_sub2_unchecked (field_impl.h:220-231) rejects a->magnitude == 32 at line 226 and calls p521_fe_impl_sub2_unchecked at line 227; p521_fe_sub2 macro enforces constant m at field.h:104."
    pin_index: 1
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned wrapper and macro."
  - claim: "The only call site passes m = 1: p521_fe_sub2(&r->x, &r->x, &beta, 1) at p521/src/group_impl.h:493."
    pin_index: 3
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned call site."
  - claim: "p521/README.md:65-72 lists the 9x58 and 21x25 Mersenne fields among the constant-time secret paths, and the pin carries constant_time_claim: true."
    pin_index: 5
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned README and manifest."
finder_confidence: 0.9
prior_art: "Checked merged records on main (FETCH_HEAD 8ae5f3c787, 2026-12-30T18:41Z) and open PRs with MCP search on clang msp430 9x58 sub2_unchecked jeq and with gh pr list --state all for 'sub2_unchecked' and 'sub_unchecked msp430'; the lane drafts and wNNN_progress notes; and duplicate_check on the finding title and both follow-up titles. FND-284265 (merged) is msp430-elf-gcc 9.3.1 on 9x58 sub2_unchecked; FND-289640 and FND-304665 (merged) are or1k-elf-gcc 13.2.0 on 9x58 sub2; no record reports clang-18 18.1.3 MSP430. FND-353209 (clang-18 MSP430 9x58 add) has the open follow-up LEAD-auto-FND-353209-2 asking whether clang-18 lowers 9x58 sub2_unchecked borrows to secret jeq branches; this record answers it. FND-352915, FND-353323 and FND-353466 are sibling clang-18 MSP430 9x58 functions. No merged record or open PR reports clang-18 18.1.3 --target=msp430 9x58 p521_fe_impl_sub2_unchecked branches."
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/field_9x58_impl.h"
    blob: "9add48b40288726187fb58d64249f0a3587b246b"
    lines: "306-314"
    symbol: "p521_fe_impl_sub2_unchecked"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h#L306-L314"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/field_impl.h"
    blob: "9f6f1c1bad342f4ead756bc1c4dcf19c797b9d46"
    lines: "220-231"
    symbol: "p521_fe_sub2_unchecked"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_impl.h#L220-L231"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/field.h"
    blob: "efe0d041af7df28dacd3845e060377612aa9033d"
    lines: "104-105"
    symbol: "p521_fe_sub2 macro and declaration"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field.h#L104-L105"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/group_impl.h"
    blob: "e4879a33d4acb762f2fd5531d3a1b34d925a21b7"
    lines: "492-493"
    symbol: "p521_fe_sub2 call site with m = 1"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/group_impl.h#L492-L493"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/field_21x25_impl.h"
    blob: "0ba766e7357c1d18aebd5e841677ca7de5f9924e"
    lines: "235-241"
    symbol: "p521_fe_impl_sub2_unchecked 21x25 control"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_21x25_impl.h#L235-L241"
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
    target: "FND-284265"
    note: "Merged msp430-elf-gcc 9.3.1 finding on the same 9x58 sub2_unchecked function; different compiler."
  - type: "cites"
    target: "FND-289640"
    note: "Merged or1k-elf-gcc 13.2.0 finding on 9x58 sub2_unchecked; different compiler and target."
  - type: "cites"
    target: "FND-304665"
    note: "Merged or1k-elf-gcc 13.2.0 finding on 9x58 sub2_unchecked; different compiler and target."
  - type: "cites"
    target: "FND-353209"
    note: "Merged clang-18 18.1.3 MSP430 9x58 p521_fe_impl_add finding; same compiler, target and width, different function."
  - type: "cites"
    target: "FND-352915"
    note: "Merged clang-18 18.1.3 MSP430 9x58 p521_fe_impl_half finding; same compiler, target and width, different function."
  - type: "cites"
    target: "FND-353323"
    note: "Merged clang-18 18.1.3 MSP430 9x58 p521_fe_impl_normalize finding; same compiler, target and width, different function."
  - type: "cites"
    target: "FND-353466"
    note: "clang-18 18.1.3 MSP430 9x58 p521_fe_equal finding; same compiler, target and width, different function."
follow_ups:
  - title: "clang 19.1.7 msp430 9x58 sub2: same eighteen jeq?"
    question: "Compile the 9x58 backend for 16-bit MSP430 with clang 19.1.7: does sub2_unchecked's subtraction of doubled limbs still become secret-dependent jeq sites?"
    why: "FND-284265 is msp430-elf-gcc 9.3.1 and FND-289640/FND-304665 are or1k-elf-gcc 13.2.0 on the same function; no record gives the clang 19.1.7 MSP430 9x58 sub2_unchecked lowering, and clang 19 is not installed on this host."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-field-safegcd"]
    severity_guess: low
  - title: "clang 22.1.8 msp430 9x58 sub2: branches gone?"
    question: "With clang 22.1.8 targeting 16-bit MSP430 and the forced 9x58 struct backend, are the doubled-limb subtraction sites in sub2_unchecked branch-free, as on x86-64?"
    why: "FND-343672 measures clang 18 and 22 for MSP430 modinv64 helpers and FND-353323-1 asks clang 22.1.8 for 9x58 normalize; no record covers clang 22 MSP430 9x58 sub2_unchecked, and clang 22 is not installed on this host."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-field-safegcd"]
    severity_guess: low
---

# clang-18 18.1.3 msp430 9x58 sub2_unchecked: eighteen secret jeq

## What the text says

p521_fe_impl_sub2_unchecked (p521/src/field_9x58_impl.h:306-314) computes
a->n[i] + c - (b->n[i] << 1) for i in 0..7 at line 311 and the top limb at
line 313 with bare uint64 arithmetic; the C source has no branch.

## The issue

On 16-bit MSP430 with clang-18 18.1.3 and -DUSE_FORCE_WIDEMUL_INT128_STRUCT,
the doubled-limb subtraction lowers to 16-bit add/cmp chains and jeq branches:
18 at -O2 and -O3 (line 311 x16, line 313 x2) and 5 at -O1/-Os/-Oz (lines
310,311,313). The default 21x25 backend has one loop latch at
field_21x25_impl.h:239; clang-18 x86-64 has none, and gcc-13 has one public
loop branch at -O2.

## Does it matter

p521_fe_sub2 is called with m=1 at group_impl.h:493 in the mixed-addition
formula on secret-derived points. Branch direction depends on 16-bit partial
results of the secret limbs, so an observer of timing, instruction path or
power learns the carry/borrow pattern; the field element is unchanged.

## What would fix it

Compute the limb carries with branchless masks, use a backend/compiler
combination that stays branchless, or add a compiler barrier; or document that
this build is not constant-time.

## Words I introduce

- 9x58 and 21x25: the two Mersenne field backends; 9x58 uses nine uint64 limbs
  and requires -DUSE_FORCE_WIDEMUL_INT128_STRUCT on 16-bit targets.
- tst/jeq: MSP430 test-for-zero and branch-if-equal on a 16-bit register.
- k*p offset: the multiple of p added per limb to keep the subtraction
  non-negative; here k = 2*(2*m+1).

## Prior art and differences

FND-284265 (merged) reports msp430-elf-gcc 9.3.1 on the same 9x58 function;
FND-289640 and FND-304665 (merged) report or1k-elf-gcc 13.2.0. The open
follow-up LEAD-auto-FND-353209-2 asks whether clang-18 18.1.3 MSP430 lowers
9x58 sub2_unchecked borrows to secret jeq branches; this record answers it.
No cited record covers clang-18 18.1.3 --target=msp430 9x58 sub2_unchecked.
