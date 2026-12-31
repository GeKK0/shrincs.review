# Evidence: Missing `secp256k1_memclear_explicit` in `9x58` `field_9x58_impl.h` Normalize & Half Routines on ARM Cortex-M0 GCC (`-O1`, `-O2`, `-O3`, `-Os`)

## Environment & Pinned Target
- **Repository:** `rbitcoin-org/libsecp521r1` at commit `5576d1da62415864b2046e0e208ad63f89d95258` (`PIN-EXT-ext-libsecp521r1`)
- **Pinned files & verified git blob SHAs:**
  - `p521/src/field_9x58_impl.h` (`9add48b40288726187fb58d64249f0a3587b246b`, lines `43-157` and `443-461`)
  - `p521/src/field_21x25_impl.h` (`0ba766e7357c1d18aebd5e841677ca7de5f9924e`, lines `41-130` and `406-419`)
  - `p521/src/group_impl.h` (`e4879a33d4acb762f2fd5531d3a1b34d925a21b7`, lines `754-810`)
  - `p521/src/ecmult_gen_impl.h` (`4aff7f1cfacda0895129a00726ce293943824a68`, lines `47-112`)
  - `p521/README.md` (`7a31248104e815790ffd60f8a6753c8530e94a42`, lines `74-75`)
- **Primary compiler:** `arm-none-eabi-gcc (15:13.2.rel1-2) 13.2.1 20231009`
- **Comparison / control compilers:** `Ubuntu clang version 18.1.3 (1ubuntu1)` (`--target=thumbv6m-none-eabi -mcpu=cortex-m0`), `gcc (Ubuntu 13.3.0-6ubuntu2~24.04.1) 13.3.0` (`x86_64-linux-gnu`)

## Reproducible Build Commands (Run from Repository Root `libsecp521r1/`)
```sh
DEFS="-DECMULT_WINDOW_SIZE=13 -DENABLE_MODULE_EXTRAKEYS -DENABLE_MODULE_HD -DENABLE_MODULE_SCHNORRSIG -DENABLE_MODULE_SILENTPAYMENTS"
INC="-Ip521/include -Ip521/src -Isrc"
WARN="-std=c89 -Wno-long-long -Wno-unused-function"

# 1. ARM Cortex-M0 GCC 13.2.1 — 9x58 backend (-O1, -O2, -O3, -Os)
for opt in O1 O2 O3 Os; do
    arm-none-eabi-gcc -$opt -mcpu=cortex-m0 -mthumb -DUSE_FORCE_WIDEMUL_INT128_STRUCT \
        $WARN $DEFS $INC -c p521/src/secp521r1.c -o cm0_gcc_9x58_${opt}.o
done

# 2. Control: ARM Cortex-M0 GCC 13.2.1 — 21x25 backend (-O2, -O3)
for opt in O2 O3; do
    arm-none-eabi-gcc -$opt -mcpu=cortex-m0 -mthumb -DUSE_FORCE_WIDEMUL_INT64 \
        $WARN $DEFS $INC -c p521/src/secp521r1.c -o cm0_gcc_21x25_${opt}.o
done

# 3. Secondary compiler: ARM Cortex-M0 clang-18 — 9x58 backend (-O1, -O2, -O3, -Os)
for opt in O1 O2 O3 Os; do
    clang-18 -$opt --target=thumbv6m-none-eabi -mcpu=cortex-m0 -DUSE_FORCE_WIDEMUL_INT128_STRUCT \
        -ffreestanding $WARN $DEFS $INC -c p521/src/secp521r1.c -o cm0_c18_9x58_${opt}.o
done

# 4. Control: x86-64 GCC 13.3.0 — 9x58 backend (-O2)
gcc -O2 $WARN $DEFS $INC -c p521/src/secp521r1.c -o x64_gcc_9x58_O2.o
```

