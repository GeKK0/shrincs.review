---
id: "FND-353347"
type: "finding"
title: "clang-18 18.1.3 --target=sparc lowers p521_scalar_is_high to secret borrow branches"
summary: "In libsecp521r1 at 5576d1da, Ubuntu clang 18.1.3 --target=sparc (SPARC V8) lowers p521_scalar_is_high (scalar_impl.h:510-520) to 30/43 secret conditional branches at -O2/-O3 and 3-5 per limb at -O1/-Os; -mcpu=v9 uses movcc (0 at -O2/-O3); x86-64 branchless."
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
task: "TASK-106485"
lease: "LSE-404323"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: >-
  Fits the low row of policy/severity.yaml: a concrete constant-time deviation
  with no path to a wrong result. p521/README.md:65-71 lists constant-time
  scalar arithmetic among the constant-time secret paths and the pin carries
  constant_time_claim: true; the helper comment at p521/src/scalar_impl.h:58
  says the 32-bit fallback exists so 32-bit compilers do not lower the borrow
  test into secret branches. p521_scalar_is_high (scalar_impl.h:510-521)
  subtracts a from HALF_N limb by limb through p521_u64_subb (lines 59-70) at
  line 518 and returns the final borrow at line 520; the 32-bit fallback at
  lines 64-69 is selected on 32-bit SPARC because the target has no native
  __int128. It is called on the signing scalar at ecdsa_impl.h:205 (high =
  p521_scalar_is_high(sigs), then p521_scalar_cond_negate at 206) and on the
  scalar being recoded at ecmult_impl.h:146, plus on public signature scalars
  at p521_impl.h:438 and :469. On 32-bit SPARC V8 with clang 18.1.3 the borrow
  chain of line 66 (hi = (a >> 32) - (b >> 32) - (lo >> 63)) is emitted as
  conditional branches on the loaded secret limb halves and the running
  borrow, so an observer of timing, instruction path, branch state or power
  learns the HALF_N - a comparison and the borrow. Returned values are
  unchanged (for a == n - 1 the borrow chain ends in borrow 1, as GRV-074118
  and GRV-075211 record for the whole range above HALF_N); kept low following
  the accepted is_high lowerings FND-344763, FND-296853 and FND-294936.
claim: >-
  In rbitcoin-org/libsecp521r1 at PIN-EXT-ext-libsecp521r1 commit
  5576d1da62415864b2046e0e208ad63f89d95258 (constant_time_claim: true),
  p521_scalar_is_high (p521/src/scalar_impl.h:510-521) sets borrow = 0, loops
  i = 0..8 calling p521_u64_subb(&dummy, &borrow, p521_sc_half_n[i], a->d[i],
  borrow) at line 518, and returns (int)borrow at line 520; the C source has a
  fixed nine-iteration loop and no conditional branch, and the function
  returns 1 for a == n - 1 because HALF_N - (n - 1) < 0 leaves the final borrow
  at 1. p521_u64_subb (scalar_impl.h:59-70) has a native 128-bit path at lines
  61-63 and a 32-bit fallback at lines 64-69 (lo = (a & 0xffffffff) - (b &
  0xffffffff) - bin; hi = (a >> 32) - (b >> 32) - (lo >> 63); *diff = (lo &
  0xffffffff) | (hi << 32); *bout = hi >> 63), selected on 32-bit SPARC
  because the target has no native __int128. Compiled compile-only (-S, -g1,
  VERIFY off, EXHAUSTIVE_TEST_ORDER off) with Ubuntu clang 18.1.3 (1ubuntu1)
  --target=sparc, a noinline wrapper int w1844_is_high(const p521_scalar *a) {
  return p521_scalar_is_high(a); } has conditional branches at lines 66 and 68
  at every optimization level: at -O2 the loop is unrolled and the body has 30
  conditional branches (25 attributed to line 66:47, 5 to line 68:16), at -O3
  43 (37 at 66:47, 6 at 68:16); at -O1 and -Os the loop is kept and its body
  has 3 conditional branches per iteration at line 66 (5 with -mcpu=leon3 at
  -O1) beside the public counter test at line 516 (cmp counter, 72; be/bne).
  The conditions read the loaded secret limb a->d[i] (ldd [%i0+offset]) and the
  constant p521_sc_half_n[i] limb: for example at -O2 the first limb does cmp
  %i3, %i4 with bgu to build a borrow mask, then cmp %g2, 0 with bne and be on
  the running carry, and the last limb's borrow is selected by cmp %i1, 0 with
  bl and be at line 68:16. With -mcpu=v9 the same conditions become movgu,
  movne and move %icc and the body has 0 conditional branches at -O2/-O3 and
  only the line 516 latch at -O1/-Os, which identifies the V8 branches as a
  code-generation choice for a value-dependent condition. Default CPU, -mcpu=v8
  and -mcpu=leon3 all branch; counts are identical for the default 21x25 and
  the forced 9x58 field backend. Controls with the same probe: clang-18 and
  gcc-13 on x86-64 emit 0 conditional jumps at -O2/-O3 (sete/setne only) and
  only the line 516 loop latch at -O1/-Os.
