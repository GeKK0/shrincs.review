---
id: "FND-297851"
type: "finding"
title: "clang-18 18.1.3 for AVR lowers the 21x25 p521_scalar_eq to nine secret breq at -O2/-O3"
summary: "In libsecp521r1 at 5576d1da, clang-18 18.1.3 --target=avr (atmega328p/2560) lowers the 21x25 p521_scalar_eq diff == 0 test (scalar_impl.h:552) to 9 secret breq at -O2/-O3, one per 64-bit word pair, and 2 branches at -O1/-Os/-Oz (public L551 latch + L552 breq); gcc-13/clang-18 x86-64 branchless."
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
task: "TASK-104069"
lease: "LSE-341881"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: >-
  Fits the low row of policy/severity.yaml: a concrete constant-time deviation
  with no path to a wrong result. p521/README.md:65-71 lists constant-time
  scalar arithmetic among the secret paths and the pin carries
  constant_time_claim: true. p521_scalar_eq (p521/src/scalar_impl.h:546-553)
  ORs (a->d[i] ^ b->d[i]) over the nine 64-bit limbs at line 551 and returns
  diff == 0 at line 552 with no branch in the source. On clang 18.1.3
  --target=avr the line-552 equality lowers to nine breq at -O2 and -O3, one
  per 64-bit word pair, so the branch path reveals for each limb whether
  a->d[i] equals b->d[i]; at -O1, -Os and -Oz it lowers to one breq at line 552
  on the folded diff, and at -O0 the out-of-line body has that breq plus the
  public line-551 loop latch. At the pinned commit p521_scalar_eq is called
  from p521_scalar_half_gcd at scalar_impl.h:873 inside the production
  p521_schnorr_verify_equation path (p521_impl.h:868, on public verification
  scalars), from tests.c and tests_exhaustive_order_impl.h, and from the
  EXHAUSTIVE_TEST_ORDER branch of ecdsa_impl.h:160; no secret-data caller was
  found, so the impact is defence-in-depth and returned values are unchanged. Kept low following the merged avr-gcc 7.3.0 scalar_eq
  records FND-291312 and FND-291324, the merged sh-elf and or1k records
  FND-295512 and FND-295186, and the merged clang-18 AVR siblings FND-296355,
  FND-296411, FND-296853, FND-296974, FND-297529 and FND-297663.
claim: >-
  In rbitcoin-org/libsecp521r1 at PIN-EXT-ext-libsecp521r1 commit
  5576d1da62415864b2046e0e208ad63f89d95258 (constant_time_claim: true),
  p521_scalar_eq (p521/src/scalar_impl.h:546-553) sets diff = 0 at line 547,
  ORs diff |= (a->d[i] ^ b->d[i]) for i = 0..8 in the loop at line 551 and
  returns diff == 0 at line 552 with no && or branch in the source. Compiled
  for 16-bit AVR with clang 18.1.3 (Ubuntu clang version 18.1.3 (1ubuntu1),
  --target=avr) for -mmcu=atmega328p and -mmcu=atmega2560 at -O0, -O1, -O2,
  -O3, -Os and -Oz (compile-only -S, VERIFY off, EXHAUSTIVE_TEST_ORDER off,
  p521_scalar is the 9 x uint64 form), a noinline wrapper calling
  p521_scalar_eq has 9 conditional branches at -O2 and -O3 on both MCUs, all
  attributed by .loc to scalar_impl.h:552: the 9-word loop is fully unrolled
  and each 64-bit word pair is compared with a cp/cpc chain followed by breq,
  with mov r20,r1 on the mismatch path and a final and of the per-word flags
  (ldi r20,1; breq; mov r20,r1), so each branch outcome reveals whether
  a->d[i] equals b->d[i]. At -O1, -Os and -Oz the wrapper has 2 branches, the
  public line-551 loop latch (brne at -O1 and -Os, brsh at -Oz) and the secret
  line-552 breq on the folded diff; at -O0 the helper is out-of-line and has
  the same 2 branches (line-551 brlt latch and line-552 breq). Controls with
  the same probe at -O2: clang-18 18.1.3 x86-64 has 0 branches and
  gcc-13 13.3.0 x86-64 has 1 branch, the public loop jne at line 551 (branchless
  testq/sete for the equality). avr-gcc 7.3.0 ATmega328P has 2 branches at
  -O1/-O2/-Os and 1 at -O3 (call __cmpdi2_s8 plus breq), already reported in
  merged FND-291312 and FND-291324.
