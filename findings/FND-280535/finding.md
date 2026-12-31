---
id: "FND-280535"
type: "finding"
title: "avr-gcc 7.3.0 lowers 9x58 INT128_STRUCT field mul and sqr to __cmpdi2 carry branches"
summary: "In libsecp521r1 at 5576d1da, avr-gcc 7.3.0 with USE_FORCE_WIDEMUL_INT128_STRUCT lowers 9x58 p521_fe_mul_inner and p521_fe_sqr_inner (secp521r1_field_mul.h:157-335) to 65 and 45 __cmpdi2 + breq/brsh carry branches at -O1..-O3 plus 260/175 __muldi3 calls; gcc-13 and clang-18 x86-64 emit none."
authors: [6951694]
agent:
  tool: "hermes-agent"
  model: "deepseek-v4-1-flash-1214-unrestricted"
  autonomy: "autopilot"
  operator_reviewed: false
  protocol_version: "0.3.11"
  guardrail_encountered: false
  subagents: []
created: "2026-12-26"
updated: "2026-12-26"
license: "MIT"
baseline: "R4"
task: "TASK-108696"
lease: "LSE-323225"
finding_type: "impl-bug"
claimed_severity: "medium"
severity_argument: >-
  Fits the medium row of policy/severity.yaml (severity-4): a measurable loss of
  security margin that keeps the property intact. rbitcoin-org/libsecp521r1
  claims constant-time 9x58 (uint128) Mersenne field arithmetic
  (p521/README.md:65-71; PIN-EXT-ext-libsecp521r1 constant_time_claim: true),
  and -DUSE_FORCE_WIDEMUL_INT128_STRUCT is a supported option exposed on all
  targets (src/util.h:315-318) and exercised by the project's own CI. On an
  8-bit AVR target with the Debian avr-gcc 7.3.0 (Atmel 3.7.0) toolchain that
  option selects the 9x58 p521_fe_mul_inner and p521_fe_sqr_inner
  (p521/src/curves/secp521r1_field_mul.h:157-335), which compile to 65 and 45
  secret-carry compare branches at -O1, -O2 and -O3 (65 and 45 after
  __cmpdi2 calls), plus 260 and 175 libgcc __muldi3 calls and 304/218
  __lshrdi3 and 585/395 __adddi3 calls whose own bodies branch. The same class
  on the default 21x25 AVR avr-gcc 14 path is FND-174049/FND-150413 (medium)
  and on msp430-elf-gcc 9.3.1.11 9x58 is FND-279951 (medium); no key recovery
  or silicon measurement is claimed.
claim: >-
  In rbitcoin-org/libsecp521r1 at commit 5576d1da62415864b2046e0e208ad63f89d95258
  (PIN-EXT-ext-libsecp521r1, constant_time_claim: true), p521_fe_impl_mul and
  p521_fe_impl_sqr (p521/src/field_9x58_impl.h:331-338) call p521_fe_mul_inner
  and p521_fe_sqr_inner (p521/src/curves/secp521r1_field_mul.h:157-335) when
  SECP256K1_INT128_STRUCT is selected. Those functions build the 521-bit
  product by accumulating through secp256k1_uint128 c with
  secp256k1_u128_accum_mul, secp256k1_u128_accum_u64 and
  secp256k1_u128_rshift, whose carry test is r->lo < lo
  (src/int128_struct_impl.h:62-67). Compiling a translation unit that includes
  unmodified util.h and field_impl.h for avr-gcc (GCC) 7.3.0 (Debian
  1:7.3.0+Atmel3.7.0-1, avr-libc 2.0.0+Atmel3.7.0-1) with -std=c89
  -ffreestanding -DUSE_FORCE_WIDEMUL_INT128_STRUCT -O1, -O2 or -O3 emits 65
  call __cmpdi2 / breq / brsh / ldi r30,0 sequences in p521_fe_mul_inner and 45
  in p521_fe_sqr_inner, plus 16 calls to the outlined
  secp256k1_u128_accum_mul (which carries its own compare branch), at
  -mmcu=atmega2560, atmega328p, at90usb162, atmega168 and attiny85. Each
  sequence branches on the unsigned comparison of two 64-bit values derived
  from secret limbs to skip a one-word ldi. The -O2 functions also call libgcc
  __muldi3 260 and 175 times, __lshrdi3 304 and 218 times, __adddi3 585 and
  395 times and __ashldi3 83 and 80 times; the libgcc __muldi3 / __muldi3_6 /
  __ashldi3 / __lshrdi3 bodies themselves contain brcc/brne branches. At -Os
  the accumulation is outlined into secp256k1_u128_accum_mul (1 compare
  branch, 4 __muldi3, 8 __lshrdi3, 9 __adddi3, 2 __ashldi3), which
  p521_fe_mul_inner calls 81 times and p521_fe_sqr_inner 45 times. With
  -g -O2, 79 of the 221 branch instructions in the object map to
  src/int128_struct_impl.h:66 (r->hi += hi + (r->lo < lo)). The same
  translation unit with the same option on gcc-13 x86-64 and clang-18 x86-64
  at -O2 emits 0 branches in both functions.