## Source Asymmetry (`field_21x25_impl.h` vs `field_9x58_impl.h`)
In `p521/src/field_21x25_impl.h`, all five routines clear their local limb array `uint32_t t[21]`:
- `p521_fe_impl_normalize`: line `67` — `secp256k1_memclear_explicit(t, sizeof(t));`
- `p521_fe_impl_normalize_weak`: line `81` — `secp256k1_memclear_explicit(t, sizeof(t));`
- `p521_fe_impl_normalize_var`: line `108` — `secp256k1_memclear_explicit(t, sizeof(t));`
- `p521_fe_impl_normalizes_to_zero`: line `127` — `secp256k1_memclear_explicit(t, sizeof(t));`
- `p521_fe_impl_half`: line `418` — `secp256k1_memclear_explicit(t, sizeof(t));`

In `p521/src/field_9x58_impl.h`, all five matching routines declare scalar locals `uint64_t t0, t1, ..., t8` and omit `secp256k1_memclear_explicit` completely (lines `43-82`, `84-101`, `103-137`, `139-157`, and `443-461`).

## Summary Measurements from `arm-none-eabi-objdump -d`

### ARM Cortex-M0 `arm-none-eabi-gcc 13.2.1` (`9x58`, `-DUSE_FORCE_WIDEMUL_INT128_STRUCT`)
| Opt | Function | Symbol Addr | Pushed Regs | `sub sp` | Total Frame | `bl` Calls | Store Slots (`str r*, [sp, #k]`) |
|---|---|---|---:|---:|---:|---:|---|
| `-O1` | `p521_fe_impl_normalize` | `0x00e6` | 7 (`28 B`) | `68 B` | `96 B` | `0` | 16 (`64 B`, `0..60`) |
| `-O1` | `p521_fe_impl_normalize_weak` | `0x0374` | 5 (`20 B`) | `76 B` | `96 B` | `0` | 18 (`72 B`, `0..68`) |
| `-O1` | `p521_fe_impl_normalize_var` | `0x04ac` | 5 (`20 B`) | `76 B` | `96 B` | `0` | 18 (`72 B`, `0..68`) |
| `-O1` | `p521_fe_impl_normalizes_to_zero` | `0x0704` | 6 (`24 B`) | `72 B` | `96 B` | `0` | 18 (`72 B`, `0..68`) |
| `-O1` | `p521_fe_impl_half` | `0x0da6` | 7 (`28 B`) | `76 B` | `104 B` | `0` | 18 (`72 B`, `0..68`) |
| `-O2` | `p521_fe_impl_normalize` | `0x00ec` | 7 (`28 B`) | `68 B` | `96 B` | `0` | 16 (`64 B`, `0..60`) |
| `-O2` | `p521_fe_impl_normalize_weak` | `0x037c` | 5 (`20 B`) | `76 B` | `96 B` | `0` | 18 (`72 B`, `0..68`) |
| `-O2` | `p521_fe_impl_normalize_var` | `0x04b4` | 6 (`24 B`) | `64 B` | `88 B` | `0` | 16 (`64 B`, `0..60`) |
| `-O2` | `p521_fe_impl_normalizes_to_zero` | `0x0718` | 6 (`24 B`) | `72 B` | `96 B` | `0` | 18 (`72 B`, `0..68`) |
| `-O2` | `p521_fe_impl_half` | `0x0e94` | 7 (`28 B`) | `76 B` | `104 B` | `0` | 18 (`72 B`, `0..68`) |
| `-O3` | `p521_fe_impl_normalize` | `0x00ec` | 7 (`28 B`) | `68 B` | `96 B` | `0` | 16 (`64 B`, `0..60`) |
| `-O3` | `p521_fe_impl_normalize_weak` | `0x037c` | 5 (`20 B`) | `76 B` | `96 B` | `0` | 18 (`72 B`, `0..68`) |
| `-O3` | `p521_fe_impl_normalize_var` | `0x04b4` | 6 (`24 B`) | `64 B` | `88 B` | `0` | 16 (`64 B`, `0..60`) |
| `-O3` | `p521_fe_impl_normalizes_to_zero` | `0x0718` | 6 (`24 B`) | `72 B` | `96 B` | `0` | 18 (`72 B`, `0..68`) |
| `-O3` | `p521_fe_impl_half` | `0x0d88` | 7 (`28 B`) | `76 B` | `104 B` | `0` | 18 (`72 B`, `0..68`) |
| `-Os` | `p521_fe_impl_normalize` | `0x025a` | 5 (`20 B`) | `92 B` | `112 B` | `0` | 21 (`84 B`, `0..76, 84`) |
| `-Os` | `p521_fe_impl_normalize_weak` | `0x04d8` | 5 (`20 B`) | `68 B` | `88 B` | `0` | 16 (`64 B`, `0..60`) |
| `-Os` | `p521_fe_impl_normalize_var` | `0x0612` | 5 (`20 B`) | `76 B` | `96 B` | `0` | 18 (`72 B`, `0..68`) |
| `-Os` | `p521_fe_impl_normalizes_to_zero` | `0x086c` | 5 (`20 B`) | `68 B` | `88 B` | `0` | 16 (`64 B`, `0..60`) |
| `-Os` | `p521_fe_impl_half` | `0x1112` | 5 (`20 B`) | `76 B` | `96 B` | `0` | 18 (`72 B`, `0..68`) |

