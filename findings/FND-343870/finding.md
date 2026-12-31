---
id: "FND-343870"
type: "finding"
title: "ARM Clang 18/22 and GCC 13 -O3 spill derived child_d outside cleared stack in secp521r1_hd_derive_priv"
summary: "In pure-release ARM Cortex-M0 and M3 -O3 builds (0 debug sections) under clang 18.1.3, clang 22.1.8, and arm-none-eabi-gcc 13.2.1, caller-frame CSE in secp521r1_hd_derive_priv spills 288-425 bits of derived child_d to unwiped stack slots below cleared buffers on normal depth 0..254 derivations."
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
      role: "SPARC & ARM Compiler Verifier"
      guardrail_encountered: false
created: "2026-12-30"
updated: "2026-12-30"
license: "MIT"
baseline: "R4"
task: "TASK-1001613"
lease: "LSE-393951"
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/modules/hd/main_impl.h"
    blob: "31370d670de098ffc26d7814324f28f8257b9b87"
    lines: "139-209"
    symbol: "secp521r1_hd_derive_priv"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modules/hd/main_impl.h#L139-L209"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/include/secp521r1_hd.h"
    blob: "5b5147b6b84c5a23363d8ae2a14ac5fedb06b9a4"
    lines: "80-98"
    symbol: "secp521r1_hd_derive_priv"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/include/secp521r1_hd.h#L80-L98"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/README.md"
    blob: "7a31248104e815790ffd60f8a6753c8530e94a42"
    lines: "74-75"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/README.md#L74-L75"
links:
  - type: "about"
    target: "IMP-ext-libsecp521r1"
  - type: "about"
    target: "COD-ext-libsecp521r1-schnorr-nonces-protections"
  - type: "cites"
    target: "FND-115198"
  - type: "cites"
    target: "FND-127402"
  - type: "cites"
    target: "FND-164272"
  - type: "cites"
    target: "GRV-133987"
  - type: "cites"
    target: "GRV-188061"
  - type: "cites"
    target: "GRV-072759"
  - type: "cites"
    target: "GRV-106910"
targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-schnorr-nonces-protections"]
finding_type: "impl-bug"
claim: "In rbitcoin-org/libsecp521r1 at commit 5576d1da62415864b2046e0e208ad63f89d95258, pure-release ARM Cortex-M0 and Cortex-M3 -O3 builds (0 .debug_* sections verified via readelf -S) using Ubuntu clang 18.1.3, Ubuntu clang 22.1.8, and arm-none-eabi-gcc 13.2.1 inline both p521_scalar_is_zero(&child_d) (p521/src/modules/hd/main_impl.h:185) and p521_scalar_get_b66(out.data + 80, &child_d) (line 193) inside secp521r1_hd_derive_priv (lines 139-209) while keeping p521_scalar_add out-of-line. Caller-frame CSE loads raw 32-bit halves of derived child_d at line 185 and spills them into anonymous stack slots strictly below every secp256k1_memclear_explicit buffer (lines 199-207) across the intervening memcpy calls (lines 188-192), with 0 subsequent overwrites before function return on every normal successful depth 0..254 derivation (hardened and non-hardened). Under standard bare-metal newlib builds, surviving untouched raw child_d halves total 425 bits (14 slots) on Cortex-M0 and 320 bits (10 slots) on Cortex-M3 for clang-18 (both 21x25 and 9x58s), 425 bits (14 slots) on Cortex-M0 and 288 bits (9 slots) on Cortex-M3 for clang-22 (both 21x25 and 9x58s), and 393 bits (13 slots) on Cortex-M0 and 416 bits (13 untouched raw slots) on Cortex-M3 for gcc-13 (21x25). Under -ffreestanding stubs, Cortex-M0 still spills 169-201 bits on clang-18/22 and 393 bits on gcc-13 (416 bits on CM3 gcc-13). Controls at -O1/-O2/-Os (all compilers) and gcc-13 9x58s -O3 leave 0 surviving spilled bits."
claimed_severity: "low"
severity_argument: "Fits the low row of policy/severity.yaml and matches accepted compiled stack-spill findings on rbitcoin-org/libsecp521r1 (FND-127402, FND-164272): 288 to 425 bits of the derived 521-bit child private key child_d survive unwiped in caller-frame stack slots on every normal depth 0..254 HD derivation on ARM Cortex-M0/M3 -O3 builds across clang 18.1.3, clang 22.1.8, and arm-none-eabi-gcc 13.2.1, contradicting p521/README.md:74-75. Bounded to low because exploitation requires post-call local RAM/stack disclosure (such as uninitialized stack reuse, DMA/debug read, or memory dump) rather than remote network access, and -O1/-O2/-Os builds are clean."
assumptions:
  - "rbitcoin-org/libsecp521r1 is compiled with -O3 for ARM Cortex-M0 or Cortex-M3 (standard bare-metal newlib or freestanding) using clang 18.1.3, clang 22.1.8, or arm-none-eabi-gcc 13.2.1 (21x25 default; clang-18/22 also affect 9x58s)."
  - "Verification is pure-release cross-compilation (0 .debug_* sections via readelf -S) and static disassembly/slot-overwrite tracing via objdump -d -r; no physical Cortex-M hardware memory dump was executed."
  - "A local adversary or post-call memory disclosure bug can inspect unzeroized caller stack memory after secp521r1_hd_derive_priv returns."
