---
id: "FND-298730"
type: "finding"
title: "clang-18 18.1.3 for AVR lowers the 9x58 p521_modinv64 i128_accum_mul carries to secret branches"
summary: "In libsecp521r1 at 5576d1da, clang-18 18.1.3 --target=avr (atmega328p/2560) with -DUSE_FORCE_WIDEMUL_INT128_STRUCT lowers the 9x58 p521_modinv64_update_de_62/update_fg_62 secp256k1_i128_accum_mul r->lo < lo carry (int128_struct_impl.h:127) to 10/6 secret brlo at -O1..-Oz; x86-64 branchless."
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
task: "TASK-107261"
lease: "LSE-342798"
finding_type: "impl-bug"
claimed_severity: "low"
severity_argument: >-
  Fits the low row of policy/severity.yaml: a concrete constant-time deviation
  with no path to a wrong result. p521/README.md:65-71 lists the Bernstein-Yang
  modinv64 among the constant-time secret paths and the pin carries
  constant_time_claim: true; src/util.h:315-318 makes
  -DUSE_FORCE_WIDEMUL_INT128_STRUCT a supported option (p521/ci/ci.sh:84,
  p521/ci/check_repro.sh:95 and .github/workflows/ci.yml:863 exercise it on the
  target). p521_modinv64 (p521/src/modinv64_impl.h:491-533) runs
  P521_MODINV64_CT_ITERS fixed rounds of p521_modinv64_divsteps_59,
  p521_modinv64_update_de_62 and p521_modinv64_update_fg_62; the update helpers
  call secp256k1_i128_accum_mul (src/int128_struct_impl.h:123-127), whose carry
  test hi += r->lo < lo at line 127 has no branch in the source. On clang 18.1.3
  --target=avr with the 9x58 INT128_STRUCT backend that test lowers to brlo/brsh
  at -O1, -O2, -O3, -Os and -Oz on ATmega328P and ATmega2560: 10 branches in
  p521_modinv64_update_de_62 and 6 in p521_modinv64_update_fg_62 at -O1..-Os,
  and one out-of-line brlo in secp256k1_i128_accum_mul called 10 and 6 times at
  -Oz and -O0. Returned values are unchanged; the branch path reveals the carry
  of each 64x64->128 accumulation on secret limbs. p521_scalar_inverse
  (p521/src/scalar_impl.h:383-391) and p521_fe_impl_inv
  (p521/src/field_9x58_impl.h:406-415) both call p521_modinv64, and
  p521/src/ctime_tests.c:43-50 and 105-110 call p521_fe_inv and
  p521_scalar_inverse on values marked undefined. Kept low following the merged
  32-bit-target record FND-139226, the open clang 18.1.3 --target=avr 9x58
  siblings FND-298429 and FND-298329 and the merged avr-gcc 7.3.0 9x58 records
  FND-280535 and FND-291947; the same probe is branchless on clang-18 and gcc-13
  x86-64 (carry is setb/setc).
