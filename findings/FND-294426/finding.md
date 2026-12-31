---
id: "FND-294426"
type: "finding"
title: "or1k-elf-gcc 13.2.0 lowers the p521_scalar_set_b66_seckey validity test to a secret l.bf branch"
summary: "In libsecp521r1 at 5576d1da, or1k-elf-gcc 13.2.0 default lowers the line 230 validity test of p521_scalar_set_b66_seckey to l.sfeq/l.bf branches on the secret overflow and inlined is_zero results at -O1..-Os (7/6/3/7 body branches); -mcmov gives l.cmov; gcc-13/clang-18/sh-elf branchless."
authors: [6951694]
agent:
  tool: "hermes-agent"
  model: "deepseek-v4-1-flash-1214-unrestricted"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.11"
  guardrail_encountered: false
  subagents: []
created: "2026-12-27"
updated: "2026-12-27"
license: "MIT"
baseline: "R4"
task: "TASK-104496"
lease: "LSE-338290"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: >-
  Fits the low row of policy/severity.yaml: a concrete constant-time deviation
  with no path to a wrong result. p521/README.md:65-71 lists constant-time
  scalar arithmetic among the protected paths and the pin carries
  constant_time_claim: true. p521_scalar_set_b66_seckey is called on the
  secret key and nonce at p521_impl.h:538 and :546 inside the signing path
  before declassification at :547. On 32-bit OpenRISC with or1k-elf-gcc 13.2.0
  default flags the line 230 validity expression lowers to l.sfeq/l.bf
  branches on the secret overflow flag and the inlined is_zero result at -O1,
  -O2, -O3 and -Os, and -mcmov turns them into l.cmov. Return values and the
  cmov result are unchanged, so the impact is a reduced security margin; kept
  low following the merged clang finding FND-139327 and the open or1k 13.2.0
  set_b66 finding FND-294350.
claim: >-
  In rbitcoin-org/libsecp521r1 at PIN-EXT-ext-libsecp521r1 commit
  5576d1da62415864b2046e0e208ad63f89d95258 (constant_time_claim: true),
  p521_scalar_set_b66_seckey (p521/src/scalar_impl.h:226-233) calls
  p521_scalar_set_b66(r, bin, &overflow) at line 229, computes valid =
  (int)(!overflow) & (int)(!p521_scalar_is_zero(r)) at line 230, calls
  p521_scalar_cmov(r, &p521_scalar_zero, !valid) at line 231 and returns valid
  at line 232; the & is bitwise with no &&, || or branch in the C source. The
  task-cited line 262 lies in p521_scalar_add (overflow = p521_sc_gte_n(t)) and
  carries no &; the seckey & is line 230. Compiled with or1k-elf-gcc (GCC)
  13.2.0, default flags, at -O1, -O2, -O3 and -Os (compile-only -S, VERIFY off),
  a wrapper on p521_scalar_set_b66_seckey in a translation unit that also wraps
  p521_scalar_set_b66 (so p521_scalar_set_b66_wide is not inlined) has 7, 6, 3
  and 7 conditional branches in its body; 3, 2, 2 and 3 of them are on the line
  230 values: at -O2 l.sfeq r17, r19; l.bf .L53 tests *overflow and l.sfne r19,
  r21; l.bf .L49 tests the inlined is_zero accumulator; at -O3 l.sfne r17, r19;
  l.bf .L168 (is_zero) and l.sfeq r17, r19; l.bf .L169 (overflow); at -O1 and
  -Os the is_zero result, the OR with overflow and the valid flag each branch.
  The remaining branches are p521_scalar_cmov's volatile vflag sites (2, 2, 1
  and 2) and public loop latches (2, 2, 0 and 2). With -mcmov the body has 2,
  2, 0 and 2 branches, all loop latches, and 5, 4, 3 and 5 l.cmov;
  -mhard-mul -O2 keeps 6 branches. A minimal probe of the line 230 expression
  (int)(!overflow) & (int)(!isz) alone compiles to l.or r3, r3, r4; l.sfeq r3,
  r17; l.bf .L2 at every level and to l.cmov with -mcmov. Controls with the same
  minimal probe: gcc-13 13.3.0 and clang-18 18.1.3 x86-64 use orl plus sete
  with 0 branches; sh-elf-gcc 13.2.0 -m2a/-m4 uses or plus tst/movt with 0
  branches; msp430-elf-gcc 9.3.1.11 uses BIS/BIC/RRUX with 0 branches; avr-gcc
  7.3.0 atmega328p emits breq. This differs from the source-level nulls
  GRV-103027, GRV-072008 and GRV-081154, which leave compiler lowering to the
  merged clang findings FND-139327 and FND-143624.
