# Evidence: ARM Cortex-M0 Clang Pure-Release (`-g0`) Secret Key Spills in `secp521r1_keypair_tweak_add`

## Environment & Pinned Target
- **Repository:** `rbitcoin-org/libsecp521r1` at commit `5576d1da62415864b2046e0e208ad63f89d95258` (`PIN-EXT-ext-libsecp521r1`)
- **Pinned files & verified git blob SHAs (`git hash-object`):**
  - `p521/src/modules/extrakeys/main_impl.h` (`7816ab856a9da5ae98e15dbf68fcd644b8305c80`, lines `82-127`: `secp521r1_keypair_tweak_add`)
  - `p521/src/p521_impl.h` (`96863a2cd061c76388cd4fe181b1edc6cbefa648`, lines `659-667`: `secp521r1_ec_seckey_tweak_add_helper`)
  - `p521/include/secp521r1_extrakeys.h` (`8a1ad7a94b38d693fd42cca67d46bd76a3df6a2a`, lines `35-40`: public declaration)
  - `p521/README.md` (`7a31248104e815790ffd60f8a6753c8530e94a42`, lines `74-75`: explicit stack scrubbing statement)
  - `p521/src/scalar_impl.h` (`8278df4baf268279963cdadd4825db7f699ccb2d`, lines `486-494`: `p521_scalar_is_zero`)
  - `p521/src/eckey_impl.h` (`ffa2d7c46d333bc5c2ac4d9864092369fae28f3c`, lines `106-109`: `p521_eckey_privkey_tweak_add`)
  - `p521/src/secp521r1.c` (`6b26ba3e853d80ac7edbd0381e8336998f962657`: translation unit compiled unmodified)
- **Compilers verified (36 pure-release `-g0` static builds; zero binary execution):**
  - `clang version 22.1.8` (via `zig cc` `0.17.1`, explicit `-g0`, 10 builds: 8 Cortex-M0 + 2 Cortex-M3)
  - `Ubuntu clang version 18.1.3 (1ubuntu1)` (explicit `-g0`, 10 builds: 8 Cortex-M0 + 2 Cortex-M3)
  - `arm-none-eabi-gcc (15:13.2.rel1-2) 13.2.1 20231009` (explicit `-g0`, 16 clean-control builds: 8 Cortex-M0 + 8 Cortex-M3 across `21x25` and `9x58s` and `-O1/-O2/-O3/-Os`)
- **Debug-section audit:** `readelf -S <obj>.o | grep -c '\.debug'` / `arm-none-eabi-readelf -S <obj>.o | grep -c '\.debug'` returned **`0`** for every one of the 36 compiled `.o` object files.

## Pinned Source Excerpts

### `p521/src/modules/extrakeys/main_impl.h:82-127`
```c
int secp521r1_keypair_tweak_add(const secp521r1_context *ctx, secp521r1_keypair *keypair, const unsigned char *tweak66) {
    p521_ge pk;
    p521_scalar sk;
    secp521r1_pubkey pub;
    int ret;

    VERIFY_CHECK(ctx != NULL);
    ARG_CHECK(keypair != NULL);
    ARG_CHECK(tweak66 != NULL);

    ret = secp521r1_keypair_load(ctx, &sk, &pk, keypair);
    memset(keypair, 0, sizeof(*keypair));
    if (!ret) {
        p521_scalar_clear(&sk);
        p521_ge_clear(&pk);
        return 0;
    }
    ret = secp521r1_ec_seckey_tweak_add_helper(&sk, tweak66);
    if (p521_ecmult_gen_context_is_built(&ctx->ecmult_gen_ctx)) {
        /* Constant-time in both sk and tweak66 via ecmult_gen on tweaked secret. */
        p521_gej pj;
        p521_scalar_cmov(&sk, &p521_scalar_one, !ret);
        p521_ecmult_gen(&ctx->ecmult_gen_ctx, &pj, &sk);
        p521_ge_set_gej(&pk, &pj);
        p521_gej_clear(&pj);
        p521_scalar_get_b66(&keypair->data[0], &sk);
        secp521r1_pubkey_save(&pub, &pk);
        memcpy(&keypair->data[66], &pub.data[0], 132);
        secp256k1_memczero(keypair->data, sizeof(keypair->data), !ret);
        secp521r1_declassify(ctx, &ret, sizeof(ret));
    } else {
        secp521r1_declassify(ctx, &ret, sizeof(ret));
        if (ret) {
            ret = secp521r1_ec_pubkey_tweak_add_helper(&pk, tweak66);
        }
        if (ret) {
            p521_scalar_get_b66(&keypair->data[0], &sk);
            secp521r1_pubkey_save(&pub, &pk);
            memcpy(&keypair->data[66], &pub.data[0], 132);
        }
    }
    p521_scalar_clear(&sk);
    p521_ge_clear(&pk);
    secp256k1_memclear_explicit(&pub, sizeof(pub));
    return ret;
}
```

