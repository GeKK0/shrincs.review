---
id: "FND-323113"
type: "finding"
title: "Clang-18 spills 128 bits of p521_nonce_function_rfc6979 secret T[49..64] outside cleared stack buffers"
summary: "Under x86-64 clang-18 at -O2 and -O3 (both 9x58 and 21x25), vectorizing the 7-bit shift loop in p521_nonce_function_rfc6979 spills all 16 bytes of T[49..64] (128 consecutive bits of the secret RFC 6979 signing nonce) via an XMM store into an unwiped stack slot outside memclear(T)."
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
task: "TASK-995465"
lease: "LSE-371213"
pins:
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/src/p521_impl.h"
    blob: "96863a2cd061c76388cd4fe181b1edc6cbefa648"
    lines: "475-514"
    symbol: "p521_nonce_function_rfc6979"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/src/p521_impl.h#L475-L514"
  - pin: "PIN-EXT-ext-libsecp521r1"
    path: "p521/include/secp521r1.h"
    blob: "af846ba67a23e32a20e0dd7029c91af005a806dd"
    lines: "258-260"
    symbol: "secp521r1_nonce_function_rfc6979"
    permalink: "https://github.com/rbitcoin-org/libsecp521r1/blob/5576d1da62415864b2046e0e208ad63f89d95258/p521/include/secp521r1.h#L258-L260"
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
    target: "GRV-085590"
  - type: "cites"
    target: "GRV-076023"
  - type: "cites"
    target: "GRV-085543"
  - type: "cites"
    target: "GRV-085593"
  - type: "cites"
    target: "FND-119830"
  - type: "cites"
    target: "FND-164272"
targets: ["IMP-ext-libsecp521r1", "COD-ext-libsecp521r1-schnorr-nonces-protections"]
finding_type: "impl-bug"
claim: "In rbitcoin-org/libsecp521r1 at commit 5576d1da62415864b2046e0e208ad63f89d95258, p521_nonce_function_rfc6979 (p521/src/p521_impl.h:475-514, exported as secp521r1_nonce_function_rfc6979 and secp521r1_nonce_function_default at p521/include/secp521r1.h:258-260) explicitly zeroes rng (line 503), keydata (line 511), and T[128] (line 512) via secp256k1_memclear_explicit. Under Ubuntu clang 18.1.3 targeting baseline x86-64 (SSE2) at -O2 and -O3 (both default 9x58 and 21x25 via -DUSE_FORCE_WIDEMUL_INT64, with or without optional modules), auto-vectorizing the 65-iteration 7-bit right-shift loop (lines 507-509) loads T[49..64] into %xmm1 (movdqu 0x3c1(%rsp), %xmm1 at -O2; movdqu 0x3a1(%rsp), %xmm1 at -O3) and lowers lane-15 extraction for i = 65 without SSE4.1 pextrb by spilling all 16 bytes via movdqa %xmm1, 0x380(%rsp) (-O2, unwiped gap between keydata 0x2c0..0x373 and T 0x390..0x40f; rsp-208/-200 below direct caller %rsp) or movdqa %xmm1, 0x3f0(%rsp) (-O3, unwiped slot above T 0x370..0x3ef; rsp-80/-72 below direct caller %rsp). Pure-Python RFC 6979 HMAC-SHA-512 confirms T[49..64] equals bits 1..128 of the 521-bit signing nonce k verbatim. Clean controls clang-18 -Os, -O2 -mgeneral-regs-only, -O2 -fno-vectorize, -O2 -msse4.1 (register-only pextrb), and gcc 13.3 -O2/-O3 spill 0 bytes of T[49..64]. Inside secp521r1_ecdsa_sign, subsequent p521_ecmult_gen (808-byte frame zeroing from 0x110(%rsp) upward) descends past rsp-208/-80 and overwrites the slot before return. Directly refutes GRV-085590 at compiled binary level and qualifies GRV-076023, GRV-085543, and GRV-085593."
claimed_severity: "low"
severity_argument: "Fits the low row of policy/severity.yaml and matches prior accepted stack-spill findings on rbitcoin-org/libsecp521r1 (FND-119830, FND-164272): explicit secret-zeroization calls in p521_nonce_function_rfc6979 are bypassed by compiler-generated SSE2 XMM spills leaving 16 contiguous raw bytes (128 consecutive bits, bits 1..128) of the secret 521-bit RFC 6979 signing nonce in freed stack memory after secp521r1_nonce_function_rfc6979 or secp521r1_nonce_function_default returns. Bounded to low because exploitation requires a secondary local stack-disclosure primitive (uninitialized stack reuse, crash dump, or interrupt read) and, inside secp521r1_ecdsa_sign, subsequent deeper calls (p521_ecmult_gen) overwrite the spilled slot before signing returns."
assumptions:
  - "rbitcoin-org/libsecp521r1 is compiled for baseline x86-64 (SSE2 without SSE4.1) with Ubuntu clang 18.1.3 at -O2 or -O3 (default 9x58 or 21x25 via -DUSE_FORCE_WIDEMUL_INT64, without -mgeneral-regs-only or -fno-vectorize)."
  - "A caller invokes the exported secp521r1_nonce_function_rfc6979 or secp521r1_nonce_function_default API directly and a local stack-disclosure bug reads freed stack memory after return, or an interrupt/preemption inspects the stack during secp521r1_ecdsa_sign before p521_ecmult_gen overwrites that stack depth."
