---
id: "FND-323503"
type: "finding"
title: "9x58 field normalize and half omit memclear, leaving 64-84 B of secret limbs on Cortex-M0 GCC stacks"
summary: "Unlike field_21x25_impl.h, field_9x58_impl.h omits secp256k1_memclear_explicit in all five normalize and half routines. On Cortex-M0 GCC 13.2.1 (-O1/-O2/-O3/-Os), all five spill 64-84 B with zero clearing calls, and 72 B of normalizes_to_zero plus an 8 B half overhang survive p521_ecmult_gen."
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
task: "TASK-995514"
lease: "LSE-371702"
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/field_9x58_impl.h"
    blob: "9add48b40288726187fb58d64249f0a3587b246b"
    lines: "43-157"
    symbol: "p521_fe_impl_normalize, p521_fe_impl_normalize_weak, p521_fe_impl_normalize_var, p521_fe_impl_normalizes_to_zero"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h#L43-L157"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/field_9x58_impl.h"
    blob: "9add48b40288726187fb58d64249f0a3587b246b"
    lines: "443-461"
    symbol: "p521_fe_impl_half"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h#L443-L461"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/field_21x25_impl.h"
    blob: "0ba766e7357c1d18aebd5e841677ca7de5f9924e"
    lines: "41-130"
    symbol: "p521_fe_impl_normalize, p521_fe_impl_normalize_weak, p521_fe_impl_normalize_var, p521_fe_impl_normalizes_to_zero"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_21x25_impl.h#L41-L130"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/field_21x25_impl.h"
    blob: "0ba766e7357c1d18aebd5e841677ca7de5f9924e"
    lines: "406-419"
    symbol: "p521_fe_impl_half"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_21x25_impl.h#L406-L419"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/group_impl.h"
    blob: "e4879a33d4acb762f2fd5531d3a1b34d925a21b7"
    lines: "754-810"
    symbol: "p521_gej_impl_add_ge"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/group_impl.h#L754-L810"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/ecmult_gen_impl.h"
    blob: "4aff7f1cfacda0895129a00726ce293943824a68"
    lines: "47-112"
    symbol: "p521_ecmult_gen"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/ecmult_gen_impl.h#L47-L112"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/README.md"
    blob: "7a31248104e815790ffd60f8a6753c8530e94a42"
    lines: "74-75"
    symbol: "Explicit stack scrubbing"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/README.md#L74-L75"
links:
  - type: "about"
    target: "IMP-ext-libsecp521r1"
  - type: "about"
    target: "COD-ext-libsecp521r1-field-safegcd"
  - type: "cites"
    target: "GRV-176345"
  - type: "cites"
    target: "GRV-115000"
  - type: "cites"
    target: "GRV-099841"
  - type: "cites"
    target: "GRV-172436"
  - type: "cites"
    target: "FND-185419"
  - type: "cites"
    target: "FND-302634"
targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-field-safegcd"]
finding_type: "impl-bug"
claim: "In rbitcoin-org/libsecp521r1 at commit 5576d1da62415864b2046e0e208ad63f89d95258, p521/src/field_9x58_impl.h omits secp256k1_memclear_explicit across all five routines that copy field limbs into local temporaries uint64_t t0..t8 (p521_fe_impl_normalize L43-82, p521_fe_impl_normalize_weak L84-101, p521_fe_impl_normalize_var L103-137, p521_fe_impl_normalizes_to_zero L139-157, and p521_fe_impl_half L443-461), in direct contrast to p521/src/field_21x25_impl.h which calls secp256k1_memclear_explicit(t, sizeof(t)) at L67, L81, L108, L127, and L418. Compiling unmodified p521/src/secp521r1.c with arm-none-eabi-gcc 13.2.1 -mcpu=cortex-m0 -mthumb -DUSE_FORCE_WIDEMUL_INT128_STRUCT across all four release levels (-O1, -O2, -O3, -Os) emits 0 memclear/memset calls and spills 16-21 32-bit stack slots (64-84 B of secret limbs) in every one of the five routines: p521_fe_impl_normalizes_to_zero allocates a 72 B frame (68 B at -Os) with 18 store slots / 72 B (16 slots / 64 B at -Os; 8 of 9 carried limbs = 463-464 secret bits), and is the literal last bl call of p521_gej_impl_add_ge (group_impl.h:804), which itself precedes only four small memset/memzero clears in p521_ecmult_gen (ecmult_gen_impl.h:106-111). Furthermore, p521_fe_impl_half (total frame 104 B at -O1/-O2/-O3, 96 B at -Os; 18 store slots / 72 B) exceeds subsequent p521_fe_impl_normalizes_to_zero (96 B / 88 B) by 8 B, so half's [sp+0..7] (t2+one at -O1/-O2/-O3, t1+one at -Os; 58+ secret bits of r->y) also survives p521_gej_impl_add_ge and p521_ecmult_gen intact. Cortex-M0 clang-18 9x58 likewise spills 27 slots (108 B) in p521_fe_impl_normalize_var (-O1/-O2/-O3/-Os) and 15-18 slots (60-72 B) in normalizes_to_zero and normalize (-Os). Directly refutes GRV-176345 and GRV-115000 (which checked only x86-64 where t0..t8 stay in registers), answers LEAD-auto-GRV-099841-2, and contrasts with GRV-172436, FND-185419, and FND-302634."
claimed_severity: "low"
severity_argument: "Fits the low row of policy/severity.yaml and matches prior accepted stack-spill findings on rbitcoin-org/libsecp521r1 (FND-185419, FND-302634): omitting secp256k1_memclear_explicit across all five 9x58 normalize/half routines contradicts p521/README.md lines 74-75 and the sibling 21x25 wipes, leaving 64-84 B of secret field-element limbs on freed ARM Cortex-M0 GCC stacks across every release optimization level (-O1, -O2, -O3, -Os) and surviving return from p521_gej_impl_add_ge and p521_ecmult_gen. Bounded to low because this verification is compile-only Thumb-1 disassembly without bare-metal execution, exploitation requires a secondary local stack-disclosure primitive (crash dump, interrupt inspection, or uninitialized stack reuse), and inside secp521r1_ec_pubkey_create_helper the subsequent p521_fe_impl_inv -> p521_modinv64 -> update_de_62 call chain reaches deeper stack memory (2096 B vs 1952 B)."
assumptions:
  - "rbitcoin-org/libsecp521r1 is compiled for a register-constrained 32-bit target such as ARM Cortex-M0 (-mcpu=cortex-m0 -mthumb) with the 9x58 field backend enabled (-DUSE_FORCE_WIDEMUL_INT128_STRUCT) using arm-none-eabi-gcc 13.2.1 at -O1, -O2, -O3, or -Os (or clang-18 for thumbv6m-none-eabi)."
  - "A secondary local stack-disclosure primitive (uninitialized stack reuse, interrupt/preemption read, or crash/memory dump) inspects freed stack memory after p521_ecmult_gen, p521_gej_impl_add_ge, or one of the five 9x58 field helpers returns, before a deeper call overwrites that depth."
