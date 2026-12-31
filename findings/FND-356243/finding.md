---
id: "FND-356243"
type: "finding"
title: "clang-18 18.1.3 --target=sparc 9x58 p521_scalar_set_b66 branches on line-218 overflow terms"
summary: "In libsecp521r1 at 5576d1da, Ubuntu clang 18.1.3 --target=sparc with the 9x58 backend lowers p521_scalar_set_b66 (scalar_impl.h:209-224) to 15/34/44/6 branches at -O1/-O2/-O3/-Os, including line 218:19 and line 66 subb branches; -mcpu=v9 removes them; x86-64 branchless on those terms."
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
task: "TASK-109024"
lease: "LSE-407545"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: >-
  Fits the low row of policy/severity.yaml: a concrete constant-time deviation
  with no path to a wrong result. p521/README.md:65-71 lists constant-time
  scalar arithmetic and scalar parsing among the constant-time secret paths and
  the pin carries constant_time_claim: true. p521_scalar_set_b66
  (scalar_impl.h:209-224) reads the 66-byte input, computes hi = w[8] >> 9
  (bits 7..1 of byte 0) at line 217 and ov = (int)(hi != 0) | p521_sc_gte_n(w)
  at line 218, stores *overflow when the pointer is non-null at line 219 and
  calls p521_scalar_set_b66_wide at line 222; the C source has no branch on
  hi or on the express comparison. On 32-bit SPARC V8 with clang 18.1.3 the
  hi != 0 term becomes a conditional branch at line 218:19 and the inlined
  32-bit-halves p521_u64_subb line 66 becomes 6/29+1/41+1 branches at
  -O1/-O2/-O3, with *overflow correct in 128/128 emulated cases. An observer
  of timing, instruction path, branch state or power learns whether the top
  bits 7..1 of byte 0 are set and the borrow pattern against the group order.
  Kept low like the accepted SPARC V8 p521_u64_subb record FND-157627 (Debian
  clang 14.0.6) and the accepted Ubuntu clang 18.1.3 --target=sparc scalar
  records FND-354372 and FND-355930.
claim: >-
  In rbitcoin-org/libsecp521r1 at PIN-EXT-ext-libsecp521r1 commit
  5576d1da62415864b2046e0e208ad63f89d95258 (constant_time_claim: true),
  p521_scalar_set_b66 (p521/src/scalar_impl.h:209-224) reads eight 64-bit words
  and w[8] from the 66-byte input, sets hi = w[8] >> 9 at line 217, computes ov
  = (int)(hi != 0) | p521_sc_gte_n(w) at line 218, writes *overflow when
  overflow != NULL at line 219 and calls p521_scalar_set_b66_wide at line 222;
  the C source has no conditional branch on hi or on the comparison.
  p521_sc_gte_n (lines 73-81) calls p521_u64_subb (lines 59-70) nine times;
  with 32-bit int128 unavailable on SPARC V8 the #else branch at lines 64-69
  is selected and line 66 computes hi = (a >> 32) - (b >> 32) - (lo >> 63),
  despite the comment at lines 28-30 stating that the 32-bit split exists so
  32-bit compilers never lower 64-bit carry tests into secret branches.
  Compiled compile-only (-S, -g1, VERIFY off, EXHAUSTIVE_TEST_ORDER off) with
  Ubuntu clang 18.1.3 (1ubuntu1) --target=sparc and
  -DUSE_FORCE_WIDEMUL_INT128_STRUCT, the out-of-line p521_scalar_set_b66 body
  has 15 conditional branches at -O1 (6 at line 66:47, plus 76x2, 213, 219:9,
  218:19, 180, 189, 196, 96), 34 at -O2 (29 at 66:47, one at 66:29, plus 213,
  219:9, 218:19, 180), 44 at -O3 (41 at 66:47, one at 66:29, plus 219:9 and
  218:19) and 6 at -Os (213, 219:9, 218:19, 180, 189, 196; line 66 branchless).
  -mcpu=leon3 gives 19 at -O1 and the same 34/44/6; -mcpu=v8 equals default.
  With -mcpu=v9 the counts are 8/3/1/5 and neither 66:47 nor 218:19 appears at
  any level. Dynamic check: the -O2 and -O3 objects were emulated under
  unicorn 2.1.4 SPARC32 big-endian on 128 66-byte inputs (0, 1, n-1, n, n+1,
  p = 2^521-1, 2^528-1, 2^520 and 120 random 528-bit values); 27 of 34
  branches at -O2 and 19 of 44 at -O3 were each taken on some inputs and not
  taken on others, and the reduced r and *overflow matched bin mod n and
  bin >= n in 128/128 cases at both levels. Controls with the same probe:
  clang-18 x86-64 -O2 has 3 conditional branches in the body (213 and 180 read
  loop latches and the 219 NULL check), none on line 218 or line 66; gcc-13
  x86-64 -O2 has 6 (the same loop latches plus 189/196 and a check at 224:1),
  none on line 218 or line 66.
