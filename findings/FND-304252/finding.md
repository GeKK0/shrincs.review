---
id: "FND-304252"
type: "finding"
title: "SPARCv7 builds of libschnorr448.a route secret limb products via __muldi3 to 6x external .umul calls"
summary: "Zig 0.17.1 SPARCv7 (-mcpu=v7) builds of BP-WG/schnorr448 emit 159 (RF), 215 crypto (RS), and 23 (RSmall) __muldi3 calls vs 0 on v8. Zig compiler_rt.__muldi3 splits limbs to 16 bits and calls external .umul 6x, triggering libgcc mul_shortway at 1/16 (6.25%) per half-limb."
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
task: "TASK-994339"
lease: "LSE-349975"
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
    note: "SPARCv7 __muldi3 -> 6x external .umul constant-time deviation in freestanding libschnorr448.a."
  - type: "about"
    target: "IMP-ext-schnorr448"
    note: "BP-WG/schnorr448 behavior on multiplier-less SPARCv7 embedded targets."
  - type: "cites"
    target: "FND-147517"
    note: "Prior BP-WG/schnorr448 SPARC/PPC64 carry/borrow branch finding (distinct from __muldi3/.umul)."
  - type: "cites"
    target: "FND-154934"
    note: "Prior BP-WG/schnorr448 RV32I software multiply helper finding."
  - type: "cites"
    target: "FND-191470"
    note: "Prior SPARC V7 libgcc .umul mul_shortway finding on libsecp521r1 25-bit field limbs (2^-13 rate)."
  - type: "cites"
    target: "FND-191575"
    note: "Prior SPARC V7 libgcc .umul mul_shortway finding on libsecp521r1 modinv32."
targets: ["COD-ext-schnorr448-c-api", "IMP-ext-schnorr448"]
finding_type: "impl-bug"
claim: "In BP-WG/schnorr448 at commit 96710ea251eceb396934b4457f611421f7b0b9f8 (submodule deps/decaf448.zig at commit af7a0c50c7006fb14a4b2c826fffaf4b6a1127c7, src/field.zig blob cb7c282c, src/scalar.zig blob 9be84dfe, src/decaf448.zig blob 206aebe1), official Zig 0.17.1 SPARCv7 freestanding builds (-target sparc-freestanding-none -mcpu=v7) lower widening 32x32->64 products in secret field, point, and scalar arithmetic to external __muldi3 calls: 159 sites in ReleaseFast (plus 38 direct .umul in non-secret sort/keyAgg indexing), 215 crypto sites (216 total, plus 7 direct .umul) in ReleaseSafe, and 23 sites (plus 6 direct .umul) in ReleaseSmall, versus 0 __muldi3 and 0 .umul calls on a SPARCv8 (-mcpu=v8) control build. Compiling Zig 0.17.1's bundled lib/compiler_rt.zig for sparc-freestanding-none -mcpu=v7 reveals that compiler_rt.mulXi3.__muldi3 splits each 32-bit input limb into 16-bit half-limbs (and %l1, 0xffff / srl %l1, 16) and emits exactly six unresolved external call .umul instructions (zero __mulsi3 calls and no .umul definition in compiler_rt). When linked downstream against GNU libgcc's SPARC V7 .umul (lb1spc.S: andncc %o4, 0xfff; be mul_shortway, branching between a 13-step short path and a 33-step path as reproduced in FND-191470 and FND-191575), the 16-bit half-limb split pairs every secret 16-bit low half-limb against a 12-bit upper half-limb (< 4096) on 28-bit field limbs, triggering mul_shortway with probability 4096/65536 = 1/16 = 6.25% per secret half-limb — 512x higher than FND-191470's 2^-13 rate on 25-bit limbs. Although README.md:806-807 scopes its embedded example to Cortex-M4 and README.md:796,852 notes that constant-time assurance depends on build/compiler/hardware, include/schnorr448.h:194 makes an unqualified constant-time claim on sk, aux_rand, and k and README.md:10-16 targets bare-metal embedded Zig 0.17.1 builds without excluding multiplier-less SPARCv7."
claimed_severity: "low"
severity_argument: "Fits the low row of policy/severity.yaml: concrete constant-time deviation in a documented bare-metal Zig 0.17.1 library (include/schnorr448.h:194; README.md:10-16) when targeting multiplier-less SPARCv7 (-mcpu=v7, e.g. ERC32/LEON3 without MUL), where Zig compiler_rt.__muldi3 splits limbs into 16-bit halves and makes 6 unresolved external .umul calls per product, raising GNU libgcc .umul mul_shortway trigger frequency to 1/16 (6.25%) per half-limb across secret signing paths (schnorr448_sign, musig2.raw.partialSignConsume, bip32.deriveChildSecret). Properly bounded to low because SPARCv7 is a niche target requiring explicit -mcpu=v7 (default sparc-freestanding uses v8 hardware umul), README.md:796,806-807,852 contains explicit compiler/target caveats, and no local SPARC cross-GCC or qemu-sparc runtime link was available to execute .umul directly."
assumptions:
  - "BP-WG/schnorr448 is compiled with Zig 0.17.1 for a multiplier-less 32-bit SPARCv7 target (-target sparc-freestanding-none -mcpu=v7, such as ERC32 or LEON3 without hardware MUL)."
  - "The unresolved external SPARC V7 ABI symbol .umul emitted by Zig 0.17.1 compiler_rt.__muldi3 is satisfied at final link time by standard GNU libgcc (libgcc/config/sparc/lb1spc.S), whose mul_shortway branch has been independently reproduced on qemu-sparc in FND-191470 and FND-191575."
  - "SPARC cross-GCC and qemu-sparc were not installed locally; BP-WG/schnorr448 and Zig 0.17.1 compiler_rt.__muldi3 were compiled and disassembled directly with Zig 0.17.1, while the .umul mul_shortway trigger rate and 100-scalar counts are derived analytically from the verified 16-bit half-limb split and upstream lb1spc.S."
