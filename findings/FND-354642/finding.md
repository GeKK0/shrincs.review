---
id: "FND-354642"
type: "finding"
title: "clang-18 18.1.3 msp430 9x58 normalizes_to_zero: nine secret jeq in fold chain"
summary: "At 5576d1da, clang-18 18.1.3 --target=msp430 with -DUSE_FORCE_WIDEMUL_INT128_STRUCT lowers 9x58 p521_fe_impl_normalizes_to_zero (field_9x58_impl.h:139-157) to 9 tst; jeq branches at lines 145-153 at -O1..-Oz; 21x25 loop latch only; x86-64 branchless."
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
task: "TASK-108408"
lease: "LSE-405761"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: >-
  Fits the low row of policy/severity.yaml: a concrete constant-time deviation
  with no path to a wrong result. p521/README.md:65-72 lists the 9x58 and 21x25
  Mersenne fields among the constant-time secret paths and the pin carries
  constant_time_claim: true. p521_fe_normalizes_to_zero is called on
  secret-derived values: p521_fe_inv at p521/src/field_impl.h:307 and 312,
  p521_ecmult_gen_blind on the secret-derived blind f at
  p521/src/ecmult_gen_impl.h:151, and p521_gej_impl_add_ge on point
  coordinates at p521/src/group_impl.h:776 and 804. On 16-bit MSP430 with
  clang-18 18.1.3 in the forced 9x58 build the bare uint64 additions at
  field_9x58_impl.h:145-153 lower to 16-bit add; tst; jeq branches whose
  direction depends on the secret limb and carry. Computed results are
  unchanged, so the impact is a reduced security margin; kept low following
  merged 9x58 zero-test findings FND-275867 (msp430-elf-gcc 9.3.1) and
  FND-298420 (clang-18 AVR) and sibling clang-18 MSP430 findings FND-353323
  (normalize), FND-352915 (half), FND-353209 (add) and FND-353466 (equal).
claim: >-
  In rbitcoin-org/libsecp521r1 at PIN-EXT-ext-libsecp521r1 commit
  5576d1da62415864b2046e0e208ad63f89d95258 (constant_time_claim: true),
  p521_fe_impl_normalizes_to_zero (p521/src/field_9x58_impl.h:139-157) folds
  and carries the nine limbs with bare uint64 additions at lines 145-153
  (t0 += x; then t1 += (t0 >> 58) ... t8 += (t7 >> 58)), accumulates z0 and
  z1, and at line 156 returns (int)(z0 == 0) | ((int)(z1 == P521_FE_M) &
  (int)(t8 == P521_FE_TOPM)) using bitwise operators with no && or ||; the C
  source has no loop and no branch. Compiled with Ubuntu clang 18.1.3
  (1ubuntu1), --target=msp430 (target triple reported as msp430; compile-only
  -S, VERIFY off, EXHAUSTIVE_TEST_ORDER off, 16-bit int, declarative-only
  freestanding header shim) with -DUSE_FORCE_WIDEMUL_INT128_STRUCT, a wrapper
  int w1848_fe_normalizes_to_zero(const p521_fe *r) { return
  p521_fe_normalizes_to_zero(r); } over the unmodified header has 9
  conditional branches at every tested level -O1, -O2, -O3, -Os and -Oz: one
  jeq at each of lines 145, 146, 147, 148, 149, 150, 151, 152 and 153. Each
  is the compiler lowering of a 64-bit addition on the 16-bit target: for
  example line 145 is mov r13, r9; add 0(r12), r9; cmp r13, r9; mov #1, r7;
  bic r2, r7; mov r7, r8; add 2(r12), r8; tst r8; jeq .LBB1_2, so the branch
  direction depends on whether the 16-bit low word of the secret limb plus
  the incoming carry is zero. This answers the task question: p521_fe_inv
  calls p521_fe_normalizes_to_zero at field_impl.h:307 and inside VERIFY_CHECK
  at line 312, and the function is not constant-time on this target with
  VERIFY off, so running the audit suite with VERIFY disabled does not remove
  the branches. With the default 21x25 backend the same probe has one
  loop-latch jne at field_21x25_impl.h:117 at -O1, -O2 and -Os, none at -O3,
  and two jeq at lines 114 and 117 at -Oz. At -O2 the same probe with gcc-13
  13.3.0 and clang-18 18.1.3 on x86-64 has zero branches in the wrapper in
  both backends.
