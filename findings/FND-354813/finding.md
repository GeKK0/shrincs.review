---
id: "FND-354813"
type: "finding"
title: "clang-18 18.1.3 --target=sparc lowers 9x58 p521_fe_equal to two secret branches at -O1/-O2/-O3"
summary: "In libsecp521r1 at 5576d1da, Ubuntu clang 18.1.3 --target=sparc (SPARC V8) with the 9x58 backend lowers p521_fe_equal (field_impl.h:25-35) to two conditional branches at field_9x58_impl.h:156 at -O1/-O2/-O3 (not at -Os; none on -mcpu=v9 at -O2/-O3); x86-64 branchless."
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
task: "TASK-109180"
lease: "LSE-405949"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: >-
  Fits the low row of policy/severity.yaml: a concrete constant-time deviation
  with no path to a wrong result. p521/README.md:65-71 lists the 9x58 uint128
  field among the constant-time secret paths and the pin carries
  constant_time_claim: true. p521_fe_equal (field_impl.h:25-35) negates a, adds
  b and returns p521_fe_normalizes_to_zero(&na) at line 34; the 9x58
  p521_fe_impl_normalizes_to_zero (field_9x58_impl.h:139-157) returns
  (int)(z0 == 0) | ((int)(z1 == P521_FE_M) & (int)(t8 == P521_FE_TOPM)) at line
  156 with no branch in C. On 32-bit SPARC V8 with clang 18.1.3 the -O2/-O3
  wrapper has two conditional branches at line 156 (cols 21 and 53) whose
  direction is the compared limbs, so an observer of timing, instruction count,
  branch state or power learns whether the compared field elements are equal.
  Returned values are unchanged and remain in {0, 1}; kept low following the
  accepted 9x58 fe_equal record FND-353466 (msp430) and the accepted SPARC V8
  normalizes_to_zero record FND-157628 (21x25).
claim: >-
  In rbitcoin-org/libsecp521r1 at PIN-EXT-ext-libsecp521r1 commit
  5576d1da62415864b2046e0e208ad63f89d95258 (constant_time_claim: true),
  p521_fe_equal (p521/src/field_impl.h:25-35) calls p521_fe_negate(&na, a, 1),
  p521_fe_add(&na, b) and returns p521_fe_normalizes_to_zero(&na) at line 34;
  the 9x58 p521_fe_impl_normalizes_to_zero (p521/src/field_9x58_impl.h:139-157)
  folds the top limb, carries, accumulates z0 and z1 over the nine limbs, and
  returns (int)(z0 == 0) | ((int)(z1 == P521_FE_M) & (int)(t8 == P521_FE_TOPM))
  at line 156; the C source has no conditional branch on those terms. Compiled
  compile-only (-S, -g1, VERIFY off, EXHAUSTIVE_TEST_ORDER off) with Ubuntu
  clang 18.1.3 (1ubuntu1) --target=sparc, which selects the 32-bit SPARC V8
  instruction set, and -DUSE_FORCE_WIDEMUL_INT128_STRUCT to select the 9x58
  backend, a noinline wrapper int wf_equal(const p521_fe *a, const p521_fe *b)
  { return p521_fe_equal(a, b); } has at -O2 and -O3 exactly two conditional
  branches, both at field_9x58_impl.h line 156 (columns 21 and 53): cmp of the
  folded secret value with 0 followed by be, and a second compare at column 53
  whose taken/fall-through path selects 1 versus 0 for the two equality terms;
  at -O1 the same two line 156 branches appear beside the public loop latches of
  the inlined p521_fe_impl_negate_unchecked and p521_fe_impl_add at 290:5 and
  326:5; at -Os the line 156 branches are not emitted and only the two loop
  latches remain. The default CPU, -mcpu=leon3 and -mcpu=v8 give the same
  counts. With -mcpu=v9 the line 156 compares become move %icc, 1 with no branch
  at -O2 and -O3 (0 conditional branches in the wrapper body; at -O1/-Os only
  the loop latches remain), which identifies the V8 line 156 branches as a code
  generation choice for a value-dependent comparison. Controls with the same
  probe: clang-18 x86-64 -O2 has 0 conditional branches in the wrapper body;
  gcc-13 x86-64 -O2 has branches only at 291:17 (negate loop), 326:19 (add loop)
  and a stack check. The default 21x25 backend with the same probe has 7
  conditional branches at -O1 (including 126:24, 126:42 and 126:70), 0 at -O2
  and -O3 and 2 at -Os.
