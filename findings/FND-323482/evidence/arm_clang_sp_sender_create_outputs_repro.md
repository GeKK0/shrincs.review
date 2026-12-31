# Evidence: ARM Clang Unwiped Stack Spills of `seckey_sum_scalar` and `addend` in `secp521r1_silentpayments_sender_create_outputs`

## Environment & Pinned Target
- **Repository:** `rbitcoin-org/libsecp521r1` at commit `5576d1da62415864b2046e0e208ad63f89d95258` (`PIN-EXT-ext-libsecp521r1`)
- **Pinned files & independently verified `git hash-object` blob SHAs:**
  - `p521/src/modules/silentpayments/main_impl.h` (`6c109d312c71c08a3f45acb6a9fe7493c84b7fb6`, lines `157-292`: `secp521r1_silentpayments_sender_create_outputs`)
  - `p521/include/secp521r1_silentpayments.h` (`0770169b74e1b7a70339859f5cfdf465e2b82ed0`, lines `55-88`: public declaration)
  - `p521/README.md` (`7a31248104e815790ffd60f8a6753c8530e94a42`, lines `74-75`: explicit stack scrubbing claim)
- **Compilers & tools (read-only static cross-compilation `-c`/`-S` + `arm-none-eabi-objdump -d -r`; zero binary or QEMU execution):**
  - `clang version 22.1.8` (via `zig 0.17.1` `zig cc -target thumb-freestanding-eabi -g0`, verified 0 `.debug_*` sections via `arm-none-eabi-readelf -S`)
  - `Ubuntu clang version 18.1.3 (1ubuntu1)` (`--target=thumbv6m-none-eabi` / `thumbv7m-none-eabi -g0`, verified 0 `.debug_*` sections)
  - `arm-none-eabi-gcc (15:13.2.rel1-2) 13.2.1 20231009` (16 clean controls)
  - `arm-none-eabi-objdump -d -r` / `arm-none-eabi-readelf -S`

## Pinned Source Excerpt (`p521/src/modules/silentpayments/main_impl.h:210-240`)
```c
    seckey_sum_scalar = p521_scalar_zero;
    for (i = 0; i < n_seckeys; i++) {
        ret = p521_scalar_set_b66_seckey(&addend, seckeys[i]);
        secp521r1_declassify(ctx, &ret, sizeof(ret));
        if (!ret) {
            p521_scalar_clear(&addend);
            p521_scalar_clear(&seckey_sum_scalar);
            return 0;
        }
        p521_scalar_add(&seckey_sum_scalar, &seckey_sum_scalar, &addend);
    }
    for (i = 0; i < n_keypairs; i++) {
        p521_ge addend_point;
        ret = secp521r1_keypair_load(ctx, &addend, &addend_point, keypairs[i]);
        secp521r1_declassify(ctx, &ret, sizeof(ret));
        if (!ret) {
            p521_scalar_clear(&addend);
            p521_scalar_clear(&seckey_sum_scalar);
            return 0;
        }
        p521_scalar_add(&seckey_sum_scalar, &seckey_sum_scalar, &addend);
    }

    sum_is_zero = p521_scalar_is_zero(&seckey_sum_scalar);
    secp521r1_declassify(ctx, &sum_is_zero, sizeof(sum_is_zero));
    p521_scalar_clear(&addend);
    if (sum_is_zero) {
        p521_scalar_clear(&seckey_sum_scalar);
        return 0;
    }
```

## Pure-Python Scalar Bit-Width Verification
```python
N = 0x01fffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffa51868783bf2f966b7fcc0148f709a5d03bb5c9b8899c47aebb6fb71e91386409
d8_max = (N - 1) >> 512
assert N.bit_length() == 521 and d8_max == 0x1ff and d8_max.bit_length() == 9 and (d8_max >> 32) == 0
assert 10 * 32 + 9 == 329 and 329 + 64 == 393 and 393 + 64 == 457 and 457 + 32 == 489 and 489 + 32 == 521
```
Thus `d[0..7]` supply `16 × 32 = 512` bits, `d[8]_lo` supplies `9` non-trivial bits (`bits 512..520`), and `d[8]_hi` is always `0` for valid scalars `< n`.