evidence: "Statically compiled unmodified pinned p521/src/secp521r1.c (commit 5576d1da, zero upstream binary or QEMU execution) with arm-none-eabi-gcc 13.2.1 (-mcpu=cortex-m0 -mthumb -DUSE_FORCE_WIDEMUL_INT128_STRUCT) at -O1, -O2, -O3, and -Os, plus Cortex-M0 clang-18 9x58, Cortex-M0 GCC 21x25, and x86-64 GCC 9x58 controls; verified frame sizes, call-graph depths, zero memclear calls, and register-to-slot limb mappings via arm-none-eabi-objdump -dr and pure-Python 9x58 arithmetic (evidence/field_9x58_missing_memclear_cm0_gcc_repro.md)."
evidence_receipts:
  - claim: "Static arm-none-eabi-gcc 13.2.1 -mcpu=cortex-m0 -mthumb -DUSE_FORCE_WIDEMUL_INT128_STRUCT (-O1/-O2/-O3/-Os) compilation of pinned secp521r1.c emits 0 memclear calls and spills 16-21 slots (64-84 B) in all five 9x58 helpers, while 21x25 emits memset in all five and x86-64 GCC spills 0 B."
    pin_index: 0
    method: "derivation"
    result: "supports"
    evidence_path: "findings/FND-323503/evidence/field_9x58_missing_memclear_cm0_gcc_repro.md"
    limitations: "Compile-only Thumb-1 ELF disassembly (arm-none-eabi-objdump -dr) with zero bare-metal or QEMU execution; reading freed stack slots requires a secondary local stack-disclosure defect."
  - claim: "Under Cortex-M0 GCC -O1/-O2/-O3 (-Os), p521_fe_impl_half (104 B / 96 B frame; 18 slots) overhangs tail p521_fe_impl_normalizes_to_zero (96 B / 88 B; 18 / 16 slots) by 8 B, leaving 72 B (64 B -Os) of r->z limbs plus 8 B of r->y limb intact after p521_gej_impl_add_ge and p521_ecmult_gen."
    pin_index: 1
    method: "derivation"
    result: "supports"
    evidence_path: "findings/FND-323503/evidence/field_9x58_missing_memclear_cm0_gcc_repro.md"
    limitations: "Inside secp521r1_ec_pubkey_create_helper (-O2), p521_fe_impl_inv -> p521_modinv64 -> update_de_62 reaches 2096 B vs 1952 B for ecmult_gen -> gej_impl_add_ge -> half; persistence is anchored strictly on direct return from p521_gej_impl_add_ge, p521_ecmult_gen, and the five helpers."
  - claim: "Direct source comparison confirms p521/src/field_21x25_impl.h calls secp256k1_memclear_explicit(t, sizeof(t)) in all five normalize and half routines (L67, L81, L108, L127, L418), whereas p521/src/field_9x58_impl.h (L43-157, L443-461) has 0 memclear calls on scalar locals t0..t8."
    pin_index: 2
    method: "source"
    result: "supports"
    evidence_path: "findings/FND-323503/evidence/field_9x58_missing_memclear_cm0_gcc_repro.md"
    limitations: "Source inspection establishes the missing explicit wipe; actual stack-slot spilling depends on target ABI register pressure and compiler allocation."
  - claim: "Standalone pure-Python 9x58 field arithmetic (p = 2^521 - 1, M = 2^58 - 1, TOPM = 2^57 - 1) verifies normalize/normalizes_to_zero/half identities and spilled bit widths: 7*58+57 = 463 bits (-O1/-O2/-O3 normalizes_to_zero), 8*58 = 464 bits (-Os), and 8*58+57 = 521 bits (-Os half)."
    pin_index: 0
    method: "runner"
    result: "supports"
    evidence_path: "findings/FND-323503/evidence/field_9x58_missing_memclear_cm0_gcc_repro.md"
    limitations: "Executes only clean-room Python 9x58 field arithmetic and bit-width calculations; does not execute compiled C or QEMU binaries."
finder_confidence: 0.96
prior_art: "Directly refutes GRV-176345 (which tested only x86-64 -O1..-Os where 9x58 t0..t8 fit in 16 64-bit registers with 0 stack spills) and GRV-115000 (which left 9x58 spilling unmeasured as compiler-dependent), and directly answers LEAD-auto-GRV-099841-2 (derived from GRV-099841, asking whether 9x58 p521_fe_impl_half spills t0..t8 under high register pressure). Contrasts with GRV-172436 (which showed 21x25 clang-18 half's t[20] slot was overwritten by normalizes_to_zero; here 9x58 GCC half overhangs normalizes_to_zero by 8 B and survives) and is distinct from FND-185419 and FND-302634 (both covering 21x25 field_21x25_impl.h spills outside cleared t[21])."
---

## What the text says
In p521/src/field_21x25_impl.h (lines 41-130 and 406-419), all five normalize and half helpers copy limbs into local array t and wipe it with secp256k1_memclear_explicit. In p521/src/field_9x58_impl.h (lines 43-157 and 443-461), the five matching helpers copy limbs into scalar locals t0 through t8 without calling secp256k1_memclear_explicit. p521/README.md (lines 74-75) states secret temporaries are wiped.

