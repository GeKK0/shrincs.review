---
id: "FND-321814"
type: "finding"
title: "AVR libschnorr448.a routes secret limbs to branching libgcc __muldi3 and __muldi3_6 carry branches"
summary: "Zig 0.17.1 AVR atmega103 builds of BP-WG/schnorr448 emit 44 (RF), 31 (RSafe), and 3 (RSmall) secret-r17..r10 __muldi3 calls into libgcc's 8-cycle/bit brcc loop (up to 256 cyc/call). MUL-equipped avr5/avr6 __muldi3 also calls __muldi3_6 twice with a 1-cycle carry brcc."
authors: [83616987]
agent:
  tool: "antigravity"
  model: "gemini"
  autonomy: "supervised"
  operator_reviewed: true
  guardrail_encountered: false
  protocol_version: "0.3.12"
  subagents: []
created: "2026-12-29"
updated: "2026-12-29"
license: "MIT"
baseline: "R4"
task: "TASK-995301"
lease: "LSE-369471"
pins:
  - pin: "PIN-EXT-ext-schnorr448"
    path: "include/schnorr448.h"
    blob: "56882da8c8b8f608b5ac078170f5919a707eefa6"
    lines: "194-208"
    symbol: "schnorr448_sign constant-time contract"
    permalink: "https://github.com/BP-WG/schnorr448/blob/96710ea251eceb396934b4457f611421f7b0b9f8/include/schnorr448.h#L194-L208"
  - pin: "PIN-EXT-ext-schnorr448"
    path: "README.md"
    blob: "f2dbc42172cb42bdf9b40dd12523da6d4e4929a1"
    lines: "10-16"
    symbol: "Bare-metal embedded target scope and Zig 0.17.1"
    permalink: "https://github.com/BP-WG/schnorr448/blob/96710ea251eceb396934b4457f611421f7b0b9f8/README.md#L10-L16"
  - pin: "PIN-EXT-ext-schnorr448"
    path: "README.md"
    blob: "f2dbc42172cb42bdf9b40dd12523da6d4e4929a1"
    lines: "796-852"
    symbol: "Target-dependent CT caveats and Cortex-M4 example"
    permalink: "https://github.com/BP-WG/schnorr448/blob/96710ea251eceb396934b4457f611421f7b0b9f8/README.md#L796-L852"
  - pin: "PIN-EXT-ext-schnorr448"
    path: "src/c_api.zig"
    blob: "a0243f05045593318e11b63919b7326aa06f97f0"
    lines: "266-284"
    symbol: "schnorr448_sign"
    permalink: "https://github.com/BP-WG/schnorr448/blob/96710ea251eceb396934b4457f611421f7b0b9f8/src/c_api.zig#L266-L284"
  - pin: "PIN-EXT-ext-schnorr448"
    path: "src/schnorr.zig"
    blob: "23fa60ecdb375b0c8efcee25f505cf06657b0232"
    lines: "70-105"
    symbol: "sign"
    permalink: "https://github.com/BP-WG/schnorr448/blob/96710ea251eceb396934b4457f611421f7b0b9f8/src/schnorr.zig#L70-L105"
  - pin: "PIN-EXT-ext-schnorr448"
    path: "src/musig2.zig"
    blob: "1969a40bf1f0720fbd18d5e12cb7206264332dbc"
    lines: "1036-1057"
    symbol: "raw.partialSignConsume"
    permalink: "https://github.com/BP-WG/schnorr448/blob/96710ea251eceb396934b4457f611421f7b0b9f8/src/musig2.zig#L1036-L1057"
  - pin: "PIN-EXT-ext-schnorr448"
    path: "src/bip32.zig"
    blob: "bfcd69fb196ceb55f14233c88dd82f4f694b7b3f"
    lines: "127-151"
    symbol: "deriveChildSecret"
    permalink: "https://github.com/BP-WG/schnorr448/blob/96710ea251eceb396934b4457f611421f7b0b9f8/src/bip32.zig#L127-L151"
