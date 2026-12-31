---
id: "FND-344763"
type: "finding"
title: "clang-18 18.1.3 --target=riscv32 lowers p521_scalar_is_high to a secret branch at -O2/-O3"
summary: "In libsecp521r1 at 5576d1da, clang-18 18.1.3 --target=riscv32 (32-bit p521_u64_subb fallback) lowers p521_scalar_is_high (scalar_impl.h:510-521) to a secret branch at line 68 at -O2/-O3; -O1/-Os keep only the public loop latch; x86-64, avr-gcc, sh-elf branchless."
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
task: "TASK-107282"
lease: "LSE-395247"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: >-
  Fits the low row of policy/severity.yaml: a concrete constant-time deviation
  with no path to a wrong result. p521/README.md:65-71 lists constant-time
  scalar arithmetic among the constant-time secret paths and the pin carries
  constant_time_claim: true; the helper comment at p521/src/scalar_impl.h:58
  states the 32-bit fallback exists so 32-bit compilers do not lower the
  borrow test into secret branches. p521_scalar_is_high is called on the
  signing scalar at ecdsa_impl.h:205 (high = p521_scalar_is_high(sigs), then
  cond_negate) and on the scalar being recoded at ecmult_impl.h:146, as well
  as on public signature scalars at p521_impl.h:438 and :469. On 32-bit
  RISC-V with clang 18.1.3 at -O2 and -O3 the top-limb borrow of that loop is
  selected by a beqz branch whose direction depends on the secret top limb
  a->d[8] and the running borrow, so an observer of timing, instruction path
  or branch state learns that comparison. Returned values are unchanged, so
  the impact is a reduced security margin; kept low following the merged
  is_high findings FND-139537, FND-294936 and FND-296853.
claim: >-
  In rbitcoin-org/libsecp521r1 at PIN-EXT-ext-libsecp521r1 commit
  5576d1da62415864b2046e0e208ad63f89d95258 (constant_time_claim: true),
  p521_scalar_is_high (p521/src/scalar_impl.h:510-521) sets borrow = 0,
  loops i = 0..8 calling p521_u64_subb(&dummy, &borrow, p521_sc_half_n[i],
  a->d[i], borrow) at line 518, and returns (int)borrow at line 520; the C
  source has a fixed nine-iteration loop and no conditional branch.
  p521_u64_subb (p521/src/scalar_impl.h:59-70) has a native 128-bit path at
  lines 61-63 and a 32-bit fallback at lines 65-68 (lo = (a & 0xffffffff) -
  (b & 0xffffffff) - bin; hi = (a >> 32) - (b >> 32) - (lo >> 63); *bout =
  hi >> 63), the path selected on 32-bit RISC-V because the target has no
  native __int128. Compiled with Ubuntu clang 18.1.3 (1ubuntu1),
  --target=riscv32, -ffreestanding, VERIFY off and EXHAUSTIVE_TEST_ORDER off
  at -O1, -O2, -O3 and -Os for the default target and for -march=rv32im,
  rv32imac and rv32i (compile-only -S), a noinline wrapper
  int w1783_high(const p521_scalar *a) { return p521_scalar_is_high(a); }
  has exactly one conditional branch in its body at every setting. At -O1 and
  -Os that branch is the public loop latch at line 516 (bne on the loop
  counter). At -O2 and -O3 the loop is fully unrolled and the single branch
  is beqz at line 68 on a register a2 built at line 66 from the loaded top
  limb a->d[8] (lw at offset 64 of the scalar) and the running borrow, via
  sltiu a2, a3, 256 followed by xori/or with the carry of add a3, sign-extended
  borrow, a->d[8]. Both successors return a borrow value (slti a0, a1, 0 on
  the fall-through path; lw a0, 68(a0); sltu a0, a1, a0 on the branch target),
  so the branch direction is the secret result of the HALF_N - a comparison
  for the top limb and is reachable for canonical scalars (a->d[8] below or at
  0x100). With the same probe, gcc-13 13.3.0 and clang-18 x86-64, avr-gcc 7.3.0
  (atmega328p) and sh-elf-gcc 13.2.0 (-m2a) have only the line 516 loop latch
  at -O1/-O2/-Os and no branch at -O3; clang-18 for s390x and powerpc64
  reproduces the native-int128 borrow branches at line 63 already reported in
  FND-139340, and clang-18 for rv64, mips, mipsel, wasm32 and sparcv9 is
  branchless in this wrapper.