## The issue
This finding is about the libsecp521r1 C library, not the SHRINCS scheme. Because p521/src/field_9x58_impl.h omits secp256k1_memclear_explicit in all five helpers, ARM Cortex-M0 GCC builds (-O1, -O2, -O3, -Os) spill 64 to 84 bytes of secret field limbs onto the stack with zero clearing calls. Seventy-two bytes from tail p521_fe_impl_normalizes_to_zero and an 8-byte overhang from p521_fe_impl_half survive p521_gej_impl_add_ge and p521_ecmult_gen.

## Does it matter
Secret Jacobian coordinates remain in freed stack memory after p521_gej_impl_add_ge and p521_ecmult_gen return. Reading them requires a separate local stack-disclosure flaw, and deeper callers such as secp521r1_ec_pubkey_create later overwrite that depth during inversion.

## What would fix it
Store the nine limbs in a local array and call secp256k1_memclear_explicit in all five 9x58 helpers, or scrub the stack frame in an assembly wrapper on register-constrained targets.

## Words I introduce
None.

## Detailed Analysis

### Root Cause: Source-Level Omission of `secp256k1_memclear_explicit` Across All Five `9x58` Routines
In `p521/src/field_21x25_impl.h`, every normalization and halving routine copies the field element into a local array `uint32_t t[21]` and explicitly wipes it before returning:
- `p521_fe_impl_normalize` (`L41-68`, `secp256k1_memclear_explicit(t, sizeof(t))` at `L67`)
- `p521_fe_impl_normalize_weak` (`L70-82`, wipe at `L81`)
- `p521_fe_impl_normalize_var` (`L84-109`, wipe at `L108`)
- `p521_fe_impl_normalizes_to_zero` (`L111-130`, wipe at `L127`)
- `p521_fe_impl_half` (`L406-419`, wipe at `L418`)

In `p521/src/field_9x58_impl.h`, the corresponding five routines copy all nine 64-bit limbs (`72 B`) into nine scalar locals `uint64_t t0..t8` and call `secp256k1_memclear_explicit` **nowhere**:
- `p521_fe_impl_normalize` (`L43-82`)
- `p521_fe_impl_normalize_weak` (`L84-101`)
- `p521_fe_impl_normalize_var` (`L103-137`)
- `p521_fe_impl_normalizes_to_zero` (`L139-157`)
- `p521_fe_impl_half` (`L443-461`)

On x86-64 (16 64-bit GPRs), `gcc 13.3.0 -O2` holds all nine `uint64_t` limbs in registers (`0` `%rsp` references in all five functions), which is why prior x86-64 audits (`GRV-176345`, `GRV-115000`) observed no optimized stack residue. On ARM Cortex-M0 (`-mcpu=cortex-m0 -mthumb`), Thumb-1 provides only eight low 32-bit registers (`r0-r7`), while nine `uint64_t` limbs require 18 32-bit words. Compiling unmodified `p521/src/secp521r1.c` with `arm-none-eabi-gcc 13.2.1 -mcpu=cortex-m0 -mthumb -DUSE_FORCE_WIDEMUL_INT128_STRUCT` across **all four release optimization levels (`-O1`, `-O2`, `-O3`, `-Os`)** forces GCC to spill 16 to 21 32-bit words (`64–84 B`) of secret field limbs onto the stack in every single one of the five functions, with **zero `bl` calls** (zero `memset` / `secp256k1_memzero_explicit` calls) before returning. By contrast, compiling the same source with the `21x25` backend (`-DUSE_FORCE_WIDEMUL_INT64`) under the same Cortex-M0 GCC emits an explicit epilogue `bl 0 <memset>` in all five routines.

### Complete ARM Cortex-M0 Verification Matrix (`arm-none-eabi-gcc 13.2.1` & `clang-18`)
Pure release builds of unmodified `p521/src/secp521r1.c` (`-std=c89 -DECMULT_WINDOW_SIZE=13 -DENABLE_MODULE_EXTRAKEYS -DENABLE_MODULE_HD -DENABLE_MODULE_SCHNORRSIG -DENABLE_MODULE_SILENTPAYMENTS`, compile-only `-c` + `arm-none-eabi-objdump -dr`):