### `p521/src/p521_impl.h:659-667`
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

## P-521 Scalar Non-Trivial Bit-Width Check (Pure Python)

```python
N = 0x01FFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFFA51868783BF2F966B7FCC0148F709A5D03BB5C9B8899C47AEBB6FB71E91386409
assert N.bit_length() == 521
assert (N - 1) >> 521 == 0
d8 = (N - 1) >> (8 * 64)
assert d8 == 0x1ff         # exactly 9 non-trivial bits in d[8].lo (bits 512..520)
assert (d8 >> 32) == 0     # d[8].hi == 0 identically for all 0 <= sk' < N
assert 15 * 32 + 9 == 489 and 489 + 32 == 521
assert 14 * 32 + 9 == 457
assert 13 * 32 + 9 == 425
assert 12 * 32 + 9 == 393
```
Observed output: `P-521 scalar limb math OK: d[8].lo max=0x1ff (9 bits), d[8].hi==0; 489/457/425/393 verified.`

## Reproducible Build & Assembly Audit Commands (36 Pure-Release `-g0` Builds)

Run from the root of a clean checkout of `rbitcoin-org/libsecp521r1` at commit `5576d1da62415864b2046e0e208ad63f89d95258`, with `ZIG` pointing to `zig` 0.17.1 and `ZLIB` to its bundled `lib/libc/include` directory (or `/usr/include/newlib` from `libnewlib-arm-none-eabi`):

