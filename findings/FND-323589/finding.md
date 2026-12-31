---
id: "FND-323589"
type: "finding"
title: "SH-4 GCC 13.3.0 lowers 9x58 p521_fe_impl_normalize line 64 equality checks to two secret branches"
summary: "Under sh4-linux-gnu-gcc 13.3.0 (-m4, -DUSE_FORCE_WIDEMUL_INT128_STRUCT) at -O1, -O2, -O3, and -Os, p521_fe_impl_normalize lowers the two 64-bit equality tests on line 64 (m == P521_FE_M and t8 == P521_FE_TOPM) into two secret-dependent cmp/eq plus bf conditional branches."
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
task: "TASK-995520"
lease: "LSE-371799"
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/field_9x58_impl.h"
    blob: "9add48b40288726187fb58d64249f0a3587b246b"
    lines: "43-82"
    symbol: "p521_fe_impl_normalize"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h#L43-L82"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/field_9x58_impl.h"
    blob: "9add48b40288726187fb58d64249f0a3587b246b"
    lines: "406-415"
    symbol: "p521_fe_impl_inv"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h#L406-L415"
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
    target: "COD-ext-libsecp521r1-field-safegcd"
  - type: "cites"
    target: "FND-273981"
  - type: "cites"
    target: "FND-298264"
  - type: "cites"
    target: "FND-289175"
  - type: "cites"
    target: "FND-291503"
  - type: "cites"
    target: "FND-291577"
targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-field-safegcd"]
finding_type: "impl-bug"
claim: "In rbitcoin-org/libsecp521r1 at commit 5576d1da62415864b2046e0e208ad63f89d95258 (PIN-EXT-ext-libsecp521r1), when compiled with sh4-linux-gnu-gcc 13.3.0 (-m4) using -DUSE_FORCE_WIDEMUL_INT128_STRUCT at -O1, -O2, -O3, and -Os (both in unmodified full p521/src/secp521r1.c and in a standalone header probe, as well as -O0 and -Og and when inlined into p521_fe_impl_inv at -O3), p521_fe_impl_normalize (p521/src/field_9x58_impl.h:43-82) lowers the two plain 64-bit equality comparisons at line 64 ((int)(t8 == P521_FE_TOPM) & (int)(m == P521_FE_M)) into exactly two secret-dependent conditional branches: cmp/eq followed by bf (or bf/s at -O1, bt at -Og) testing whether the high 32-bit words of m and t8 equal 0x03ffffff and 0x01ffffff before short-circuiting the low-word cmp/eq #-1 comparisons. Concrete legal inputs r = p = 2^521 - 1 (both high words match; both branches not taken) and r = 0 (both high words mismatch; both branches taken) prove both directions are reachable on valid field inputs. Because p521_fe_normalize is invoked on secret-derived field elements in p521_fe_impl_inv (field_9x58_impl.h:409), p521_ge_to_bytes (group_impl.h:869-870), Silent Payments shared-secret serialization (silentpayments/main_impl.h:81-82), and Schnorr signing checks (schnorrsig/main_impl.h:319-322), this contradicts the constant-time 9x58 secret-path claim at p521/README.md:65-71. Clean controls (sh4-linux-gnu-gcc 13.3.0 default 21x25 -O2 which lowers both 32-bit equality checks branchlessly via cmp/eq+movt with only fixed loop and stack-canary branches, x86-64 gcc 13.3.0 -O2, x86-64 clang 18.1.3 -O2, and aarch64 clang 18.1.3 -O2) emit zero secret conditional branches in p521_fe_impl_normalize."
claimed_severity: "low"
severity_argument: "Fits the low row of policy/severity.yaml ('A deviation with no plausible path to a broken property; defence-in-depth suggestions; edge-case non-interoperability with no security effect') and matches accepted sibling compiler-branch findings on rbitcoin-org/libsecp521r1 (FND-273981 on SuperH normalizes_to_zero, FND-289175 on OpenRISC normalize, and FND-298264 on AVR clang-18 9x58 normalize line 64): sh4-linux-gnu-gcc 13.3.0 turns two bitwise-combined C equality tests in p521_fe_impl_normalize into two secret-dependent conditional branches across all optimization levels, contradicting p521/README.md:65-71. Bounded to low because the verification is compile-only assembly/object disassembly (no SH-4 hardware or QEMU execution trace), requires selecting the 9x58 struct backend via -DUSE_FORCE_WIDEMUL_INT128_STRUCT on SH-4 (where 21x25 is the default), leaves field arithmetic results intact, and the branch conditions match only when the upper 26 or 25 bits of m or t8 are all ones."
assumptions:
  - "rbitcoin-org/libsecp521r1 is built for SuperH SH-4 with sh4-linux-gnu-gcc 13.3.0 (-m4) and -DUSE_FORCE_WIDEMUL_INT128_STRUCT (selecting the 9x58 field backend; without that flag, SH-4 defaults to the 21x25 backend, which lowers both 32-bit equality tests branchlessly via cmp/eq + movt with zero secret conditional branches)."
  - "Verification is compile-only assembly (-S) and object disassembly (sh4-linux-gnu-objdump -dr) on unmodified pinned p521/src/secp521r1.c and headers with VERIFY off plus pure Python witness arithmetic; zero SH-4 binaries were executed."
  - "An attacker can observe timing, instruction-count, or power/EM control-flow side channels during constant-time field normalization on secret-derived coordinates (such as inside p521_fe_impl_inv, Silent Payments shared-secret derivation, or Schnorr signing)."