targets:
  - "IMP-ext-libsecp521r1"
  - "COD-ext-libsecp521r1-scalar-group-ecmult"
assumptions:
  - "Target is a 32-bit SPARC V8/V9 processor compiled with Ubuntu clang 18.1.3 --target=sparc (default CPU, -mcpu=leon3, -mcpu=v8 or -mcpu=v9) at -O1, -O2, -O3 or -Os, VERIFY off, with -DUSE_FORCE_WIDEMUL_INT128_STRUCT selecting the 9x58 scalar backend; the default 21x25 build gives identical counts for this helper."
  - "All source inspection is read-only at commit 5576d1da62415864b2046e0e208ad63f89d95258; the compiler was invoked compile-only (-S) on unmodified headers with a declarative-only freestanding libc header shim, and the emitted objects were executed only inside the unicorn SPARC32 emulator; no upstream test, script or binary was linked or run."
  - "An observer able to measure timing, instruction count, branch predictor state or power during a call of p521_scalar_set_b66 learns whether the top bits 7..1 of byte 0 are set and the borrow pattern of the comparison against the group order; the reduced scalar and *overflow are unchanged."
evidence: >-
  Compile-only assembly audit and unicorn emulation of unmodified
  rbitcoin-org/libsecp521r1 at commit
  5576d1da62415864b2046e0e208ad63f89d95258. git hash-object matched the pinned
  manifest baseline/external/PIN-EXT-ext-libsecp521r1.md:
  p521/src/scalar_impl.h 8278df4baf268279963cdadd4825db7f699ccb2d,
  p521/src/scalar.h 164c97e260fc3186ec65b413963686a74d06971b,
  p521/README.md 7a31248104e815790ffd60f8a6753c8530e94a42. clang-18 18.1.3
  --target=sparc -S, 9x58 backend: the out-of-line p521_scalar_set_b66 body
  has 15/34/44/6 conditional branches at -O1/-O2/-O3/-Os with 218:19 at every
  level and 66:47 x6/29/41/0; -mcpu=v9 has 8/3/1/5 with no 66:47 or 218:19.
  Evidence file
  findings/FND-356243/evidence/clang-18-sparc-9x58-p521_scalar_set_b66.txt
  records the compiler version, commands, the branch table, the verbatim -O2
  line-218 excerpt, the emulation results and the x86-64 clang-18/gcc-13
  controls.
evidence_receipts:
  - claim: "p521_scalar_set_b66 (scalar_impl.h:209-224) computes hi = w[8] >> 9 at line 217 and ov = (int)(hi != 0) | p521_sc_gte_n(w) at line 218 with no branch in C; p521_u64_subb's non-native path at lines 64-69 computes (lo >> 63) at line 66."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned header at commit 5576d1da."
  - claim: "clang-18 18.1.3 --target=sparc with -DUSE_FORCE_WIDEMUL_INT128_STRUCT emits 15/34/44/6 conditional branches in the p521_scalar_set_b66 body at -O1/-O2/-O3/-Os, with 218:19 at every level and 66:47 x6/29/41/0; -mcpu=v9 emits 8/3/1/5 with neither site."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Compile-only assembly (-S) of unmodified headers through one wrapper probe; -Oz was not tested."
    evidence_path: "findings/FND-356243/evidence/clang-18-sparc-9x58-p521_scalar_set_b66.txt"
  - claim: "unicorn 2.1.4 SPARC32 emulation of the -O2 and -O3 objects on 128 66-byte inputs exercises both directions on 27/34 and 19/44 branches and returns r and *overflow correctly in 128/128 cases."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Emulation covers the -O2 and -O3 objects only; -O1/-Os objects were inspected statically, and the emulator stubs external memset calls and models ret/restore register windows."
    evidence_path: "findings/FND-356243/evidence/clang-18-sparc-9x58-p521_scalar_set_b66.txt"
  - claim: "p521_scalar_set_b66 is called by p521_scalar_set_b66_seckey at scalar_impl.h:229 and p521_scalar_set_b66_wide is inlined at line 222; the overflow bits 521..527 of byte 0 are hi = w[8] >> 9 at line 217."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned header."
  - claim: "p521/README.md:65-71 lists constant-time scalar arithmetic among the constant-time secret paths, and the pin carries constant_time_claim: true."
    pin_index: 2
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned README."
  - claim: "The task question asks whether scalar parsing sets overflow on non-zero bits 7..1 of byte 0 per P521_SC_BYTES; the arithmetic answer is yes (hi = w[8] >> 9 at line 217, ORed at line 218), and this record reports the constant-time lowering of that overflow computation."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned scalar.h and scalar_impl.h."
