---
id: "FND-356486"
type: "finding"
title: "clang-18 18.1.3 --target=powerpc-linux-gnu set_b66_seckey reaches set_b66 line-218 branch"
summary: "In libsecp521r1 at 5576d1da, clang 18.1.3 --target=powerpc-linux-gnu (default ppc, no isel) has p521_scalar_set_b66_seckey (scalar_impl.h:226-233) call branchy p521_scalar_set_b66: its L218 hi branch at -O1/-Os and line-66 subb branches at -O2/-O3 (19 varying); isel removes them."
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
task: "TASK-110059"
lease: "LSE-407821"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: >-
  Fits the low row of policy/severity.yaml: a concrete constant-time deviation
  with no path to a wrong result. p521/README.md:65-71 lists constant-time
  scalar arithmetic among the constant-time secret paths and the pin carries
  constant_time_claim: true. p521_scalar_set_b66_seckey is the 66-byte secret
  key load: it calls p521_scalar_set_b66(r, bin, &overflow) at scalar_impl.h:229
  on the secret key bytes, then returns whether the key is in [1, n-1] and
  zeroes r otherwise. On 32-bit PowerPC without isel with clang 18.1.3 the
  lines 230-231 valid expression is branchless, but the L229 call reaches the
  line-218 (hi != 0) branch at -O1/-Os and line-66 p521_u64_subb branches at
  -O2/-O3 (19 branches varying in emulation). An observer of timing,
  instruction path or branch state learns the secret key's first byte or limb
  borrows. The validity bit and reduced scalar are unchanged; kept low
  following merged compiler-branch findings FND-122570 and FND-139327.
claim: >-
  In rbitcoin-org/libsecp521r1 at PIN-EXT-ext-libsecp521r1 commit
  5576d1da62415864b2046e0e208ad63f89d95258 (constant_time_claim: true),
  p521_scalar_set_b66_seckey (p521/src/scalar_impl.h:226-233) calls
  p521_scalar_set_b66(r, bin, &overflow) at line 229 on its 66-byte secret
  input, computes valid = (int)(!overflow) & (int)(!p521_scalar_is_zero(r)) at
  line 230, applies p521_scalar_cmov(r, &p521_scalar_zero, !valid) at line 231
  and returns valid. p521_scalar_set_b66 (lines 209-224) has the
  ov = (int)(hi != 0) | p521_sc_gte_n(w) test at line 218 with
  hi = w[8] >> 9 = bin[0] >> 1 (lines 216-217), and p521_sc_gte_n (73-81) and
  p521_sc_csub_n (90-102) call p521_u64_subb (59-70), whose 32-bit fallback at
  lines 64-68 is selected on 32-bit PowerPC because the target has no native
  __int128. Compiled with Ubuntu clang 18.1.3 (1ubuntu1),
  --target=powerpc-linux-gnu (default -target-cpu ppc, no isel), VERIFY off and
  EXHAUSTIVE_TEST_ORDER off at -O1, -O2, -O3 and -Os (compile-only -S), the
  seckey wrapper has 2 own branches at -O1 and -Os (the line-491 and line-563
  loop latches) and none at -O2/-O3; its line-230/231 expression is branchless
  at all four levels. The L229 call reaches p521_scalar_set_b66, which at -Os
  has 3 branches including the line-218 cmplwi/bin[0] followed by bc 12,1
  (taken iff hi != 0), at -O1 has 6 branches including a line-0 select after
  cmplwi 6,1 at line 218, and at -O2/-O3 has 15 branches (11 at line 66). The
  -Os path also runs p521_sc_gte_n (3 branches, two at line 66) and
  p521_sc_csub_n (1 loop). Emulating the compiled -Os object with unicorn 2.1.4
  (PPC32, big-endian) on 2011 inputs returns valid == (0 < bin < n) and
  r == bin mod n (or 0 on rejection) for every input; the line-218 branch 0xbc
  is taken 2 times and not taken 2009 times, and the line-66 branches 0xee4
  and 0xef8 take both directions (19314/16884 and 24165/12033). At -O1 the
  line-0 branch 0x138 after cmplwi 6,1 is taken 2 / not taken 2009 and the
  line-66 branches 0xf0/0x104 vary; at -O2/-O3 19 branches through the set_b66
  and set_b66_wide calls vary across inputs. With -mcpu=e500mc (isel) the
  seckey wrapper has only the 491/563 loop latches at -Os and 0 own branches at
  -O2, and the set_b66 callee has only the L219 pointer check at -O2 and
  L213/L219 at -Os.
