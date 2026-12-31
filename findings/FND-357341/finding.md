---
id: "FND-357341"
type: "finding"
title: "clang-18 18.1.3 --target=powerpc64 branches on the p521_scalar_cond_negate flag return"
summary: "In libsecp521r1 at 5576d1da, clang-18 18.1.3 --target=powerpc64 lowers the return 2 * (flag == 0) - 1 of p521_scalar_cond_negate (scalar_impl.h:543) to a compare and bc 12,2 on the secret flag at -O1/-O2/-O3/-Os; powerpc64le and x86-64 clang/gcc are branchless."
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
task: "TASK-109194"
lease: "LSE-408793"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: >-
  Fits the low row of policy/severity.yaml: a concrete constant-time deviation
  with no path to a wrong result. p521/README.md:65-71 lists constant-time
  scalar arithmetic among the constant-time secret paths and the pin carries
  constant_time_claim: true. p521_scalar_cond_negate (scalar_impl.h:537-544)
  ends with return 2 * (flag == 0) - 1 at line 543, a comparison on the flag
  argument with no volatile or arithmetic mask; the volatile barrier in
  p521_scalar_cmov (vflag, line 557) is on a copy of flag and does not cover the
  returned expression. Secret callers exist: ECDSA signing calls it at
  ecdsa_impl.h:205-206 with high = p521_scalar_is_high(sigs), a bit derived from
  the secret nonce and signature, and ctime_tests.c:101-102 passes a tainted
  flag. On big-endian powerpc64 with clang 18.1.3 the line 543 return is a
  cmplwi and bc 12,2 on the secret flag at -O1, -O2, -O3 and -Os, so an observer
  of timing, instruction count, branch state or power learns whether flag is
  zero. Returned values are unchanged; kept low following the accepted
  cond_negate lowerings FND-296355 (clang-18 AVR), FND-352923 (clang-18
  msp430), FND-354284 (clang-18 thumbv6m) and FND-354194 (clang-18 SPARC V8).
claim: >-
  In rbitcoin-org/libsecp521r1 at PIN-EXT-ext-libsecp521r1 commit
  5576d1da62415864b2046e0e208ad63f89d95258 (constant_time_claim: true),
  p521_scalar_cond_negate (p521/src/scalar_impl.h:537-544) negates into a
  temporary with p521_scalar_negate at line 540, selects with p521_scalar_cmov
  at line 541, clears the temporary at line 542 and returns 2 * (flag == 0) - 1
  at line 543; the C source has no conditional branch. Compiled compile-only
  (-S, -g1, VERIFY off, EXHAUSTIVE_TEST_ORDER off) with Ubuntu clang 18.1.3
  (1ubuntu1) --target=powerpc64-linux-gnu, which is big-endian with
  __SIZEOF_INT128__ = 16, a wrapper int w1838_cond_negate(p521_scalar *r, int
  flag) { return p521_scalar_cond_negate(r, flag); } lowers the line 543 return
  to a conditional branch at every setting tested: after the inlined negate,
  cmov and clear, the return site compares the flag register with zero (cmplwi
  <reg>, 0) and executes bc 12,2, which branches when the CR0 EQ bit is set,
  selecting the returned value 1 (taken) versus -1 (fall-through), so the
  branch direction is the secret flag. At -O2 and -O3 the line 543 branch is
  the only conditional branch in the wrapper body; at -O1 the three loop latches
  of the inlined helpers (lines 491, 529 and 563) remain beside it, and at -Os
  the line 563 latch remains beside it. Counts are identical for the default
  build and -DUSE_FORCE_WIDEMUL_INT128_STRUCT. With the same probe clang-18
  --target=powerpc64le-linux-gnu and clang-18 and gcc-13 on x86-64 compute the
  return without a branch at every setting.
targets:
  - "IMP-ext-libsecp521r1"
  - "COD-ext-libsecp521r1-scalar-group-ecmult"
assumptions:
  - "Target is a big-endian 64-bit powerpc64 processor compiled with Ubuntu clang 18.1.3 --target=powerpc64-linux-gnu at -O1, -O2, -O3 or -Os, VERIFY off, EXHAUSTIVE_TEST_ORDER off, default CPU; the expression uses only 64-bit and 32-bit integers, so the 21x25 default and the forced 9x58 struct build lower it identically."
  - "All source inspection is read-only at commit 5576d1da62415864b2046e0e208ad63f89d95258; the compiler was invoked compile-only (-S) on unmodified headers with a declarative-only freestanding libc header shim, and no upstream test, script or binary was linked or executed."
  - "An observer able to measure timing, instruction count, branch predictor state or power during a call of p521_scalar_cond_negate learns whether the secret flag is zero; the returned value and the negated scalar are unchanged."