evidence: "Pure-release ARM Cortex-M0 and Cortex-M3 cross-compilation (0 .debug_* sections via readelf -S) of unmodified p521/src/secp521r1.c (commit 5576d1da62415864b2046e0e208ad63f89d95258) under clang 18.1.3, clang 22.1.8, and arm-none-eabi-gcc 13.2.1 across -O1/-O2/-O3/-Os for 21x25 and 9x58s, with exact objdump -d -r spill-slot and overwrite traces (evidence/arm_hd_derive_priv_child_d_spills_repro.md)."
evidence_receipts:
  - claim: "Pure-release ARM Cortex-M0/M3 -O3 builds (0 .debug_* sections) of unmodified secp521r1.c spill 425b/320b (clang-18), 425b/288b (clang-22), and 393b/416b (gcc-13 21x25) of derived child_d into unwiped caller-frame slots strictly below cleared buffers (out/key_id) on depth 0..254 derivations."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Pure-release object compilation and objdump -d -r slot-overwrite tracing without executing on physical Cortex-M silicon."
  - claim: "All three compilers at -O1/-O2/-Os (plus gcc-13 9x58s -O3, where p521_scalar_get_b66 remains out-of-line) leave 0 surviving spilled child_d bits, isolating the leak specifically to -O3 caller-frame CSE between p521_scalar_is_zero (L185) and inlined p521_scalar_get_b66 (L193)."
    pin_index: 0
    method: "runner"
    result: "supports"
    limitations: "Verified statically via objdump -d -r across both standard newlib and -ffreestanding builds."
finder_confidence: 0.96
prior_art: "Live MCP duplicate_check returned duplicate=False (nearest: LEAD-auto-GRV-075289-1 at 0.300). Refutes source-only null results GRV-133987, GRV-188061, GRV-072759, and GRV-106910 on compiled ARM -O3 binaries. Strictly distinct from FND-115198 (x86-64 master-key/comb-table), FND-127402 (x86-64 depth-255 error-path parent d spill; depth 0..254 clean), and FND-164272 (x86-64 callee p521_scalar_add.isra.0 frame rather than secp521r1_hd_derive_priv caller-frame CSE)."
---

## What the text says
In p521/src/modules/hd/main_impl.h (lines 139-209), secp521r1_hd_derive_priv adds parent scalar d and tweak t into child_d (line 184), checks p521_scalar_is_zero(&child_d) (line 185), serializes child_d via p521_scalar_get_b66 (line 193), and explicitly wipes out, d, t, child_d, pj, p, stream, pk_enc, and key_id via secp256k1_memclear_explicit (lines 199-207). p521/README.md (lines 74-75) states secret temporaries are explicitly wiped.

## The issue
This finding is about the libsecp521r1 C library, not the SHRINCS scheme. In pure-release ARM Cortex-M0 and Cortex-M3 -O3 builds under clang 18.1.3, clang 22.1.8, and arm-none-eabi-gcc 13.2.1, caller-frame common subexpression elimination between p521_scalar_is_zero and inlined p521_scalar_get_b66 spills 288 to 425 bits of derived child_d into anonymous stack slots below every cleared buffer, leaving them unwiped on return for every normal depth 0 to 254 derivation.

