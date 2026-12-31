---
id: "FND-356353"
type: "finding"
title: "clang-18 18.1.3 --target=powerpc-linux-gnu lowers p521_scalar_cadd_bit to secret branches"
summary: "In libsecp521r1 at 5576d1da, clang 18.1.3 --target=powerpc-linux-gnu (default ppc, no isel) lowers p521_scalar_cadd_bit's reduction (scalar_impl.h:283-284) to 18 branches at -O2/-O3 (9 varying) and 8 at -O1/-Os (2 at line 66 varying); isel removes them."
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
task: "TASK-110058"
lease: "LSE-407672"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: >-
  Fits the low row of policy/severity.yaml: a concrete constant-time deviation
  with no path to a wrong result. p521/README.md:65-71 lists constant-time
  scalar arithmetic among the constant-time secret paths and the pin carries
  constant_time_claim: true. p521/src/ctime_tests.c:105 calls
  p521_scalar_cadd_bit(&r, 130, flag) with flag from secret buf[65] at line 101.
  On 32-bit PowerPC without isel with clang 18.1.3 at -O2/-O3 the reduction
  calls at scalar_impl.h:283-284 compile to 18 conditional branches, 9 taking
  both directions in emulation; at -O1/-Os there are 8 branches, two at line 66
  taking both directions. An observer of timing, instruction path or branch
  state learns borrow bits of the scalar. The scalar and carry are unchanged;
  kept low following merged compiler-branch findings FND-122570 and FND-315388.
claim: >-
  In rbitcoin-org/libsecp521r1 at PIN-EXT-ext-libsecp521r1 commit
  5576d1da62415864b2046e0e208ad63f89d95258 (constant_time_claim: true),
  p521_scalar_cadd_bit (p521/src/scalar_impl.h:269-286) starts at word
  w = bit >> 6 (line 271), forms addend = ((uint64_t)flag) << (bit & 63U) at
  line 277, adds it through p521_u64_addc in the loop at lines 278-281, then
  computes overflow = p521_sc_gte_n(r->d) at line 283 and reduces with
  p521_sc_csub_n(r->d, r->d, overflow) at line 284. The C source has a
  bit-dependent loop start (bit is the public argument) and arithmetic only.
  p521_sc_gte_n (lines 73-81) and p521_sc_csub_n (lines 90-102) call
  p521_u64_subb (lines 59-70), whose 32-bit fallback at lines 64-68 is selected
  on 32-bit PowerPC because the target has no native __int128. ctime_tests.c:105
  calls p521_scalar_cadd_bit(&r, 130, flag) with flag = (int)(buf[65] & 1) at
  line 101. Compiled with Ubuntu clang 18.1.3 (1ubuntu1),
  --target=powerpc-linux-gnu (default -target-cpu ppc, no isel), VERIFY off and
  EXHAUSTIVE_TEST_ORDER off at -O1, -O2, -O3 and -Os (compile-only -S), the
  w1838_cadd_bit wrapper has 8 branches at -O1 and -Os (the L278 and L279
  public-bit loop branches, two at line 66 from inlined p521_u64_subb, and the
  L76/L96 loop latches) and 18 at -O2 and -O3 (three at L278, three at line 0,
  eight at line 66, four at line 78). Emulating the compiled objects with
  unicorn 2.1.4 (PPC32, big-endian) on 2006 valid canonical inputs with
  bit=130, flag=1 returns r == (r_in + 2^130) mod n for every input; at -O2 9
  of 18 branches take both directions across inputs (for example 0x1e48 at line
  66 taken 1934 / not taken 72, 0x1f44 at line 78 taken 3 / not taken 2003),
  at -O3 9 vary, and at -O1/-Os the two line-66 branches take both directions
  (0xc50 taken 9644 / not taken 8410, 0xc64 taken 12045 / not taken 6009).
  With -mcpu=e500mc (isel) the wrapper has only the L278 public-bit loop
  branches (3 at -O2, 2 at -Os); clang-18 x86-64 likewise has only line-278/279
  branches and none at line 66/78.