finder_confidence: 0.9
prior_art: "Checked merged records on main with MCP search on p521_scalar_set_b66 sparc, set_b66 overflow clang branch and sparc clang-18 carry branch; gh pr list --state all for 'set_b66 sparc' and open PRs for 'sparc'; a grep of drafts/FND-*.md for sparc; and duplicate_check on the finding title and both follow-up titles (all duplicate: false). FND-157627 (accepted) is Debian clang 14.0.6 SPARC V8 on p521_u64_subb in p521_sc_gte_n/set_b66/add/mul (different compiler version); FND-157629 is Debian clang 14.0.6 SPARC V8 on 21x25 set_bytes_limit; FND-354194, FND-354372, FND-352877, FND-354813, FND-355930 and FND-355766 are Ubuntu clang 18.1.3 --target=sparc records on other helpers/lines; FND-355575 is s390x p521_sc_gte_n. None reports the Ubuntu clang 18.1.3 --target=sparc 9x58 lowering of p521_scalar_set_b66 or its line 218/66 branches."
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar_impl.h"
    blob: "8278df4baf268279963cdadd4825db7f699ccb2d"
    lines: "209-224"
    symbol: "p521_scalar_set_b66"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar_impl.h#L209-L224"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar_impl.h"
    blob: "8278df4baf268279963cdadd4825db7f699ccb2d"
    lines: "59-70"
    symbol: "p521_u64_subb 32-bit halves path"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar_impl.h#L59-L70"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar_impl.h"
    blob: "8278df4baf268279963cdadd4825db7f699ccb2d"
    lines: "73-81"
    symbol: "p521_sc_gte_n"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar_impl.h#L73-L81"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar_impl.h"
    blob: "8278df4baf268279963cdadd4825db7f699ccb2d"
    lines: "226-234"
    symbol: "p521_scalar_set_b66_seckey caller at L229"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar_impl.h#L226-L234"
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
    target: "FND-157627"
    note: "Accepted Debian clang 14.0.6 SPARC V8 record for p521_u64_subb in p521_sc_gte_n/set_b66/set_b66_wide/add/mul; different compiler version."
  - type: "cites"
    target: "FND-354372"
    note: "Accepted Ubuntu clang 18.1.3 --target=sparc record for p521_scalar_is_one; sibling scalar helper."
follow_ups:
  - title: "Does clang-18 18.1.3 --target=sparc lower 9x58 p521_fe_impl_negate_unchecked lines 291-293 to secret branches?"
    question: "With Ubuntu clang 18.1.3 --target=sparc at -O1, -O2, -O3 and -Os (VERIFY off, default CPU, -mcpu=leon3, -mcpu=v8, -mcpu=v9) and -DUSE_FORCE_WIDEMUL_INT128_STRUCT, does the 9x58 p521_fe_impl_negate_unchecked (p521/src/field_9x58_impl.h:288-303) lower the subtract borrows at lines 291-293 to secret-dependent conditional branches, and does -mcpu=v9 remove them?"
    why: "This record covers p521_scalar_set_b66 and FND-354563 covers the 9x58 p521_fe_impl_normalize line 64; the 9x58 negate borrow chain on Ubuntu clang 18.1.3 --target=sparc is not measured, while the msp430 9x58 negate was filed as FND-353313."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-field-safegcd"]
    severity_guess: low
  - title: "Does clang-18 18.1.3 --target=sparc lower p521_scalar_is_even line 507 to a secret branch?"
    question: "With Ubuntu clang 18.1.3 --target=sparc at -O1, -O2, -O3 and -Os (VERIFY off, default CPU, -mcpu=leon3, -mcpu=v8, -mcpu=v9) and -DUSE_FORCE_WIDEMUL_INT128_STRUCT, does p521_scalar_is_even (p521/src/scalar_impl.h:505-508) lower return (int)((a->d[0] & 1ULL) == 0) at line 507 to a secret-dependent conditional branch, and does -mcpu=v9 remove it?"
    why: "FND-354372, FND-354194, FND-352877, FND-355930 and this record cover is_one, cond_negate, is_zero, scalar_add and set_b66 on Ubuntu clang 18.1.3 --target=sparc; p521_scalar_is_even at line 507 is not yet measured on this compiler and target."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-scalar-group-ecmult"]
    severity_guess: low
