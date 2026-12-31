---
id: "FND-353466"
type: "finding"
title: "clang-18 18.1.3 --target=msp430 lowers 9x58 p521_fe_equal to 27 secret branches at -O2/-O3"
summary: "In libsecp521r1 at 5576d1da, clang-18 18.1.3 --target=msp430 -DUSE_FORCE_WIDEMUL_INT128_STRUCT compiles the 9x58 p521_fe_equal wrapper to 27 conditional branches at -O2/-O3 (18 at field_9x58_impl.h:327, 9 at :145-153), 14 at -O1 and 5 at -Os; controls x86-64 clang-18 branchless."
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
task: "TASK-109349"
lease: "LSE-404459"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: >-
  Fits the low row of policy/severity.yaml: a concrete constant-time deviation
  with no path to a wrong result. p521/README.md:65-71 lists the 9x58 and 21x25
  Mersenne fields among the constant-time secret paths and the pin carries
  constant_time_claim: true. p521_fe_equal (p521/src/field_impl.h:25-35) is the
  constant-time equality helper built from p521_fe_negate, p521_fe_add and
  p521_fe_normalizes_to_zero; it is called from the group equality checks at
  group_impl.h:348, :360, :362, :410, :415 and :429 and from the schnorrsig
  verification at modules/schnorrsig/main_impl.h:323. On 16-bit MSP430 with
  clang 18.1.3 at -O2 and -O3 the wrapper body has 27 conditional branches
  whose directions depend on secret limb words and carries, so the bitwise
  OR/XOR reduction the task asks about is not preserved by the compiler.
  Returned values are unchanged; kept low following the merged clang-18 AVR
  fe_equal finding FND-296974 and the 9x58 normalizes_to_zero findings
  FND-273981 (sh-elf) and FND-274803 (avr-gcc).
claim: >-
  In rbitcoin-org/libsecp521r1 at PIN-EXT-ext-libsecp521r1 commit
  5576d1da62415864b2046e0e208ad63f89d95258 (constant_time_claim: true),
  p521_fe_equal (p521/src/field_impl.h:25-35) calls p521_fe_negate(&na, a, 1)
  at line 32, p521_fe_add(&na, b) at line 33 and returns
  p521_fe_normalizes_to_zero(&na) at line 34; the 9x58 implementation
  (p521/src/field_9x58_impl.h:139-157) masks and accumulates z0 and z1 with
  bitwise OR/AND and returns (int)(z0 == 0) | ((int)(z1 == P521_FE_M) &
  (int)(t8 == P521_FE_TOPM)) at line 156, with no early return and no
  conditional branch in the C source. Compiled with Ubuntu clang 18.1.3
  (1ubuntu1), --target=msp430, -ffreestanding,
  -DUSE_FORCE_WIDEMUL_INT128_STRUCT, VERIFY off and EXHAUSTIVE_TEST_ORDER off,
  a noinline wrapper
  int w1840_fe_equal(const p521_fe *a, const p521_fe *b)
  { return p521_fe_equal(a, b); } has 14 conditional branches at -O1, 27 at
  -O2 and -O3, and 5 at -Os. At -O2 and -O3 the 27 are 18 attributed by .loc
  to field_9x58_impl.h line 327 (the inlined p521_fe_impl_add limb carry
  chain; the compiler fused the negate and add loops) and 9 at lines 145-153
  (the p521_fe_impl_normalizes_to_zero carry chain, one per limb). At -O1 the
  14 are 3 at lines 290-293, 2 at lines 326-327 and 9 at lines 145-153; at
  -Os the 5 are 3 at lines 290-293 and 2 at lines 326-327. Each branch is a
  jeq that selects a 16-bit carry or borrow fixup, so its direction depends
  on the secret limb words. With the same probe the default
  USE_FORCE_WIDEMUL_INT64 (21x25) build has 2 branches at -O2, -O3 and -Os
  except 0 at -O3 (the public loop latches at field_21x25_impl.h lines 223
  and 251) and 4 at -O1 (adds lines 114 and 117); clang-18 for x86-64 is
  branchless in the wrapper body, gcc-13 13.3.0 x86-64 has two branches
  (lines 291 and 326) and clang-18 for AVR has three at line 156. No
  execution, timing capture or emulation was performed.
