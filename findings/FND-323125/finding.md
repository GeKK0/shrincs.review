---
id: "FND-323125"
type: "finding"
title: "p521_scalar_mul leaves spilled secret limbs on x86-64 stack under GCC -O3 and Clang-18 -O2"
summary: "On x86-64, p521_scalar_mul clears its five stack arrays yet leaves spilled secret limbs after secp521r1_ec_seckey_tweak_mul returns: 320 bits (GCC 13.3 -O3/-flto INT128), 169 bits (GCC 13.3 -O3 INT64), 9 bits (GCC 13.3 -Os INT64), and 64 raw bits b->d[4] (Clang 18.1.3 -O2 INT128)."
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
task: "TASK-995467"
lease: "LSE-371225"
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/scalar_impl.h"
    blob: "8278df4baf268279963cdadd4825db7f699ccb2d"
    lines: "288-332"
    symbol: "p521_scalar_mul"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/scalar_impl.h#L288-L332"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/p521_impl.h"
    blob: "96863a2cd061c76388cd4fe181b1edc6cbefa648"
    lines: "710-726"
    symbol: "secp521r1_ec_seckey_tweak_mul"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/p521_impl.h#L710-L726"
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
    target: "COD-ext-libsecp521r1-scalar-group-ecmult"
  - type: "cites"
    target: "GRV-189807"
  - type: "cites"
    target: "GRV-076725"
  - type: "cites"
    target: "GRV-078877"
  - type: "cites"
    target: "GRV-079844"
  - type: "cites"
    target: "FND-164272"
  - type: "cites"
    target: "FND-110830"
targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-scalar-group-ecmult"]
finding_type: "impl-bug"
claim: "In rbitcoin-org/libsecp521r1 at commit 5576d1da62415864b2046e0e208ad63f89d95258, p521_scalar_mul (p521/src/scalar_impl.h:288-332, reachable via secp521r1_ec_seckey_tweak_mul at p521/src/p521_impl.h:710-726) explicitly zeroes prod[18], h0[9], m1[14], h1[5], and m2[10] at lines 326-330. On x86-64, static compilation (-c / -shared -flto) and objdump -dr disassembly across 13 GCC 13.3.0 and Ubuntu Clang 18.1.3 configurations prove compiler register spills survive strictly outside all five cleared stack arrays: GCC 13.3 -O3 and -O3 -flto (9x58 / INT128, sub $0x278, %rsp) spill 5 full 64-bit words = 320 bits of (m2 - n)[3..7] (of which [5..7] = 192 bits equal out[5..7] verbatim, plus the limb-3 borrow mask at 0x48(%rsp)) at 0x00..0x40(%rsp) outside cleared 0x90..0x25f(%rsp); GCC 13.3 -O3 (21x25 / INT64, sub $0x258, %rsp) spills low 32-bit halves of (m2 - n)[3..7] plus 9-bit (m2 - n)[8] = 169 bits at 0x08..0x40(%rsp) outside cleared 0x70..0x23f(%rsp); GCC 13.3 -Os (INT64) spills 9-bit (m2 - n)[8] at 0x10(%rsp) in out-of-line p521_sc_csub_n; and Clang 18.1.3 -O2 (9x58 / INT128, sub $0x168, %rsp) spills 64 raw bits of b->d[4] at 0x110(%rsp) in the unwiped 24-byte gap 0x108..0x11f(%rsp) between h1[5] and h0[9]. Disassembly of secp521r1_ec_seckey_tweak_mul confirms only leaf zero-frame p521_scalar_get_b66 and inline p521_scalar_clear follow p521_scalar_mul, leaving those slots intact on return, whereas secp521r1_schnorrsig_sign invokes secp521r1_schnorrsig_verify (sub $0x258 / $0x218 plus ecmult), overwriting the frame. Clean controls GCC 13.3 -O2/-Os INT128, GCC 13.3 -O2 INT64, Clang 18.1.3 -O3/-Os INT128, and Clang 18.1.3 -O2/-O3/-Os INT64 emit zero p521_scalar_mul secret limb spills. Directly refutes GRV-189807 (and GRV-076725, GRV-078877, GRV-079844) and is the p521_scalar_mul sibling of accepted FND-164272."
claimed_severity: "low"
severity_argument: "Fits the low row of policy/severity.yaml and matches accepted x86-64 stack-spill siblings FND-164272 (p521_scalar_add, low) and FND-110830 (secp521r1_ec_seckey_verify/_negate, low): p521_scalar_mul's explicit secp256k1_memclear_explicit calls at scalar_impl.h:326-330 are partially defeated on x86-64 under GCC 13.3 -O3/-flto (320 bits INT128 / 169 bits INT64), GCC 13.3 -Os INT64 (9 bits), and Clang 18.1.3 -O2 (64 raw bits of b->d[4]), leaving secret limbs live on the stack after secp521r1_ec_seckey_tweak_mul returns. Bounded to low because recovery requires a secondary local stack-memory disclosure primitive (such as an uninitialized-stack read, crash dump, or core dump) and subsequent self-verify in secp521r1_schnorrsig_sign overwrites the spilled frame before returning."
assumptions:
  - "rbitcoin-org/libsecp521r1 is built on x86-64 with GCC 13.3 (-O3 or -O3 -flto on default INT128, or -O3 / -Os on INT64) or Ubuntu Clang 18.1.3 (-O2 on default INT128)."
  - "A local attacker or diagnostic path can read freed stack memory after secp521r1_ec_seckey_tweak_mul (or another caller that does not push a deeper frame before returning) finishes."