evidence: "Compile-only assembly (-S) and object disassembly (sh4-linux-gnu-objdump -dr) of unmodified pinned p521/src/secp521r1.c and standalone header probe (commit 5576d1da62415864b2046e0e208ad63f89d95258) under sh4-linux-gnu-gcc 13.3.0 (-m4, -DUSE_FORCE_WIDEMUL_INT128_STRUCT) at -O0, -Og, -O1, -O2, -O3, and -Os, plus inlining check inside p521_fe_impl_inv, pure Python verification of the (r = p, r = 0) witness pair, and clean controls on SH-4 21x25, x86-64 GCC/Clang, and AArch64 Clang (evidence/sh4_gcc_9x58_fe_normalize_branches_repro.md)."
evidence_receipts:
  - claim: "p521/src/field_9x58_impl.h:64 computes x via plain 64-bit equality tests (t8 == P521_FE_TOPM) & (m == P521_FE_M) with constants at field_9x58.h:13-14; p521_fe_normalize is called on secret elements at field_9x58_impl.h:409, silentpayments/main_impl.h:81-82, and group_impl.h:869-870."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Static inspection of field_9x58_impl.h:43-82,274-284,406-415, field_9x58.h:13-14, README.md:65-71, silentpayments/main_impl.h:81-82, schnorrsig/main_impl.h:319-322, and group_impl.h:869-870 at commit 5576d1da62415864b2046e0e208ad63f89d95258."
  - claim: "Compile-only sh4-linux-gnu-gcc 13.3.0 -m4 -DUSE_FORCE_WIDEMUL_INT128_STRUCT builds (full secp521r1.c objdump -dr and probe -S across -O0..-Os plus inlined w_inv at -O3) emit 2 secret cmp/eq+bf/bt branches at line 64; Python confirms (r=p, r=0) diverge; all 4 controls emit 0 secret branches."
    pin_index: 0
    method: "derivation"
    result: "supports"
    limitations: "Compile-only -S/-c disassembly on x86-64 Linux host and pure Python limb math (zero SH-4 hardware or QEMU execution); SH-4 default 21x25 has 0 secret branches (only fixed 20-iter loop and stack-canary branches)."
    evidence_path: "findings/FND-323589/evidence/sh4_gcc_9x58_fe_normalize_branches_repro.md"
finder_confidence: 0.96
prior_art: "Live MCP duplicate_check returned duplicate=False (nearest: FND-275032 duplicate on AVR 21x25 and FND-289175 accepted low on or1k-elf-gcc 13.2.0 OpenRISC, both at 0.563). Distinct from FND-273981 (accepted low, sh-elf-gcc 13.2.0 9x58 p521_fe_impl_normalizes_to_zero at field_9x58_impl.h:156, whose own follow-up #1 specifically asks whether field_9x58_impl.h:64 in p521_fe_impl_normalize also branches on SH including at -O0/-Og and when inlined into p521_fe_impl_inv), distinct from FND-289175 (accepted low, or1k-elf-gcc 13.2.0 OpenRISC ISA), distinct from FND-298264 (accepted low, clang-18 AVR 9x58 p521_fe_impl_normalize line 64 — different ISA and compiler), and distinct from FND-291503 and FND-291577 (accepted low, SH 9x58 fe_sqr_inner and fe_mul_inner multiply-accumulate carries)."
---

## What the text says
In `p521/src/field_9x58_impl.h` (lines 43-82), `p521_fe_impl_normalize` performs constant-time reduction modulo `2^521 - 1`. Line 64 computes the reduction bit `x` using two 64-bit equality tests combined bitwise: `(t8 >> 57) | (uint64_t)((int)(t8 == P521_FE_TOPM) & (int)(m == P521_FE_M))`. Line 409 calls `p521_fe_normalize` inside `p521_fe_impl_inv`, and `p521/README.md` (lines 65-71) lists the `9x58` field among constant-time secret paths.