links:
  - type: "about"
    target: "COD-ext-schnorr448-c-api"
    note: "AVR constant-time deviation via GNU libgcc __muldi3 and __muldi3_6 branches in freestanding libschnorr448.a."
  - type: "about"
    target: "IMP-ext-schnorr448"
    note: "BP-WG/schnorr448 implementation behavior on no-MUL and MUL-equipped AVR microcontrollers."
  - type: "cites"
    target: "FND-154934"
    note: "Prior BP-WG/schnorr448 RV32I __muldi3/__mulsi3 constant-time finding."
  - type: "cites"
    target: "FND-155112"
    note: "Prior BP-WG/schnorr448 Cortex-M0 libgcc __aeabi_lmul branching finding."
  - type: "cites"
    target: "FND-150413"
    note: "Prior AVR carry-branch libgcc helper timing precedent."
  - type: "cites"
    target: "FND-174049"
    note: "Prior AVR libgcc __muldi3 branching precedent on libsecp521r1."
  - type: "cites"
    target: "FND-174159"
    note: "Prior AVR libgcc __muldi3 timing precedent on libsecp521r1."
  - type: "cites"
    target: "FND-304411"
    note: "Prior BP-WG/schnorr448 RV64I __muldi3 branching finding."
targets: ["COD-ext-schnorr448-c-api", "IMP-ext-schnorr448"]
finding_type: "impl-bug"
claim: "In BP-WG/schnorr448 at commit 96710ea251eceb396934b4457f611421f7b0b9f8 (submodule deps/decaf448.zig at commit af7a0c50c7006fb14a4b2c826fffaf4b6a1127c7, src/field.zig blob cb7c282c, src/scalar.zig blob 9be84dfe, src/decaf448.zig blob 206aebe1), official Zig 0.17.1 AVR builds (-target avr-freestanding-none -mcpu=atmega103, avr31 multilib with 128 KB flash / 4 KB SRAM where ReleaseSmall .text = 121,257 B fits below 128 KB) lower widening 32x32->64 limb products to external call __muldi3 sites: 129 total in ReleaseFast, 116 in ReleaseSafe, and 23 in ReleaseSmall. Auditing register placement against GNU avr-gcc 7.3.0 libgcc.a <__muldi3> (shared shift-and-add loop across no-MUL multilibs avr2/avr3/avr31 and movw-prologue avr25/avr35), which branches exclusively on bits of multiplier r17..r10 (brcc skipping 9 single-cycle instructions: 2 cycles taken vs 10 cycles fallthrough = 8 cycles per secret set bit; max 32 x 8 = 256 cycles per zero-extended u32 limb call, and 14 x 8 = 112 cycles per secret bit of x across Scalar.mul), isolates exactly 44 secret-r17..r10 call sites in ReleaseFast (field.Fe.mul 24, field.Fe.sq 6, scalar.Scalar.mul 14 where r10..r13 holds secret other = x/k2 in e.mul(x) at src/schnorr.zig:96, parsed.b.mul(k2) at src/musig2.zig:1042, and ea.mul(x) at src/musig2.zig:1049), 31 in ReleaseSafe (field.mul8 8, field.Fe.sq 9, scalar.Scalar.mul 14), and 3 in ReleaseSmall (field.mul8 1, field.sq8 2; ReleaseSmall Scalar.mul instead places public self in r10..r13 and secret other in r18..r21), while excluding 85 public-constant r17..r10 sites in RF/RSafe (Element.encode 32, Element.add 16, Element.decode 16, reduce28Limbs 21). Secondarily, on MUL-equipped AVR targets (flash-viable atmega2560/avr6 with 256 KB flash and ReleaseSmall .text = 109,901 B, sharing byte-identical libgcc <__muldi3> with avr5), GNU libgcc <__muldi3> calls <__muldi3_6> twice (0x56, 0x70), whose brcc .+0 -> +0x10 skipping adiw r30, 1 (2 vs 3 cycles = 1-cycle carry branch) depends on both operands and fires at 0x70 on 24.92% of uniform u32*u32 products, 23.72% of weighted 14x14 Scalar.mul limb products, 1.58% of u28*u28 products, and 2.08% of weighted Karatsuba Fe.mul limb products across all three optimization modes. Signing paths reach these sites via schnorr448_sign (src/schnorr.zig:75,93,96), musig2.raw.partialSignConsume (src/musig2.zig:1037,1042,1049), and bip32.deriveChildSecret (src/bip32.zig:138,142). Although README.md:806-807 illustrates Cortex-M4 and README.md:796,852 cautions that constant-time assurance depends on build, compiler, and hardware, include/schnorr448.h:194 states an unqualified constant-time contract and README.md:10-16 targets bare-metal Zig 0.17.1 builds without rejecting AVR."
claimed_severity: "low"
severity_argument: "Fits the low row of policy/severity.yaml: concrete constant-time deviation across both no-MUL AVR (atmega103/avr31, 44 RF / 31 RSafe / 3 RSmall secret-r17..r10 call sites into libgcc __muldi3 with an 8-cycle-per-bit brcc delta and up to 256-cycle spread per zero-extended limb multiply) and MUL-equipped AVR (avr5/avr6 libgcc __muldi3_6 1-cycle carry branch at 0x70 firing on 23.72% of weighted 14x14 Scalar.mul limb products and 2.08% of weighted Karatsuba Fe.mul products across all three modes). Bounded to low because 8-bit AVR is a niche target outside README.md:806-807's Cortex-M4 example, README.md:796,852 explicitly notes compiler/target dependence, and verification is static Zig 0.17.1 compilation plus avr-objdump disassembly without a simavr dynamic trace."
assumptions:
  - "BP-WG/schnorr448 is compiled with Zig 0.17.1 for avr-freestanding-none targeting either a flash-viable no-MUL AVR core such as atmega103 (avr31, 128 KB flash / 4 KB SRAM; ReleaseSmall .text = 121,257 B) or a flash-viable MUL-equipped AVR core such as atmega2560 (avr6, 256 KB flash; ReleaseSmall .text = 109,901 B, sharing byte-identical libgcc __muldi3 with avr5)."
  - "External __muldi3 symbols emitted by Zig 0.17.1 are resolved at link time against standard GNU avr-gcc libgcc.a (verified in Ubuntu avr-gcc 7.3.0 multilibs avr2, avr25, avr3, avr31, avr35, avr5, and avr6)."
  - "No simavr dynamic execution or hardware oscilloscope capture was run; cycle deltas are derived directly from avr-objdump disassembly and the official AVR Instruction Set Manual."