evidence: "Statically compiled pinned rbitcoin-org/libsecp521r1 (commit 5576d1da) on x86-64 across 13 configurations (GCC 13.3.0 and Ubuntu Clang 18.1.3; INT128/9x58 and INT64/21x25; -O2/-O3/-Os/-O3 -flto; -c and -shared -flto without executing upstream binaries), verified every spill offset and cleared array bound via objdump -dr, and confirmed P-521 scalar reduction values in pure Python (evidence/scalar_mul_stack_spills_repro.md)."
evidence_receipts:
  - claim: "Static x86-64 compilation and objdump -dr of pinned p521/src/secp521r1.c confirm unwiped spills in p521_scalar_mul: 320 bits of (m2-n)[3..7] (GCC 13.3 -O3/-flto INT128), 169 bits (GCC 13.3 -O3 INT64), 9 bits (GCC 13.3 -Os INT64 p521_sc_csub_n), and 64 bits of b->d[4] (Clang 18.1.3 -O2 INT128)."
    pin_index: 0
    method: "runner"
    result: "supports"
    evidence_path: "findings/FND-323125/evidence/scalar_mul_stack_spills_repro.md"
    limitations: "Verified via static compilation (-c / -shared -flto), objdump -dr, and pure-Python P-521 math on x86-64 Linux with GCC 13.3.0 and Clang 18.1.3 without executing upstream binaries; Clang 22 was not installed in this environment."
  - claim: "Disassembly of secp521r1_ec_seckey_tweak_mul confirms only leaf zero-frame p521_scalar_get_b66 and inline clears follow p521_scalar_mul, preserving its spills on return, whereas secp521r1_schnorrsig_verify allocates 0x258/0x218 B plus ecmult calls; 8 GCC/Clang-18 controls emit 0 limb spills."
    pin_index: 1
    method: "runner"
    result: "supports"
    evidence_path: "findings/FND-323125/evidence/scalar_mul_stack_spills_repro.md"
    limitations: "Exploitation requires a secondary local stack-read primitive; exact spill slots depend on compiler version and register allocator, and only p521_scalar_mul / p521_sc_csub_n spills are attributed here (excluding FND-110830)."