evidence: "Statically compiled pinned p521/src/secp521r1.c (commit 5576d1da) across 11 x86-64 clang-18 and gcc-13 configurations (-c plus objdump -dr, without executing upstream binaries) and verified bit-exact RFC 6979 HMAC-SHA-512 bit positions in pure Python (evidence/clang18_rfc6979_xmm_spill_repro.md)."
evidence_receipts:
  - claim: "Static compilation of pinned p521/src/secp521r1.c with x86-64 clang-18 -O2/-O3 (9x58, 21x25, modular) plus objdump -dr confirms movdqa %xmm1, 0x380/0x3f0(%rsp) spills 16 B of T[49..64] outside memclear(T); -Os, -mgeneral-regs-only, -fno-vectorize, -msse4.1, and gcc-13 emit 0 spill."
    pin_index: 0
    method: "runner"
    result: "supports"
    evidence_path: "findings/FND-323113/evidence/clang18_rfc6979_xmm_spill_repro.md"
    limitations: "Verified via static x86-64 compilation (-c) and objdump -dr under Ubuntu clang 18.1.3 and gcc 13.3.0 without executing upstream binaries; clang-22 was not installed in this verification environment."
  - claim: "Pure-Python RFC 6979 HMAC-SHA-512 confirms T[49..64] equals bits 1..128 of the 521-bit nonce k exported via secp521r1_nonce_function_rfc6979 and secp521r1_nonce_function_default; objdump of p521_ecmult_gen confirms an 808-byte frame that overwrites the slot before secp521r1_ecdsa_sign returns."
    pin_index: 1
    method: "runner"
    result: "supports"
    evidence_path: "findings/FND-323113/evidence/clang18_rfc6979_xmm_spill_repro.md"
    limitations: "Applies to baseline x86-64 SSE2 builds without SSE4.1 pextrb or -mgeneral-regs-only; reading freed stack memory after return requires a secondary local stack-disclosure defect."
finder_confidence: 0.97
prior_art: "Live MCP duplicate_check returned duplicate=False. Directly refutes GRV-085590 at compiled binary level (GRV-085590 audited source-level clearing of rng, keydata, and T in p521_nonce_function_rfc6979 and explicitly noted compiled-code verification was omitted), and qualifies GRV-076023, GRV-085543, and GRV-085593 (all source-only SHA-512/HMAC/RFC 6979 wipe audits). Distinct from FND-119830 (p521_keccak_f1600 SHAKE256 -O3 stack residue) and FND-164272 (p521_scalar_add spilled secret sum/output words)."
---