evidence: "Compiled BP-WG/schnorr448@96710ea2 with official Zig 0.17.1 for avr-freestanding-none -mcpu=atmega103 (avr31) and -mcpu=atmega2560 (avr6) across ReleaseFast, ReleaseSafe, and ReleaseSmall (avr-size confirms atmega103 ReleaseSmall .text = 121,257 B < 128 KB and atmega2560 ReleaseSmall .text = 109,901 B < 256 KB); audited r17..r10 operand placement isolating 44 RF / 31 RSafe / 3 RSmall secret sites (excluding 85 public-constant sites in RF/RSafe); disassembled avr-gcc 7.3.0 libgcc.a across avr2/avr3/avr31 and movw-prologue avr25/avr35 (<__muldi3> brcc skipping 9 insns = 8 cyc/bit, max 256 cyc for zero-extended u32) and avr5/avr6 (<__muldi3> calling <__muldi3_6> at 0x56, 0x70 with brcc skipping adiw r30, 1 = 1 cyc delta; 0% carry at 0x56, 24.92% uniform u32*u32 / 23.72% weighted Scalar.mul / 1.58% u28*u28 / 2.08% weighted Karatsuba Fe.mul at 0x70). See evidence/avr_zig_muldi3_libgcc_branch.md."
evidence_receipts:
  - claim: "Official Zig 0.17.1 atmega103 builds emit 129 RF / 116 RSafe / 23 RSmall __muldi3 calls (RSmall .text = 121,257 B < 128 KB; atmega2560 RSmall .text = 109,901 B < 256 KB), with 44 RF, 31 RSafe, and 3 RSmall secret-r17..r10 sites."
    pin_index: 3
    method: "runner"
    result: "supports"
    limitations: "Verified directly from Zig 0.17.1 zig build-lib assembly, avr-nm, and avr-size output; ReleaseSmall Scalar.mul puts public self in r10..r13 and 85 RF/RSafe public-constant sites are excluded; no simavr run."
  - claim: "GNU avr-gcc 7.3.0 libgcc.a <__muldi3> on avr2/avr3/avr31 and movw-prologue avr25/avr35 branches on r17..r10 via brcc skipping 9 insns (8 cyc/bit), while avr5/avr6 calls <__muldi3_6> at 0x56 and 0x70 with brcc skipping adiw r30, 1 (1 cyc)."
    pin_index: 4
    method: "runner"
    result: "supports"
    limitations: "Verified directly via avr-objdump -dr on system avr-gcc 7.3.0 multilib libgcc.a archives; cycle counts taken from the AVR Instruction Set Manual rather than simavr execution."
  - claim: "Zero-extended u32 limbs in r17..r10 give a max 256-cycle spread per no-MUL call (112 cyc/bit of x in RF/RSafe Scalar.mul); avr5/avr6 __muldi3_6 carry branch at 0x70 fires on 23.72% of Scalar.mul and 2.08% of Karatsuba Fe.mul limb products."
    pin_index: 0
    method: "derivation"
    result: "supports"
    limitations: "Cycle spreads and carry-branch trigger rates (N=200,000 uniform / N=20,000 full-operation Monte Carlo) are analytically and numerically derived from disassembled libgcc instructions; no physical AVR timing trace."