targets:
  - "IMP-ext-libsecp521r1"
  - "COD-ext-libsecp521r1-scalar-group-ecmult"
assumptions:
  - "Target is a 16-bit AVR processor (ATmega328P or ATmega2560) compiled with clang 18.1.3 (--target=avr) at -O0 through -Oz, VERIFY off and EXHAUSTIVE_TEST_ORDER not defined, so p521_scalar_eq is p521/src/scalar_impl.h:546-553 with 9 x uint64 limbs."
  - "All source inspection is read-only at commit 5576d1da62415864b2046e0e208ad63f89d95258; the compiler was invoked compile-only (-S) on unmodified headers with a declarative-only freestanding libc header shim, and no upstream test, script or binary was linked or executed."
  - "An observer able to measure timing, instruction path, power or electromagnetic emission during p521_scalar_eq learns whether diff == 0 and, at -O2/-O3, which 64-bit word pairs are equal; returned values are unchanged."
  - "At -O2 and -O3 each of the nine line-552 breq tests one 64-bit word pair; the extra public line-551 loop latch appears only at -O0, -O1, -Os and -Oz."
evidence: >-
  Compile-only assembly audit of unmodified rbitcoin-org/libsecp521r1 at
  commit 5576d1da62415864b2046e0e208ad63f89d95258. git blob hashes matched the
  pinned manifest: p521/src/scalar_impl.h
  8278df4baf268279963cdadd4825db7f699ccb2d, p521/src/scalar.h
  164c97e260fc3186ec65b413963686a74d06971b, p521/README.md
  7a31248104e815790ffd60f8a6753c8530e94a42. The probe includes unmodified
  field.h, field_impl.h, scalar.h and scalar_impl.h with VERIFY off and wraps
  p521_scalar_eq in a noinline function. clang-18 18.1.3 --target=avr -S -g1:
  the wrapper has 9/9 branches at -O2/-O3 on ATmega328P and the same counts on
  ATmega2560, all at scalar_impl.h:552; at -O1/-Os/-Oz it has 2 branches
  (lines 551 and 552); at -O0 the out-of-line body has 2 branches (lines 551
  and 552). Controls at -O2: clang-18 x86-64 0 branches; gcc-13 x86-64 1
  branch (loop jne at line 551); avr-gcc 7.3.0 ATmega328P 2/2/1/2 branches at
  -O1/-O2/-O3/-Os (call __cmpdi2_s8 plus breq). Evidence file
  findings/FND-297851/evidence/clang-18-avr-scalar_eq.txt records commands,
  versions, the per-build branch table with .loc line attribution, the pinned
  source excerpts, verbatim -O2/-O1/-Os/-Oz/-O0 bodies and the x86-64 and
  avr-gcc 7.3.0 controls.
evidence_receipts:
  - claim: "p521_scalar_eq (p521/src/scalar_impl.h:546-553) ORs (a->d[i] ^ b->d[i]) for i = 0..8 at line 551 and returns diff == 0 at line 552 with no branch in the source; scalar.h:47 declares it."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned headers at commit 5576d1da."
  - claim: "clang-18 18.1.3 --target=avr gives 9 branches all at scalar_impl.h:552 in the wrapper at -O2/-O3 (one breq per unrolled 64-bit word pair), and 2 branches at -O1/-Os/-Oz (public line-551 latch plus line-552 breq), on ATmega328P and ATmega2560; at -O0 the out-of-line body has the same 2 branches."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Compile-only (-S) inspection with -g1 .loc attribution; no binary was linked or executed."
    evidence_path: "findings/FND-297851/evidence/clang-18-avr-scalar_eq.txt"
  - claim: "Control builds with the same probe at -O2 have 0 branches in the clang-18.1.3 x86-64 wrapper and 1 in gcc-13 13.3.0 x86-64 (loop jne at line 551); avr-gcc 7.3.0 ATmega328P has 2/2/1/2 branches at -O1/-O2/-O3/-Os (call __cmpdi2_s8 plus breq)."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Compile-only (-S); counts from the probe translation unit, not the full library."
  - claim: "At the pinned commit p521_scalar_eq is declared at scalar.h:47 and called from p521_scalar_half_gcd at scalar_impl.h:873 inside p521_schnorr_verify_equation (p521_impl.h:868) and from the tests."
    pin_index: 1
    method: "source"
    result: "supports"
    limitations: "Grep of the pinned tree at commit 5576d1da."
