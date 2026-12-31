---
id: "FND-353209"
type: "finding"
title: "clang-18 18.1.3 --target=msp430 lowers the 9x58 p521_fe_impl_add loop to nine secret jeq branches"
summary: "In libsecp521r1 at 5576d1da, clang-18 18.1.3 --target=msp430 -DUSE_FORCE_WIDEMUL_INT128_STRUCT lowers the nine-iteration r->n[i] += a->n[i] loop in p521_fe_impl_add (field_9x58_impl.h:327) to a secret jeq at -O1..-Os and nine jeq at -O2/-O3; the 21x25 default has only the loop latch."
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
task: "TASK-109343"
lease: "LSE-404159"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: >-
  Fits the low row of policy/severity.yaml: a concrete constant-time deviation
  with no path to a wrong result. p521/README.md:65-71 lists the 9x58 and 21x25
  Mersenne fields and constant-time secret paths among the security highlights
  and the pin carries constant_time_claim: true. p521_fe_impl_add is called
  from p521_gej_impl_double at group_impl.h:478, :484 and :487, reached from
  p521_ecmult_gen at ecmult_gen_impl.h:103 and p521_ecmult_const at
  ecmult_const_impl.h:109 on secret scalars. On 16-bit MSP430 with clang 18.1.3
  at -O2 and -O3 each of the nine 64-bit limb additions at
  field_9x58_impl.h:327 lowers to a jeq whose direction is selected by the
  secret limb words and their carry, and at -O1 and -Os one such jeq remains
  beside the public loop latch. Returned values are unchanged; kept low
  following the merged 9x58 add findings FND-283897 (msp430-elf-gcc 9.3.1) and
  FND-289949 (or1k-elf-gcc 13.2.0) and the merged clang-18 msp430 findings
  FND-306732 and FND-343672.
claim: >-
  In rbitcoin-org/libsecp521r1 at PIN-EXT-ext-libsecp521r1 commit
  5576d1da62415864b2046e0e208ad63f89d95258 (constant_time_claim: true),
  p521_fe_impl_add (p521/src/field_9x58_impl.h:324-329) is a nine-iteration
  loop whose body is r->n[i] += a->n[i] at line 327, with no conditional
  branch in the C source; p521_fe_add (p521/src/field_impl.h:245-253) calls it
  at line 249 after verifying the magnitude sum at line 248. The 9x58 backend
  is selected by -DUSE_FORCE_WIDEMUL_INT128_STRUCT. Compiled with Ubuntu clang
  18.1.3 (1ubuntu1), --target=msp430, -ffreestanding, VERIFY off and
  EXHAUSTIVE_TEST_ORDER off at -O1, -O2, -O3 and -Os, a noinline wrapper
  int w1840_fe_add(p521_fe *r, const p521_fe *a) { p521_fe_add(r, a); return 0; }
  has two conditional branches at -O1 and -Os: the public line 326 loop latch
  and one jeq at line 327; at -O2 and -O3 the loop is unrolled and the body has
  nine conditional branches, all jeq attributed by .loc to line 327, one per
  64-bit limb addition. Each jeq follows a cmp of a 16-bit word sum against the
  original word (mov r8, r10; add 2(r13), r10; add r11, r10; cmp r8, r10; jeq)
  and selects the mov #1, rN; bic carry fixup, so its direction depends on the
  secret limb word and the carry from the lower word. With the same probe at
  -O1..-Os the default USE_FORCE_WIDEMUL_INT64 (21x25) build has one branch at
  field_21x25_impl.h line 251 (the loop latch) at -O1, -O2 and -Os and none at
  -O3; clang-18 for x86-64 and clang-18 for AVR are branchless in the wrapper
  body, and gcc-13 13.3.0 x86-64 has only the line 326 loop latch. No
  execution, timing capture or emulation was performed.
targets:
  - "IMP-ext-libsecp521r1"
  - "COD-ext-libsecp521r1-field-safegcd"
assumptions:
  - "Target is a 16-bit MSP430 processor compiled with Ubuntu clang 18.1.3 (1ubuntu1) --target=msp430 at -O1, -O2, -O3 or -Os, -ffreestanding, -DUSE_FORCE_WIDEMUL_INT128_STRUCT, VERIFY off, EXHAUSTIVE_TEST_ORDER off; this selects the 9x58 field backend."
  - "All source inspection is read-only at commit 5576d1da62415864b2046e0e208ad63f89d95258; the compiler was invoked compile-only (-S) on unmodified headers with declarative-only freestanding libc header shims (prototypes for memcpy, memset, malloc, free, abort, printf, fprintf, stderr), and no upstream test, script or binary was linked or executed."
  - "An observer able to measure timing, instruction count, branch predictor state or power during a call of p521_fe_impl_add learns from the jeq directions carry bits of the secret limb sums; returned values are unchanged."
