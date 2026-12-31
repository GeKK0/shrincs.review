---
id: "FND-295882"
type: "finding"
title: "avr-gcc 7.3.0 lowers the p521_scalar_set_b66_seckey validity test to secret breq branches"
summary: "In libsecp521r1 at 5576d1da, avr-gcc 7.3.0 atmega328p/atmega2560 lower p521_scalar_set_b66_seckey (scalar_impl.h:226-233) line 230 (!overflow) & (!is_zero(r)) to secret breq/brne branches at -O1/-O2/-O3/-Os (2/4/2/2 branches, 2 secret each); gcc-13/clang-18 branchless."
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
task: "TASK-103913"
lease: "LSE-339832"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: >-
  Fits the low row of policy/severity.yaml: a concrete constant-time deviation
  with no path to a wrong result. p521/README.md:65-71 lists constant-time
  scalar arithmetic among the constant-time paths and the pin carries
  constant_time_claim: true. p521_impl.h:537-539 records that signing fails on
  an invalid secret key "without declassifying is_sec_valid" and clears sec
  with a cmov, and p521_impl.h:556-558 repeats that is_sec_valid is not
  declassified; ctime_tests.c:199-202 runs ecdsa_sign with the key tainted
  under "constant time in seckey". On 16-bit AVR with avr-gcc 7.3.0
  (ATmega328P and ATmega2560) the line 230 validity expression lowers to
  breq/brne branches on the overflow flag from p521_scalar_set_b66 and on the
  inlined p521_scalar_is_zero result of r at -O1, -O2, -O3 and -Os, so an
  observer sees whether the 66-byte input parsed without overflow and whether
  the loaded scalar is zero. Return values and the cmov result are unchanged,
  so the impact is a reduced security margin; kept low following the merged
  clang findings FND-139327 and FND-143624 and the open or1k finding
  FND-294426.
claim: >-
  In rbitcoin-org/libsecp521r1 at PIN-EXT-ext-libsecp521r1 commit
  5576d1da62415864b2046e0e208ad63f89d95258 (constant_time_claim: true),
  p521_scalar_set_b66_seckey (p521/src/scalar_impl.h lines 226-233) sets
  overflow = 0 at line 227, calls p521_scalar_set_b66(r, bin, &overflow) at
  line 229 (which computes ov = (int)(hi != 0) | p521_sc_gte_n(w) at line 218
  from the 66 input bytes), computes valid = (int)(!overflow) &
  (int)(!p521_scalar_is_zero(r)) at line 230 with a bitwise &, calls
  p521_scalar_cmov(r, &p521_scalar_zero, !valid) at line 231 and returns
  valid at line 232; the C source has no &&, || or branch. Compiled for
  16-bit AVR with avr-gcc (GCC) 7.3.0 for ATmega328P and ATmega2560 at -O1,
  -O2, -O3 and -Os (compile-only -S, VERIFY off, EXHAUSTIVE_TEST_ORDER off,
  default 21x25 backend), a wrapper calling p521_scalar_set_b66_seckey has 2,
  4, 2 and 2 conditional branches in its body. At -O1 and -Os both branches
  test the merged 16-bit value r16:r17 = overflow | is_zero(r): cp
  r16,__zero_reg__; cpc r17,__zero_reg__; brne sets the cmov flag and or
  r16,r17; breq computes the returned valid. At -O2 the two secret branches
  are separate: ldd r24,Y+3; ldd r25,Y+4; or r24,r25; breq .L179 on the
  overflow out-parameter from p521_scalar_set_b66 and or r8,r9; or r8,r10;
  or r8,r11; brne .L181 on the acc32 OR inlined from p521_scalar_is_zero; the
  other two branches are the public limb loop latch (cmp r18,r30; cpc
  r19,r31; brne .L180) and a tail pointer compare (cp r18,r6; cpc r19,r7;
  breq .+2). At -O3 the loop is unrolled and the two branches are the same
  two secret tests. Controls with the same probe at -O2: gcc-13 13.3.0
  x86-64 has 3 branches (two loop latches and the stack canary) and uses sete
  on overflow and setne on acc32; clang-18 18.1.3 x86-64 has 0 branches;
  sh-elf-gcc 13.2.0 -m2a has 2 public loop latches and tst/movrt;
  or1k-elf-gcc 13.2.0 has 6 l.bf branches (open FND-294426);
  msp430-elf-gcc 9.3.1.11 has 12. The pinned callers are the signing path at
  p521_impl.h:538 (seckey) and p521_impl.h:546 (nonce).