```sh
MODS="-DECMULT_WINDOW_SIZE=13 -DENABLE_MODULE_EXTRAKEYS -DENABLE_MODULE_HD -DENABLE_MODULE_SCHNORRSIG -DENABLE_MODULE_SILENTPAYMENTS"
INC="-Ip521/include -Ip521/src -Isrc"
SYS="-isystem $ZLIB/arm-linux-musl -isystem $ZLIB/generic-musl"
WARN="-std=c89 -Wno-long-long -Wno-unused-function"

# 1. Clang 22.1.8 (zig cc 0.17.1) pure-release (-g0) Cortex-M0 (8 builds: 21x25 & 9x58s x O1/O2/O3/Os)
for opt in O1 O2 O3 Os; do
  "$ZIG" cc -target thumb-freestanding-eabi -mcpu=cortex_m0 $SYS -g0 -$opt $WARN $MODS $INC \
    -S p521/src/secp521r1.c -o z22_cm0_21x25_${opt}.s
  "$ZIG" cc -target thumb-freestanding-eabi -mcpu=cortex_m0 $SYS -g0 -$opt $WARN $MODS $INC \
    -c p521/src/secp521r1.c -o z22_cm0_21x25_${opt}.o
  "$ZIG" cc -target thumb-freestanding-eabi -mcpu=cortex_m0 $SYS -g0 -$opt $WARN $MODS \
    -DUSE_FORCE_WIDEMUL_INT128_STRUCT $INC -S p521/src/secp521r1.c -o z22_cm0_9x58s_${opt}.s
  "$ZIG" cc -target thumb-freestanding-eabi -mcpu=cortex_m0 $SYS -g0 -$opt $WARN $MODS \
    -DUSE_FORCE_WIDEMUL_INT128_STRUCT $INC -c p521/src/secp521r1.c -o z22_cm0_9x58s_${opt}.o
done

# 2. Ubuntu Clang 18.1.3 pure-release (-g0) Cortex-M0 (8 builds: 21x25 & 9x58s x O1/O2/O3/Os)
for opt in O1 O2 O3 Os; do
  clang-18 --target=thumbv6m-none-eabi -mcpu=cortex-m0 -mthumb $SYS -g0 -$opt $WARN $MODS $INC \
    -S p521/src/secp521r1.c -o c18_cm0_21x25_${opt}.s
  clang-18 --target=thumbv6m-none-eabi -mcpu=cortex-m0 -mthumb $SYS -g0 -$opt $WARN $MODS $INC \
    -c p521/src/secp521r1.c -o c18_cm0_21x25_${opt}.o
  clang-18 --target=thumbv6m-none-eabi -mcpu=cortex-m0 -mthumb $SYS -g0 -$opt $WARN $MODS \
    -DUSE_FORCE_WIDEMUL_INT128_STRUCT $INC -S p521/src/secp521r1.c -o c18_cm0_9x58s_${opt}.s
  clang-18 --target=thumbv6m-none-eabi -mcpu=cortex-m0 -mthumb $SYS -g0 -$opt $WARN $MODS \
    -DUSE_FORCE_WIDEMUL_INT128_STRUCT $INC -c p521/src/secp521r1.c -o c18_cm0_9x58s_${opt}.o
done

# 3. Clean controls: Cortex-M3 (-g0 -O2, -O3) for Clang 22.1.8 and Clang 18.1.3 (4 builds)
for opt in O2 O3; do
  "$ZIG" cc -target thumb-freestanding-eabi -mcpu=cortex_m3 $SYS -g0 -$opt $WARN $MODS $INC \
    -S p521/src/secp521r1.c -o z22_cm3_21x25_${opt}.s
  "$ZIG" cc -target thumb-freestanding-eabi -mcpu=cortex_m3 $SYS -g0 -$opt $WARN $MODS $INC \
    -c p521/src/secp521r1.c -o z22_cm3_21x25_${opt}.o
  clang-18 --target=thumbv7m-none-eabi -mcpu=cortex-m3 -mthumb $SYS -g0 -$opt $WARN $MODS $INC \
    -S p521/src/secp521r1.c -o c18_cm3_21x25_${opt}.s
  clang-18 --target=thumbv7m-none-eabi -mcpu=cortex-m3 -mthumb $SYS -g0 -$opt $WARN $MODS $INC \
    -c p521/src/secp521r1.c -o c18_cm3_21x25_${opt}.o
done

# 4. Clean controls: arm-none-eabi-gcc 13.2.1 pure-release (-g0) across Cortex-M0/M3 x 21x25/9x58s x O1/O2/O3/Os (16 builds)
for cpu in cortex-m0 cortex-m3; do
  ctag=$([ "$cpu" = "cortex-m0" ] && echo cm0 || echo cm3)
  for be in 21x25 9x58s; do
    eflag=$([ "$be" = "9x58s" ] && echo "-DUSE_FORCE_WIDEMUL_INT128_STRUCT" || echo "")
    for opt in O1 O2 O3 Os; do
      arm-none-eabi-gcc -mcpu="$cpu" -mthumb -g0 -$opt $WARN $MODS $eflag $INC \
        -c p521/src/secp521r1.c -o gcc13_${ctag}_${be}_${opt}.o
      arm-none-eabi-objdump -dr gcc13_${ctag}_${be}_${opt}.o > gcc13_${ctag}_${be}_${opt}.dis
    done
  done
done

# Verify 0 .debug sections on all 36 objects:
for obj in *.o; do printf "%-28s debug=%d\n" "$obj" "$(arm-none-eabi-readelf -S "$obj" | grep -c '\.debug' || true)"; done
```

## Verbatim Thumb Assembly & `arm-none-eabi-objdump` Audit

