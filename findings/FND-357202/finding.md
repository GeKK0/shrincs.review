---
id: "FND-357202"
type: "finding"
title: "clang-18 18.1.3 msp430 p521_scalar_add: addc/subb carry branches on secret limbs"
summary: "At 5576d1da, clang-18 18.1.3 --target=msp430 lowers p521_scalar_add's inlined p521_u64_addc/subb (scalar_impl.h:37-38,65-66) to 18/42/90/18 branches at -O1/-O2/-O3/-Os; MSP430 emulation shows lines 37/38/65/66 taking both directions at all four levels."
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
task: "TASK-109590"
lease: "LSE-408642"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: >-
  Fits the low row of policy/severity.yaml: a concrete constant-time deviation
  with no path to a wrong result. p521/README.md:65-71 lists constant-time
  scalar arithmetic among the constant-time secret paths and the pin carries
  constant_time_claim: true. p521_scalar_add (p521/src/scalar_impl.h:252-267) is
  called on secret scalars: the nonce addition s = s + k at
  p521/src/modules/schnorrsig/main_impl.h:67 and the child tweak at
  p521/src/modules/hd/main_impl.h:184. On 16-bit MSP430 with clang 18.1.3 at
  -O1, -O2, -O3 and -Os the inlined p521_u64_addc fallback (lines 36-41) and
  p521_u64_subb fallback (lines 64-68) lower to conditional jeq/jne branches
  on secret limbs and carries; MSP430 simulator tracing on eight inputs shows
  branches at lines 37, 38, 65 and 66 taking both directions at every level.
  An observer of timing, instruction path or branch state learns the secret
  limb carry/borrow pattern. The computed scalar is unchanged; kept low
  following merged clang msp430 scalar-helper findings FND-170289 (Clang
  19.1.7), FND-355028 (p521_scalar_cadd_bit, clang-18) and FND-352923
  (p521_scalar_cond_negate, clang-18).
claim: >-
  In rbitcoin-org/libsecp521r1 at PIN-EXT-ext-libsecp521r1 commit
  5576d1da62415864b2046e0e208ad63f89d95258 (constant_time_claim: true),
  p521_scalar_add (p521/src/scalar_impl.h:252-267) adds a->d[i] and b->d[i] in
  the loop at line 258 through p521_u64_addc (lines 28-42), then calls
  p521_sc_gte_n (73-81) and p521_sc_csub_n (90-101), which call p521_u64_subb
  (59-70). On 16-bit MSP430 the 32-bit fallback at lines 36-41 and 64-68 is
  selected because the target has no native __int128. Compiled with Ubuntu
  clang 18.1.3 (1ubuntu1), --target=msp430, VERIFY off and
  EXHAUSTIVE_TEST_ORDER off at -O1, -O2, -O3 and -Os (compile-only -S), a
  dedicated TU with the wrapper int w_add(p521_scalar *r, const p521_scalar
  *a, const p521_scalar *b) { return p521_scalar_add(r, a, b); } has 18, 42, 90
  and 18 conditional branches at -O1, -O2, -O3 and -Os (identical in the forced
  9x58 field build), with secret-source sites at scalar_impl.h line 37 cols
  39/61, line 38 cols 29/41, line 65 col 61 and line 66 cols 29/41/47. The
  compiled ELFs were run in the GNU MSP430 simulator msp430-elf-run on eight
  deterministic inputs (zero, 2^521-1, 1 and five LCG-generated 521-bit values)
  with a RAM marker before each call; branches inside the w_add PC range were
  tallied per input and mapped to source lines. At -O1 13 of 18 reached
  conditional branches take both directions, at -O2 23 of 42, at -O3 40 of 90
  and at -Os 13 of 18, including the addc sites at lines 37-38 and the subb
  sites at lines 65-66 at every level, beside the public loop latches at lines
  258, 76 and 96. Controls with the same probe on x86-64: clang-18 has 3/0/0/3
  and gcc-13 13.3.0 has 3/3/0/3 conditional jumps at -O1/-O2/-O3/-Os, all at
  those public loop latches.
