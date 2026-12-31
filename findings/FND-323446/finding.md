---
id: "FND-323446"
type: "finding"
title: "Clang spills 393 to 489 bits of tweaked secret key sk on ARM Cortex-M0 in secp521r1_keypair_tweak_add"
summary: "On ARM Cortex-M0 under Clang 18 (-O2/-O3) and Clang 22 (-O1/-O2/-O3), hoisting p521_scalar_is_zero loads across p521_scalar_clear(&term) in secp521r1_keypair_tweak_add spills 393 to 489 non-trivial bits of the tweaked signing key sk into unwiped stack slots below cleared buffers."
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
task: "TASK-995510"
lease: "LSE-371642"
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/modules/extrakeys/main_impl.h"
    blob: "7816ab856a9da5ae98e15dbf68fcd644b8305c80"
    lines: "82-127"
    symbol: "secp521r1_keypair_tweak_add"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modules/extrakeys/main_impl.h#L82-L127"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/p521_impl.h"
    blob: "96863a2cd061c76388cd4fe181b1edc6cbefa648"
    lines: "659-667"
    symbol: "secp521r1_ec_seckey_tweak_add_helper"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/p521_impl.h#L659-L667"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/include/secp521r1_extrakeys.h"
    blob: "8a1ad7a94b38d693fd42cca67d46bd76a3df6a2a"
    lines: "35-40"
    symbol: "secp521r1_keypair_tweak_add"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/include/secp521r1_extrakeys.h#L35-L40"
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
    target: "COD-ext-libsecp521r1-schnorr-nonces-protections"
  - type: "cites"
    target: "GRV-076621"
  - type: "cites"
    target: "FND-110796"
  - type: "cites"
    target: "FND-106428"
  - type: "cites"
    target: "FND-107998"
  - type: "cites"
    target: "FND-155976"
  - type: "cites"
    target: "FND-110830"
targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-schnorr-nonces-protections"]
finding_type: "impl-bug"
claim: "In rbitcoin-org/libsecp521r1 at commit 5576d1da62415864b2046e0e208ad63f89d95258, secp521r1_keypair_tweak_add (p521/src/modules/extrakeys/main_impl.h:82-127, declared at p521/include/secp521r1_extrakeys.h:35-40) explicitly clears sk, pk, and pub on exit (lines 123-125) and pj (line 106), while inlined secp521r1_ec_seckey_tweak_add_helper (p521/src/p521_impl.h:659-667) clears term (line 665). On pure-release (-g0, 0 DWARF sections verified via readelf -S / arm-none-eabi-readelf -S across 36 builds) ARM Cortex-M0 (thumbv6m) builds for both default 21x25 and 9x58s (-DUSE_FORCE_WIDEMUL_INT128_STRUCT), LLVM hoists all 18 32-bit loads of p521_scalar_is_zero(&sk) across the memset/__aeabi_memclr8 call clearing term, spilling 13 to 16 half-limbs of the tweaked signing private key sk' = (sk + tweak) mod n into unwiped low stack slots strictly below cleared pub/sk/pk: Clang 22.1.8 (zig cc 0.17.1 -g0 -O1/-O2/-O3, byte-identical on 21x25) spills 489 non-trivial bits (15x32 + 9 bits of d[8].lo, excluding d[8].hi == 0) at [sp+0..60] with 0 later overwrites strictly below cleared pub/sk/pk ([sp+356..735]) (393 bits on 9x58s built-context at [sp+4..52], 457 bits on context_static at [sp+4..60]); Ubuntu Clang 18.1.3 -O3 spills 457 non-trivial bits at [sp+16..72] (excluding [sp+76] = d[8].hi == 0) with 0 overwrites (457 bits on 9x58s at [sp+4..60]); Clang 18.1.3 -O2 spills 393 non-trivial bits at [sp+12..60] on the built-context ecmult_gen path and 425 bits (+ [sp+64]) on context_static (same 393/425 bits on 9x58s at [sp+8..44, 52..60] / + [sp+64]). The spill fires before the ecmult_gen_context_is_built branch on both built-context and static-context paths, independent of p521_scalar_set_b66_seckey (FND-110830) and p521_ecmult wNAF (FND-110796). Clean controls arm-none-eabi-gcc 13.2.1 (all 16 Cortex-M0/M3 x 21x25/9x58s x -O1/-O2/-O3/-Os builds), Clang 18 -O1/-Os, Clang 22 -Os, and ARM Cortex-M3 (-O2/-O3) spill 0 secret bits of sk'. Refutes GRV-076621 at compiled Cortex-M0 assembly/disassembly level."
claimed_severity: "low"
severity_argument: "Fits the low row of policy/severity.yaml ('A deviation with no plausible path to a broken property; defence-in-depth suggestions; edge-case non-interoperability with no security effect') and matches accepted libsecp521r1 compiler stack-spill findings: explicit secp256k1_memclear_explicit calls on sk, pk, pub, pj, and term in secp521r1_keypair_tweak_add are bypassed on ARM Cortex-M0 Clang release builds, leaving 393 to 489 non-trivial bits of the 521-bit tweaked signing key sk' (up to 93.9% of the key, missing only a single 32-bit half sk'.d[0].hi) in unwiped stack slots below cleared buffers upon function return. Bounded to low because recovering freed stack memory requires a secondary local stack-disclosure primitive (uninitialized stack reuse, crash dump, or interrupt/debug memory read) and clean controls exist (arm-none-eabi-gcc 13.2.1, Clang -Os, Clang 18 -O1, and Cortex-M3)."
assumptions:
  - "rbitcoin-org/libsecp521r1 is compiled for ARM Cortex-M0 (thumbv6m) with Clang 18.1.3 (-O2 or -O3) or Clang 22.1.8 (-O1, -O2, or -O3) on either default 21x25 or 9x58s (-DUSE_FORCE_WIDEMUL_INT128_STRUCT)."
  - "A local stack-disclosure defect, crash dump, DMA/debug dump, or interrupt handler reads freed stack slots below sp+76 after secp521r1_keypair_tweak_add returns (or before deeper calls overwrite them)."
  - "Static cross-compilation to Thumb assembly (-S) and ELF objects (-c, 0 DWARF sections verified via readelf -S / arm-none-eabi-readelf -S; arm-none-eabi-objdump -dr for GCC controls) plus pure Python P-521 scalar limb-width verification only; zero upstream binaries were executed."