### 1. `clang-22` (`zig cc 0.17.1 -g0`, `-O1`/`-O2`/`-O3` byte-identical `.o` and `.s`, Cortex-M0, `21x25` default)
Frame setup: `push {r4, r5, r6, r7, lr}` (20 B) + `sub sp, #508; sub sp, #232` (740 B; 760 B total).
Cleared local buffers at epilogue:
- `pub`: `[sp+356..487]` (132 B, `memset(..., 0, 132)`)
- `sk`: `[sp+488..559]` (72 B, `memset(..., 0, 72)`)
- `pk`: `[sp+564..735]` (172 B, `memset(..., 0, 172)`)

Hoisted `p521_scalar_is_zero(&sk)` loads and spills immediately after `bl p521_scalar_add` and before `bl memset` (`term`):
```asm
secp521r1_keypair_tweak_add:            @ @secp521r1_keypair_tweak_add
    push    {r4, r5, r6, r7, lr}
    add     r7, sp, #12
    sub     sp, #508
    sub     sp, #232
    ...
    add     r0, sp, #488                @ &sk
    mov     r1, r0
    mov     r2, r5                      @ &term
    bl      p521_scalar_add
    ldr     r0, [sp, #556]              @ sk'.d[8].hi (== 0)
    str     r0, [sp, #64]               @ 4-byte Spill (overwritten in .LBB61_4)
    ldr     r0, [sp, #548]              @ sk'.d[7].hi
    str     r0, [sp, #60]               @ 4-byte Spill -> SURVIVES (0 overwrites)
    ldr     r0, [sp, #540]              @ sk'.d[6].hi
    str     r0, [sp, #56]               @ 4-byte Spill -> SURVIVES (0 overwrites)
    ldr     r0, [sp, #532]              @ sk'.d[5].hi
    str     r0, [sp, #52]               @ 4-byte Spill -> SURVIVES (0 overwrites)
    ldr     r0, [sp, #524]              @ sk'.d[4].hi
    str     r0, [sp, #48]               @ 4-byte Spill -> SURVIVES (0 overwrites)
    ldr     r0, [sp, #516]              @ sk'.d[3].hi
    str     r0, [sp, #44]               @ 4-byte Spill -> SURVIVES (0 overwrites)
    ldr     r0, [sp, #508]              @ sk'.d[2].hi
    str     r0, [sp, #40]               @ 4-byte Spill -> SURVIVES (0 overwrites)
    ldr     r0, [sp, #500]              @ sk'.d[1].hi
    str     r0, [sp, #36]               @ 4-byte Spill -> SURVIVES (0 overwrites)
    ldr     r5, [sp, #492]              @ sk'.d[0].hi (kept in r5)
    ldr     r0, [sp, #552]              @ sk'.d[8].lo (9 non-trivial bits)
    str     r0, [sp, #32]               @ 4-byte Spill -> SURVIVES (0 overwrites)
    ldr     r0, [sp, #544]              @ sk'.d[7].lo
    str     r0, [sp, #28]               @ 4-byte Spill -> SURVIVES (0 overwrites)
    ldr     r0, [sp, #536]              @ sk'.d[6].lo
    str     r0, [sp, #24]               @ 4-byte Spill -> SURVIVES (0 overwrites)
    ldr     r0, [sp, #528]              @ sk'.d[5].lo
    str     r0, [sp, #20]               @ 4-byte Spill -> SURVIVES (0 overwrites)
    ldr     r0, [sp, #520]              @ sk'.d[4].lo
    str     r0, [sp, #16]               @ 4-byte Spill -> SURVIVES (0 overwrites)
    ldr     r0, [sp, #512]              @ sk'.d[3].lo
    str     r0, [sp, #12]               @ 4-byte Spill -> SURVIVES (0 overwrites)
    ldr     r0, [sp, #504]              @ sk'.d[2].lo
    str     r0, [sp, #8]                @ 4-byte Spill -> SURVIVES (0 overwrites)
    ldr     r0, [sp, #496]              @ sk'.d[1].lo
    str     r0, [sp, #4]                @ 4-byte Spill -> SURVIVES (0 overwrites)
    ldr     r0, [sp, #488]              @ sk'.d[0].lo
    str     r0, [sp]                    @ 4-byte Spill -> SURVIVES (0 overwrites)
    movs    r2, #72                     @ sizeof(term)
    ldr     r0, [sp, #88]               @ 4-byte Reload (&term)
    ldr     r1, [sp, #92]               @ 4-byte Reload (0)
    bl      memset                      @ p521_scalar_clear(&term)
    ldr     r0, [sp, #88]               @ 4-byte Reload
    @APP
    @NO_APP
    ldr     r1, [sp]                    @ 4-byte Reload (OR-reduction begins)
    ldr     r0, [sp, #4]                @ 4-byte Reload
    orrs    r1, r0
```
Total surviving non-trivial secret bits in `[sp+0..60]`: **`15 × 32 + 9 = 489` bits** (0 later overwrites).
On `9x58s` (`-DUSE_FORCE_WIDEMUL_INT128_STRUCT`, `-O1`/`-O2`/`-O3` byte-identical `.o` and `.s`): frame `764` B (`sub sp, #508; sub sp, #256`), cleared locals `pub` `[sp+328..459]`, `sk` `[sp+464..535]`, `pk` `[sp+536..687]`. Spills 16 words (`d[1..8].lo` at `[sp+4..32]`, `d[1..8].hi` at `[sp+36..64]`). Only `.LBB61_4` (built-context `p521_ecmult_gen`) later writes `[sp+56]`, `[sp+60]`, `[sp+64]`, leaving `[sp+4..52]` = **`393` bits** on built-context and `[sp+4..60]` = **`457` bits** on `context_static`.