targets:
  - "IMP-ext-libsecp521r1"
  - "COD-ext-libsecp521r1-field-safegcd"
assumptions:
  - "Target is a 16-bit MSP430 processor compiled with clang-18 18.1.3 (--target=msp430) at -O1, -O2, -O3, -Os or -Oz, VERIFY off, EXHAUSTIVE_TEST_ORDER off, with -DUSE_FORCE_WIDEMUL_INT128_STRUCT selecting the 9x58 backend; the default build selects 21x25."
  - "All source inspection is read-only at commit 5576d1da62415864b2046e0e208ad63f89d95258; the compiler was invoked compile-only (-S) on unmodified headers with a declarative-only freestanding libc header shim (prototypes for memcpy, memset, malloc, free, abort, printf, fprintf, stderr and a 16-bit-int stdint.h), and no upstream test, script or binary was linked or executed."
  - "An observer able to measure timing, instruction count, branch predictor state or power during p521_fe_normalizes_to_zero learns whether each 16-bit addition of a secret limb word and an incoming carry wrapped to zero; the computed boolean is unchanged."
evidence: >-
  Compile-only assembly audit of unmodified rbitcoin-org/libsecp521r1 at
  commit 5576d1da62415864b2046e0e208ad63f89d95258. git hash-object matched
  the pinned manifest: p521/src/field_9x58_impl.h
  9add48b40288726187fb58d64249f0a3587b246b, p521/src/field_9x58.h
  f674335c7fd63473cfa05f61854f4f1e20b59d88, p521/src/field_impl.h
  9f6f1c1bad342f4ead756bc1c4dcf19c797b9d46, p521/src/field.h
  efe0d041af7df28dacd3845e060377612aa9033d, p521/src/group_impl.h
  e4879a33d4acb762f2fd5531d3a1b34d925a21b7, p521/src/ecmult_gen_impl.h
  4aff7f1cfacda0895129a00726ce293943824a68 and p521/README.md
  7a31248104e815790ffd60f8a6753c8530e94a42. clang-18 18.1.3 --target=msp430
  -S -DUSE_FORCE_WIDEMUL_INT128_STRUCT: the w1848_fe_normalizes_to_zero
  wrapper has 9 jeq at field_9x58_impl.h lines 145-153 at -O1..-Oz; the 21x25
  default has only loop branches; gcc-13 and clang-18 x86-64 have zero at
  -O2. Evidence file
  findings/FND-354642/evidence/clang-18-msp430-9x58-normalizes-to-zero.txt
  records commands, compiler version, the per-level and per-backend branch
  table, verbatim -O2 9x58 excerpt and the VERIFY-off check.