evidence: "Statically cross-compiled unmodified pinned p521/src/secp521r1.c (commit 5576d1da62415864b2046e0e208ad63f89d95258) across 36 pure-release (-g0, 0 DWARF sections verified via readelf -S / arm-none-eabi-readelf -S) ARM Cortex-M0 and Cortex-M3 configurations (10 Clang 22.1.8 via zig cc 0.17.1, 10 Ubuntu Clang 18.1.3, and 16 arm-none-eabi-gcc 13.2.1; -O1/-O2/-O3/-Os; 21x25 and 9x58s) and audited every Thumb spill instruction, cleared buffer range, and post-spill overwrite branch directly in emitted -S assembly and arm-none-eabi-objdump -dr disassembly (evidence/cm0_clang_keypair_tweak_add_spills_repro.md), plus pure Python verification of the 521-bit scalar limb bounds (N.bit_length()==521, (N-1)>>512 == 0x1ff, d[8].hi == 0, 489/457/425/393 bit counts)."
evidence_receipts:
  - claim: "secp521r1_keypair_tweak_add (main_impl.h:82-127) calls secp521r1_ec_seckey_tweak_add_helper (p521_impl.h:659-667), which computes !p521_scalar_is_zero(sec) over all 9 64-bit limbs before p521_scalar_clear(&term), while main_impl.h:123-125 clears sk, pk, and pub on exit."
    pin_index: 0
    method: "source"
    result: "supports"
    limitations: "Static inspection of main_impl.h:82-127, p521_impl.h:659-667, eckey_impl.h:106-109, scalar_impl.h:486-494, secp521r1_extrakeys.h:35-40, and README.md:74-75 at commit 5576d1da62415864b2046e0e208ad63f89d95258."
  - claim: "Static -g0 cross-compilation (36 builds, 0 DWARF sections) confirms 489/457/393-425 surviving non-trivial sk' bits below cleared pub/sk/pk on Cortex-M0 Clang 22 (-O1/-O2/-O3) and Clang 18 (-O2/-O3), vs 0 bits on all 16 arm-none-eabi-gcc 13.2.1 builds, Clang -Os, Clang 18 -O1, and Cortex-M3."
    pin_index: 0
    method: "derivation"
    result: "supports"
    limitations: "Compile-only static cross-compilation (-S/-c) and assembly/arm-none-eabi-objdump disassembly with zero binary or hardware execution; exploitation requires a secondary local stack-disclosure primitive."
    evidence_path: "findings/FND-323446/evidence/cm0_clang_keypair_tweak_add_spills_repro.md"
  - claim: "Executed pure-Python P-521 scalar bit-accounting check confirms N.bit_length()==521, (N-1)>>512==0x1ff (9 non-trivial bits in d[8].lo), d[8].hi==0 identically, and exact surviving bit counts 489 (15x32+9), 457 (14x32+9), 425 (13x32+9), and 393 (12x32+9)."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Directly verifies P-521 scalar order limb-width bounds and non-trivial bit accounting in Python; spill slot mapping relies on the compile-only assembly/disassembly receipt above."
    evidence_path: "findings/FND-323446/evidence/cm0_clang_keypair_tweak_add_spills_repro.md"
