# Evidence: MSP430 Clang 18.1.3 & Clang 22.1.8 Secret Carry Branches in 9x58 `p521_modinv64` (`src/int128_struct_impl.h`)

## Environment & Pinned Source
- **Repository:** `rbitcoin-org/libsecp521r1` at commit `5576d1da62415864b2046e0e208ad63f89d95258` (`PIN-EXT-ext-libsecp521r1`)
- **Verified git blob SHAs:**
  - `src/int128_struct_impl.h`: `962a71d13bc3a15016ce83cf7f1e800ec8d00803` (`L42-50` `secp256k1_mul128`, `L123-140` `secp256k1_i128_accum_mul`)
  - `p521/src/modinv64_impl.h`: `b86d096474e36aac0f0ac0b19f8201af70af7ffb` (`L147-202` `p521_modinv64_divsteps_59`, `L363-418` `p521_modinv64_update_de_62`, `L462-488` `p521_modinv64_update_fg_62`, `L491-534` `p521_modinv64`)
  - `p521/README.md`: `7a31248104e815790ffd60f8a6753c8530e94a42` (`L65-71`)
- **Primary compilers (native Ubuntu packages, verified `--version`):**
  - `Ubuntu clang version 18.1.3 (1ubuntu1)` (`--target=msp430`)
  - `Ubuntu clang version 22.1.8 (++20260714014902+ca7933e47d3a-1~exp1~20260714135019.80)` (`--target=msp430`)
- **Control compilers:** `clang-18 18.1.3` and `clang-22 22.1.8` targeting `x86_64` and `aarch64-linux-gnu`.

## Standalone Probe Translation Units
Compiled against unmodified pinned headers with header-only freestanding libc shims (`stdint.h`, `limits.h`, `string.h`, `stdlib.h`, `stdio.h` via `-isystem <shim_dir>`) and `VERIFY` off:

### 1. Per-Helper Split Probe (`probe_msp_split.c`)
```c
#include "util.h"
#include "int128.h"
#include "int128_impl.h"
#include "modinv64.h"
#include "modinv64_impl.h"

__attribute__((noinline)) int64_t w_divsteps(int64_t z, uint64_t f0, uint64_t g0, p521_modinv64_trans2x2 *t) {
    return p521_modinv64_divsteps_59(z, f0, g0, t);
}
__attribute__((noinline)) void w_update_de(p521_modinv64_signed62 *d, p521_modinv64_signed62 *e, const p521_modinv64_trans2x2 *t, const p521_modinv64_modinfo *m) {
    p521_modinv64_update_de_62(d, e, t, m);
}
__attribute__((noinline)) void w_update_fg(p521_modinv64_signed62 *f, p521_modinv64_signed62 *g, const p521_modinv64_trans2x2 *t) {
    p521_modinv64_update_fg_62(f, g, t);
}
__attribute__((noinline)) void w_norm62(p521_modinv64_signed62 *r, int64_t sign, const p521_modinv64_modinfo *m) {
    p521_modinv64_normalize_62(r, sign, m);
}
```

### 2. Combined Probe (`probe_msp_modinv64.c`)
```c
#include "util.h"
#include "int128.h"
#include "int128_impl.h"
#include "modinv64.h"
#include "modinv64_impl.h"

__attribute__((noinline)) void w_modinv64(p521_modinv64_signed62 *x, const p521_modinv64_modinfo *modinfo) {
    p521_modinv64(x, modinfo);
}
```

## Reproduction Commands
```sh
for cc in clang-18 clang-22; do
  for opt in -O1 -O2 -O3 -Os -Oz; do
    "$cc" --target=msp430 "$opt" -S \
      -DUSE_FORCE_WIDEMUL_INT128_STRUCT -DSECP256K1_BUILD -DSECP521R1_BUILD \
      -isystem <shim_dir> -I<repo>/p521/src -I<repo>/src -I<repo>/p521/include \
      probe_msp_split.c -o "${cc}_split_${opt#-}.s"
    "$cc" --target=msp430 "$opt" -S \
      -DUSE_FORCE_WIDEMUL_INT128_STRUCT -DSECP256K1_BUILD -DSECP521R1_BUILD \
      -isystem <shim_dir> -I<repo>/p521/src -I<repo>/src -I<repo>/p521/include \
      probe_msp_modinv64.c -o "${cc}_comb_${opt#-}.s"
  done
done
```

## Measured Branch & `__mspabi_mpyll` Matrix
| Function / Probe | Compiler & Opt | Total Branches | Fixed Loop | Excluded (`REV-039762`) | Verified Secret | `__mspabi_mpyll` |
|---|---|---:|---:|---:|---:|---:|
| `w_update_de` | `clang-18` & `clang-22` `-O1/-O2/-Os` | 117 | 1 | 0 | **116** | 50 |
| `w_update_de` | `clang-18` & `clang-22` `-O3` | 118 | 1 | 0 | **117** | 50 |
| `w_update_de` | `clang-18` & `clang-22` `-Oz` | 7 | 1 | 0 | **6** (+10 `i128_accum_mul`, +2 `i128_mul`) | 2 direct |
| `w_update_fg` | `clang-18` & `clang-22` `-O1..-Os` | 71 | 1 | 0 | **70** | 32 |
| `w_update_fg` | `clang-18` & `clang-22` `-Oz` | 1 | 1 | 0 | **0** (+6 `i128_accum_mul`, +2 `i128_mul`) | 0 direct |
| `w_divsteps` | `clang-18` & `clang-22` `-O1..-Oz` | 11 | 1 | 1 (`c2[1]` `tst; jeq`) | **9** | 0 |
| `w_norm62` | `clang-18` & `clang-22` `-O1/-Os` (`-Oz`) | 10 (12) | 5 (7) | 0 | **5** | 0 |
| `w_norm62` | `clang-18 -O2` / `-O3` (`clang-22 -O2/-O3`) | 29 / 43 (43) | unrolled | 0 | **28 / 42** | 0 |
| `secp256k1_i128_accum_mul` | `clang-18` & `clang-22` `-Oz` | 5 | 0 | 0 | **5** | 0 (calls `mul128`) |
| `secp256k1_mul128` | `clang-18` & `clang-22` `-Oz` | 5 | 0 | 0 | **5** | 4 |
| Combined `w_modinv64` | `clang-18` & `clang-22` `-O1/-Os` | 210 | — | — | inlined | 82 |
| Combined `w_modinv64` | `clang-18 -O2` / `-O3`, `clang-22 -O2/-O3` | 229 / 243 | — | — | inlined | 82 |
| Combined `w_modinv64` | `clang-18` & `clang-22` `-Oz` | 32 + 5 + 5 | — | — | out-of-line helpers | 2 direct + 4/call |