| Function (`field_9x58_impl.h`) | Compiler & Opt | Pushed Regs | `sub sp` | Total Frame | `bl` / Clear Calls | Spilled Stack Slots |
|---|---|---:|---:|---:|---:|---|
| `p521_fe_impl_normalize` (`L43-82`) | GCC 13.2.1 `-O1/-O2/-O3` | 7 (`28 B`) | `68 B` | `96 B` | `0` | 16 slots (`64 B`, `[sp+0..60]`) |
| `p521_fe_impl_normalize` (`L43-82`) | GCC 13.2.1 `-Os` | 5 (`20 B`) | `92 B` | `112 B` | `0` | 21 slots (`84 B`, `[sp+0..76, 84]`) |
| `p521_fe_impl_normalize_weak` (`L84-101`) | GCC 13.2.1 `-O1/-O2/-O3` | 5 (`20 B`) | `76 B` | `96 B` | `0` | 18 slots (`72 B`, `[sp+0..68]`) |
| `p521_fe_impl_normalize_weak` (`L84-101`) | GCC 13.2.1 `-Os` | 5 (`20 B`) | `68 B` | `88 B` | `0` | 16 slots (`64 B`, `[sp+0..60]`) |
| `p521_fe_impl_normalize_var` (`L103-137`) | GCC 13.2.1 `-O1` / `-Os` | 5 (`20 B`) | `76 B` | `96 B` | `0` | 18 slots (`72 B`, `[sp+0..68]`) |
| `p521_fe_impl_normalize_var` (`L103-137`) | GCC 13.2.1 `-O2/-O3` | 6 (`24 B`) | `64 B` | `88 B` | `0` | 16 slots (`64 B`, `[sp+0..60]`) |
| `p521_fe_impl_normalizes_to_zero` (`L139-157`) | GCC 13.2.1 `-O1/-O2/-O3` | 6 (`24 B`) | `72 B` | `96 B` | `0` | 18 slots (`72 B`, `[sp+0..68]`, 8/9 limbs = 463 bits) |
| `p521_fe_impl_normalizes_to_zero` (`L139-157`) | GCC 13.2.1 `-Os` | 5 (`20 B`) | `68 B` | `88 B` | `0` | 16 slots (`64 B`, `[sp+0..60]`, `t0..t7` = 464 bits) |
| `p521_fe_impl_half` (`L443-461`) | GCC 13.2.1 `-O1/-O2/-O3` | 7 (`28 B`) | `76 B` | `104 B` | `0` | 18 slots (`72 B`, `[sp+0..68]`, 8/9 limbs + mask) |
| `p521_fe_impl_half` (`L443-461`) | GCC 13.2.1 `-Os` | 5 (`20 B`) | `76 B` | `96 B` | `0` | 18 slots (`72 B`, `[sp+0..68]`, all 9 limbs = 521 bits) |
| `p521_fe_impl_normalize_var` (`L103-137`) | `clang-18` `-O1/-O2/-O3/-Os` | 5 (`20 B`) | `108 B` | `128 B` | `0` | 27 slots (`108 B`, `[sp+0..104]`) |
| `p521_fe_impl_normalize` / `normalizes_to_zero` | `clang-18` `-Os` | 5 (`20 B`) | `72 B` / `60 B` | `92 B` / `80 B` | `0` | 18 slots (`72 B`) / 15 slots (`60 B`) |
| All 5 routines (`field_21x25_impl.h`, control) | GCC 13.2.1 `-O2/-O3` (`21x25`) | 3–9 | `88–156 B` | `104–192 B` | `memset` in all 5 | Explicit `bl 0 <memset>` on `t[21]` |
| All 5 routines (`field_9x58_impl.h`, control) | x86-64 GCC 13.3.0 `-O2` | — | `0 B` | `0 B` | `0` | `0` `%rsp` refs (all limbs stay in registers) |

### Instruction-Level Limb Mapping & Survival Through `p521_gej_impl_add_ge -> p521_ecmult_gen`
Tracing the exact Thumb-1 disassembly in `cm0_gcc_9x58_O2.o` (identical instructions in `-O3`, and matching slot layout in `-O1` and `-Os`):