evidence: >-
  Compile-only assembly audit of unmodified rbitcoin-org/libsecp521r1 at
  commit 5576d1da62415864b2046e0e208ad63f89d95258. git hash-object matched
  the pinned manifest: p521/src/field_9x58_impl.h
  9add48b40288726187fb58d64249f0a3587b246b, p521/src/field_9x58.h
  f674335c7fd63473cfa05f61854f4f1e20b59d88, p521/src/field.h
  efe0d041af7df28dacd3845e060377612aa9033d, p521/src/field_impl.h
  9f6f1c1bad342f4ead756bc1c4dcf19c797b9d46, p521/src/group_impl.h
  e4879a33d4acb762f2fd5531d3a1b34d925a21b7, p521/src/ecmult_gen_impl.h
  4aff7f1cfacda0895129a00726ce293943824a68, p521/src/ecmult_const_impl.h
  9873ecf5e63834a4207bb501beac3e371c8aac2c, p521/README.md
  7a31248104e815790ffd60f8a6753c8530e94a42. The wrapper probe includes the
  unmodified headers with VERIFY off and -DUSE_FORCE_WIDEMUL_INT128_STRUCT.
  clang-18 18.1.3 --target=msp430 -g1 -S: the w1840_fe_add wrapper has 2
  conditional branches at -O1 and -Os (line 326 loop latch and line 327 jeq)
  and 9 jeq at line 327 at -O2 and -O3. Evidence file
  findings/FND-353209/evidence/clang-18-msp430-p521_fe_impl_add.txt records
  commands, compiler versions, the per-optimization-level and per-width branch
  table, the verbatim -O2 excerpt and the controls (21x25 default at the same
  compiler, clang-18 x86-64, gcc-13 x86-64, clang-18 AVR).
