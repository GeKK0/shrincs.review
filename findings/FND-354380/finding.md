---
id: "FND-354380"
type: "finding"
title: "clang-18 18.1.3 --target=riscv32 lowers 9x58 p521_fe_inv inlined modinv64 carries to beq branches"
summary: "In libsecp521r1 at 5576d1da, clang-18 18.1.3 --target=riscv32 -DUSE_FORCE_WIDEMUL_INT128_STRUCT at -O1..-Os lowers 16 inlined secp256k1_i128_accum_mul carries in 9x58 p521_fe_inv (p521_modinv64 updates) to beq branches; 21x25, riscv64 and x86-64 have only public loop latches."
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
task: "TASK-108313"
lease: "LSE-405471"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: >-
  Fits the low row of policy/severity.yaml: a concrete constant-time deviation
  with no path to a wrong result. p521/README.md:65-71 lists the 9x58 and 21x25
  Mersenne fields and modinv64 among the constant-time secret paths, the pin
  carries constant_time_claim: true, and ecmult_const_impl.h:78-79 explicitly
  says it uses CT fe_inv. p521_fe_inv is reached on secret-derived Jacobian Z
  through p521_ge_impl_set_gej (group_impl.h:116) from p521_ge_set_gej callers
  at modules/schnorrsig/main_impl.h:62 (Rj = k*G with secret nonce k) and
  p521_impl.h:606 (pubkey creation from the secret key). On riscv32 with the
  9x58 struct backend and clang 18.1.3 at -O1..-Os, 16 inlined
  secp256k1_i128_accum_mul carry selects in the p521_modinv64 update helpers
  lower to beq on secret-derived 32-bit words, so timing or instruction path
  learns those comparisons. Returned values are unchanged; kept low following
  FND-343672 (clang 18/22 MSP430 9x58 p521_modinv64) and FND-344763
  (clang-18 18.1.3 riscv32 p521_scalar_is_high).
claim: >-
  In rbitcoin-org/libsecp521r1 at PIN-EXT-ext-libsecp521r1 commit
  5576d1da62415864b2046e0e208ad63f89d95258 (constant_time_claim: true),
  p521_fe_inv (p521/src/field_impl.h:306-314) calls p521_fe_impl_inv
  (p521/src/field_9x58_impl.h:406-415), which calls p521_modinv64
  (p521/src/modinv64_impl.h:491-534) when -DUSE_FORCE_WIDEMUL_INT128_STRUCT
  selects SECP256K1_INT128_STRUCT (src/util.h:315-318); the C source has no
  conditional branch in this path with VERIFY off. The update helpers
  p521_modinv64_update_de_62 (:363-418) and p521_modinv64_update_fg_62
  (:462-488) call secp256k1_i128_accum_mul (src/int128_struct_impl.h:123-140),
  whose line 127 computes the carry r->lo < lo. Compiled with Ubuntu clang
  18.1.3 (1ubuntu1), --target=riscv32 (default generic-rv32), -ffreestanding,
  -DUSE_FORCE_WIDEMUL_INT128_STRUCT, VERIFY off and EXHAUSTIVE_TEST_ORDER off,
  a noinline wrapper w1852_fe_inv calling p521_fe_inv has 25, 20, 20 and 25
  conditional branches at -O1, -O2, -O3 and -Os. With -g1, 16 branches at
  every level are beq attributed to src/int128_struct_impl.h:126 (the inlined
  accumulate carry; inlined from update_de_62 and update_fg_62), the remaining
  ones being public loop latches at modinv64_impl.h:160, 398, 476 and 502,
  plus 112, 116, 118, 123 and 125 at -O1 and -Os. Each beq compares
  secret-derived 32-bit accumulator words and skips the sltu carry when they
  are equal. With the same probe, default 21x25 on riscv32 has 21, 20, 14 and
  18 branches, all public loop latches (field_21x25_impl.h:49, 59, 329, 332,
  339, 357; modinv32_impl.h:78, 85, 129, 319, 382, 407); clang-18 riscv64
  default native 9x58 and forced 9x58 struct and clang-18 x86-64 9x58 struct
  keep only the modinv64 loop latches (4 at -O2/-O3); gcc-13 13.3.0 x86-64
  9x58 struct has 0 at -O2 and -Os. No execution, timing capture or emulation
  was performed.
targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-scalar-group-ecmult"]
assumptions:
  - "Target is a 32-bit RISC-V processor without native __int128 compiled with Ubuntu clang 18.1.3 (1ubuntu1) --target=riscv32 (generic-rv32) at -O1, -O2, -O3 or -Os, -ffreestanding, -DUSE_FORCE_WIDEMUL_INT128_STRUCT, VERIFY off, EXHAUSTIVE_TEST_ORDER off; this selects the 9x58 SECP256K1_INT128_STRUCT field backend."
  - "All source inspection is read-only at commit 5576d1da62415864b2046e0e208ad63f89d95258; the compiler was invoked compile-only (-S) on unmodified headers with declarative-only freestanding libc header shims (prototypes for memcpy, memset, malloc, free, abort, printf, fprintf, stderr), and no upstream test, script or binary was linked or executed."
  - "An observer able to measure timing, instruction count, branch predictor state or power during a call of p521_fe_inv learns whether a secret-derived 32-bit accumulator word equals the addend word at each inlined accumulate; returned values are unchanged."
evidence: >-
  Compile-only assembly audit of unmodified rbitcoin-org/libsecp521r1 at
  commit 5576d1da62415864b2046e0e208ad63f89d95258. git hash-object matched
  the pinned manifest: p521/src/field_9x58_impl.h
  9add48b40288726187fb58d64249f0a3587b246b, p521/src/modinv64_impl.h
  b86d096474e36aac0f0ac0b19f8201af70af7ffb, src/int128_struct_impl.h
  962a71d13bc3a15016ce83cf7f1e800ec8d00803, p521/src/field_impl.h
  9f6f1c1bad342f4ead756bc1c4dcf19c797b9d46, src/util.h
  3a8797debe09271ebc3a9519e16d6a8fba2d48c3, p521/src/group_impl.h
  e4879a33d4acb762f2fd5531d3a1b34d925a21b7, p521/src/ecmult_const_impl.h
  9873ecf5e63834a4207bb501beac3e371c8aac2c, p521/src/modules/schnorrsig/main_impl.h
  1388b9f9aba2f0ae14d5b561a090cee6b1fba50e, p521/README.md
  7a31248104e815790ffd60f8a6753c8530e94a42. The wrapper probe includes the
  unmodified field_impl.h with VERIFY off and -DUSE_FORCE_WIDEMUL_INT128_STRUCT.
  clang-18 18.1.3 --target=riscv32 -g1 -S: w1852_fe_inv has 25/20/20/25
  branches at -O1/-O2/-O3/-Os, 16 at every level attributed to
  src/int128_struct_impl.h:126. Evidence file
  findings/FND-354380/evidence/clang-18-riscv32-9x58-p521_fe_inv.txt records
  commands, compiler versions, the per-level branch table and -g1 attribution,
  the verbatim -O2 excerpt and the controls (21x25 default on riscv32,
  clang-18 riscv64 native and struct 9x58, clang-18 x86-64 and gcc-13 x86-64).