evidence: >-
  Compile-only assembly audit of unmodified rbitcoin-org/libsecp521r1 at
  commit 5576d1da62415864b2046e0e208ad63f89d95258. git hash-object matched
  the pinned manifest: p521/src/scalar_impl.h
  8278df4baf268279963cdadd4825db7f699ccb2d, p521/src/ctime_tests.c
  ae2df246c225fc0d39776ca1858ed25c598b32b4, p521/README.md
  7a31248104e815790ffd60f8a6753c8530e94a42; p521/src/ecdsa_impl.h
  f61260705520175d241c32ecf8130f8cc4021869 is not listed in the pin and is
  cited by path and line. clang-18 18.1.3 --target=powerpc64 -S: the
  w1838_cond_negate wrapper body has one line 543 flag branch (bc 12,2 after
  cmplwi of the flag with 0) at every level; -O2 and -O3 have no other
  conditional branch, -O1 has the loop latches at lines 491, 529 and 563, and
  -Os has the line 563 latch; the same table holds with
  -DUSE_FORCE_WIDEMUL_INT128_STRUCT. Evidence file
  findings/FND-357341/evidence/clang-18-ppc64-p521_scalar_cond_negate.txt
  records commands, compiler versions, the branch table, the verbatim -O2 and
  -O1 listings and the controls (powerpc64le, x86-64 clang-18 and gcc-13).
evidence_receipts:
  - claim: "p521_scalar_cond_negate (scalar_impl.h:537-544) negates with p521_scalar_negate at line 540, selects with p521_scalar_cmov at line 541, clears the temporary at line 542 and returns 2 * (flag == 0) - 1 at line 543; the C source has no conditional branch."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned header at commit 5576d1da."
  - claim: "clang-18 18.1.3 --target=powerpc64 emits a cmplwi and bc 12,2 on the flag at the line 543 return in the w1838_cond_negate wrapper at -O1, -O2, -O3 and -Os; it is the only conditional branch at -O2/-O3; powerpc64le and x86-64 clang/gcc have no flag branch."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Compile-only assembly (-S) of unmodified headers through one wrapper probe; no execution, simulation or dynamic branch count was made, and -Oz was not tested."
    evidence_path: "findings/FND-357341/evidence/clang-18-ppc64-p521_scalar_cond_negate.txt"
  - claim: "ECDSA signing computes high = p521_scalar_is_high(sigs) at ecdsa_impl.h:205 and passes it to p521_scalar_cond_negate at line 206; ctime_tests.c:101-102 passes a tainted flag."
    pin_index: 2
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned files; ecdsa_impl.h is not listed in the pin manifest and is cited by path and line."
  - claim: "p521/README.md:65-71 lists constant-time scalar arithmetic among the constant-time secret paths, and the pin carries constant_time_claim: true."
    pin_index: 3
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned README."
finder_confidence: 0.92
prior_art: "Checked merged records on main with MCP search on clang-18 powerpc64 cond_negate, powerpc64 cond_negate secret branch, clang ppc64 cond_negate flag return and cond_negate flag return; gh pr list --state all for 'cond_negate' and 'powerpc64'; the lane drafts and wNNN_progress notes; and duplicate_check on the finding title and both follow-up titles (all duplicate: false). FND-354194 (merged, clang-18 18.1.3 SPARC V8) reports the same line 543 return lowering on SPARC; FND-354284 (merged, clang-18 18.1.3 thumbv6m), FND-352923 (merged, clang-18 18.1.3 msp430) and FND-296355 (merged, clang-18 18.1.3 AVR) are the same expression on other targets; FND-147798 (accepted) is clang 19.1.7 SPARC V8 for p521_scalar_is_zero inside p521_scalar_negate; FND-122454 is GCC -O0/-Og on the flag return. GRV-081828 and GRV-080264 are C-level null results stating the production routine is branch-free at source level, which this record contradicts for this compiler and target. GRV-083523 (merged null result on the task's cited p521_scalar_negate line 307 underflow question) covers the task question itself; this record reports the separate flag-return branch observed in the same helper family. None of those records reports clang-18 18.1.3 big-endian powerpc64 for p521_scalar_cond_negate."
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar_impl.h"
    blob: "8278df4baf268279963cdadd4825db7f699ccb2d"
    lines: "537-544"
    symbol: "p521_scalar_cond_negate"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar_impl.h#L537-L544"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar_impl.h"
    blob: "8278df4baf268279963cdadd4825db7f699ccb2d"
    lines: "555-566"
    symbol: "p521_scalar_cmov volatile vflag at L557"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar_impl.h#L555-L566"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/ctime_tests.c"
    blob: "ae2df246c225fc0d39776ca1858ed25c598b32b4"
    lines: "100-103"
    symbol: "ctime_tests flag and p521_scalar_cond_negate call at L101-102"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/ctime_tests.c#L100-L103"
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
    target: "FND-354194"
    note: "Merged clang-18 18.1.3 SPARC V8 record for the same line 543 return; this record is the big-endian powerpc64 lowering, a different target with a different compare-and-branch sequence."
  - type: "cites"
    target: "FND-354284"
    note: "Merged clang-18 18.1.3 thumbv6m record for the same line 543 return; different target."
  - type: "cites"
    target: "FND-352923"
    note: "Merged clang-18 18.1.3 msp430 record for the same line 543 return; different target."
  - type: "cites"
    target: "FND-296355"
    note: "Merged clang-18 18.1.3 AVR record for the same line 543 return; different target."
  - type: "cites"
    target: "GRV-083523"
    note: "Merged null result covering the task question (p521_scalar_negate at main_impl.h:307 underflow for z in {0, 1, n - 1}); this record reports the separate line 543 flag-return lowering in p521_scalar_cond_negate."