finder_confidence: 0.95
prior_art: "Extends BP-WG/schnorr448 software-multiply CT findings FND-154934 (RV32I), FND-155112 (Cortex-M0), and FND-304411 (RV64I) and libsecp521r1 AVR precedents FND-174049 and FND-174159 to Zig 0.17.1 AVR builds of BP-WG/schnorr448, separating exact secret-r17..r10 sites (44 RF / 31 RSafe / 3 RSmall) from 85 public-constant sites, bounding the zero-extended limb spread to 256 cycles on flash-viable atmega103 (avr31), and adding the MUL-equipped avr5/avr6 <__muldi3_6> carry-branch mechanism (paralleling FND-150413)."
---

## What the text says

In `include/schnorr448.h` (lines 194–208), `schnorr448_sign` promises constant-time execution with respect to the secret key, auxiliary randomness, and internal nonce. In `README.md` (lines 10–16), the Zig 0.17.1 static library targets bare-metal embedded systems, while `README.md` (lines 796, 806–807, and 852) illustrates Cortex-M4 and cautions that constant-time assurance depends on the build, compiler, and hardware.

## The issue

In the `BP-WG/schnorr448` Zig static library, compiling with Zig 0.17.1 for an 8-bit AVR microcontroller without a hardware multiplier (`atmega103`, where the `ReleaseSmall` archive code size is 121,257 bytes and fits inside 128 kilobytes of flash) lowers widening 32-by-32-to-64-bit limb products to external `__muldi3` calls. GNU `libgcc` resolves `__muldi3` to a shift-and-add loop that branches on each bit of operand `r17..r10` with an 8-cycle penalty per set bit, and 44 sites in `ReleaseFast`, 31 in `ReleaseSafe`, and 3 in `ReleaseSmall` place secret field or scalar limbs directly in `r17..r10`. On multiplier-equipped AVR cores (`atmega2560`, where `ReleaseSmall` is 109,901 bytes in 256 kilobytes of flash), `libgcc` `__muldi3` also calls `__muldi3_6` twice with a 1-cycle carry branch depending on both operands.

## Does it matter

Yes. On multiplier-less AVR targets, each secret limb multiply varies by up to 256 cycles (112 cycles per bit of secret key `x` in `Scalar.mul`), directly leaking Hamming weights during signing and key derivation. Even multiplier-equipped AVR cores incur operand-dependent carry branches across every build mode.

## What would fix it

Reject AVR targets in `build.zig` or provide a branchless fixed-time 32-by-32-to-64-bit multiply helper without calling `__muldi3`, and verify in continuous integration that `nm -u libschnorr448.a` exports no `__muldi3` reference.

## Words I introduce

- **avr31 / avr5 / avr6**: GNU AVR multilib architecture families distinguishing multiplier-less cores (`avr2`, `avr25`, `avr3`, `avr31` such as `atmega103`, `avr35`) from hardware-multiplier cores (`avr5`, `avr6` such as `atmega2560`).

---

## Detailed Analysis

### 1. Target Viability and Contract Caveats

