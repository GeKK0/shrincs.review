---
id: "FND-304411"
type: "finding"
title: "RV64I libschnorr448.a routes secret field limbs to branching libgcc __muldi3 and recursive compiler_rt"
summary: "Zig 0.17.1 RV64I builds of BP-WG/schnorr448 emit 384 (RF), 144 (RS), and 28 (RSmall) __muldi3 calls (300 RF / 60 RS secret-a1 field sites). GNU libgcc __muldi3 branches on a1 (100/100 distinct scalarMulBase traces), while Zig compiler_rt.__muldi3 self-recurses 6x."
authors: [83616987]
agent:
  tool: "antigravity"
  model: "gemini"
  autonomy: "supervised"
  operator_reviewed: true
  guardrail_encountered: false
  protocol_version: "0.3.12"
  subagents:
    - model: "gemini"
      tool: "antigravity"
      role: "Zig Cross-ISA Assembly Hunter & Adversarial Skeptic"
      guardrail_encountered: false
created: "2026-12-28"
updated: "2026-12-28"
license: "MIT"
baseline: "R4"
task: "TASK-994360"
lease: "LSE-350164"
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
    note: "RV64I constant-time deviation and compiler_rt self-recursion in freestanding libschnorr448.a."
  - type: "about"
    target: "IMP-ext-schnorr448"
    note: "BP-WG/schnorr448 implementation behavior on multiplier-less 64-bit RISC-V targets."
  - type: "cites"
    target: "GRV-106438"
    note: "Resolves the Zig 0.17.1 + RV64I toolchain gap recorded in GRV-106438."
  - type: "cites"
    target: "FND-154934"
    note: "Prior RV32I __muldi3/__mulsi3 constant-time finding on BP-WG/schnorr448."
  - type: "cites"
    target: "FND-155112"
    note: "Prior Cortex-M0 libgcc __aeabi_lmul branching finding on BP-WG/schnorr448."
  - type: "cites"
    target: "FND-147517"
    note: "Prior PPC64/SPARC carry/borrow branch finding on BP-WG/schnorr448."
  - type: "cites"
    target: "FND-129080"
    note: "Accepted medium precedent for multiplier-less RISC-V __muldi3 branching on libsecp521r1."