finder_confidence: 0.97
prior_art: "Refutes GRV-076621 at compiled ARM Cortex-M0 assembly/disassembly level (GRV-076621 audited source-level clearing of pj, sk, pk, and pub in secp521r1_keypair_tweak_add without examining compiled register spills). Strictly distinct from FND-110796 (p521_ecmult wNAF residue on non-built context_static only), FND-106428 (variable-time wNAF on context_static), FND-107998 (aliased tweak66 inside keypair->data), FND-155976 (SPARC V8 branch lowering of !ret), and FND-110830 (p521_scalar_set_b66_seckey spills in seckey_verify and seckey_negate)."
---

## What the text says
In `p521/src/modules/extrakeys/main_impl.h` (lines 82-127), `secp521r1_keypair_tweak_add` loads a keypair, adds `tweak66` via `secp521r1_ec_seckey_tweak_add_helper` (`p521/src/p521_impl.h`, lines 659-667), updates the keypair, and explicitly clears `sk`, `pk`, and `pub` on exit (lines 123-125). The public declaration sits in `p521/include/secp521r1_extrakeys.h` (lines 35-40), and `p521/README.md` (lines 74-75) states secret temporaries are wiped.

## The issue
This finding is about the `libsecp521r1` C library, not the SHRINCS scheme. When compiled for ARM Cortex-M0 with Clang at `-O2` or `-O3` (and `-O1` on Clang 22), the compiler hoists `p521_scalar_is_zero` loads of the tweaked private key `sk` across `p521_scalar_clear(&term)` and spills 13 to 16 half-limbs into unwiped stack slots strictly below all cleared buffers, leaving 393 to 489 non-trivial bits of `sk` after return.

## Does it matter
Explicit stack clearing in `secp521r1_keypair_tweak_add` fails to scrub up to 489 of 521 bits of the tweaked signing key on Cortex-M0 Clang release builds, firing on both the built-context constant-time path and the static-context path. A local stack-disclosure defect, crash dump, or interrupt read can recover nearly the entire signing key from freed stack memory.

## What would fix it
Insert an optimization barrier around `p521_scalar_is_zero` inside `secp521r1_ec_seckey_tweak_add_helper` so `sk` limbs are not hoisted across `p521_scalar_clear(&term)`, compile with `-Os` on Cortex-M0, or zero the callee stack frame in an assembly wrapper before returning.

## Words I introduce
None.

## Detailed Analysis

### Root Cause: Hoisting `p521_scalar_is_zero(&sk)` Across `p521_scalar_clear(&term)` on Thumb-1
In `p521/src/modules/extrakeys/main_impl.h:82-127`, `secp521r1_keypair_tweak_add` loads the secret scalar `sk` and public point `pk`, zeroes `keypair`, calls `secp521r1_ec_seckey_tweak_add_helper(&sk, tweak66)` (line 99), computes the tweaked keypair on either the constant-time `ecmult_gen` path (lines 100-111) or the `secp521r1_context_static` fallback path (lines 112-121), and explicitly wipes `sk`, `pk`, and `pub` on exit (lines 123-125).