targets:
  - "IMP-ext-libsecp521r1"
  - "COD-ext-libsecp521r1-schnorr-nonces-protections"
assumptions:
  - "Target is a 32-bit OpenRISC 1000 processor compiled with or1k-elf-gcc 13.2.0 default flags (no -mcmov) at -O1, -O2, -O3 or -Os, VERIFY off."
  - "All source inspection is read-only at commit 5576d1da62415864b2046e0e208ad63f89d95258; the compiler was invoked compile-only (-S) on unmodified headers with a declarative-only freestanding libc header shim and the or1k stdint shim, and no upstream test, script or binary was linked or executed."
  - "An observer able to measure timing, instruction count, branch predictor state or power during a call of p521_scalar_set_b66_seckey learns which of the secret overflow, is_zero and valid comparisons branch; returned values and the cmov result are unchanged."
evidence: >-
  Compile-only assembly audit of unmodified rbitcoin-org/libsecp521r1 at
  commit 5576d1da62415864b2046e0e208ad63f89d95258. git blob hashes matched the
  pinned manifest: p521/src/scalar_impl.h
  8278df4baf268279963cdadd4825db7f699ccb2d, p521/src/scalar.h
  164c97e260fc3186ec65b413963686a74d06971b, p521/src/p521_impl.h
  96863a2cd061c76388cd4fe181b1edc6cbefa648, p521/README.md
  7a31248104e815790ffd60f8a6753c8530e94a42. The wrapper probe includes
  unmodified field.h, field_impl.h, scalar.h, scalar_impl.h, group.h and
  group_impl.h with VERIFY off and wraps p521_scalar_set_b66_seckey and
  p521_scalar_set_b66. or1k-elf-gcc 13.2.0 -S: the seckey wrapper has 7/6/3/7
  branches at -O1/-O2/-O3/-Os with 3/2/2/3 on the line 230 operands; -mcmov
  gives 2/2/0/2 loop branches and 5/4/3/5 l.cmov; -mhard-mul -O2 keeps 6. The
  minimal line 230 probe has 1 branch at every level and 0 with -mcmov.
  Evidence file findings/FND-294426/evidence/or1k-13.2.0-scalar_set_b66_seckey.txt
  records commands, versions, the count table, verbatim -O2 and minimal-probe
  excerpts and the gcc-13, clang-18, sh-elf, avr and msp430 control excerpts.