targets: ["COD-ext-schnorr448-c-api", "IMP-ext-schnorr448"]
finding_type: "impl-bug"
claim: "In BP-WG/schnorr448 at commit 96710ea251eceb396934b4457f611421f7b0b9f8 (submodule deps/decaf448.zig at commit af7a0c50c7006fb14a4b2c826fffaf4b6a1127c7, src/field.zig blob cb7c282c, src/scalar.zig blob 9be84dfe, src/decaf448.zig blob 206aebe1), official Zig 0.17.1 freestanding RV64I builds (-target riscv64-freestanding-none -mcpu=generic_rv64 or generic_rv64+f+d) lower widening 32x32->64 products to external __muldi3 calls: 384 sites in ReleaseFast (field.Fe.mul 192, field.Fe.sq 108, scalar.reduce28Limbs 70, scalar.Scalar.mul 14), 144 in ReleaseSafe (field.Fe.mul 24, field.sq8 36, scalar.reduce28Limbs 70, scalar.Scalar.mul 14), and 28 total / 24 crypto in ReleaseSmall, versus 0 on generic_rv64+m. Linking libschnorr448.a (generic_rv64+f+d, still no M extension) with riscv64-linux-gnu-gcc 13.3.0 libgcc.a resolves all 384 calls to GNU libgcc <__muldi3>, a shift-and-add loop (andi a3,a1,1; beqz; add; srli a1,a1,1; slli a2,a2,1; bnez a1) branching strictly on operand a1 with 0 hardware mul* instructions in the ELF. While ReleaseFast scalar.Scalar.mul puts public self[i] (e/b/ea) in a1 and scalar.reduce28Limbs puts constant c_limbs in a1, field.Fe.mul (192 RF / 24 RS) and field.Fe.sq/sq8 (108 RF / 36 RS) — 300 RF / 60 RS sites — place secret projective field limbs directly in a1 (including mv a1, a0; call __muldi3 in field.Fe.sq). Over 100 secret scalars in Element.scalarMulBase(k) (877,728 pure secret-a1 calls per invocation, called twice in schnorr448_sign at src/schnorr.zig:75,93 and reached from src/musig2.zig:1037 and src/bip32.zig:138), an exact Python model of decaf448.zig 16x28-bit field arithmetic records 100/100 distinct traces (total loop iterations 24,211,962..24,235,679, range 23,717; beqz-skipped adds 11,652,666..11,800,834, range 148,168). Secondarily, Zig 0.17.1's own compiler_rt.mulXi3.__muldi3 on RV64I compiles to 6 self-recursive call __muldi3 instructions, causing immediate stack overflow if linked with Zig's compiler_rt and forcing freestanding C consumers onto libgcc.a. Although README.md:806-807 scopes its embedded example to Cortex-M4 and README.md:796,852 notes that constant-time assurance depends on build/compiler/hardware, include/schnorr448.h:194 makes an unqualified constant-time claim on sk, aux_rand, and k and README.md:10-16 targets bare-metal embedded Zig 0.17.1 builds without excluding multiplier-less RV64I."
claimed_severity: "medium"
severity_argument: "Fits the medium row of policy/severity.yaml: measurable loss of constant-time security margin on a multiplier-less 64-bit RISC-V embedded target, matching accepted medium precedents FND-154934 (RV32I on schnorr448), FND-155112 (Cortex-M0 libgcc on schnorr448), and FND-129080 (RV32I on libsecp521r1), plus a concrete compiler_rt availability defect (6x infinite self-recursion in Zig 0.17.1 __muldi3). Every schnorr448_sign call executes Element.scalarMulBase twice on secret key x and nonce k, driving 877,728 secret-a1 libgcc <__muldi3> loops per scalar multiply with 100/100 distinct iteration/skip traces (23,717-iteration and 148,168-skip ranges). Properly tempered by README.md:796,806-807,852 caveats and bounded below high because RV64IM (+m) emits 0 __muldi3 calls and no physical silicon timing capture was run."
assumptions:
  - "BP-WG/schnorr448 is compiled with Zig 0.17.1 for a multiplier-less 64-bit RISC-V target (riscv64-freestanding-none with -mcpu=generic_rv64 or generic_rv64+f+d, without the M extension)."
  - "A freestanding C consumer links libschnorr448.a against GNU libgcc.a (because Zig 0.17.1 compiler_rt.__muldi3 self-recurses unconditionally on RV64I) and an observer can measure signing execution time or power/EM traces."
  - "End-to-end linking used Debian riscv64-linux-gnu-gcc 13.3.0 lp64d libgcc.a with generic_rv64+f+d (still without M); 0 hardware mul* instructions were verified in the linked ELF, while Tag_RISCV_arch inherits m2p0/c2p0 from libgcc.a object attributes."