targets:
  - "IMP-ext-libsecp521r1"
  - "COD-ext-libsecp521r1-schnorr-nonces-protections"
assumptions:
  - "Target is a 32-bit SPARC V8/V9 processor compiled with Ubuntu clang 18.1.3 --target=sparc (default CPU, -mcpu=leon3, -mcpu=v8 or -mcpu=v9) at -O1, -O2, -O3 or -Os, VERIFY off, with -DUSE_FORCE_WIDEMUL_INT128_STRUCT selecting the 9x58 field backend."
  - "All source inspection is read-only at commit 5576d1da62415864b2046e0e208ad63f89d95258; the compiler was invoked compile-only (-S) on unmodified headers with a declarative-only freestanding libc header shim, and no upstream test, script or binary was linked or executed."
  - "An observer able to measure timing, instruction count, branch predictor state or power during a call of p521_fe_equal learns whether the compared field element built from a and b is zero; the returned value is unchanged and stays in {0, 1}."
evidence: >-
  Compile-only assembly audit of unmodified rbitcoin-org/libsecp521r1 at
  commit 5576d1da62415864b2046e0e208ad63f89d95258. git hash-object matched
  the pinned manifest baseline/external/PIN-EXT-ext-libsecp521r1.md:
  p521/src/field_9x58_impl.h 9add48b40288726187fb58d64249f0a3587b246b,
  p521/src/field_9x58.h f674335c7fd63473cfa05f61854f4f1e20b59d88,
  p521/src/field_impl.h 9f6f1c1bad342f4ead756bc1c4dcf19c797b9d46,
  p521/src/field.h efe0d041af7df28dacd3845e060377612aa9033d,
  p521/src/field_21x25_impl.h 0ba766e7357c1d18aebd5e841677ca7de5f9924e,
  p521/src/modules/schnorrsig/main_impl.h 1388b9f9aba2f0ae14d5b561a090cee6b1fba50e,
  p521/README.md 7a31248104e815790ffd60f8a6753c8530e94a42. clang-18 18.1.3
  --target=sparc -S, 9x58 backend: the wf_equal wrapper body has 2 conditional
  branches at -O2/-O3 (line 156 cols 21 and 53), 4 at -O1 (plus 290:5 and 326:5)
  and 2 at -Os (290:5 and 326:5) for default CPU, -mcpu=leon3 and -mcpu=v8;
  -mcpu=v9 has 0 at -O2/-O3. Evidence file
  findings/FND-354813/evidence/clang-18-sparc-9x58-p521_fe_equal.txt records the
  compiler version, commands, the branch table, the verbatim -O2 body, the v9
  excerpt, and the x86-64 clang-18/gcc-13 controls.
