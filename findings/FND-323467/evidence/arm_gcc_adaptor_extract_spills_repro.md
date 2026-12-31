# Evidence: ARM GCC 13.2.1 `-O3` Pure-Release (`-g0`) Secret Spills in `secp521r1_adaptor_extract`

## Environment & Pinned Target
- **Repository:** `rbitcoin-org/libsecp521r1` at commit `5576d1da62415864b2046e0e208ad63f89d95258` (`PIN-EXT-ext-libsecp521r1`)
- **Pinned files & verified git blob SHAs:**
  - `p521/src/modules/schnorrsig/main_impl.h` (`1388b9f9aba2f0ae14d5b561a090cee6b1fba50e`, lines `276-338`: `secp521r1_adaptor_extract`)
  - `p521/include/secp521r1_schnorrsig.h` (`41155acf4828642b2cef74ea8528b48c5abc656a`, lines `65-73`: public API declaration)
  - `p521/src/ctime_tests.c` (`ae2df246c225fc0d39776ca1858ed25c598b32b4`, lines `252-268`: `run_api_ctime_tests` Valgrind secret classification)
  - `p521/README.md` (`7a31248104e815790ffd60f8a6753c8530e94a42`, lines `74-75`: explicit stack scrubbing statement)
  - `p521/src/scalar_impl.h` (`8278df4baf268279963cdadd4825db7f699ccb2d`, lines `242-250`, `486-494`: `p521_scalar_get_b66`, `p521_scalar_is_zero`)
- **Compilers verified (32 pure-release `-g0` static object builds; zero hardware, QEMU, or upstream binary execution):**
  - `arm-none-eabi-gcc (15:13.2.rel1-2) 13.2.1 20231009` (default `-g0`; 16 builds across Cortex-M0/M3, `21x25`/`9x58s`, `-O1/-O2/-O3/-Os`)
  - `Ubuntu clang version 18.1.3 (1ubuntu1)` (default `-g0`, control; 8 builds across Cortex-M0/M3, `21x25`, `-O1/-O2/-O3/-Os`)
  - `clang version 22.1.8` (via `zig cc` `0.17.1`, explicit `-g0`, control; 8 builds across Cortex-M0/M3, `21x25`, `-O1/-O2/-O3/-Os`)
- **Debug-section audit:** `arm-none-eabi-readelf -S <obj>.o | grep -c '\.debug'` returned **`0`** for all 32 `.o` object files.

## Pinned Source Excerpt (`p521/src/modules/schnorrsig/main_impl.h:305-338`)
```c
    p521_scalar_set_b66(&s, sig132 + 66, &ov1);
    p521_scalar_set_b66(&z, presig132 + 66, &ov2);
    p521_scalar_negate(&z, &z);
    p521_scalar_add(&t, &s, &z);
    ok = (int)(!ov1) & (int)(!ov2) & (int)(!p521_scalar_is_zero(&t));

    if (adaptor_point != NULL) {
        p521_ge check_T;
        p521_gej check_Tj;
        p521_scalar t_eff = t;
        /* Constant-time multiplication of secret t (never leaks t via timing/cache!). */
        p521_scalar_cmov(&t_eff, &p521_scalar_one, !ok);
        p521_ecmult_gen(&ctx->ecmult_gen_ctx, &check_Tj, &t_eff);
        p521_ge_set_gej(&check_T, &check_Tj);
        p521_fe_normalize(&check_T.x);
        p521_fe_normalize(&check_T.y);
        p521_fe_normalize(&T.x);
        p521_fe_normalize(&T.y);
        ok &= p521_fe_equal(&check_T.x, &T.x) & p521_fe_equal(&check_T.y, &T.y);
        p521_scalar_clear(&t_eff);
        p521_gej_clear(&check_Tj);
        p521_ge_clear(&check_T);
        p521_ge_clear(&T);
    }

    p521_scalar_get_b66(adaptor_secret66, &t);
    secp256k1_memczero(adaptor_secret66, 66, !ok);
    secp521r1_declassify(ctx, &ok, sizeof(ok));

    p521_scalar_clear(&s);
    p521_scalar_clear(&z);
    p521_scalar_clear(&t);
    return ok;
```