evidence: "Compiled BP-WG/schnorr448@96710ea2 with official Zig 0.17.1 for sparc-freestanding-none -mcpu=v7 across ReleaseFast (159 __muldi3, 38 .umul), ReleaseSafe (215 crypto / 216 total __muldi3, 7 .umul), and ReleaseSmall (23 __muldi3, 6 .umul) vs -mcpu=v8 control (0 __muldi3, 0 .umul); compiled Zig 0.17.1 lib/compiler_rt.zig for sparc-freestanding-none -mcpu=v7 confirming compiler_rt.mulXi3.__muldi3 splits limbs via 0xffff mask / srl 16 and emits 6 unresolved call .umul instructions (0 __mulsi3 calls); derived exact 1/16 (6.25%) half-limb mul_shortway rate (512x above FND-191470's 2^-13) and 100-scalar Decaf448 Element.scalarMulBase trace spread (100/100 distinct counts, range 8,754). See evidence/sparcv7_zig_muldi3_umul.md."
evidence_receipts:
  - claim: "Zig 0.17.1 SPARCv7 (-mcpu=v7) builds of BP-WG/schnorr448 emit 159 (RF), 215 crypto / 216 total (RS), and 23 (RSmall) __muldi3 calls across secret field, point, and scalar arithmetic, versus 0 __muldi3 and 0 .umul on -mcpu=v8."
    pin_index: 3
    method: "runner"
    result: "supports"
    limitations: "Verified via Zig 0.17.1 zig build-lib -femit-asm across ReleaseFast, ReleaseSafe, ReleaseSmall, and v8 controls; static compilation only."
  - claim: "Zig 0.17.1 compiler_rt.mulXi3.__muldi3 compiled for sparc-freestanding-none -mcpu=v7 splits 32-bit limbs into 16-bit halves (0xffff mask / srl 16) and emits exactly 6 unresolved external call .umul instructions (0 __mulsi3 calls)."
    pin_index: 4
    method: "runner"
    result: "supports"
    limitations: "Verified directly from Zig 0.17.1 compiler_rt.zig SPARCv7 assembly; no local SPARC cross-GCC or qemu-sparc available to link or execute GNU libgcc .umul."
  - claim: "Pairing 16-bit half-limbs against 12-bit upper field half-limbs triggers GNU libgcc lb1spc.S .umul mul_shortway ((o0|o1) < 4096) at 1/16 (6.25%) per secret half-limb (512x FND-191470's 2^-13), with 100/100 distinct counts (range 8,754) across 100 scalarMulBase scalars."
    pin_index: 0
    method: "derivation"
    result: "supports"
    limitations: "Analytical model combining verified Zig 0.17.1 __muldi3 16-bit split, RFC 9496-verified Python Decaf448 limbs, and upstream lb1spc.S .umul (reproduced in FND-191470/FND-191575); not executed on qemu-sparc."