## Does it matter
Yes, as a secret-wiping failure on embedded ARM targets compiled with -O3. Up to 425 of the 521 bits of every newly derived child private key remain live on the stack after secp521r1_hd_derive_priv returns, contradicting the explicit memory-clearing guarantee in p521/README.md.

## What would fix it
Mark p521_scalar_get_b66 and p521_scalar_is_zero noinline on secret scalar paths, insert a compiler optimization barrier (such as an empty volatile asm memory clobber on child_d) between lines 185 and 193 so caller-frame CSE cannot hoist child_d loads across memcpy, or use compiler zero-call-used-regs / stack-scrubbing support.

## Words I introduce
None.

## Detailed Analysis

### Root Cause: `-O3` Caller-Frame CSE Across Intervening `memcpy` Calls (`main_impl.h:184-193`)
In `secp521r1_hd_derive_priv` (`p521/src/modules/hd/main_impl.h:139-209`), the compiler keeps `p521_scalar_add(&child_d, &d, &t)` (line 184) out-of-line, but at `-O3` inlines both `p521_scalar_is_zero(&child_d)` (line 185) and `p521_scalar_get_b66(out.data + 80, &child_d)` (line 193). Because lines 188-192 perform intervening `memcpy` calls to populate header/chaincode fields of `out`, the register allocator cannot keep all 17 32-bit words (9 64-bit limbs) of `child_d` live in caller-saved registers across those calls. Instead, it reloads raw 32-bit halves of `child_d` at line 185 and spills them into anonymous caller-frame stack slots strictly below every `secp256k1_memclear_explicit`-cleared buffer (`out` or `key_id`, lines 199-207). On the normal success path (`ok == 1`, depths `0..254`, both hardened and non-hardened), those spill slots receive **0** subsequent writes before function epilogue (`pop {..., pc}`).

### Pure-Release ARM Matrix (`readelf -S`: 0 `.debug_*` sections)

#### 1. Standard Hosted Bare-Metal Newlib (`--target=thumbv6m/7m-none-eabi -isystem /usr/include/newlib -std=c89 -DECMULT_WINDOW_SIZE=13 -DENABLE_MODULE_EXTRAKEYS -DENABLE_MODULE_HD -DENABLE_MODULE_SCHNORRSIG -DENABLE_MODULE_SILENTPAYMENTS`)
| Compiler | CPU | Field | Opt | Inlines `get_b66`? | Surviving Untouched `child_d` | Spilled `[sp+off]` (PC Range) | Lowest Cleared Buffer |
|---|---|---|---|---|---|---|---|
| `clang-18` (18.1.3) | Cortex-M0 | `21x25` | `-O3` | Yes | **425 b** (`13×32+9b`, 14 slots) | `sp+16..68` (`0xf2a8..0xf2fe`) | `out` (`sp+104..249`) |
| `clang-18` (18.1.3) | Cortex-M0 | `9x58s` | `-O3` | Yes | **425 b** (`13×32+9b`, 14 slots) | `sp+16..60, 76, 80` (`0xa45e..0xa4b4`) | `out` (`sp+100..245`) |
| `clang-18` (18.1.3) | Cortex-M3 | `21x25` | `-O3` | Yes | **320 b** (`10×32b`, 10 slots) | `sp+8..40, 52` (`0x11c14..0x11cb8`) | `out` (`sp+56..201`) |
| `clang-18` (18.1.3) | Cortex-M3 | `9x58s` | `-O3` | Yes | **320 b** (`10×32b`, 10 slots) | `sp+8..40, 52` (`0xbcc4..0xbd6a`) | `out` (`sp+56..201`) |
| `clang-22` (22.1.8) | Cortex-M0 | `21x25` | `-O3` | Yes | **425 b** (`13×32+9b`, 14 slots) | `sp+12..64` (`0x10516..0x1056c`) | `out` (strictly above) |
| `clang-22` (22.1.8) | Cortex-M0 | `9x58s` | `-O3` | Yes | **425 b** (`13×32+9b`, 14 slots) | `sp+12..56, 64, 88` (`0xac22..0xacba`) | `out` (strictly above) |
| `clang-22` (22.1.8) | Cortex-M3 | `21x25` | `-O3` | Yes | **288 b** (`9×32b`, 9 slots) | `sp+12..40, 52` (`0x12d56..0x12dd8`) | `out` (strictly above) |
| `clang-22` (22.1.8) | Cortex-M3 | `9x58s` | `-O3` | Yes | **288 b** (`9×32b`, 9 slots) | `sp+12..44` (`0xbd8c..0xbe38`) | `out` (strictly above) |
| `arm-none-eabi-gcc` 13.2.1 | Cortex-M0 | `21x25` | `-O3` | Yes | **393 b** (`12×32+9b`, 13 slots) | `sp+20..68` (`0x18bfe..0x18c68`) | `key_id` (`sp+76..107`) |
| `arm-none-eabi-gcc` 13.2.1 | Cortex-M3 | `21x25` | `-O3` | Yes | **416 b** untouched raw (`13×32b`, 13 slots)* | `sp+16..80` (`0x170fc..0x1715a`) | `key_id` (`sp+116..147`) |
| `arm-none-eabi-gcc` 13.2.1 | CM0 / CM3 | `9x58s` | `-O3` | No | **0 b** (clean control) | — | — |
| All 3 compilers | CM0 / CM3 | `21x25` / `9x58s` | `-O1/-O2/-Os` | No / overwritten | **0 b** (clean control) | — | — |