1. **`p521_fe_impl_normalizes_to_zero` (`0x718`, `-O2/-O3`):**
   - Prologue (`0x718–0x72c`): `push {r4, r5, r6, r7, lr}` + `push {lr}` (`24 B`) and `sub sp, #72` (`96 B` total frame).
   - Final unwiped slot contents before `add sp, #72; pop ... pc` (`0x8ce–0x8d4`), with **zero `bl` calls**:
     - `[sp+0..7]` (`0x782/0x784`): `t0 = r->n[0] + (r->n[8] >> 57)`
     - `[sp+8..15]` (`0x792/0x794`): `t1 = r->n[1] + (t0 >> 58)`
     - `[sp+16..23]` (`0x75e/0x764`): `r->n[8] & P521_FE_TOPM` (57 bits)
     - `[sp+24..31]` (`0x7a2/0x7a4`): `t3 = r->n[3] + (t2 >> 58)` (overwriting initial `r->n[2]`; `t2` remains in `r0:r1`)
     - `[sp+32..39]` (`0x7b2/0x7b4`): `t4`
     - `[sp+40..47]` (`0x7c2/0x7c4`): `t5`
     - `[sp+48..55]` (`0x7de/0x7e0`): `t6`
     - `[sp+56..63]` (`0x7e2/0x7e4`): `t7`
     - `[sp+64..71]` (`0x756/0x758`): pre-carry `r->n[7]`
   - Total: all 18 32-bit slots (`72 B`), exposing **8 of 9 carried limbs (`7 * 58 + 57 = 463` independent secret bits)** of `r->z`. At `-Os` (`0x86c`, `sub sp, #68`, `88 B` total frame), `[sp+0..63]` holds carried `t0..t7` (**8 of 9 limbs = `8 * 58 = 464` secret bits**, `64 B`).

2. **`p521_fe_impl_half` (`0xe94`, `-O2`; identical at `0xd88`, `-O3`):**
   - Prologue (`0xe94–0xea4`): `push {r4, r5, r6, r7, lr}` + `push {r7, lr}` (`28 B`) and `sub sp, #76` (`104 B` total frame).
   - Final unwiped slot contents before `add sp, #76; pop ... pc` (`0x1090–0x1098`), with **zero `bl` calls**:
     - `[sp+0..7]` (`0xf12/0xf14`): `t2 = r->n[2] + (P521_FE_M & mask)` (overwriting initial `r->n[1]`)
     - `[sp+8..47]` (`0xf46..0xf4c`, `0xf1e..0xf3c`): `t3..t7 + one`
     - `[sp+48..55]` (`0xf60/0xf62`): `t8 + (P521_FE_TOPM & mask)`
     - `[sp+56..63]` (`0xef2/0xef4`): original `t0 = r->n[0]`
     - `[sp+64..71]` (`0xefe/0xf00`): `mask = -(t0 & 1)`
   - At `-Os` (`0x1112`, `push {r4-r7, lr}` `20 B` + `sub sp, #76` = `96 B` total frame), `[sp+0..7]` holds `t1 = r->n[1] + (P521_FE_M & mask)`, `[sp+8..63]` hold `t2..t8 + one`, and `[sp+64..71]` holds `r->n[0]` (all 9 limbs = full `521` bits across `72 B`).

3. **Verified Stack-Depth Survival Past `p521_gej_impl_add_ge` and `p521_ecmult_gen`:**
   - In `p521/src/group_impl.h:798-805`, `p521_gej_impl_add_ge` invokes `p521_fe_impl_half(&r->y)` (`L798`) and ends with `r->infinity = p521_fe_impl_normalizes_to_zero(&r->z)` (`L804`) as its **literal last `bl` instruction** across all four opt levels (`-O1`, `-O2`, `-O3`, `-Os`).
   - Because `p521_fe_impl_half`'s total frame (`104 B` at `-O1/-O2/-O3`; `96 B` at `-Os`) exceeds `p521_fe_impl_normalizes_to_zero`'s total frame (`96 B` at `-O1/-O2/-O3`; `88 B` at `-Os`, with intermediate `p521_fe_impl_cmov` at `-Os` using only `48 B`) by **exact `8 B`**, `p521_fe_impl_half`'s bottom 8 bytes (`[sp+0..7]`, holding `t2 + one` at `-O1/-O2/-O3` or `t1 + one` at `-Os` — 58+ secret bits of `r->y`) lie strictly below `normalizes_to_zero`'s frame and are **never overwritten** when `normalizes_to_zero` runs!
   - In `p521/src/ecmult_gen_impl.h:106-112`, `p521_ecmult_gen` calls `p521_gej_impl_add_ge(r, r, &ecmult_gen_ctx->ge_offset)` (`L106`, whose own frame is `1120 B` `-O1`, `1128 B` `-O2`, `1448 B` `-O3`, `1048 B` `-Os`) followed solely by the four small epilogue `memset`/`secp256k1_memzero_explicit` calls (`L108-111`, stack depth `<= 24 B`). Those epilogue clears never descend past `p521_gej_impl_add_ge`'s `> 1 KB` frame. Consequently, upon return from `p521_ecmult_gen`, **all `72 B` (`64 B` `-Os`) of `p521_fe_impl_normalizes_to_zero`'s spilled `r->z` limbs PLUS the `8 B` overhang (`[sp+0..7]`) from `p521_fe_impl_half`'s `r->y` limb remain completely intact on the freed stack**.