targets:
  - "IMP-ext-libsecp521r1"
  - "COD-ext-libsecp521r1-scalar-group-ecmult"
assumptions:
  - "Target is a big-endian 32-bit PowerPC without isel compiled with clang 18.1.3 --target=powerpc-linux-gnu (default -target-cpu ppc) at -O1, -O2, -O3 or -Os, VERIFY off, EXHAUSTIVE_TEST_ORDER off; the 32-bit target selects SECP256K1_WIDEMUL_INT64 and the 21x25 field backend, and scalar_impl.h is shared with the 9x58 build."
  - "All source inspection is read-only at commit 5576d1da62415864b2046e0e208ad63f89d95258; the compiler was invoked compile-only (-S and -c) on unmodified headers with a declarative-only freestanding libc header shim. The compiled ppc32 objects were emulated instruction by instruction with unicorn 2.1.4 (no hardware, no network, no syscalls); no upstream test, script or binary was linked or executed."
  - "An observer able to measure timing, instruction count, branch predictor state or power during a p521_scalar_cadd_bit call learns borrow bits of the scalar; the result is unchanged."
evidence: >-
  Compile-only assembly audit of unmodified rbitcoin-org/libsecp521r1 at
  commit 5576d1da62415864b2046e0e208ad63f89d95258. git hash-object matched
  the pinned manifest: p521/src/scalar_impl.h
  8278df4baf268279963cdadd4825db7f699ccb2d, p521/src/ctime_tests.c
  ae2df246c225fc0d39776ca1858ed25c598b32b4, p521/README.md
  7a31248104e815790ffd60f8a6753c8530e94a42. The w1838_cadd_bit wrapper has 8
  branches at -O1/-Os (278x2, 279, 0, 66x2, 76, 96) and 18 at -O2/-O3 (278x3,
  0x3, 66x8, 78x4). Emulation with unicorn 2.1.4 on 2006 valid inputs returned
  r == (r_in+2^130) mod n on every input; at -O2 9 of 18 branches take both
  directions (0x1e48 T1934/NT72, 0x1f44 T3/NT2003), at -O3 9 vary, at -O1/-Os
  line-66 branches vary (0xc50 T9644/NT8410, 0xc64 T12045/NT6009). Controls:
  -mcpu=e500mc leaves only the L278 branches (3 at -O2, 2 at -Os); x86-64 has
  only line-278/279 branches. Evidence file
  findings/FND-356353/evidence/clang-18-ppc32-p521_scalar_cadd_bit.txt records
  commands, versions, branch tables, excerpts, emulation tallies and controls.
