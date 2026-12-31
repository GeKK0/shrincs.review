---
id: "FND-355831"
type: "finding"
title: "clang-18 18.1.3 s390x-linux-gnu lowers p521_scalar_set_b66_wide to 13/19 secret branches"
summary: "In libsecp521r1 at 5576d1da, clang-18 18.1.3 --target=s390x-linux-gnu (default z13, native __int128) lowers p521_scalar_set_b66_wide (scalar_impl.h:176-207) to 13/19 conditional branches at -O2/-O3 on secret input limbs; 8/6 sites take both ways in QEMU emulation."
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
task: "TASK-109025"
lease: "LSE-407072"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: >-
  Fits the low row of policy/severity.yaml: a concrete constant-time deviation
  with no path to a wrong result. p521/README.md:65-71 lists constant-time
  scalar arithmetic among the constant-time secret paths and the pin carries
  constant_time_claim: true. p521_scalar_set_b66_wide is called with the secret
  nonce buffer at p521/src/modules/schnorrsig/main_impl.h:57 (nonce_buf is the
  66-byte SHAKE256 output over the masked secret key, lines 51-55) and with the
  blinding scalar bytes at p521/src/ecmult_gen_impl.h:156 (copied at line 155).
  On s390x-linux-gnu with clang 18.1.3 at -O2/-O3 the p521_sc_gte_n comparison
  at scalar_impl.h:203 and the p521_sc_csub_n chain at line 204 compile to
  13/19 conditional branches on secret input limbs and borrows; emulation shows
  8/6 sites taking both directions. An observer of timing, instruction path or
  branch state learns those limb comparisons. The reduced scalar is unchanged;
  kept low following FND-139340, FND-354321 and FND-157627.
claim: >-
  In rbitcoin-org/libsecp521r1 at PIN-EXT-ext-libsecp521r1 commit
  5576d1da62415864b2046e0e208ad63f89d95258 (constant_time_claim: true),
  p521_scalar_set_b66_wide (p521/src/scalar_impl.h:176-207) reads the 66-byte
  big-endian input in a fixed 8-iteration loop (line 180), folds the top seven
  bits with hi * (2^521 - n) through p521_mul64 and p521_u64_add3 at lines
  184-201, and reduces once with ge = p521_sc_gte_n(w) at line 203 and
  p521_sc_csub_n(r->d, w, ge) at line 204; the C source has only fixed-count
  loops and masked selects. p521_sc_gte_n (lines 73-81) loops over nine limbs
  calling p521_u64_subb (lines 59-70), whose native arm at lines 60-63 computes
  secp256k1_uint128 t = (secp256k1_uint128)a - b - bin and *bout =
  (uint64_t)(t >> 127); p521_sc_csub_n (lines 90-102) repeats the same subb
  chain behind a volatile mask. On s390x-linux-gnu clang-18 18.1.3 defines
  __SIZEOF_INT128__ 16, so src/util.h:326-329 selects SECP256K1_WIDEMUL_INT128
  and SECP256K1_INT128_NATIVE. With VERIFY off and EXHAUSTIVE_TEST_ORDER off, a
  noinline wrapper int w1838_set_b66_wide(p521_scalar *r, const unsigned char
  *b) { p521_scalar_set_b66_wide(r, b); return 0; } compiled with Ubuntu clang
  18.1.3 (1ubuntu1) --target=s390x-linux-gnu (default command line, identical
  to -march=z13) has 7, 13 and 19 conditional branches at -O1, -O2 and -O3:
  at -O2 12 at scalar_impl.h:61 and 1 at line 63 (jhe 1, jlh 5, jnl 3, cgijlh
  3, jl 1) and at -O3 18 at line 61 and 1 at line 63 (jhe 1, je 4, jlh 5,
  jnl 3, cgije 3, jl 1); at -O1 the seven are the public loop latches at lines
  180, 189, 196, 76 and 96 plus two jlh at line 63. Per limb clang compares a
  secret word with the constant n limb and branches to select between two
  16-byte constant vectors (for example jhe .LBB2_2 around two larl loads),
  then emits vecg followed by jlh that skips vchlgs, and jnl around another
  constant-vector pair; the taken and not-taken paths execute vchlgs or not and
  load different constants. Emulating the compiled -O2/-O3 binaries built from
  the same pinned header (freestanding ELF linked with Ubuntu LLD 18.1.3, run
  under qemu-s390x-static 8.2.2 with -singlestep -d exec) on ten 66-byte
  inputs (0, 1, n-1, n, n+1, 2^521-1, 2^521, 2^528-1, 0xaa.., 0x55..) returns
  exactly bin mod n on every input at -O1/-O2/-O3, and 8 of the 13 branch sites
  at -O2 take both directions (for example 0x10018c8 clgrjhe taken 3 and not
  taken 7, 0x10018f4 jnl 3/7, 0x100191e jnl 5/5, 0x1001974 cgijlh 6/4, 0x1001a06
  jl 7/3); at -O3 6 of 19 sites take both directions. At -O1 the ten-input
  trace showed no both-direction site: both line-63 jlh fell through on all ten
  inputs. Controls with the same probe: -DUSE_FORCE_WIDEMUL_INT128_STRUCT gives
  5, 0, 0 branches at -O1/-O2/-O3; -march=z196 gives 5, 0, 0; -march=z10 gives
  7, 5, 8; -march=z15 gives 7, 13, 19; x86-64 clang-18 and gcc-13 give 0 at
  -O1/-O2/-O3.