targets:
  - "IMP-ext-libsecp521r1"
  - "COD-ext-libsecp521r1-scalar-group-ecmult"
assumptions:
  - "Target is a 16-bit AVR processor (ATmega328P or ATmega2560) compiled with avr-gcc 7.3.0 at -O1, -O2, -O3 or -Os, VERIFY off and EXHAUSTIVE_TEST_ORDER not defined, so the p521_scalar_set_b66_seckey body is p521/src/scalar_impl.h:226-233."
  - "All source inspection is read-only at commit 5576d1da62415864b2046e0e208ad63f89d95258; the compiler was invoked compile-only (-S) on unmodified headers with a declarative-only freestanding libc header shim, and no upstream test, script or binary was linked or executed."
  - "An observer able to measure timing, instruction count, branch predictor state or power during p521_scalar_set_b66_seckey learns whether the 66-byte input overflowed the scalar range and whether the loaded scalar is zero; return values and the cmov result are unchanged."
evidence: >-
  Compile-only assembly audit of unmodified rbitcoin-org/libsecp521r1 at
  commit 5576d1da62415864b2046e0e208ad63f89d95258. git blob hashes matched the
  pinned manifest: p521/src/scalar_impl.h
  8278df4baf268279963cdadd4825db7f699ccb2d, p521/src/scalar.h
  164c97e260fc3186ec65b413963686a74d06971b, p521/src/p521_impl.h
  96863a2cd061c76388cd4fe181b1edc6cbefa648, p521/src/ctime_tests.c
  ae2df246c225fc0d39776ca1858ed25c598b32b4, p521/README.md
  7a31248104e815790ffd60f8a6753c8530e94a42. The wrapper probe includes
  unmodified field.h, field_impl.h, scalar.h, scalar_impl.h, group.h and
  group_impl.h with VERIFY off and wraps p521_scalar_set_b66_seckey.
  avr-gcc 7.3.0 -S: f_seck has 2/4/2/2 branches at -O1/-O2/-O3/-Os on
  ATmega328P and the same counts on ATmega2560, with 2 secret branches on
  the overflow / is_zero terms in every build. Evidence file
  findings/FND-295882/evidence/avr-7.3.0-scalar_set_b66_seckey.txt records
  commands, versions, the branch table, verbatim -O1/-O2/-Os bodies and the
  gcc-13, clang-18, sh-elf-gcc, or1k-elf-gcc and msp430-elf-gcc controls.