targets:
  - "IMP-ext-libsecp521r1"
  - "COD-ext-libsecp521r1-scalar-group-ecmult"
assumptions:
  - "Target is a 32-bit RISC-V processor without native __int128 compiled with clang 18.1.3 --target=riscv32 (-march=rv32im, rv32imac or rv32i or default) at -O1, -O2, -O3 or -Os, VERIFY off, EXHAUSTIVE_TEST_ORDER off; the 32-bit target selects SECP256K1_WIDEMUL_INT64 and the 21x25 field backend, while the scalar code is field-width independent."
  - "All source inspection is read-only at commit 5576d1da62415864b2046e0e208ad63f89d95258; the compiler was invoked compile-only (-S) on unmodified headers with a declarative-only freestanding libc header shim (prototypes for memcpy, memset, malloc, free, abort, printf, fprintf, stderr), and no upstream test, script or binary was linked or executed."
  - "An observer able to measure timing, instruction count, branch predictor state or power during a call of p521_scalar_is_high learns the top-limb comparison of the secret scalar against P521_SC_HALF_N and the running borrow; returned values are unchanged."
evidence: >-
  Compile-only assembly audit of unmodified rbitcoin-org/libsecp521r1 at
  commit 5576d1da62415864b2046e0e208ad63f89d95258. git hash-object matched
  the pinned manifest: p521/src/scalar_impl.h
  8278df4baf268279963cdadd4825db7f699ccb2d, p521/src/scalar.h
  164c97e260fc3186ec65b413963686a74d06971b, p521/src/curves/secp521r1.h
  76a696973965b6a16b1ebf3c4aab824aba6760aa, p521/README.md
  7a31248104e815790ffd60f8a6753c8530e94a42, p521/src/ecmult_impl.h
  013586ad1456fa80b01f699955f872480ee61c04, p521/src/p521_impl.h
  96863a2cd061c76388cd4fe181b1edc6cbefa648. The wrapper probe includes the
  unmodified scalar_impl.h with VERIFY off. clang-18 18.1.3 --target=riscv32
  -S: the w1783_high wrapper has 1 conditional branch at every setting; at
  -O1/-Os it is the line 516 loop latch; at -O2/-O3 it is beqz at line 68 on
  the secret top-limb borrow chain. Evidence file
  findings/FND-344763/evidence/clang-18-riscv32-p521_scalar_is_high.txt
  records commands, compiler versions, the per-optimization-level and
  per-march branch table, the verbatim -O2 wrapper tail and the controls
  (gcc-13/clang-18 x86-64, avr-gcc 7.3.0, sh-elf-gcc 13.2.0, clang-18 s390x,
  powerpc64, 32-bit powerpc, rv64, mips, mipsel, wasm32, sparcv9).