follow_ups:
  - title: "Does clang-18 18.1.3 --target=powerpc64 emit branches for p521_scalar_cadd_bit?"
    question: "With Ubuntu clang 18.1.3 --target=powerpc64-linux-gnu at -O1, -O2, -O3 and -Os (VERIFY off, default flags), does p521_scalar_cadd_bit (p521/src/scalar_impl.h:269-286) lower its p521_u64_addc carry chain and the p521_sc_gte_n/p521_sc_csub_n reduce calls to conditional branches on secret limbs when bit and flag are runtime arguments, and how many per level?"
    why: "This finding shows the clang-18 powerpc64 backend branches on a secret flag in p521_scalar_cond_negate; p521_scalar_cadd_bit contains the same flag-driven shift and carry loop and no record measures clang-18 18.1.3 --target=powerpc64 for it (the existing cadd_bit lowerings FND-352923 family and LEAD-auto-FND-354194-1 are msp430/sparc/avr)."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-scalar-group-ecmult"]
    severity_guess: low
  - title: "Does m68k-linux-gnu-gcc 13.3.0 lower the p521_scalar_cond_negate flag return to a branch?"
    question: "With m68k-linux-gnu-gcc 13.3.0 at -O1, -O2, -O3 and -Os (VERIFY off, default flags), does p521_scalar_cond_negate (p521/src/scalar_impl.h:537-544) lower the return 2 * (flag == 0) - 1 to a conditional branch on the flag, and how does the wrapper body compare with the clang-18 --target=m68k lowering?"
    why: "FND-350605 is m68k-linux-gnu-gcc 13.3.0 on the 9x58 p521_fe_impl_normalizes_to_zero equality and FND-322712 is m68k-elf-gcc 16.2.0 on int128_struct carries; no record gives the m68k GCC lowering of the p521_scalar_cond_negate flag return, which this record measures only for clang-18 --target=powerpc64."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-scalar-group-ecmult"]
    severity_guess: low
---

# clang-18 18.1.3 --target=powerpc64 branches on the p521_scalar_cond_negate flag return

## What the text says

p521_scalar_cond_negate (p521/src/scalar_impl.h, lines 537-544) negates into a temporary
at line 540, selects with p521_scalar_cmov at line 541, clears the temporary at line 542
and returns 2 * (flag == 0) - 1 at line 543. The C source has no conditional branch.

## The issue