evidence_receipts:
  - claim: "p521_fe_inv (field_impl.h:306-314) calls p521_fe_impl_inv (field_9x58_impl.h:406-415) and p521_modinv64 (modinv64_impl.h:491-534); update_de_62 (:363-418) and update_fg_62 (:462-488) call secp256k1_i128_accum_mul (int128_struct_impl.h:123-140)."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned headers at commit 5576d1da."
  - claim: "clang-18 18.1.3 --target=riscv32 -DUSE_FORCE_WIDEMUL_INT128_STRUCT gives 25/20/20/25 branches in w1852_fe_inv at -O1/-O2/-O3/-Os; -g1 attributes 16 at every level to int128_struct_impl.h:126 and the rest to public modinv64 loop latches."
    pin_index: 1
    method: "runner"
    result: "supports"
    limitations: "Compile-only assembly (-S) of unmodified headers through one wrapper probe; no execution, simulation or dynamic branch count was made."
    evidence_path: "findings/FND-354380/evidence/clang-18-riscv32-9x58-p521_fe_inv.txt"
  - claim: "Default 21x25 on riscv32 has only public loop latches (21/20/14/18); riscv64 default and struct 9x58 and x86-64 9x58 struct keep only the four modinv64 loop latches at -O2/-O3; gcc-13 x86-64 9x58 struct has 0 at -O2 and -Os."
    pin_index: 4
    method: "runner"
    result: "supports"
    limitations: "Same compile-only probe; -g1 attribution was done for the 21x25 riscv32 and the x86-64/riscv64 -O2 controls."
  - claim: "p521_ge_impl_set_gej (group_impl.h:116) calls p521_fe_inv on a->z; callers include schnorrsig/main_impl.h:62 (Rj = k*G, secret nonce k) and p521_impl.h:606; ecmult_const_impl.h:78-83 relies on CT fe_inv; README.md:65-71 claims constant-time secret paths."
    pin_index: 6
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned call sites; p521_impl.h and group_impl.h are listed in the pin manifest and were hashed against it."
finder_confidence: 0.9
prior_art: "Checked merged records on main (refs/remotes/upstream/main) with MCP search on riscv32 modinv64 branch clang-18, riscv32 divsteps safegcd branch clang-18, clang-18 riscv32 p521_fe_inv and riscv32 p521_fe_inv branch; the lane drafts and wNNN_progress notes; gh pr list --state all for p521_fe_inv and modinv; and duplicate_check on the finding title and both follow-up titles (all duplicate: false). FND-343672 (merged) is clang 18 and 22 MSP430 9x58 p521_modinv64 update-helper carries; FND-344763 (merged) is clang-18 18.1.3 riscv32 p521_scalar_is_high; FND-171169 (merged) is clang 19.1.7 MSP430 on p521_fe_sqr_inner/p521_fe_mul_inner. The open finding FND-354209 (PR 247492) covers the sibling 9x58 p521_fe_mul/p521_fe_sqr carry selects on the same target and compiler; this record is a different function and inlined helper (p521_modinv64 signed accumulate). None reports clang-18 18.1.3 riscv32 lowering of p521_fe_inv or its inlined p521_modinv64 carries."
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/field_9x58_impl.h"
    blob: "9add48b40288726187fb58d64249f0a3587b246b"
    lines: "406-415"
    symbol: "p521_fe_impl_inv"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h#L406-L415"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/modinv64_impl.h"
    blob: "b86d096474e36aac0f0ac0b19f8201af70af7ffb"
    lines: "363-418"
    symbol: "p521_modinv64_update_de_62"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv64_impl.h#L363-L418"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/modinv64_impl.h"
    blob: "b86d096474e36aac0f0ac0b19f8201af70af7ffb"
    lines: "462-488"
    symbol: "p521_modinv64_update_fg_62"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv64_impl.h#L462-L488"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "src/int128_struct_impl.h"
    blob: "962a71d13bc3a15016ce83cf7f1e800ec8d00803"
    lines: "123-140"
    symbol: "secp256k1_i128_accum_mul"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/src/int128_struct_impl.h#L123-L140"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/field_impl.h"
    blob: "9f6f1c1bad342f4ead756bc1c4dcf19c797b9d46"
    lines: "306-314"
    symbol: "p521_fe_inv"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_impl.h#L306-L314"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/modinv64_impl.h"
    blob: "b86d096474e36aac0f0ac0b19f8201af70af7ffb"
    lines: "491-534"
    symbol: "p521_modinv64"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv64_impl.h#L491-L534"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/group_impl.h"
    blob: "e4879a33d4acb762f2fd5531d3a1b34d925a21b7"
    lines: "113-124"
    symbol: "p521_ge_impl_set_gej"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/group_impl.h#L113-L124"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/ecmult_const_impl.h"
    blob: "9873ecf5e63834a4207bb501beac3e371c8aac2c"
    lines: "77-84"
    symbol: "CT fe_inv call at line 83"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/ecmult_const_impl.h#L77-L84"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/modules/schnorrsig/main_impl.h"
    blob: "1388b9f9aba2f0ae14d5b561a090cee6b1fba50e"
    lines: "57-64"
    symbol: "p521_ge_set_gej(&R, &Rj) after p521_ecmult_gen"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modules/schnorrsig/main_impl.h#L57-L64"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "src/util.h"
    blob: "3a8797debe09271ebc3a9519e16d6a8fba2d48c3"
    lines: "315-344"
    symbol: "USE_FORCE_WIDEMUL_INT128_STRUCT backend selection"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/src/util.h#L315-L344"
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
    target: "FND-343672"
    note: "Merged clang 18 and 22 MSP430 9x58 p521_modinv64 carry finding; same compiler version and helper family, different target and function."
  - type: "cites"
    target: "FND-344763"
    note: "Merged clang-18 18.1.3 riscv32 finding on p521_scalar_is_high; same compiler and target, different function."
  - type: "cites"
    target: "FND-171169"
    note: "Merged clang 19.1.7 MSP430 finding on field multiply/square carries; different compiler and target."