## Pure-Release (`-g0`) Cross-Compilation Commands
Assuming `$REPO` points to `rbitcoin-org/libsecp521r1` at `5576d1da62415864b2046e0e208ad63f89d95258`, `$ARM_INC_DIR` points to bare-metal freestanding headers (`string.h`, `stdlib.h`, `stdio.h`), and `$ZIG` points to Zig 0.17.1 (`clang 22.1.8`):

```sh
INC="-I$REPO/p521/include -I$REPO/p521/src -I$REPO/src"
MODS="-DECMULT_WINDOW_SIZE=13 -DENABLE_MODULE_EXTRAKEYS -DENABLE_MODULE_HD -DENABLE_MODULE_SCHNORRSIG -DENABLE_MODULE_SILENTPAYMENTS"
WARN="-std=c89 -Wno-long-long -Wno-unused-function"

# 1. Clang-22 (pure release -g0) Cortex-M0 & Cortex-M3 (21x25 default; add -DUSE_FORCE_WIDEMUL_INT128_STRUCT for 9x58s)
for cpu in cortex_m0 cortex_m3; do
  for opt in O1 O2 O3 Os; do
    "$ZIG" cc -target thumb-freestanding-eabi -mcpu=$cpu -isystem "$ARM_INC_DIR" -g0 -$opt $WARN $MODS $INC \
      -c "$REPO/p521/src/secp521r1.c" -o "z22_${cpu}_21x25_${opt}.o"
    arm-none-eabi-objdump -d -r --disassemble=secp521r1_silentpayments_sender_create_outputs \
      "z22_${cpu}_21x25_${opt}.o" > "z22_${cpu}_21x25_${opt}.dis"
  done
done

# 2. Clang-18 Cortex-M0 (thumbv6m) & Cortex-M3 (thumbv7m)
for cpu in cortex-m0 cortex-m3; do
  tgt=$([ "$cpu" = "cortex-m0" ] && echo "thumbv6m-none-eabi" || echo "thumbv7m-none-eabi")
  for opt in O1 O2 O3 Os; do
    clang-18 --target=$tgt -mcpu=$cpu -mthumb -isystem "$ARM_INC_DIR" -g0 -$opt $WARN $MODS $INC \
      -c "$REPO/p521/src/secp521r1.c" -o "c18_${cpu}_21x25_${opt}.o"
    arm-none-eabi-objdump -d -r --disassemble=secp521r1_silentpayments_sender_create_outputs \
      "c18_${cpu}_21x25_${opt}.o" > "c18_${cpu}_21x25_${opt}.dis"
  done
done

# 3. Clean control: arm-none-eabi-gcc 13.2.1 (all 16 CM0/CM3 x 21x25/9x58s x O1/O2/O3/Os)
for cpu in cortex-m0 cortex-m3; do
  for opt in O1 O2 O3 Os; do
    arm-none-eabi-gcc -mcpu=$cpu -mthumb -$opt -isystem "$ARM_INC_DIR" $WARN $MODS $INC \
      -c "$REPO/p521/src/secp521r1.c" -o "gcc13_${cpu}_21x25_${opt}.o"
    arm-none-eabi-objdump -d -r --disassemble=secp521r1_silentpayments_sender_create_outputs \
      "gcc13_${cpu}_21x25_${opt}.o" > "gcc13_${cpu}_21x25_${opt}.dis"
  done
done
```