---

# clang-18 18.1.3 --target=sparc 9x58 p521_scalar_set_b66 branches on line-218 overflow terms

## What the text says

p521_scalar_set_b66 (scalar_impl.h:209-224) reads the 66-byte big-endian input,
sets hi = w[8] >> 9 (bits 7..1 of byte 0) at line 217, computes ov = (int)(hi
!= 0) | p521_sc_gte_n(w) at line 218, writes *overflow when non-null at line
219 and reduces with p521_scalar_set_b66_wide at line 222. Overflow is set
correctly on non-zero bits 7..1 of byte 0 and on values >= n.

## The issue

On Ubuntu clang 18.1.3 --target=sparc with the 9x58 backend the out-of-line
body has 15/34/44/6 conditional branches at -O1/-O2/-O3/-Os, with a branch at
line 218:19 at every level and 6/29/41/0 at line 66 from the inlined
p521_u64_subb. Both conditions are secret-derived. -mcpu=v9 drops to 8/3/1/5
with neither site; x86-64 has no branch on either term.

## Does it matter

No result changes: the reduced r and *overflow matched bin mod n and bin >= n
in 128/128 emulated inputs where 27/34 and 19/44 branches at -O2/-O3 took both
directions. An observer of timing, instruction path, branch state or power
learns whether the top bits 7..1 of byte 0 are set and the comparison borrow
pattern. The helper is called by p521_scalar_set_b66_seckey at line 229.

## What would fix it

Building for SPARC V9 (-mcpu=v9) removes the line 218 and line 66 branches at
all four levels; on SPARC V8 a volatile or arithmetic materialization of hi and
(lo >> 63) removes them without changing r or *overflow.

## Words I introduce

None; all identifiers used are pinned names from the manifest.

## Method

Read-only inspection at commit 5576d1da62415864b2046e0e208ad63f89d95258; blobs
were checked with git hash-object against baseline/external/PIN-EXT-ext-libsecp521r1.md.
The pinned headers were compiled compile-only with clang-18 18.1.3
--target=sparc at -O1/-O2/-O3/-Os with -g1 for default CPU, -mcpu=leon3,
-mcpu=v8 and -mcpu=v9 with -DUSE_FORCE_WIDEMUL_INT128_STRUCT; conditional
branches in the out-of-line p521_scalar_set_b66 body were attributed to source
lines from the .loc directives. The -O2 and -O3 objects were then executed
under unicorn 2.1.4 in SPARC32 big-endian mode on 128 66-byte inputs
(boundaries including n-1, n, n+1, p and the 2^528-1 top, plus 120 random),
recording taken/not-taken directions and checking r and *overflow. Controls:
clang-18 x86-64 and gcc-13 x86-64 with the same probe.

## Results

| build | -O1 | -O2 | -O3 | -Os |
|---|---|---|---|---|
| default, 9x58 | 15 (66x6,218,213,219,76x2,180,189,196,96) | 34 (66x30,213,219,218,180) | 44 (66x42,219,218) | 6 (213,219,218,180,189,196) |
| leon3, 9x58 | 19 | 34 | 44 | 6 |
| v8, 9x58 | 15 | 34 | 44 | 6 |
| v9, 9x58 | 8 (213,76x2,219,180,189,196,96) | 3 (213,219,180) | 1 (219) | 5 (213,219,180,189,196) |

Emulation: at -O2 27 of 34 branches and at -O3 19 of 44 branches were taken on
some inputs and not on others; r and *overflow matched in 128/128 cases at
both levels. Static controls at -O2: clang-18 x86-64 3 branches (213, 180 loop
latches and the 219 NULL check); gcc-13 x86-64 6 (213, 180, 189, 196 loop
latches, the 219 NULL check and a check at 224:1); neither branches on line
218 or line 66.