The inlined helper (`p521/src/p521_impl.h:659-667`, calling `p521_eckey_privkey_tweak_add` at `p521/src/eckey_impl.h:106-109`) executes:
```c
static int secp521r1_ec_seckey_tweak_add_helper(p521_scalar *sec, const unsigned char *tweak66) {
    p521_scalar term;
    int overflow = 0;
    int ret = 0;
    p521_scalar_set_b66(&term, tweak66, &overflow);
    ret = (int)(!overflow) & p521_eckey_privkey_tweak_add(sec, &term);
    p521_scalar_clear(&term);
    return ret;
}
```
where `p521_eckey_privkey_tweak_add` runs `p521_scalar_add(key, key, tweak); return !p521_scalar_is_zero(key);`, and `p521_scalar_is_zero` (`p521/src/scalar_impl.h:486-494`) bitwise-ORs all nine 64-bit limbs `sk.d[0..8]` (18 32-bit half-limbs on 32-bit ARM). For any reduced NIST P-521 scalar `0 <= sk' < n < 2^521`, `d[8].hi == 0` identically and `d[8].lo` holds at most `9` non-trivial bits (`bits 512..520`, maximum `0x1ff`).

When targeting ARM Cortex-M0 (`thumbv6m`, which exposes only 8 low Thumb-1 general-purpose registers `r0`–`r7` to 16-bit `ldr`/`str`/`orrs` instructions), LLVM schedules all 18 32-bit loads of the freshly computed tweaked private key `sk' = (sk + tweak) mod n` **before** the ABI call `memset(&term, 0, 72)` / `__aeabi_memclr8(&term, 72)` (because `term` and `sk` do not alias), while deferring the OR-reduction until **after** that call. Because `r0`–`r3` are caller-saved and only `r4`–`r6` are available to survive the call, the register allocator spills **16 to 17 32-bit half-limbs of `sk'`** into compiler spill slots at the bottom of the stack frame, strictly below every explicitly cleared C local (`pub`, `sk`, `pk`, `term`, `pj`). Neither the `memset` / `__aeabi_memclr8` calls nor any subsequent instructions inside `secp521r1_keypair_tweak_add` overwrite the surviving spill slots, and no pointer into those spill slots is ever passed to any callee.

Because this spill executes right after `p521_scalar_add` and **before** the `p521_ecmult_gen_context_is_built(&ctx->ecmult_gen_ctx)` branch (line 100), it fires unconditionally on **both** the normal constant-time built-context `ecmult_gen` path and the `secp521r1_context_static` path (and even when `tweak66` overflows so `ret == 0` and `keypair` is zeroed via `secp256k1_memczero`). It is completely independent of `p521_scalar_set_b66_seckey` (`FND-110830`) and `p521_ecmult` wNAF (`FND-110796`).

### Exact Pure-Release (`-g0`) Assembly & ELF Verification (36 Builds)

All **36** compiled object files (`.o`) were verified to contain **0 `.debug_*` sections** via `readelf -S` / `arm-none-eabi-readelf -S`, and all spill/overwrite audits were performed directly on the emitted `-S` Thumb assembly and `arm-none-eabi-objdump -dr` disassemblies (zero binary execution).

#### 1. `clang-22` (`clang 22.1.8` via `zig cc 0.17.1`, `-g0`, `-O1`/`-O2`/`-O3` byte-identical `.o` and `.s`, default `21x25`)
- **Frame layout:** `740` B (`sub sp, #508; sub sp, #232`, `760` B including `push {r4, r5, r6, r7, lr}`).
- **Explicitly cleared locals (all strictly above `[sp+0..60]`):**
  - `pub` (132 B): `[sp+356..487]` (cleared via `memset(..., 0, 132)`)
  - `sk` (72 B): `[sp+488..559]` (cleared via `memset(..., 0, 72)`)
  - `pk` (172 B): `[sp+564..735]` (cleared via `memset(..., 0, 172)`)