targets:
  - "IMP-ext-libsecp521r1"
  - "COD-ext-libsecp521r1-scalar-group-ecmult"
assumptions:
  - "Target is a 32-bit SPARC V8 processor compiled with Ubuntu clang 18.1.3 --target=sparc (default CPU, -mcpu=leon3 or -mcpu=v8) at -O1, -O2, -O3 or -Os, VERIFY off, EXHAUSTIVE_TEST_ORDER off; the helper is field-width independent, so the 21x25 and forced 9x58 field backends compile it identically."
  - "All source inspection is read-only at commit 5576d1da62415864b2046e0e208ad63f89d95258; the compiler was invoked compile-only (-S) on unmodified headers with a declarative-only freestanding libc header shim, and no upstream test, script or binary was linked or executed."
  - "An observer able to measure timing, instruction count, branch predictor state or power during a call of p521_scalar_is_high learns the top-limb comparison of the secret scalar against P521_SC_HALF_N and the running borrow; returned values are unchanged."
evidence: >-
  Compile-only assembly audit of unmodified rbitcoin-org/libsecp521r1 at
  commit 5576d1da62415864b2046e0e208ad63f89d95258. git hash-object matched
  the pinned manifest: p521/src/scalar_impl.h
  8278df4baf268279963cdadd4825db7f699ccb2d, p521/src/scalar.h
  164c97e260fc3186ec65b413963686a74d06971b, p521/src/curves/secp521r1.h
  76a696973965b6a16b1ebf3c4aab824aba6760aa, p521/src/ecmult_impl.h
  013586ad1456fa80b01f699955f872480ee61c04, p521/src/p521_impl.h
  96863a2cd061c76388cd4fe181b1edc6cbefa648, p521/README.md
  7a31248104e815790ffd60f8a6753c8530e94a42. clang-18 18.1.3 --target=sparc
  -S: the w1844_is_high wrapper has 4 conditional branches at -O1 (default),
  6 with -mcpu=leon3 at -O1, 4 at -Os and 30/43 at -O2/-O3, all attributed to
  scalar_impl.h lines 66 and 68 except the line 516 loop latch; -mcpu=v9 has
  1 (latch only) at -O1/-Os and 0 at -O2/-O3. Evidence file
  findings/FND-353347/evidence/clang-18-sparc-p521_scalar_is_high.txt records
  the compiler version, commands, the branch table, the verbatim -O1, -Os and
  v9 assemblies, the -O2 head and tail, and the x86-64 clang-18/gcc-13
  controls.