## Reproducible Static Cross-Compilation & Disassembly Commands

Run from the root of a clean checkout of `rbitcoin-org/libsecp521r1` at commit `5576d1da62415864b2046e0e208ad63f89d95258` (static `-c` compilation only; no compiled object is linked or executed):

```sh
MODS="-DECMULT_WINDOW_SIZE=13 -DENABLE_MODULE_EXTRAKEYS -DENABLE_MODULE_HD -DENABLE_MODULE_SCHNORRSIG -DENABLE_MODULE_SILENTPAYMENTS"
INC="-Ip521/include -Ip521/src -Isrc"
WARN="-std=c89 -Wno-long-long -Wno-unused-function"

# 1. arm-none-eabi-gcc 13.2.1 (Cortex-M0 and Cortex-M3; -O1/-O2/-O3/-Os; 21x25 default & 9x58s)
for cpu in cortex-m0 cortex-m3; do
  tag=$([ "$cpu" = "cortex-m0" ] && echo "cm0" || echo "cm3")
  for opt in O1 O2 O3 Os; do
    arm-none-eabi-gcc -mcpu=$cpu -mthumb -$opt $WARN $MODS $INC \
      -c p521/src/secp521r1.c -o gcc13_${tag}_21x25_${opt}.o
    arm-none-eabi-objdump -d -r --disassemble=secp521r1_adaptor_extract gcc13_${tag}_21x25_${opt}.o > gcc13_${tag}_21x25_${opt}.dis
    arm-none-eabi-gcc -mcpu=$cpu -mthumb -$opt $WARN $MODS -DUSE_FORCE_WIDEMUL_INT128_STRUCT $INC \
      -c p521/src/secp521r1.c -o gcc13_${tag}_9x58s_${opt}.o
    arm-none-eabi-objdump -d -r --disassemble=secp521r1_adaptor_extract gcc13_${tag}_9x58s_${opt}.o > gcc13_${tag}_9x58s_${opt}.dis
  done
done

# 2. Clean controls: Ubuntu Clang 18.1.3 and Clang 22.1.8 (zig cc 0.17.1 -g0) across Cortex-M0/M3 and -O1/-O2/-O3/-Os
for cpu in cortex-m0 cortex-m3; do
  tag=$([ "$cpu" = "cortex-m0" ] && echo "cm0" || echo "cm3")
  tgt=$([ "$cpu" = "cortex-m0" ] && echo "thumbv6m-none-eabi" || echo "thumbv7m-none-eabi")
  zcpu=$([ "$cpu" = "cortex-m0" ] && echo "cortex_m0" || echo "cortex_m3")
  for opt in O1 O2 O3 Os; do
    clang-18 --target=$tgt -mcpu=$cpu -mthumb -isystem /usr/include/newlib \
      -$opt $WARN $MODS $INC -c p521/src/secp521r1.c -o clang18_${tag}_21x25_${opt}.o
    arm-none-eabi-objdump -d -r --disassemble=secp521r1_adaptor_extract clang18_${tag}_21x25_${opt}.o > clang18_${tag}_21x25_${opt}.dis

    zig cc -target thumb-freestanding-eabi -mcpu=$zcpu -isystem /usr/include/newlib \
      -g0 -$opt $WARN $MODS $INC -c p521/src/secp521r1.c -o z22_${tag}_21x25_${opt}.o
    arm-none-eabi-objdump -d -r --disassemble=secp521r1_adaptor_extract z22_${tag}_21x25_${opt}.o > z22_${tag}_21x25_${opt}.dis
  done
done
```

## Verbatim Disassembly & Exact Slot-by-Slot Audit

### 1. ARM Cortex-M0: `arm-none-eabi-gcc 13.2.1 -mcpu=cortex-m0 -mthumb -O3` (`21x25` default)
Frame setup (`0x1ade0`): `push {r4-r7, lr}` + `push {r5-r7, lr}` (high regs, 36 B total) + `add sp, r4` (`r4 = 0xfffffb84 = -1148`; 1184 B total).
Cleared local buffers at epilogue (`0x1b430..0x1b44c`):
- `s` (72 B): `[sp+88..159]` (`0x58..0x9f`, cleared at `0x1b436`)
- `z` (72 B): `[sp+160..231]` (`0xa0..0xe7`, `r8`, cleared at `0x1b442`)
- `t` (72 B): `[sp+232..303]` (`0xe8..0x12f`, `r5`, cleared at `0x1b44c`)