- **Spill sequence (immediately after `bl p521_scalar_add` and before `bl memset` for `term`):**
  - Loads all 18 32-bit words of `sk'` from `[sp+488..556]`, keeps only `sk'.d[0].hi` (`[sp+492]`) in `r5`, and spills the other 17 words to `[sp+0..64]`.
  - `[sp+64]` holds `sk'.d[8].hi` (identically `0` for any reduced 521-bit scalar, and also overwritten in `.LBB61_4`).
  - **`[sp+0..60]` (16 consecutive 32-bit slots) have 0 later overwrites anywhere in the function:**
    - `[sp+0]` = `sk'.d[0].lo` (32 bits)
    - `[sp+4..28]` = `sk'.d[1..7].lo` (7 × 32 = 224 bits)
    - `[sp+32]` = `sk'.d[8].lo` (**9 non-trivial bits**, bits `512..520`, since `sk' < n < 2^521`)
    - `[sp+36..60]` = `sk'.d[1..7].hi` (7 × 32 = 224 bits)
- **Exact surviving non-trivial bits:** `15 × 32 + 9 = 489` bits of the 521-bit tweaked signing key `sk'` (missing only the 32-bit half `sk'.d[0].hi` kept in `r5`; `489 + 32 = 521`).
- **`9x58s` backend (`-DUSE_FORCE_WIDEMUL_INT128_STRUCT`, `-g0`, `-O1`/`-O2`/`-O3` byte-identical `.o` and `.s`):** Frame `764` B (`sub sp, #508; sub sp, #256`). Spills 16 words (`d[1..8].lo` at `[sp+4..32]`, `d[1..8].hi` at `[sp+36..64]`) strictly below cleared `pub` `[sp+328..459]`, `sk` `[sp+464..535]`, `pk` `[sp+536..687]`. On the built-context path (`.LBB61_4`), `[sp+56, 60, 64]` are later overwritten, leaving `[sp+4..52]` = **`393` non-trivial bits** (`12 × 32 + 9`, 0 overwrites); on `context_static` (which bypasses `.LBB61_4`), `[sp+56, 60]` also survive, leaving `[sp+4..60]` = **`457` non-trivial bits** (excluding `[sp+64] = d[8].hi == 0`).

#### 2. `clang-18` (`Ubuntu clang 18.1.3`, `-g0 -O3`, default `21x25`)
- **Frame layout:** `812` B (`sub sp, #508; sub sp, #304`, `832` B total). Cleared locals: `pub` `[sp+96..227]`, `sk` `[sp+232..303]`, `pk` `[sp+304..475]`, `term` `[sp+480..551]`.
- **Spill sequence (between `bl p521_scalar_add` and `bl __aeabi_memclr8`):**
  - Keeps `sk'.d[0].lo` in `r4` and `sk'.d[0].hi` in `r6`, spilling 16 words (`d[1..8].lo` at `[sp+16..44]`, `d[1..8].hi` at `[sp+48..76]`).
  - `[sp+76]` holds `sk'.d[8].hi == 0` (excluded).
  - **`[sp+16..72]` (15 consecutive 32-bit slots) have 0 later overwrites anywhere in the function:** `d[1..7].lo` (`[sp+16..40]`), `d[8].lo` (`[sp+44]`, 9 non-trivial bits), and `d[1..7].hi` (`[sp+48..72]`).
- **Exact surviving non-trivial bits:** `14 × 32 + 9 = 457` bits on both built-context and `context_static` paths (`9x58s` `-O3`: frame `756` B, identical **`457` bits** at `[sp+4..60]` strictly below cleared `pub`/`sk`/`pk` `[sp+320..679]`, with only `[sp+64] = d[8].hi == 0` overwritten in `.LBB57_4`).