evidence_receipts:
  - claim: "p521_fe_equal (field_impl.h:25-35) negates a, adds b and returns p521_fe_normalizes_to_zero(&na) at line 34; the 9x58 p521_fe_impl_normalizes_to_zero (field_9x58_impl.h:139-157) returns (int)(z0 == 0) | ((int)(z1 == P521_FE_M) & (int)(t8 == P521_FE_TOPM)) at line 156 with no branch in C."
    pin_index: 1
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned headers at commit 5576d1da."
  - claim: "clang-18 18.1.3 --target=sparc with -DUSE_FORCE_WIDEMUL_INT128_STRUCT emits two branches at field_9x58_impl.h line 156 in the wf_equal wrapper at -O1, -O2 and -O3 for default CPU, -mcpu=leon3 and -mcpu=v8; at -Os only the loop latches remain; -mcpu=v9 has 0 at -O2/-O3."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Compile-only assembly (-S) of unmodified headers through one wrapper probe; no execution, simulation or dynamic branch count was made, and -Oz was not tested."
    evidence_path: "findings/FND-354813/evidence/clang-18-sparc-9x58-p521_fe_equal.txt"
  - claim: "p521_fe_equal is called at modules/schnorrsig/main_impl.h:323 on check_T.x/T.x and check_T.y/T.y and at field_impl.h:55 inside p521_fe_sqrt."
    pin_index: 5
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned call sites; the list covers the production callers and not the tests."
  - claim: "p521/README.md:65-71 lists the 9x58 field among the constant-time secret paths, and the pin carries constant_time_claim: true."
    pin_index: 3
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned README."
finder_confidence: 0.9
prior_art: "Checked merged records on main with MCP search on p521_fe_equal, 9x58 p521_fe_impl_normalize SPARC and 9x58 field normalize clang-18 sparc secret branch; gh pr list --state all for 'fe_equal' and open PRs for 'sparc'; a grep of drafts/FND-*.md for sparc; and duplicate_check on the finding title and both follow-up titles (all duplicate: false; the nearest hit is FND-353466, clang-18 18.1.3 --target=msp430 9x58 p521_fe_equal). FND-353466 (accepted) is clang-18 18.1.3 --target=msp430 for the same 9x58 p521_fe_equal helper; FND-157628 is Debian clang 14.0.6 SPARC V8 for the 21x25 normalizes_to_zero; FND-147807 is Debian Clang 19.1.7 for the 21x25 normalize; FND-343869 is SPARC V8 clang 18 and 22 for the 9x58 int128_struct carries in p521_modinv64 and 9x58 mul/sqr. FND-297623, FND-298264, FND-275867 and FND-353323 cover 9x58 normalize or normalizes_to_zero on AVR and msp430. GRV-158336 notes 9x58 was left open for SPARC/AVR; GRV-211639 (accepted null, blocked-tool) reports the SPARC V8 Clang 18/22 9x58 field lowering as unmeasured. None reports Ubuntu clang 18.1.3 --target=sparc lowering of p521_fe_equal or the line 156 return."
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/field_9x58_impl.h"
    blob: "9add48b40288726187fb58d64249f0a3587b246b"
    lines: "139-157"
    symbol: "p521_fe_impl_normalizes_to_zero"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h#L139-L157"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/field_impl.h"
    blob: "9f6f1c1bad342f4ead756bc1c4dcf19c797b9d46"
    lines: "25-35"
    symbol: "p521_fe_equal"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_impl.h#L25-L35"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/field_impl.h"
    blob: "9f6f1c1bad342f4ead756bc1c4dcf19c797b9d46"
    lines: "40-63"
    symbol: "p521_fe_sqrt p521_fe_equal call at L55"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_impl.h#L40-L63"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/README.md"
    blob: "7a31248104e815790ffd60f8a6753c8530e94a42"
    lines: "65-71"
    symbol: "Constant-time secret paths"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/README.md#L65-L71"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/field_9x58_impl.h"
    blob: "9add48b40288726187fb58d64249f0a3587b246b"
    lines: "286-330"
    symbol: "p521_fe_impl_negate_unchecked L290 and p521_fe_impl_add L326 loops"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h#L286-L330"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/modules/schnorrsig/main_impl.h"
    blob: "1388b9f9aba2f0ae14d5b561a090cee6b1fba50e"
    lines: "318-325"
    symbol: "schnorrsig verification p521_fe_equal at L323"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modules/schnorrsig/main_impl.h#L318-L325"