targets:
  - "IMP-ext-libsecp521r1"
  - "COD-ext-libsecp521r1-field-safegcd"
assumptions:
  - "Target is a 16-bit MSP430 processor compiled with Ubuntu clang 18.1.3 (1ubuntu1) --target=msp430 at -O1, -O2, -O3 or -Os, -ffreestanding, -DUSE_FORCE_WIDEMUL_INT128_STRUCT, VERIFY off, EXHAUSTIVE_TEST_ORDER off; this selects the 9x58 field backend."
  - "All source inspection is read-only at commit 5576d1da62415864b2046e0e208ad63f89d95258; the compiler was invoked compile-only (-S) on unmodified headers with declarative-only freestanding libc header shims (prototypes for memcpy, memset, malloc, free, abort, printf, fprintf, stderr), and no upstream test, script or binary was linked or executed."
  - "An observer able to measure timing, instruction count, branch predictor state or power during a call of p521_fe_equal learns from the branch directions carries and borrows of the secret limb operations; returned values are unchanged."
evidence: >-
  Compile-only assembly audit of unmodified rbitcoin-org/libsecp521r1 at
  commit 5576d1da62415864b2046e0e208ad63f89d95258. git hash-object matched
  the pinned manifest: p521/src/field_9x58_impl.h
  9add48b40288726187fb58d64249f0a3587b246b, p521/src/field_9x58.h
  f674335c7fd63473cfa05f61854f4f1e20b59d88, p521/src/field_impl.h
  9f6f1c1bad342f4ead756bc1c4dcf19c797b9d46, p521/src/field.h
  efe0d041af7df28dacd3845e060377612aa9033d, p521/README.md
  7a31248104e815790ffd60f8a6753c8530e94a42. The wrapper probe includes the
  unmodified headers with VERIFY off and -DUSE_FORCE_WIDEMUL_INT128_STRUCT.
  clang-18 18.1.3 --target=msp430 -g1 -S: the w1840_fe_equal wrapper has 14
  conditional branches at -O1, 27 at -O2 and -O3, 5 at -Os. Evidence file
  findings/FND-353466/evidence/clang-18-msp430-p521_fe_equal.txt records
  commands, compiler versions, the per-optimization-level and per-width branch
  table, the verbatim -O2 excerpt and the controls (21x25 default at the same
  compiler, clang-18 x86-64, gcc-13 x86-64, clang-18 AVR).
