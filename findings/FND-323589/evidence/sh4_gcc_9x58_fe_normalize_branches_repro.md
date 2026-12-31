# Evidence: SH-4 GCC 13.3.0 (`-m4`) Secret Conditional Branches in 9x58 `p521_fe_impl_normalize` (Line 64)

## Environment & Pinned Source
- **Repository:** `rbitcoin-org/libsecp521r1` at commit `5576d1da62415864b2046e0e208ad63f89d95258` (`PIN-EXT-ext-libsecp521r1`)
- **Verified git blob SHAs (`git hash-object`):**
  - `p521/src/field_9x58_impl.h`: `9add48b40288726187fb58d64249f0a3587b246b` (lines `43-82`: `p521_fe_impl_normalize`; lines `274-284`: `p521_fe_impl_get_bytes`; lines `406-415`: `p521_fe_impl_inv`)
  - `p521/src/field_9x58.h`: `f674335c7fd63473cfa05f61854f4f1e20b59d88` (lines `13-14`: `P521_FE_M`, `P521_FE_TOPM`)
  - `p521/README.md`: `7a31248104e815790ffd60f8a6753c8530e94a42` (lines `65-71`: constant-time secret paths)
  - `p521/src/secp521r1.c`: `6b26ba3e853d80ac7edbd0381e8336998f962657` (full unmodified translation unit)
- **Primary compiler (compile-only `-S`/`-c` + `sh4-linux-gnu-objdump -dr`; zero binary execution):** `sh4-linux-gnu-gcc (Ubuntu 13.3.0-6ubuntu2~24.04) 13.3.0`
- **Control compilers:** `gcc (Ubuntu 13.3.0-6ubuntu2~24.04.1) 13.3.0` (x86-64), `Ubuntu clang version 18.1.3 (1ubuntu1)` (x86-64 and `--target=aarch64-linux-gnu`)

## Pinned Source (`p521/src/field_9x58_impl.h:43-82`)
```c
static void p521_fe_impl_normalize(p521_fe *r) {
    uint64_t t0 = r->n[0], t1 = r->n[1], t2 = r->n[2], t3 = r->n[3], t4 = r->n[4];
    uint64_t t5 = r->n[5], t6 = r->n[6], t7 = r->n[7], t8 = r->n[8];
    uint64_t m, x;

    /* First pass: fold bits above 521 (2^521 == 1 mod p) and carry once. */
    x = t8 >> 57; t8 &= P521_FE_TOPM;
    t0 += x;
    t1 += (t0 >> 58); t0 &= P521_FE_M; m = t0;
    t2 += (t1 >> 58); t1 &= P521_FE_M; m &= t1;
    t3 += (t2 >> 58); t2 &= P521_FE_M; m &= t2;
    t4 += (t3 >> 58); t3 &= P521_FE_M; m &= t3;
    t5 += (t4 >> 58); t4 &= P521_FE_M; m &= t4;
    t6 += (t5 >> 58); t5 &= P521_FE_M; m &= t5;
    t7 += (t6 >> 58); t6 &= P521_FE_M; m &= t6;
    t8 += (t7 >> 58); t7 &= P521_FE_M; m &= t7;

    /* At most a single carry at bit 57 of t8 (total < 2*p). */
    VERIFY_CHECK((t8 >> 58) == 0);

    /* T >= p = 2^521 - 1 iff (t8 >> 57) != 0 OR (t8 == TOPM && m == M). */
    x = (t8 >> 57) | (uint64_t)((int)(t8 == P521_FE_TOPM) & (int)(m == P521_FE_M));

    /* Constant-time final reduction: T - (2^521 - 1) = (T + 1) - 2^521. */
    t0 += x;
    t1 += (t0 >> 58); t0 &= P521_FE_M;
    t2 += (t1 >> 58); t1 &= P521_FE_M;
    t3 += (t2 >> 58); t2 &= P521_FE_M;
    t4 += (t3 >> 58); t3 &= P521_FE_M;
    t5 += (t4 >> 58); t4 &= P521_FE_M;
    t6 += (t5 >> 58); t5 &= P521_FE_M;
    t7 += (t6 >> 58); t6 &= P521_FE_M;
    t8 += (t7 >> 58); t7 &= P521_FE_M;

    VERIFY_CHECK((t8 >> 57) == x);
    t8 &= P521_FE_TOPM;

    r->n[0] = t0; r->n[1] = t1; r->n[2] = t2; r->n[3] = t3; r->n[4] = t4;
    r->n[5] = t5; r->n[6] = t6; r->n[7] = t7; r->n[8] = t8;
}
```