evidence_receipts:
  - claim: "p521_fe_impl_normalizes_to_zero (field_9x58_impl.h:139-157) carries with bare uint64 additions at lines 145-153 and returns a bitwise | and & expression at line 156; the C source has no loop or branch."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned field_9x58_impl.h header."
  - claim: "clang-18 18.1.3 --target=msp430 with -DUSE_FORCE_WIDEMUL_INT128_STRUCT emits 9 tst; jeq branches in the wrapper at lines 145-153 at -O1..-Oz; the 21x25 default has only loop latches at field_21x25_impl.h:117 (and two jeq at -Oz); gcc-13 and clang-18 x86-64 have zero at -O2."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Compile-only assembly (-S) of unmodified headers through one wrapper probe; no execution, simulation or dynamic branch count was made."
    evidence_path: "findings/FND-354642/evidence/clang-18-msp430-9x58-normalizes-to-zero.txt"
  - claim: "p521_fe_inv calls p521_fe_normalizes_to_zero at p521/src/field_impl.h:307 and inside VERIFY_CHECK at line 312."
    pin_index: 3
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned p521_fe_inv body."
  - claim: "p521_fe_normalizes_to_zero is called on the secret-derived blind f at p521/src/ecmult_gen_impl.h:151."
    pin_index: 5
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned call site; no dynamic call trace was recorded."
  - claim: "p521/README.md:65-72 lists the 9x58 and 21x25 Mersenne fields among the constant-time secret paths, and the pin carries constant_time_claim: true."
    pin_index: 6
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned README and manifest."
finder_confidence: 0.9
prior_art: "Checked merged records on main (FETCH_HEAD 8ae5f3c787, 2026-12-30T18:41Z) and open PRs with MCP search on clang msp430 9x58 normalizes_to_zero secret jeq and with gh pr list --state all for 'normalizes_to_zero' and 'clang-18 msp430'; the lane drafts and wNNN_progress notes; and duplicate_check on the finding title and both follow-up titles. FND-275867 (merged) is msp430-elf-gcc 9.3.1 on 9x58 normalizes_to_zero (60 branches); FND-298420 (merged) is clang-18 18.1.3 AVR on line 156 (3 breq); FND-183197 and FND-295202 (merged) are Clang 32-bit PowerPC on the line 156 equality terms; FND-302634 is Cortex-M0 clang-18 spills of normalize_var and normalizes_to_zero; FND-273981 is sh-elf-gcc 13.2.0; FND-353466 (open) is clang-18 MSP430 9x58 p521_fe_equal; FND-353323 (merged) is clang-18 MSP430 9x58 normalize. The open follow-up LEAD-auto-FND-352915-1 asks whether clang-18 18.1.3 --target=msp430 lowers the 9x58 p521_fe_impl_normalizes_to_zero carries to secret jeq branches; no record answers it. No merged record or open PR reports clang-18 18.1.3 --target=msp430 9x58 p521_fe_impl_normalizes_to_zero branches."
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/field_9x58_impl.h"
    blob: "9add48b40288726187fb58d64249f0a3587b246b"
    lines: "139-157"
    symbol: "p521_fe_impl_normalizes_to_zero"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h#L139-L157"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/field_9x58.h"
    blob: "f674335c7fd63473cfa05f61854f4f1e20b59d88"
    lines: "12-19"
    symbol: "P521_FE_M, P521_FE_TOPM and p521_fe struct"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58.h#L12-L19"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/field_impl.h"
    blob: "9f6f1c1bad342f4ead756bc1c4dcf19c797b9d46"
    lines: "112-116"
    symbol: "p521_fe_normalizes_to_zero wrapper"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_impl.h#L112-L116"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/field_impl.h"
    blob: "9f6f1c1bad342f4ead756bc1c4dcf19c797b9d46"
    lines: "305-314"
    symbol: "p521_fe_inv calls p521_fe_normalizes_to_zero at lines 307 and 312"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_impl.h#L305-L314"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/group_impl.h"
    blob: "e4879a33d4acb762f2fd5531d3a1b34d925a21b7"
    lines: "795-806"
    symbol: "p521_gej_impl_add_ge p521_fe_normalizes_to_zero calls"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/group_impl.h#L795-L806"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/ecmult_gen_impl.h"
    blob: "4aff7f1cfacda0895129a00726ce293943824a68"
    lines: "149-152"
    symbol: "p521_ecmult_gen_blind p521_fe_normalizes_to_zero call"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/ecmult_gen_impl.h#L149-L152"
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
    target: "FND-275867"
    note: "Merged msp430-elf-gcc 9.3.1 finding on the same 9x58 normalizes_to_zero function; different compiler."
  - type: "cites"
    target: "FND-298420"
    note: "Merged clang-18 18.1.3 AVR finding on the line 156 equality terms; same compiler version, different target."
  - type: "cites"
    target: "FND-302634"
    note: "Merged clang-18 thumbv6m spill finding on normalize_var and normalizes_to_zero; different target."
  - type: "cites"
    target: "FND-353323"
    note: "Merged clang-18 18.1.3 MSP430 9x58 p521_fe_impl_normalize finding; same compiler, target and width, different function."
  - type: "cites"
    target: "FND-352915"
    note: "Merged clang-18 18.1.3 MSP430 9x58 p521_fe_impl_half finding; same compiler, target and width, different function."
  - type: "cites"
    target: "FND-353466"
    note: "clang-18 18.1.3 MSP430 9x58 p521_fe_equal finding; same compiler, target and width, different function."