evidence_receipts:
  - claim: "p521_scalar_cadd_bit (scalar_impl.h:269-286) calls p521_sc_gte_n at L283 and p521_sc_csub_n at L284, both calling p521_u64_subb (L59-70); ctime_tests.c:105 calls it with flag from secret buf[65] at L101."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned headers at commit 5576d1da."
  - claim: "clang-18 18.1.3 --target=powerpc-linux-gnu w1838_cadd_bit: 8 branches at -O1/-Os (278x2,279,0,66x2,76,96), 18 at -O2/-O3 (278x3,0x3,66x8,78x4); -mcpu=e500mc leaves 3 at -O2 and 2 at -Os."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Compile-only assembly (-S) of unmodified headers through one wrapper probe."
    evidence_path: "findings/FND-356353/evidence/clang-18-ppc32-p521_scalar_cadd_bit.txt"
  - claim: "unicorn 2.1.4 PPC32 emulation on 2006 valid inputs per level: r == (r_in+2^130) mod n on all; at -O2 9 of 18 branches vary (0x1e48 T1934/NT72, 0x1f44 T3/NT2003), at -O1/-Os line-66 branches vary (0xc50 T9644/NT8410, 0xc64 T12045/NT6009)."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Software emulation of compiled ppc32 machine code, not execution on ppc32 hardware; branch tallies are for the sampled inputs (edge scalars plus random canonical scalars)."
    evidence_path: "findings/FND-356353/evidence/clang-18-ppc32-p521_scalar_cadd_bit.txt"
  - claim: "p521/README.md:65-71 lists constant-time scalar arithmetic among the constant-time secret paths; p521/src/ctime_tests.c:100-105 exercises cadd_bit under the secret-input test."
    pin_index: 4
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned lines."
finder_confidence: 0.93
prior_art: "Checked merged records on main (upstream/main 53ec285775) with MCP search on p521_scalar_cadd_bit PPC32, clang-18 18.1.3 cadd_bit, p521_u64_subb callers; gh pr list --state all for 'cadd_bit', 'powerpc', 'ppc32'; shared drafts and wNNN_progress notes; duplicate_check on the finding title and both follow-up titles (all duplicate: false). Prior compiler records: FND-122570 (clang 19.1.7 Thumb-1/PPC32 p521_u64_subb), FND-143612 (p521_sc_gte_n clang 32-bit, duplicate of FND-122570), FND-315388 (clang-18 AVR cadd_bit reduction, state duplicate), FND-355028 (clang-18 msp430 cadd_bit), FND-292801 (or1k 13.2.0 cadd_bit), FND-281693 (msp430 cadd_bit), FND-354321 (clang-18 ppc32 set_b66_wide, duplicate of FND-122570), FND-355575 (clang-18 s390x sc_gte_n), FND-355427 (clang-18 thumbv6m subb callers including cadd_bit) and FND-356486
  (clang-18 ppc32 p521_scalar_set_b66_seckey). None reports the clang-18 18.1.3 --target=powerpc-linux-gnu lowering of p521_scalar_cadd_bit; its line-66/78 branches were each seen in both directions on real inputs (e.g. 0x1e48 1934/72, 0x1f44 3/2003, 0xc50 9644/8410), not always taken."
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar_impl.h"
    blob: "8278df4baf268279963cdadd4825db7f699ccb2d"
    lines: "269-286"
    symbol: "p521_scalar_cadd_bit"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar_impl.h#L269-L286"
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
    path: "p521/src/ctime_tests.c"
    blob: "ae2df246c225fc0d39776ca1858ed25c598b32b4"
    lines: "100-105"
    symbol: "ctime_tests p521_scalar_cadd_bit call at L105"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/ctime_tests.c#L100-L105"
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
    target: "FND-122570"
    note: "Merged clang 19.1.7 p521_u64_subb finding on Thumb-1/Cortex-M0 and 32-bit PowerPC; different function and compiler version."
  - type: "cites"
    target: "FND-315388"
    note: "clang-18 18.1.3 AVR cadd_bit reduction finding (duplicate state); different target."
  - type: "cites"
    target: "FND-354321"
    note: "clang-18 18.1.3 powerpc-linux-gnu p521_scalar_set_b66_wide finding; different function on the same target/version."
  - type: "cites"
    target: "GRV-092108"
    note: "Prior merged record on p521_scalar_cadd_bit fixed 7-iteration loop at ctime_tests.c:105; this record reports the compiler branches on the 32-bit PowerPC lowering."
follow_ups:
  - title: "powerpc-linux-gnu-gcc 13.3.0 cadd_bit: how many branches in the subb reduction?"
    question: "Does GCC 13.3.0 for 32-bit PowerPC emit any secret-input branch when p521_scalar_cadd_bit reduces at lines 283-284?"
    why: "FND-315388 measures clang-18 on AVR and this record measures clang-18 on 32-bit PowerPC; no record gives the GCC 13.3.0 32-bit PowerPC lowering of p521_scalar_cadd_bit."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-scalar-group-ecmult"]
    severity_guess: low
  - title: "powerpc64 clang-18 18.1.3 cadd_bit: branch count in subb reduction?"
    question: "Does clang-18 18.1.3 for 64-bit PowerPC emit any secret-input branch when p521_scalar_cadd_bit reduces at lines 283-284?"
    why: "FND-139340 reports clang native-int128 addc/subb branching on s390x and powerpc64 and this record measures clang-18 32-bit PowerPC; no record measures the clang-18 18.1.3 powerpc64 lowering of p521_scalar_cadd_bit."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-scalar-group-ecmult"]
    severity_guess: low