### Secondary Compiler & Clean Controls
- **Cortex-M0 `clang-18` `9x58`:**
  - `p521_fe_impl_normalize_var` (`-O1/-O2/-O3/-Os`): `push {r4-r7, lr}` (`20 B`) + `sub sp, #108` (`128 B` total frame), `0` `bl` calls, **27 store slots (`108 B`, `[sp+0..104]`)**.
  - `-Os` also emits out-of-line `p521_fe_impl_normalize` (`sub sp, #72`, `0` `bl`, 18 slots / `72 B`), `p521_fe_impl_normalizes_to_zero` (`sub sp, #60`, `0` `bl`, 15 slots / `60 B`), and `p521_fe_impl_half` (`sub sp, #12`, `0` `bl`, 3 slots / `12 B`).
- **Cortex-M0 `arm-none-eabi-gcc 13.2.1` `21x25` (`-O2`, `-O3`) control:**
  - All five routines emit an explicit `bl 0 <memset>` in their epilogue (`p521_fe_impl_normalize`, `p521_fe_impl_normalize_weak`, `p521_fe_impl_normalize_var`, `p521_fe_impl_normalizes_to_zero`, `p521_fe_impl_half`).
- **x86-64 `gcc 13.3.0 -O2` `9x58` control:**
  - `p521_fe_impl_normalize` (`0xc60`), `p521_fe_impl_normalize_weak` (`0xde0`), `p521_fe_impl_normalize_var` (`0xeb0`), `p521_fe_impl_normalizes_to_zero` (`0x1040`), and `p521_fe_impl_half` (`0x1500`) each have **`0` `%rsp` references** (all 9 limbs stay in x86-64 GPRs).

## Verbatim Thumb-1 Disassembly Excerpts (`cm0_gcc_9x58_O2.o`)

### 1. `p521_fe_impl_normalizes_to_zero` (`0x718`, identical in `-O2` and `-O3`)
```asm
00000718 <p521_fe_impl_normalizes_to_zero>:
     718: b5f0      push    {r4, r5, r6, r7, lr}
     ...
     72a: b500      push    {lr}
     72c: b092      sub     sp, #72         @ 0x48 (total frame = 24 + 72 = 96 B)
     72e: 9006      str     r0, [sp, #24]   @ initial r->n[2].lo
     730: 9107      str     r1, [sp, #28]   @ initial r->n[2].hi
     ...
     756: 9110      str     r1, [sp, #64]   @ pre-carry r->n[7].lo (never overwritten)
     758: 9211      str     r2, [sp, #68]   @ pre-carry r->n[7].hi (never overwritten)
     75e: 9304      str     r3, [sp, #16]   @ (r->n[8] & P521_FE_TOPM).lo
     764: 9305      str     r3, [sp, #20]   @ (r->n[8] & P521_FE_TOPM).hi
     ...
     782: 9000      str     r0, [sp, #0]    @ t0.lo = (r->n[0] + (r->n[8]>>57)).lo
     784: 9101      str     r1, [sp, #4]    @ t0.hi
     792: 9502      str     r5, [sp, #8]    @ t1.lo
     794: 9603      str     r6, [sp, #12]   @ t1.hi
     7a2: 9406      str     r4, [sp, #24]   @ t3.lo (t2 remains in r0:r1)
     7a4: 9507      str     r5, [sp, #28]   @ t3.hi
     7b2: 9508      str     r5, [sp, #32]   @ t4.lo
     7b4: 9609      str     r6, [sp, #36]   @ t4.hi
     7c2: 960a      str     r6, [sp, #40]   @ t5.lo
     7c4: 970b      str     r7, [sp, #44]   @ t5.hi
     7de: 920c      str     r2, [sp, #48]   @ t6.lo
     7e0: 930d      str     r3, [sp, #52]   @ t6.hi
     7e2: 940e      str     r4, [sp, #56]   @ t7.lo
     7e4: 950f      str     r5, [sp, #60]   @ t7.hi
     ... (zero bl calls; no stack clearing) ...
     8ce: b012      add     sp, #72         @ 0x48
     8d0: bc80      pop     {r7}
     8d2: 46b8      mov     r8, r7
     8d4: bdf0      pop     {r4, r5, r6, r7, pc}
```
All 18 slots `[sp+0..68]` (`72 B`) hold carried limbs `t0, t1, t3, t4, t5, t6, t7`, `r->n[8] & P521_FE_TOPM`, and pre-carry `r->n[7]` (`463` independent secret bits of `r`). At `-Os` (`0x86c`, `sub sp, #68`, `88 B` total frame), `[sp+0..63]` holds carried `t0..t7` (`464` secret bits, `64 B`).