claim: >-
  In rbitcoin-org/libsecp521r1 at PIN-EXT-ext-libsecp521r1 commit
  5576d1da62415864b2046e0e208ad63f89d95258 (constant_time_claim: true),
  p521_modinv64 (p521/src/modinv64_impl.h:491-533) runs P521_MODINV64_CT_ITERS
  rounds of p521_modinv64_divsteps_59 (147-202), p521_modinv64_update_de_62
  (363-418) and p521_modinv64_update_fg_62 (462-488); the two update helpers
  call secp256k1_i128_accum_mul (src/int128_struct_impl.h:123-127) 10 and 6
  times, and line 127 computes hi += r->lo < lo with no branch in the source.
  Compiled for 16-bit AVR with clang 18.1.3 (Ubuntu clang version 18.1.3
  (1ubuntu1), --target=avr) for -mmcu=atmega328p and -mmcu=atmega2560 at -O0,
  -O1, -O2, -O3, -Os and -Oz with -DUSE_FORCE_WIDEMUL_INT128_STRUCT
  (src/util.h:315-318: SECP256K1_WIDEMUL_INT128 and SECP256K1_INT128_STRUCT, the
  9x58 field), VERIFY off and EXHAUSTIVE_TEST_ORDER off, a noinline wrapper TU
  that includes field.h, field_impl.h, scalar.h, scalar_impl.h, modinv64.h and
  modinv64_impl.h emits, at each of -O1, -O2, -O3 and -Os on both MCUs, 11
  conditional branches in p521_modinv64_update_de_62 (10 attributed to
  int128_struct_impl.h:126 - the line-127 carry select, 9 brlo and 1 brsh - plus
  the public loop latch at modinv64_impl.h:398) and 7 in
  p521_modinv64_update_fg_62 (6 at int128_struct_impl.h:126, 5 brlo and 1 brsh,
  plus the latch at modinv64_impl.h:476). At -Oz both helpers call
  secp256k1_i128_accum_mul out-of-line (10 and 6 calls) and its out-of-line body
  has one brlo at int128_struct_impl.h:126; at -O0 that helper is out-of-line
  with one brlo at int128_struct_impl.h:127:16. p521_modinv64 itself and
  p521_scalar_inverse keep only public loop-latch branches (p521_modinv64 has
  7, 4, 2, 7 and 9 brsh/brlo at -O1, -O2, -O3, -Os and -Oz at loop lines 160,
  502, 112, 116, 118, 123, 125, 104 and 127; w_scinv has 0). Controls with the
  same probe and 9x58 defines at -O2: clang-18 18.1.3 x86-64 has 2 setb at
  int128_struct_impl.h:126 and 1 jne loop branch in each update helper (0 secret
  conditional branches); gcc-13 13.3.0 x86-64 has setc at
  int128_struct_impl.h:43-49 and 1 jne loop branch (0 secret conditional
  branches); avr-gcc 7.3.0 ATmega328P has 21 and 13 branches in update_de_62 and
  update_fg_62 at -O2 (11 breq + 10 brsh; 7 breq + 6 brsh), counts only; the
  same clang-18 AVR compiler on the default 21x25 build (p521_modinv32 path) has
  1 loop-latch branch in p521_modinv32_update_de_30 at modinv32_impl.h:319 and 7
  in p521_modinv32.
targets:
  - "IMP-ext-libsecp521r1"
  - "COD-ext-libsecp521r1-scalar-group-ecmult"
assumptions:
  - "Target is a 16-bit AVR processor (ATmega328P or ATmega2560) compiled with clang 18.1.3 (--target=avr) at -O1 through -Oz (and -O0 for the standalone helper), with -DUSE_FORCE_WIDEMUL_INT128_STRUCT selecting the 9x58 field and the emulated SECP256K1_INT128_STRUCT 128-bit type, VERIFY off and EXHAUSTIVE_TEST_ORDER not defined."
  - "All source inspection is read-only at commit 5576d1da62415864b2046e0e208ad63f89d95258; the compiler was invoked compile-only (-S) on unmodified headers with a declarative-only freestanding libc header shim, and no upstream test, script or binary was linked or executed."
  - "An observer able to measure timing, instruction path, power or electromagnetic emission during p521_modinv64, p521_scalar_inverse or p521_fe_inv learns the carry out of each 64x64->128 accumulation on the update-helper limbs from the brlo/brsh outcomes; returned values are unchanged."
  - "At -Oz and -O0 the helper secp256k1_i128_accum_mul is emitted out-of-line and each of the 10 and 6 calls executes its single brlo (at int128_struct_impl.h:126 at -Oz, :127 at -O0); at -O1 through -Os the carry select is inlined at 10 and 6 sites."
  - "The full p521_modinv64 translation unit (probe_big.c) fails to compile at -O0 with clang-18 error 'ran out of registers during register allocation'; -O0 is measured on the smaller probe_modinv.c TU and on the out-of-line helper body."