targets:
  - "IMP-ext-libsecp521r1"
  - "COD-ext-libsecp521r1-scalar-group-ecmult"
assumptions:
  - "Target is s390x-linux-gnu compiled with clang 18.1.3 (1ubuntu1) at -O2 or -O3 (default command line, identical to -march=z13, with the vector facility), VERIFY off, EXHAUSTIVE_TEST_ORDER off; __SIZEOF_INT128__ 16 selects the native 128-bit arm of p521_u64_subb (scalar_impl.h:60-63)."
  - "All source inspection is read-only at commit 5576d1da62415864b2046e0e208ad63f89d95258; compilers were invoked compile-only (-S and -c) on unmodified headers with a declarative-only freestanding libc header shim. The compiled s390x objects were run under qemu-s390x-static 8.2.2 (TCG emulation), not on s390x hardware."
  - "An observer able to measure timing, instruction count, branch predictor state or power during a p521_scalar_set_b66_wide call on the nonce or blinding bytes learns the secret limb comparisons and borrows of the reduction."
evidence: >-
  Compile-only assembly audit of unmodified rbitcoin-org/libsecp521r1 at commit
  5576d1da62415864b2046e0e208ad63f89d95258. git hash-object matched the pinned
  manifest: p521/src/scalar_impl.h 8278df4baf268279963cdadd4825db7f699ccb2d,
  p521/src/curves/secp521r1.h 76a696973965b6a16b1ebf3c4aab824aba6760aa,
  p521/README.md 7a31248104e815790ffd60f8a6753c8530e94a42, p521/src/scalar.h
  164c97e260fc3186ec65b413963686a74d06971b,
  p521/src/modules/schnorrsig/main_impl.h
  1388b9f9aba2f0ae14d5b561a090cee6b1fba50e, p521/src/ecmult_gen_impl.h
  4aff7f1cfacda0895129a00726ce293943824a68. The noinline wrapper
  w1838_set_b66_wide has 7 conditional branches at -O1 (loop latches at lines
  180, 189, 196, 76 and 96 plus two jlh at line 63), 13 at -O2 (12 at line 61,
  1 at line 63; jhe 1, jlh 5, jnl 3, cgijlh 3, jl 1) and 19 at -O3 (18 at line
  61, 1 at line 63; jhe 1, je 4, jlh 5, jnl 3, cgije 3, jl 1). Emulation of
  the -O1..-O3 objects with qemu-s390x-static 8.2.2 on ten 66-byte inputs
  returned bin mod n exactly on every input; at -O2 8 of 13 branch sites took
  both directions and at -O3 6 of 19; at -O1 no site took both directions in
  the sample. Evidence file findings/FND-355831/evidence/clang-18-s390x-p521_scalar_set_b66_wide.txt
  records commands, compiler versions, the branch table, the .loc-attributed
  branch lists, verbatim excerpts, the emulation tallies and the controls.