## What the text says
In p521/src/p521_impl.h (lines 475-514), p521_nonce_function_rfc6979 derives the 128-byte buffer T using RFC 6979 HMAC-SHA-512, shifts its leftmost 521 bits into nonce66 (lines 506-509), finalizes rng (line 503), and zeroes keydata and T with secp256k1_memclear_explicit (lines 511-512). Public pointers secp521r1_nonce_function_rfc6979 and secp521r1_nonce_function_default (p521/include/secp521r1.h, lines 258-260) expose it, and p521/README.md (lines 74-75) states secret temporaries are wiped.

## The issue
This finding is about the libsecp521r1 C library, not the SHRINCS scheme. Under x86-64 clang-18 at -O2 or -O3 (both 9x58 and 21x25 backends), vectorizing the 65-iteration shift loop loads T[49..64] into an XMM register and spills all 16 bytes to an unwiped stack temporary to extract T[64] for the final iteration, leaving 128 raw consecutive bits of the secret signing nonce outside memclear(T).

## Does it matter
Direct callers of secp521r1_nonce_function_rfc6979 or secp521r1_nonce_function_default leave 128 consecutive bits of the 521-bit nonce (bits 1 to 128) on the freed stack after explicit wiping. Inside secp521r1_ecdsa_sign, deeper calls overwrite the slot before return, narrowing exposure there to interrupts, whereas a local stack-disclosure bug after direct nonce calls leaks partial nonce bits.

## What would fix it
Prevent vectorization on the shift loop in p521_nonce_function_rfc6979, compile with -mgeneral-regs-only, or scrub the stack frame in an assembly wrapper before returning.

## Words I introduce
None.

## Detailed Analysis

### Root Cause: SSE2 Vector-Epilogue Lane Extraction Spills `T[49..64]` Outside `memclear(T)`
In `p521/src/p521_impl.h:475-514`, `p521_nonce_function_rfc6979` (exported via `secp521r1_nonce_function_rfc6979` and `secp521r1_nonce_function_default` at `p521/src/p521_impl.h:516-517` and `p521/include/secp521r1.h:258-260`) computes 128 bytes of RFC 6979 HMAC-SHA-512 output `T`, finalizes `rng`, extracts the leftmost 521 bits into `nonce66[0..65]`, and explicitly zeroes `keydata` and `T`:

```c
    /* bits2int(T): take leftmost 521 bits of 1024-bit T -> 66-byte big-endian nonce66. */
    nonce66[0] = (unsigned char)(T[0] >> 7);
    for (i = 1; i < 66; i++) {
        nonce66[i] = (unsigned char)(((T[i - 1] & 0x7fU) << 1) | (T[i] >> 7));
    }

    secp256k1_memclear_explicit(keydata, sizeof(keydata));
    secp256k1_memclear_explicit(T, sizeof(T));
    return 1;
```

Under default `Ubuntu clang 18.1.3` targeting baseline x86-64 (SSE2, without SSE4.1) at **`-O2` and `-O3`** — on both the default `9x58` (`uint128`) and `21x25` (`-DUSE_FORCE_WIDEMUL_INT64`) separate-TU builds of `p521/src/secp521r1.c` (with or without `-DENABLE_MODULE_*`) — LLVM auto-vectorizes the first 64 iterations (`i = 1..64`) of the 65-iteration shift loop into four 16-byte SSE2 chunks, loading `T[49..64]` into `%xmm1` for the fourth chunk (`i = 49..64`).