finder_confidence: 0.92
prior_art: "Distinct from FND-147517 (BP-WG/schnorr448 SPARC/PPC64 carry/borrow branches in Scalar.add/condSubL, which does not analyze __muldi3 or .umul) and FND-154934 (RV32I __muldi3/__mulsi3 on schnorr448). Extends SPARC V7 libgcc .umul precedents FND-191470 and FND-191575 (GCC on libsecp521r1) to Zig 0.17.1 on BP-WG/schnorr448, documenting Zig compiler_rt.__muldi3's 6x external .umul 16-bit half-limb split and its 512x higher per-operand mul_shortway rate (1/16 vs 2^-13)."
---

## What the text says

In `include/schnorr448.h` (lines 194–208), `schnorr448_sign` promises constant-time execution with respect to the secret key, auxiliary randomness, and internal nonce. In `README.md` (lines 10–16), the freestanding Zig 0.17.1 static library targets bare-metal embedded systems, while `README.md` (lines 796, 806–807, and 852) scopes its embedded example to Cortex-M4 and notes that constant-time assurance depends on the build, compiler, and hardware.

## The issue

In the `BP-WG/schnorr448` Zig static library, building with Zig 0.17.1 for a multiplier-less SPARCv7 core lowers widening 32-by-32-to-64-bit limb products across field, point, and scalar math to external `__muldi3` calls (159 in `ReleaseFast`, 215 cryptographic sites in `ReleaseSafe`, and 23 in `ReleaseSmall`, versus zero on SPARCv8). Zig 0.17.1's `compiler_rt` `__muldi3` splits each 32-bit operand into 16-bit halves and emits six unresolved external `.umul` calls. Downstream GNU `libgcc` satisfies `.umul` with a routine that branches to a 13-step short path whenever both operands are below 4096, firing on 6.25% of secret 16-bit half-limbs.

## Does it matter

Yes. On multiplier-less SPARCv7 embedded cores, every signing call executes hundreds of thousands of `__muldi3` products on secret projective field and scalar limbs, turning Zig's 16-bit half-limb split into a frequent operand-dependent branch signal. Severity remains low because SPARCv7 requires an explicit CPU flag and the documentation already cautions that timing depends on target hardware.

## What would fix it

Reject multiplier-less SPARCv7 targets at compile time in `build.zig`, or provide a fixed-step branchless 32-by-32 multiply helper using constant-iteration `mulscc` steps instead of delegating to `.umul`, and check `nm -u libschnorr448.a` in continuous integration for `__muldi3` and `.umul`.

## Words I introduce

- **SPARCv7**: 32-bit SPARC architecture revision without hardware integer multiply instructions (`-mcpu=v7`, e.g., ERC32 or multiplier-less LEON3), contrasting with SPARCv8 (`-mcpu=v8`) which provides hardware `umul`.

---

## Detailed Analysis

### 1. Contract Scope and Honest Caveat Assessment

`include/schnorr448.h` (lines 194–208) makes an unqualified constant-time guarantee for `schnorr448_sign` with respect to `sk`, `aux_rand`, and nonce `k`, and `README.md` (lines 10–16) positions the freestanding Zig 0.17.1 library for hardware wallets and bare-metal embedded targets. Two README caveats temper scope honestly:
- `README.md` lines 806–807 scope the illustrated freestanding embedded command to ARM Cortex-M4 (`zig build -Dtarget=thumb-freestanding-none -Dcpu=cortex_m4 -Doptimize=ReleaseSmall`).
- `README.md` lines 796 and 852 state that source-level constant-time code is necessary but not sufficient and that constant-time assurance depends on the exact build, compiler, and hardware.

Additionally, Zig 0.17.1's default CPU for `sparc-freestanding-none` uses SPARCv8 hardware `umul` (`0` `__muldi3` calls); hitting this path requires explicitly targeting multiplier-less SPARCv7 (`-mcpu=v7`).

### 2. Static `__muldi3` and `.umul` Call-Site Counts (SPARCv7 vs. SPARCv8 Control)