finder_confidence: 0.96
prior_art: "Live MCP duplicate_check returned duplicate=False (0 matches). Directly refutes GRV-189807 (as well as GRV-076725, GRV-078877, and GRV-079844), which concluded that clearing prod, h0, m1, h1, and m2 in p521_scalar_mul prevents secret words from surviving. Exact p521_scalar_mul sibling of accepted FND-164272 (x86-64 stack spills in p521_scalar_add, severity low). Strictly isolated from FND-110830 (spills from p521_scalar_set_b66_wide in secp521r1_ec_seckey_verify/_negate) via direct objdump disassembly of p521_scalar_mul."
---

## What the text says
In p521/src/scalar_impl.h (lines 288-332), p521_scalar_mul multiplies two 521-bit scalars modulo the curve order and explicitly clears all five local arrays (prod, h0, m1, h1, and m2) with secp256k1_memclear_explicit at lines 326-330. Public secp521r1_ec_seckey_tweak_mul (p521/src/p521_impl.h, lines 710-726) calls it, and p521/README.md (lines 74-75) states secret temporaries are wiped.

## The issue
This finding is about the libsecp521r1 C library, not the SHRINCS scheme. When compiled for x86-64, optimizing compilers spill secret limbs inside p521_scalar_mul to stack slots outside all five cleared arrays, leaving them intact after secp521r1_ec_seckey_tweak_mul returns. GCC 13.3 at -O3 spills 320 bits of (m2 - n) words 3 through 7 on default 9x58 (including with -flto) and 169 bits on 21x25; GCC 13.3 at -Os on 21x25 spills 9 bits in p521_sc_csub_n; Clang 18.1.3 at -O2 on 9x58 spills 64 bits of input word 4.

## Does it matter
Explicit stack scrubbing in p521_scalar_mul is partially defeated on common x86-64 release builds. Although subsequent self-verification overwrites the frame inside secp521r1_schnorrsig_sign, callers such as secp521r1_ec_seckey_tweak_mul leave secret tweak and reduced-product limbs in freed stack memory where a local stack-disclosure bug or crash dump can recover them.

## What would fix it
Prevent inlining of p521_sc_gte_n and p521_sc_csub_n into p521_scalar_mul, clear the compiler stack frame with a zeroing wrapper or assembly trampoline on return, or compile secret scalar paths with compiler-supported stack-frame erasure where available.

## Words I introduce
None.

## Detailed Analysis

### Root Cause: Two Distinct x86-64 Register-Spill Mechanisms in `p521_scalar_mul`
In `p521/src/scalar_impl.h:288-332`, `p521_scalar_mul(r, a, b)` computes `prod = a * b`, folds `prod` modulo `n` via `h0`, `m1`, `h1`, and `m2`, conditionally subtracts `n` via `ge = p521_sc_gte_n(m2); p521_sc_csub_n(r->d, m2, ge);` (lines 323–324), and explicitly zeroes all five named stack arrays (`prod[18]`, `h0[9]`, `m1[14]`, `h1[5]`, `m2[10]`, 448 bytes total) via `secp256k1_memclear_explicit` at lines 326–330. The public entry point `secp521r1_ec_seckey_tweak_mul` (`p521/src/p521_impl.h:710-726`) calls `p521_eckey_privkey_tweak_mul` (`p521/src/eckey_impl.h:124-128`), which invokes `p521_scalar_mul(key, key, tweak)`. Disassembly of `secp521r1_ec_seckey_tweak_mul` confirms that after `p521_scalar_mul` returns, it invokes only `p521_scalar_get_b66` (a leaf function with zero `sub $..., %rsp` frame allocation and zero pushes) and inline `p521_scalar_clear` stores — neither of which descends into `p521_scalar_mul`'s stack frame.