Verification that all 32 Clang objects are pure release (0 DWARF `.debug_*` sections via `arm-none-eabi-readelf -S`) and SHA-256 identity of `clang-22` `-O1 == -O2 == -O3`:
```text
z22_cortex_m0_21x25: O1=4f9926669817, O2=4f9926669817, O3=4f9926669817 (1064L dis), Os=f8d194830f1f (627L dis) | dbg=0
z22_cortex_m0_9x58s: O1=eef18e20e4d6, O2=eef18e20e4d6, O3=eef18e20e4d6 (1137L dis), Os=3f8a1798cd18           | dbg=0
z22_cortex_m3_21x25: O1=ba479bf2930d, O2=ba479bf2930d, O3=ba479bf2930d (1558L dis), Os=c56e23fa1f3e           | dbg=0
z22_cortex_m3_9x58s: O1=4692382888f8, O2=4692382888f8, O3=4692382888f8,             Os=b84336fae25e           | dbg=0
```

## Verbatim Disassembly & Limb-to-Slot Traces (`arm-none-eabi-objdump -d -r`)

### 1. Cortex-M0 `clang-22` (`-g0 -O1/-O2/-O3`), `21x25` Default Backend

#### Prologue & Frame Layout (`1212` bytes; lowest cleared local at `sp+120`)
```text
00012334 <secp521r1_silentpayments_sender_create_outputs>:
   12334: b5f0        push {r4, r5, r6, r7, lr}
   12336: af03        add  r7, sp, #12
   12338: b0ff        sub  sp, #508 @ 0x1fc
   1233a: b0ff        sub  sp, #508 @ 0x1fc
   1233c: b0b1        sub  sp, #196 @ 0xc4
   1233e: acfe        add  r4, sp, #1016 @ 0x3f8   ; addend+24 == seckey_sum_scalar-48
   12340: 9407        str  r4, [sp, #28]
```
Cleared local bases: `sp+120` (`sum_gej` / `pk`), `sp+508` (`shared_secret`), `sp+992` (`addend`), `sp+1064` (`seckey_sum_scalar`). Every spill slot in `sp+32..100` lies strictly below `sp+120`.