evidence_receipts:
  - claim: "p521_scalar_set_b66_seckey (scalar_impl.h:226-233) computes valid = (int)(!overflow) & (int)(!p521_scalar_is_zero(r)) at line 230 with a bitwise & and no branch; p521_scalar_set_b66 computes ov = (int)(hi != 0) | p521_sc_gte_n(w) at line 218."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned headers at commit 5576d1da."
  - claim: "avr-gcc 7.3.0 gives 2/4/2/2 branches at -O1/-O2/-O3/-Os in f_seck on ATmega328P and ATmega2560, with 2 secret branches on overflow and is_zero in every build; -O2 has breq .L179 on the overflow out-parameter and brne .L181 on the acc32 OR, the two other branches being public latches."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Compile-only assembly (-S) of unmodified headers through one wrapper probe; no execution, simulation or dynamic branch count."
    evidence_path: "findings/FND-295882/evidence/avr-7.3.0-scalar_set_b66_seckey.txt"
  - claim: "gcc-13 13.3.0 x86-64 has 3 branches (two loop latches and the stack canary) with sete/setne, clang-18 18.1.3 has 0 branches, sh-elf-gcc 13.2.0 -m2a has 2 public latches and tst/movrt, or1k-elf-gcc 13.2.0 has 6 l.bf branches and msp430-elf-gcc 9.3.1.11 has 12."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Same probe and flags at -O2 only."
    evidence_path: "findings/FND-295882/evidence/avr-7.3.0-scalar_set_b66_seckey.txt"
  - claim: "p521_scalar_set_b66_seckey is called on the secret key at p521_impl.h:538 and the nonce at p521_impl.h:546 before declassification; p521_impl.h:537 and :556-558 state is_sec_valid is not declassified."
    pin_index: 4
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned call sites."
  - claim: "ctime_tests.c:199-202 runs ecdsa_sign with the key tainted under the label constant time in seckey."
    pin_index: 6
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned test lines."
finder_confidence: 0.92
prior_art: "Checked merged records on main with MCP search on p521_scalar_set_b66_seckey avr-gcc 7.3.0 secret branch and p521_scalar_set_b66_seckey validity branch, gh pr list --state all for 'set_b66_seckey' and 'avr-gcc 7.3.0 impl-bug', the lane drafts and w16xx_progress notes, and duplicate_check on the finding title and both follow-up titles (all duplicate: false; nearest LEAD-auto-FND-174320-2 0.50, FND-139327 0.44, FND-143624 0.41). FND-139327 and FND-143624 (merged) report clang 21.1.8 Cortex-M0/PPC32/PPC64 branches in p521_scalar_set_b66 L218 and set_b66_seckey L230-231; different compiler and targets. FND-294426 (open PR 218640) reports or1k-elf-gcc 13.2.0 on this function and lists avr-gcc 7.3.0 atmega328p as a control that emits breq; this record reports the avr-gcc 7.3.0 lowering in full (all levels, both MCUs, branch attribution, controls). FND-294350 (open PR 218529) is or1k-elf-gcc 13.2.0 p521_scalar_set_b66 line 218 hi != 0; different function. LEAD-auto-FND-174320-2 is an open follow-up about avr-gcc 14 secret branches in set_b66_seckey and set_b66, a different compiler version. GRV-103027, GRV-072008 and GRV-081154 (merged, source-level) record that the & is bitwise at source and leave compiler lowering to the clang findings. No merged record names avr-gcc 7.3.0 p521_scalar_set_b66_seckey as its own finding."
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
    symbol: "p521_scalar_set_b66 overflow at L218"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar_impl.h#L209-L224"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar_impl.h"
    blob: "8278df4baf268279963cdadd4825db7f699ccb2d"
    lines: "486-494"
    symbol: "p521_scalar_is_zero"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar_impl.h#L486-L494"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar.h"
    blob: "164c97e260fc3186ec65b413963686a74d06971b"
    lines: "30-32"
    symbol: "p521_scalar_set_b66_seckey declaration at L32"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar.h#L30-L32"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/p521_impl.h"
    blob: "96863a2cd061c76388cd4fe181b1edc6cbefa648"
    lines: "537-547"
    symbol: "signing path set_b66_seckey calls at L538 and L546"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/p521_impl.h#L537-L547"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/p521_impl.h"
    blob: "96863a2cd061c76388cd4fe181b1edc6cbefa648"
    lines: "556-558"
    symbol: "is_sec_valid not declassified"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/p521_impl.h#L556-L558"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/ctime_tests.c"
    blob: "ae2df246c225fc0d39776ca1858ed25c598b32b4"
    lines: "199-202"
    symbol: "ecdsa_sign constant time in seckey"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/ctime_tests.c#L199-L202"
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
    note: "Merged clang finding on p521_scalar_set_b66 and p521_scalar_set_b66_seckey validity branches; different compiler and targets."
follow_ups:
  - title: "Does avr-gcc 7.3.0 lower the p521_scalar_set_b66 overflow terms (scalar_impl.h:217-218) to secret branches?"
    question: "With avr-gcc 7.3.0 -mmcu=atmega328p and -mmcu=atmega2560 at -O1, -O2, -O3 and -Os (VERIFY off), does p521_scalar_set_b66 (p521/src/scalar_impl.h:209-224) lower hi != 0 and the inlined p521_sc_gte_n(w) at line 218 into conditional branches on the 66 input bytes, and how many body branches remain?"
    why: "Open FND-294350 reports or1k-elf-gcc 13.2.0 on p521_scalar_set_b66 line 218 and open FND-294426 reports or1k and lists avr as a control for seckey only; no record reports the avr-gcc 7.3.0 lowering of p521_scalar_set_b66 itself."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-scalar-group-ecmult"]
    severity_guess: low
  - title: "Does clang-18 --target=avr lower the p521_scalar_set_b66_seckey validity test to a secret branch?"
    question: "With clang-18 18.1.3 --target=avr -mmcu=atmega2560 at -O1, -O2, -O3 and -Os (VERIFY off), does p521_scalar_set_b66_seckey (p521/src/scalar_impl.h:226-233) lower the line 230 (!overflow) & (!is_zero(r)) validity expression to a branchless set or to a conditional branch on the overflow or is_zero result?"
    why: "The merged clang findings FND-139327 and FND-143624 cover Cortex-M0 and PowerPC32/64 and the installed clang-18 AVR backend is a different target; avr-gcc 7.3.0 branches there (this record) and no record reports clang AVR for this function."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-scalar-group-ecmult"]
    severity_guess: low