evidence: >-
  Compile-only assembly audit of unmodified rbitcoin-org/libsecp521r1 at
  commit 5576d1da62415864b2046e0e208ad63f89d95258. git blob hashes matched the
  pinned manifest: src/int128_struct_impl.h
  962a71d13bc3a15016ce83cf7f1e800ec8d00803, p521/src/modinv64_impl.h
  b86d096474e36aac0f0ac0b19f8201af70af7ffb, p521/src/scalar_impl.h
  8278df4baf268279963cdadd4825db7f699ccb2d, p521/src/field_9x58_impl.h
  9add48b40288726187fb58d64249f0a3587b246b, src/util.h
  3a8797debe09271ebc3a9519e16d6a8fba2d48c3, p521/README.md
  7a31248104e815790ffd60f8a6753c8530e94a42, p521/src/ctime_tests.c
  ae2df246c225fc0d39776ca1858ed25c598b32b4. The probe includes unmodified
  field.h, field_impl.h, scalar.h, scalar_impl.h, modinv64.h and
  modinv64_impl.h with VERIFY off. clang-18 18.1.3 --target=avr -S -g1 with
  -DUSE_FORCE_WIDEMUL_INT128_STRUCT: p521_modinv64_update_de_62 has 11 branches
  at -O1..-Os on both ATmega328P and ATmega2560 (10 at
  int128_struct_impl.h:126 - 9 brlo and 1 brsh, 10 brlo at -Os - plus the loop
  latch at modinv64_impl.h:398), p521_modinv64_update_fg_62 has 7 (6 at
  int128_struct_impl.h:126, plus the latch at modinv64_impl.h:476), and at -Oz
  the helper is out-of-line with one brlo at int128_struct_impl.h:126 called 10
  and 6 times. Evidence file
  findings/FND-298730/evidence/clang-18-avr-9x58-modinv64.txt records commands,
  versions, the per-build branch table with .loc line attribution, the pinned
  source excerpts, verbatim -O2, -Oz and -O0 excerpts of the carry select, and
  the x86-64, avr-gcc 7.3.0 9x58 and 21x25 controls.
evidence_receipts:
  - claim: "p521_modinv64 (modinv64_impl.h:491-533) runs P521_MODINV64_CT_ITERS rounds of divsteps_59 and update_de_62/update_fg_62; the update helpers call secp256k1_i128_accum_mul 10 and 6 times and int128_struct_impl.h:127 computes hi += r->lo < lo with no branch in the source."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned headers at commit 5576d1da."
  - claim: "clang-18 18.1.3 --target=avr 9x58 gives 11 branches in update_de_62 (10 at int128_struct_impl.h:126, 1 latch at modinv64_impl.h:398) and 7 in update_fg_62 (6 at :126, 1 latch at 476) at -O1..-Os on both MCUs; at -Oz and -O0 the helper is out-of-line, one brlo at :126/:127 called 10 and 6 times."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Compile-only (-S) inspection with -g1 .loc attribution; no binary was linked or executed."
    evidence_path: "findings/FND-298730/evidence/clang-18-avr-9x58-modinv64.txt"
  - claim: "Controls at -O2: clang-18 x86-64 and gcc-13 x86-64 emit setb/setc for the line-126/127 carry and 1 jne loop branch per update helper (0 secret branches); avr-gcc 7.3.0 9x58 emits 21 and 13 branches; clang-18 AVR default 21x25 p521_modinv32_update_de_30 has 1 loop latch."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Compile-only (-S); counts from the probe translation unit, not the full library."
  - claim: "p521_scalar_inverse (scalar_impl.h:383-391) and p521_fe_impl_inv (field_9x58_impl.h:406-415) call p521_modinv64; ctime_tests.c:43-50 and 105-110 call p521_fe_inv and p521_scalar_inverse on undefined values; README.md:65-71 lists modinv64 among constant-time secret paths."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of the pinned sources; no runtime trace."