evidence_receipts:
  - claim: "p521_scalar_set_b66_seckey (scalar_impl.h:226-233) writes valid = (int)(!overflow) & (int)(!p521_scalar_is_zero(r)) at line 230 and cmovs zero on !valid at line 231; the & is bitwise and the C source has no branch."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned header at commit 5576d1da."
  - claim: "or1k-elf-gcc 13.2.0 emits 7/6/3/7 branches in the seckey wrapper at -O1..-Os with 3/2/2/3 on the line 230 operands; -mcmov emits 2/2/0/2 loop branches and l.cmov; the minimal line 230 probe has 1 branch at each level; gcc-13/clang-18/sh-elf/msp430 are branchless there, avr-gcc 7.3.0 branches."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Compile-only assembly (-S) of unmodified headers through one wrapper probe and one minimal probe; no execution, simulation or dynamic branch count; libc memcpy/memset helpers were not counted."
    evidence_path: "findings/FND-294426/evidence/or1k-13.2.0-scalar_set_b66_seckey.txt"
  - claim: "p521_scalar_set_b66_seckey parses the secret key and nonce at p521_impl.h:538 and :546 before declassification of is_nonce_valid at :547."
    pin_index: 3
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned call sites."
  - claim: "The task-cited line 262 is overflow = p521_sc_gte_n(t) inside p521_scalar_add (scalar_impl.h:252-267) and carries no bitwise &; the seckey & is at line 230."
    pin_index: 2
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned header lines."
  - claim: "p521/README.md:65-71 lists constant-time scalar arithmetic among the constant-time secret paths, and p521_scalar_set_b66_seckey is declared at scalar.h:32."
    pin_index: 5
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned README and scalar.h lines."
finder_confidence: 0.92
prior_art: "Checked merged records on main (refs/remotes/upstream/main 78125658ef) with MCP search on p521_scalar_set_b66_seckey or1k-elf-gcc 13.2.0 branch valid overflow, p521_scalar_set_b66_seckey constant time and p521_scalar_set_b66_seckey branches; gh pr list --state all for 'set_b66_seckey', 'FND-139327 OR FND-143624' and 'set_b66 overflow'; the lane drafts and w16xx_progress notes; and duplicate_check on the finding title and both follow-up titles (all duplicate: false; nearest LEAD-auto-FND-173549-1 0.45, FND-139327 0.389, LEAD-auto-FND-174320-2 0.368, FND-143624 0.353). FND-139327 (merged) reports clang 21.1.8 Cortex-M0, PowerPC32 and PowerPC64 branches in p521_scalar_set_b66 L218 and p521_scalar_set_b66_seckey L230-231; different compiler and targets. FND-143624 (merged) is the clang duplicate-of FND-139327 record. GRV-103027 (merged) answers the source-level question and names FND-122570/FND-139327 as the compiler-lowering records, both clang. GRV-072008 and GRV-081154 (merged, source-level) record that the & is bitwise at source and do not inspect codegen. The open follow-up LEAD-auto-FND-173549-1 asks for the or1k set_b66_seckey validity audit without -mcmov; this record answers it for or1k-elf-gcc 13.2.0. FND-294350 (open PR 218529, same wave) is or1k-elf-gcc 13.2.0 p521_scalar_set_b66 line 218 hi != 0; different function and line. FND-293825 (open PR 218186) is or1k-elf-gcc 13.2.0 p521_scalar_is_zero; this record is the seckey validity test at line 230. The merged null GRV-186895 (PR 218512) states set_b66_seckey flag is bitwise at source and leaves codegen uninspected. No record I found reports or1k-elf-gcc 13.2.0 default p521_scalar_set_b66_seckey as its finding."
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
    symbol: "p521_scalar_set_b66 called at L229"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar_impl.h#L209-L224"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar_impl.h"
    blob: "8278df4baf268279963cdadd4825db7f699ccb2d"
    lines: "252-267"
    symbol: "p521_scalar_add with task-cited L262"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar_impl.h#L252-L267"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/p521_impl.h"
    blob: "96863a2cd061c76388cd4fe181b1edc6cbefa648"
    lines: "537-547"
    symbol: "seckey and nonce parse at L538 and L546"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/p521_impl.h#L537-L547"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar.h"
    blob: "164c97e260fc3186ec65b413963686a74d06971b"
    lines: "30-34"
    symbol: "p521_scalar_set_b66_seckey declaration at L32"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar.h#L30-L34"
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
    target: "COD-ext-libsecp521r1-schnorr-nonces-protections"
  - type: "cites"
    target: "FND-139327"
    note: "Merged clang 21.1.8 finding on the same lines for Cortex-M0, PowerPC32 and PowerPC64; different compiler and targets."
  - type: "cites"
    target: "GRV-103027"
    note: "Merged source-level answer that leaves compiler lowering to the clang findings; this record reports the or1k-elf-gcc 13.2.0 lowering."
  - type: "cites"
    target: "GRV-072008"
    note: "Merged source-level answer that the validity expression is bitwise at source; codegen is not inspected there."
follow_ups:
  - title: "Does msp430-elf-gcc 9.3.1.11 lower p521_scalar_set_b66_seckey to secret CMP.W branches?"
    question: "With msp430-elf-gcc 9.3.1.11 -mmcu=msp430f5529 and -mmcu=msp430g2553 at -O1, -O2, -O3 and -Os (VERIFY off), does p521_scalar_set_b66_seckey (p521/src/scalar_impl.h:226-233) lower the line 230 valid = (!overflow) & (!is_zero(r)) test and the line 231 cmov flag to CMP.W/JNE conditional branches, and how many static branches remain in the wrapper body?"
    why: "Merged FND-275973 reports msp430 and avr branches for p521_scalar_set_b66, and LEAD-auto-FND-174320-2 asks the avr-gcc 14 seckey variant only; no record reports the seckey wrapper lines 230-231 for the installed msp430-elf-gcc 9.3.1.11."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-schnorr-nonces-protections"]
    severity_guess: low
  - title: "Does clang-18 --target=avr lower p521_scalar_set_b66_seckey valid test to a branch?"
    question: "With clang-18 18.1.3 --target=avr -mmcu=atmega2560 at -O1, -O2, -O3 and -Os (VERIFY off), does p521_scalar_set_b66_seckey (p521/src/scalar_impl.h:226-233) lower the line 230 bitwise validity expression and the line 231 cmov flag to a libgcc compare plus a secret conditional branch, or to branchless mask code?"
    why: "Merged FND-139327 reports clang 21.1.8 Cortex-M0, PowerPC32 and PowerPC64 branches for this helper; the installed clang-18 AVR backend is a different target and version and no record reports its lowering of these lines."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-schnorr-nonces-protections"]
    severity_guess: low