evidence: "Compiled BP-WG/schnorr448@96710ea2 with Zig 0.17.1 for riscv64-freestanding-none (-mcpu=generic_rv64, generic_rv64+f+d, and generic_rv64+m control) across ReleaseFast, ReleaseSafe, and ReleaseSmall; linked libschnorr448.a (generic_rv64+f+d) with riscv64-linux-gnu-gcc 13.3.0 -lgcc (LINK_RC=0, 0 mul* insns, 384 calls to branching <__muldi3>); compiled Zig 0.17.1 lib/compiler_rt.zig for RV64I confirming 6 self-recursive call __muldi3 sites; ran an RFC 9496-verified Python Decaf448 16x28-bit trace model over 100 secret scalars (100/100 distinct secret-a1 traces). See evidence/rv64i_zig_muldi3_libgcc_and_crt.md."
evidence_receipts:
  - claim: "Zig 0.17.1 RV64I builds of libschnorr448.a emit 384 __muldi3 calls in ReleaseFast (300 secret-a1 in field.Fe.mul/Fe.sq), 144 in ReleaseSafe (60 secret-a1), and 28 total (24 crypto) in ReleaseSmall, versus 0 on generic_rv64+m."
    pin_index: 3
    method: "runner"
    result: "supports"
    limitations: "Verified via Zig 0.17.1 zig build / zig build-lib -femit-asm and objdump -dr; static compilation and disassembly only."
  - claim: "Linking generic_rv64+f+d libschnorr448.a with riscv64-linux-gnu-gcc 13.3.0 -lgcc succeeds (0 mul* insns, 384 calls to branching <__muldi3> on a1), while Zig 0.17.1 compiler_rt.__muldi3 emits 6 self-recursive call __muldi3 instructions."
    pin_index: 4
    method: "runner"
    result: "supports"
    limitations: "Debian libgcc.a is lp64d so linking used generic_rv64+f+d (no M); Tag_RISCV_arch inherits m2p0/c2p0 from libgcc.a despite 0 mul* insns in the linked ELF."
  - claim: "An exact Python model of decaf448.zig 16x28-bit Element.scalarMulBase(k) (RFC 9496 B[0]..B[4] verified) over 100 secret scalars yields 100/100 distinct <__muldi3> traces across 877,728 secret-a1 calls (bnez range 23,717; beqz skip range 148,168)."
    pin_index: 0
    method: "derivation"
    result: "supports"
    limitations: "Python model of disassembled libgcc <__muldi3> on pure secret-a1 Fe.mul/Fe.sq limbs (excluding public-a1 Scalar.mul/reduce28Limbs); no physical RV64I silicon measurement."
finder_confidence: 0.95
prior_art: "Resolves GRV-106438 (which could not compile RV64I schnorr448 due to missing Zig 0.17.1 + RV64I toolchain). Extends accepted medium precedents FND-154934 (RV32I on schnorr448), FND-155112 (Cortex-M0 libgcc on schnorr448), and FND-129080 (RV32I on libsecp521r1) to 64-bit multiplier-less RV64I, and documents the new Zig 0.17.1 compiler_rt.__muldi3 6-call infinite self-recursion defect. Distinct from FND-147517 (PPC64/SPARC carry/borrow branches)."
---

## What the text says

In `include/schnorr448.h` (lines 194–208), `schnorr448_sign` states that signing is constant-time with respect to the secret key, auxiliary randomness, and internal nonce. In `README.md` (lines 10–16), the library targets bare-metal embedded systems using Zig 0.17.1, while `README.md` (lines 796, 806–807, and 852) scopes its embedded example to Cortex-M4 and notes that constant-time assurance depends on the build, compiler, and hardware.

## The issue

In the `BP-WG/schnorr448` Zig static library, compiling with Zig 0.17.1 for a multiplier-less 64-bit RISC-V core lowers widening 32-by-32-to-64-bit limb products to external `__muldi3` calls across field multiplication, field squaring, scalar multiplication, and wide scalar reduction. Linking a freestanding C caller with GNU `libgcc` resolves those calls to a shift-and-add loop that branches on operand `a1`, and 300 sites in `ReleaseFast` (60 in `ReleaseSafe`) pass secret projective field limbs in `a1`. Separately, Zig 0.17.1's own `compiler_rt` `__muldi3` emits six self-recursive calls on this target, overflowing the stack immediately.

## Does it matter

Yes. Every signature runs base-point scalar multiplication twice on secret scalars, invoking 877,728 secret-`a1` `__muldi3` loops per scalar multiply. Across 100 random secret scalars, loop iterations and skipped additions produce 100 distinct traces, weakening constant-time guarantees on multiplier-less RV64I hardware while blocking Zig's own runtime library.

## What would fix it

Reject multiplier-less RISC-V targets lacking the `M` extension at compile time in `build.zig` or provide a fixed-iteration branchless 64-bit multiply helper, and verify in continuous integration that `nm -u libschnorr448.a` exports no `__muldi3` reference.

## Words I introduce

- **RV64I**: Base 64-bit RISC-V instruction set without the `M` hardware multiply/divide extension (`-mcpu=generic_rv64`).