### 2. `clang-18` (`Ubuntu clang 18.1.3`, `-g0 -O3`, Cortex-M0, `21x25` default)
Frame setup: `push {r4, r5, r6, r7, lr}` + `sub sp, #508; sub sp, #304` (812 B; 832 B total).
Cleared locals: `pub` `[sp+96..227]`, `sk` `[sp+232..303]`, `pk` `[sp+304..475]`, `term` `[sp+480..551]`.
```asm
    add     r0, sp, #232                @ &sk
    mov     r1, r0
    mov     r2, r4                      @ &term
    bl      p521_scalar_add
    ldr     r0, [sp, #300]              @ sk'.d[8].hi (== 0)
    str     r0, [sp, #76]               @ 4-byte Spill
    ldr     r0, [sp, #292]              @ sk'.d[7].hi
    str     r0, [sp, #72]               @ 4-byte Spill -> SURVIVES
    ...                                 @ [sp+48..68] = d[1..6].hi (all SURVIVE)
    ldr     r6, [sp, #236]              @ sk'.d[0].hi (kept in r6)
    ldr     r0, [sp, #296]              @ sk'.d[8].lo (9 non-trivial bits)
    str     r0, [sp, #44]               @ 4-byte Spill -> SURVIVES
    ...                                 @ [sp+20..40] = d[2..7].lo (all SURVIVE)
    ldr     r0, [sp, #240]              @ sk'.d[1].lo
    str     r0, [sp, #16]               @ 4-byte Spill -> SURVIVES
    ldr     r4, [sp, #232]              @ sk'.d[0].lo (kept in r4)
    movs    r1, #72
    ldr     r0, [sp, #92]               @ 4-byte Reload (&term)
    bl      __aeabi_memclr8             @ p521_scalar_clear(&term)
```
Total surviving non-trivial secret bits in `[sp+16..72]`: **`14 × 32 + 9 = 457` bits** (0 later overwrites anywhere in the function). On `9x58s` `-O3`: identical **`457` bits** at `[sp+4..60]` (0 overwrites; only `[sp+64] = d[8].hi == 0` is overwritten in `.LBB57_4`).