### 2. `p521_fe_impl_half` (`0xe94` at `-O2`; identical body at `0xd88` for `-O3`)
```asm
00000e94 <p521_fe_impl_half>:
     e94: b5f0      push    {r4, r5, r6, r7, lr}
     e96: 6883      ldr     r3, [r0, #8]    @ r->n[1].lo
     e98: 68c4      ldr     r4, [r0, #12]   @ r->n[1].hi
     e9a: 6805      ldr     r5, [r0, #0]    @ r->n[0].lo
     e9c: 6846      ldr     r6, [r0, #4]    @ r->n[0].hi
     e9e: 4647      mov     r7, r8
     ea0: 46ce      mov     lr, r9
     ea2: b580      push    {r7, lr}
     ea4: b093      sub     sp, #76         @ 0x4c (total frame = 28 + 76 = 104 B)
     ea8: 9300      str     r3, [sp, #0]    @ initial r->n[1].lo
     eaa: 9401      str     r4, [sp, #4]    @ initial r->n[1].hi
     ...
     ef2: 950e      str     r5, [sp, #56]   @ original r->n[0].lo (never overwritten)
     ef4: 960f      str     r6, [sp, #60]   @ original r->n[0].hi (never overwritten)
     efe: 9510      str     r5, [sp, #64]   @ mask.lo = -(t0 & 1)
     f00: 9611      str     r6, [sp, #68]   @ mask.hi
     f02: 9c02      ldr     r4, [sp, #8]    @ r->n[2].lo
     f04: 9d03      ldr     r5, [sp, #12]   @ r->n[2].hi
     f0a: 18a4      adds    r4, r4, r2      @ + one.lo
     f0c: 415d      adcs    r5, r3          @ + one.hi
     f12: 9400      str     r4, [sp, #0]    @ final [sp+0..3] = (r->n[2] + one).lo (OVERHANGS normalizes_to_zero!)
     f14: 9501      str     r5, [sp, #4]    @ final [sp+4..7] = (r->n[2] + one).hi (OVERHANGS normalizes_to_zero!)
     ... (zero bl calls; no stack clearing) ...
    1090: b013      add     sp, #76         @ 0x4c
    1092: bcc0      pop     {r6, r7}
    1094: 46b9      mov     r9, r7
    1096: 46b0      mov     r8, r6
    1098: bdf0      pop     {r4, r5, r6, r7, pc}
```
At `-Os` (`0x1112`, `push {r4-r7, lr}` `20 B` + `sub sp, #76` = `96 B` total frame), instructions `0x1170–0x1176` store `(r->n[1] + one)` directly into `[sp+0..7]`, which likewise overhangs `p521_fe_impl_cmov` (`48 B`) and tail `p521_fe_impl_normalizes_to_zero` (`88 B`) by `8 B`.