On x86-64, compiler code generation defeats the five `secp256k1_memclear_explicit` calls via two distinct mechanisms:
1. **GCC 13.3 `-O3` / `-O3 -flto` (reduction spill) and `-Os` `INT64` (`p521_sc_csub_n` `diff` spill):** At `-O3`, GCC inlines and CSE-merges `p521_sc_gte_n` (`scalar_impl.h:73-81`) and `p521_sc_csub_n` (`scalar_impl.h:90-102`), keeping the unrolled 9-limb subtraction `m2 - n` live across the volatile mask load `vcond = cond` (line 91). Register pressure forces GCC to spill the computed `(m2 - n)` limbs into stack slots strictly below all five cleared arrays. At `-Os` (`INT64`), out-of-line `p521_sc_csub_n` passes `&diff` (`0x10(%rsp)`) to `p521_u64_subb`, leaving the final iteration's 9-bit `(m2 - n)[8]` unzeroed.
2. **Clang 18.1.3 `-O2` (input-limb spill):** While unrolling the 9×9 `p521_mul_acc(prod, 18, a->d, 9, b->d, 9)` loop (`scalar_impl.h:130-149, 296`), Clang 18 pre-loads and spills raw 64-bit limb `b->d[4]` (`mov 0x20(%rdx), %rax; mov %rax, 0x110(%rsp)`) into the unwiped 24-byte frame gap `0x108..0x11f(%rsp)` between `h1[5]` and `h0[9]`.

### Exact Verified Spill Offsets, Cleared Bounds, and Algebraic Limb Values
Static compilation of pinned `p521/src/secp521r1.c` (`-c` / `-shared -flto`) + `objdump -dr` paired with independent pure-Python P-521 scalar arithmetic on deterministic non-zero test vectors A (`w = 0`) and B (`w = 1`, both with `m2 < n`, `ge = 0`) confirms every unwiped spill slot and its cryptographic contents:

- **GCC 13.3 `-O3` & `-O3 -flto` (`9x58` / `INT128` default, `sub $0x278, %rsp`):**
  - Cleared arrays span `0x90(%rsp)..0x25f(%rsp)`: `h1[5]` (`0x90..0xb7`), `h0[9]` (`0xc0..0x107`), `m2[10]` (`0x110..0x15f`), `m1[14]` (`0x160..0x1cf`, `rep stosq` `0xe` qwords), `prod[18]` (`0x1d0..0x25f`, `rep stosq` `0x12` qwords).
  - Unwiped spills at **`0x00(%rsp)..0x48(%rsp)`** (`d87c..d92b` at `-O3`; identical offsets in `p521_scalar_mul.lto_priv.0` `76dc..777a` under `-O3 -flto`) hold **5 full 64-bit words = 320 bits of `(m2 - n)[3..7]`** plus the borrow-out mask from limb 3:
    - `0x40(%rsp)`: `(m2 - n)[3]` (`0x0aa90b8ce6b8d6c1` / `0xc08db2b35aee0458`) + `0x48(%rsp)`: borrow mask (`0x0000000000000000` / `0xffffffffffffffff`)
    - `0x30(%rsp)`: `(m2 - n)[4]` (`0xffd476e05642f93c` / `0x8f749c218726fede`, equal to `out[4] + 6 - borrow_3`)
    - `0x20(%rsp)`: `(m2 - n)[5]` = **`out[5]`** verbatim (`0x550445fae8fb94c8` / `0x023b668cd9d643d1`)
    - `0x10(%rsp)`: `(m2 - n)[6]` = **`out[6]`** verbatim (`0xc046e5587b35c658` / `0xad067f536de32f8f`)
    - `0x00(%rsp)`: `(m2 - n)[7]` = **`out[7]`** verbatim (`0xd067a53cac6cdbb7` / `0x3d526bdc1899a5e6`)
  - Because `p521_sc_n[5..7] = 0xffffffffffffffff`, `(m2 - n)[5..7]` equals **`out[5..7]` (192 bits verbatim)** whenever `m2 < n` and limb 4 borrows (or all 320 bits of `out[3..7]` verbatim when `m2 >= n`); knowing `0x48(%rsp)` also recovers `out[4]` exactly (256 exact bits + 64 bits of `out[3]` within 1 borrow bit).