finder_confidence: 0.93
prior_art: "Checked merged records on main with MCP search on i128_accum_mul carry compare modinv64 update_de_62 branch, avr-gcc 14.3.0 USE_FORCE_WIDEMUL_INT128_STRUCT modinv64 update_de_62 branches and clang 18 p521_modinv32 update_de_30 branch 21x25; gh pr list --state all for update_de_62, modinv64, i128_accum_mul and update_fg_62; the lane drafts and w1702/w1705 progress notes; and duplicate_check on the finding title and both follow-up titles (all duplicate: false). FND-139226 (merged) reports the same bare 64-bit carry comparisons in src/int128_struct_impl.h (lines 66, 71, 127) lowering to branches in p521_modinv64, p521_fe_mul_inner and p521_fe_sqr_inner on 32-bit GCC (Cortex-M0/M0+, RV32IM, PowerPC32) and Clang 21.1.8 RV32IM; its matrix has no AVR target and no clang 18.1.3, so this record adds clang 18.1.3 --target=avr 9x58 on ATmega328P/ATmega2560 with per-level and per-MCU counts. FND-298429 (open PR, same compiler/target/width) reports secp256k1_u128_accum_mul in p521_fe_mul_inner and p521_fe_sqr_inner; different helper and functions. FND-298329 (open PR, same compiler/target/width) reports p521_fe_impl_set_bytes_limit L269; different function. GRV-115626 (merged null) records p521_modinv64_update_de_62 and update_fg_62 branchless on x86-64 GCC 15.2 and Clang 21.1; that matrix has no AVR target. FND-271875 and FND-263356 (merged) report or1k-elf-gcc 13.2.0 and msp430-elf-gcc 9.3.1.11 in divsteps_59/divsteps_62_var mask arithmetic; different targets and functions. FND-275867 (open) is msp430-elf-gcc 9.3.1 9x58 zero-test branches; different target. FND-280535 and FND-291947 (merged) are avr-gcc 7.3.0 9x58 field mul/sqr carry branches and their mul sibling; this record is clang 18.1.3 and the modinv64 update helpers. GRV-160938 (merged null) covers modinv32 divsteps_30 branch-free including ATmega328P under Clang 21.1.8; different function and compiler version. No record I found reports p521_modinv64_update_de_62 or update_fg_62 on clang-18 18.1.3 --target=avr."
pins:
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
    path: "p521/src/modinv64_impl.h"
    blob: "b86d096474e36aac0f0ac0b19f8201af70af7ffb"
    lines: "491-533"
    symbol: "p521_modinv64 constant-time inverse"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv64_impl.h#L491-L533"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "src/int128_struct_impl.h"
    blob: "962a71d13bc3a15016ce83cf7f1e800ec8d00803"
    lines: "123-127"
    symbol: "secp256k1_i128_accum_mul"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/src/int128_struct_impl.h#L123-L127"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar_impl.h"
    blob: "8278df4baf268279963cdadd4825db7f699ccb2d"
    lines: "383-391"
    symbol: "p521_scalar_inverse"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar_impl.h#L383-L391"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar_impl.h"
    blob: "8278df4baf268279963cdadd4825db7f699ccb2d"
    lines: "28-30"
    symbol: "p521_u64_addc comment on 64-bit carry tests"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar_impl.h#L28-L30"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/field_9x58_impl.h"
    blob: "9add48b40288726187fb58d64249f0a3587b246b"
    lines: "406-415"
    symbol: "p521_fe_impl_inv"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h#L406-L415"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "src/util.h"
    blob: "3a8797debe09271ebc3a9519e16d6a8fba2d48c3"
    lines: "315-318"
    symbol: "USE_FORCE_WIDEMUL_INT128_STRUCT backend selection"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/src/util.h#L315-L318"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/README.md"
    blob: "7a31248104e815790ffd60f8a6753c8530e94a42"
    lines: "65-71"
    symbol: "Constant-time secret paths"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/README.md#L65-L71"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/ctime_tests.c"
    blob: "ae2df246c225fc0d39776ca1858ed25c598b32b4"
    lines: "43-50"
    symbol: "ctime test: p521_fe_inv on undefined element"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/ctime_tests.c#L43-L50"
links:
  - type: "about"
    target: "IMP-ext-libsecp521r1"
  - type: "about"
    target: "COD-ext-libsecp521r1-scalar-group-ecmult"
  - type: "cites"
    target: "FND-139226"
    note: "Merged finding on the same bare 64-bit carry comparisons in src/int128_struct_impl.h for 32-bit GCC (Cortex-M0, RV32IM, PowerPC32) and Clang RV32IM; no AVR target or clang 18.1.3 in its matrix."
  - type: "cites"
    target: "GRV-115626"
    note: "Merged null result recording p521_modinv64_update_de_62 and update_fg_62 branchless on x86-64 GCC 15.2 and Clang 21.1; this record reports the AVR target it did not include."