`include/schnorr448.h` (lines 194–208) states an unqualified constant-time guarantee for `schnorr448_sign` with respect to `sk`, `aux_rand`, and `k`, and `README.md` (lines 10–16) targets bare-metal embedded systems compiled with Zig 0.17.1. Two caveats in `README.md` properly temper severity:
- `README.md` lines 806–807 scope the illustrated freestanding embedded build command to ARM Cortex-M4 (`zig build -Dtarget=thumb-freestanding-none -Dcpu=cortex_m4 -Doptimize=ReleaseSmall`).
- `README.md` lines 796 and 852 note that source-level constant-time code is necessary but not sufficient and that assurance depends on the exact build, compiler, and hardware.

For concrete flash-viability on no-MUL AVR, we select **`atmega103` (`avr31`, 128 KB flash / 4 KB SRAM)** rather than smaller 8 KB parts like `attiny85` (which cannot link a >100 KB archive). Running `avr-size -t` on the Zig 0.17.1 `atmega103` `ReleaseSmall` archive yields **`.text = 121,257` bytes (`0x1d9a9`, `data = 0`, `bss = 0`)**, fitting strictly inside ATmega103's 128 KB (`131,072` B) flash. Similarly, on flash-viable MUL-equipped **`atmega2560` (`avr6`, 256 KB flash)**, `ReleaseSmall` yields **`.text = 109,901` bytes (`0x1ad4d`)**, fitting well under 256 KB (`262,144` B).

### 2. Exact Secret `r17..r10` Call-Site Split on No-MUL AVR (`atmega103`)

Compiling `BP-WG/schnorr448` (`96710ea251eceb396934b4457f611421f7b0b9f8`, submodule `deps/decaf448.zig` at `af7a0c50c7006fb14a4b2c826fffaf4b6a1127c7`: `src/field.zig` blob `cb7c282c`, `src/scalar.zig` blob `9be84dfe`, `src/decaf448.zig` blob `206aebe1`) with official Zig 0.17.1 for `avr-freestanding-none -mcpu=atmega103` emits external `call __muldi3` across all three release modes (`avr-nm -u` confirms undefined `__muldi3` in every archive).

In AVR's calling convention for `__muldi3(u64 a, u64 b)`, `a` is passed in `r25:r18` and `b` is passed in `r17:r10`. Because `avr31/libgcc.a <__muldi3>` branches **exclusively on the bits of `r17..r10`**, we audited every call site to separate **secret `r17..r10`** sites from **public-constant `r17..r10`** sites:

| Build Mode (`atmega103`) | Total `call __muldi3` | Secret `r17..r10` Sites | Excluded Public/Constant `r17..r10` Sites |
|---|---:|---:|---|
| **`ReleaseFast`** | `129` | **44** (`field.Fe.mul` 24, `field.Fe.sq` 6, `scalar.Scalar.mul` 14) | **85** (`decaf448.Element.encode` 32, `decaf448.Element.add` 16, `decaf448.Element.decode` 16, `scalar.reduce28Limbs` 21) |
| **`ReleaseSafe`** | `116` | **31** (`field.mul8` 8, `field.Fe.sq` 9, `scalar.Scalar.mul` 14) | **85** (`decaf448.Element.encode` 32, `decaf448.Element.add` 16, `decaf448.Element.decode` 16, `scalar.reduce28Limbs` 21) |
| **`ReleaseSmall`** | `23` | **3** (`field.mul8` 1, `field.sq8` 2) | **20** (`field.Fe.mulSmall` 16, `scalar.reduce28Limbs` 3, `scalar.Scalar.mul` 1) |