- **GCC 13.3 `-O3` (`21x25` / `INT64`, `-DUSE_FORCE_WIDEMUL_INT64`, `sub $0x258, %rsp`):**
  - Cleared arrays span `0x70(%rsp)..0x23f(%rsp)`: `h1[5]` (`0x70..0x97`), `h0[9]` (`0xa0..0xe7`), `m2[10]` (`0xf0..0x13f`), `m1[14]` (`0x140..0x1af`), `prod[18]` (`0x1b0..0x23f`).
  - Inlined 32-bit `p521_u64_subb` (`scalar_impl.h:65-68`) spills **low 32-bit halves of `(m2 - n)[3..7]` plus 9-bit `(m2 - n)[8]` = 169 secret bits** at `0x40, 0x38, 0x30, 0x28, 0x18, 0x08(%rsp)` (`f539..f65c`, reloaded as 32-bit registers at `f6dd..f781`; e.g., `0xe6b8d6c1`..`0xac6cdbb7` and `0xffffffffffffff05`, whose low 9 bits `0x105` equal `out[8]`).
- **GCC 13.3 `-Os` (`21x25` / `INT64`, out-of-line `p521_sc_csub_n`):**
  - `p521_sc_csub_n` (`sub $0x20, %rsp`) passes `lea 0x10(%rsp), %rdi` (`&diff`) to `p521_u64_subb` (`883..890`), leaving the final iteration's 9-bit `(m2 - n)[8]` (`0xffffffffffffff05` / `0xffffffffffffff21`) unzeroed at `0x10(%rsp)`.
- **Clang 18.1.3 `-O2` (`9x58` / `INT128` default, `sub $0x168, %rsp`):**
  - Cleared arrays are `m2[10]` (`-0x80..-0x31(%rsp)`), `prod[18]` (`-0x20..+0x6f(%rsp)`), `m1[14]` (`0x70..0xdf(%rsp)`), `h1[5]` (`0xe0..0x107(%rsp)`), and `h0[9]` (`0x120..0x167(%rsp)`).
  - Directly in the unwiped 24-byte gap **`0x108..0x11f(%rsp)`** between `h1[5]` and `h0[9]`, Clang stores **`b->d[4]` (64 raw secret bits)** at **`0x110(%rsp)`** (`ee80: mov 0x20(%rdx), %rax; ee84: mov %rax, 0x110(%rsp)`, holding `0xe6ad984732f9a493` / `0x80752e03f4a98277`).

### Complete 13-Configuration Static Compilation & Disassembly Matrix
| Compiler | Backend | Flags | Unwiped `p521_scalar_mul` / `p521_sc_csub_n` Spill | Result |
|---|---|---|---|---|
| `gcc 13.3` | `9x58` (`INT128`) | **`-O3`** | **320 bits `(m2-n)[3..7]`** + borrow mask (`0x00..0x48(%rsp)`) | **SPILLS** |
| `gcc 13.3` | `9x58` (`INT128`) | **`-O3 -flto`** | **320 bits `(m2-n)[3..7]`** + borrow mask (`0x00..0x48(%rsp)`) | **SPILLS** |
| `gcc 13.3` | `21x25` (`INT64`) | **`-O3`** | **169 bits `(m2-n)[3..8]`** (`lo32` + limb 8, `0x08..0x40(%rsp)`) | **SPILLS** |
| `gcc 13.3` | `21x25` (`INT64`) | `-Os` | **9 bits `(m2-n)[8]`** (`0x10(%rsp)` in `p521_sc_csub_n`) | Minor spill |
| `gcc 13.3` | `9x58` (`INT128`) | `-O2`, `-Os` | `0` secret limbs (only pointers outside cleared arrays) | Clean control |
| `gcc 13.3` | `21x25` (`INT64`) | `-O2` | `0` secret limbs | Clean control |
| `clang 18.1.3` | `9x58` (`INT128`) | **`-O2`** | **64 raw bits `b->d[4]`** (`0x110(%rsp)` in gap `0x108..0x11f`) | **SPILLS** |
| `clang 18.1.3` | `9x58` (`INT128`) | `-O3`, `-Os` | `0` secret limbs (`-O3` keeps `b->d[4]` in `%rsi`; `-0x24(%rsp)` is `vcond`) | Clean control |
| `clang 18.1.3` | `21x25` (`INT64`) | `-O2`, `-O3`, `-Os` | `0` secret limbs | Clean control |