evidence_receipts:
  - claim: "p521_scalar_is_high (scalar_impl.h:510-521) is a fixed nine-iteration loop calling p521_u64_subb on p521_sc_half_n[i] and a->d[i] at line 518 and returning (int)borrow at line 520; p521_u64_subb (lines 59-70) has a 32-bit fallback at lines 65-68; the C source has no conditional branch."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned header at commit 5576d1da."
  - claim: "clang-18 18.1.3 --target=riscv32 emits one branch in the w1783_high wrapper at -O1..-Os for default, rv32im, rv32imac and rv32i; at -O2/-O3 it is beqz at line 68 on the secret top-limb borrow of a->d[8] plus the running borrow, at -O1/-Os only the public line 516 loop latch."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Compile-only assembly (-S) of unmodified headers through one wrapper probe; no execution, simulation or dynamic branch count was made."
    evidence_path: "findings/FND-344763/evidence/clang-18-riscv32-p521_scalar_is_high.txt"
  - claim: "p521_scalar_is_high is called on the signing scalar at ecdsa_impl.h:205 and on the scalar being recoded at ecmult_impl.h:146, and on public signature scalars at p521_impl.h:438 and :469."
    pin_index: 3
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned call sites; ecdsa_impl.h is not listed in the PIN-EXT-ext-libsecp521r1 path manifest and is cited by path and blob in the body."
  - claim: "p521/README.md:65-71 lists constant-time scalar arithmetic among the constant-time secret paths, and the helper comment at scalar_impl.h:58 says the 32-bit fallback prevents secret branches on 32-bit compilers."
    pin_index: 4
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned README and header lines."
finder_confidence: 0.93
prior_art: "Checked merged records on main (refs/remotes/upstream/main 60adb1bf4a) with MCP search on p521_scalar_is_high riscv32, clang-18 riscv32 branch, riscv32 p521_u64_subb and p521_scalar_is_high constant time; gh pr list --state all for 'riscv32', 'clang-18 riscv', 'p521_scalar_is_high' and 'is_high'; the lane drafts and wNNN_progress notes; and duplicate_check on the finding title and both follow-up titles. FND-122570 (merged, clang 19.1.7) reports the 32-bit p521_u64_subb fallback branches on Thumb-1/Cortex-M0 and 32-bit PowerPC; FND-139537, FND-139254 and FND-139646 (merged) report p521_scalar_is_high branches for clang 21.1.8 on Thumb-1 and PPC32; FND-294936 (merged) is or1k-elf-gcc 13.2.0 is_high and FND-296853 (merged) is clang-18 18.1.3 AVR is_high. GRV-116161 (clang 22.1.8) finds RISC-V 32/64 branchless for p521_u64_subb, and GRV-081648 (clang 19.1.7) finds RV32 branches on the running borrow in the order comparison at -O2/-O3. None of those records reports clang-18 18.1.3 riscv32 lowering of p521_scalar_is_high; the compiler version and target pair is new."
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar_impl.h"
    blob: "8278df4baf268279963cdadd4825db7f699ccb2d"
    lines: "510-521"
    symbol: "p521_scalar_is_high"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar_impl.h#L510-L521"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar_impl.h"
    blob: "8278df4baf268279963cdadd4825db7f699ccb2d"
    lines: "59-70"
    symbol: "p521_u64_subb"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar_impl.h#L59-L70"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar.h"
    blob: "164c97e260fc3186ec65b413963686a74d06971b"
    lines: "40-48"
    symbol: "p521_scalar_is_high declaration at L45"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar.h#L40-L48"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/ecmult_impl.h"
    blob: "013586ad1456fa80b01f699955f872480ee61c04"
    lines: "140-150"
    symbol: "p521_scalar_is_high call at L146"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/ecmult_impl.h#L140-L150"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/README.md"
    blob: "7a31248104e815790ffd60f8a6753c8530e94a42"
    lines: "65-71"
    symbol: "Constant-time secret paths"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/README.md#L65-L71"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/curves/secp521r1.h"
    blob: "76a696973965b6a16b1ebf3c4aab824aba6760aa"
    lines: "62-65"
    symbol: "P521_SC_N, P521_SC_NC, P521_SC_HALF_N"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/curves/secp521r1.h#L62-L65"