targets:
  - "IMP-ext-libsecp521r1"
  - "COD-ext-libsecp521r1-scalar-group-ecmult"
assumptions:
  - "Target is a big-endian 32-bit PowerPC without isel compiled with clang 18.1.3 --target=powerpc-linux-gnu (default -target-cpu ppc) at -O1, -O2, -O3 or -Os, VERIFY off, EXHAUSTIVE_TEST_ORDER off; the 32-bit target selects SECP256K1_WIDEMUL_INT64 and the 21x25 field backend, and scalar_impl.h is shared with the 9x58 build."
  - "All source inspection is read-only at commit 5576d1da62415864b2046e0e208ad63f89d95258; the compiler was invoked compile-only (-S and -c) on unmodified headers with a declarative-only freestanding libc header shim. The compiled ppc32 objects were emulated instruction by instruction with unicorn 2.1.4 (no hardware, no network, no syscalls); no upstream test, script or binary was linked or executed."
  - "An observer able to measure timing, instruction count, branch predictor state or power during a p521_scalar_set_b66_seckey call learns comparisons on the secret key bytes; the validity bit and scalar are unchanged."
evidence: >-
  Compile-only assembly audit of unmodified rbitcoin-org/libsecp521r1 at
  commit 5576d1da62415864b2046e0e208ad63f89d95258. git hash-object matched
  the pinned manifest: p521/src/scalar_impl.h
  8278df4baf268279963cdadd4825db7f699ccb2d, p521/README.md
  7a31248104e815790ffd60f8a6753c8530e94a42. The seckey wrapper has 2 own
  branches at -O1/-Os (491, 563 loop latches) and none at -O2/-O3; the L229
  call reaches p521_scalar_set_b66 (6/15/15/3 branches at -O1..-Os, including
  the line-218 branch at -O1/-Os and line-66 subb branches at -O2/-O3).
  Emulation with unicorn 2.1.4 on 2011 inputs per level returned the expected
  valid bit and scalar on every input; at -Os the line-218 branch 0xbc is taken
  2 / not taken 2009, line-66 branches 0xee4/0xef8 vary (19314/16884,
  24165/12033); at -O1 line-0 branch 0x138 is taken 2 / not taken 2009; at
  -O2/-O3 19 branches vary. Controls: -mcpu=e500mc leaves only loop latches at
  -Os and the L219 pointer branch at -O2 in the callee (no L218 branch).
  Evidence file
  findings/FND-356486/evidence/clang-18-ppc32-p521_scalar_set_b66_seckey.txt
  records commands, versions, branch tables, excerpts, emulation tallies and
  controls.