Unconditional CSE spills immediately after `p521_scalar_add` (`0x1af64`) and before `if (adaptor_point != NULL)` (`0x1aff0`):
```asm
    1af50: ad3a      add  r5, sp, #232 @ &t
    1af64: f7eb fc44 bl   67f0 <p521_scalar_add.isra.0>
    ...
    1af70: 696e      ldr  r6, [r5, #20] @ t.d[2].hi
    1af80: 6928      ldr  r0, [r5, #16] @ t.d[2].lo
    1af82: 69af      ldr  r7, [r5, #24] @ t.d[3].lo
    1af86: 9006      str  r0, [sp, #24] @ t.d[2].lo (32b) - SURVIVES (0 overwrites)
    1af8a: 9607      str  r6, [sp, #28] @ t.d[2].hi (32b) - SURVIVES (0 overwrites)
    1af8c: 69e8      ldr  r0, [r5, #28] @ t.d[3].hi
    1af90: 6a2e      ldr  r6, [r5, #32] @ t.d[4].lo
    1af92: 9708      str  r7, [sp, #32] @ t.d[3].lo (32b) - SURVIVES (0 overwrites)
    1af96: 6a6f      ldr  r7, [r5, #36] @ t.d[4].hi
    1af98: 9009      str  r0, [sp, #36] @ t.d[3].hi (32b) - SURVIVES (0 overwrites)
    1af9c: 960a      str  r6, [sp, #40] @ t.d[4].lo (32b) - SURVIVES (0 overwrites)
    1af9e: 6aa8      ldr  r0, [r5, #40] @ t.d[5].lo
    1afa2: 6aee      ldr  r6, [r5, #44] @ t.d[5].hi
    1afa4: 970b      str  r7, [sp, #44] @ t.d[4].hi (32b) - SURVIVES (0 overwrites)
    1afa8: 6b2f      ldr  r7, [r5, #48] @ t.d[6].lo
    1afaa: 900c      str  r0, [sp, #48] @ t.d[5].lo (32b) - SURVIVES (0 overwrites)
    1afae: 960d      str  r6, [sp, #52] @ t.d[5].hi (32b) - SURVIVES (0 overwrites)
    1afb0: 6b68      ldr  r0, [r5, #52] @ t.d[6].hi
    1afb4: 6bae      ldr  r6, [r5, #56] @ t.d[7].lo
    1afb6: 970e      str  r7, [sp, #56] @ t.d[6].lo (32b) - SURVIVES (0 overwrites)
    1afba: 6bef      ldr  r7, [r5, #60] @ t.d[7].hi
    1afbc: 900f      str  r0, [sp, #60] @ t.d[6].hi (32b) - SURVIVES (0 overwrites)
    1afc0: 9610      str  r6, [sp, #64] @ t.d[7].lo (32b) - SURVIVES (0 overwrites)
    1afc2: 6c28      ldr  r0, [r5, #64] @ t.d[8].lo (9 non-trivial bits)
    1afc6: 6c6e      ldr  r6, [r5, #68] @ t.d[8].hi (== 0)
    1afcc: 9605      str  r6, [sp, #20] @ t.d[8].hi (== 0, excluded)
    1afd0: 9711      str  r7, [sp, #68] @ t.d[7].hi (32b) - SURVIVES (0 overwrites)
    1afd2: 9004      str  r0, [sp, #16] @ t.d[8].lo (9b)  - SURVIVES (0 overwrites)
    ...
    1aff0: 2b00      cmp  r3, #0        @ if (adaptor_point != NULL)
    1aff2: d100      bne.n 1aff6
    1aff4: e100      b.n  1b1f8         @ NULL path skips straight to get_b66
```
Total surviving non-trivial secret bits on Cortex-M0 (`21x25`, `-O3`): `12 × 32 + 9 = 393` bits in `[sp+16, sp+24..68]` (0 overwrites; fires on both `adaptor_point != NULL` / `NULL` and both `ok == 1` / `ok == 0`).