targets:
  - "IMP-ext-libsecp521r1"
  - "COD-ext-libsecp521r1-scalar-group-ecmult"
assumptions:
  - "Target is 16-bit MSP430 compiled with clang 18.1.3 --target=msp430 at -O1, -O2, -O3 or -Os, VERIFY off, EXHAUSTIVE_TEST_ORDER off; the scalar code is the same in the default 21x25 and forced 9x58 field builds (verified: identical w_add branch counts)."
  - "All source inspection is read-only at commit 5576d1da62415864b2046e0e208ad63f89d95258; the compiler was invoked compile-only (-S and -c) on unmodified headers with a declarative-only freestanding libc header shim. The compiled msp430 ELF was emulated instruction by instruction with msp430-elf-run (9.3.1.11), no hardware, no network, no syscalls; no upstream test, script or binary was linked or executed."
  - "An observer able to measure timing, instruction count, branch predictor state or power during a p521_scalar_add call learns the secret limb carry and borrow comparisons; the returned scalar and overflow bit are unchanged."
  - "The task record for TASK-109590 cites p521_scalar_add lines 60-62 for a variable-time modulo-division question; the production function at the pin is p521/src/scalar_impl.h lines 252-267 (the cited lines 60-62 are the p521_u64_subb fallback), which is what this record audits."
evidence: >-
  Compile-only assembly audit of unmodified rbitcoin-org/libsecp521r1 at commit
  5576d1da62415864b2046e0e208ad63f89d95258. git hash-object matched the pinned
  manifest: p521/src/scalar_impl.h 8278df4baf268279963cdadd4825db7f699ccb2d,
  p521/src/scalar.h 164c97e260fc3186ec65b413963686a74d06971b and p521/README.md
  7a31248104e815790ffd60f8a6753c8530e94a42. The dedicated-TU wrapper over the
  unmodified scalar_impl.h has 18, 42, 90 and 18 conditional branches at -O1,
  -O2, -O3 and -Os (4/4/4/4 at the addc sites lines 37-38 and 10/35/56/10 at the
  subb sites lines 65-66). Emulation of the -O1..-Os ELFs with msp430-elf-run on
  eight inputs (marker-segmented branch trace) shows, respectively, 13/23/40/13
  reached conditional branch instructions taking both directions, with varying
  secret sites at scalar_impl.h line 37, line 38, line 65 and line 66.
  Evidence file findings/FND-357202/evidence/clang-18-msp430-p521_scalar_add.txt
  records commands, compiler version, per-level branch tables, the per-branch
  taken/not-taken tallies, the -O2 verbatim excerpt and the x86-64 controls;
  the per-level compiler output and the probe sources are in the same
  directory.
evidence_receipts:
  - claim: "p521_scalar_add (scalar_impl.h:252-267) loops over nine limbs at line 258 calling p521_u64_addc (28-42), then p521_sc_gte_n (73-81) and p521_sc_csub_n (90-101) call p521_u64_subb (59-70); the C code has only the fixed loops and no secret branch."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned header at commit 5576d1da."
  - claim: "clang-18 18.1.3 --target=msp430 w_add wrapper: 18/42/90/18 conditional branches at -O1/-O2/-O3/-Os, with secret-source sites at scalar_impl.h lines 37-38 and 65-66; x86-64 clang-18 and gcc-13 controls have 3/0/0/3 and 3/3/0/3 public loop-latch jumps."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Compile-only assembly (-S) of unmodified headers through one wrapper probe."
    evidence_path: "findings/FND-357202/evidence/clang-18-msp430-p521_scalar_add.txt"
  - claim: "msp430-elf-run execution on eight inputs shows 13/23/40/13 of the reached conditional branches taking both directions at -O1/-O2/-O3/-Os, with the varying secret sites at p521_u64_addc lines 37-38 and p521_u64_subb lines 65-66."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Software emulation of compiled msp430 machine code in the GNU MSP430 simulator, not execution on MSP430 hardware; branch tallies are for the eight sampled inputs (three edge cases and five LCG values)."
    evidence_path: "findings/FND-357202/evidence/clang-18-msp430-p521_scalar_add.txt"
  - claim: "p521_scalar_add is called on secret scalars at p521/src/modules/schnorrsig/main_impl.h:67 (s = s + k) and p521/src/modules/hd/main_impl.h:184; p521/README.md:65-71 lists constant-time scalar arithmetic among the secret paths."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned callers and README lines."