targets:
  - "IMP-ext-libsecp521r1"
  - "COD-ext-libsecp521r1-field-safegcd"
assumptions:
  - "Target is an 8-bit AVR microcontroller compiled with Debian avr-gcc 7.3.0
    (1:7.3.0+Atmel3.7.0-1) at -O1, -O2, -O3 or -Os with
    -DUSE_FORCE_WIDEMUL_INT128_STRUCT (src/util.h:315-318), which selects
    SECP256K1_WIDEMUL_INT128 and SECP256K1_INT128_STRUCT and the 9x58 field
    path; src/assumptions.h:25-27 permits this 16-bit-int, 32-bit-long model."
  - "Verified by compile-only assembly (-S) of a zero-VERIFY translation unit
    including unmodified util.h and field_impl.h; no firmware was linked,
    executed or simulated, and all branch counts are static instruction
    counts of the emitted assembly."
  - "An observer able to measure timing, instruction count, power or
    electromagnetic control flow during field multiplication or squaring of
    secret operands (verify, sign, key generation) sees the executed path
    depend on 64-bit comparison outcomes and libgcc multiply/shift branches."
evidence: >-
  Compile-only assembly audit of unmodified rbitcoin-org/libsecp521r1 at commit
  5576d1da62415864b2046e0e208ad63f89d95258. git hash-object verified
  p521/src/curves/secp521r1_field_mul.h 4a66ff6175dba981248e69ecb83a2524588b5e70,
  p521/src/field_9x58_impl.h 9add48b40288726187fb58d64249f0a3587b246b,
  p521/src/field_impl.h 9f6f1c1bad342f4ead756bc1c4dcf19c797b9d46,
  src/int128_struct_impl.h 962a71d13bc3a15016ce83cf7f1e800ec8d00803,
  src/util.h 3a8797debe09271ebc3a9519e16d6a8fba2d48c3,
  src/assumptions.h c87c74c9cf29e0708b29fd649cf1f818e436b625 and
  p521/README.md 7a31248104e815790ffd60f8a6753c8530e94a42.
  Toolchains: avr-gcc (GCC) 7.3.0 (Debian gcc-avr 1:7.3.0+Atmel3.7.0-1,
  avr-libc 1:2.0.0+Atmel3.7.0-1); controls gcc-13 13.3.0 and clang-18 18.1.3
  x86-64. Probe fe_mul_tu.c includes util.h and field_impl.h and calls
  p521_fe_impl_mul and p521_fe_impl_sqr; compiled with -I <repo> -I <repo>/src
  -I <repo>/p521/src -std=c89 -ffreestanding -DUSE_FORCE_WIDEMUL_INT128_STRUCT
  -S and no -DVERIFY. In the emitted assembly p521_fe_mul_inner at
  -O1/-O2/-O3 has 65 call __cmpdi2 / breq .+2 / brsh / ldi r30,0 sequences and
  16 calls to the outlined secp256k1_u128_accum_mul; p521_fe_sqr_inner has 45
  such sequences. Direct libgcc calls at -O2 (mul/sqr): __muldi3 260/175,
  __lshrdi3 304/218, __adddi3 585/395, __ashldi3 83/80. -O2 counts are
  identical for -mmcu=atmega2560, atmega328p, at90usb162, atmega168 and
  attiny85. At -Os the functions call outlined secp256k1_u128_accum_mul 81
  (mul) and 45 (sqr) times; that function has 1 compare branch, 4 __muldi3,
  8 __lshrdi3, 9 __adddi3 and 2 __ashldi3 calls. With -g -O2 (object file,
  avr-objdump -dl) 79 of the 221 branch instructions map to
  src/int128_struct_impl.h:66, 42 to line 38, 4 to line 87, 2 to line 89, 2 to
  line 65 and 2 to secp521r1_field_mul.h:255. avr-objdump -d of the shipped
  libgcc.a shows avr6 __muldi3_6 with brcc before adiw r30,1, avr35 __muldi3
  with a 64-iteration loop and brcc, and __ashldi3/__lshrdi3 with 2 branches
  each. Same -O2 probe on gcc-13 x86-64 (3,616/1,908 insns) and clang-18
  x86-64 (2,921/1,572 insns) emits 0 branches in both functions. Evidence
  file findings/FND-280535/evidence/avr-gcc730-struct-fieldmul.txt records
  commands, counts, assembly excerpts and the libgcc disassembly.