links:
  - type: "about"
    target: "IMP-ext-libsecp521r1"
  - type: "about"
    target: "COD-ext-libsecp521r1-schnorr-nonces-protections"
  - type: "cites"
    target: "FND-353466"
    note: "Accepted clang-18 18.1.3 --target=msp430 record for the 9x58 p521_fe_equal helper; different target and instruction sequence."
  - type: "cites"
    target: "FND-157628"
    note: "Accepted Debian clang 14.0.6 SPARC V8 record for the 21x25 p521_fe_impl_normalizes_to_zero; this record is Ubuntu clang 18.1.3 and the 9x58 backend reached through p521_fe_equal."
  - type: "cites"
    target: "FND-147807"
    note: "Accepted Debian Clang 19.1.7 SPARC V8 record for the 21x25 p521_fe_impl_normalize; different backend and compiler version."
  - type: "cites"
    target: "FND-343869"
    note: "Accepted SPARC V8 clang 18 and 22 record for the 9x58 int128_struct carries in p521_modinv64 and 9x58 mul/sqr; not the line 156 equality terms."
  - type: "cites"
    target: "GRV-211639"
    note: "Accepted blocked-tool null stating the SPARC V8 Clang 18/22 9x58 field lowering was unmeasured there; this record measures the cell."
follow_ups:
  - title: "Does clang-18 18.1.3 --target=sparc lower the 21x25 p521_fe_equal to secret branches?"
    question: "With Ubuntu clang 18.1.3 --target=sparc at -O1, -O2, -O3 and -Os (VERIFY off, default CPU, -mcpu=leon3, -mcpu=v8, -mcpu=v9) and the default 21x25 backend, does p521_fe_equal (p521/src/field_impl.h:25-35) lower its inlined p521_fe_impl_normalizes_to_zero (p521/src/field_21x25_impl.h:111-130) comparisons at line 126 to secret-dependent conditional branches (a -O1 wrapper probe has 7 branches including 126:24, 126:42 and 126:70; 0 at -O2/-O3 and 2 loop latches at -Os)?"
    why: "FND-157628 is Debian clang 14.0.6 SPARC V8 on 21x25 normalizes_to_zero; FND-353466 is clang-18 msp430 on 9x58 p521_fe_equal; this record is clang-18 sparc 9x58; no record measures clang 18.1.3 --target=sparc on the 21x25 p521_fe_equal path."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-schnorr-nonces-protections"]
    severity_guess: low
  - title: "Does clang-18 18.1.3 --target=sparc lower the 9x58 p521_fe_impl_cmov volatile flag mask to secret branches?"
    question: "With Ubuntu clang 18.1.3 --target=sparc at -O1, -O2, -O3 and -Os (VERIFY off, default CPU, -mcpu=leon3, -mcpu=v8, -mcpu=v9) and -DUSE_FORCE_WIDEMUL_INT128_STRUCT, does the 9x58 p521_fe_impl_cmov (p521/src/field_9x58_impl.h:339-349) lower the volatile mask mask0 = (uint64_t)vflag + ~((uint64_t)0) at line 344 and the nine-limb select loop to secret-dependent conditional branches (a -O2 wrapper probe has 0 branches), and does p521_fe_storage_cmov at line 359 behave the same?"
    why: "FND-285566 is msp430-elf-gcc 9.3.1.11 on the p521_scalar_cmov volatile flag mask; no record compiles clang 18.1.3 --target=sparc for the 9x58 p521_fe_impl_cmov or p521_fe_storage_cmov."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-field-safegcd"]
    severity_guess: low
---

# clang-18 18.1.3 --target=sparc lowers 9x58 p521_fe_equal to two secret branches at -O1/-O2/-O3

## What the text says

p521_fe_equal (p521/src/field_impl.h:25-35) negates a into na, adds b, and
returns p521_fe_normalizes_to_zero(&na) at line 34. The 9x58
p521_fe_impl_normalizes_to_zero (p521/src/field_9x58_impl.h:139-157) folds the top
limb, carries, accumulates z0 and z1 over the nine limbs, and returns
(int)(z0 == 0) | ((int)(z1 == P521_FE_M) & (int)(t8 == P521_FE_TOPM)) at line 156
with no branch in C. The task line 323 is the schnorrsig verification expression
ok &= p521_fe_equal(&check_T.x, &T.x) & p521_fe_equal(&check_T.y, &T.y).