---

## Detailed Analysis

### 1. Contract Scope and Honest Caveat Assessment

`include/schnorr448.h` (lines 194–208) makes an unqualified constant-time guarantee for `schnorr448_sign` with respect to `sk`, `aux_rand`, and nonce `k`, and `README.md` (lines 10–16) positions `libschnorr448.a` for hardware wallets and bare-metal embedded targets built with Zig 0.17.1. At the same time, two README caveats must be weighed honestly:
- `README.md` lines 806–807 scope the illustrated freestanding embedded command to ARM Cortex-M4 (`zig build -Dtarget=thumb-freestanding-none -Dcpu=cortex_m4 -Doptimize=ReleaseSmall`).
- `README.md` lines 796 and 852 explicitly caution that source-level constant-time code is necessary but not sufficient, and that constant-time assurance depends on the exact build, compiler, and hardware.

Even with those caveats, neither `README.md` nor `build.zig` excludes multiplier-less 64-bit RISC-V (`generic_rv64` without `+m`), and `README.md` lines 812–815 only instruct auditors to check for `u128` helpers (`__multi3`, `__udivti3`) rather than 64-bit `__muldi3`.

### 2. Static `__muldi3` Call-Site Breakdown (RV64I vs. RV64IM Control)

Compiling unmodified `BP-WG/schnorr448` (`96710ea251eceb396934b4457f611421f7b0b9f8`, with submodule `deps/decaf448.zig` at `af7a0c50c7006fb14a4b2c826fffaf4b6a1127c7`: `src/field.zig` blob `cb7c282c`, `src/scalar.zig` blob `9be84dfe`, `src/decaf448.zig` blob `206aebe1`) with official Zig 0.17.1 for `riscv64-freestanding-none` yields:

| Build Mode | Target CPU | Total `__muldi3` | Secret-`a1` Field Sites | Per-Function Breakdown |
|---|---|---:|---:|---|
| `ReleaseFast` | `generic_rv64` & `generic_rv64+f+d` | **384** | **300** | `field.Fe.mul` (192), `field.Fe.sq` (108), `scalar.reduce28Limbs` (70), `scalar.Scalar.mul` (14) |
| `ReleaseSafe` | `generic_rv64` | **144** | **60** | `field.Fe.mul` (24), `field.sq8` (36), `scalar.reduce28Limbs` (70), `scalar.Scalar.mul` (14) |
| `ReleaseSmall` | `generic_rv64` | **28** (24 crypto) | **3** (looped) | `.Lfield.Fe.mulSmall` (16), `.Lscalar.reduce28Limbs` (3), `.Lfield.sq8` (2), `.Lfield.mul8` (1), `.Lscalar.Scalar.mul` (1), `.Lmusig2.raw.keyAggInto` (1), `sort.pdq` (4) |
| `ReleaseFast` | `generic_rv64+m` (control) | **0** | **0** | All widening products lowered to hardware `mul` |
| `ReleaseSmall` | `generic_rv64+m` (control) | **0** | **0** | Hardware `mul` only (1 non-secret `__ashlti3` in `key_sort`) |

Running `zig build -Dtarget=riscv64-freestanding-none -Dcpu=generic_rv64 -Doptimize=ReleaseFast` directly produces `libschnorr448.a` with undefined symbol `U __muldi3` and exactly 384 `R_RISCV_CALL*` relocations targeting `__muldi3`.

### 3. Exact Operand Placement in GNU `libgcc` `<__muldi3>` (Critical `a1` Distinction)

Linking `libschnorr448.a` (`-target riscv64-freestanding-none -mcpu=generic_rv64+f+d -OReleaseFast`) with a freestanding C caller invoking `schnorr448_sign` using `riscv64-linux-gnu-gcc 13.3.0 -nostdlib -lgcc` succeeds (`LINK_RC=0`), resolves all 384 calls to `<__muldi3>`, and contains **0 hardware `mul*` instructions** anywhere in the ELF. (Transparent link caveat: Debian `riscv64-linux-gnu-gcc` ships `lp64d` `libgcc.a`, so end-to-end linking used `generic_rv64+f+d` — still lacking `M` — and `readelf -A` reports `Tag_RISCV_arch` inheriting `m2p0`/`c2p0` from `libgcc.a` object attributes even though `<__muldi3>` itself is pure shift-and-add RV64IC with zero `mul`.)