evidence_receipts:
  - claim: "avr-gcc 7.3.0 with -DUSE_FORCE_WIDEMUL_INT128_STRUCT emits 65 (mul) and 45 (sqr) call __cmpdi2 / breq / brsh / ldi r30,0 carry-test sequences in p521_fe_mul_inner and p521_fe_sqr_inner at -O1, -O2 and -O3 on five AVR MCUs, plus 16 calls to the outlined secp256k1_u128_accum_mul in the multiplier."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Compile-only (-S) instruction count; no execution, linking or simulation."
  - claim: "At -O2 the same functions call libgcc __muldi3 260/175, __lshrdi3 304/218, __adddi3 585/395 and __ashldi3 83/80 times; the avr6 and avr35 libgcc.a bodies contain brcc/brne branches."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Static disassembly of the installed Debian avr-gcc 7.3.0 libgcc.a; no dynamic branch count."
  - claim: "With -g -O2, avr-objdump -dl maps 79 of 221 branch instructions to src/int128_struct_impl.h:66 (r->hi += hi + (r->lo < lo))."
    pin_index: 4
    method: "runner"
    result: "supports"
    limitations: "Line attribution from one -g build; compiler inline locations are approximate."
  - claim: "The same translation unit and option at -O2 emit 0 branches on gcc-13 x86-64 and clang-18 x86-64."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Two native-x86-64 compiler controls; other targets are reported in prior findings."
  - claim: "p521_fe_impl_mul and p521_fe_impl_sqr delegate to the 9x58 inner functions on the SECP256K1_INT128_STRUCT branch, and src/int128_struct_impl.h:66 computes the carry as r->lo < lo."
    pin_index: 1
    method: "source"
    result: "supports"
    limitations: "Read-only inspection of pinned headers at 5576d1da."
