---
id: "FND-354209"
type: "finding"
title: "clang-18 18.1.3 --target=riscv32 lowers the 9x58 p521_fe_mul/sqr carries to 81/45 beq branches"
summary: "In libsecp521r1 at 5576d1da, clang-18 18.1.3 --target=riscv32 -DUSE_FORCE_WIDEMUL_INT128_STRUCT at -O1..-Os lowers the inlined 64-bit carry selects in p521_fe_mul (81 beq) and p521_fe_sqr (45 beq) to branches on secret limb words; riscv64 and x86-64 controls are branchless."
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
task: "TASK-108699"
lease: "LSE-405284"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: >-
  Fits the low row of policy/severity.yaml: a concrete constant-time deviation
  with no path to a wrong result. p521/README.md:65-71 lists the 9x58 and 21x25
  Mersenne fields among the constant-time secret paths and the pin carries
  constant_time_claim: true. p521_fe_mul and p521_fe_sqr are called on secret
  field elements from p521_gej_impl_double (group_impl.h:472-497), reached from
  p521_ecmult_gen at ecmult_gen_impl.h:103 on blinded secret nonces and from
  p521_ecmult_const at ecmult_const_impl.h:109 on secret scalars. On riscv32
  with the 9x58 struct backend and clang 18.1.3 at -O1..-Os, the inlined
  64-bit carry select in secp256k1_u128_accum_mul / secp256k1_u128_accum_u64
  lowers to 81 beq in p521_fe_mul and 45 beq in p521_fe_sqr whose direction
  is selected by equality of 32-bit halves of secret limb accumulators, so
  timing or instruction path learns those comparisons. Returned values are
  unchanged; kept low following the merged carry-branch findings FND-171169
  (clang 19.1.7 MSP430 fe_sqr_inner/fe_mul_inner) and FND-343672 (clang 18/22
  MSP430 9x58 p521_modinv64), and the merged clang-18 msp430 9x58 findings
  FND-352915 and FND-353209.
claim: >-
  In rbitcoin-org/libsecp521r1 at PIN-EXT-ext-libsecp521r1 commit
  5576d1da62415864b2046e0e208ad63f89d95258 (constant_time_claim: true),
  p521_fe_mul and p521_fe_sqr (p521/src/field_impl.h:256-277) dispatch to
  p521_fe_impl_mul / p521_fe_impl_sqr (p521/src/field_9x58_impl.h:331-337)
  and then to p521_fe_mul_inner (p521/src/curves/secp521r1_field_mul.h:157-263)
  and p521_fe_sqr_inner (:265-335) when SECP256K1_WIDEMUL_INT128 and
  SECP256K1_INT128_STRUCT are selected by -DUSE_FORCE_WIDEMUL_INT128_STRUCT
  (src/util.h:315-318); the C source has no conditional branch in these
  functions with VERIFY off. Each of the 81 and 45
  secp256k1_u128_accum_mul calls in the two inners reaches
  src/int128_struct_impl.h:62-67, whose line 66 computes the carry
  r->lo < lo, and line 259 / :331 calls secp256k1_u128_accum_u64 (:69-72).
  Compiled with Ubuntu clang 18.1.3 (1ubuntu1), --target=riscv32 (default
  generic-rv32), -ffreestanding, -DUSE_FORCE_WIDEMUL_INT128_STRUCT, VERIFY
  off and EXHAUSTIVE_TEST_ORDER off at -O1, -O2, -O3 and -Os, a noinline
  wrapper w1852_fe_mul calling p521_fe_mul has exactly 81 conditional branches
  at every level and w1852_fe_sqr has exactly 45, all beq; with -g1, 80 of
  the 81 and 44 of the 45 are attributed to src/int128_struct_impl.h:65
  (the r->lo += lo; r->hi += hi + (r->lo < lo) statement) and 1 each to
  line 70 (secp256k1_u128_accum_u64). Each beq compares the new 32-bit low
  word against the addend word and skips the sltu carry computation when they
  are equal, so the branch direction is selected by secret limb data. With
  the same probe, the default 21x25 build on riscv32 has 4 (fe_mul) and 8
  (fe_sqr) branches at -O2..-Os (5 and 10 at -O1), all on public loop
  counters or k bit tests; clang-18 riscv64 (default native 9x58 and forced
  9x58 struct), clang-18 x86-64 and gcc-13 13.3.0 x86-64 on 9x58 struct have
  0 branches in both wrappers. No execution, timing capture or emulation was
  performed.
targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-field-safegcd"]
assumptions:
  - "Target is a 32-bit RISC-V processor without native __int128 compiled with Ubuntu clang 18.1.3 (1ubuntu1) --target=riscv32 (generic-rv32) at -O1, -O2, -O3 or -Os, -ffreestanding, -DUSE_FORCE_WIDEMUL_INT128_STRUCT, VERIFY off, EXHAUSTIVE_TEST_ORDER off; this selects the 9x58 SECP256K1_INT128_STRUCT field backend."
  - "All source inspection is read-only at commit 5576d1da62415864b2046e0e208ad63f89d95258; the compiler was invoked compile-only (-S) on unmodified headers with declarative-only freestanding libc header shims (prototypes for memcpy, memset, malloc, free, abort, printf, fprintf, stderr), and no upstream test, script or binary was linked or executed."
  - "An observer able to measure timing, instruction count, branch predictor state or power during a call of p521_fe_mul or p521_fe_sqr learns whether the secret-derived 32-bit low word equals an addend word at each inlined accumulate; returned values are unchanged."
evidence: >-
  Compile-only assembly audit of unmodified rbitcoin-org/libsecp521r1 at
  commit 5576d1da62415864b2046e0e208ad63f89d95258. git hash-object matched
  the pinned manifest: p521/src/curves/secp521r1_field_mul.h
  4a66ff6175dba981248e69ecb83a2524588b5e70, src/int128_struct_impl.h
  962a71d13bc3a15016ce83cf7f1e800ec8d00803, p521/src/field_9x58_impl.h
  9add48b40288726187fb58d64249f0a3587b246b, p521/src/field_impl.h
  9f6f1c1bad342f4ead756bc1c4dcf19c797b9d46, src/util.h
  3a8797debe09271ebc3a9519e16d6a8fba2d48c3, p521/src/group_impl.h
  e4879a33d4acb762f2fd5531d3a1b34d925a21b7, p521/src/ecmult_gen_impl.h
  4aff7f1cfacda0895129a00726ce293943824a68, p521/src/ecmult_const_impl.h
  9873ecf5e63834a4207bb501beac3e371c8aac2c, p521/README.md
  7a31248104e815790ffd60f8a6753c8530e94a42. The wrapper probe includes the
  unmodified field_impl.h with VERIFY off and -DUSE_FORCE_WIDEMUL_INT128_STRUCT.
  clang-18 18.1.3 --target=riscv32 -g1 -S: the w1852_fe_mul wrapper has 81
  beq and w1852_fe_sqr has 45 beq at every level (-O1, -O2, -O3, -Os);
  .loc attributes 80/44 of them to src/int128_struct_impl.h line 65 and one
  each to line 70. Evidence file
  findings/FND-354209/evidence/clang-18-riscv32-p521_fe_mul_sqr.txt records
  commands, compiler versions, the per-optimization-level and per-width branch
  table, the -g1 attribution, the verbatim -O2 excerpts and the controls
  (21x25 default at the same compiler, clang-18 riscv64 native and struct
  9x58, clang-18 x86-64 and gcc-13 x86-64).