follow_ups:
  - title: "Does clang-18 18.1.3 --target=riscv32 lower 9x58 p521_scalar_inverse modinv64 carries to beq?"
    question: "With clang-18 18.1.3 --target=riscv32 -DUSE_FORCE_WIDEMUL_INT128_STRUCT at -O1, -O2, -O3 and -Os (VERIFY off), does p521_scalar_inverse (p521/src/scalar_impl.h:380-395, which calls p521_modinv64 at line 387 with the 9x58 backend) lower the inlined secp256k1_i128_accum_mul carries at src/int128_struct_impl.h:123-140 to secret beq branches, and how many per level?"
    why: "The merged FND-343672 covers clang 18/22 MSP430 p521_modinv64; FND-354209 (PR 247492) covers p521_fe_mul/p521_fe_sqr on riscv32 9x58; no record measures the riscv32 9x58 p521_scalar_inverse path that also inlines p521_modinv64."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-scalar-group-ecmult"]
    severity_guess: low
  - title: "Does clang-18 18.1.3 --target=riscv32 lower standalone 9x58 p521_modinv64_update_de_62 carries to beq?"
    question: "With clang-18 18.1.3 --target=riscv32 -DUSE_FORCE_WIDEMUL_INT128_STRUCT at -O1, -O2, -O3 and -Os (VERIFY off), compiled as an out-of-line p521_modinv64_update_de_62 (p521/src/modinv64_impl.h:363-418) without p521_fe_inv inlining, do the secp256k1_i128_accum_mul carries at src/int128_struct_impl.h:123-140 still lower to secret beq branches, and how many static sites versus the 16 seen inside p521_fe_inv?"
    why: "The finding FND-354380 measures the carries only through the inlined p521_fe_inv wrapper; whether the 16 sites are inlining- and register-pressure-dependent is untested for the standalone constant-time update helper."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-scalar-group-ecmult"]
    severity_guess: low
---

# clang-18 18.1.3 --target=riscv32 lowers 9x58 p521_fe_inv inlined modinv64 carries to beq branches

## What the text says

p521_fe_inv (p521/src/field_impl.h:306-314) calls p521_fe_impl_inv
(p521/src/field_9x58_impl.h:406-415), which calls p521_modinv64
(p521/src/modinv64_impl.h:491-534) when -DUSE_FORCE_WIDEMUL_INT128_STRUCT
selects the 9x58 struct backend. p521_modinv64 calls update_de_62 and
update_fg_62, which accumulate 64x64 products with secp256k1_i128_accum_mul
(src/int128_struct_impl.h:123-140); line 127 computes the carry r->lo < lo.
With VERIFY off the C source has no conditional branch.

## The issue