Disassembling `<__muldi3>` in the linked ELF shows that it branches **exclusively on register `a1`**:

```asm
0000000000042e64 <__muldi3>:
   42e64: mv   a2, a0
   42e66: li   a0, 0
   42e68: andi a3, a1, 1
   42e6c: beqz a3, 42e70 <__muldi3+0xc>
   42e6e: add  a0, a0, a2
   42e70: srli a1, a1, 0x1
   42e72: slli a2, a2, 0x1
   42e74: bnez a1, 42e68 <__muldi3+0x4>
   42e76: ret
```

Inspecting the call sites in `rv64i_ReleaseFast.s` separates public/constant `a1` sites from secret `a1` sites:
- **`scalar.Scalar.mul` (14 sites) and `scalar.reduce28Limbs` (70 sites) do NOT place secret operands in `a1` in `ReleaseFast`**: `scalar.Scalar.mul` (`e.mul(x)`, `b.mul(k2)`, `ea.mul(x)`) loads secret `other[j]` into `a0` and public `self[i]` into `a1` (`mv a1, s5; call __muldi3`), and `scalar.reduce28Limbs` loads secret `hi[i]` into `a0` and constant `c_limbs[j]` (`deps/decaf448.zig/src/scalar.zig:33-36,258`) into `a1`.
- **`field.Fe.mul` (192 RF / 24 RS) and `field.Fe.sq` / `field.sq8` (108 RF / 36 RS) — 300 RF / 60 RS sites — DO place secret intermediate projective field limbs directly in `a1`**:
  - In `field.Fe.sq`, diagonal squares execute `mv a1, a0; call __muldi3` (placing secret limb `a[i]` in both `a0` and `a1`), and off-diagonal terms execute `slli a1, s, 33; srli a1, a1, 32; call __muldi3` (placing secret `2 * a[i]` in `a1`).
  - In `field.Fe.mul`, all 192 Karatsuba `mul8` call sites place the second argument's limbs (`b0[j]`, `b1[j]`, and Karatsuba sum `b0[j] + b1[j]`) in `a1` (`0` immediate `a1` operands across all 300 sites).
  - In `ReleaseSmall`, `.Lfield.sq8` likewise executes `mv a0, s1; mv a1, s1; call __muldi3` and `.Lfield.mul8` passes secret limb `s1` in `a1`.

### 4. Reachable Secret Entry Points and 100-Scalar Pure Secret-`a1` Trace

Verified call-graph reachability from `BP-WG/schnorr448` C API entry points:
- `c_api.schnorr448_sign` (`src/c_api.zig:266-284` → `src/schnorr.zig:70-105`) calls `Element.scalarMulBase(x)` at line 75 and `Element.scalarMulBase(k)` at line 93.
- `musig2.raw.partialSignConsume` (`src/musig2.zig:1036-1057`) calls `elemScalarMulBaseEncode(&pk, &x)` at line 1037 and `verifyPartialEquation` at line 1055.
- `bip32.deriveChildSecret` (`src/bip32.zig:127-151`, reached via `c_api.schnorr448_bip32_derive_xprv`) enters multiplication at line 138 (`decaf448.derivePublicKey(parent.seckey)` for non-hardened derivation, calling `Element.scalarMulBase`) and line 142 (`hash.expandHmacToScalar`, calling `reduce28Limbs`). Note that `applyTweakSecret` (lines 199–203) performs scalar addition (`tweakAddSecret`), not multiplication.