#### Hoisted `p521_scalar_is_zero(&seckey_sum_scalar)` Spill Across `p521_scalar_clear(&addend)` (`0x125de..0x1262e`)
```text
   125d4: 4601        mov  r1, r0
   125d6: f7f7 ff05   bl   a3e4 <p521_scalar_add>
   125da: 1e6d        subs r5, r5, #1
   125dc: d1ee        bne.n 125bc <secp521r1_silentpayments_sender_create_outputs+0x288>
   125de: 9807        ldr  r0, [sp, #28]           ; r0 = sp+1016 = &seckey_sum_scalar - 48
   125e0: 6f41        ldr  r1, [r0, #116] @ 0x74   ; d[8]_hi (0 non-trivial bits)
   125e2: 9119        str  r1, [sp, #100] @ 0x64
   125e4: 6d01        ldr  r1, [r0, #80]  @ 0x50   ; d[4]_lo -> sp+64 (SURVIVES, 32b)
   125e6: 9110        str  r1, [sp, #64]  @ 0x40
   125e8: 6d41        ldr  r1, [r0, #84]  @ 0x54   ; d[4]_hi -> sp+84 (overwritten @ 0x1274e)
   125ea: 9115        str  r1, [sp, #84]  @ 0x54
   125ec: 6d81        ldr  r1, [r0, #88]  @ 0x58   ; d[5]_lo -> sp+68 (SURVIVES, 32b)
   125ee: 9111        str  r1, [sp, #68]  @ 0x44
   125f0: 6dc1        ldr  r1, [r0, #92]  @ 0x5c   ; d[5]_hi -> sp+88 (survives n_recipients==1; overwritten i>=1 @ 0x128c6)
   125f2: 9116        str  r1, [sp, #88]  @ 0x58
   125f4: 6e01        ldr  r1, [r0, #96]  @ 0x60   ; d[6]_lo -> sp+72 (SURVIVES, 32b)
   125f6: 9112        str  r1, [sp, #72]  @ 0x48
   125f8: 6e41        ldr  r1, [r0, #100] @ 0x64   ; d[6]_hi -> sp+92 (survives n_recipients==1; overwritten i>=1 @ 0x12882/0x128ca)
   125fa: 9117        str  r1, [sp, #92]  @ 0x5c
   125fc: 6e81        ldr  r1, [r0, #104] @ 0x68   ; d[7]_lo -> sp+76 (SURVIVES, 32b)
   125fe: 9113        str  r1, [sp, #76]  @ 0x4c
   12600: 6ec1        ldr  r1, [r0, #108] @ 0x6c   ; d[7]_hi -> sp+96 (overwritten @ 0x126f8)
   12602: 9118        str  r1, [sp, #96]  @ 0x60
   12604: 6b01        ldr  r1, [r0, #48]  @ 0x30   ; d[0]_lo -> sp+48 (SURVIVES, 32b)
   12606: 910c        str  r1, [sp, #48]  @ 0x30
   12608: 6b41        ldr  r1, [r0, #52]  @ 0x34   ; d[0]_hi -> sp+80 (SURVIVES, 32b)
   1260a: 9114        str  r1, [sp, #80]  @ 0x50
   1260c: 6b86        ldr  r6, [r0, #56]  @ 0x38   ; d[1]_lo (kept in r6)
   1260e: 6bc5        ldr  r5, [r0, #60]  @ 0x3c   ; d[1]_hi (kept in r5)
   12610: 6c01        ldr  r1, [r0, #64]  @ 0x40   ; d[2]_lo -> sp+44 (SURVIVES, 32b)
   12612: 910b        str  r1, [sp, #44]  @ 0x2c
   12614: 6c41        ldr  r1, [r0, #68]  @ 0x44   ; d[2]_hi -> sp+56 (SURVIVES, 32b)
   12616: 910e        str  r1, [sp, #56]  @ 0x38
   12618: 6c81        ldr  r1, [r0, #72]  @ 0x48   ; d[3]_lo -> sp+40 (SURVIVES, 32b)
   1261a: 910a        str  r1, [sp, #40]  @ 0x28
   1261c: 6cc1        ldr  r1, [r0, #76]  @ 0x4c   ; d[3]_hi -> sp+60 (SURVIVES, 32b)
   1261e: 910f        str  r1, [sp, #60]  @ 0x3c
   12620: 6f00        ldr  r0, [r0, #112] @ 0x70   ; d[8]_lo -> sp+52 (SURVIVES, 9 non-trivial bits)
   12622: 900d        str  r0, [sp, #52]  @ 0x34
   12624: acf8        add  r4, sp, #992 @ 0x3e0    ; &addend
   12626: 2100        movs r1, #0
   12628: 2248        movs r2, #72 @ 0x48
   1262a: 4620        mov  r0, r4
   1262c: 911d        str  r1, [sp, #116] @ 0x74
   1262e: f7ff fffe   bl   0 <memset>              ; p521_scalar_clear(&addend)
                      1262e: R_ARM_THM_CALL memset
   12632: 980c        ldr  r0, [sp, #48]  @ 0x30   ; reloads spilled halves for OR-reduction
   12634: 4306        orrs r6, r0
```

#### Surviving `addend` Slots (`n_seckeys > 0`, `0x12504..0x1250c`)
```text
   12504: 69d3        ldr  r3, [r2, #28]           ; addend.d[6]_hi (32b)
   12506: 9309        str  r3, [sp, #36]  @ 0x24   ; SURVIVES, 0 later writes
   12508: 4319        orrs r1, r3
   1250a: 6a53        ldr  r3, [r2, #36]  @ 0x24   ; addend.d[7]_hi (32b)
   1250c: 9308        str  r3, [sp, #32]           ; SURVIVES, 0 later writes
```