evidence_receipts:
  - claim: "p521_fe_mul and p521_fe_sqr (field_impl.h:256-277) dispatch to the 9x58 p521_fe_impl_mul/sqr (field_9x58_impl.h:331-337) and p521_fe_mul_inner/p521_fe_sqr_inner (curves/secp521r1_field_mul.h:157-263, 265-335); the C source has no conditional branch with VERIFY off."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned headers at commit 5576d1da."
  - claim: "Each p521_fe_mul_inner/p521_fe_sqr_inner call to secp256k1_u128_accum_mul reaches src/int128_struct_impl.h:62-67, where line 66 computes the carry r->lo < lo, and the tail calls secp256k1_u128_accum_u64 at :69-72."
    pin_index: 2
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned header; counts 81 and 45 calls were matched against the 81 and 45 emitted beq instructions."
  - claim: "clang-18 18.1.3 --target=riscv32 -DUSE_FORCE_WIDEMUL_INT128_STRUCT emits 81 (w1852_fe_mul) and 45 (w1852_fe_sqr) beq branches at -O1..-Os; -g1 attributes 80/44 to int128_struct_impl.h:65 and one each to line 70; 21x25 has only 4/8 public loop-counter branches at -O2..-Os."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Compile-only assembly (-S) of unmodified headers through one wrapper probe; no execution, simulation or dynamic branch count was made."
    evidence_path: "findings/FND-354209/evidence/clang-18-riscv32-p521_fe_mul_sqr.txt"
  - claim: "p521_fe_mul and p521_fe_sqr are called on secret field elements from p521_gej_impl_double (group_impl.h:472-497), reached from ecmult_gen_impl.h:103 and ecmult_const_impl.h:109; README.md:65-71 claims constant-time secret paths."
    pin_index: 7
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned call sites and README."
  - claim: "Controls: clang-18 riscv64 default native 9x58 and forced 9x58 struct, clang-18 x86-64 and gcc-13 13.3.0 x86-64 on 9x58 struct have 0 conditional branches in both wrappers."
    pin_index: 6
    method: "runner"
    result: "supports"
    limitations: "Same compile-only probe; x86-64 and gcc-13 were built only at -O2."
finder_confidence: 0.9
prior_art: "Checked merged records on main (refs/remotes/upstream/main) with MCP search on riscv32 p521_fe_mul, riscv32 p521_fe_sqr, riscv32 p521_fe_inv, riscv32 modinv64 branch clang-18 and riscv32 divsteps safegcd branch clang-18; the lane drafts and wNNN_progress notes; gh pr list --state all for p521_fe_mul, p521_fe_sqr, mul_inner and fe_impl_mul; and duplicate_check on the finding title and both follow-up titles (all duplicate: false). FND-171169 (merged) is clang 19.1.7 MSP430 lowering 64-bit carries in p521_fe_sqr_inner and p521_fe_mul_inner and records riscv32 only as a 21x25 control; FND-343672 (merged) is clang 18 and 22 MSP430 9x58 p521_modinv64 carries; FND-344763 (merged) is clang-18 18.1.3 riscv32 p521_scalar_is_high; FND-352915 and FND-353209 (merged) are clang-18 18.1.3 MSP430 9x58 p521_fe_impl_half and p521_fe_impl_add. None reports clang-18 18.1.3 riscv32 lowering of the 9x58 p521_fe_mul_inner or p521_fe_sqr_inner carries."
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/curves/secp521r1_field_mul.h"
    blob: "4a66ff6175dba981248e69ecb83a2524588b5e70"
    lines: "157-263"
    symbol: "p521_fe_mul_inner (9x58 struct path)"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/curves/secp521r1_field_mul.h#L157-L263"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/curves/secp521r1_field_mul.h"
    blob: "4a66ff6175dba981248e69ecb83a2524588b5e70"
    lines: "265-335"
    symbol: "p521_fe_sqr_inner (9x58 struct path)"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/curves/secp521r1_field_mul.h#L265-L335"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "src/int128_struct_impl.h"
    blob: "962a71d13bc3a15016ce83cf7f1e800ec8d00803"
    lines: "62-67"
    symbol: "secp256k1_u128_accum_mul"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/src/int128_struct_impl.h#L62-L67"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "src/int128_struct_impl.h"
    blob: "962a71d13bc3a15016ce83cf7f1e800ec8d00803"
    lines: "69-72"
    symbol: "secp256k1_u128_accum_u64"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/src/int128_struct_impl.h#L69-L72"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/field_9x58_impl.h"
    blob: "9add48b40288726187fb58d64249f0a3587b246b"
    lines: "331-337"
    symbol: "p521_fe_impl_mul and p521_fe_impl_sqr"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h#L331-L337"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/field_impl.h"
    blob: "9f6f1c1bad342f4ead756bc1c4dcf19c797b9d46"
    lines: "255-277"
    symbol: "p521_fe_mul and p521_fe_sqr wrappers"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_impl.h#L255-L277"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "src/util.h"
    blob: "3a8797debe09271ebc3a9519e16d6a8fba2d48c3"
    lines: "315-344"
    symbol: "USE_FORCE_WIDEMUL_INT128_STRUCT backend selection"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/src/util.h#L315-L344"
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
    target: "FND-171169"
    note: "Merged clang 19.1.7 MSP430 finding on the same p521_fe_sqr_inner and p521_fe_mul_inner carry sites; different compiler and target (riscv32 9x58 struct), and its riscv32 control covered only the 21x25 backend."
  - type: "cites"
    target: "FND-343672"
    note: "Merged clang 18 and 22 MSP430 finding on 9x58 p521_modinv64 carries; same compiler version, different target and functions."
  - type: "cites"
    target: "FND-344763"
    note: "Merged clang-18 18.1.3 riscv32 finding on p521_scalar_is_high; same compiler and target, different function."
  - type: "cites"
    target: "GRV-116161"
    note: "Prior null result recording branchless clang riscv32/riscv64 lowering of p521_u64_subb; different compiler version and helper."
  - type: "cites"
    target: "GRV-083984"
    note: "Prior null result recording branchless clang 21 riscv32 21x25 p521_fe_impl_normalize; different compiler version and function."