evidence_receipts:
  - claim: "p521_scalar_set_b66_seckey (scalar_impl.h:226-233) calls p521_scalar_set_b66 at L229 on the secret key input; p521_scalar_set_b66 computes ov = (int)(hi != 0) | p521_sc_gte_n(w) at L218 with hi = bin[0] >> 1; p521_sc_gte_n and p521_sc_csub_n call p521_u64_subb (L59-70)."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned header at commit 5576d1da."
  - claim: "clang-18 18.1.3 --target=powerpc-linux-gnu seckey wrapper: 2 own branches at -O1/-Os (491,563 loops), 0 at -O2/-O3; called set_b66 has 6/15/15/3 branches with line-218 at -O1/-Os and line-66 at -O2/-O3."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Compile-only assembly (-S) of unmodified headers through one wrapper probe."
    evidence_path: "findings/FND-356486/evidence/clang-18-ppc32-p521_scalar_set_b66_seckey.txt"
  - claim: "unicorn 2.1.4 PPC32 emulation on 2011 inputs per level: valid bit and scalar expected on all; -Os line-218 branch 0xbc taken 2 / not taken 2009, line-66 branches vary; -O2/-O3 19 branches vary."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Software emulation of compiled ppc32 machine code, not execution on ppc32 hardware; branch tallies are for the sampled inputs (edge vectors plus 2000 canonical random keys)."
    evidence_path: "findings/FND-356486/evidence/clang-18-ppc32-p521_scalar_set_b66_seckey.txt"
  - claim: "p521/README.md:65-71 lists constant-time scalar arithmetic among the constant-time secret paths."
    pin_index: 4
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned README lines."
finder_confidence: 0.92
prior_art: "Checked merged records on main (upstream/main 53ec285775) with MCP search on p521_scalar_set_b66_seckey PPC32, clang-18 18.1.3 set_b66_seckey, set_b66 line-218; gh pr list --state all for 'set_b66_seckey', 'powerpc', 'ppc32'; shared drafts and wNNN_progress notes; duplicate_check on the finding title and both follow-up titles (all duplicate: false). Prior compiler records: FND-139327 (accepted low; clang 19/20/21 branches at scalar_impl.h:218 and 230-231 on Cortex-M0/PPC32/PPC64), FND-143624 (duplicate of FND-139327), FND-155985 (accepted low; clang SPARC V8 set_b66_seckey), FND-122570 (clang 19.1.7 PPC32/Thumb-1 p521_u64_subb), FND-143612 (sc_gte_n clang 32-bit, duplicate of FND-122570), FND-354321 (clang-18 ppc32 set_b66_wide, duplicate of FND-122570), and this worker's FND-356074 (clang-18 ppc32 p521_scalar_set_b66 line-218 branch). C-level records: GRV-075553 etc. This record is the clang-18 18.1.3 --target=powerpc-linux-gnu lowering of the p521_scalar_set_b66_seckey entry: its own L230-231 expression is branchless at clang-18, and the finding is that the L229 call into p521_scalar_set_b66 executes the line-218/line-66 branches on the secret key bytes. The line-218 branch was seen in both directions (2/2009) rather than always taken."
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar_impl.h"
    blob: "8278df4baf268279963cdadd4825db7f699ccb2d"
    lines: "226-233"
    symbol: "p521_scalar_set_b66_seckey"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar_impl.h#L226-L233"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar_impl.h"
    blob: "8278df4baf268279963cdadd4825db7f699ccb2d"
    lines: "209-224"
    symbol: "p521_scalar_set_b66"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar_impl.h#L209-L224"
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
    target: "FND-139327"
    note: "Accepted low finding for clang 19/20/21 lowering scalar_impl.h:218 and 230-231 on Cortex-M0/PPC32/PPC64; this record is the clang-18 18.1.3 32-bit PowerPC cell for the seckey entry and notes its own L230-231 is branchless while its L229 call reaches the L218 branch."
  - type: "cites"
    target: "FND-122570"
    note: "Merged clang 19.1.7 p521_u64_subb finding on Thumb-1/Cortex-M0 and 32-bit PowerPC; different compiler version."
  - type: "cites"
    target: "FND-354321"
    note: "clang-18 18.1.3 powerpc-linux-gnu p521_scalar_set_b66_wide finding (duplicate of FND-122570); different function."
follow_ups:
  - title: "Does powerpc-linux-gnu-gcc 13.3.0 execute secret branches through p521_scalar_set_b66_seckey?"
    question: "With powerpc-linux-gnu-gcc 13.3.0 (32-bit PowerPC, default -mcpu, no isel) at -O1, -O2, -O3 and -Os (VERIFY off), does p521_scalar_set_b66_seckey (p521/src/scalar_impl.h:226-233) compile its L230 valid test or the L229 p521_scalar_set_b66 call to conditional branches on the secret 66-byte key, and how many per level?"
    why: "FND-139327 and this record measure clang on 32-bit PowerPC; no record gives the GCC 13.3.0 32-bit PowerPC lowering of p521_scalar_set_b66_seckey or its callee on the secret key path."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-scalar-group-ecmult"]
    severity_guess: low
  - title: "Does clang-18 18.1.3 --target=powerpc64 execute secret branches through p521_scalar_set_b66_seckey?"
    question: "With clang-18 18.1.3 --target=powerpc64 (64-bit PowerPC, native __int128 path of p521_u64_subb at lines 61-63) at -O1, -O2, -O3 and -Os (VERIFY off), does p521_scalar_set_b66_seckey (p521/src/scalar_impl.h:226-233) branch on the secret 66-byte key, and how many branches per level?"
    why: "FND-139327 reports clang 21.1.8 PowerPC64 -O2 branching at scalar_impl.h:230 and this record measures clang-18 32-bit PowerPC; no record measures the clang-18 18.1.3 powerpc64 lowering of p521_scalar_set_b66_seckey."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-scalar-group-ecmult"]
    severity_guess: low