Critical operand-placement details verified in `atmega103_{ReleaseFast,ReleaseSafe,ReleaseSmall}.s`:
- In **`ReleaseFast` and `ReleaseSafe` `scalar.Scalar.mul` (14 sites)**, AVR ABI passes `sret` in `r25:r24`, `self` in `r23:r22`, and `other` in `r21:r20`. The prologue copies `other` (`r21:r20`) via `Z` (`r31:r30`) to frame slots `Y+55..58` (and adjacent limb slots), which are loaded directly into `r10..r13` before `call __muldi3` with `r14..r17 = 0` (`u32 -> u64` zero-extension). Thus `r10..r13` holds the **secret** scalar `x` or `k2` in `e.mul(x)` (`src/schnorr.zig:96`), `parsed.b.mul(k2)` (`src/musig2.zig:1042`), and `ea.mul(x)` (`src/musig2.zig:1049`).
- In **`ReleaseSmall` `scalar.Scalar.mul` (1 looped site)**, LLVM reverses operand placement: `other` (`Y+5..6` via `r5:r4` into `Z`) is loaded into `r18..r21` (`ld r18, Z`..`ldd r21, Z+3`), while `self` (public `e`/`b`/`ea`) stays in `r10..r13`. Therefore `ReleaseSmall`'s secret-`r17..r10` sites are strictly the 3 looped field sites (`field.mul8` 1, `field.sq8` 2), invoked thousands of times per `Element.scalarMulBase`.
- The 85 `ReleaseFast`/`ReleaseSafe` sites in `Element.encode` (32), `Element.add` (16), `Element.decode` (16), and `scalar.reduce28Limbs` (21) place public curve or reduction constants (`-d`, `c_limbs`) in `r17..r10` and are excluded from the secret no-MUL count.

### 3. No-MUL `libgcc.a <__muldi3>` Disassembly and Cycle Spread (`avr31`)

Disassembling Ubuntu GNU `avr-gcc 7.3.0` `libgcc.a <__muldi3>` across all five no-MUL multilibs shows two prologue/epilogue variants sharing the **exact same 64-iteration bit-branching shift-and-add loop**:
- `avr2`, `avr3`, and `avr31` are byte-identical (8-bit `mov` prologue/epilogue; loop at `0x18..0x4e`, `brcc` at `0x28 -> 0x3c`).
- `avr25` and `avr35` are byte-identical to each other (16-bit `movw` prologue/epilogue; identical shift-and-add loop at `0x12..0x48`, `brcc` at `0x22 -> 0x36`).

`avr31/libgcc.a <__muldi3>` loop excerpt:

```asm
00000000 <__muldi3>:
  18: lsr   r17              ; shift 64-bit r17:r10 right by 1 bit into Carry C
  1a: ror   r16
  ...
  26: ror   r10
  28: brcc  .+0              ; R_AVR_7_PCREL -> .text.libgcc.mul+0x3c (SECRET BIT BRANCH)
  2a: ori   r17, 0x80        ; 1 cyc (skipped when bit == 0)
  2c: add   r26, r18         ; 1 cyc (skipped when bit == 0)
  2e: adc   r27, r19         ; 1 cyc (skipped when bit == 0)
  30: adc   r28, r20         ; 1 cyc (skipped when bit == 0)
  32: adc   r29, r21         ; 1 cyc (skipped when bit == 0)
  34: adc   r30, r22         ; 1 cyc (skipped when bit == 0)
  36: adc   r31, r23         ; 1 cyc (skipped when bit == 0)
  38: adc   r0,  r24         ; 1 cyc (skipped when bit == 0)
  3a: adc   r1,  r25         ; 1 cyc (skipped when bit == 0)
  3c: add   r18, r18         ; shift multiplicand r25:r18 left by 1
  ...
  4c: dec   r9               ; fixed 64 iterations
  4e: brne  .+0              ; R_AVR_7_PCREL -> .text.libgcc.mul+0x18
```

Per the AVR Instruction Set Manual:
- **Secret bit = 0 (`brcc` taken):** **2 cycles** (jumps to `0x3c`, skipping `0x2a..0x3a`).
- **Secret bit = 1 (`brcc` fallthrough):** 1 cycle (`brcc` not taken) + 9 x 1 cycle (`ori` + `add` + 7 `adc`) = **10 cycles**.
- **Exact cycle delta:** **8 CPU cycles per set bit of `r17..r10`**.
- **Exact maximum spread per limb call:** Because every widening limb product zero-extends `u32 -> u64` (`r17..r14 = 0`), only the lower 32 bits of `r17..r10` can be non-zero, giving a maximum spread of **`32 x 8 = 256` cycles per call** (not 512). Across `ReleaseFast`/`ReleaseSafe` `scalar.Scalar.mul` (`e.mul(x)`), each secret limb of `x` is multiplied across 14 iterations of `self`, yielding **`14 x 8 = 112` cycles per secret bit of `x`**.

### 4. Secondary Defect on MUL-Equipped AVR (`avr5` / `avr6`): `<__muldi3_6>` Carry Branch