### Honest Caveats & Scope Boundaries
1. **`secp521r1_schnorrsig_sign` self-verify overwrites the frame:** Although `secp521r1_schnorrsig_sign` calls `p521_scalar_mul(&s, &e, &sk)` (`p521/src/modules/schnorrsig/main_impl.h:66`), it immediately runs fault-attack self-verification via `secp521r1_schnorrsig_verify` (line 77). Disassembly confirms `secp521r1_schnorrsig_verify` allocates a deep frame (`sub $0x258, %rsp` under GCC `-O3`; `sub $0x218, %rsp` under Clang 18 `-O2`) plus downstream `p521_ecmult` calls, overwriting `p521_scalar_mul`'s frame before `secp521r1_schnorrsig_sign` returns. By contrast, `secp521r1_ec_seckey_tweak_mul` (`p521/src/p521_impl.h:710-726`) calls only leaf zero-frame `p521_scalar_get_b66` and inline `p521_scalar_clear` after `p521_scalar_mul`, preserving the spilled limbs upon return.
2. **Strict isolation from `p521_scalar_set_b66_wide` (`FND-110830`) & environment scope:** Direct `objdump -dr` inspection of `p521_scalar_mul` (and `p521_sc_csub_n`) excludes all spills originating in `p521_scalar_set_b66` / `p521_scalar_set_b66_wide` (`FND-110830`); every slot reported above is written directly inside `p521_scalar_mul` (or `p521_sc_csub_n` for GCC `-Os` `INT64`). Clang 22 was not installed in this verification environment and upstream binaries were not executed; all spill slots, cleared array ranges, and caller frame depths were verified directly via static `gcc 13.3.0` and `clang 18.1.3` compilation (`-c` / `-shared -flto`) and `objdump -dr` paired with pure-Python P-521 arithmetic.
3. **Impact bounded to `low`:** Standard C cannot directly zero compiler-allocated spill slots; exploitation requires a secondary local memory-disclosure primitive on the host after `secp521r1_ec_seckey_tweak_mul` returns.

### Refutation & Distinction from Prior Art
- **Directly refutes `GRV-189807` (and `GRV-076725`, `GRV-078877`, `GRV-079844`):** All four null results concluded from source inspection (or narrow `-O2` GCC checks) that clearing `prod[18]`, `h0[9]`, `m1[14]`, `h1[5]`, and `m2[10]` at `scalar_impl.h:326-330` prevents secret words from surviving `p521_scalar_mul`. Compiled x86-64 object disassembly refutes that claim across GCC 13.3 `-O3`/`-O3 -flto` (`INT128`), GCC 13.3 `-O3`/`-Os` (`INT64`), and Clang 18.1.3 `-O2` (`INT128`).
- **Exact sibling of accepted `FND-164272`:** `FND-164272` (`low`) documented x86-64 compiler register spills defeating `secp256k1_memclear_explicit` in `p521_scalar_add` (`scalar_impl.h:252-267`) via `secp521r1_ec_seckey_tweak_add` and `secp521r1_hd_derive_priv`. This finding documents the distinct `p521_scalar_mul` (`scalar_impl.h:288-332`) mechanism — both `(m2 - n)` reduction spills (GCC `-O3`/`-flto`/`-Os`) and raw multiplier `b->d[4]` spills (Clang 18 `-O2`) — reachable via `secp521r1_ec_seckey_tweak_mul`.
- **Distinct from `FND-110830`:** `FND-110830` (`low`) documented secret-key words spilled by `p521_scalar_set_b66_wide` in `secp521r1_ec_seckey_verify` and `secp521r1_ec_seckey_negate`; all `set_b66_wide` spills are strictly excluded here.

See `evidence/scalar_mul_stack_spills_repro.md` for pure-Python P-521 scalar reduction verification, read-only static compilation commands, verbatim `objdump -dr` disassembly across all spilling families and caller paths, and the complete 13-configuration verification matrix.