---

# clang-18 18.1.3 --target=powerpc-linux-gnu lowers p521_scalar_cadd_bit to secret branches

## What the text says

p521_scalar_cadd_bit (p521/src/scalar_impl.h:269-286) adds flag << (bit & 63) at
word bit >> 6 through p521_u64_addc (lines 277-281), then computes overflow =
p521_sc_gte_n(r->d) at line 283 and reduces with p521_sc_csub_n at line 284.
p521_sc_gte_n (73-81) and p521_sc_csub_n (90-102) call p521_u64_subb (59-70),
whose 32-bit fallback at lines 64-68 is selected on 32-bit PowerPC. The constant
time test calls it with a bit from secret material at ctime_tests.c:105.

## The issue

Compiled with clang 18.1.3 --target=powerpc-linux-gnu (default -target-cpu ppc,
no isel), the wrapper has 8 branches at -O1/-Os (L278/L279 public-bit loops, two
at line 66, L76/L96 loop latches), 18 at -O2 and -O3 (L278 x3, line 0 x3, line
66 x8, line 78 x4). The line-66 branches follow cmplw on p521_u64_subb operands.

## Does it matter

Emulation on 2006 valid inputs returns the correct scalar every time; at -O2 9
of 18 branches take both directions and at -O1/-Os both line-66 branches do. An
observer learns borrow bits of the scalar; the result is unchanged.

## What would fix it

Mask the borrow/compare, use an isel-capable -mcpu, or document the limitation.

## Words I introduce

- 32-bit fallback: the #else branch of p521_u64_subb at scalar_impl.h lines 64-68,
  selected when the target has no native __int128.
- 21x25: the uint64 Mersenne field backend that 32-bit targets select by default.
- bc 12, BI: the PowerPC conditional branch form clang emits here (BO field 12,
  BI a CR bit), distinct from the beq/bne mnemonic forms.
- isel: the PowerPC integer select instruction; -target-cpu ppc (default) and
  -mcpu=601/603/750/7400 do not emit it, -mcpu=e500mc or power8 do.

## Prior art and differences

FND-122570 names the subb helper; FND-315388 is AVR cadd_bit and FND-355028 is
msp430 cadd_bit. This record measures the separate clang-18 18.1.3 32-bit
PowerPC cell for p521_scalar_cadd_bit with emulation tallies. GRV-092108 covers
the fixed loop at ctime_tests.c:105 and is not contradicted.

## Scope and method

Compile-only assembly audit of unmodified rbitcoin-org/libsecp521r1 at commit
5576d1da62415864b2046e0e208ad63f89d95258 with VERIFY off, -g, compile-only (-S),
and the same probe compiled to objects for unicorn 2.1.4 PPC32 emulation:

| clang-18 18.1.3 --target=powerpc-linux-gnu | -O1 | -O2 | -O3 | -Os |
| --- | --- | --- | --- | --- |
| p521_scalar_cadd_bit branches | 8 (278x2,279,0,66x2,76,96) | 18 (278x3,0x3,66x8,78x4) | 18 (same) | 8 (same as -O1) |

Emulation returned the correct scalar on every input: 2006 at each level; at
-O2 9 of 18 branches take both directions (0x1e48 T1934/NT72, 0x1f44 T3/NT2003),
at -O3 9 vary, at -O1/-Os line-66 branches vary (0xc50 T9644/NT8410, 0xc64
T12045/NT6009). Controls: -mcpu=e500mc leaves only L278 branches (3 at -O2, 2
at -Os); x86-64 clang-18 has only line-278/279 branches. The evidence file
findings/FND-356353/evidence/clang-18-ppc32-p521_scalar_cadd_bit.txt records
commands, versions, branch tables, excerpts, emulation tallies and controls.