follow_ups:
  - title: "Does clang-18 18.1.3 --target=riscv32 lower 9x58 p521_fe_inv inlined modinv64 carries to beq?"
    question: "With clang-18 18.1.3 --target=riscv32 -DUSE_FORCE_WIDEMUL_INT128_STRUCT at -O1, -O2, -O3 and -Os (VERIFY off), does p521_fe_inv (p521/src/field_9x58_impl.h:406-415, which inlines p521_modinv64) lower the secp256k1_i128_accum_mul carries at src/int128_struct_impl.h:123-140 to secret beq branches, and how many per level beside the four fixed divsteps/update loop latches?"
    why: "Merged FND-343672 reports clang 18 and 22 MSP430 on 9x58 p521_modinv64; no record measures the clang-18 18.1.3 riscv32 9x58 lowering of p521_fe_inv or its inlined p521_modinv64 carries."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-field-safegcd"]
    severity_guess: low
  - title: "Does clang-18 18.1.3 --target=riscv32 lower the default 21x25 p521_fe_inv (p521_modinv32) carries to secret branches?"
    question: "With clang-18 18.1.3 --target=riscv32 and the default 21x25 backend (-DUSE_FORCE_WIDEMUL_INT64) at -O1, -O2, -O3 and -Os (VERIFY off), does p521_fe_inv (p521/src/field_21x25_impl.h:369-378, which inlines p521_modinv32) lower any secret carry or flag comparison to conditional branches, and how do the counts compare with the 9x58 p521_fe_inv path?"
    why: "The merged 9x58 and modinv64 records do not measure the default 21x25/modinv32 inversion path on riscv32; the sibling probe of p521_fe_mul and p521_fe_sqr found the 21x25 backend branchless apart from public loop counters, leaving p521_fe_inv open."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-field-safegcd"]
    severity_guess: low
---

# clang-18 18.1.3 --target=riscv32 lowers the 9x58 p521_fe_mul/sqr carries to 81/45 beq branches

## What the text says