## Standalone Probe Translation Unit (`probe_sh4_norm.c`)
Compiled without modifying any pinned header (`VERIFY` off):
```c
#include "util.h"
#include "field.h"
#include "field_impl.h"

__attribute__((noinline)) void w_norm(p521_fe *r) {
    p521_fe_normalize(r);
}

__attribute__((noinline)) void w_inv(p521_fe *r, const p521_fe *x) {
    p521_fe_inv(r, x);
}
```

## Reproduction Commands
```sh
# 1. Full unmodified p521/src/secp521r1.c on SH-4 9x58 (-O1, -O2, -O3, -Os) and default 21x25 (-O2)
MODS="-DECMULT_WINDOW_SIZE=13 -DENABLE_MODULE_EXTRAKEYS -DENABLE_MODULE_HD -DENABLE_MODULE_SCHNORRSIG -DENABLE_MODULE_SILENTPAYMENTS"
INC="-I<repo>/p521/src -I<repo>/src -I<repo>/p521/include"
WARN="-std=c89 -Wno-long-long -Wno-unused-function"

for opt in O1 O2 O3 Os; do
  sh4-linux-gnu-gcc -m4 -$opt -c -g0 -DUSE_FORCE_WIDEMUL_INT128_STRUCT $WARN $MODS $INC \
    <repo>/p521/src/secp521r1.c -o secp_sh4_9x58_${opt}.o
  sh4-linux-gnu-objdump -dr secp_sh4_9x58_${opt}.o > secp_sh4_9x58_${opt}.dis
done
sh4-linux-gnu-gcc -m4 -O2 -c -g0 $WARN $MODS $INC \
  <repo>/p521/src/secp521r1.c -o secp_sh4_21x25_O2.o
sh4-linux-gnu-objdump -dr secp_sh4_21x25_O2.o > secp_sh4_21x25_O2.dis

# 2. Standalone probe across -O0, -Og, -O1, -O2, -O3, -Os on SH-4 9x58
for opt in O0 Og O1 O2 O3 Os; do
  sh4-linux-gnu-gcc -m4 -$opt -S \
    -DUSE_FORCE_WIDEMUL_INT128_STRUCT -DSECP256K1_BUILD -DSECP521R1_BUILD \
    $INC probe_sh4_norm.c -o probe_sh4_9x58_${opt}.s
done

# 3. Clean controls: SH-4 default 21x25, x86-64 GCC 13.3.0 & Clang 18.1.3, AArch64 Clang 18.1.3
sh4-linux-gnu-gcc -m4 -O2 -S -DSECP256K1_BUILD -DSECP521R1_BUILD \
  $INC probe_sh4_norm.c -o probe_sh4_21x25_O2.s
gcc -O2 -S -DUSE_FORCE_WIDEMUL_INT128_STRUCT -DSECP256K1_BUILD -DSECP521R1_BUILD \
  $INC probe_sh4_norm.c -o probe_x64_gcc_9x58_O2.s
clang-18 -O2 -S -DUSE_FORCE_WIDEMUL_INT128_STRUCT -DSECP256K1_BUILD -DSECP521R1_BUILD \
  $INC probe_sh4_norm.c -o probe_x64_clang18_9x58_O2.s
clang-18 --target=aarch64-linux-gnu -O2 -S -isystem "$A64_SYSROOT" \
  -DUSE_FORCE_WIDEMUL_INT128_STRUCT -DSECP256K1_BUILD -DSECP521R1_BUILD \
  $INC probe_sh4_norm.c -o probe_a64_clang18_9x58_O2.s
```

## Verbatim SH-4 Assembly & Disassembly Excerpts