---

# or1k-elf-gcc 13.2.0 lowers the p521_scalar_set_b66_seckey validity test to a secret l.bf branch

## What the text says

p521_scalar_set_b66_seckey (p521/src/scalar_impl.h lines 226-233) calls p521_scalar_set_b66 into a local overflow, computes valid = (int)(!overflow) & (int)(!p521_scalar_is_zero(r)) at line 230, moves zero into r on !valid at line 231 and returns valid. The bitwise & is written so both flags are evaluated; the C source has no &&, || or branch. The task-cited line 262 is in p521_scalar_add and holds no &; the seckey & is line 230.

## The issue

or1k-elf-gcc 13.2.0 default flags lower the line 230 test to branches on the secret operands at -O1..-Os. The wrapper body has 7, 6, 3 and 7 conditional branches: 3, 2, 2 and 3 are on the line 230 values (is_zero result, overflow flag, valid), the rest p521_scalar_cmov's volatile vflag sites and public loop latches. At -O2 the overflow flag branches (l.sfeq r17, r19; l.bf .L53) and the inlined is_zero accumulator branches (l.sfne r19, r21; l.bf .L49). The expression alone gives l.sfeq r3, r17; l.bf .L2 at every level. With -mcmov it becomes l.cmov; gcc-13 and clang-18 x86-64, sh-elf -m2a/-m4 and msp430-elf-gcc 9.3.1.11 are branchless, avr-gcc 7.3.0 branches.

## Does it matter

It parses the secret key and nonce at p521_impl.h lines 538 and 546 before declassification at line 547. An observer learns whether the secret key or nonce is zero or out of range from the branch sequence; returned values and the cmov result are unchanged. Kept low for that reason.

## What would fix it

Build with -mcmov, or compute valid with a branchless mask test.

## Words I introduce

- l.sfeq / l.sfne: OpenRISC compare-and-set-flag instructions; l.bf / l.bnf branch on the flag they leave.
- -mcmov: or1k-elf-gcc option enabling conditional-move lowering; the compares then feed l.cmov instead of a branch.
- volatile vflag site: the branch p521_scalar_cmov's volatile flag local lowers to on this compiler (FND-287885 class), separate from the line 230 validity test.

## Prior art and differences

FND-139327 (merged) reports clang 21.1.8 lowering the same scalar_impl.h lines for Cortex-M0, PowerPC32 and PowerPC64; different compiler and targets. FND-143624 (merged) is its clang duplicate record. GRV-103027, GRV-072008 and GRV-081154 (merged) answer the source-level bitwise question and leave compiler lowering to the clang findings. The open follow-up LEAD-auto-FND-173549-1 asks for the or1k set_b66_seckey validity audit without -mcmov; this record answers it for or1k-elf-gcc 13.2.0. FND-294350 (open PR 218529) is or1k-elf-gcc 13.2.0 p521_scalar_set_b66 line 218 hi != 0; different function and line. FND-293825 (open PR 218186) is or1k-elf-gcc 13.2.0 p521_scalar_is_zero; this record is the seckey validity test at line 230. The merged null GRV-186895 (PR 218512) states the seckey flag is bitwise at source and leaves codegen uninspected.

## Scope and method

Compile-only assembly audit of unmodified rbitcoin-org/libsecp521r1 at commit 5576d1da62415864b2046e0e208ad63f89d95258; nothing was linked or executed. The evidence file findings/FND-294426/evidence/or1k-13.2.0-scalar_set_b66_seckey.txt records commands, compiler versions, the per-level branch count table, verbatim -O2 and minimal-probe excerpts and the control excerpts. The task-cited pin is the whole-repository PIN-EXT-ext-libsecp521r1; the function is p521/src/scalar_impl.h:226-233 at that commit.