p521_fe_mul and p521_fe_sqr (p521/src/field_impl.h:256-277) dispatch to the 9x58
p521_fe_impl_mul/sqr (p521/src/field_9x58_impl.h:331-337) and inners
(p521/src/curves/secp521r1_field_mul.h:157-263, 265-335) when
-DUSE_FORCE_WIDEMUL_INT128_STRUCT selects SECP256K1_INT128_STRUCT
(src/util.h:315-318). The inners are straight-line secp256k1_u128_accum_mul
calls; that helper (src/int128_struct_impl.h:62-67) computes the carry
r->lo < lo at line 66. With VERIFY off the C source has no conditional branch.

## The issue

With clang 18.1.3 --target=riscv32 and -DUSE_FORCE_WIDEMUL_INT128_STRUCT,
wrappers w1852_fe_mul and w1852_fe_sqr have 81 and 45 conditional branches at
-O1..-Os, all beq; -g1 attributes 80/44 to int128_struct_impl.h:65 and one each
to line 70. Each beq compares the new 32-bit low word with the addend word and
skips the sltu carry when they are equal, so path and timing depend on
secret-derived limb words. The default 21x25 build has only 4/8 public
loop-counter branches at -O2..-Os; riscv64 (native and struct 9x58), clang-18
x86-64 and gcc-13 x86-64 have 0.

## Does it matter

p521_gej_impl_double (p521/src/group_impl.h:472-497) calls both helpers,
reached from p521/src/ecmult_gen_impl.h:103 on blinded secret nonces and
p521/src/ecmult_const_impl.h:109 on secret scalars; p521/README.md:65-71 claims
constant-time secret paths. Returned values are unchanged.

## What would fix it

Emit the carry select without a conditional branch on the 32-bit struct path,
or document that this build is not constant-time.

## Words I introduce

- 9x58: the nine-limb uint64 Mersenne field backend selected by
  -DUSE_FORCE_WIDEMUL_INT128_STRUCT.
- 21x25: the 21-limb uint32 default backend on 32-bit targets.
- beq: RISC-V branch-if-equal emitted for the inlined carry select.
- u128_accum_mul: the 64x64->128 accumulate helper at
  src/int128_struct_impl.h:62-67.

## Prior art and differences

FND-171169 (merged) is clang 19.1.7 MSP430 lowering the 64-bit carries in
p521_fe_sqr_inner and p521_fe_mul_inner, with riscv32 only as a 21x25
negative control; FND-343672 (merged) is clang 18 and 22 MSP430 on 9x58
p521_modinv64 carries; FND-344763 (merged) is clang-18 18.1.3 riscv32
p521_scalar_is_high; GRV-116161 and GRV-083984 are prior riscv32 null results
on other helpers. None reports clang-18 18.1.3 riscv32 lowering of the 9x58
p521_fe_mul_inner or p521_fe_sqr_inner carries.

## Scope and method

Compile-only assembly audit of unmodified rbitcoin-org/libsecp521r1 at commit
5576d1da62415864b2046e0e208ad63f89d95258; nothing was linked or executed.
Wrappers w1852_fe_mul and w1852_fe_sqr call p521_fe_mul and p521_fe_sqr
through the unmodified pinned field_impl.h with VERIFY off, compile-only (-S).
Counts are conditional branch instructions in the wrapper body:

| clang-18 18.1.3 --target=riscv32 | -O1 | -O2 | -O3 | -Os |
| --- | --- | --- | --- | --- |
| 9x58 (-DUSE_FORCE_WIDEMUL_INT128_STRUCT) fe_mul | 81 | 81 | 81 | 81 |
| 9x58 (-DUSE_FORCE_WIDEMUL_INT128_STRUCT) fe_sqr | 45 | 45 | 45 | 45 |
| default 21x25 fe_mul | 5 | 4 | 4 | 4 |
| default 21x25 fe_sqr | 10 | 8 | 8 | 8 |

The -O2 excerpt is kept verbatim in
findings/FND-354209/evidence/clang-18-riscv32-p521_fe_mul_sqr.txt together with
commands, compiler version lines and the controls (clang-18 riscv64 default
native and forced 9x58 struct, clang-18 x86-64, gcc-13 x86-64 on 9x58 struct).
Only -O1, -O2, -O3 and -Os were compiled; no dynamic branch count or timing
was measured.