#### 3. `clang-18` (`Ubuntu clang 18.1.3`, `-g0 -O2`, default `21x25`)
- **Frame layout:** `812` B (`sub sp, #508; sub sp, #304`, `832` B total). Cleared locals: `pub` `[sp+96..227]`, `sk` `[sp+232..303]`, `pk` `[sp+304..475]`.
- **Spill sequence (between `bl p521_scalar_add` and `bl __aeabi_memclr8`):**
  - Spills 16 words (`d[1..7].lo` at `[sp+12..36]`, `d[8].lo` at `[sp+40]`, `d[1..6].hi` at `[sp+44..64]`, `d[7].hi` at `[sp+68]`, `d[8].hi` at `[sp+80]`).
  - `[sp+80]` (`d[8].hi == 0`) and `[sp+68]` (`d[7].hi`) are overwritten on both paths (`.LBB61_4` built-context and `.LBB61_13`/`.LBB61_18` static-context); `[sp+64]` (`d[6].hi`) is overwritten in `.LBB61_4` (built-context `p521_ecmult_gen` path) only.
  - **`[sp+12..60]` (13 slots) have 0 later overwrites:** `d[1..7].lo` (`[sp+12..36]`), `d[8].lo` (`[sp+40]`, 9b), `d[1..5].hi` (`[sp+44..60]`).
- **Exact surviving non-trivial bits:** **`393` bits** (`12 × 32 + 9`) on the built-context `ecmult_gen` path, and **`425` bits** (`393 + 32` including `[sp+64] = d[6].hi`) on `context_static` (`9x58s` `-O2`: frame `764` B, same **`393` / `425` bits** at `[sp+8..44, 52..60]` / `+ [sp+64]`, with `[sp+64]` overwritten only in built-context `.LBB60_4`).

#### 4. Clean Controls: `arm-none-eabi-gcc 13.2.1` (16 Builds), Clang `-Os` / `-O1`, and Cortex-M3
Across all 16 `arm-none-eabi-gcc (15:13.2.rel1-2) 13.2.1 20231009 -g0` builds (`cortex-m0` and `cortex-m3` × `21x25` and `9x58s` × `-O1/-O2/-O3/-Os`, verified via `arm-none-eabi-objdump -dr`), GCC spills **0 secret scalar bits**:
- **`-O1` and `-Os` (8 builds):** Leaves `secp521r1_ec_seckey_tweak_add_helper` uninlined and calls out-of-line `bl <p521_scalar_is_zero>` followed by `bl <p521_scalar_clear>` (0 stack spills).
- **`-O2` (4 builds):** Leaves `secp521r1_ec_seckey_tweak_add_helper` uninlined and executes a rolled 9-iteration 64-bit OR-reduction loop (`r4`/`r5`) **before** `bl <memset>` (`term`) with 0 stack stores.
- **`-O3` (4 builds):** Inlines the helper into `secp521r1_keypair_tweak_add` and performs the full 18-word OR-reduction directly in `r1`/`r2`/`r3` (`0x17da0..0x17de6` on Cortex-M0 `21x25`) **before** `bl <memset>`, storing only the 1-bit `ret` flag (`str r2, [sp, #4]` on Cortex-M0; `str r3, [sp, #0]` on Cortex-M3).

### Complete Pure-Release (`-g0`) Verification Matrix (36 Builds, 0 DWARF Sections Each)
| Compiler & Flags | CPU | Backend | Cleared Buffer Range | Surviving Unwiped Slots | Surviving Non-Trivial Bits of `sk'` |
|---|---|---|---|---|---|
| `clang-22` (`zig cc 0.17.1 -g0`) `-O1/-O2/-O3` (3 builds) | Cortex-M0 | `21x25` (default) | `[sp+356..735]` | `[sp+0..60]` (0 overwrites) | **489 bits** (`15×32 + 9b`) |
| `clang-22` (`zig cc 0.17.1 -g0`) `-O1/-O2/-O3` (3 builds) | Cortex-M0 | `9x58s` | `[sp+328..687]` | `[sp+4..52]` (built) / `[sp+4..60]` (static) | **393 bits** (built) / **457 bits** (static) |
| `clang-18` (`18.1.3 -g0`) `-O3` (1 build) | Cortex-M0 | `21x25` (default) | `[sp+96..551]` | `[sp+16..72]` (0 overwrites) | **457 bits** (`14×32 + 9b`) |
| `clang-18` (`18.1.3 -g0`) `-O3` (1 build) | Cortex-M0 | `9x58s` | `[sp+320..679]` | `[sp+4..60]` (0 overwrites) | **457 bits** (`14×32 + 9b`) |
| `clang-18` (`18.1.3 -g0`) `-O2` (1 build) | Cortex-M0 | `21x25` (default) | `[sp+96..475]` | `[sp+12..60]` (built) / `+[sp+64]` (static) | **393 bits** (built) / **425 bits** (static) |
| `clang-18` (`18.1.3 -g0`) `-O2` (1 build) | Cortex-M0 | `9x58s` | `[sp+96..455]` | `[sp+8..44, 52..60]` (built) / `+[sp+64]` (static) | **393 bits** (built) / **425 bits** (static) |
| `clang-18` (`18.1.3 -g0`) `-O1`, `-Os` (4 builds) | Cortex-M0 | `21x25`, `9x58s` | n/a | none (`-Os` leaves helper uninlined) | **0 bits** (clean control) |
| `clang-22` (`zig cc 0.17.1 -g0`) `-Os` (2 builds) | Cortex-M0 | `21x25`, `9x58s` | n/a | none (`-Os` leaves helper uninlined) | **0 bits** (clean control) |
| `clang-18`, `clang-22` `-g0 -O2/-O3` (4 builds) | Cortex-M3 | `21x25` | n/a | none | **0 bits** (clean control) |
| `arm-none-eabi-gcc 13.2.1 -g0` `-O1/-O2/-O3/-Os` (16 builds) | Cortex-M0, M3 | `21x25`, `9x58s` | n/a | none (out-of-line `-O1/-Os`, rolled loop `-O2`, 1-bit `ret` only `-O3`) | **0 bits** (clean control) |

