---
id: "FND-356044"
type: "finding"
title: "clang-18 18.1.3 --target=sparc 21x25 p521_fe_impl_normalize line-56 secret branches"
summary: "In libsecp521r1 at 5576d1da, Ubuntu clang 18.1.3 --target=sparc lowers the line 56 terms (t[20] == P521_FE_TOPM) & (m == P521_FE_M) of 21x25 p521_fe_impl_normalize to two secret branches at -O1/-O2/-O3/-Os; -mcpu=v9 0; x86-64 branchless."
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
task: "TASK-109329"
lease: "LSE-407306"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: >-
  Fits the low row of policy/severity.yaml: a concrete constant-time deviation
  with no path to a wrong result. p521/README.md:65-71 lists the 21x25
  Mersenne field among the constant-time secret paths and the pin carries
  constant_time_claim: true. The 21x25 p521_fe_impl_normalize
  (field_21x25_impl.h:41-68) folds carries and at line 56 computes x = (t[20]
  >> 21) | (uint32_t)((int)(t[20] == P521_FE_TOPM) & (int)(m == P521_FE_M)),
  the canonical reduction that maps p = 2^521 - 1 to zero, with no branch in C.
  On 32-bit SPARC V8 with clang 18.1.3 the equality terms lower to two
  conditional be branches at line 56 whose direction is whether the folded
  limbs are all P521_FE_M and the top limb P521_FE_TOPM, so an observer of
  timing, instruction path, branch state or power learns whether the
  normalized secret field element is p (or the all-ones pattern). Returned
  limbs are unchanged and canonical; kept low following the accepted Debian
  Clang 19.1.7 SPARC V8 record FND-147807 for the same line 56 and the
  accepted clang-18 18.1.3 --target=sparc 9x58 normalize record FND-354563.
claim: >-
  In rbitcoin-org/libsecp521r1 at PIN-EXT-ext-libsecp521r1 commit
  5576d1da62415864b2046e0e208ad63f89d95258 (constant_time_claim: true), the
  21x25 p521_fe_impl_normalize (p521/src/field_21x25_impl.h:41-68) copies
  r->n[0..20] at lines 44-53 while accumulating m &= t[i], masks the top limb
  and folds its high bit into t[0] at lines 46-47, then at line 56 computes
  x = (t[20] >> 21) | (uint32_t)((int)(t[20] == P521_FE_TOPM) & (int)(m ==
  P521_FE_M)), adds x at line 58, folds a second time and masks to canonical
  limbs. The C source has no conditional branch on the equality terms.
  Compiled compile-only (-S, -g1, VERIFY off, EXHAUSTIVE_TEST_ORDER off) with
  Ubuntu clang 18.1.3 (1ubuntu1) --target=sparc, which selects the 32-bit
  SPARC V8 instruction set, with the default 21x25 backend (no
  -DUSE_FORCE_WIDEMUL_INT128_STRUCT), a noinline wrapper void
  w1858_normalize(p521_fe *a) { p521_fe_impl_normalize(a); } has at -O1 and
  -Os 6 conditional branches (loop latches at lines 44, 49, 59, 66 plus the
  two line 56 branches), at -O2 4 branches (loop latches at 49 and 59 plus the
  two line 56 branches) and at -O3 exactly 2 branches, both at
  field_21x25_impl.h:56 (loops unrolled). The default CPU, -mcpu=leon3 and
  -mcpu=v8 give the same counts. With -mcpu=v9 all four configurations drop
  the line 56 branches (4 branches at -O1 and -Os, 2 loop latches at -O2, 0 at
  -O3), which identifies the line 56 branches as code generation for
  value-dependent comparisons. Dynamic check: the -O2 and -O3 objects were
  emulated under unicorn 2.1.4 SPARC32 big-endian on 100 21-limb inputs (0, 1,
  p-1, p, 2^520, 2^521, 2^522-1, the all-ones P521_FE_M/P521_FE_TOPM pattern
  and 90 random values); both line 56 branches were taken on some inputs and
  not taken on others, and the normalized limbs matched v mod p in 100/100
  cases. Controls with the same probe: clang-18 x86-64 -O2 has 0 conditional
  branches in the wrapper body; gcc-13 x86-64 -O2 has 0.