links:
  - type: "about"
    target: "IMP-ext-libsecp521r1"
  - type: "about"
    target: "COD-ext-libsecp521r1-scalar-group-ecmult"
  - type: "cites"
    target: "FND-139537"
    note: "Merged clang 21.1.8 Thumb-1/PPC32 is_high finding; different compiler version and target from clang-18 18.1.3 riscv32."
  - type: "cites"
    target: "FND-122570"
    note: "Merged clang 19.1.7 32-bit p521_u64_subb finding on Thumb-1/Cortex-M0 and 32-bit PowerPC; different version and target."
  - type: "cites"
    target: "FND-296853"
    note: "Merged clang-18 18.1.3 AVR is_high finding; same compiler version on a different target, this record reports the riscv32 backend branch."
  - type: "cites"
    target: "GRV-081648"
    note: "Prior clang 19.1.7 RV32 record finding branches on the running borrow in the order comparison; this record is clang-18 18.1.3 and the HALF_N comparison of is_high."
  - type: "cites"
    target: "GRV-116161"
    note: "Prior clang 22.1.8 null result finding riscv32 p521_u64_subb branchless; different compiler version."
follow_ups:
  - title: "Does clang-18 18.1.3 for 32-bit PowerPC or Thumb-1 lower p521_scalar_is_high to secret branches?"
    question: "With clang-18 18.1.3 --target=powerpc or --target=thumbv6m-none-eabi at -O1, -O2, -O3 and -Os (VERIFY off), does p521_scalar_is_high (p521/src/scalar_impl.h:510-521) lower the 32-bit fallback p521_u64_subb borrow chain to secret-dependent conditional branches, and how many per level?"
    why: "Merged FND-122570 is clang 19.1.7 and FND-139537/FND-139646 are clang 21.1.8 on Thumb-1 and PPC32; no record measures the clang-18 18.1.3 lowering of p521_scalar_is_high on those targets."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-scalar-group-ecmult"]
    severity_guess: low
  - title: "Does or1k-elf-gcc 14.2.0 lower p521_scalar_is_high to secret borrow branches at -O1..-Os?"
    question: "With or1k-elf-gcc 14.2.0 at -O1, -O2, -O3 and -Os (VERIFY off, default flags), does p521_scalar_is_high (p521/src/scalar_impl.h:510-521) lower the nine-limb p521_u64_subb borrow chain to secret l.bf branches, and how do the counts compare with or1k-elf-gcc 13.2.0 in FND-294936?"
    why: "FND-294936 measures or1k-elf-gcc 13.2.0 is_high, and FND-172249 is or1k-elf-gcc 14.2.0 on p521_u64_addc/subb but does not name p521_scalar_is_high; no record gives the 14.2.0 is_high counts."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-scalar-group-ecmult"]
    severity_guess: low
---

# clang-18 18.1.3 --target=riscv32 lowers p521_scalar_is_high to a secret branch at -O2/-O3

## What the text says

p521_scalar_is_high (p521/src/scalar_impl.h lines 510-521) subtracts a from HALF_N limb
by limb with p521_u64_subb (lines 59-70) at line 518 and returns the final borrow at
line 520, so it returns 1 exactly when a is above (n - 1)/2. The C source has a fixed
loop and no branch; the 32-bit fallback at lines 65-68 is commented as avoiding secret
branches on 32-bit compilers.

## The issue

Compiled with clang 18.1.3 --target=riscv32 at -O2 and -O3, a wrapper around this
function has one conditional branch: beqz at line 68 testing the top limb a->d[8] and
the running borrow. At -O1 and -Os the only branch is the public loop latch. The 32-bit
fallback is selected because the target has no native 128-bit integer.

## Does it matter

It runs on the signing scalar at ecdsa_impl.h line 205 and on the recoded scalar at
ecmult_impl.h line 146, plus public signature scalars at p521_impl.h lines 438 and 469.
An observer learns the top-limb comparison against HALF_N and the borrow; returned
values are unchanged.

## What would fix it