With clang 18.1.3 --target=riscv32 and -DUSE_FORCE_WIDEMUL_INT128_STRUCT,
wrapper w1852_fe_inv has 25, 20, 20 and 25 conditional branches at -O1, -O2,
-O3 and -Os. With -g1, 16 at every level are beq attributed to
src/int128_struct_impl.h:126 (the inlined accumulate carry); the rest are
public loop latches at modinv64_impl.h:160, 398, 476, 502 and, at -O1/-Os, 112,
116, 118, 123, 125. Each beq compares secret-derived 32-bit accumulator words
and skips the sltu carry when they are equal. Default 21x25 has only public
loop latches (21/20/14/18); riscv64 and x86-64 9x58 struct keep only the four
modinv64 loop latches at -O2/-O3.

## Does it matter

p521_fe_inv is reached on secret-derived Jacobian Z through
p521_ge_impl_set_gej (group_impl.h:116) from schnorrsig signing at
modules/schnorrsig/main_impl.h:62 (Rj = k*G, secret nonce k) and pubkey
creation at p521_impl.h:606; ecmult_const_impl.h:78-83 relies on CT fe_inv.
README.md:65-71 claims constant-time secret paths. Returned values are
unchanged.

## What would fix it

Emit the signed 128-bit accumulate carry without a conditional branch on the
32-bit struct path, or document that this build is not constant-time.

## Words I introduce

- 9x58: the nine-limb uint64 Mersenne field backend selected by
  -DUSE_FORCE_WIDEMUL_INT128_STRUCT.
- 21x25: the 21-limb uint32 default backend on 32-bit targets.
- beq: RISC-V branch-if-equal emitted for the inlined carry select.
- i128_accum_mul: the 64x64->128 signed accumulate helper at
  src/int128_struct_impl.h:123-140.
- modinv64: the constant-time SafeGCD inversion at
  p521/src/modinv64_impl.h:491-534.

## Prior art and differences

FND-343672 (merged) is clang 18 and 22 MSP430 lower 9x58 p521_modinv64
update helpers to secret carry branches; FND-344763 (merged) is clang-18
18.1.3 riscv32 p521_scalar_is_high; FND-171169 (merged) is clang 19.1.7 MSP430
on p521_fe_sqr_inner/p521_fe_mul_inner. The open FND-354209 (PR 247492) covers
the sibling 9x58 p521_fe_mul/p521_fe_sqr carry selects on the same target and
compiler. None reports clang-18 18.1.3 riscv32 lowering of p521_fe_inv or its
inlined p521_modinv64 carries.

## Scope and method

Compile-only assembly audit of unmodified rbitcoin-org/libsecp521r1 at commit
5576d1da62415864b2046e0e208ad63f89d95258; nothing was linked or executed.
Wrapper w1852_fe_inv calls p521_fe_inv through the unmodified pinned
field_impl.h with VERIFY off, compile-only (-S). Counts are conditional branch
instructions in the wrapper body:

| clang-18 18.1.3 (or gcc-13) | -O1 | -O2 | -O3 | -Os |
| --- | --- | --- | --- | --- |
| riscv32 9x58 struct | 25 | 20 | 20 | 25 |
| riscv32 21x25 default | 21 | 20 | 14 | 18 |
| riscv64 9x58 native | 9 | 3 | 2 | 9 |
| riscv64 9x58 struct | 9 | 4 | 4 | 9 |
| x86_64 9x58 struct | 9 | 4 | 4 | 9 |
| gcc-13 x86_64 9x58 struct | 14 | 0 | 6 | 0 |

At -O2 and -O3 the riscv32 9x58 branches are 16 at
src/int128_struct_impl.h:126 plus one each at modinv64_impl.h:160, 398, 476,
502; the -O2 excerpt is kept verbatim in
findings/FND-354380/evidence/clang-18-riscv32-9x58-p521_fe_inv.txt together
with commands, compiler version lines, the -g1 attribution and the controls.
Only -O1, -O2, -O3 and -Os were compiled; no dynamic branch count or timing
was measured.