*\*`gcc-13` Cortex-M3 `-O3` overwrite accounting:* Five additional initial spill slots (`sp+12`, `sp+72`, `sp+76`, `sp+84`, `sp+88`) are overwritten later during inlined `p521_scalar_get_b66` byte assembly (`bfi`-packed big-endian words) and are excluded from the 416-bit untouched raw-half count (473/521 bits remain recoverable if those byte-packed fragments are also included).

#### 2. Freestanding Stubs (`-ffreestanding -DENABLE_MODULE_HD` only)
- `clang-18 -O3` Cortex-M0: **169 b** (`5×32+9b`, 6 slots) for both `21x25` and `9x58s`; Cortex-M3: **0 b**.
- `clang-22 -O3` Cortex-M0: **201 b** (`6×32+9b`, 7 slots) for `21x25` and **169 b** (6 slots) for `9x58s`; Cortex-M3: **0 b**.
- `arm-none-eabi-gcc 13.2.1 -O3`: **393 b** (Cortex-M0 `21x25`) and **416 b** (Cortex-M3 `21x25`); `0 b` on `9x58s` and all `-O1/-O2/-Os`.

### Distinction from Prior Art
- **Refutes source-only null results** `GRV-133987`, `GRV-188061`, `GRV-072759`, and `GRV-106910` on compiled ARM `-O3` binaries.
- **Distinct from `FND-115198`** (x86-64 master-key / comb-table), **`FND-127402`** (x86-64 depth-255 error path leaking parent `d`; depth `0..254` clean), and **`FND-164272`** (x86-64 callee `p521_scalar_add.isra.0` frame rather than `secp521r1_hd_derive_priv` caller-frame CSE).

## Subagent Verification
The `SPARC & ARM Compiler Verifier` subagent (`gemini`) cross-compiled unmodified `p521/src/secp521r1.c` at commit `5576d1da62415864b2046e0e208ad63f89d95258` under pure-release flags (`readelf -S` confirming 0 `.debug_*` sections) for Cortex-M0 and Cortex-M3 across `clang 18.1.3`, `clang 22.1.8`, and `arm-none-eabi-gcc 13.2.1` (`-O1/-O2/-O3/-Os`, `21x25` and `9x58s`, hosted newlib and freestanding), verifying every spill slot offset, PC range, and overwrite trace via `objdump -d -r`. The parent agent independently verified pin path membership against `PIN-EXT-ext-libsecp521r1` and checked prior art.

See `evidence/arm_hd_derive_priv_child_d_spills_repro.md` for reproduction commands, `readelf -S` verification, and slot-overwrite tables.