## The issue

On clang 18.1.3 --target=sparc with the 9x58 backend the -O2 and -O3 wrapper
bodies have exactly two conditional branches, both at line 156 (columns 21 and
53), cmp of the folded value with 0 followed by be selecting 1 versus 0. At -O1
the same two branches appear beside the negate and add loop latches; at -Os the
line 156 branches are not emitted. -mcpu=v9 compares become move %icc and -O2/-O3
have 0 branches.

## Does it matter

p521_fe_equal is called at modules/schnorrsig/main_impl.h:323 on check_T.x/T.x
and check_T.y/T.y and at field_impl.h:55 inside p521_fe_sqrt. An observer of
timing or instruction path learns whether the compared field values match.
Returned values are unchanged and stay in {0, 1}.

## What would fix it

Compute the two equality terms without a branch (mask derived from the XOR/OR
of the compared words) or use a build where the compare becomes move %icc.

## Words I introduce

- z0, z1, t8: the OR and AND accumulators of field_9x58_impl.h lines 150-154.
- cmp/be: SPARC compare and branch-if-equal on a register value.
- 9x58: the uint128 Mersenne field backend selected by
  -DUSE_FORCE_WIDEMUL_INT128_STRUCT.

## Prior art and differences

FND-353466 (accepted) is clang-18 18.1.3 --target=msp430 for the same 9x58
p521_fe_equal helper; FND-157628 is Debian clang 14.0.6 SPARC V8 for the 21x25
normalizes_to_zero; FND-147807 is Debian Clang 19.1.7 for the 21x25 normalize.
FND-343869 is SPARC V8 clang 18 and 22 for the 9x58 int128_struct carries.
GRV-211639 (accepted null) records the SPARC V8 Clang 18/22 9x58 field lowering
as unmeasured. None reports Ubuntu clang 18.1.3 --target=sparc lowering of
p521_fe_equal or the line 156 return.

## Scope and method

Compile-only assembly audit of unmodified rbitcoin-org/libsecp521r1 at commit
5576d1da62415864b2046e0e208ad63f89d95258; nothing was linked or executed. Wrapper
int wf_equal(const p521_fe *a, const p521_fe *b) returns p521_fe_equal(a, b) over
the unmodified pinned header with VERIFY off, -g1,
-DUSE_FORCE_WIDEMUL_INT128_STRUCT (9x58), compile-only (-S):

| clang-18 18.1.3 --target=sparc, 9x58 | -O1 | -O2 | -O3 | -Os |
| --- | --- | --- | --- | --- |
| default CPU, wrapper branches | 4 | 2 | 2 | 2 |
| default CPU, branches at line 156 | 2 | 2 | 2 | 0 |
| -mcpu=leon3, wrapper branches | 4 | 2 | 2 | 2 |
| -mcpu=v8, wrapper branches | 4 | 2 | 2 | 2 |
| -mcpu=v9, wrapper branches | 2 | 0 | 0 | 2 |

At -O2 the line 156 branches are cmp %i5, 0; be .LBB0_2 and cmp %i0, 0;
be .LBB0_4, each selecting 1 versus 0 for the two terms. The default 21x25
backend has 7 branches at -O1 (including 126:24, 126:42, 126:70), 0 at -O2 and
-O3 and 2 at -Os. The direct p521_fe_normalizes_to_zero wrapper has 2 branches at
156:21 and 156:53 at every level on every CPU. Controls with the same probe:
clang-18 x86-64 -O2 has 0 conditional branches; gcc-13 x86-64 -O2 has branches
only at 291:17, 326:19 and a stack check. Only -O1, -O2, -O3 and -Os were
compiled; -Oz was not tested and no dynamic branch count or timing was measured.