evidence_receipts:
  - claim: "p521_scalar_set_b66_wide (scalar_impl.h:176-207) reduces once through p521_sc_gte_n at line 203 and p521_sc_csub_n at line 204; p521_sc_gte_n (lines 73-81) calls p521_u64_subb (lines 59-70) whose native arm is lines 60-63."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned header at commit 5576d1da."
  - claim: "clang-18 18.1.3 --target=s390x-linux-gnu w1838_set_b66_wide wrapper: 7/13/19 conditional branches at -O1/-O2/-O3; -DUSE_FORCE_WIDEMUL_INT128_STRUCT gives 5/0/0 and -march=z196 gives 5/0/0, while -march=z10 gives 7/5/8 and -march=z15 gives 7/13/19."
    pin_index: 1
    method: "runner"
    result: "supports"
    limitations: "Compile-only assembly (-S) of unmodified headers through one noinline wrapper probe."
    evidence_path: "findings/FND-355831/evidence/clang-18-s390x-p521_scalar_set_b66_wide.txt"
  - claim: "qemu-s390x-static 8.2.2 emulation of the compiled wrapper on ten 66-byte inputs returns bin mod n exactly and at -O2 8 of 13 and at -O3 6 of 19 branch sites take both directions; at -O1 none did in the sample."
    pin_index: 1
    method: "runner"
    result: "supports"
    limitations: "Software emulation (qemu-user TCG) of compiled s390x machine code, not execution on s390x hardware; branch tallies are for the ten sampled vectors."
    evidence_path: "findings/FND-355831/evidence/clang-18-s390x-p521_scalar_set_b66_wide.txt"
  - claim: "schnorrsig/main_impl.h:57 calls p521_scalar_set_b66_wide on the 66-byte SHAKE256 nonce buffer; ecmult_gen_impl.h:156 calls it on the blinding scalar bytes copied at line 155."
    pin_index: 4
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned call sites."
  - claim: "p521/README.md:65-71 lists constant-time scalar arithmetic among the constant-time secret paths."
    pin_index: 6
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned README lines."
finder_confidence: 0.92
prior_art: "Checked merged records on main (refs/remotes/upstream/main) with MCP search on set_b66_wide s390x, clang-18 s390x and duplicate_check. GRV-211738 and GRV-090855 record source/arm64-level null results for set_b66_wide; GRV-191031 records clang-18 18.1.3 s390x add3 branchless. FND-354321 reports clang-18 18.1.3 powerpc-linux-gnu set_b66_wide; FND-345385 reports clang-18 18.1.3 riscv32 set_b66_wide (later refuted); FND-139327 reports clang 21.1.8 set_b66/set_b66_seckey flag checks on Cortex-M0/PPC32/PPC64; FND-139340 reports clang 21.1.8 s390x/powerpc64 native-int128 addc/subb (p521_scalar_add/half/mul/schnorrsig); FND-157627 reports clang 14.0.6 SPARC V8 subb in sc_gte_n; FND-143612 reports clang 19.1.7 32-bit fallback branches. None reports clang-18 18.1.3 --target=s390x-linux-gnu lowering of p521_scalar_set_b66_wide."
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar_impl.h"
    blob: "8278df4baf268279963cdadd4825db7f699ccb2d"
    lines: "176-207"
    symbol: "p521_scalar_set_b66_wide"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar_impl.h#L176-L207"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar_impl.h"
    blob: "8278df4baf268279963cdadd4825db7f699ccb2d"
    lines: "59-70"
    symbol: "p521_u64_subb"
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
    lines: "90-102"
    symbol: "p521_sc_csub_n"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar_impl.h#L90-L102"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/modules/schnorrsig/main_impl.h"
    blob: "1388b9f9aba2f0ae14d5b561a090cee6b1fba50e"
    lines: "51-57"
    symbol: "schnorr nonce derivation and p521_scalar_set_b66_wide call at L57"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modules/schnorrsig/main_impl.h#L51-L57"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/ecmult_gen_impl.h"
    blob: "4aff7f1cfacda0895129a00726ce293943824a68"
    lines: "155-157"
    symbol: "p521_ecmult_gen_blind p521_scalar_set_b66_wide call at L156"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/ecmult_gen_impl.h#L155-L157"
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
    target: "GRV-211738"
    note: "Prior merged null result for p521_scalar_set_b66_wide on clang 17 arm64; different compiler and target."
  - type: "cites"
    target: "GRV-090855"
    note: "Prior merged null result: set_b66_wide branch-free at source and compiled CT referred to FND-139340; this record adds the clang-18 s390x-linux-gnu lowering with counts and emulation."
  - type: "cites"
    target: "FND-354321"
    note: "Merged clang-18 18.1.3 powerpc-linux-gnu finding on set_b66_wide; different target and branch counts."
  - type: "cites"
    target: "FND-139340"
    note: "Merged clang 21.1.8 s390x/powerpc64 finding on native-int128 addc/subb; different compiler version and not the set_b66_wide probe."
  - type: "cites"
    target: "FND-139327"
    note: "Merged clang 21.1.8 finding on set_b66/set_b66_seckey flag checks on Cortex-M0/PPC32/PPC64; different compiler version, targets and functions."
  - type: "cites"
    target: "FND-157627"
    note: "Merged clang 14.0.6 SPARC V8 finding on p521_u64_subb inside p521_sc_gte_n; different compiler version and target."