#### Complete Slot Accounting (`clang-22` CM0 `21x25`)
| Stack Offset | Write PC | Secret Field | Non-Trivial Bits | Subsequent Overwrites in Function |
|---|---|---|---|---|
| `sp+32` | `0x1250c` | `addend.d[7]_hi` | 32 | None (when `n_seckeys > 0`) |
| `sp+36` | `0x12506` | `addend.d[6]_hi` | 32 | None (when `n_seckeys > 0`) |
| `sp+40` | `0x1261a` | `seckey_sum_scalar.d[3]_lo` | 32 | None |
| `sp+44` | `0x12612` | `seckey_sum_scalar.d[2]_lo` | 32 | None |
| `sp+48` | `0x12606` | `seckey_sum_scalar.d[0]_lo` | 32 | None |
| `sp+52` | `0x12622` | `seckey_sum_scalar.d[8]_lo` | 9 | None |
| `sp+56` | `0x12616` | `seckey_sum_scalar.d[2]_hi` | 32 | None |
| `sp+60` | `0x1261e` | `seckey_sum_scalar.d[3]_hi` | 32 | None |
| `sp+64` | `0x125e6` | `seckey_sum_scalar.d[4]_lo` | 32 | None |
| `sp+68` | `0x125ee` | `seckey_sum_scalar.d[5]_lo` | 32 | None |
| `sp+72` | `0x125f6` | `seckey_sum_scalar.d[6]_lo` | 32 | None |
| `sp+76` | `0x125fe` | `seckey_sum_scalar.d[7]_lo` | 32 | None |
| `sp+80` | `0x1260a` | `seckey_sum_scalar.d[0]_hi` | 32 | None |
| `sp+84` | `0x125ea` | `seckey_sum_scalar.d[4]_hi` | 32 | Overwritten at `0x1274e` (survives recipient-0 output error) |
| `sp+88` | `0x125f2` | `seckey_sum_scalar.d[5]_hi` | 32 | Overwritten only in `i >= 1` loop (`0x128c6`; survives `n_recipients == 1` & errors) |
| `sp+92` | `0x125fa` | `seckey_sum_scalar.d[6]_hi` | 32 | Overwritten only in `i >= 1` loop (`0x12882`/`0x128ca`; survives `n_recipients == 1` & errors) |
| `sp+96` | `0x12602` | `seckey_sum_scalar.d[7]_hi` | 32 | Overwritten at `0x126f8` (survives pre-loop error) |
| `sp+100` | `0x125e2` | `seckey_sum_scalar.d[8]_hi` | 0 | Overwritten at `0x126e0` (always 0 for valid `< n`) |

---

### 2. Cortex-M0 `clang-18` (`-g0 -O2` and `-O3`), `21x25` Default Backend

#### Hoisted `seckey_sum_scalar` Spill (`-O2`, `0x19f74`, `seckey_sum_scalar` at `sp+816`, lowest cleared local `shared_secret` at `sp+260`)
```text
   1a2a8: 98d8        ldr  r0, [sp, #864] @ 0x360  ; d[6]_lo -> sp+68 (SURVIVES, 32b)
   1a2aa: 9011        str  r0, [sp, #68]  @ 0x44
   1a2ac: 98d6        ldr  r0, [sp, #856] @ 0x358  ; d[5]_lo -> sp+64 (SURVIVES, 32b)
   1a2ae: 9010        str  r0, [sp, #64]  @ 0x40
   1a2b0: 98d4        ldr  r0, [sp, #848] @ 0x350  ; d[4]_lo -> sp+60 (SURVIVES, 32b)
   1a2b2: 900f        str  r0, [sp, #60]  @ 0x3c
   1a2b4: 98d2        ldr  r0, [sp, #840] @ 0x348  ; d[3]_lo -> sp+56 (SURVIVES, 32b)
   1a2b6: 900e        str  r0, [sp, #56]  @ 0x38
   1a2b8: 98d0        ldr  r0, [sp, #832] @ 0x340  ; d[2]_lo -> sp+52 (SURVIVES, 32b)
   1a2ba: 900d        str  r0, [sp, #52]  @ 0x34
   1a2bc: 98ce        ldr  r0, [sp, #824] @ 0x338  ; d[1]_lo -> sp+48 (SURVIVES, 32b)
   1a2be: 900c        str  r0, [sp, #48]  @ 0x30
   1a2c0: 9dcc        ldr  r5, [sp, #816] @ 0x330  ; d[0]_lo (kept in r5)
   1a2c2: aeba        add  r6, sp, #744   @ 0x2e8  ; &addend
   1a2c4: 2148        movs r1, #72 @ 0x48
   1a2c6: 4630        mov  r0, r6
   1a2c8: f7ff fffe   bl   0 <__aeabi_memclr8>     ; p521_scalar_clear(&addend)
```
Surviving `addend` slots (`n_seckeys > 0`, `0` later writes): `sp+44` (`0x1a152`: `addend.d[0]_lo`, 32b) and `sp+40` (`0x1a1a2`: `addend.d[5]_hi`, 32b). Total normal return floor: `192b` (`sp+48..68`) + `64b` (`sp+40,44`) = **256 bits**. Under `clang-18 -O3` (`0x18e08`), the identical 6 `seckey_sum_scalar` slots (`sp+48..68` at `0x1913e..0x19152`, 192b) and 2 `addend` slots (`sp+40, 44` at `0x19036, 0x18fe6`, 64b) survive with 0 overwrites (**256 bits**).