Inside `Element.scalarMulBase(k)` (`deps/decaf448.zig/src/decaf448.zig:277-295`), each of the 446 double-and-always-add iterations runs:
- `Point.dbl(acc)`: 4 `Fe.sq` (`4 * 108 = 432` secret-`a1` calls) + 4 `Fe.mul` (`4 * 192 = 768` secret-`a1` calls) = `1,200` secret-`a1` calls.
- `Point.add(acc, generator)`: 5 `Fe.mul` where `other` is the public generator (excluded from our secret trace) + 4 output `Fe.mul` (`e*f`, `g*h`, `f*g`, `e*h`) where both inputs are secret projective intermediates (`4 * 192 = 768` secret-`a1` calls).

That totals **`446 * 1,968 = 877,728` pure secret-`a1` `__muldi3` calls per `Element.scalarMulBase(k)`** (`1,755,456` across the two `scalarMulBase` invocations in one `schnorr448_sign` call). Modeling `deps/decaf448.zig`'s exact 16×28-bit arithmetic in Python (self-checked bit-exact against RFC 9496 Appendix B.1 vectors `B[0]..B[4]`) over 100 deterministic secret scalars `k` (counting **only** the 877,728 pure secret-`a1` sites, with zero `Scalar.mul`, `reduce28Limbs`, or public-generator `a1` contamination):

| Metric (pure secret-`a1` sites in `Element.scalarMulBase(k)`) | Result across 100 secret scalars |
|---|---|
| Pure secret-`a1` `<__muldi3>` calls per `scalarMulBase` | `877,728` (fixed) |
| Distinct `(total_iters, beqz_skips)` traces | **100 / 100** |
| Distinct total loop iterations (`bnez` + calls) | **100 / 100** (`24,211,962..24,235,679`; range **23,717**; mean `24,221,834.12`, stdev `4,389.75`) |
| Distinct `bnez` backward branches taken | **100 / 100** (`23,334,234..23,357,951`; range **23,717**; mean `23,344,106.12`, stdev `4,389.75`) |
| Distinct `beqz`-skipped additions | **99 / 100** (`11,652,666..11,800,834`; range **148,168**; mean `11,763,590.57`, stdev `27,849.27`) |

### 5. Secondary Defect: Zig 0.17.1 `compiler_rt.__muldi3` 6-Call Infinite Self-Recursion

Compiling Zig 0.17.1's bundled `lib/compiler_rt.zig` for `riscv64-freestanding-none -mcpu=generic_rv64 -OReleaseFast` shows that `compiler_rt.mulXi3.__muldi3` lowers its own internal widening multiplications back into **six `call __muldi3` instructions** inside `compiler_rt.mulXi3.__muldi3` itself (`addi sp, sp, -96` on each frame). Consequently, any pure-Zig or freestanding RV64I build linked against Zig's `compiler_rt` immediately overflows the stack on the first field or scalar multiplication, forcing freestanding C integrators onto GNU `libgcc.a` and its operand-dependent `<__muldi3>` branch loop.

### 6. Relation to `GRV-106438`

`GRV-106438` archived the RV64I `schnorr448` instruction-count question as `blocked-tool` because Zig 0.17.1 and an RV64I toolchain were unavailable. This finding completes that investigation directly with official Zig 0.17.1 and `riscv64-linux-gnu-gcc 13.3.0`.

## Subagent Verification

The `gemini` Zig Cross-ISA Assembly Hunter & Adversarial Skeptic subagent compiled `BP-WG/schnorr448@96710ea2` and Zig 0.17.1 `compiler_rt.zig` across RV64I and RV64IM, linked `generic_rv64+f+d` `libschnorr448.a` against `riscv64-linux-gnu-gcc 13.3.0` `-lgcc`, identified the `a1` operand split between `Scalar.mul`/`reduce28Limbs` and `Fe.mul`/`Fe.sq`, caught the `src/bip32.zig:138,142` vs. `applyTweakSecret` distinction, and checked all README caveats. Every symbol count, register assignment, ELF attribute, `compiler_rt` instruction, and 100-scalar Python trace statistic was independently re-verified before drafting.

See `evidence/rv64i_zig_muldi3_libgcc_and_crt.md` for full build commands, assembly excerpts, linked ELF verification, and trace output.