### 2. ARM Cortex-M3: `arm-none-eabi-gcc 13.2.1 -mcpu=cortex-m3 -mthumb -O3` (`21x25` default)
Frame setup (`0x193d8`): `stmdb sp!, {r4-r9, sl, fp, lr}` (36 B) + `subw sp, sp, #1124` (1160 B total).
Cleared local buffers: `s` `[sp+64..135]`, `z` `[sp+136..207]`, `t` `[sp+208..279]` (`r4`), `t_eff` `[sp+280..351]`.

**Stage 1 (`0x19540..0x19594`, CSE of `p521_scalar_is_zero(&t)` before `if (adaptor_point != NULL)` at `0x195a6`):**
- `[sp+36]` (`0x19568`) = `t.d[6].hi` (32 bits) — **0 later overwrites**
- `[sp+40]` (`0x19576`) = `t.d[7].lo` (32 bits) — **0 later overwrites**
- `[sp+44]` (`0x19580`) = `t.d[7].hi` (32 bits) — **0 later overwrites**
- (`[sp+8..32]` are overwritten in Stage 2.)

**Stage 2 (`0x1979c..0x19878`, inlined `p521_scalar_get_b66(&t)` running unconditionally on both `adaptor_point != NULL`/`NULL` and both `ok == 1`/`0`, before `secp256k1_memczero` and `p521_scalar_clear`):**
```asm
    1979c: 2300      movs  r3, #0
    1979e: 461f      mov   r7, r3       @ r7 = 0 (upper 16 bits of each sp+8..32 slot stay 0)
    ...
    197d0: 6c26      ldr   r6, [r4, #64] @ t.d[8].lo
    197d2: 6c62      ldr   r2, [r4, #68] @ t.d[8].hi
    197d4: 0a36      lsrs  r6, r6, #8
    197d6: ea46 6602 orr.w r6, r6, r2, lsl #24
    197da: 463a      mov   r2, r7        @ r2 = 0
    197dc: f366 0207 bfi   r2, r6, #0, #8  @ byte 0 = (t.d[8].lo >> 8) & 0xff (1 non-trivial bit)
    197e0: 6c26      ldr   r6, [r4, #64]
    197e2: f366 220f bfi   r2, r6, #8, #8  @ byte 1 = t.d[8].lo & 0xff (8 non-trivial bits)
    197e8: 9202      str   r2, [sp, #8]    @ 9 unique non-trivial bits of t.d[8].lo
    ...
    19800: 9203      str   r2, [sp, #12]   @ t.d[7].lo[15:0] (duplicates [sp+40], 0 new bits)
    19818: 9204      str   r2, [sp, #16]   @ t.d[6].lo[15:0] (16 unique bits; [sp+36] is d[6].hi)
    19830: 9205      str   r2, [sp, #20]   @ t.d[5].lo[15:0] (16 unique bits)
    19848: 9206      str   r2, [sp, #24]   @ t.d[4].lo[15:0] (16 unique bits)
    19860: 9607      str   r6, [sp, #28]   @ t.d[3].lo[15:0] (16 unique bits)
    19878: 9208      str   r2, [sp, #32]   @ t.d[2].lo[15:0] (16 unique bits)
```
Exact Cortex-M3 (`21x25`, `-O3`) unique non-trivial bit accounting:
- Untouched raw 32-bit half-limbs (`[sp+36, sp+40, sp+44]`): `3 × 32 = 96` bits (`t.d[6].hi`, `t.d[7].lo`, `t.d[7].hi`).
- Unique packed non-trivial bits from `p521_scalar_get_b66` (`[sp+8, sp+16, sp+20, sp+24, sp+28, sp+32]`): `9 + 5 × 16 = 89` bits (plus `16` duplicate bits of `t.d[7].lo[15:0]` at `[sp+12]`).
- **Total unique non-trivial bits surviving return:** **`96 + 89 = 185` bits** across 10 unwiped 32-bit stack slots `[sp+8..44]`.