targets:
  - "IMP-ext-libsecp521r1"
  - "COD-ext-libsecp521r1-field-safegcd"
  - "COD-ext-libsecp521r1-scalar-group-ecmult"
assumptions:
  - "Target is a 32-bit SPARC V8/V9 processor compiled with Ubuntu clang 18.1.3 --target=sparc (default CPU, -mcpu=leon3, -mcpu=v8 or -mcpu=v9) at -O1, -O2, -O3 or -Os, VERIFY off, default 21x25 field backend."
  - "All source inspection is read-only at commit 5576d1da62415864b2046e0e208ad63f89d95258; the compiler was invoked compile-only (-S) on unmodified headers with a declarative-only freestanding libc header shim, and the emitted objects were executed only inside the unicorn SPARC32 emulator; no upstream test, script or binary was linked or run."
  - "An observer able to measure timing, instruction count, branch predictor state or power during a call of p521_fe_normalize learns whether the folded secret field element has all low limbs P521_FE_M and top limb P521_FE_TOPM; the normalized output is unchanged and canonical."
evidence: >-
  Compile-only assembly audit and unicorn emulation of unmodified
  rbitcoin-org/libsecp521r1 at commit
  5576d1da62415864b2046e0e208ad63f89d95258. git hash-object matched the pinned
  manifest baseline/external/PIN-EXT-ext-libsecp521r1.md:
  p521/src/field_21x25_impl.h 0ba766e7357c1d18aebd5e841677ca7de5f9924e,
  p521/src/field_impl.h 9f6f1c1bad342f4ead756bc1c4dcf19c797b9d46,
  p521/README.md 7a31248104e815790ffd60f8a6753c8530e94a42. clang-18 18.1.3
  --target=sparc -S, 21x25 backend: the w1858_normalize wrapper body has 6/4/2/6
  conditional branches at -O1/-O2/-O3/-Os with 2/2/2/2 at
  field_21x25_impl.h:56; -mcpu=v9 has 4/2/0/4 and no line 56 branch. Evidence
  file findings/FND-356044/evidence/clang-18-sparc-21x25-p521_fe_impl_normalize.txt
  records the compiler version, commands, the branch table, the verbatim -O2
  body, the emulation results and the x86-64 clang-18/gcc-13 controls.
evidence_receipts:
  - claim: "21x25 p521_fe_impl_normalize (field_21x25_impl.h:41-68) computes x = (t[20] >> 21) | (uint32_t)((int)(t[20] == P521_FE_TOPM) & (int)(m == P521_FE_M)) at line 56 with no branch in C."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned header at commit 5576d1da."
  - claim: "clang-18 18.1.3 --target=sparc with the default 21x25 backend emits 6/4/2/6 conditional branches in the w1858_normalize wrapper at -O1/-O2/-O3/-Os, with two at field_21x25_impl.h:56 at every level; -mcpu=v9 removes the line 56 branches (4/2/0/4)."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Compile-only assembly (-S) of unmodified headers through one wrapper probe; -Oz was not tested."
    evidence_path: "findings/FND-356044/evidence/clang-18-sparc-21x25-p521_fe_impl_normalize.txt"
  - claim: "unicorn 2.1.4 SPARC32 emulation of the -O2 and -O3 objects on 100 21-limb inputs exercises both directions of the two line 56 branches and returns v mod p in 100/100 cases."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Emulation covers the -O2 and -O3 objects only; -O1/-Os objects were inspected statically."
    evidence_path: "findings/FND-356044/evidence/clang-18-sparc-21x25-p521_fe_impl_normalize.txt"
  - claim: "p521_fe_normalize is called at ecdh/main_impl.h:74-75, silentpayments/main_impl.h:81-82 and 584-589, schnorrsig/main_impl.h:319-322, ellsq/main_impl.h:438 and ecdsa_impl.h:193-194; ecdh and silent payments call it on secret points."
    pin_index: 1
    method: "source"
    result: "supports"
    limitations: "Read-only grep of the p521 tree; module headers other than silentpayments are not listed in the pin and are cited by path and line."
  - claim: "p521/README.md:65-71 lists constant-time 21x25 field operations among the constant-time secret paths, and the pin carries constant_time_claim: true."
    pin_index: 2
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned README."
  - claim: "FND-147807 reports the same line 56 branches only under Debian Clang 19.1.7; this record is Ubuntu clang 18.1.3."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Read-only comparison with the merged record title and summary."