Rebuild the top-limb borrow without a branch, for example with a sign mask or a
compiler barrier, or document that this build is not constant-time.

## Words I introduce

- 32-bit fallback: the #else branch of p521_u64_subb at scalar_impl.h lines 64-69,
  selected when the target has no native __int128.
- 21x25: the uint64 Mersenne field backend that 32-bit targets select by default.
- sltiu / beqz: RISC-V immediate set-less-than-unsigned and branch-if-zero instructions
  emitted by clang for the borrow test.

## Prior art and differences

FND-139537, FND-139254 and FND-139646 (merged) report p521_scalar_is_high branches for
clang 21.1.8 on Thumb-1 and PPC32; FND-122570 (merged) reports clang 19.1.7 Thumb-1 and
PPC32 branches in the 32-bit p521_u64_subb; FND-296853 (merged) is clang-18 18.1.3 AVR
is_high; FND-294936 (merged) is or1k-elf-gcc 13.2.0 is_high; FND-139340 (merged) is
clang 21.1.8 on s390x and powerpc64. GRV-116161 (clang 22.1.8) finds riscv32
p521_u64_subb branchless and GRV-081648 (clang 19.1.7) finds RV32 branches on the
running borrow in the order comparison. None reports clang-18 18.1.3 riscv32 lowering
of p521_scalar_is_high.

## Scope and method

Compile-only assembly audit of unmodified rbitcoin-org/libsecp521r1 at commit
5576d1da62415864b2046e0e208ad63f89d95258; nothing was linked or executed. Wrapper int
w1783_high(const p521_scalar *a) returns p521_scalar_is_high(a) over the unmodified
pinned header with VERIFY off, -g1, compile-only (-S). Counts are conditional branch
instructions in the wrapper body attributed by .loc:

| clang-18 18.1.3 --target=riscv32 | -O1 | -O2 | -O3 | -Os |
| --- | --- | --- | --- | --- |
| default target | 1 at 516 | 1 at 68 | 1 at 68 | 1 at 516 |
| -march=rv32im | 1 at 516 | 1 at 68 | 1 at 68 | 1 at 516 |
| -march=rv32imac | 1 at 516 | 1 at 68 | 1 at 68 | 1 at 516 |
| -march=rv32i | 1 at 516 | 1 at 68 | 1 at 68 | 1 at 516 |

Line 516 is the public loop latch. At -O2 and -O3 the loop is fully unrolled and the
remaining branch is beqz at line 68; the register it tests (a2) is built at line 66 from
the loaded top limb a->d[8] (lw at offset 64 of the scalar) and the running borrow, via
sltiu a2, a3, 256 followed by xori/or with the carry of add a3, sign-extended borrow,
a->d[8]. Both successors return a borrow value (slti a0, a1, 0 on the fall-through path,
and lw a0, 68(a0) with sltu a0, a1, a0 on the branch target), so the branch direction is
the secret result of the HALF_N - a comparison for the top limb, reachable for canonical
scalars with bits around 0x100 in a->d[8].

Controls with the same probe: gcc-13 13.3.0 and clang-18 x86-64, avr-gcc 7.3.0
(atmega328p) and sh-elf-gcc 13.2.0 (-m2a) leave only the line 516 loop latch at
-O1/-O2/-Os and no branch at -O3. clang-18 for s390x and powerpc64 reproduces the
native-int128 borrow branches at line 63 already reported in FND-139340 (clang 21.1.8);
clang-18 for powerpc32 has 14 branches at lines 66/68/518 at -O2; clang-18 for rv64,
mips, mipsel, wasm32 and sparcv9 has no branch in the wrapper body at -O2. The evidence
file findings/FND-344763/evidence/clang-18-riscv32-p521_scalar_is_high.txt records
commands, compiler versions, the branch table, the verbatim -O2 wrapper tail and the
controls. Only -O1, -O2, -O3 and -Os were compiled; no dynamic branch count or timing
was measured.