evidence_receipts:
  - claim: "p521_scalar_is_high (scalar_impl.h:510-521) is a fixed nine-iteration loop calling p521_u64_subb on p521_sc_half_n[i] and a->d[i] at line 518 and returning (int)borrow at line 520; p521_u64_subb (59-70) has a 32-bit fallback at 64-69; the C source has no branch; for a == n - 1 the final borrow is 1."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned header at commit 5576d1da."
  - claim: "clang-18 18.1.3 --target=sparc emits conditional branches at lines 66 and 68 in the w1844_is_high wrapper: 30 at -O2, 43 at -O3, 4 at -O1 and -Os (default CPU and -mcpu=v8), 6 at -O1 with -mcpu=leon3; -mcpu=v9 emits movgu/movne/move with 0 at -O2/-O3 and only the line 516 latch at -O1/-Os."
    pin_index: 1
    method: "runner"
    result: "supports"
    limitations: "Compile-only assembly (-S) of unmodified headers through one wrapper probe; no execution, simulation or dynamic branch count was made, and -Oz was not tested."
    evidence_path: "findings/FND-353347/evidence/clang-18-sparc-p521_scalar_is_high.txt"
  - claim: "p521_scalar_is_high is called on the signing scalar at ecdsa_impl.h:205 and on the scalar being recoded at ecmult_impl.h:146, and on public signature scalars at p521_impl.h:438 and :469."
    pin_index: 3
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned call sites; ecdsa_impl.h is not listed in the PIN-EXT-ext-libsecp521r1 manifest and is cited by path and blob in the body."
  - claim: "p521/README.md:65-71 lists constant-time scalar arithmetic among the constant-time secret paths, and the pin carries constant_time_claim: true."
    pin_index: 4
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned README."
finder_confidence: 0.92
prior_art: "Checked merged records on main (refs/remotes/upstream/main 4ce53d85ca) with MCP search on p521_scalar_is_high SPARC, SPARC V8 clang secret branch, p521_u64_subb SPARC and is_high sparc; gh pr list --state all for 'sparc', 'sparc is_high', 'SPARC V8 clang', 'clang-18 sparc'; a grep of drafts/FND-*.md; the lane progress notes; and duplicate_check on the finding title and both follow-up titles (all duplicate: false). FND-344763 (accepted) is clang-18 18.1.3 --target=riscv32 is_high; FND-296853 (accepted) is clang-18 18.1.3 --target=avr is_high; FND-294936 (accepted) is or1k-elf-gcc 13.2.0 is_high; FND-139537, FND-139254 and FND-139646 (accepted) are clang 21.1.8 is_high on Thumb-1/PPC32; FND-122570 (accepted) is clang 19.1.7 32-bit p521_u64_subb on Thumb-1/PPC32. For SPARC V8 specifically, FND-157627 (accepted) covers Debian clang 14.0.6 lowering p521_u64_subb inside p521_sc_gte_n for set_b66, set_b66_wide, add and mul, FND-157628 and FND-157629 cover clang 14.0.6 field helpers, FND-142055 is PPC32, and FND-343869 is clang 18/22 SPARC V8 for the 9x58 int128_struct carries; none of them names p521_scalar_is_high, which calls p521_u64_subb directly and not through p521_sc_gte_n. GRV-191365 (accepted null) shows GCC 13.3.0 keeps the 32-bit p521_u64_subb fallback branchless on MIPS and SPARC V8, but that is GCC and the subb helper, not clang-18 on the is_high half-split. Open PR 247111 (FND-352877, this worker) is the same compiler and target for p521_scalar_is_zero, a different function; FND-352904 (open PR 247114) is the same compiler on m68k for is_high, a different target. No record reports clang-18 18.1.3 --target=sparc lowering of p521_scalar_is_high."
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
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/p521_impl.h"
    blob: "96863a2cd061c76388cd4fe181b1edc6cbefa648"
    lines: "430-472"
    symbol: "public callers at L438 and L469"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/p521_impl.h#L430-L472"