### 1. Full unmodified `p521/src/secp521r1.c` (`sh4-linux-gnu-gcc 13.3.0 -m4 -O2 -g0`, `sh4-linux-gnu-objdump -dr`)
Exactly 2 conditional branches (`bf` at `+0x11c` and `+0x12c`) in `<p521_fe_impl_normalize>` (identical instruction sequence at `-O3` and `-Os`; `bf.s` at `-O1`):
```asm
       1bc:	c0 37       	cmp/eq	r12,r7          ; (m >> 32) == 0x03ffffff
       1be:	03 66       	mov	r0,r6
       1c0:	ff eb       	mov	#-1,r11
       1c2:	a9 26       	and	r10,r6          ; r6 = m & 0xffffffff
       1c4:	00 8b       	bf	1c8 <p521_fe_impl_normalize+0x120> ; SECRET BRANCH 1
       1c6:	b0 36       	cmp/eq	r11,r6          ; executed only when high word matches
       1c8:	42 d7       	mov.l	2d4 <p521_fe_impl_normalize+0x22c>,r7	! 1ffffff
       1ca:	29 05       	movt	r5              ; r5 = (m == P521_FE_M)
       1cc:	f4 5c       	mov.l	@(16,r15),r12   ; t8 >> 32
       1ce:	ff e6       	mov	#-1,r6
       1d0:	f3 5b       	mov.l	@(12,r15),r11   ; t8 & 0xffffffff
       1d2:	70 3c       	cmp/eq	r7,r12          ; (t8 >> 32) == 0x01ffffff
       1d4:	00 8b       	bf	1d8 <p521_fe_impl_normalize+0x130> ; SECRET BRANCH 2
       1d6:	60 3b       	cmp/eq	r6,r11          ; executed only when high word matches
       1d8:	29 07       	movt	r7              ; r7 = (t8 == P521_FE_TOPM)
```

### 2. Standalone probe (`sh4-linux-gnu-gcc 13.3.0 -m4 -O2 -S`, `p521_fe_impl_normalize`)
Exactly 2 conditional branches (`bf .L2` and `bf .L3`) in the entire 288-line function body:
```asm
    cmp/eq  r12,r7             ; compare (m >> 32) == 0x03ffffff (.L7 = .long 67108863)
    mov     r0,r6
    mov     #-1,r11            ; 0xffffffff (P521_FE_M & 0xffffffff)
    and     r10,r6             ; r6 = m & 0xffffffff
    bf      .L2                ; SECRET BRANCH 1: skips low-word compare when (m >> 32) != 0x03ffffff
    cmp/eq  r11,r6             ; compare (m & 0xffffffff) == 0xffffffff
.L2:
    mov.l   .L9,r7             ; 33554431 = 0x01ffffff (P521_FE_TOPM >> 32)
    movt    r5                 ; r5 = (m == P521_FE_M)
    mov.l   @(16,r15),r12      ; reload t8 >> 32
    mov     #-1,r6             ; 0xffffffff (P521_FE_TOPM & 0xffffffff)
    mov.l   @(12,r15),r11      ; reload t8 & 0xffffffff
    cmp/eq  r7,r12             ; compare (t8 >> 32) == 0x01ffffff
    bf      .L3                ; SECRET BRANCH 2: skips low-word compare when (t8 >> 32) != 0x01ffffff
    cmp/eq  r6,r11             ; compare (t8 & 0xffffffff) == 0xffffffff
.L3:
    movt    r7                 ; r7 = (t8 == P521_FE_TOPM)
    mov     r5,r6
    mov     r12,r5
    mov     #-25,r12
    mov.l   @(24,r15),r0
    shld    r12,r5             ; r5 = t8 >> 57
    and     r7,r6              ; r6 = (m == P521_FE_M) & (t8 == P521_FE_TOPM)
    clrt
    mov     r6,r7
    or      r5,r7              ; r7 = x
...
.L9:
    .long   33554431
.L7:
    .long   67108863
```