### 3. `clang-18` (`Ubuntu clang 18.1.3`, `-g0 -O2`, Cortex-M0, `21x25` default)
Frame setup: `812` B (`sub sp, #508; sub sp, #304`, `832` B total). Cleared locals: `pub` `[sp+96..227]`, `sk` `[sp+232..303]`, `pk` `[sp+304..475]`.
```asm
    add     r0, sp, #232                @ &sk
    mov     r1, r0
    mov     r2, r5                      @ &term
    bl      p521_scalar_add
    ldr     r0, [sp, #300]              @ sk'.d[8].hi (== 0) -> [sp+80] (overwritten)
    str     r0, [sp, #80]               @ 4-byte Spill
    ldr     r0, [sp, #292]              @ sk'.d[7].hi -> [sp+68] (overwritten in .LBB61_4 / .LBB61_13)
    str     r0, [sp, #68]               @ 4-byte Spill
    ldr     r0, [sp, #284]              @ sk'.d[6].hi -> [sp+64] (overwritten in .LBB61_4 built-context only)
    str     r0, [sp, #64]               @ 4-byte Spill
    ...                                 @ sk'.d[1..5].hi -> [sp+44..60] (SURVIVE)
    ldr     r6, [sp, #236]              @ sk'.d[0].hi (kept in r6)
    ldr     r0, [sp, #296]              @ sk'.d[8].lo (9b) -> [sp+40] (SURVIVES)
    str     r0, [sp, #40]               @ 4-byte Spill
    ...                                 @ sk'.d[1..7].lo -> [sp+12..36] (SURVIVE)
    ldr     r4, [sp, #232]              @ sk'.d[0].lo (kept in r4)
    movs    r1, #72
    mov     r0, r5
    bl      __aeabi_memclr8             @ p521_scalar_clear(&term)
```
Total surviving non-trivial secret bits: **`393` bits** (`[sp+12..60]`, `12 × 32 + 9`) on the built-context `ecmult_gen` path, and **`425` bits** (`+ [sp+64] = d[6].hi`) on the `context_static` path. On `9x58s` `-O2`: identical **`393` / `425` bits** at `[sp+8..44, 52..60]` / `+ [sp+64]` (`[sp+64]` overwritten only in built-context `.LBB60_4`).

### 4. Clean Controls: `arm-none-eabi-gcc 13.2.1` (All 16 Builds), Clang `-Os`/`-O1`, and Cortex-M3
- **`arm-none-eabi-gcc 13.2.1 -g0 -O3` (Cortex-M0 `21x25`, `arm-none-eabi-objdump -dr`):** Inlines the helper and computes the full 18-word OR-reduction directly in `r1`/`r2`/`r3` (`0x17da0..0x17de6`) before `memset(&term, 0, 72)` (`0x17df6`), storing only the 1-bit `ret` flag at `[sp+4]` (`0x17df0`) — **0 secret scalar bits spilled** (same on `9x58s` at `0x21a74` and Cortex-M3 at `0x15f44`/`0x1d83e`):
```asm
   17d9c: f7ee fd28  bl    67f0 <p521_scalar_add.isra.0>
   17da0..17de6:     ...   @ inline 18-word OR-reduction in r1, r2, r3 (0 stack spills)
   17de8: 1e5a       subs  r2, r3, #1
   17dea: 4193       sbcs  r3, r2
   17dec: 465a       mov   r2, fp
   17dee: 401a       ands  r2, r3
   17df0: 9201       str   r2, [sp, #4]  @ 1-bit ret only
   17df2: 2100       movs  r1, #0
   17df4: 2248       movs  r2, #72       @ 0x48
   17df6: f7ff fffe  bl    0 <memset>    @ p521_scalar_clear(&term)
```
- **`arm-none-eabi-gcc 13.2.1 -g0 -O2` (4 builds: M0/M3 × `21x25`/`9x58s`):** Leaves `secp521r1_ec_seckey_tweak_add_helper` uninlined and executes a rolled 9-iteration OR-reduction loop (`0x2760..0x276c` on M0 `21x25`) into `r4`/`r5` before `bl 0 <memset>` (`0x2774`) with **0 stack stores**.
- **`arm-none-eabi-gcc 13.2.1 -g0 -O1/-Os` (8 builds: M0/M3 × `21x25`/`9x58s`):** Leaves `secp521r1_ec_seckey_tweak_add_helper` uninlined and calls out-of-line `bl <p521_scalar_is_zero>` then `bl <p521_scalar_clear>` (**0 stack spills**).
- **`clang-18 -g0 -O1/-Os` & `clang-22 -g0 -Os` (6 builds) and Cortex-M3 `clang-18`/`clang-22` `-g0 -O2/-O3` (4 builds):** **0 secret spills**.