finder_confidence: 0.9
prior_art: "Checked merged records on main with MCP search on p521_fe_impl_normalize sparc, 21x25 normalize clang branch and sparc clang-18 secret branch; gh pr list --state all for 'fe_impl_normalize' and open PRs for 'sparc'; a grep of drafts/FND-*.md for sparc; and duplicate_check on the finding title and both follow-up titles (all duplicate: false). FND-147807 (accepted) is Debian Clang 19.1.7 SPARC V8 on 21x25 p521_fe_impl_normalize line 56, a different compiler version; FND-354563 is Ubuntu clang 18.1.3 --target=sparc for the 9x58 p521_fe_impl_normalize line 64 (different width and line); FND-157628 is Debian clang 14.0.6 SPARC V8 on 21x25 normalizes_to_zero; FND-343869 is SPARC V8 clang 18/22 on int128_struct carries; FND-298636 and FND-174314 are clang-18 AVR and avr-gcc 21x25 normalize records. None reports Ubuntu clang 18.1.3 --target=sparc lowering of the 21x25 p521_fe_impl_normalize line 56."
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/field_21x25_impl.h"
    blob: "0ba766e7357c1d18aebd5e841677ca7de5f9924e"
    lines: "41-68"
    symbol: "p521_fe_impl_normalize"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_21x25_impl.h#L41-L68"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/field_impl.h"
    blob: "9f6f1c1bad342f4ead756bc1c4dcf19c797b9d46"
    lines: "86-93"
    symbol: "p521_fe_normalize wrapper"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_impl.h#L86-L93"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/README.md"
    blob: "7a31248104e815790ffd60f8a6753c8530e94a42"
    lines: "65-71"
    symbol: "Constant-time secret paths"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/README.md#L65-L71"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/modules/silentpayments/main_impl.h"
    blob: "6c109d312c71c08a3f45acb6a9fe7493c84b7fb6"
    lines: "75-85"
    symbol: "p521_fe_normalize call sites at L81-82"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modules/silentpayments/main_impl.h#L75-L85"
links:
  - type: "about"
    target: "IMP-ext-libsecp521r1"
  - type: "about"
    target: "COD-ext-libsecp521r1-field-safegcd"
  - type: "cites"
    target: "FND-147807"
    note: "Accepted Debian Clang 19.1.7 SPARC V8 record for the same 21x25 p521_fe_impl_normalize line 56; different compiler version."
  - type: "cites"
    target: "FND-354563"
    note: "Accepted Ubuntu clang 18.1.3 --target=sparc record for the 9x58 p521_fe_impl_normalize line 64; different width and line."
  - type: "cites"
    target: "FND-157628"
    note: "Accepted Debian clang 14.0.6 SPARC V8 record for 21x25 normalizes_to_zero; different compiler version and helper."
  - type: "cites"
    target: "FND-343869"
    note: "Accepted SPARC V8 clang 18 and 22 record for int128_struct carries; different source path."
follow_ups:
  - title: "Does clang-18 18.1.3 --target=sparc lower 21x25 set_bytes_limit line 196 to secret branches?"
    question: "With Ubuntu clang 18.1.3 --target=sparc at -O1, -O2, -O3 and -Os (VERIFY off, default CPU, -mcpu=leon3, -mcpu=v8, -mcpu=v9) and the default 21x25 backend, does p521_fe_impl_set_bytes_limit (p521/src/field_21x25_impl.h:191-198) lower the overflow equality terms at line 196 to secret-dependent conditional branches, and does -mcpu=v9 remove them?"
    why: "FND-157629 is Debian clang 14.0.6 SPARC V8 on 21x25 set_bytes_limit and FND-298636 is clang-18 AVR; no record compiles Ubuntu clang 18.1.3 --target=sparc for the 21x25 set_bytes_limit overflow terms, and this record is 21x25 normalize."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-field-safegcd"]
    severity_guess: low
  - title: "Does clang-18 18.1.3 --target=sparc branch at line 156 in direct callers of 9x58 p521_fe_normalizes_to_zero?"
    question: "With Ubuntu clang 18.1.3 --target=sparc at -O1, -O2, -O3 and -Os (VERIFY off, default CPU, -mcpu=leon3, -mcpu=v8, -mcpu=v9) and -DUSE_FORCE_WIDEMUL_INT128_STRUCT, do direct callers of p521_fe_normalizes_to_zero beyond p521_fe_equal (for example p521_fe_impl_inv at field_impl.h:307/318 and silentpayments) inline the line 156 return as a secret branch, and does -mcpu=v9 remove it?"
    why: "FND-354813 covers p521_fe_equal's inline of the 9x58 line 156 return and FND-147807/FND-354563 cover normalize; no record enumerates the other direct callers of p521_fe_normalizes_to_zero on this compiler and target."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-field-safegcd"]
    severity_guess: low