finder_confidence: 0.9
prior_art: "Checked merged records on main with MCP search on clang-18 msp430 p521_scalar_add, msp430 scalar_add secret branch and p521_u64_addc msp430 clang-18; gh pr list --state all for 'scalar_add msp430'; the lane drafts and wNNN_progress notes; and duplicate_check on the finding title and both follow-up titles. Same function records are for other compiler/target pairs: FND-288547 (or1k-elf-gcc 13.2.0 p521_scalar_add), FND-279020 (msp430-elf-gcc 9.3.1 p521_u64_add3) and FND-282117 (msp430-elf-gcc 9.3.1.11 p521_mul_acc); none is clang-18 --target=msp430. Same compiler and target but different functions: FND-352923 (p521_scalar_cond_negate), FND-355028 (p521_scalar_cadd_bit), FND-355764 (p521_scalar_set_b66_wide) and FND-356335 (p521_scalar_is_high). FND-170289 reports Clang 19.1.7 msp430 scalar_impl.h carry/borrow helpers (a different compiler version). No record reports the clang-18 18.1.3 --target=msp430 lowering of p521_scalar_add; the emulated branches at lines 37-38 and 65-66 were checked in both directions."
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar_impl.h"
    blob: "8278df4baf268279963cdadd4825db7f699ccb2d"
    lines: "252-267"
    symbol: "p521_scalar_add"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar_impl.h#L252-L267"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar_impl.h"
    blob: "8278df4baf268279963cdadd4825db7f699ccb2d"
    lines: "28-42"
    symbol: "p521_u64_addc"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar_impl.h#L28-L42"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar_impl.h"
    blob: "8278df4baf268279963cdadd4825db7f699ccb2d"
    lines: "59-70"
    symbol: "p521_u64_subb"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar_impl.h#L59-L70"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/modules/schnorrsig/main_impl.h"
    blob: "1388b9f9aba2f0ae14d5b561a090cee6b1fba50e"
    lines: "60-70"
    symbol: "schnorrsig sign p521_scalar_add(&s, &s, &k)"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modules/schnorrsig/main_impl.h#L60-L70"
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
    target: "FND-355028"
    note: "Same compiler and target but p521_scalar_cadd_bit; different function."
  - type: "cites"
    target: "FND-352923"
    note: "Same compiler and target but p521_scalar_cond_negate; different function."
  - type: "cites"
    target: "FND-170289"
    note: "Clang 19.1.7 msp430 scalar_impl.h carry/borrow helpers; different compiler version."
  - type: "cites"
    target: "FND-288547"
    note: "or1k-elf-gcc 13.2.0 p521_scalar_add carry branches; different compiler and target."
  - type: "cites"
    target: "FND-279020"
    note: "msp430-elf-gcc 9.3.1 p521_u64_add3 carry fallback; different compiler."