finder_confidence: 0.93
prior_art: "Checked merged records on main with MCP search on p521_scalar_eq clang 18.1.3 avr, scalar_eq clang-18 --target=avr and p521_scalar_eq clang avr breq; gh pr list --state all for 'p521_scalar_eq'; the lane drafts and w16xx_progress notes; and duplicate_check on the finding title and both follow-up titles (all duplicate: false). FND-291312 and FND-291324 (merged) report avr-gcc 7.3.0 ATmega328P/ATmega2560 p521_scalar_eq lowered to call __cmpdi2_s8 plus a secret breq; their controls are gcc-13, clang-18 x86-64, or1k, sh-elf and msp430, with no clang --target=avr build; this record reports clang 18.1.3 --target=avr with the 9 per-word breq at -O2/-O3. FND-295512 (merged) is sh-elf-gcc 13.2.0 scalar_eq; FND-295186 (merged) is or1k-elf-gcc 13.2.0 scalar_eq; FND-282258 (closed) is msp430-elf-gcc 9.3.1.11 scalar_eq. FND-225074 (merged) covers clang 18.1.3/22.1.8 AVR p521_u64_subb borrow branches in p521_sc_gte_n and its inlined callers, not p521_scalar_eq. FND-150889 (merged) reports clang 21.1.8 --target=avr at p521_fe_impl_normalize L56 and p521_scalar_is_zero L493; different clang version and functions. FND-296355, FND-296411, FND-296853, FND-296974, FND-297529, FND-297663 and FND-297623 (open clang-18 AVR siblings) cover p521_scalar_cond_negate/is_zero, p521_scalar_set_b66_seckey, p521_scalar_is_high, p521_fe_equal, p521_scalar_is_one, p521_fe_is_zero and p521_fe_impl_normalize L56; different functions. GRV-094982 (merged, null) records p521_scalar_eq branchless on 32-bit targets; different targets and no AVR build. No record I found reports p521_scalar_eq on clang-18 18.1.3 --target=avr."
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar_impl.h"
    blob: "8278df4baf268279963cdadd4825db7f699ccb2d"
    lines: "546-553"
    symbol: "p521_scalar_eq"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar_impl.h#L546-L553"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar.h"
    blob: "164c97e260fc3186ec65b413963686a74d06971b"
    lines: "47"
    symbol: "p521_scalar_eq declaration"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar.h#L47"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar.h"
    blob: "164c97e260fc3186ec65b413963686a74d06971b"
    lines: "18-20"
    symbol: "p521_scalar 9 x uint64 layout"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar.h#L18-L20"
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
    target: "FND-291312"
    note: "Merged avr-gcc 7.3.0 ATmega328P/2560 p521_scalar_eq __cmpdi2_s8 plus breq; different compiler and no clang --target=avr build."
  - type: "cites"
    target: "FND-295512"
    note: "Merged sh-elf-gcc 13.2.0 p521_scalar_eq diff == 0 secret bf; different target and compiler."
  - type: "cites"
    target: "FND-150889"
    note: "Merged clang 21.1.8 --target=avr finding on p521_fe_impl_normalize L56 and p521_scalar_is_zero L493; different clang version and functions."
  - type: "cites"
    target: "GRV-094982"
    note: "Merged null result: p521_scalar_eq branchless on 32-bit targets; different targets and no AVR build."
follow_ups:
  - title: "Does clang 22.1.8 --target=avr lower p521_scalar_eq to per-word secret breq branches?"
    question: "With clang 22.1.8 --target=avr -mmcu=atmega2560 and -mmcu=atmega328p at -O1, -O2, -O3, -Os and -Oz (VERIFY off, 9 x uint64 scalar), does p521_scalar_eq (p521/src/scalar_impl.h:546-553) lower the diff == 0 test to per-word conditional branches as clang 18.1.3 does (nine breq at -O2/-O3, one per 64-bit word pair), or does clang 22 compute it branchlessly?"
    why: "FND-225074 reports clang 18.1.3 and 22.1.8 --target=avr for p521_u64_subb borrow branches, but no record reports p521_scalar_eq on clang 22 AVR; clang 22 AVR is not installed on this host."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-scalar-group-ecmult"]
    severity_guess: low
  - title: "Does clang-18 --target=avr lower the EXHAUSTIVE_TEST_ORDER scalar_low p521_scalar_eq to a branch?"
    question: "With clang-18 18.1.3 --target=avr -mmcu=atmega328p and -mmcu=atmega2560 at -O1, -O2 and -O3 with EXHAUSTIVE_TEST_ORDER defined so p521_scalar is the low integer form, does p521_scalar_eq (p521/src/scalar_low_impl.h:192-197) lower its equality test to a conditional branch, and how does the count compare with the 9 x uint64 form at scalar_impl.h:552?"
    why: "This record covers only the 9 x uint64 p521_scalar_eq on clang-18 AVR; FND-295512 asks the same question for sh-elf-gcc 13.2.0, and no record reports the EXHAUSTIVE_TEST_ORDER scalar_low form on clang-18 --target=avr."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-scalar-group-ecmult"]
    severity_guess: low