---

# clang-18 18.1.3 --target=sparc 21x25 p521_fe_impl_normalize line-56 secret branches

## What the text says

The 21x25 p521_fe_impl_normalize (field_21x25_impl.h:41-68) folds the 21
25-bit limbs, accumulates m &= t[i], and at line 56 computes x = (t[20] >> 21)
| (uint32_t)((int)(t[20] == P521_FE_TOPM) & (int)(m == P521_FE_M)) with no
branch in C. That term adds one when the folded value is p = 2^521 - 1.

## The issue

On Ubuntu clang 18.1.3 --target=sparc the wrapper has 6/4/2/6 conditional
branches at -O1/-O2/-O3/-Os, with two at line 56 at every level; at -O3 they
are the only branches. Both compare folded secret limbs against P521_FE_TOPM
and P521_FE_M. -mcpu=v9 removes the line 56 branches (4/2/0/4), and x86-64
clang-18 and gcc-13 are branchless.

## Does it matter

No output changes: normalizing p still yields canonical zero, checked in
100/100 emulated inputs where both line 56 branches took both directions. An
observer of timing, instruction path, branch state or power learns whether the
folded secret element equals p. p521_fe_normalize is called on the secret
shared-secret and ECDH points at ecdh/main_impl.h:74-75 and
silentpayments/main_impl.h:81-82.

## What would fix it

Building for SPARC V9 (-mcpu=v9) removes the line 56 branches at all four
levels; on SPARC V8 a volatile or arithmetic materialization of the two
equality terms at line 56 removes them without changing the result.

## Words I introduce

None; all identifiers used are pinned names from the manifest.

## Method

Read-only inspection at commit 5576d1da62415864b2046e0e208ad63f89d95258; blobs
were checked with git hash-object against baseline/external/PIN-EXT-ext-libsecp521r1.md.
The pinned headers were compiled compile-only with clang-18 18.1.3
--target=sparc at -O1/-O2/-O3/-Os with -g1 for default CPU, -mcpu=leon3,
-mcpu=v8 and -mcpu=v9 with the default 21x25 backend; conditional branches in
the wrapper body were attributed to source lines by llvm-addr2line on the
objects. The -O2 and -O3 objects were then executed under unicorn 2.1.4 in
SPARC32 big-endian mode on 100 21-limb inputs (boundaries including p,
p-1 and the all-ones pattern, plus 90 random), recording taken/not-taken
directions and checking the normalized limbs against v mod p. Controls:
clang-18 x86-64 and gcc-13 x86-64 with the same probe.

## Results

| build | -O1 | -O2 | -O3 | -Os |
|---|---|---|---|---|
| default, 21x25 | 6 (44,49,56x2,59,66) | 4 (49,56x2,59) | 2 (56x2) | 6 (44,49,56x2,59,66) |
| leon3, 21x25 | 6 | 4 | 2 | 6 |
| v8, 21x25 | 6 | 4 | 2 | 6 |
| v9, 21x25 | 4 (44,49,59,66) | 2 (49,59) | 0 | 4 (44,49,59,66) |

Emulation: at -O2 all four branches and at -O3 both line 56 branches were
taken on some inputs and not on others; normalized limbs matched v mod p in
100/100 cases at both levels. Static controls: clang-18 x86-64 0 conditional
branches in the wrapper body; gcc-13 x86-64 0.