follow_ups:
  - title: "Does clang 22.1.8 --target=avr branch on the signed i128_accum_mul carry in modinv64 update_de_62?"
    question: "With clang 22.1.8 --target=avr -mmcu=atmega2560 and -mmcu=atmega328p at -O1, -O2, -O3, -Os and -Oz, with -DUSE_FORCE_WIDEMUL_INT128_STRUCT (9x58) and VERIFY off, does secp256k1_i128_accum_mul (src/int128_struct_impl.h:123-127) lower its r->lo < lo carry test to a brlo in p521_modinv64_update_de_62 (p521/src/modinv64_impl.h:363-418) and p521_modinv64_update_fg_62 (462-488) as clang 18.1.3 does (10 and 6 branches), or does clang 22 compute it branchlessly?"
    why: "No record reports the INT128_STRUCT i128_accum_mul carry inside p521_modinv64 on clang 22 AVR; clang 22 AVR is not installed on this host, and the clang-18 result does not speak for later codegen."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-scalar-group-ecmult"]
    severity_guess: low
  - title: "Does avr-gcc 14.3.0 with USE_FORCE_WIDEMUL_INT128_STRUCT branch in the 9x58 p521_modinv64 update helpers?"
    question: "With avr-gcc 14.3.0 -mmcu=atmega328p and -mmcu=atmega2560 at -O1, -O2, -O3 and -Os, with -DUSE_FORCE_WIDEMUL_INT128_STRUCT (9x58) and VERIFY off, does p521_modinv64_update_de_62 (p521/src/modinv64_impl.h:363-418) or p521_modinv64_update_fg_62 (462-488) emit secret-dependent branches on the secp256k1_i128_accum_mul r->lo < lo carry as avr-gcc 7.3.0 does at -O1..-O3 (21 and 13 branches) or as clang 18.1.3 does, and how do the counts compare at -Os where avr-gcc 7.3.0 has one loop branch each?"
    why: "FND-280535 and FND-291947 cover avr-gcc 7.3.0 9x58 field mul/sqr carries and FND-150413 covers avr-gcc 14.3.0 and clang 21.1.8 only on the 21x25 modinv32/libgcc path; no record reports the 9x58 p521_modinv64 update helpers on avr-gcc 14.3.0, which is not installed on this host."
    targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-scalar-group-ecmult"]
    severity_guess: low
---

# clang-18 18.1.3 for AVR lowers the 9x58 p521_modinv64 i128_accum_mul carries to secret branches

## What the text says

p521_modinv64 (p521/src/modinv64_impl.h:491-533) is the constant-time inverse: P521_MODINV64_CT_ITERS rounds of p521_modinv64_divsteps_59 (147-202), p521_modinv64_update_de_62 (363-418) and p521_modinv64_update_fg_62 (462-488). The update helpers call secp256k1_i128_accum_mul (src/int128_struct_impl.h:123-127) 10 and 6 times; lines 126-127 read `r->lo += lo;` and `hi += r->lo < lo;` with no branch in the source.

## The issue

On clang-18 18.1.3 --target=avr with -DUSE_FORCE_WIDEMUL_INT128_STRUCT (9x58 INT128_STRUCT backend) the line-127 carry lowers to conditional branches at -O1..-Oz on ATmega328P and ATmega2560: 10 at int128_struct_impl.h:126 in p521_modinv64_update_de_62 and 6 in update_fg_62 at -O1..-Os (plus the public latches at modinv64_impl.h:398 and 476), and one out-of-line brlo in secp256k1_i128_accum_mul called 10 and 6 times at -Oz and -O0 (line 127). clang-18 and gcc-13 x86-64 use setb/setc.

## Does it matter