Compiling unmodified `BP-WG/schnorr448` (`96710ea251eceb396934b4457f611421f7b0b9f8`, with submodule `deps/decaf448.zig` at `af7a0c50c7006fb14a4b2c826fffaf4b6a1127c7`: `src/field.zig` blob `cb7c282c`, `src/scalar.zig` blob `9be84dfe`, `src/decaf448.zig` blob `206aebe1`) with official Zig 0.17.1 yields:

| Build Mode | Target CPU | `__muldi3` Sites | Direct `.umul` Sites | Cryptographic `__muldi3` Breakdown |
|---|---|---:|---:|---|
| `ReleaseFast` | `v7` | **159** | **38** | `field.sq8` (36), `decaf448.Element.encode` (32), `field.Fe.mul` (24), `scalar.reduce28Limbs` (21), `decaf448.Element.add` (16), `decaf448.Element.decode` (16), `scalar.Scalar.mul` (14) |
| `ReleaseSafe` | `v7` | **216** (`215` crypto) | **7** | `field.Fe.sq` (108), `decaf448.Element.encode` (32), `scalar.reduce28Limbs` (21), `decaf448.Element.add` (16), `decaf448.Element.decode` (16), `scalar.Scalar.mul` (14), `field.mul8` (8) *(+1 non-crypto in `Io.Writer.fixedDrain`)* |
| `ReleaseSmall` | `v7` | **23** | **6** | `.Lfield.Fe.mulSmall` (16), `.Lscalar.reduce28Limbs` (3), `.Lfield.sq8` (2), `.Lfield.mul8` (1), `.Lscalar.Scalar.mul` (1) |
| `ReleaseFast` | `v8` (control) | **0** | **0** | `159` hardware `umul` + `31` hardware `smul` |
| `ReleaseSmall` | `v8` (control) | **0** | **0** | `23` hardware `umul` + `2` hardware `smul` |

*(Direct `.umul` sites in `ReleaseFast`/`ReleaseSafe`/`ReleaseSmall` occur in non-secret MuSig2 public-key sorting and array indexing such as `c_api.schnorr448_musig2_key_sort`, `musig2.raw.keyAggInto`, and `sort.pdq.*`; all secret 32×32→64 limb products enter `__muldi3`.)*

Verified C API call-graph reachability in `sparcv7_ReleaseFast.s`:
- `c_api.schnorr448_sign` (`src/c_api.zig:266-284` → `src/schnorr.zig:70-105`) calls `Element.scalarMul`, `Element.encode`, `Scalar.mul`, and `reduce28Limbs`.
- `musig2.raw.partialSignConsume` (`src/musig2.zig:1036-1057`) calls `elemScalarMulBaseEncode`, `verifyPartialEquation`, and `Scalar.mul`.
- `c_api.schnorr448_bip32_derive_xprv` (`src/bip32.zig:127-151`, `deriveChildSecret`) reaches `Element.scalarMulBase` via `derivePublicKey` (line 138) and `reduce28Limbs` via `expandHmacToScalar` (line 142); `applyTweakSecret` (lines 199–203) performs scalar addition only.

### 3. Zig 0.17.1 `compiler_rt.__muldi3` Emits 6× Unresolved External `.umul` Calls (Zero `__mulsi3`)

Compiling Zig 0.17.1's bundled `lib/compiler_rt.zig` for `sparc-freestanding-none -mcpu=v7 -OReleaseFast` (`compiler_rt.mulXi3.__muldi3`) demonstrates two key facts:
1. `compiler_rt.mulXi3.__muldi3` emits **exactly 6 `call .umul` instructions** and **0 `__mulsi3` calls**, and Zig's `compiler_rt` defines **no `.umul` symbol** (leaving `.umul` as an unresolved external SPARC V7 ABI symbol to be satisfied downstream by the system's `libgcc`).
2. Before calling `.umul`, `compiler_rt.mulXi3.__muldi3` masks each 32-bit low word (`%l1 = a_lo`, `%i3 = b_lo`) with `0xffff` (`sethi 63, %i1; or %i1, 1023, %i1`) and shifts right by 16 (`srl %l1, 16, %l0`; `srl %i3, 16, %i5`), splitting every 32-bit operand into 16-bit half-limbs for the first four `.umul` calls:
   - Call 1: `.umul(b_lo & 0xffff, a_lo & 0xffff)`
   - Call 2: `.umul(b_lo & 0xffff, a_lo >> 16)`
   - Call 3: `.umul(b_lo >> 16, a_lo & 0xffff)`
   - Call 4: `.umul(b_lo >> 16, a_lo >> 16)`
   - Calls 5–6: `.umul(a_hi, b_lo)` and `.umul(b_hi, a_lo)` (where callers pass `a_hi = b_hi = 0` via `mov %g0, %o0` and `mov %g0, %o2` for widening 32×32→64 products).