### Honest Caveats & Scope Boundaries
1. **Deeper public callers overwrite that depth:** Inside `secp521r1_ec_pubkey_create_helper` (`cm0_gcc_9x58_O2.o`), `p521_ecmult_gen` (`720 B`) -> `p521_gej_impl_add_ge` (`1128 B`) -> `p521_fe_impl_half` (`104 B`) reaches `1952 B` below the helper's stack pointer, whereas the subsequent affine conversion `p521_fe_impl_inv` (`160 B`) -> `p521_modinv64` (`1192 B`) -> `p521_modinv64_update_de_62` (`744 B`) descends to `2096 B` and overwrites that stack region before `secp521r1_ec_pubkey_create` returns. Persistence is therefore anchored strictly on direct return from `p521_gej_impl_add_ge`, `p521_ecmult_gen`, and the five `9x58` helpers (plus preemption/interrupt windows prior to `p521_fe_impl_inv`).
2. **Compile-only verification:** Verified via `arm-none-eabi-objdump -dr` disassembly of pure release ELF objects (`secp521r1.o`) and pure-Python `9x58` field arithmetic, without bare-metal Cortex-M0 hardware or QEMU execution.
3. **x86-64 clean control:** On x86-64 `gcc 13.3.0 -O2`, all five `9x58` routines have `0` `%rsp` references because 16 64-bit registers suffice to hold `t0..t8`, explaining why `GRV-176345` saw no optimized x86-64 spills.

### Refutation & Distinction from Prior Art
- **Directly refutes `GRV-176345` and `GRV-115000`:** `GRV-176345` measured only x86-64 (`-O1..-Os`) and concluded `9x58` limbs do not reach the stack under optimization; `GRV-115000` dismissed `9x58` spilling as unmeasured and compiler-dependent. On ARM Cortex-M0 GCC, all five `9x58` routines spill `64–84 B` at every release optimization level (`-O1`, `-O2`, `-O3`, `-Os`) with zero clearing calls.
- **Directly answers `LEAD-auto-GRV-099841-2` (derived from `GRV-099841`):** Confirms that omitting `secp256k1_memclear_explicit` on `t0..t8` in `9x58` `p521_fe_impl_half` causes real register spills (`72 B`, 18 slots) under high register pressure, with an 8-byte overhang surviving `p521_gej_impl_add_ge` and `p521_ecmult_gen`.
- **Contrasts with `GRV-172436` and distinct from `FND-185419` / `FND-302634`:** `GRV-172436`, `FND-185419`, and `FND-302634` all examined the `21x25` backend (`field_21x25_impl.h`, which calls `secp256k1_memclear_explicit(t, sizeof(t))`), where `GRV-172436` found `clang-18` `21x25` `half`'s spilled `t[20]` was overwritten by `normalizes_to_zero`. Here, `field_9x58_impl.h` omits `secp256k1_memclear_explicit` at source level across all five routines, and under Cortex-M0 GCC `half` overhangs `normalizes_to_zero` by `8 B` so both routines leave surviving secret limbs past `p521_ecmult_gen`.

See `evidence/field_9x58_missing_memclear_cm0_gcc_repro.md` for exact compiler commands, complete frame-size calculations, pure-Python 9x58 bit-width verification, and verbatim Thumb-1 disassembly excerpts.