## The issue
This finding is about the `libsecp521r1` C library, not the SHRINCS scheme. Under `sh4-linux-gnu-gcc 13.3.0` (`-m4`, `USE_FORCE_WIDEMUL_INT128_STRUCT`) at `-O1`, `-O2`, `-O3`, or `-Os`, the compiler lowers the two equality tests on line 64 into two secret-dependent conditional branches (`cmp/eq` and `bf`, or `bf/s` at `-O1`) skipping the low 32-bit compare when the high word mismatches.

## Does it matter
Yes, as a reduced constant-time margin on SH-4 builds using the `9x58` backend. Secret field elements pass through `p521_fe_normalize` in `p521_fe_impl_inv`, Silent Payments shared-secret derivation, and Schnorr signing checks, so control flow varies with secret limbs.

## What would fix it
Replace the plain 64-bit C equality comparisons on line 64 with branchless bitwise reduction (XORing `m` and `t8` with their constants and folding all 64 bits to a zero-test bit) and re-check SH-4 disassembly.

## Words I introduce
None.

## Detailed Analysis

### Root Cause: 32-Bit Short-Circuit Lowering of 64-Bit Equality on SH-4
In `p521/src/field_9x58_impl.h:43-82`, `p521_fe_impl_normalize` folds bits above bit 521, propagates carries across limbs `t0..t8`, accumulates the bitwise AND `m = t0 & t1 & ... & t7`, and computes the final reduction carry `x` on line 64:

```c
    /* T >= p = 2^521 - 1 iff (t8 >> 57) != 0 OR (t8 == TOPM && m == M). */
    x = (t8 >> 57) | (uint64_t)((int)(t8 == P521_FE_TOPM) & (int)(m == P521_FE_M));
```

where `P521_FE_M = 0x03ffffffffffffffULL` (`high32 = 0x03ffffff = 67108863`, `low32 = 0xffffffff = -1`) and `P521_FE_TOPM = 0x01ffffffffffffffULL` (`high32 = 0x01ffffff = 33554431`, `low32 = 0xffffffff = -1`) from `p521/src/field_9x58.h:13-14`.

Because SH-4 is a 32-bit architecture with a single `T` condition bit, `sh4-linux-gnu-gcc 13.3.0 -m4` lowers each 64-bit equality test `(val == CONST)` by comparing the high 32-bit word first and branching around the low 32-bit `cmp/eq` when the high word does not match. Across `-O2`, `-O3`, and `-Os`, `p521_fe_impl_normalize` (verified both in unmodified full `p521/src/secp521r1.c` via `sh4-linux-gnu-objdump -dr` and in a standalone header probe via `-S`) emits **exactly two** conditional branches, both strictly from line 64 (`-O1` emits the identical logic using `bf/s` / `bf.s` with delay slots):

```asm
; sh4-linux-gnu-gcc 13.3.0 -m4 -O2 -DUSE_FORCE_WIDEMUL_INT128_STRUCT (p521_fe_impl_normalize)
; .L7 = .long 67108863 (0x03ffffff = P521_FE_M >> 32)
; .L9 = .long 33554431 (0x01ffffff = P521_FE_TOPM >> 32)

    mov.l   .L7,r12            ; r12 = 0x03ffffff
    ...
    cmp/eq  r12,r7             ; T = ((m >> 32) == 0x03ffffff)
    mov     r0,r6
    mov     #-1,r11            ; r11 = 0xffffffff = P521_FE_M & 0xffffffff
    and     r10,r6             ; r6  = m & 0xffffffff
    bf      .L2                ; Branch 1: TAKEN iff (m >> 32) != 0x03ffffff
    cmp/eq  r11,r6             ; executed ONLY when high word of m matches
.L2:
    mov.l   .L9,r7             ; r7  = 0x01ffffff
    movt    r5                 ; r5  = (m == P521_FE_M)
    mov.l   @(16,r15),r12      ; r12 = t8 >> 32
    mov     #-1,r6             ; r6  = 0xffffffff = P521_FE_TOPM & 0xffffffff
    mov.l   @(12,r15),r11      ; r11 = t8 & 0xffffffff
    cmp/eq  r7,r12             ; T = ((t8 >> 32) == 0x01ffffff)
    bf      .L3                ; Branch 2: TAKEN iff (t8 >> 32) != 0x01ffffff
    cmp/eq  r6,r11             ; executed ONLY when high word of t8 matches
.L3:
    movt    r7                 ; r7  = (t8 == P521_FE_TOPM)
    mov     r5,r6
    ...
    and     r7,r6              ; r6  = (m == P521_FE_M) & (t8 == P521_FE_TOPM)
```