### 4. Downstream GNU `libgcc` `.umul` `mul_shortway` Trigger Rate (`1/16 = 6.25%`, 512× Higher Than `FND-191470`)

*Honest methodology boundary:* SPARC cross-GCC and `qemu-sparc` were not available locally, so downstream `.umul` execution is cited from upstream GNU `libgcc/config/sparc/lb1spc.S` (already compiled and executed on `qemu-sparc` in `FND-191470` and `FND-191575`), where `.umul` computes `%o4 = %o0 | %o1` and executes `andncc %o4, 0xfff, %g0; be mul_shortway`, branching between a 13-step short path (when both operands `< 4096`) and a 33-step path.

Because Zig 0.17.1's `compiler_rt.__muldi3` splits 32-bit limbs into 16-bit halves before invoking `.umul`, the `mul_shortway` branch fires dramatically more often than under GCC's `libgcc2.c` `__muldi3`:
- **28-bit normalized Decaf448 field limbs (`< 2^28`):** The upper half-limb (`limb >> 16`) is a 12-bit value, so it is **always `< 4096` (`0x1000`)**. Consequently, Call 2 (`.umul(b_lo & 0xffff, a_lo >> 16)`) takes `mul_shortway` **if and only if `(b_lo & 0xffff) < 4096`**, and Call 3 (`.umul(b_lo >> 16, a_lo & 0xffff)`) takes `mul_shortway` **if and only if `(a_lo & 0xffff) < 4096`**. For uniform secret 16-bit low half-limbs, the per-operand trigger probability is `4096 / 65536 = 1/16 = 6.25%` — **`(1/16) / (1/8192) = 512×` higher** than `FND-191470`'s `2^-13` rate on 25-bit unsplit limbs.
- **Karatsuba sums (`sa[i], sb[i] < 2^29`) and `sq8` off-diagonals (`2*a[i] < 2^29`, `2*sa[i] < 2^30`):** Call 4 (`a_hi * b_hi`) additionally crosses the `4096` threshold depending on the top bits of the secret field limbs.
- **32-bit scalar limbs (`scalar.Scalar.mul` computing `e * x`):** Whenever a public 16-bit half-limb of challenge `e` is `< 4096` (probability `1/16`, ~1.75 of `e`'s 28 half-limbs per signature), Calls 1–4 test whether the paired secret 16-bit half-limb of `x` is `< 4096` at probability `1/16 = 6.25%`.
- **Analytical 100-scalar `Element.scalarMulBase(k)` model:** Evaluating the exact 6-call `.umul` `mul_shortway` predicate on `Fe.mul`/`Fe.sq` (`7,835,328` `.umul` calls per `Element.scalarMulBase`) across 100 deterministic secret scalars (using our RFC 9496-verified Python Decaf448 limb model) produces **100/100 distinct `mul_shortway` counts** ranging from `1,238,256` to `1,247,010` (spread **`8,754`** short-path branches, mean `1,242,816.36`, stdev `1,839.81`).

## Subagent Verification

The `gemini` Zig Cross-ISA Assembly Hunter & Adversarial Skeptic subagent compiled `BP-WG/schnorr448@96710ea2` and Zig 0.17.1 `lib/compiler_rt.zig` for `sparc-freestanding-none -mcpu=v7` and `-mcpu=v8`, verified that `compiler_rt.mulXi3.__muldi3` emits 6 unresolved `call .umul` instructions with 0 `__mulsi3` calls (overruling any assumption of a `__mulsi3` path), confirmed exact `ReleaseFast`/`ReleaseSafe`/`ReleaseSmall` counts and `src/bip32.zig:138,142` reachability, and flagged the absence of a local SPARC cross-GCC/`qemu-sparc` runtime so `.umul` execution is cleanly marked as an analytical derivation citing `FND-191470`/`FND-191575`. Every assembly excerpt, symbol count, and probability calculation was independently verified before drafting.

See `evidence/sparcv7_zig_muldi3_umul.md` for full build commands, assembly excerpts, `compiler_rt.__muldi3` disassembly, and analytical derivation output.