### 3. Clean Control Example: `arm-none-eabi-gcc 13.2.1 -O2` (Cortex-M0, `21x25`)
At `-O2`, GCC keeps `p521_scalar_is_zero(&t)` as a tight 9-iteration loop accumulating in `r1`/`r2` (`0xb9f0..0xb9fc`) and calls `p521_scalar_get_b66` out-of-line, spilling **0 bits** of scalar `t`:
```asm
    b9d8: f7f6 f950 bl    1c7c <p521_scalar_add.isra.0>
    ...
    b9f0: 681c      ldr   r4, [r3, #0]
    b9f2: 6858      ldr   r0, [r3, #4]
    b9f4: 3308      adds  r3, #8
    b9f6: 4321      orrs  r1, r4
    b9f8: 4302      orrs  r2, r0
    b9fa: 429f      cmp   r7, r3
    b9fc: d1f8      bne.n b9f0
```
Similarly, `clang-18` (`0x185dc..0x18620` on M0 `-O3`, `0x1b25e..0x1b2ac` on M3 `-O3`) and `clang-22` (`0x1198e..0x119d2` on M0 `-O3`, `0x1182a..0x11878` on M3 `-O3`) OR all 18 words of `t` directly in registers without spilling any limb of `t` to the stack.

## Independent Pure-Python P-521 Adaptor Scalar & Bit-Accounting Verification
```python
n = 0x01fffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffa51868783bf2f966b7fcc0148f709a5d03bb5c9b8899c47aebb6fb71e91386409
assert n.bit_length() == 521 and (n >> 521) == 0

max_t = n - 1
limbs = [(max_t >> (64 * i)) & ((1 << 64) - 1) for i in range(9)]
assert limbs[8] == 0x1ff and (limbs[8] >> 32) == 0  # exactly 9 non-trivial bits in d[8].lo; d[8].hi == 0

# Sample adaptor extraction identity t = (s - z) mod n
t_secret = 0x01a3b5c7d9e1f2030405060708090a0b0c0d0e0f101112131415161718191a1b1c1d1e1f202122232425262728292a2b2c2d2e2f303132333435363738393a3b3c
z = 0x00deadbeefcafebabe112233445566778899aabbccddeeff00112233445566778899aabbccddeeff123456789abcdef0123456789abcdef0123456789abcdef012
s = (z + t_secret) % n
assert (s - z) % n == t_secret

# Disjoint non-trivial bit sets spilled on Cortex-M0 and Cortex-M3 (21x25, -O3)
m0_bits = set(range(128, 512)) | set(range(512, 521))  # t.d[2..7] (384b) + t.d[8].lo[8:0] (9b)
m3_raw = set(range(416, 448)) | set(range(448, 480)) | set(range(480, 512))  # d[6].hi, d[7].lo, d[7].hi
m3_packed = (
    set(range(512, 521))       # [sp+8]  = d[8].lo[8:0] (9b)
    | set(range(448, 464))     # [sp+12] = d[7].lo[15:0] (16b, subset of m3_raw -> 0 new bits)
    | set(range(384, 400))     # [sp+16] = d[6].lo[15:0] (16b)
    | set(range(320, 336))     # [sp+20] = d[5].lo[15:0] (16b)
    | set(range(256, 272))     # [sp+24] = d[4].lo[15:0] (16b)
    | set(range(192, 208))     # [sp+28] = d[3].lo[15:0] (16b)
    | set(range(128, 144))     # [sp+32] = d[2].lo[15:0] (16b)
)
assert len(m0_bits) == 393
assert len(m3_raw) == 96 and len(m3_packed - m3_raw) == 89 and len(m3_raw | m3_packed) == 185
print(f"VERIFIED: P-521 n=521b, max d[8]=0x{limbs[8]:x}, M0={len(m0_bits)}b, M3={len(m3_raw|m3_packed)}b ({len(m3_raw)} raw + {len(m3_packed-m3_raw)} unique packed)")
```

### Pure-Python Output
```text
VERIFIED: P-521 n=521b, max d[8]=0x1ff, M0=393b, M3=185b (96 raw + 89 unique packed)
```