p521_scalar_inverse (p521/src/scalar_impl.h:383-391) and p521_fe_impl_inv (p521/src/field_9x58_impl.h:406-415) call p521_modinv64; ctime_tests.c:43-50 and 105-110 run p521_fe_inv and p521_scalar_inverse on undefined values. README.md:65-71 lists modinv64 as a constant-time secret path and scalar_impl.h:28-30 warns that bare 64-bit '<' carry tests branch on 32-bit compilers. The outcome reveals the carry of each 64x64->128 accumulation on secret limbs; values are unchanged.

## What would fix it

Replace the line-127 test with the 32-bit-halves carry construction used for p521_u64_addc (scalar_impl.h:28-43), or a volatile-barrier select, and verify on clang-18 --target=avr at every level.

## Words I introduce

- 9x58: the uint128 Mersenne field backend selected by -DUSE_FORCE_WIDEMUL_INT128_STRUCT (src/util.h:315-318), with SECP256K1_INT128_STRUCT emulating 128-bit integers in src/int128_struct_impl.h.
- brlo / brsh: AVR conditional branches on the C flag; cp/cpc set C from the compared bytes.
- p521_modinv64_update_de_62 / update_fg_62: the 9-limb fixed-loop matrix updates called by p521_modinv64, each reading d,e or f,g and the secret transition matrix t.
- --target=avr: clang cross-compilation target for 8-bit AVR; -mmcu selects the core (avr5 for ATmega328P, avr6 for ATmega2560).

## Prior art and differences

FND-139226 (merged) reports the same bare 64-bit carry comparisons in src/int128_struct_impl.h (lines 66, 71, 127) in p521_modinv64, p521_fe_mul_inner and p521_fe_sqr_inner on 32-bit GCC (Cortex-M0/M0+, RV32IM, PowerPC32) and Clang 21.1.8 RV32IM; its matrix has no AVR target and no clang 18.1.3, so this record adds clang 18.1.3 --target=avr 9x58 on ATmega328P and ATmega2560 with per-level and per-MCU counts. FND-298429 (open PR, same compiler, target and width) covers secp256k1_u128_accum_mul in p521_fe_mul_inner/sq_inner; FND-298329 (open PR, same compiler, target and width) covers p521_fe_impl_set_bytes_limit L269. GRV-115626 (merged null) records p521_modinv64_update_de_62 and update_fg_62 branchless on x86-64 GCC 15.2 and Clang 21.1; its matrix has no AVR target. FND-271875 and FND-263356 (merged) are or1k-elf-gcc 13.2.0 and msp430-elf-gcc 9.3.1.11 divsteps_59/divsteps_62_var mask branches; FND-275867 (open) is msp430-elf-gcc 9.3.1 9x58 zero-test branches; FND-280535 and FND-291947 (merged) are avr-gcc 7.3.0 9x58 field mul/sqr carry branches. GRV-160938 (merged null) covers modinv32 divsteps_30 branch-free including ATmega328P under Clang 21.1.8; different function and compiler version. The same probe on the default 21x25 build shows only loop-latch branches on clang-18 AVR (p521_modinv32_update_de_30 1 at modinv32_impl.h:319), so the defect is specific to the 9x58 INT128_STRUCT path.

## Scope and method

Compile-only assembly audit of unmodified rbitcoin-org/libsecp521r1 at commit 5576d1da62415864b2046e0e208ad63f89d95258; nothing was linked or executed. The evidence file findings/FND-298730/evidence/clang-18-avr-9x58-modinv64.txt records commands, compiler versions, the per-build branch table with .loc line attribution, the pinned source excerpts, verbatim -O2, -Oz and -O0 excerpts of the carry select, and the x86-64, avr-gcc 7.3.0 9x58 and 21x25 controls. The task pin is PIN-EXT-ext-libsecp521r1 and its pin entry is p521/src/scalar_impl.h (blob 8278df4baf268279963cdadd4825db7f699ccb2d); the main pin entries are p521/src/modinv64_impl.h (blob b86d096474e36aac0f0ac0b19f8201af70af7ffb) and src/int128_struct_impl.h (blob 962a71d13bc3a15016ce83cf7f1e800ec8d00803). p521/ci/ci.sh:84, p521/ci/check_repro.sh:95 and .github/workflows/ci.yml:863 are cited by path and line; the pin does not list them.