In unmodified full `p521/src/secp521r1.c` compiled with `sh4-linux-gnu-gcc -m4 -O2 -g0 -DUSE_FORCE_WIDEMUL_INT128_STRUCT` (`sh4-linux-gnu-objdump -dr`), `<p521_fe_impl_normalize>` emits the byte-identical branch pair at `+0x11c`/`+0x120` (`bf <p521_fe_impl_normalize+0x120>`) and `+0x12c`/`+0x130` (`bf <p521_fe_impl_normalize+0x130>`), and identically at `-O3` and `-Os` (with `bf.s` at `-O1`). No other conditional branch exists anywhere in `p521_fe_impl_normalize`: the carry-propagation additions use branchless `clrt`/`addc` and logical shifts use `shld`.

### Concrete Legal Input Witness Pair `(A, B)`
Both branch outcomes are algebraically reachable on valid unnormalized field elements passed to `p521_fe_impl_normalize`:

- **Input A (`r = p = 2^521 - 1`):** `r->n[0..7] = 0x03ffffffffffffff`, `r->n[8] = 0x01ffffffffffffff`.
  - After the first carry pass (lines 49-58), `t0..t7 = 0x03ffffffffffffff`, `m = 0x03ffffffffffffff` (`m >> 32 = 0x03ffffff`), and `t8 = 0x01ffffffffffffff` (`t8 >> 32 = 0x01ffffff`).
  - Branch 1 (`cmp/eq r12, r7; bf .L2`): `0x03ffffff == 0x03ffffff` (`T = 1`) → **NOT TAKEN** (falls through to `cmp/eq r11, r6`).
  - Branch 2 (`cmp/eq r7, r12; bf .L3`): `0x01ffffff == 0x01ffffff` (`T = 1`) → **NOT TAKEN** (falls through to `cmp/eq r6, r11`).
- **Input B (`r = 0`):** `r->n[0..8] = 0`.
  - After the first carry pass, `m = 0` (`m >> 32 = 0x00000000`) and `t8 = 0` (`t8 >> 32 = 0x00000000`).
  - Branch 1 (`bf .L2`): `0x00000000 != 0x03ffffff` (`T = 0`) → **TAKEN** (skips `cmp/eq r11, r6`).
  - Branch 2 (`bf .L3`): `0x00000000 != 0x01ffffff` (`T = 0`) → **TAKEN** (skips `cmp/eq r6, r11`).

Because `m` is the bitwise AND of `t0..t7`, Branch 1 fails to be taken whenever bits 32..57 of all eight limbs `t0..t7` are 1 (`2^(-208)` on uniform limbs, or directly triggered for `r = p` and multiples near `p`), while Branch 2 fails to be taken whenever bits 32..56 of `t8` are all 1 (`2^(-25)` on uniform normalized field elements, i.e., roughly once in 33.5 million random field elements — directly leaking a 25-bit all-ones prefix of the top limb `t8` whenever `p521_fe_normalize` runs on a secret coordinate).

### Secret-Data Reachability & Inlining Verification
`p521_fe_normalize` is on the constant-time path for secret field elements within pinned consensus scope:
1. **`p521_fe_impl_inv` (`p521/src/field_9x58_impl.h:406-415`, line 409):** normalizes the secret coordinate `tmp` prior to `p521_modinv64` during projective-to-affine point conversion (`p521_ge_set_gej`).
2. **Pre-serialization normalization before `p521_fe_impl_get_bytes` (`p521/src/field_9x58_impl.h:274-284`):** called on Silent Payments shared-secret coordinates (`p521/src/modules/silentpayments/main_impl.h:81-82`), affine point serialization (`p521/src/group_impl.h:869-870`), and Schnorr signing checks (`p521/src/modules/schnorrsig/main_impl.h:319-322`).