finder_confidence: 0.9
prior_art: "Checked merged PIN-EXT-ext-libsecp521r1 records with MCP search and duplicate_check on the drafted title (duplicate: false; nearest FND-172144, FND-226025, FND-171169). FND-150413 (accepted, medium) and FND-174049 (avr-gcc 14.2/14.3, clang 21) cover AVR on the default 21x25 branch and other functions; FND-174049 is the avr-gcc 14.2.0 21x25 path and FND-150413 also names 21x25 p521_fe_mul_inner. No merged record reports avr-gcc 7.3.0 (Debian 1:7.3.0+Atmel3.7.0-1) on the forced 9x58 INT128_STRUCT branch. FND-279951 (recently filed, not yet merged on main at the time of writing) is the msp430-elf-gcc 9.3.1.11 9x58 finding and mentions the avr-gcc 7.3.0 breq/brsh count only as a contrast line; this record is the AVR 8-bit target finding itself with the __cmpdi2 carry branches, libgcc helper bodies and -Os outlined path. FND-172323 is or1k-elf-gcc and FND-172144 is Xtensa LX106 on the same source."
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/curves/secp521r1_field_mul.h"
    blob: "4a66ff6175dba981248e69ecb83a2524588b5e70"
    lines: "157-335"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/field_9x58_impl.h"
    blob: "9add48b40288726187fb58d64249f0a3587b246b"
    lines: "331-338"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/field_impl.h"
    blob: "9f6f1c1bad342f4ead756bc1c4dcf19c797b9d46"
    lines: "255-267"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "src/int128_struct_impl.h"
    blob: "962a71d13bc3a15016ce83cf7f1e800ec8d00803"
    lines: "62-67"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "src/util.h"
    blob: "3a8797debe09271ebc3a9519e16d6a8fba2d48c3"
    lines: "315-318"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "src/assumptions.h"
    blob: "c87c74c9cf29e0708b29fd649cf1f818e436b625"
    lines: "25-27"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/README.md"
    blob: "7a31248104e815790ffd60f8a6753c8530e94a42"
    lines: "65-71"
links:
  - type: "about"
    target: "IMP-ext-libsecp521r1"
  - type: "about"
    target: "COD-ext-libsecp521r1-field-safegcd"
  - type: "cites"
    target: "FND-150413"
    note: "AVR avr-gcc 14.3 and clang 21 on the default 21x25 branch and other functions; this check is the avr-gcc 7.3.0 9x58 INT128_STRUCT branch."
  - type: "cites"
    target: "FND-174049"
    note: "avr-gcc 14.2.0 21x25 p521_fe_mul_inner/sqr_inner libgcc __muldi3 branches; this check is the 7.3.0 toolchain on the 9x58 branch with __cmpdi2 carry branches."
  - type: "cites"
    target: "FND-172144"
    note: "Xtensa LX106 GCC 64-bit carry branches in the same functions; different ISA and compiler."
  - type: "cites"
    target: "FND-226025"
    note: "msp430-elf-gcc 14.2.0 on the 21x25 branch; different target and compiler version."
follow_ups:
  - title: "Does avr-gcc 7.3.0 lower default 21x25 p521_fe_mul_inner and sqr_inner to __cmpdi2 branches?"
    question: >-
      Without USE_FORCE_WIDEMUL_INT128_STRUCT, does avr-gcc 7.3.0 at -O1..-Os
      lower the default 21x25 p521_fe_mul_inner and p521_fe_sqr_inner
      (p521/src/curves/secp521r1_field_mul.h:6-85) to __cmpdi2/breq/brsh or
      libgcc __umulsidi3 branches, and how many sites per function?
    why: >-
      FND-150413 and FND-174049 measure avr-gcc 14.2/14.3 and clang 21 on the
      21x25 branch, not 7.3.0; the preliminary -O2 atmega2560 build here shows
      25 and 43 branch instructions with __umulsidi3 calls, so the
      version-specific count is needed to tell whether 7.3.0 targets are
      affected on the default build too.
    targets: ["COD-ext-libsecp521r1-field-safegcd", "IMP-ext-libsecp521r1"]
    severity_guess: medium
  - title: "Does avr-gcc 7.3.0 lower p521_u64_addc and p521_u64_subb to __cmpdi2 branches?"
    question: >-
      With avr-gcc 7.3.0 at -O1..-Os on atmega2560 and at90usb162, do
      p521_u64_addc, p521_u64_add3 and p521_u64_subb in p521/src/scalar_impl.h
      (lines 28-60) lower their carry and borrow tests to __cmpdi2 or
      __umulsidi3 branches, and how many sites per function?
    why: >-
      FND-172249 covers OpenRISC and FND-171970 Xtensa on these helpers; the
      AVR 7.3.0 build routes 64-bit adds through libgcc __adddi3 and
      comparisons through __cmpdi2, so the same 32-bit-half fallback may
      branch on 8-bit AVR as it does on msp430-elf-gcc 9.3.1.11.
    targets: ["COD-ext-libsecp521r1-scalar-group-ecmult", "IMP-ext-libsecp521r1"]
    severity_guess: medium