Even on hardware-multiplier AVR cores (`atmega2560` / `avr6`, which shares byte-identical `libgcc.a <__muldi3>` with `avr5`), Zig 0.17.1 still emits identical `call __muldi3` counts (`129 RF`, `116 RSafe`, `23 RSmall`), and GNU `libgcc.a <__muldi3>` is **not branchless**: it calls `<__muldi3_6>` twice (`0x56` and `0x70`), which contains a carry-propagation branch depending on **both** input operands (paralleling `FND-150413`):

```asm
00000000 <__muldi3_6>:
   0: call  __umulhisi3
   4: add   r20, r22
   6: adc   r21, r23
   8: adc   r28, r24
   a: adc   r29, r25
   c: brcc  .+0              ; R_AVR_7_PCREL -> .text.libgcc.mul+0x10 (CARRY BRANCH)
   e: adiw  r30, 0x01        ; 2 cycles (skipped when C == 0)
  10: ret
```

- **No carry (`C == 0`, `brcc` taken):** **2 cycles**.
- **Carry (`C == 1`, `brcc` fallthrough):** 1 cycle (`brcc` not taken) + 2 cycles (`adiw r30, 1`) = **3 cycles** (**1-cycle delta**).
- For zero-extended `u32 * u32 -> u64` (`a = a1*2^16 + a0`, `b = b1*2^16 + b0`), the first call at `0x56` computes `hi16(a0*b0) + a0*b1 <= 2^32 - 2^16 - 1 < 2^32`, so its carry rate is algebraically **`0.000%`**.
- The second call at `0x70` accumulates `a1 * b0` onto the 32-bit partial sum `w32 = (hi16(a0*b0) + a0*b1 + (lo16(a1*b1) << 16)) mod 2^32`, so its carry condition `w32 + a1 * b0 >= 2^32` depends on **both** operands (affecting `reduce28Limbs` and `ReleaseSmall` `Scalar.mul` as well). Exact Monte Carlo evaluation (`N = 200,000` per operand pair; `N = 20,000` full-operation weighted trials) confirms:
  - Uniform `u32 * u32`: **`24.92%`** (analytical `E[a1*b0]/2^32 = 25.0%`).
  - Weighted `Scalar.mul` 14x14 (`13 x u32 + 1 x u30` limbs): **`23.72%`** (analytical `(13*25% + 1*6.25%)/14 = 23.66%`).
  - Pure `u28 * u28` field limbs: **`1.58%`** (analytical `1/64 = 1.5625%`).
  - Weighted Karatsuba `Fe.mul` (`128` `u28*u28` + `64` `(u28+u28)*(u28+u28)`): **`2.08%`** (analytical `(2/3)/64 + (1/3)/32 = 2.083%`), and `sq8` off-diagonal `u29 * u28`: **`3.16%`**.

### 5. Call-Graph Reachability and Honest Limitations

Verified call-graph reachability from `BP-WG/schnorr448` C API entry points:
- `c_api.schnorr448_sign` (`src/c_api.zig:266-284` -> `src/schnorr.zig:70-105`) calls `Element.scalarMulBase(x)` (`L75`), `Element.scalarMulBase(k)` (`L93`), and `e.mul(x)` (`L96`).
- `musig2.raw.partialSignConsume` (`src/musig2.zig:1036-1057`) calls `elemScalarMulBaseEncode(&pk, &x)` (`L1037`), `parsed.b.mul(k2)` (`L1042`), and `ea.mul(x)` (`L1049`).
- `bip32.deriveChildSecret` (`src/bip32.zig:127-151`, reached via `c_api.schnorr448_bip32_derive_xprv`) calls `decaf448.derivePublicKey(parent.seckey)` (`L138`) and `hash.expandHmacToScalar` (`L142`).

**Limitation:** No `simavr` dynamic simulation or physical AVR hardware timing capture was run; all counts, archive sizes, operand placements, and cycle deltas come from direct official Zig 0.17.1 compilation, `avr-size`, `avr-nm`, `avr-objdump -dr` of system GNU `avr-gcc 7.3.0` `libgcc.a`, the AVR Instruction Set Manual, and instruction-model Monte Carlo simulation.

See `evidence/avr_zig_muldi3_libgcc_branch.md` for full build commands, assembly excerpts, `libgcc.a` disassemblies, and the carry-probability script.