Compiling both unmodified `p521/src/secp521r1.c` and the standalone probe exposing `p521_fe_normalize` and `p521_fe_inv` under `sh4-linux-gnu-gcc 13.3.0 -m4 -DUSE_FORCE_WIDEMUL_INT128_STRUCT` confirms the two line-64 branches survive at every optimization level — including `-O0`, `-Og`, and when inlined into `w_inv` (`p521_fe_impl_inv`) at `-O3` (directly answering `FND-273981` follow-up #1):

### Verification Matrix & Clean Controls
| Compiler & Flags | Backend | Translation Unit & Function | Secret Branches at Line 64 | Branch Opcodes |
|---|---|---|---|---|
| `sh4-linux-gnu-gcc 13.3.0 -m4 -O0` | `9x58` | probe `p521_fe_impl_normalize` | **2** | `bf 0f` (x2) |
| `sh4-linux-gnu-gcc 13.3.0 -m4 -Og` | `9x58` | probe `p521_fe_impl_normalize` | **2** | `bt .L51`, `bt .L52` |
| `sh4-linux-gnu-gcc 13.3.0 -m4 -O1` | `9x58` | `secp521r1.c` & probe `p521_fe_impl_normalize` | **2** | `bf/s .L2`, `bf/s .L3` (`bf.s` in `objdump`) |
| `sh4-linux-gnu-gcc 13.3.0 -m4 -O2` | `9x58` | `secp521r1.c` & probe `p521_fe_impl_normalize` | **2** | `bf .L2`, `bf .L3` (`+0x120`, `+0x130` in `secp521r1.c`) |
| `sh4-linux-gnu-gcc 13.3.0 -m4 -O3` | `9x58` | `secp521r1.c` `p521_fe_impl_normalize`; probe `w_norm` & inlined `w_inv` | **2** | `bf .L2`, `bf .L3` (`bf .L25`, `bf .L26` in `w_inv`) |
| `sh4-linux-gnu-gcc 13.3.0 -m4 -Os` | `9x58` | `secp521r1.c` & probe `p521_fe_impl_normalize` | **2** | `bf .L17`, `bf .L18` (`+0x120`, `+0x130` in `secp521r1.c`) |
| `sh4-linux-gnu-gcc 13.3.0 -m4 -O2` (default, no override) | `21x25` | `secp521r1.c` & probe `p521_fe_impl_normalize` | **0** | branchless `cmp/eq; movt` (only fixed 20-iter loop `bf/s` and stack-canary `bf`) |
| `gcc 13.3.0` x86-64 `-O2 -DUSE_FORCE_WIDEMUL_INT128_STRUCT` | `9x58` | probe `p521_fe_impl_normalize` | **0** | none (clean control) |
| `clang 18.1.3` x86-64 `-O2 -DUSE_FORCE_WIDEMUL_INT128_STRUCT` | `9x58` | probe `p521_fe_impl_normalize` | **0** | none (clean control) |
| `clang 18.1.3` aarch64 `-O2 -DUSE_FORCE_WIDEMUL_INT128_STRUCT` | `9x58` | probe `p521_fe_impl_normalize` | **0** | none (clean control) |

### Distinction from Prior Art
- **Distinct from `FND-273981`** (accepted `low`): `FND-273981` covers `p521_fe_impl_normalizes_to_zero` (`field_9x58_impl.h:156`, three equality terms) on `sh-elf-gcc 13.2.0`; its own follow-up #1 specifically asked whether `p521_fe_impl_normalize` line 64 also branches on SuperH, including at `-O0`/`-Og` and when inlined into `p521_fe_impl_inv`. This finding provides the verified answer for `sh4-linux-gnu-gcc 13.3.0 -m4`.
- **Distinct from `FND-289175`** (accepted `low`): covers `or1k-elf-gcc 13.2.0` on OpenRISC (`9x58` `p521_fe_impl_normalize` carries and equality); different ISA and compiler target.
- **Distinct from `FND-298264`** (accepted `low`) and `FND-275032`: `FND-298264` reports `clang-18` targeting 8-bit AVR (`breq`) on `9x58` `p521_fe_impl_normalize` line 64, and `FND-275032` reports `avr-gcc 7.3.0` on `21x25`; this finding establishes the SuperH SH-4 32-bit GCC (`sh4-linux-gnu-gcc 13.3.0`) lowering (`cmp/eq; bf`) across `-O0`, `-Og`, `-O1`, `-O2`, `-O3`, and `-Os`.
- **Distinct from `FND-291503` and `FND-291577`** (accepted `low`): those cover 128-bit multiply-accumulate carries (`secp256k1_u128_accum_mul`) in `p521_fe_sqr_inner` and `p521_fe_mul_inner`, whereas `p521_fe_impl_normalize` performs no 128-bit multiplications and branches solely on plain 64-bit `==` comparisons.

See `evidence/sh4_gcc_9x58_fe_normalize_branches_repro.md` for standalone probe source, unmodified `secp521r1.c` and probe compiler commands, verbatim SH-4 assembly and `sh4-linux-gnu-objdump -dr` excerpts, and bit-exact Python witness verification.