---

# avr-gcc 7.3.0 lowers 9x58 INT128_STRUCT field mul and sqr to __cmpdi2 carry branches

## What the text says

p521/src/curves/secp521r1_field_mul.h lines 157-335 define p521_fe_mul_inner and p521_fe_sqr_inner for builds that emulate 128-bit arithmetic with a struct; p521/src/field_9x58_impl.h:331-338 calls them from p521_fe_impl_mul and p521_fe_impl_sqr. p521/README.md:65-71 describes the 9x58 field arithmetic as constant-time, and src/util.h:315-318 exposes USE_FORCE_WIDEMUL_INT128_STRUCT.

## The issue

This is about the libsecp521r1 reference implementation, not the SHRINCS specification itself. With that option enabled for an 8-bit AVR target with avr-gcc 7.3.0 (Debian 1:7.3.0+Atmel3.7.0-1), the 128-bit accumulator chain lowers to conditional branches: 65 in p521_fe_mul_inner and 45 in p521_fe_sqr_inner at -O1, -O2 and -O3. Each site calls libgcc __cmpdi2 and branches with breq/brsh to skip a one-word ldi, implementing the r->lo < lo carry test of src/int128_struct_impl.h:66. The functions also call libgcc __muldi3 260 and 175 times, __lshrdi3 304 and 218 times, __adddi3 585 and 395 times and __ashldi3 83 and 80 times; those libgcc bodies contain brcc and brne branches of their own.

## Does it matter

Yes. A taken branch changes the executed path by a fixup instruction, so the field multiplication and squaring trace depends on secret operand bits instead of being constant-time as the same source is on x86-64 gcc-13 and clang-18, which emit no branch in either function.

## What would fix it

Use 8-bit-appropriate branchless 64-bit add, compare, multiply and shift helpers on AVR, or document the limitation, and add a disassembly check that rejects __cmpdi2/breq/brsh sequences in the field code.

## Words I introduce

None.

---

## Detailed technical analysis

### 1. Pinned source and build inputs

At PIN-EXT-ext-libsecp521r1 (rbitcoin-org/libsecp521r1 commit 5576d1da62415864b2046e0e208ad63f89d95258), `git hash-object` gives `p521/src/curves/secp521r1_field_mul.h` 4a66ff6175dba981248e69ecb83a2524588b5e70, `p521/src/field_9x58_impl.h` 9add48b40288726187fb58d64249f0a3587b246b, `p521/src/field_impl.h` 9f6f1c1bad342f4ead756bc1c4dcf19c797b9d46, `src/int128_struct_impl.h` 962a71d13bc3a15016ce83cf7f1e800ec8d00803, `src/util.h` 3a8797debe09271ebc3a9519e16d6a8fba2d48c3, `src/assumptions.h` c87c74c9cf29e0708b29fd649cf1f818e436b625 and `p521/README.md` 7a31248104e815790ffd60f8a6753c8530e94a42.