evidence_receipts:
  - claim: "p521_fe_equal (field_impl.h:25-35) calls p521_fe_negate at line 32, p521_fe_add at line 33 and p521_fe_normalizes_to_zero at line 34; the 9x58 normalizes_to_zero (field_9x58_impl.h:139-157) uses bitwise OR/AND reductions and returns the compare at line 156 with no early return and no branch in C."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned headers at commit 5576d1da."
  - claim: "clang-18 18.1.3 --target=msp430 emits 14 conditional branches in the w1840_fe_equal wrapper at -O1, 27 at -O2/-O3 (18 at field_9x58_impl.h:327, 9 at :145-153) and 5 at -Os; each is a jeq selecting a 16-bit carry or borrow fixup."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Compile-only assembly (-S) of unmodified headers through one wrapper probe; no execution, simulation or dynamic branch count was made."
    evidence_path: "findings/FND-353466/evidence/clang-18-msp430-p521_fe_equal.txt"
  - claim: "p521_fe_equal is called from group_impl.h:348, :360, :362, :410, :415 and :429 and from modules/schnorrsig/main_impl.h:323."
    pin_index: 1
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned call sites; modules/schnorrsig/main_impl.h is not listed in the PIN-EXT-ext-libsecp521r1 path manifest and is cited by path and lines in the body."
  - claim: "p521/README.md:65-71 claims constant-time secret paths and the pin has constant_time_claim: true; the 21x25 default has only loop latches at lines 223 and 251 (2 at -O2/-Os, 0 at -O3) plus lines 114/117 at -O1; clang-18 x86-64 is branchless, gcc-13 has 2 and clang-18 AVR has 3 at line 156."
    pin_index: 4
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned README plus the same compile-only probe on the control targets."
finder_confidence: 0.88
prior_art: "Checked merged records on main (refs/remotes/upstream/main) with MCP search on p521_fe_equal, clang msp430 fe_equal, fe_equal clang-18 msp430 and normalizes_to_zero msp430; the lane drafts and wNNN_progress notes; and duplicate_check on the finding title and both follow-up titles. FND-296974 (merged) is clang-18 18.1.3 AVR lowering of p521_fe_equal equality terms; FND-273981 (merged) is sh-elf-gcc 13.2.0 on 9x58 normalizes_to_zero; FND-274803 (merged) is avr-gcc 7.3.0 on 21x25 normalizes_to_zero; FND-289426 (merged) is or1k-elf-gcc 13.2.0 on 9x58 normalizes_to_zero; FND-306732 (merged) is clang-18 18.1.8 msp430 9x58 p521_fe_impl_cmov and FND-343672 (merged) is clang 18/22 msp430 9x58 p521_modinv64; FND-170289 (merged) is clang 19.1.7 msp430 on scalar helpers. None reports clang-18 18.1.3 msp430 lowering of p521_fe_equal."
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/field_impl.h"
    blob: "9f6f1c1bad342f4ead756bc1c4dcf19c797b9d46"
    lines: "25-35"
    symbol: "p521_fe_equal"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_impl.h#L25-L35"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/group_impl.h"
    blob: "e4879a33d4acb762f2fd5531d3a1b34d925a21b7"
    lines: "340-365"
    symbol: "p521_fe_equal (and p521_ge_set_gej style) call sites"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/group_impl.h#L340-L365"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/field_9x58_impl.h"
    blob: "9add48b40288726187fb58d64249f0a3587b246b"
    lines: "139-157"
    symbol: "p521_fe_impl_normalizes_to_zero"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h#L139-L157"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/field_9x58_impl.h"
    blob: "9add48b40288726187fb58d64249f0a3587b246b"
    lines: "324-329"
    symbol: "p521_fe_impl_add (inlined in p521_fe_equal)"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h#L324-L329"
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
    target: "FND-296974"
    note: "Merged clang-18 18.1.3 AVR finding on p521_fe_equal; same compiler version, different target."
  - type: "cites"
    target: "FND-273981"
    note: "Merged sh-elf-gcc 13.2.0 finding on 9x58 normalizes_to_zero; different compiler and target."
  - type: "cites"
    target: "FND-289426"
    note: "Merged or1k-elf-gcc 13.2.0 finding on 9x58 normalizes_to_zero; different compiler and target."
  - type: "cites"
    target: "FND-306732"
    note: "Merged clang-18 msp430 9x58 p521_fe_impl_cmov finding; same compiler and target family, different function."
follow_ups:
  - title: "Does clang-18 18.1.3 --target=msp430 lower the 9x58 p521_fe_impl_normalizes_to_zero_var paths to secret branches?"
    question: "With clang-18 18.1.3 --target=msp430 -DUSE_FORCE_WIDEMUL_INT128_STRUCT at -O1, -O2, -O3 and -Os (VERIFY off), does p521_fe_impl_normalizes_to_zero_var (p521/src/field_9x58_impl.h:159-190) lower to conditional branches on secret limbs, and how do the counts compare with p521_fe_impl_normalizes_to_zero?"
    why: "The merged findings cover the constant-time normalizes_to_zero; no record gives the clang-18 18.1.3 msp430 lowering of the _var version on 9x58."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-field-safegcd"]
    severity_guess: low
  - title: "Does clang-18 18.1.3 --target=msp430 lower the 9x58 p521_fe_impl_to_storage packing to secret branches?"
    question: "With clang-18 18.1.3 --target=msp430 -DUSE_FORCE_WIDEMUL_INT128_STRUCT at -O1, -O2, -O3 and -Os (VERIFY off), does p521_fe_impl_to_storage / p521_fe_pack_words (p521/src/field_9x58_impl.h:351-353 and :214-250) lower the 58-bit packing shifts to conditional branches on secret limbs, and how many per level?"
    why: "Merged LEAD-auto-GRV-178236-1 asks this for msp430-elf-gcc 9.3.1; no record measures the clang-18 18.1.3 msp430 lowering."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-field-safegcd"]
    severity_guess: low
---

# clang-18 18.1.3 --target=msp430 lowers 9x58 p521_fe_equal to 27 secret branches at -O2/-O3