evidence_receipts:
  - claim: "p521_fe_impl_add (field_9x58_impl.h:324-329) is a nine-iteration loop with body r->n[i] += a->n[i] at line 327 and no conditional branch; p521_fe_add (field_impl.h:245-253) calls it at line 249 after the magnitude check at line 248."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned headers at commit 5576d1da."
  - claim: "clang-18 18.1.3 --target=msp430 emits 2 conditional branches in the w1840_fe_add wrapper at -O1 and -Os (line 326 loop latch and one jeq at line 327) and 9 jeq at line 327 at -O2 and -O3; each jeq follows a cmp of a 16-bit word sum against the original word and selects the carry fixup."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Compile-only assembly (-S) of unmodified headers through one wrapper probe; no execution, simulation or dynamic branch count was made."
    evidence_path: "findings/FND-353209/evidence/clang-18-msp430-p521_fe_impl_add.txt"
  - claim: "p521_fe_impl_add is called from p521_gej_impl_double at group_impl.h:478, :484 and :487, reached from p521_gej_double at ecmult_gen_impl.h:103 and ecmult_const_impl.h:109 on secret scalars."
    pin_index: 4
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned call sites; ecmult_gen_impl.h and ecmult_const_impl.h are listed in the PIN-EXT-ext-libsecp521r1 path manifest and were hashed against it."
  - claim: "p521/README.md:65-71 lists the Mersenne fields among constant-time secret paths and the pin has constant_time_claim: true; the 21x25 default has only the line 251 loop latch (0 at -O3); clang-18 x86-64 and AVR are branchless and gcc-13 x86-64 has only the line 326 latch."
    pin_index: 7
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned README plus the same compile-only probe on the control targets."
finder_confidence: 0.9
prior_art: "Checked merged records on main (refs/remotes/upstream/main) with MCP search on p521_fe_impl_add, clang msp430 fe_impl_add, msp430 fe_add and fe_impl_add clang-18 msp430; the lane drafts and wNNN_progress notes; gh pr list --state all for 'fe_impl_add msp430' and 'msp430 in:title'; and duplicate_check on the finding title and both follow-up titles. FND-283897 (merged) is msp430-elf-gcc 9.3.1 lowering 9x58 p521_fe_impl_add to five secret branches; FND-289949 (merged) is or1k-elf-gcc 13.2.0 on the same function; FND-285307 and FND-285427 (merged) are msp430-elf-gcc on p521_fe_impl_add_int; FND-306732 (merged) is clang-18 18.1.8 msp430 9x58 p521_fe_impl_cmov and FND-343672 (merged) is clang 18/22 msp430 9x58 p521_modinv64; FND-170289 (merged) is clang 19.1.7 msp430 on scalar helpers; GRV-194146 is a clang-18 MSP430 null result on add_int. None reports clang-18 18.1.3 msp430 lowering of p521_fe_impl_add; the compiler version and target pair for this function is new."
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/field_9x58_impl.h"
    blob: "9add48b40288726187fb58d64249f0a3587b246b"
    lines: "324-329"
    symbol: "p521_fe_impl_add"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h#L324-L329"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/field_9x58.h"
    blob: "f674335c7fd63473cfa05f61854f4f1e20b59d88"
    lines: "12-19"
    symbol: "P521_FE_M, P521_FE_TOPM and p521_fe"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58.h#L12-L19"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/field_impl.h"
    blob: "9f6f1c1bad342f4ead756bc1c4dcf19c797b9d46"
    lines: "244-253"
    symbol: "p521_fe_add wrapper"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_impl.h#L244-L253"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/field.h"
    blob: "efe0d041af7df28dacd3845e060377612aa9033d"
    lines: "64-67"
    symbol: "p521_fe_add dispatch"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field.h#L64-L67"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/group_impl.h"
    blob: "e4879a33d4acb762f2fd5531d3a1b34d925a21b7"
    lines: "467-499"
    symbol: "p521_gej_impl_double"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/group_impl.h#L467-L499"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/ecmult_gen_impl.h"
    blob: "4aff7f1cfacda0895129a00726ce293943824a68"
    lines: "95-108"
    symbol: "p521_gej_double call at line 103"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/ecmult_gen_impl.h#L95-L108"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/ecmult_const_impl.h"
    blob: "9873ecf5e63834a4207bb501beac3e371c8aac2c"
    lines: "104-114"
    symbol: "p521_gej_double call at line 109"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/ecmult_const_impl.h#L104-L114"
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
    target: "COD-ext-libsecp521r1-field-safegcd"
  - type: "cites"
    target: "FND-283897"
    note: "Merged msp430-elf-gcc 9.3.1 finding on the same 9x58 function (five secret branches); this record is clang-18 18.1.3 with nine at -O2/-O3."
  - type: "cites"
    target: "FND-289949"
    note: "Merged or1k-elf-gcc 13.2.0 finding on the same 9x58 function; different compiler and target."
  - type: "cites"
    target: "FND-306732"
    note: "Merged clang-18 msp430 9x58 p521_fe_impl_cmov finding; same compiler and target family, different function."
  - type: "cites"
    target: "FND-343672"
    note: "Merged clang 18/22 msp430 9x58 p521_modinv64 carry finding; same compiler and target family, different functions."
  - type: "cites"
    target: "FND-170289"
    note: "Merged clang 19.1.7 msp430 finding on scalar carry helpers; different compiler version and pinned lines."
follow_ups:
  - title: "Does clang-18 18.1.3 --target=msp430 lower the 9x58 p521_fe_impl_negate_unchecked borrows to secret jeq branches?"
    question: "With clang-18 18.1.3 --target=msp430 -DUSE_FORCE_WIDEMUL_INT128_STRUCT at -O1, -O2, -O3 and -Os (VERIFY off), does p521_fe_impl_negate_unchecked (p521/src/field_9x58_impl.h:286-294) lower its 64-bit limb subtractions to cmp/jeq secret branches, and how do the counts compare with p521_fe_impl_add?"
    why: "Merged FND-285264 is msp430-elf-gcc 9.3.1 and FND-290211 is or1k-elf-gcc 13.2.0 on 9x58 negate_unchecked; no record gives the clang-18 18.1.3 msp430 lowering of the same function."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-field-safegcd"]
    severity_guess: low
  - title: "Does clang-18 18.1.3 --target=msp430 lower the 9x58 p521_fe_impl_sub2_unchecked borrows to secret jeq branches?"
    question: "With clang-18 18.1.3 --target=msp430 -DUSE_FORCE_WIDEMUL_INT128_STRUCT at -O1, -O2, -O3 and -Os (VERIFY off), does p521_fe_impl_sub2_unchecked (p521/src/field_9x58_impl.h:306-314) lower its 64-bit limb operations to cmp/jeq secret branches, and how many per level?"
    why: "Merged FND-284265 is msp430-elf-gcc 9.3.1 and FND-289640 is or1k-elf-gcc 13.2.0 on 9x58 sub2_unchecked; no record gives the clang-18 18.1.3 msp430 lowering of the same function."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-field-safegcd"]
    severity_guess: low