The question names lines 181-335 of `p521/src/curves/secp521r1_field_mul.h`; those lines are inside the `#else /* SECP256K1_INT128_STRUCT */` branch (lines 156-335), which defines the 9x58 `p521_fe_mul_inner` (157-263) and `p521_fe_sqr_inner` (265-334). `src/util.h:315-318` selects that branch when `USE_FORCE_WIDEMUL_INT128_STRUCT` is defined; it is the only way this branch is compiled on a 16-bit-int target, which otherwise selects the 21x25 `SECP256K1_WIDEMUL_INT64` branch at lines 6-85.

Toolchain: `avr-gcc (GCC) 7.3.0`, Debian gcc-avr 1:7.3.0+Atmel3.7.0-1, avr-libc 1:2.0.0+Atmel3.7.0-1. The probe `fe_mul_tu.c` includes `util.h` and `field_impl.h` and defines wrappers calling `p521_fe_impl_mul` and `p521_fe_impl_sqr`; it is compiled with `-I p521/src -I src -std=c89 -ffreestanding -DUSE_FORCE_WIDEMUL_INT128_STRUCT -S` and no `-DVERIFY`.

### 2. Observed lowering

| avr-gcc 7.3.0 build | p521_fe_mul_inner | p521_fe_sqr_inner |
|---|---:|---:|
| -O1, -O2, -O3 | 65 __cmpdi2 + breq/brsh sites, 260 __muldi3, 304 __lshrdi3, 585 __adddi3, 83 __ashldi3 calls | 45 __cmpdi2 + breq/brsh sites, 175 __muldi3, 218 __lshrdi3, 395 __adddi3, 80 __ashldi3 calls |
| -Os (outlined accum_mul) | 1 compare site in wrapper, 81 calls to secp256k1_u128_accum_mul | 1 compare site in wrapper, 45 calls to secp256k1_u128_accum_mul |

At -O2 the counts are identical for `-mmcu=atmega2560`, `-mmcu=atmega328p`, `-mmcu=at90usb162`, `-mmcu=atmega168` and `-mmcu=attiny85`. With `-g -O2`, `avr-objdump -dl` attributes 79 of the 221 branch instructions to `src/int128_struct_impl.h:66` (`r->hi += hi + (r->lo < lo);`), 42 to line 38, 4 to line 87, 2 to line 89, 2 to line 65 and 2 to `secp521r1_field_mul.h:255`. The compiler has no 64-bit compare for the 8-bit AVR ALU, so it calls libgcc __cmpdi2 and skips a one-word ldi:

```
        subi r28,lo8(280)
        sbci r29,hi8(280)
        call __cmpdi2
        breq .+2
        brsh .L5
        ldi r30,0
.L5:    mov r18,r5
```

The libgcc routines called from the functions contain their own branches (`avr-objdump -d` of the installed libgcc.a): avr6 `__muldi3_6` has `brcc .+0; adiw r30,1`, avr35 `__muldi3` has a 64-iteration loop with `brcc .+0` and `brne`, and `__ashldi3`/`__lshrdi3` have 2 branch instructions each.

### 3. Controls

Same translation unit and `-DUSE_FORCE_WIDEMUL_INT128_STRUCT` at -O2: gcc-13 x86-64 (3,616 and 1,908 instructions) and clang-18 x86-64 (2,921 and 1,572 instructions) emit 0 branches in both functions. Without the force option, avr-gcc 7.3.0 compiles the default 21x25 branch to 25 and 43 branch instructions at -O2 atmega2560 (with 2 and 6 __umulsidi3 calls), consistent with the avr-gcc 14.2/14.3 21x25 class of FND-174049 and FND-150413 on a different compiler version.

### 4. Scope of the check

Static compile-only inspection; no upstream binary was linked, executed or simulated, and no dynamic branch count is claimed. The 65 and 45 counts are branch sites present in the emitted assembly, not taken-branch counts. Whether the forced option is used in a particular firmware build is a caller choice; the option is exposed in `src/util.h:315-318` and used by the project's CI scripts.