---

### 3. Cortex-M3 (`thumbv7m`) `addend`-Only Spills (`0b` `seckey_sum_scalar`)
- **`clang-22 -g0 -O1/-O2/-O3` (`21x25`, lowest cleared local at `sp+56`):**
  8 slots at `sp+16..44` (`0x123c2..0x12412`: `sp+44`, `sp+28`, `sp+40`, `sp+24`, `sp+16`, `sp+36`, `sp+20`, `sp+32`) = **256 bits** (`8×32b`, 0 overwrites); on `9x58s`, 7 slots at `sp+16..40` = **224 bits**.
- **`clang-18 -g0 -O2` (`21x25`, lowest cleared local at `sp+196`):**
  4 slots at `sp+20..32` (`0x18ef0` `sp+32`, `0x18ef6` `sp+24`, `0x18f08` `sp+20`, `0x18f0a` `sp+28`) = **128 bits** (`4×32b`, 0 overwrites; at `-O3`, all 4 are overwritten later).

---

### 4. Clean Controls (`0b` Spilled)
- **`clang-18 -g0 -O1` (CM0 `21x25`, `0xc10c..0xc124`):** Keeps `p521_scalar_is_zero` as a rolled register loop with zero stack spills:
```text
    c10c: a9c2        add  r1, sp, #776 @ 0x308    ; &seckey_sum_scalar
    c10e: 580a        ldr  r2, [r1, r0]
    c110: 4316        orrs r6, r2
    c112: 1809        adds r1, r1, r0
    c114: 6849        ldr  r1, [r1, #4]
    c116: 430d        orrs r5, r1
    c118: 3008        adds r0, #8
    c11a: 2848        cmp  r0, #72 @ 0x48
    c11c: d1f6        bne.n c10c
    c11e: a8b0        add  r0, sp, #704 @ 0x2c0    ; &addend
    c124: f7ff fffe   bl   0 <__aeabi_memclr8>
```
- **`clang-22 -g0 -Os` (`0x7e8e..0x7e96`) and `clang-18 -g0 -Os`:** Identical rolled register loop, `0b` spilled.
- **`arm-none-eabi-gcc 13.2.1` (all 16 builds: `-O1/-O2/-O3/-Os`, CM0 & CM3, `21x25` & `9x58s`):** Calls `p521_scalar_is_zero` out-of-line (`-O1`, `-Os`, e.g., `767c: bl p521_scalar_is_zero` before `7684: bl p521_scalar_clear`) or computes the zero-check in registers without hoisting scalar halves onto the stack across `p521_scalar_clear(&addend)` (`0b` spilled).