## Verbatim MSP430 Disassembly Excerpts (`clang-22 -Oz`)

### 1. Out-of-line `secp256k1_i128_accum_mul` (all 5 secret carry branches)
```asm
; Branch 1 (word-1 carry of r->lo += lo)
	add	r9, r13
	cmp	r7, r13
	mov	r2, r8
	cmp	r7, r13
	jeq	.LBB8_2
; %bb.1:
	mov	#1, r9

; Branch 2 (word-3 carry of r->lo += lo)
	cmp	r6, r14
	mov	r2, r4
	mov	#1, r15
	cmp	r6, r14
	jeq	.LBB8_4
; %bb.3:
	bic	r4, r15

; Branch 3 (64-bit r->lo < lo carry select, src/int128_struct_impl.h:127)
	xor	r8, r7
	xor	r14, r6
	bis	r7, r6
	tst	r6
	jeq	.LBB8_7
; %bb.6:
	mov	r15, r9

; Branch 4 (word-0 overflow of hi += carry64)
	add	r13, r12
	cmp	r14, r12
	mov	r2, r14
	cmp	r15, r9
	jhs	.LBB8_9
; %bb.8:
	mov	#1, r13

; Branch 5 (word-1 carry of r->hi += hi)
	add	r14, r12
	cmp	r11, r12
	mov	r2, r15
	cmp	r11, r12
	jeq	.LBB8_11
; %bb.10:
	mov	#1, r14
```

### 2. Excluded `REV-039762` Constant-Direction Zero-Word Branch in `p521_modinv64_divsteps_59`
```asm
	mov	r12, 86(r1)        ; volatile c2 word 0 = g & 1
	clr	92(r1)             ; volatile c2 word 3 = 0
	clr	88(r1)             ; volatile c2 word 1 = 0
	clr	90(r1)             ; volatile c2 word 2 = 0
	...
	mov	88(r1), r12        ; reloads volatile c2 word 1 (always 0)
	tst	r12
	mov	r2, r9
	...
	tst	r12
	mov	r10, r13
	jeq	.LBB1_4            ; ALWAYS TAKEN -> excluded per REV-039762
```
The remaining 9 branches in `p521_modinv64_divsteps_59` test secret word-1 values of `f`, `u`, `v` (`tst r4/r7/r15; jeq`) and word-1 carries of conditional 64-bit additions to `g`, `q`, `r`, `f`, `u`, `v` (`cmp; jeq`).

### 3. Clean Controls (`-DUSE_FORCE_WIDEMUL_INT128_STRUCT -O2`)
- `clang-18` & `clang-22` (`x86_64`): `w_update_de: 1 jne`, `w_update_fg: 1 jne`, `w_divsteps: 1 jne`, `w_norm62: 0` (all fixed loop counters; 0 secret branches).
- `clang-18` & `clang-22` (`aarch64-linux-gnu`): `w_update_de: 1 b.ne`, `w_update_fg: 1 b.ne`, `w_divsteps: 1 b.ne`, `w_norm62: 0` (all fixed loop counters; 0 secret branches).

## Bit-Exact Python Witness & Modulo-`p` Trace Output
Unit witnesses on `secp256k1_i128_accum_mul` `(B1, B2, B3, B4, B5)`:
- `A  (r->lo=0, r->hi=0, a=0, b=0)` -> `('T', 'T', 'T', 'T', 'T')`
- `B1 (r->lo=2^64-1, r->hi=0, a=1, b=1)` -> `('F', 'F', 'F', 'T', 'T')`
- `B2 (r->lo=2^64-1, r->hi=0, a=-1, b=2^48+2^16+1)` -> `('F', 'F', 'F', 'F', 'T')`
- `B3 (r->lo=0, r->hi=0, a=2^40, b=2^40)` -> `('T', 'T', 'T', 'T', 'F')`

End-to-end `p521_modinv64` modulo `p = 2^521 - 1` (verified `(d * x) % p == 1`):
- `x = p - 1`: `accum_calls=1892` taken=`[1795, 1572, 1563, 1880, 1654]`; `div_evals=1298` (`x9=11682`) taken=`[9, 962, 1274, 1211, 1241, 1298, 10, 961, 1274]`
- `x = 1`:     `accum_calls=1892` taken=`[1619, 1278, 1264, 1860, 1421]`; `div_evals=1298` (`x9=11682`) taken=`[530, 934, 1282, 1199, 835, 1241, 531, 933, 1281]`
- `x = Gx`:    `accum_calls=1892` taken=`[743, 854, 713, 1825, 780]`;    `div_evals=1298` (`x9=11682`) taken=`[249, 465, 530, 248, 548, 565, 251, 453, 516]`