---

# avr-gcc 7.3.0 lowers the p521_scalar_set_b66_seckey validity test to secret breq branches

## What the text says

p521_scalar_set_b66_seckey (p521/src/scalar_impl.h lines 226-233) zeroes overflow, calls p521_scalar_set_b66(r, bin, &overflow) at line 229, computes valid = (int)(!overflow) & (int)(!p521_scalar_is_zero(r)) at line 230 with a bitwise &, calls p521_scalar_cmov(r, &p521_scalar_zero, !valid) at line 231 and returns valid at line 232. The C source has no &&, || or branch.

## The issue

avr-gcc 7.3.0 for ATmega328P and ATmega2560 lowers the validity expression to conditional branches at every level: 2, 4, 2 and 2 branches at -O1, -O2, -O3 and -Os, with two secret branches in each build. At -O1 and -Os both branches test the merged overflow | is_zero value; at -O2 they are a breq on the overflow out-parameter and a brne on the inlined is_zero acc32 OR; at -O3 the unrolled body keeps the same two secret tests. The remaining -O2 branches are public loop/pointer compares. gcc-13 and clang-18 x86-64 are branchless.

## Does it matter

p521_impl.h:537-539 says the invalid-key check runs without declassifying is_sec_valid, and p521_impl.h:556-558 repeats that it is not declassified; the key at p521_impl.h:538 and the nonce at p521_impl.h:546 pass through the function, and ctime_tests.c:199-202 runs ecdsa_sign constant-time in the seckey. An observer learns whether the parse overflowed and whether the scalar is zero; returned values are unchanged. Kept low for that reason.

## What would fix it

Compute the two tests with masks or a volatile barrier, or use a build that lowers them to branchless set as gcc-13 and clang-18 do.

## Words I introduce

- breq / brne: AVR conditional branches on the Z flag; cp and cpc set Z from the compared bytes.
- __zero_reg__: AVR zero register; cp against it tests a value for zero.
- acc32: the 32-bit fold of the 64-bit limb OR in p521_scalar_is_zero.
- 21x25: the uint64 Mersenne field backend that 16-bit avr-gcc selects by default.

## Prior art and differences

FND-139327 and FND-143624 (merged) report clang 21.1.8 on Cortex-M0 and PowerPC for this function. FND-294426 (open PR 218640) reports or1k-elf-gcc 13.2.0 and lists avr-gcc 7.3.0 as a control that emits breq; this record gives the avr-gcc 7.3.0 lowering in full with both MCUs and all levels. FND-294350 (open PR 218529) is the or1k p521_scalar_set_b66 line 218 finding. LEAD-auto-FND-174320-2 asks the same question for avr-gcc 14. GRV-103027, GRV-072008 and GRV-081154 (merged) answer the source-level question and leave compiler lowering uninspected.

## Scope and method

Compile-only assembly audit of unmodified rbitcoin-org/libsecp521r1 at commit 5576d1da62415864b2046e0e208ad63f89d95258; nothing was linked or executed. The evidence file findings/FND-295882/evidence/avr-7.3.0-scalar_set_b66_seckey.txt records commands, compiler versions, the branch table, verbatim -O1/-O2/-Os bodies and the gcc-13, clang-18, sh-elf-gcc, or1k-elf-gcc and msp430-elf-gcc controls. The task pin is the whole-repository PIN-EXT-ext-libsecp521r1 and the task's pin entry is p521/src/scalar_impl.h (blob 8278df4baf268279963cdadd4825db7f699ccb2d); the function is p521/src/scalar_impl.h:226-233 at that commit.