On clang 18.1.3 for big-endian powerpc64 the line 543 return lowers to a compare of the
flag with zero followed by bc 12,2 at every tested optimization level in both the default
and forced struct builds. At -O2 and -O3 it is the only conditional branch in the wrapper
body; at -O1 and -Os the public loop latches of the inlined helpers remain. The branch is
taken when flag == 0 and selects the returned value 1 rather than -1. Little-endian
powerpc64 and x86-64 clang and gcc compute the same value without a branch.

## Does it matter

The flag is a secret bit: ECDSA signing passes the result of p521_scalar_is_high at
ecdsa_impl.h line 206, and the constant-time harness passes a tainted flag at
ctime_tests.c line 102. An observer learns whether flag is zero; the returned value is
unchanged.

## What would fix it

Compute the returned value without a branch on the flag, for example with the same
arithmetic mask idiom used for the cmov selection, or exclude this target from the
constant-time claim.

## Words I introduce

- bc 12, 2: a PowerPC branch-on-condition instruction that branches when the EQ bit of the
  condition register, set by the preceding compare, is set.
- big-endian powerpc64: the powerpc64-linux-gnu target triple; powerpc64le is its
  little-endian sibling.
- forced struct build: a build with -DUSE_FORCE_WIDEMUL_INT128_STRUCT; the return
  expression uses only 64-bit and 32-bit integers, so both builds lower it identically.

## Prior art and differences

FND-354194 (merged, clang-18 18.1.3 SPARC V8) reports the same line 543 return lowering
on SPARC; FND-354284 (merged, clang-18 18.1.3 thumbv6m), FND-352923 (merged, clang-18
18.1.3 msp430) and FND-296355 (merged, clang-18 18.1.3 AVR) are the same expression on
other targets; FND-147798 (accepted) is clang 19.1.7 SPARC V8 for p521_scalar_is_zero
inside p521_scalar_negate; FND-122454 is GCC -O0/-Og on the flag return. GRV-081828
and GRV-080264 are C-level null results stating the production routine is branch-free at
source level, which this record contradicts for this compiler and target. GRV-083523
(merged null result on the task's cited p521_scalar_negate line 307 underflow question)
covers the task question itself; this record reports the separate flag-return branch
observed in the same helper family. None of those records reports clang-18 18.1.3
big-endian powerpc64 for p521_scalar_cond_negate.

## Scope and method

Compile-only assembly audit of unmodified rbitcoin-org/libsecp521r1 at commit
5576d1da62415864b2046e0e208ad63f89d95258; nothing was linked or executed. Wrapper int
w1838_cond_negate(p521_scalar *r, int flag) returns p521_scalar_cond_negate(r, flag) over
the unmodified pinned header with VERIFY off, -g1, compile-only (-S). Counts are
conditional branch instructions in the wrapper body attributed by .loc:

| clang-18 18.1.3 --target=powerpc64 | -O1 | -O2 | -O3 | -Os |
| --- | --- | --- | --- | --- |
| default build | flag branch + 3 latches (491, 529, 563) | flag branch only | flag branch only | flag branch + latch 563 |
| -DUSE_FORCE_WIDEMUL_INT128_STRUCT | flag branch + 3 latches | flag branch only | flag branch only | flag branch + latch 563 |

At the return site the compiler emits cmplwi of the flag register with 0, li 3, -1,
li 4, 1, then bc 12,2 to a block that sets the returned value to 1; the fall-through keeps
-1. BO 12 with BI 2 branches when the CR0 EQ bit is set, so the branch is taken exactly
when flag == 0 and selects 2 * (flag == 0) - 1. Both directions occur for real inputs:
flag = 0 takes the branch and flag = 1 does not, and both values reach the call at
ctime_tests.c:101-102 and ecdsa_impl.h:205-206.

Controls with the same probe: clang-18 18.1.3 --target=powerpc64le-linux-gnu, clang-18
18.1.3 x86-64 and gcc-13 13.3.0 x86-64 have no branch on the flag at any setting; only
the line 491/529/563 loop latches remain at -O1 and -Os on powerpc64le, and none on
x86-64. The evidence file
findings/FND-357341/evidence/clang-18-ppc64-p521_scalar_cond_negate.txt records commands,
compiler versions, the branch table, the verbatim listings and the controls. Only -O1,
-O2, -O3 and -Os were compiled; no dynamic branch count or timing was measured.