### 3. Standalone probe at `-O1`, `-O3` (including inlined `w_inv`), `-Os`, `-O0`, and `-Og`
- **`-O1` (`p521_fe_impl_normalize`):** 2 conditional branches (`bf/s .L2` and `bf/s .L3`) with delay-slot `bra .L4` / `bra .L5` and `cmp/eq` in the delay slot.
- **`-O3` (`w_norm` and inlined `w_inv`):** `w_norm` emits `bf .L2`, `bf .L3`; when `p521_fe_impl_normalize` is inlined into `w_inv` (`p521_fe_impl_inv`), the same two secret `cmp/eq; bf` branches (`bf .L25`, `bf .L26`) testing `67108863` and `33554431` remain inside `w_inv`.
- **`-Os` (`p521_fe_impl_normalize`):** 2 conditional branches (`bf .L17`, `bf .L18`) in the identical 288-line body.
- **`-O0` (`p521_fe_impl_normalize`):** 2 conditional branches (`bf 0f` x2).
- **`-Og` (`p521_fe_impl_normalize`):** 2 conditional branches (`bt .L51`, `bt .L52`).

### 4. Clean Control: SH-4 Default `21x25` (`sh4-linux-gnu-gcc 13.3.0 -m4 -O2`)
Because `21x25` uses 32-bit limbs, both equality comparisons lower branchlessly (`cmp/eq; movt; cmp/eq; movt; and`) with **0 secret conditional branches**; the only 3 conditional branches in `p521_fe_impl_normalize` are two public fixed 20-iteration carry-loop `dt; bf/s` back-edges (`.L2`, `.L3`) and the `__stack_chk_guard` canary check (`bf .L9`):
```asm
    cmp/eq  r1,r3              ; 32-bit compare t20 == 0x1fffff (branchless)
    shld    r5,r3
    movt    r1                 ; r1 = (t20 == P521_FE_TOPM)
    cmp/eq  r0,r4              ; 32-bit compare m == 0x1ffffff (branchless)
    movt    r7                 ; r7 = (m == P521_FE_M)
    and     r7,r1              ; branchless AND
```

## Bit-Exact Python Witness Verification
```python
M = 0x03ffffffffffffff
TOPM = 0x01ffffffffffffff

for label, limbs in [("A (r = p = 2^521 - 1)", [M]*8 + [TOPM]), ("B (r = 0)", [0]*9)]:
    t = list(limbs)
    x = t[8] >> 57; t[8] &= TOPM
    t[0] += x
    m = None
    for i in range(8):
        if i < 7:
            t[i + 1] += t[i] >> 58
        else:
            t[8] += t[7] >> 58
        t[i] &= M
        m = t[i] if m is None else (m & t[i])
    bf1_taken = (m >> 32) != (M >> 32)
    bf2_taken = (t[8] >> 32) != (TOPM >> 32)
    print(f"{label}: m=0x{m:016x} (hi=0x{m>>32:08x}), t8=0x{t[8]:016x} (hi=0x{t[8]>>32:08x}) -> bf1_taken={bf1_taken}, bf2_taken={bf2_taken}")
```

Observed output:
```text
A (r = p = 2^521 - 1): m=0x03ffffffffffffff (hi=0x03ffffff), t8=0x01ffffffffffffff (hi=0x01ffffff) -> bf1_taken=False, bf2_taken=False
B (r = 0): m=0x0000000000000000 (hi=0x00000000), t8=0x0000000000000000 (hi=0x00000000) -> bf1_taken=True, bf2_taken=True
```

## Control Summary
| Target & Compiler | Backend | Opt | Secret Conditional Branches in `p521_fe_impl_normalize` |
|---|---|---|---|
| `sh4-linux-gnu-gcc 13.3.0 -m4` | `9x58` | `-O0, -Og, -O1, -O2, -O3, -Os` | **2** (both secret, line 64) |
| `sh4-linux-gnu-gcc 13.3.0 -m4` | `21x25` (default) | `-O2` | **0** (branchless `cmp/eq; movt`; only fixed loop & stack-canary branches) |
| `gcc 13.3.0` x86-64 | `9x58` | `-O2` | **0** |
| `clang 18.1.3` x86-64 | `9x58` | `-O2` | **0** |
| `clang 18.1.3` aarch64 | `9x58` | `-O2` | **0** |