### Honest Caveats & Scope Boundaries
1. **Architecture and compiler boundary:** The spill is specific to ARM Cortex-M0 (`thumbv6m`) under Ubuntu Clang 18.1.3 (`-O2`, `-O3`) and Clang 22.1.8 (`-O1`, `-O2`, `-O3`). All 16 `arm-none-eabi-gcc 13.2.1` builds (`-O1/-O2/-O3/-Os` across Cortex-M0/M3 and `21x25`/`9x58s`), `clang-18 -O1/-Os`, `clang-22 -Os`, and ARM Cortex-M3 (`thumbv7m`, which has full access to high registers `r8`–`r12` and 32-bit Thumb-2 `orr.w`) all spill **0 bits** of `sk'`.
2. **Exploitation boundary:** Recovering the 393 to 489 surviving bits from freed stack memory after `secp521r1_keypair_tweak_add` returns requires a secondary local stack-disclosure primitive (uninitialized stack read, crash/core dump, or interrupt/debug memory inspection). Callees invoked inside `secp521r1_keypair_tweak_add` (such as `p521_ecmult_gen`) allocate their own frames strictly below `sp` and therefore never clobber `[sp+0..72]`.

### Refutation & Distinction from Prior Art
- **Refutes `GRV-076621` at compiled ARM Cortex-M0 assembly/disassembly level:** `GRV-076621` performed a static source audit of `secp521r1_keypair_tweak_add`, confirming that named locals `pj`, `sk`, `pk`, and `pub` are cleared on every exit and noting that C-level clears do not reach register spills. Compiled pure-release (`-g0`) Cortex-M0 Clang builds demonstrate that this gap leaks 393 to 489 non-trivial bits of `sk'` on every call.
- **Strictly distinct from `FND-110796`, `FND-106428`, `FND-107998`, `FND-155976`, and `FND-110830`:** `FND-110796` and `FND-106428` affect only the unbuilt `secp521r1_context_static` fallback path (`p521_ecmult` wNAF); `FND-107998` concerns aliasing `tweak66` inside `keypair->data`; `FND-155976` concerns SPARC V8 branch lowering of `!ret`; and `FND-110830` concerns `p521_scalar_set_b66_seckey` in `seckey_verify`/`seckey_negate`. None addresses the Cortex-M0 Clang hoisting spill of `sk'` across `p521_scalar_clear(&term)` in `secp521r1_keypair_tweak_add`.

See `evidence/cm0_clang_keypair_tweak_add_spills_repro.md` for exact compiler commands across all 36 builds, zero-DWARF verification, pinned source excerpts, pure Python P-521 scalar bit-accounting verification, complete slot-by-slot mapping tables, and verbatim ARM Thumb assembly / `arm-none-eabi-objdump` disassembly.