links:
  - type: "about"
    target: "IMP-ext-libsecp521r1"
  - type: "about"
    target: "COD-ext-libsecp521r1-scalar-group-ecmult"
  - type: "cites"
    target: "FND-344763"
    note: "Accepted clang-18 18.1.3 --target=riscv32 is_high finding at -O2/-O3; this record is the same compiler version on SPARC V8, a different target and branch table."
  - type: "cites"
    target: "FND-296853"
    note: "Accepted clang-18 18.1.3 --target=avr is_high finding; different target."
  - type: "cites"
    target: "FND-294936"
    note: "Accepted or1k-elf-gcc 13.2.0 is_high finding; different toolchain and target."
  - type: "cites"
    target: "FND-157627"
    note: "Accepted Debian clang 14.0.6 SPARC V8 finding for p521_u64_subb inside p521_sc_gte_n (set_b66, set_b66_wide, add, mul); this record is clang 18.1.3 and p521_scalar_is_high, which calls p521_u64_subb directly."
  - type: "cites"
    target: "GRV-191365"
    note: "Accepted null showing GCC 13.3.0 keeps the 32-bit p521_u64_subb fallback branchless on MIPS and SPARC V8; that is GCC, this record is clang-18 on the is_high loop."
  - type: "cites"
    target: "GRV-074118"
    note: "Prior null record that is_high returns borrow 1 above HALF_N including the maximal scalar; this record adds the clang-18 SPARC V8 lowering of that borrow chain."
follow_ups:
  - title: "Does clang-18 18.1.3 --target=sparc lower p521_sc_gte_n and set_b66 borrow chains to secret branches?"
    question: "With Ubuntu clang 18.1.3 --target=sparc at -O1, -O2, -O3 and -Os (VERIFY off, default CPU, -mcpu=leon3, -mcpu=v8), do the p521_u64_subb loops in p521_sc_gte_n and p521_scalar_set_b66/set_b66_wide (p521/src/scalar_impl.h:72-80 and 176-207) emit the same secret conditional branches at line 66, how many at each level, and does -mcpu=v9 remove them?"
    why: "FND-157627 measures Debian clang 14.0.6 on SPARC V8 for these functions and FND-352877 (open PR) is clang 18.1.3 SPARC V8 for p521_scalar_is_zero; no record measures clang 18.1.3 SPARC V8 for p521_sc_gte_n or set_b66."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-scalar-group-ecmult"]
    severity_guess: low
  - title: "Does clang-18 18.1.3 --target=sparc lower p521_scalar_negate and cond_negate to secret branches?"
    question: "With clang 18.1.3 --target=sparc at -O1..-Os (VERIFY off), do p521_scalar_negate (p521/src/scalar_impl.h:523-535) and p521_scalar_cond_negate (lines 537-544) lower the zero test and the flag test to conditional branches, and does -mcpu=v9 use movcc?"
    why: "FND-289979 and FND-290134 (avr-gcc 7.3.0), FND-296355 (clang-18 AVR) and FND-289397 (or1k) cover these functions on other targets; no SPARC clang record names either function."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-scalar-group-ecmult"]
    severity_guess: low
---

# clang-18 18.1.3 --target=sparc lowers p521_scalar_is_high to secret borrow branches

## What the text says

p521_scalar_is_high (p521/src/scalar_impl.h lines 510-521) subtracts a from HALF_N
limb by limb with p521_u64_subb (lines 59-70) at line 518 and returns the final borrow
at line 520, so it returns 1 above (n - 1)/2; for a == n - 1 the borrow is 1. The C
source has a fixed loop and no branch; the 32-bit fallback at lines 64-69 is commented
as avoiding secret branches.

## The issue

Compiled with Ubuntu clang 18.1.3 --target=sparc at -O2, a wrapper around this
function has 30 conditional branches at lines 66 and 68 (25 and 5), and 43 at -O3 (37
and 6): the loop is unrolled and the borrow chain is emitted as branches on the loaded
secret limb halves and the running carry. At -O1 and -Os the loop keeps 3 such
branches per iteration at line 66 (5 with -mcpu=leon3 at -O1) beside the public latch
at line 516. With -mcpu=v9 the same conditions become movgu, movne and move %icc: 0
branches at -O2/-O3.