## What the text says

p521_fe_equal (p521/src/field_impl.h lines 25-35) calls p521_fe_negate(&na, a, 1) at line 32,
p521_fe_add(&na, b) at line 33 and returns p521_fe_normalizes_to_zero(&na) at line 34. The
9x58 normalizes_to_zero (field_9x58_impl.h lines 139-157) masks and combines z0 and z1 with
bitwise OR/AND and returns the compare at line 156, with no early return; the C source has
no conditional branch.

## The issue

With clang 18.1.3 --target=msp430 and -DUSE_FORCE_WIDEMUL_INT128_STRUCT, the wrapper has 14
conditional branches at -O1, 27 at -O2 and -O3 (18 at line 327 from the inlined add carry
chain and 9 at lines 145-153 from normalizes_to_zero), and 5 at -Os. Each is a jeq that
selects a 16-bit carry or borrow fixup on secret limb words. The 21x25 default has only
the public loop latches at -O2 and -Os (none at -O3).

## Does it matter

group_impl.h equality checks call p521_fe_equal at lines 348, 360, 362, 410, 415 and 429,
and schnorrsig verification at modules/schnorrsig/main_impl.h line 323; README.md lines
65-71 claim constant-time secret paths. An observer learns carry bits; returned values are
unchanged.

## What would fix it

Restate the equality reduction so the compiler emits no carry branches, or document that
the 16-bit MSP430 build is not constant-time here.

## Words I introduce

- 9x58: the nine-limb uint64 Mersenne field backend selected by
  -DUSE_FORCE_WIDEMUL_INT128_STRUCT.
- 21x25: the 21-limb uint32 default backend on 16-bit and 32-bit targets.
- jeq: MSP430 conditional jump-if-equal emitted on the carry or borrow test.
- normalizes_to_zero: the helper that reduces the sum and tests it against 0 and p.

## Prior art and differences

FND-296974 (merged) is clang-18 18.1.3 AVR lowering of p521_fe_equal equality terms;
FND-273981 (merged) is sh-elf-gcc 13.2.0 on 9x58 normalizes_to_zero; FND-274803 (merged)
is avr-gcc 7.3.0 on 21x25 normalizes_to_zero; FND-289426 (merged) is or1k-elf-gcc 13.2.0
on 9x58 normalizes_to_zero; FND-306732 (merged) is clang-18 18.1.8 msp430 9x58
p521_fe_impl_cmov; FND-343672 (merged) is clang 18/22 msp430 9x58 p521_modinv64;
FND-170289 (merged) is clang 19.1.7 msp430 on scalar helpers. None reports clang-18 18.1.3
msp430 lowering of p521_fe_equal.

## Scope and method

Compile-only assembly audit of unmodified rbitcoin-org/libsecp521r1 at commit
5576d1da62415864b2046e0e208ad63f89d95258; nothing was linked or executed. Wrapper int
w1840_fe_equal(const p521_fe *a, const p521_fe *b) { return p521_fe_equal(a, b); }
includes the unmodified pinned field_impl.h with VERIFY off, -g1, compile-only (-S).
Counts are conditional branch instructions in the wrapper body attributed by .loc:

| clang-18 18.1.3 --target=msp430 | -O1 | -O2 | -O3 | -Os |
| --- | --- | --- | --- | --- |
| -DUSE_FORCE_WIDEMUL_INT128_STRUCT (9x58) | 14 | 27 (327 x18, 145-153 x9) | 27 (327 x18, 145-153 x9) | 5 |
| default 21x25 | 4 (114, 117, 223, 251) | 2 (223, 251) | 0 | 2 (223, 251) |

At -O1 the 9x58 branches are 3 at lines 290-293, 2 at lines 326-327 and 9 at lines
145-153; at -Os they are 3 at lines 290-293 and 2 at lines 326-327. The -O2 excerpt is kept
verbatim in findings/FND-353466/evidence/clang-18-msp430-p521_fe_equal.txt together with
commands, compiler version lines and controls (21x25 default at the same compiler, clang-18
x86-64 with none, gcc-13 x86-64 with two at lines 291 and 326, clang-18 AVR with three at
line 156). Only -O1, -O2, -O3 and -Os were compiled; no dynamic branch count or timing was
measured.