follow_ups:
  - title: "Does clang-18 18.1.3 --target=msp430 branch on the p521_scalar_cmov volatile flag mask?"
    question: "With clang-18 18.1.3 --target=msp430 at -O1, -O2, -O3 and -Os (VERIFY off), does p521_scalar_cmov (p521/src/scalar_impl.h:553-565) lower its volatile vflag mask computation to conditional branches on the secret flag, and how many per level?"
    why: "This record measures p521_scalar_add and FND-352923/FND-355028 measure cond_negate and cadd_bit on the same compiler and target; msp430-elf-gcc is covered by FND-285566 but no record reports the clang-18 msp430 lowering of p521_scalar_cmov itself."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-scalar-group-ecmult"]
    severity_guess: low
  - title: "Does clang-18 18.1.3 --target=msp430 branch in p521_scalar_inverse's modinv32 update steps?"
    question: "With clang-18 18.1.3 --target=msp430 at -O1, -O2, -O3 and -Os (VERIFY off), does p521_scalar_inverse (p521/src/scalar_impl.h:460-483) lower the constant-time p521_modinv32 update helpers to conditional branches on secret limbs, and how many per level?"
    why: "FND-163830 covers Clang msp430 p521_modinv32 carries and FND-343672 covers clang-18/22 msp430 modinv64 for the 9x58 field; no record measures p521_scalar_inverse over p521_modinv32 for this compiler and the default 21x25 build."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-scalar-group-ecmult"]
    severity_guess: low
---

# clang-18 18.1.3 msp430 p521_scalar_add: addc/subb carry branches on secret limbs

## What the text says

p521_scalar_add (p521/src/scalar_impl.h lines 252-267) adds a->d[i] and b->d[i]
in a nine-iteration loop at line 258 through p521_u64_addc (lines 28-42), then
computes the overflow bit through p521_sc_gte_n (73-81) and p521_sc_csub_n
(90-101), which call p521_u64_subb (59-70). The C code has only fixed loops.
On 16-bit MSP430 the 32-bit fallback at lines 36-41 and 64-68 is selected
because the target has no native __int128. p521/README.md:65-71 lists
constant-time scalar arithmetic among the secret paths; callers include the
nonce addition s = s + k at p521/src/modules/schnorrsig/main_impl.h:67 and the
child tweak at p521/src/modules/hd/main_impl.h:184.

## The issue

Compiled with clang 18.1.3 --target=msp430 at -O1, -O2, -O3 and -Os, the
dedicated wrapper has 18/42/90/18 conditional branches. The GNU MSP430
simulator run on eight inputs (zero, 2^521-1, 1 and five LCG values) shows
13/23/40/13 of the reached conditional branches take both directions,
including addc sites at lines 37-38 and subb sites at lines 65-66 at every
level, beside the public loop latches at lines 258, 76 and 96. x86-64 controls have only 3/0/0/3 (clang-18) and 3/3/0/3 (gcc-13) public
loop-latch jumps.

## Does it matter

Those branches compare secret limbs and carries, so timing or branch state
leaks the secret scalar's carry/borrow pattern; the returned scalar and
overflow bit are unchanged.

## What would fix it

Use branchless carry/borrow extraction in the p521_u64_addc and p521_u64_subb
fallbacks, or a compiler barrier, or document the 16-bit-target limitation.

## Words I introduce

- 32-bit fallback: the #else branches of p521_u64_addc at scalar_impl.h lines
  36-41 and of p521_u64_subb at lines 64-68, selected when the target has no
  native __int128.
- msp430-elf-run: the GNU MSP430 instruction-set simulator used here to tally
  per-branch taken/not-taken outcomes of the compiled code.

## Prior art and differences

FND-288547 covers or1k-elf-gcc 13.2.0 p521_scalar_add, FND-279020 and
FND-282117 cover msp430-elf-gcc 9.3.1 add3/mul_acc; FND-352923, FND-355028,
FND-355764 and FND-356335 cover other scalar functions on the same compiler and
target; FND-170289 is the Clang 19.1.7 msp430 scalar helpers. No record
reports the clang-18 18.1.3 --target=msp430 lowering of p521_scalar_add.