follow_ups:
  - title: "clang 19.1.7 msp430 9x58 zero test: same nine jeq or fewer?"
    question: "For the 9x58 struct build on 16-bit MSP430 with clang 19.1.7, are the nine carry-propagation sites in normalizes_to_zero still secret-dependent jeq branches, or branchless like x86-64?"
    why: "FND-275867 is msp430-elf-gcc 9.3.1 and FND-298420 is clang-18 AVR; no record gives the clang 19.1.7 MSP430 9x58 normalizes_to_zero lowering, and clang 19 is not installed on this host."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-field-safegcd"]
    severity_guess: low
  - title: "clang 22.1.8 msp430 9x58 zero test: branches gone?"
    question: "With clang 22.1.8 on 16-bit MSP430 and the forced 9x58 struct backend, do normalizes_to_zero's nine carry edges still become secret-dependent jeq branches, or is the chain branchless?"
    why: "FND-343672 measures clang 18 and 22 for MSP430 modinv64 helpers and FND-353323-1 asks clang 22.1.8 for 9x58 normalize; no record covers clang 22 MSP430 9x58 normalizes_to_zero, and clang 22 is not installed on this host."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-field-safegcd"]
    severity_guess: low
---

# clang-18 18.1.3 msp430 9x58 normalizes_to_zero: nine secret jeq in fold chain

## What the text says

p521_fe_impl_normalizes_to_zero (p521/src/field_9x58_impl.h:139-157) carries
t0 += x and ti += (t{i-1} >> 58) at lines 145-153 with bare uint64 additions
and returns (int)(z0 == 0) | ((int)(z1 == P521_FE_M) & (int)(t8 ==
P521_FE_TOPM)) at line 156 using bitwise operators only; the C source has no
branch.

## The issue

On 16-bit MSP430 with clang-18 18.1.3 and -DUSE_FORCE_WIDEMUL_INT128_STRUCT,
each addition lowers to 16-bit add, cmp, tst and jeq on the low word. The
wrapper has 9 jeq at every level -O1..-Oz, one at each of lines 145-153, and
branch direction depends on whether the secret 16-bit sum is zero. The default
21x25 backend has only a loop latch at field_21x25_impl.h:117; gcc-13 and
clang-18 x86-64 emit none.

## Does it matter

p521_fe_inv calls this at field_impl.h:307 and 312, and p521_ecmult_gen_blind
calls it on the secret-derived blind f at ecmult_gen_impl.h:151. The branches
exist with VERIFY unset, so disabling VERIFY in audit builds does not remove
them. An observer learns whether those 16-bit sums are zero; the result is
unchanged.

## What would fix it

Compute the carries with branchless masks, use a backend/compiler combination
that stays branchless, or add a compiler barrier; or document that this build
is not constant-time.

## Words I introduce

- 9x58 and 21x25: the two Mersenne field backends; 9x58 uses nine uint64 limbs
  and requires -DUSE_FORCE_WIDEMUL_INT128_STRUCT on 16-bit targets.
- tst/jeq: MSP430 test-for-zero and branch-if-equal on a 16-bit register.
- VERIFY: the library's debug-assertion macro; the probe compiles with it unset.

## Prior art and differences

FND-275867 (merged) reports msp430-elf-gcc 9.3.1 on the same 9x58 function;
FND-298420 (merged) reports clang-18 18.1.3 AVR on the line 156 equality terms;
FND-183197 and FND-295202 are Clang 32-bit PowerPC on the equality terms. The
open follow-up LEAD-auto-FND-352915-1 asks whether clang-18 18.1.3 MSP430
lowers the 9x58 carries to secret jeq branches; this record answers that cell.
No cited record covers clang-18 18.1.3 --target=msp430 9x58 normalizes_to_zero
with VERIFY off.