follow_ups:
  - title: "Does clang-18 18.1.3 --target=s390x-linux-gnu lower p521_scalar_add to secret carry branches?"
    question: "With clang-18 18.1.3 --target=s390x-linux-gnu (default command line, native __int128) at -O1, -O2, -O3 and -Os (VERIFY off), does p521_scalar_add (p521/src/scalar_impl.h:252-267) lower its inlined p521_u64_addc carry chain (lines 31-42) and p521_sc_gte_n call at line 262 to conditional branches on secret limbs, and how many per level?"
    why: "This record measures p521_scalar_set_b66_wide's reduction; p521_scalar_add uses the same p521_u64_addc and p521_sc_gte_n helpers at lines 258-262 and no record gives its clang-18 18.1.3 s390x-linux-gnu lowering."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-scalar-group-ecmult"]
    severity_guess: low
  - title: "Does clang-18 18.1.3 --target=s390x-linux-gnu lower p521_scalar_cadd_bit to secret carry branches?"
    question: "With clang-18 18.1.3 --target=s390x-linux-gnu (default command line, native __int128) at -O1, -O2, -O3 and -Os (VERIFY off), does p521_scalar_cadd_bit (p521/src/scalar_impl.h:269-286) lower its inlined p521_u64_addc carry chain (lines 31-42) and p521_sc_gte_n call at line 283 to conditional branches on secret limbs and the flag, and how many per level?"
    why: "p521_scalar_cadd_bit calls p521_u64_addc at line 280 and p521_sc_gte_n at line 283; no record gives its clang-18 18.1.3 s390x-linux-gnu lowering and this record shows the same borrow helper branching inside set_b66_wide."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-scalar-group-ecmult"]
    severity_guess: low
---

# clang-18 18.1.3 s390x-linux-gnu lowers p521_scalar_set_b66_wide to 13/19 secret branches

## What the text says

p521_scalar_set_b66_wide (p521/src/scalar_impl.h, lines 176-207) reads a 66-byte
input in a fixed loop, folds the top seven bits with hi * (2^521 - n), and
reduces once through p521_sc_gte_n (lines 73-81) and p521_sc_csub_n (lines
90-102). Both call p521_u64_subb (lines 59-70), whose native arm (lines 60-63)
subtracts in a secp256k1_uint128 and extracts the borrow as
(uint64_t)(t >> 127). The C code has only fixed loops and masked selects.

## The issue

This finding is about libsecp521r1, not SHRINCS itself. Compiled with clang
18.1.3 for s390x-linux-gnu at -O2 and -O3, a wrapper over
p521_scalar_set_b66_wide has 13 and 19 conditional branches on secret input
limbs (lines 61 and 63). Per limb the code compares a secret word with the
constant modulus limb and branches to choose a constant vector; emulation on
ten 66-byte inputs shows 8 and 6 branch sites taking both directions and
returns bin mod n exactly. At -O1 there are 7 branches (loop latches and two
inner branches), and neither inner branch was taken in the sample.