To execute the 65th scalar epilogue iteration (`i = 65`: `((T[64] & 0x7fU) << 1) | (T[65] >> 7)`), instead of reloading `T[64]` from `T`, LLVM extracts byte lane 15 from `%xmm1` (`extractelement <16 x i8> %vec, i32 15`). Because baseline x86-64 SSE2 has no `pextrb` instruction (which requires SSE4.1), the backend lowers lane-15 extraction by **spilling the entire 16-byte XMM register `%xmm1` (`T[49..64]`) into a compiler temporary stack slot strictly outside `T`** and reading byte 15 back with `movzbl`:

- **`clang-18 -O2` (both `9x58` and `21x25`, `sub $0x418, %rsp` + 6 pushes + 8 B return address = `0x450` B):**
  - Cleared buffers: `rng` at `[0x220(%rsp)..0x2a3(%rsp)]`, `keydata[180]` at `[0x2c0(%rsp)..0x373(%rsp)]`, and `T[128]` at `[0x390(%rsp)..0x40f(%rsp)]`.
  - Unwiped compiler temporary gap: **`[0x380(%rsp)..0x38f(%rsp)]`** (between `keydata` and `T`).
  - Instructions:
    - `movdqu 0x3c1(%rsp), %xmm1` (loads `T[49..64]` since `0x390 + 49 = 0x3c1`)
    - `movdqa %xmm1, 0x380(%rsp)` (spills all 16 bytes of `T[49..64]` into unwiped gap)
    - `movzbl 0x38f(%rsp), %eax` (reads lane 15 = `T[64]`)
    - `movzbl 0x3d1(%rsp), %ecx` (reads `T[65]`)
  - Epilogue `secp256k1_memclear_explicit` zeroes `0x2c0..0x373` (`movaps %xmm0, 0x360..0x2c0` + `movl $0x0, 0x370`) and `0x390..0x40f` (`movaps %xmm0, 0x400..0x390`), leaving all 16 bytes at `0x380(%rsp)..0x38f(%rsp)` (`0x450 - 0x380 = 208` bytes below the direct caller's `%rsp`, i.e., `rsp-208` and `rsp-200`) intact upon `ret`.

- **`clang-18 -O3` (both `9x58` and `21x25`, `sub $0x408, %rsp` + 6 pushes + 8 B return address = `0x440` B):**
  - Cleared buffers: `rng` at `[0x220(%rsp)..0x2a3(%rsp)]`, `keydata[180]` at `[0x2b0(%rsp)..0x363(%rsp)]`, and `T[128]` at `[0x370(%rsp)..0x3ef(%rsp)]`.
  - Unwiped compiler temporary slot: **`[0x3f0(%rsp)..0x3ff(%rsp)]`** (immediately above `T`).
  - Instructions:
    - `movdqu 0x3a1(%rsp), %xmm1` (loads `T[49..64]` since `0x370 + 49 = 0x3a1`)
    - `movdqa %xmm1, 0x3f0(%rsp)` (spills all 16 bytes of `T[49..64]` above `T`)
    - `movzbl 0x3ff(%rsp), %eax` (reads lane 15 = `T[64]`)
    - `movzbl 0x3b1(%rsp), %ecx` (reads `T[65]`)
  - Epilogue `secp256k1_memclear_explicit` zeroes `0x2b0..0x363` (`movaps %xmm0, 0x350..0x2b0` + `movl $0x0, 0x360`) and `0x370..0x3ef` (`movaps %xmm0, 0x3e0..0x370`), leaving all 16 bytes at `0x3f0(%rsp)..0x3ff(%rsp)` (`0x440 - 0x3f0 = 80` bytes below the direct caller's `%rsp`, i.e., `rsp-80` and `rsp-72`) intact upon `ret`.

### Bit-Exact Cryptographic Meaning (Verified via Pure-Python RFC 6979 HMAC-SHA-512)
Because `bits2int(T)` packs the leftmost 521 bits of `T[0..127]` into the 521-bit big-endian nonce `k` (`T[0..64]` supplies bits `520..1` and `T[65] >> 7` supplies LSB bit `0`), the 16 spilled bytes `T[49..64]` are **exact bits `1..128` of the secret 521-bit signing nonce `k`**:
```
((k >> 1) & ((1 << 128) - 1)) == int.from_bytes(T[49:65], "big")
```

Independent pure-Python `hmac`/`hashlib.sha512` RFC 6979 calculation on two deterministic test keys (`counter = 0`) confirms this exact bit-position identity and gives the exact 16-byte contents stored by `movdqa %xmm1, 0x380(%rsp)` (`-O2`) / `0x3f0(%rsp)` (`-O3`):
- **Key A (`01 67 ...`):** `T[49..64] = fb1f437b5a07f155f13073d25691e866` → little-endian qwords `0x55f1075a7b431ffb`, `0x66e89156d27330f1` (`(k >> 1) & (2^128 - 1)` exact match).
- **Key B (`01 23 ...`):** `T[49..64] = 5c951ae417ff2715e7137023f924610c` → little-endian qwords `0x1527ff17e41a955c`, `0x0c6124f9237013e7` (`(k >> 1) & (2^128 - 1)` exact match).

### Verified 11-Configuration Static Compilation & Disassembly Matrix
| Compiler & Flags (`p521/src/secp521r1.c -c`) | Backend | Shift Loop / Lane-15 Lowering | Unwiped Frame Slot | Unwiped `T[49..64]` Spill |
|---|---|---|---|---|
| `clang-18 -O2` | `9x58` (default) | `movdqu 0x3c1(%rsp),%xmm1` → `movdqa %xmm1,0x380(%rsp)` | `0x380..0x38f(%rsp)` | **16 B (128 bits)** at `rsp-208/-200` |
| `clang-18 -O3` | `9x58` (default) | `movdqu 0x3a1(%rsp),%xmm1` → `movdqa %xmm1,0x3f0(%rsp)` | `0x3f0..0x3ff(%rsp)` | **16 B (128 bits)** at `rsp-80/-72` |
| `clang-18 -O2 -DUSE_FORCE_WIDEMUL_INT64` | `21x25` | `movdqu 0x3c1(%rsp),%xmm1` → `movdqa %xmm1,0x380(%rsp)` | `0x380..0x38f(%rsp)` | **16 B (128 bits)** at `rsp-208/-200` |
| `clang-18 -O3 -DUSE_FORCE_WIDEMUL_INT64` | `21x25` | `movdqu 0x3a1(%rsp),%xmm1` → `movdqa %xmm1,0x3f0(%rsp)` | `0x3f0..0x3ff(%rsp)` | **16 B (128 bits)** at `rsp-80/-72` |
| `clang-18 -O2` + optional modules (`EXTRAKEYS`, `HD`, `SCHNORRSIG`, `SILENTPAYMENTS`) | `9x58` | `movdqu 0x3c1(%rsp),%xmm1` → `movdqa %xmm1,0x380(%rsp)` | `0x380..0x38f(%rsp)` | **16 B (128 bits)** at `rsp-208/-200` |
| `clang-18 -Os` | `9x58` | scalar byte loop (`cmp $0x42, %rax; jne`) | none | **0 B** (clean control) |
| `clang-18 -O2 -mgeneral-regs-only` | `9x58` | scalar GPR loop (no XMM) | none | **0 B** (mitigated control) |
| `clang-18 -O2 -fno-vectorize` | `9x58` | scalar GPR loop (no XMM) | none | **0 B** (mitigated control) |
| `clang-18 -O2 -msse4.1` | `9x58` | `pextrb $0xf, %xmm1, %eax` | none | **0 B** (register-only extract) |
| `gcc 13.3 -O2` | `9x58` | no XMM spill of `T` | none | **0 B** (clean control) |
| `gcc 13.3 -O3` | `9x58` | reloads directly from `T` (`0x290..0x2c1(%rsp)`) | none | **0 B** (clean control) |

Note that `p521/README.md:72-73` notes `libsecp521r1` compiles cleanly with `-mgeneral-regs-only`, yet `p521/Makefile` (line 15) defaults to `CFLAGS ?= -O2` without `-mgeneral-regs-only`, leaving baseline x86-64 Clang-18 builds affected out of the box.

### Honest Caveats & Scope Boundaries
1. **Overwrite inside `secp521r1_ecdsa_sign`:** Inside `secp521r1_ecdsa_sign` (`p521/src/p521_impl.h:572-588` -> `secp521r1_ecdsa_sign_inner`, lines 519-570), after `noncefp(...)` returns, subsequent deeper calls (`p521_ecmult_gen` and `p521_scalar_inverse` inside `p521_ecdsa_sig_sign`) descend well past the spilled slot (`objdump -dr` shows `p521_ecmult_gen` allocates 6 callee-saved pushes + `sub $0x2f8, %rsp` = 808 bytes and immediately zeroes `0x110(%rsp)..`, covering `rsp-208/-200` and `rsp-80/-72`). Thus post-return freed-stack persistence applies directly to public callers of `secp521r1_nonce_function_rfc6979` and `secp521r1_nonce_function_default`, while inside `secp521r1_ecdsa_sign` the unzeroed copy persists only during the preemption/interrupt window between `p521_nonce_function_rfc6979` returning and `p521_ecmult_gen` overwriting that stack depth.
2. **Clean compiler/target controls & environment scope:** `clang-18 -Os` (scalar loop), `-mgeneral-regs-only`, `-fno-vectorize`, `-msse4.1` (register-only `pextrb`), and `gcc 13.3 -O2/-O3` emit **0 bytes** of unwiped `T[49..64]` spill. `clang-22` was not installed in this verification environment and upstream binaries were not executed; all spill instructions, cleared stack ranges, and frame depths were proved directly via static `clang-18` / `gcc` compilation (`-c`) and `objdump -dr` paired with pure-Python RFC 6979 HMAC-SHA-512 verification. Because the root cause is LLVM's baseline SSE2 lowering of `extractelement <16 x i8>, 15` when SSE4.1 `pextrb` is unavailable, any LLVM release targeting baseline `x86-64` without `-msse4.1`/`-mgeneral-regs-only`/`-fno-vectorize` faces the same architectural mechanism.
3. **Exploitation boundary:** Recovering the spilled 128 nonce bits from freed stack memory requires a local stack-disclosure primitive (such as an uninitialized stack read, crash dump, or interrupt/debug memory read).

### Refutation & Distinction from Prior Art
- **Directly refutes `GRV-085590` at compiled binary level:** `GRV-085590` audited `p521_nonce_function_rfc6979` (`p521_impl.h:474-514`) at source level, confirmed that `rng`, `keydata`, and `T` are cleared on every path, and explicitly listed compiled-code verification as omitted. Compiled `clang-18 -O2/-O3` x86-64 object disassembly proves that `secp256k1_memclear_explicit(T, sizeof(T))` misses a compiler-emitted 16-byte XMM spill copy of `T[49..64]`.
- **Qualifies `GRV-076023`, `GRV-085543`, and `GRV-085593`:** Those source-level null results verified unconditional clearing of HMAC/SHA-512 contexts and `rng`/`keydata`/`T` in C source; this finding demonstrates that source-level explicit clearing of `T` does not prevent x86-64 SSE2 vector-epilogue spilling of 128 raw nonce bits.
- **Distinct from `FND-119830` and `FND-164272`:** `FND-119830` reports `p521_keccak_f1600` SHAKE256 state residue at `-O3`, and `FND-164272` reports `p521_scalar_add` spilled secret sum/output words; neither addresses the SSE2 `movdqa` lane-extraction spill of `T[49..64]` in `p521_nonce_function_rfc6979`.

See `evidence/clang18_rfc6979_xmm_spill_repro.md` for pure-Python RFC 6979 HMAC-SHA-512 verification, read-only static compilation commands, and verbatim `objdump -dr` disassembly across all 11 verified configurations.