## Does it matter

It runs on the signing scalar at ecdsa_impl.h line 205 and the recoded scalar at
ecmult_impl.h line 146, plus public scalars at p521_impl.h lines 438 and 469. An
observer learns the HALF_N comparison and the borrow; returned values are unchanged.

## What would fix it

Rebuild the borrow chain without a branch, or compile this target with -mcpu=v9; or
document that SPARC V8 clang 18 builds are not constant-time here.

## Words I introduce

- 32-bit fallback: the #else branch of p521_u64_subb at scalar_impl.h lines 64-69,
  selected when the target has no native __int128.
- borrow mask: the -1/0 value the compiler builds at line 66 to subtract the borrow
  from the high half.
- -mcpu=v9 control: the same source compiled for V9, where the condition becomes a
  conditional move (movgu, movne, move) and no branch is emitted.

## Prior art and differences

FND-344763 (accepted) is clang-18 18.1.3 --target=riscv32 is_high; FND-296853
(accepted) is clang-18 18.1.3 --target=avr is_high; FND-294936 (accepted) is
or1k-elf-gcc 13.2.0 is_high; FND-139537, FND-139254 and FND-139646 (accepted) are
clang 21.1.8 is_high on Thumb-1 and PPC32; FND-122570 (accepted) is clang 19.1.7
p521_u64_subb on Thumb-1 and PPC32. For SPARC V8, FND-157627 (accepted) covers Debian
clang 14.0.6 p521_u64_subb inside p521_sc_gte_n for set_b66, set_b66_wide, add and
mul, and FND-343869 is clang 18/22 for the 9x58 int128_struct carries; neither names
p521_scalar_is_high. GRV-191365 (accepted null) is GCC 13.3.0 branchless on MIPS and
SPARC V8 for p521_u64_subb. FND-352877 (open PR 247111) is the same compiler and
target for p521_scalar_is_zero; FND-352904 (open PR 247114) is the same compiler on
m68k for is_high.

## Scope and method

Compile-only assembly audit of unmodified rbitcoin-org/libsecp521r1 at commit
5576d1da62415864b2046e0e208ad63f89d95258; nothing was linked or executed. Wrapper int
w1844_is_high(const p521_scalar *a) returns p521_scalar_is_high(a) over the unmodified
pinned header with VERIFY off, -g1, compile-only (-S). Counts are conditional branch
instructions in the wrapper body attributed by .loc:

| clang-18 18.1.3 --target=sparc | -O1 | -O2 | -O3 | -Os |
| --- | --- | --- | --- | --- |
| default CPU | 4 | 30 | 43 | 4 |
| -mcpu=leon3 | 6 | 30 | 43 | 4 |
| -mcpu=v8 | 4 | 30 | 43 | 4 |
| -mcpu=v9 control | 1 (latch) | 0 | 0 | 1 (latch) |

At -O1 and -Os the counts include the public loop latch at line 516; the remainder
are at line 66. At -O2 and -O3 all are at lines 66 and 68 (25 and 5 at -O2, 37 and 6
at -O3). The counts are the same for the default 21x25 and the forced 9x58 field
backend. Sample -O2 tail: cmp %i1, 0; bl .LBB2_46; cmp %i1, 0; be .LBB2_47; ret;
restore %g0, %i2, %o0. With -mcpu=v9 -O2 the same compare is cmp %i3, %o7; movgu
%icc, -1, %i4 and cmp %o7, 0; movne %icc, 1, %g2. Controls with the same probe:
clang-18 and gcc-13 on x86-64 have 0 conditional jumps at -O2/-O3 (sete/setne only)
and only the line 516 loop latch at -O1/-Os. Only -O1, -O2, -O3 and -Os were
compiled; -Oz was not tested and no dynamic branch count or timing was measured.