---

# clang-18 18.1.3 for AVR lowers the 21x25 p521_scalar_eq to nine secret breq at -O2/-O3

## What the text says

p521_scalar_eq (scalar_impl.h:546-553) sets diff = 0 at line 547, ORs (a->d[i] ^ b->d[i]) over the nine 64-bit limbs at line 551 and returns diff == 0 at line 552 with no branch in the source. scalar.h:47 declares it, and scalar.h:18-20 is the 9 x uint64 p521_scalar layout.

## The issue

clang 18.1.3 --target=avr lowers the line-552 equality to 9 branches at -O2 and -O3 on ATmega328P and ATmega2560, all attributed to line 552: the loop is unrolled and each 64-bit word pair gets a cp/cpc chain followed by breq, with mov r20,r1 on the mismatch path and a final and (ldi r20,1; breq; mov r20,r1), so each branch reveals whether a->d[i] equals b->d[i]. At -O1, -Os and -Oz there are 2 branches (public line-551 latch and line-552 breq); at -O0 the out-of-line body matches. Controls at -O2: clang-18 x86-64 0 branches, gcc-13 x86-64 1 (public loop jne), avr-gcc 7.3.0 2/2/1/2 (call __cmpdi2_s8 plus breq).

## Does it matter

p521/README.md:65-71 lists constant-time scalar arithmetic among the constant-time secret paths and the pin carries constant_time_claim: true. The branch path reveals equality (at -O2/-O3 per limb) of two scalars; returns are unchanged, and callers at the pin are p521_scalar_half_gcd (scalar_impl.h:873, inside p521_schnorr_verify_equation at p521_impl.h:868, on public scalars), the tests and the EXHAUSTIVE_TEST_ORDER branch of ecdsa_impl.h:160, so impact is defence-in-depth.

## What would fix it

Accumulate the difference with masks or a compiler barrier, or stop the unroller from reproducing the compare per word.

## Words I introduce

- breq: AVR conditional branch on the Z flag; cp and cpc set Z from the compared bytes.
- diff: the OR accumulator over (a->d[i] ^ b->d[i]) in p521_scalar_eq.
- 9 x uint64: the default p521_scalar layout for EXHAUSTIVE_TEST_ORDER-off builds (scalar.h:18-20).
- --target=avr: clang cross-compilation target for 8-bit AVR; -mmcu selects the core (avr5 for ATmega328P, avr6 for ATmega2560).

## Prior art and differences

FND-291312 and FND-291324 (merged) report avr-gcc 7.3.0 ATmega328P/ATmega2560 p521_scalar_eq with call __cmpdi2_s8 plus breq; their controls are clang-18 x86-64, gcc-13, or1k, sh-elf and msp430, with no clang --target=avr build. FND-295512 (sh-elf) and FND-295186 (or1k) are other targets; FND-282258 (closed) is msp430. FND-225074 covers p521_u64_subb on clang AVR, not scalar_eq. FND-150889 is clang 21.1.8 --target=avr normalize L56 and scalar_is_zero L493. FND-296355, FND-296411, FND-296853, FND-296974, FND-297529, FND-297663 and FND-297623 are open clang-18 AVR siblings on other functions. GRV-094982 (merged, null) records scalar_eq branchless on 32-bit targets.

## Scope and method

Compile-only assembly audit of unmodified rbitcoin-org/libsecp521r1 at commit 5576d1da62415864b2046e0e208ad63f89d95258; nothing was linked or executed. The evidence file findings/FND-297851/evidence/clang-18-avr-scalar_eq.txt records commands, compiler versions, the branch table with .loc line attribution, source excerpts, verbatim -O2/-O1/-Os/-Oz/-O0 bodies and the x86-64 and avr-gcc 7.3.0 controls. The task pin entries are p521/src/scalar.h (blob 164c97e260fc3186ec65b413963686a74d06971b) and p521/src/scalar_impl.h (blob 8278df4baf268279963cdadd4825db7f699ccb2d).