---

# clang-18 18.1.3 --target=powerpc-linux-gnu executes set_b66 line-218 secret branch through p521_scalar_set_b66_seckey

## What the text says

p521_scalar_set_b66_seckey (p521/src/scalar_impl.h:226-233) calls
p521_scalar_set_b66(r, bin, &overflow) at line 229 on the secret 66-byte key,
computes valid from !overflow and !is_zero(r) at line 230, conditionally zeroes
r at line 231 and returns valid. p521_scalar_set_b66 computes
ov = (int)(hi != 0) | p521_sc_gte_n(w) at line 218 with hi = bin[0] >> 1, and
p521_sc_gte_n calls p521_u64_subb (59-70).

## The issue

Compiled with clang 18.1.3 --target=powerpc-linux-gnu (default -target-cpu ppc,
no isel), the seckey wrapper has two own branches at -O1/-Os (line 491/563 loop
latches) and none at -O2/-O3; the line-230/231 expression is branchless. Its
L229 call reaches p521_scalar_set_b66, which branches at line 218 on hi at
-O1/-Os and on the line-66 subb operands at -O2/-O3.

## Does it matter

Emulation on 2011 inputs returns the expected valid bit and scalar every time;
at -Os the line-218 branch 0xbc is taken 2 / not taken 2009 and the line-66
branches vary; at -O2/-O3 19 branches vary. An observer learns comparisons on
the secret key bytes; the result is unchanged.

## What would fix it

Mask the borrow/compare in the callee, use an isel-capable -mcpu, or document
the limitation.

## Words I introduce

- 32-bit fallback: the #else branch of p521_u64_subb at scalar_impl.h lines 64-68,
  selected when the target has no native __int128.
- 21x25: the uint64 Mersenne field backend that 32-bit targets select by default.
- bc 12, BI: the PowerPC conditional branch form clang emits here (BO field 12,
  BI a CR bit), distinct from the beq/bne mnemonic forms.
- isel: the PowerPC integer select instruction; -target-cpu ppc (default) and
  -mcpu=601/603/750/7400 do not emit it, -mcpu=e500mc or power8 do.

## Prior art and differences

FND-139327 (accepted low) covers the flag expressions at lines 218 and 230-231
for clang 19/20/21; this record measures clang-18 18.1.3 on 32-bit PowerPC and
records that the seckey lines 230-231 are themselves branchless while the L229
call reaches the line-218/line-66 branches. FND-122570 and FND-143612 cover the
subb helper; FND-356074 is the set_b66 function on the same target/version.

## Scope and method

Compile-only assembly audit of unmodified rbitcoin-org/libsecp521r1 at commit
5576d1da62415864b2046e0e208ad63f89d95258 with VERIFY off, -g, compile-only (-S),
and the same probe compiled to objects for unicorn 2.1.4 PPC32 emulation:

| clang-18 18.1.3 --target=powerpc-linux-gnu | -O1 | -O2 | -O3 | -Os |
| --- | --- | --- | --- | --- |
| own branches | 2 (491,563) | 0 | 0 | 2 (491,563) |
| branches through set_b66 | 6 | 15 | 15 | 3 plus callees |

Emulation returned the expected valid bit and scalar on every input: 2011 at
each level; at -Os line-218 branch 0xbc taken 2 / not taken 2009 and line-66
branches vary (0xee4 19314/16884, 0xef8 24165/12033); at -O1 line-0 branch
0x138 taken 2 / not taken 2009; at -O2/-O3 19 branches vary. Controls:
-mcpu=e500mc leaves only the 491/563 loop latches at -Os and the callee's L219
pointer check at -O2, with no L218 branch. The evidence file
findings/FND-356486/evidence/clang-18-ppc32-p521_scalar_set_b66_seckey.txt
records commands, versions, branch tables, excerpts, emulation tallies and
controls.