---

# clang-18 18.1.3 --target=msp430 lowers the 9x58 p521_fe_impl_add loop to nine secret jeq branches

## What the text says

p521_fe_impl_add (p521/src/field_9x58_impl.h lines 324-329) adds one 9x58 field element to
another with a nine-iteration loop whose body is r->n[i] += a->n[i] at line 327; the C source
has no conditional branch. The p521_fe_add wrapper (p521/src/field_impl.h lines 245-253)
checks the magnitude sum at line 248, calls p521_fe_impl_add at line 249, then updates
magnitude and normalized. The for loop sums all nine limbs as the task question requires.

## The issue

With clang 18.1.3 --target=msp430 and -DUSE_FORCE_WIDEMUL_INT128_STRUCT, -O2 and -O3 unroll
the loop and emit nine jeq at line 327, one per 64-bit limb addition. -O1 and -Os keep the
line 326 loop latch and one jeq at line 327. Each jeq follows a cmp of a 16-bit word sum
against the original word and selects the carry fixup, so it tests the secret limb words
and the carry from the lower word. The 21x25 default has only its line 251 loop latch.

## Does it matter

p521_gej_impl_double adds field elements at group_impl.h lines 478, 484 and 487, reached
from ecmult_gen_impl.h line 103 and ecmult_const_impl.h line 109 on secret scalars;
README.md lines 65-71 claim constant-time secret paths. An observer learns limb-sum carry
bits; returned values are unchanged.

## What would fix it

Restate the addition so the compiler does not test each carry, for example with a barrier or
inline carry code, or document that the 16-bit MSP430 build is not constant-time here.

## Words I introduce

- 9x58: the nine-limb uint64 Mersenne field backend selected by
  -DUSE_FORCE_WIDEMUL_INT128_STRUCT.
- 21x25: the 21-limb uint32 default backend on 16-bit and 32-bit targets.
- jeq: MSP430 conditional jump-if-equal emitted on the carry test.
- carry fixup: the mov #1, rN; bic sequence that propagates the carry into the next word.

## Prior art and differences

FND-283897 (merged) is msp430-elf-gcc 9.3.1 lowering 9x58 p521_fe_impl_add to five secret
branches; FND-289949 (merged) is or1k-elf-gcc 13.2.0 on the same function; FND-285307 and
FND-285427 (merged) are msp430-elf-gcc on p521_fe_impl_add_int; FND-306732 (merged) is
clang-18 18.1.8 msp430 9x58 p521_fe_impl_cmov; FND-343672 (merged) is clang 18/22 msp430 9x58
p521_modinv64 carries; FND-170289 (merged) is clang 19.1.7 msp430 on scalar helpers;
GRV-194146 is a clang-18 MSP430 null result on add_int. None reports clang-18 18.1.3 msp430
lowering of p521_fe_impl_add; the count of one jeq at -O1/-Os and nine at -O2/-O3 is new for
this compiler and target.

## Scope and method

Compile-only assembly audit of unmodified rbitcoin-org/libsecp521r1 at commit
5576d1da62415864b2046e0e208ad63f89d95258; nothing was linked or executed. Wrapper int
w1840_fe_add(p521_fe *r, const p521_fe *a) { p521_fe_add(r, a); return 0; } includes the
unmodified pinned field_impl.h with VERIFY off, -g1, compile-only (-S). Counts are
conditional branch instructions in the wrapper body attributed by .loc:

| clang-18 18.1.3 --target=msp430 | -O1 | -O2 | -O3 | -Os |
| --- | --- | --- | --- | --- |
| -DUSE_FORCE_WIDEMUL_INT128_STRUCT (9x58) | 2 (326 latch, 327 jeq) | 9 at 327 | 9 at 327 | 2 (326 latch, 327 jeq) |
| default 21x25 | 1 at 251 | 1 at 251 | 0 | 1 at 251 |

The nine -O2 branches at line 327 are one jeq per unrolled limb addition; the -O1 and -Os
jeq at line 327 is the carry test inside the loop. The -O2 excerpt is kept verbatim in
findings/FND-353209/evidence/clang-18-msp430-p521_fe_impl_add.txt together with commands,
compiler version lines and controls (21x25 default at the same compiler, clang-18 x86-64,
gcc-13 x86-64 with only the line 326 latch, and clang-18 AVR with none). Only -O1, -O2, -O3
and -Os were compiled; no dynamic branch count or timing was measured.