## Does it matter

An observer of timing, instruction path or branch state learns the secret limb
comparisons and borrows during scalar parsing on nonce and blinding bytes. The
reduced scalar is unchanged.

## What would fix it

Use a mask-based borrow extraction that clang 18 keeps branch-free on this
target, compile with -march=z196 or -DUSE_FORCE_WIDEMUL_INT128_STRUCT, or
document the limitation.

## Words I introduce

- native-int128 arm: the lines 60-63 branch of p521_u64_subb selected when
  __SIZEOF_INT128__ is defined (here on s390x).
- z13 default: the clang 18.1.3 s390x-linux-gnu default command line emits the
  same code as -march=z13, i.e. with the vector facility; -march=z196 emits no
  branch at -O2/-O3.
- vecg / vchlgs / jlh: s390x vector-compare and compare-high instructions and
  the "jump if low or high" branch clang emits around them for 128-bit compares.

## Prior art and differences

GRV-211738 (merged) is an arm64 clang 17 null result for set_b66_wide; GRV-090855
(merged) says the source is branch-free and refers compiled constant-time cases
to FND-139340. FND-354321 (merged) reports clang-18 18.1.3 powerpc-linux-gnu
set_b66_wide with 13 branches at -O2/-O3; FND-345385 (clang-18 18.1.3 riscv32
set_b66_wide) was later refuted. FND-139327 (merged) reports clang 21.1.8
set_b66/set_b66_seckey flag checks on Cortex-M0, PPC32 and PPC64. FND-139340
(merged) reports clang 21.1.8 s390x and powerpc64 native-int128 addc/subb
branches in p521_scalar_add, p521_scalar_half, p521_scalar_mul and
secp521r1_schnorrsig_sign. FND-157627 (merged) reports clang 14.0.6 SPARC V8
p521_u64_subb branches in p521_sc_gte_n. FND-143612 and FND-122570 report the
32-bit fallback on Thumb-1/PPC32 with clang 19.1.7. None reports the clang-18
18.1.3 --target=s390x-linux-gnu default lowering of p521_scalar_set_b66_wide
with per-level counts and both-direction branch evidence.

## Scope and method

Compile-only assembly audit of unmodified rbitcoin-org/libsecp521r1 at commit
5576d1da62415864b2046e0e208ad63f89d95258. Wrapper int w1838_set_b66_wide(p521_scalar
*r, const unsigned char *b) with noinline calls p521_scalar_set_b66_wide(r, b)
over the unmodified pinned header with VERIFY off, -g1, compile-only (-S).
Counts are conditional branch instructions attributed by .loc:

| clang-18 18.1.3 --target=s390x-linux-gnu | -O1 | -O2 | -O3 |
| --- | --- | --- | --- |
| default command line (z13, native __int128) | 7 (latches@180,189,196,76,96 + 2 jlh@63) | 13 (12@61, 1@63) | 19 (18@61, 1@63) |
| -DUSE_FORCE_WIDEMUL_INT128_STRUCT | 5 | 0 | 0 |
| -march=z196 | 5 | 0 | 0 |
| -march=z10 | 7 | 5 | 8 |
| -march=z15 | 7 | 13 | 19 |

Dynamic check: the same wrapper was linked into a freestanding s390x ELF
(static, -nostdlib, Ubuntu LLD 18.1.3) with ten 66-byte inputs selected by
argv, and run under qemu-s390x-static 8.2.2 with -singlestep -d exec. The
72-byte output scalar equalled bin mod n on every input at all three levels.
At -O2 8 of 13 branch sites took both directions; at -O3 6 of 19; at -O1 none
did in the sample (the -O1 emulation binary adds one public memclear loop
branch). The evidence file
findings/FND-355831/evidence/clang-18-s390x-p521_scalar_set_b66_wide.txt records
the commands, versions, branch table, .loc-attributed branch lists, verbatim
excerpts, per-branch emulation tallies and controls.

The title's 13/19 refers to the -O2 and -O3 conditional branch counts in the
wrapper.