### 3. Call-Chain Stack Geometry (`p521_ecmult_gen` -> `p521_gej_impl_add_ge` -> `half` / `normalizes_to_zero`)
Literal-pool `add sp, r4` allocations verified in `cm0_gcc_9x58_{O1,O2,O3,Os}.o`:

| Opt | `p521_ecmult_gen` Frame | `p521_gej_impl_add_ge` Frame | Last `bl` Calls in `p521_gej_impl_add_ge` | `half` vs `normalizes_to_zero` Frame | Post-`gej_impl_add_ge` Calls in `p521_ecmult_gen` |
|---|---:|---:|---|---|---|
| `-O1` | `36 + 676 = 712 B` | `36 + 1084 = 1120 B` | `p521_fe_impl_half`, `p521_fe_impl_normalizes_to_zero` | `104 B` vs `96 B` (`+8 B` overhang) | `memset`, `memset`, `p521_ge_clear` (`8 B`+`memset`), `memset` |
| `-O2` | `36 + 684 = 720 B` | `36 + 1092 = 1128 B` | `p521_fe_impl_half`, `p521_fe_impl_normalizes_to_zero` | `104 B` vs `96 B` (`+8 B` overhang) | 4 × `memset` |
| `-O3` | `36 + 1364 = 1400 B` | `36 + 1412 = 1448 B` | `p521_fe_impl_half`, `p521_fe_impl_normalizes_to_zero` | `104 B` vs `96 B` (`+8 B` overhang) | 4 × `memset` |
| `-Os` | `20 + 620 = 640 B` | `20 + 1028 = 1048 B` | `half`, `3× cmov` (`48 B`), `normalizes_to_zero` | `96 B` vs `88 B` (`+8 B` overhang) | `2× memzero_explicit`, `p521_ge_clear`, `p521_fe_clear` (`<= 24 B`) |

Because `p521_gej_impl_add_ge`'s frame exceeds `1048 B` while `p521_ecmult_gen`'s epilogue only invokes `memset` / `secp256k1_memzero_explicit`, both `p521_fe_impl_normalizes_to_zero`'s entire `72 B` (`64 B` `-Os`) spill area and `p521_fe_impl_half`'s `8 B` bottom overhang (`[sp+0..7]`) survive return from `p521_gej_impl_add_ge` and `p521_ecmult_gen`.

### 4. Caller Depth Caveat (`secp521r1_ec_pubkey_create_helper`, `-O2`)
In `cm0_gcc_9x58_O2.o`, inside `secp521r1_ec_pubkey_create_helper`:
- `p521_ecmult_gen` (`720 B`) -> `p521_gej_impl_add_ge` (`1128 B`) -> `p521_fe_impl_half` (`104 B`) reaches **`1952 B`** below the helper's stack pointer.
- Subsequently, `p521_fe_impl_inv` (`16 + 144 = 160 B`) -> `p521_modinv64` (`36 + 1156 = 1192 B`) -> `p521_modinv64_update_de_62` (`36 + 708 = 744 B`) reaches **`2096 B`**, overwriting the `1952 B` region before `secp521r1_ec_pubkey_create` returns.

### 5. Pure-Python `9x58` Normalize / Half Arithmetic & Bit-Width Check
Verified against `p = 2^521 - 1`, `P521_FE_M = 2^58 - 1`, `P521_FE_TOPM = 2^57 - 1`:
- `p521_fe_impl_normalizes_to_zero` (`-O1/-O2/-O3`) spills 7 full 58-bit limbs (`t0, t1, t3..t7`) plus top 57-bit limb (`r->n[8] & P521_FE_TOPM`) = `7 * 58 + 57 = 463` independent bits (and at `-Os`, `t0..t7` = `8 * 58 = 464` bits).
- `p521_fe_impl_half` (`-Os`) spills all 9 limbs (`8 * 58 + 57 = 521` bits across `72 B`); at `-O1/-O2/-O3`, the `8 B` overhang `[sp+0..7]` holds `t2 + (P521_FE_M & mask)` (`58+` bits of `r->y`).
- All checks above are strictly compile-only (`-c` + `arm-none-eabi-objdump -dr`) plus pure-Python arithmetic; zero upstream binaries or QEMU emulators were executed.
