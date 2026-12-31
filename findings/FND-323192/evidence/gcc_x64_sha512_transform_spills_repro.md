# Evidence: x86-64 Default GCC 13.3.0 (`-O2`, `-O3`, `-Os`) Unwiped Stack Spills in `p521_sha512_transform`

## Environment & Pinned Target
- **Repository:** `rbitcoin-org/libsecp521r1` at commit `5576d1da62415864b2046e0e208ad63f89d95258` (`PIN-EXT-ext-libsecp521r1`)
- **Pinned files & verified git blob SHAs:**
  - `p521/src/sha512_impl.h` (`039b5471cd15f9b94fd1129cdbbb36d183dea0f7`, lines `41-79`: `p521_sha512_transform`)
  - `p521/src/p521_impl.h` (`96863a2cd061c76388cd4fe181b1edc6cbefa648`, lines `475-514`: `p521_nonce_function_rfc6979`; lines `800-813`: `secp521r1_sha512`)
  - `p521/README.md` (`7a31248104e815790ffd60f8a6753c8530e94a42`, lines `74-75`)
  - `p521/Makefile` (`a0e3f492f5a80a22a5de44123c8a248932a84c53`)
- **Build defaults in `p521/Makefile`:** `CC ?= cc`, `CFLAGS ?= -O2`, `WARN = -std=c89 -pedantic -Wall -Wextra -Wno-long-long -Wno-unused-function`, `DEFS = -DECMULT_WINDOW_SIZE=13 -DENABLE_MODULE_ECDH -DENABLE_MODULE_RECOVERY -DENABLE_MODULE_EXTRAKEYS -DENABLE_MODULE_HD -DENABLE_MODULE_SCHNORRSIG -DENABLE_MODULE_MUSIG -DENABLE_MODULE_SILENTPAYMENTS -DENABLE_MODULE_ELLSQ`
- **Primary compiler:** `gcc (Ubuntu 13.3.0-6ubuntu2~24.04.1) 13.3.0` (`x86_64-linux-gnu`)
- **Clean control compilers:** `Ubuntu clang version 18.1.3 (1ubuntu1)` (`x86_64-pc-linux-gnu`) and `clang version 22.1.8` (`zig cc -target x86_64-linux-gnu` from Zig `0.17.1`)
- **Verification scope:** Static compilation (`-c`) and `objdump -dr` disassembly across all 14 configurations (zero upstream binaries executed) plus standalone pure-Python FIPS 180-4 SHA-512, RFC 6979 HMAC-SHA-512, and packed P-521 ECDH verification.

## Pinned Source (`p521/src/sha512_impl.h:41-79`)
```c
static void p521_sha512_transform(uint64_t s[8], const unsigned char block[128]) {
    uint64_t w[80];
    uint64_t v[8];
    uint64_t temp1 = 0, temp2 = 0;
    int i;

    for (i = 0; i < 16; i++) {
        w[i] = secp256k1_read_be64(block + 8 * i);
    }
    for (i = 16; i < 80; i++) {
        uint64_t s0 = p521_rotr64(w[i - 15], 1) ^ p521_rotr64(w[i - 15], 8) ^ (w[i - 15] >> 7);
        uint64_t s1 = p521_rotr64(w[i - 2], 19) ^ p521_rotr64(w[i - 2], 61) ^ (w[i - 2] >> 6);
        w[i] = w[i - 16] + s0 + w[i - 7] + s1;
    }

    for (i = 0; i < 8; i++) {
        v[i] = s[i];
    }

    for (i = 0; i < 80; i++) {
        uint64_t S1 = p521_rotr64(v[4], 14) ^ p521_rotr64(v[4], 18) ^ p521_rotr64(v[4], 41);
        uint64_t ch = (v[4] & v[5]) ^ ((~v[4]) & v[6]);
        uint64_t S0 = p521_rotr64(v[0], 28) ^ p521_rotr64(v[0], 34) ^ p521_rotr64(v[0], 39);
        uint64_t maj = (v[0] & v[1]) ^ (v[0] & v[2]) ^ (v[1] & v[2]);
        temp1 = v[7] + S1 + ch + p521_sha512_k[i] + w[i];
        temp2 = S0 + maj;

        v[7] = v[6]; v[6] = v[5]; v[5] = v[4]; v[4] = v[3] + temp1;
        v[3] = v[2]; v[2] = v[1]; v[1] = v[0]; v[0] = temp1 + temp2;
    }

    for (i = 0; i < 8; i++) {
        s[i] += v[i];
    }
    secp256k1_memclear_explicit(w, sizeof(w));
    secp256k1_memclear_explicit(v, sizeof(v));
    secp256k1_memclear_explicit(&temp1, sizeof(temp1));
    secp256k1_memclear_explicit(&temp2, sizeof(temp2));
}
```

## Literal `p521/Makefile` Static Compilation & Disassembly Commands (All 14 Configurations)
Assuming `$REPO` points to a read-only checkout of `rbitcoin-org/libsecp521r1` at `5576d1da62415864b2046e0e208ad63f89d95258` (no compiled object is linked or executed):
```sh
INC="-I$REPO/p521/include -I$REPO/p521/src -I$REPO/src"
WARN="-std=c89 -pedantic -Wall -Wextra -Wno-long-long -Wno-unused-function"
MODS="-DECMULT_WINDOW_SIZE=13 -DENABLE_MODULE_ECDH -DENABLE_MODULE_RECOVERY -DENABLE_MODULE_EXTRAKEYS -DENABLE_MODULE_HD -DENABLE_MODULE_SCHNORRSIG -DENABLE_MODULE_MUSIG -DENABLE_MODULE_SILENTPAYMENTS -DENABLE_MODULE_ELLSQ"

# 1-8. GCC 13.3.0 (9x58 and 21x25 at -O2/-O3/-Os, plus -O2/-Os with -mgeneral-regs-only)
gcc -O2 $WARN $MODS $INC -c "$REPO/p521/src/secp521r1.c" -o gcc_O2_9x58.o
gcc -O2 -DUSE_FORCE_WIDEMUL_INT64 $WARN $MODS $INC -c "$REPO/p521/src/secp521r1.c" -o gcc_O2_21x25.o
gcc -O3 $WARN $MODS $INC -c "$REPO/p521/src/secp521r1.c" -o gcc_O3_9x58.o
gcc -O3 -DUSE_FORCE_WIDEMUL_INT64 $WARN $MODS $INC -c "$REPO/p521/src/secp521r1.c" -o gcc_O3_21x25.o
gcc -Os $WARN $MODS $INC -c "$REPO/p521/src/secp521r1.c" -o gcc_Os_9x58.o
gcc -Os -DUSE_FORCE_WIDEMUL_INT64 $WARN $MODS $INC -c "$REPO/p521/src/secp521r1.c" -o gcc_Os_21x25.o
gcc -O2 -mgeneral-regs-only $WARN $MODS $INC -c "$REPO/p521/src/secp521r1.c" -o gcc_O2_genregs_9x58.o
gcc -Os -mgeneral-regs-only $WARN $MODS $INC -c "$REPO/p521/src/secp521r1.c" -o gcc_Os_genregs_9x58.o

# 9-11. Clang 18.1.3 clean controls
clang-18 -O2 $WARN $MODS $INC -c "$REPO/p521/src/secp521r1.c" -o clang18_O2_9x58.o
clang-18 -O3 $WARN $MODS $INC -c "$REPO/p521/src/secp521r1.c" -o clang18_O3_9x58.o
clang-18 -Os $WARN $MODS $INC -c "$REPO/p521/src/secp521r1.c" -o clang18_Os_9x58.o

# 12-14. Clang 22.1.8 (zig cc 0.17.1) clean controls
zig cc -target x86_64-linux-gnu -O2 $WARN $MODS $INC -c "$REPO/p521/src/secp521r1.c" -o zig_clang22_O2_9x58.o
zig cc -target x86_64-linux-gnu -O3 $WARN $MODS $INC -c "$REPO/p521/src/secp521r1.c" -o zig_clang22_O3_9x58.o
zig cc -target x86_64-linux-gnu -Os $WARN $MODS $INC -c "$REPO/p521/src/secp521r1.c" -o zig_clang22_Os_9x58.o

objdump -dr --disassemble=p521_sha512_transform gcc_O2_9x58.o
```

## Verbatim Disassembly (`objdump -dr --disassemble=p521_sha512_transform`)

### 1. Literal `p521/Makefile` Default: `gcc 13.3.0 -O2` (`9x58`; identical spill at `0x10(%rsp)` on `21x25`)
Frame: 6 callee-saved pushes (`48 B`) + `sub $0x308,%rsp` (`776 B`) + `8 B` return address = `832 B`.
Cleared ranges: `w[80]` = `0x70..0x2ef(%rsp)`, `v[8]` = `0x30..0x6f(%rsp)`, `temp1` = `0x20..0x27(%rsp)`, `temp2` = `0x28..0x2f(%rsp)`.
**Unwiped spill slot: `0x10..0x1f(%rsp)` (16 bytes = `s_in[6..7]`).**
```asm
0000000000007f10 <p521_sha512_transform>:
    7f10:	41 57                	push   %r15
    7f12:	41 56                	push   %r14
    7f14:	41 55                	push   %r13
    7f16:	41 54                	push   %r12
    7f18:	55                   	push   %rbp
    7f19:	53                   	push   %rbx
    7f1a:	48 81 ec 08 03 00 00 	sub    $0x308,%rsp
    ...
    801e:	f3 0f 6f 28          	movdqu (%rax),%xmm5          # s_in[0..1]
    8022:	f3 0f 6f 78 10       	movdqu 0x10(%rax),%xmm7      # s_in[2..3]
    8027:	f3 0f 6f 70 20       	movdqu 0x20(%rax),%xmm6      # s_in[4..5]
    802c:	0f 29 6c 24 10       	movaps %xmm5,0x10(%rsp)
    8031:	48 8b 74 24 10       	mov    0x10(%rsp),%rsi
    8036:	0f 29 6c 24 30       	movaps %xmm5,0x30(%rsp)
    803b:	f3 0f 6f 68 30       	movdqu 0x30(%rax),%xmm5      # s_in[6..7]
    8045:	0f 29 7c 24 10       	movaps %xmm7,0x10(%rsp)
    804f:	0f 29 7c 24 40       	movaps %xmm7,0x40(%rsp)
    8059:	0f 29 74 24 10       	movaps %xmm6,0x10(%rsp)
    8063:	0f 29 74 24 50       	movaps %xmm6,0x50(%rsp)
    806d:	0f 29 6c 24 10       	movaps %xmm5,0x10(%rsp)      # SPILL s_in[6..7] -> UNWIPED 0x10..0x1f(%rsp)!
    8072:	4c 8b 54 24 10       	mov    0x10(%rsp),%r10
    8077:	0f 29 6c 24 60       	movaps %xmm5,0x60(%rsp)
    ...
    # Epilogue wipes w (0x70..0x2ef), v (0x30..0x6f), temp1 (0x20), temp2 (0x28) -- SKIPS 0x10..0x1f!
    817d:	31 c0                	xor    %eax,%eax
    817f:	4c 89 e7             	mov    %r12,%rdi             # 0x70(%rsp)
    8182:	b9 50 00 00 00       	mov    $0x50,%ecx
    8187:	f3 48 ab             	rep stos %rax,%es:(%rdi)
    818a:	66 0f ef c0          	pxor   %xmm0,%xmm0
    818e:	0f 29 44 24 30       	movaps %xmm0,0x30(%rsp)
    8193:	0f 29 44 24 40       	movaps %xmm0,0x40(%rsp)
    8198:	0f 29 44 24 50       	movaps %xmm0,0x50(%rsp)
    819d:	0f 29 44 24 60       	movaps %xmm0,0x60(%rsp)
    81a2:	48 c7 44 24 20 00 00 00 00 	movq   $0x0,0x20(%rsp)
    81b0:	48 c7 44 24 28 00 00 00 00 	movq   $0x0,0x28(%rsp)
    81d1:	48 81 c4 08 03 00 00 	add    $0x308,%rsp
    81e2:	c3                   	ret
```
(`21x25` `-O2`: identical `sub $0x308,%rsp` at `0x6c7a` and `movaps %xmm5,0x10(%rsp)` at `0x6dcd`, epilogue clearing only `0x20..0x2ef(%rsp)`.)

### 2. `gcc 13.3.0 -O3` (`9x58`; identical double spill on `21x25`)
Frame: `sub $0x308,%rsp` (`832 B` total). Emits **two** unwiped 16-byte spills of `s_in[6..7]` (`0x10..0x1f(%rsp)` and `0x00..0x0f(%rsp)` = 32 bytes):
```asm
    c231:	0f 29 6c 24 10       	movaps %xmm5,0x10(%rsp)      # SPILL #1: s_in[6..7] -> 0x10..0x1f(%rsp)
    ...
    c32c:	f3 0f 6f 78 30       	movdqu 0x30(%rax),%xmm7      # reload s_in[6..7] for add-back
    c369:	66 0f 6f 44 24 60    	movdqa 0x60(%rsp),%xmm0      # load v[6..7]
    c36f:	0f 29 3c 24          	movaps %xmm7,(%rsp)          # SPILL #2: s_in[6..7] -> 0x00..0x0f(%rsp)!
    c373:	66 0f d4 c7          	paddq  %xmm7,%xmm0
    c377:	0f 11 40 30          	movups %xmm0,0x30(%rax)
    # Epilogue wipes 0x70..0x2ef, 0x30..0x6f, 0x20, 0x28 -- SKIPS BOTH 0x00..0x0f AND 0x10..0x1f!
```
(`21x25` `-O3`: identical `movaps %xmm5,0x10(%rsp)` at `0xb9d1` and `movaps %xmm7,(%rsp)` at `0xbb0f`.)

### 3. `gcc 13.3.0 -Os` (`9x58`, `21x25`, and `-Os -mgeneral-regs-only`)
Frame: 6 pushes (`48 B`) + `sub $0x2f8,%rsp` (`760 B`) + `8 B` return address = `816 B`.
Cleared ranges: `w` = `0x68..0x2e7(%rsp)`, `v` = `0x28..0x67(%rsp)`, `temp1` = `0x18..0x1f(%rsp)`, `temp2` = `0x20..0x27(%rsp)`.
**Unwiped spill slot: `0x8..0xf(%rsp)` (8 bytes = round-80 `v[4]`).**
```asm
    3e25:	48 81 ec f8 02 00 00 	sub    $0x2f8,%rsp
    ...
    # Inside 80-round compression loop:
    3f6b:	4e 8d 34 28          	lea    (%rax,%r13,1),%r14    # v[4] = v[3] + temp1
    3f75:	4c 89 74 24 08       	mov    %r14,0x8(%rsp)        # SPILL round-80 v[4] -> UNWIPED 0x8(%rsp)!
    ...
    # Epilogue clears 0x68..0x2e7 (w), 0x28..0x67 (v), 0x18 (temp1), 0x20 (temp2) -- SKIPS 0x8(%rsp)!
    3ffc:	e8 30 e9 ff ff       	call   2931 <secp256k1_memzero_explicit>  # w (0x68(%rsp), 0x280)
    4009:	e8 23 e9 ff ff       	call   2931 <secp256k1_memzero_explicit>  # v (0x28(%rsp), 0x40)
    4018:	e8 14 e9 ff ff       	call   2931 <secp256k1_memzero_explicit>  # temp1 (0x18(%rsp), 0x8)
    4022:	e8 0a e9 ff ff       	call   2931 <secp256k1_memzero_explicit>  # temp2 (0x20(%rsp), 0x8)
    403f:	48 81 c4 f8 02 00 00 	add    $0x2f8,%rsp
    4050:	c3                   	ret
```
(`21x25` `-Os`: identical `mov %r14,0x8(%rsp)` at `0x3063`; `gcc -Os -mgeneral-regs-only`: identical `mov %r14,0x8(%rsp)` at `0x3ea3`.)

### 4. Clean Controls: `gcc 13.3.0 -O2 -mgeneral-regs-only`, `clang 18.1.3` (`-O2/-O3/-Os`), and `clang 22.1.8` (`zig cc -O2/-O3/-Os`)
- **`gcc 13.3.0 -O2 -mgeneral-regs-only` (`sub $0x2f8,%rsp`):** No XMM bounce; only writes saved pointer `s` (`0x8(%rsp)`), stack canary (`0x2e8(%rsp)`), and `temp1`/`temp2`/`v`/`w` (`0x18..0x2e7(%rsp)`), all explicitly zeroed before `ret`. **0 unwiped secret spills.**
- **`clang 18.1.3 -O2/-O3/-Os` (`sub $0x2d8,%rsp`):** Every stack write lies within `0x00..0x3f(%rsp)` (`v`), `0x40..0x47(%rsp)` (`temp2`), `0x48..0x4f(%rsp)` (`temp1`), and `0x50..0x2cf(%rsp)` (`w`), all explicitly zeroed (`memset` + 4× `movaps`/`movdqa` + 2× `movq $0` / `mov %r14`). **0 unwiped secret spills.**
- **`clang 22.1.8` via `zig cc -target x86_64-linux-gnu` (`-O2/-O3/-Os`, `sub $0x2d8,%rsp`, frame pointer `%rbp`):**
  ```asm
  # All 13 stack writes (-O2/-O3) and all 16 stack writes (-Os) fall strictly inside [-0x300(%rbp), -0x31(%rbp)]:
  #   -0x300(%rbp)..-0x81(%rbp): w[80] (0x280 B) -> cleared by call memset
  #   -0x80(%rbp):               temp1 (8 B)     -> cleared by movq $0x0,-0x80(%rbp) / mov %r14,(%rax)
  #   -0x78(%rbp):               temp2 (8 B)     -> cleared by movq $0x0,-0x78(%rbp) / mov %r14,(%rax)
  #   -0x70(%rbp)..-0x31(%rbp):  v[8]  (0x40 B)  -> cleared by 4x movaps/movdqa %xmm0
  2a25b:	48 8d 9d 00 fd ff ff 	lea    -0x300(%rbp),%rbx
  2a262:	ba 80 02 00 00       	mov    $0x280,%edx
  2a26c:	e8 00 00 00 00       	call   2a271 <p521_sha512_transform+0x1c1>  # R_X86_64_PLT32 memset-0x4
  2a271:	0f 57 c0             	xorps  %xmm0,%xmm0
  2a274:	0f 29 45 c0          	movaps %xmm0,-0x40(%rbp)
  2a278:	0f 29 45 b0          	movaps %xmm0,-0x50(%rbp)
  2a27c:	0f 29 45 a0          	movaps %xmm0,-0x60(%rbp)
  2a280:	0f 29 45 90          	movaps %xmm0,-0x70(%rbp)
  2a288:	48 c7 45 80 00 00 00 00 	movq   $0x0,-0x80(%rbp)
  2a294:	48 c7 45 88 00 00 00 00 	movq   $0x0,-0x78(%rbp)
  ```
  **0 unwiped secret spills** across all three `clang 22.1.8` optimization levels (`-O2`, `-O3`, `-Os`).

## Static Call-Graph Stack-Frame Depth Table (`gcc 13.3.0`, `9x58`, `objdump -dr`)
Each function's total stack depth = `8 B` (return address) + `8 * pushes` + `sub` (or `128 B` for `add $0xffffffffffffff80,%rsp` in `p521_fe_mul_inner`).

| Function / Call Chain | `-O2` Depth | `-O3` Depth | `-Os` Depth | Effect on Spilled Slot |
|---|---:|---:|---:|---|
| `secp521r1_sha512` -> `p521_sha512_finalize` -> `p521_sha512_write` -> `p521_sha512_transform` | `240+64+48+832 = 1184 B` | `240+64+48+832 = 1184 B` | `240+64+64+816 = 1184 B` | Survives return at `caller_rsp - 1168` (`-O2`), `-1184..-1153` (`-O3`), `-1176` (`-Os`); post-transform epilogue stays `< 360 B`. |
| `p521_nonce_function_rfc6979` -> (`p521_hmac_sha512_finalize` at `-Os` ->) `p521_sha512_finalize` -> `p521_sha512_write` -> `p521_sha512_transform` | `1040+64+48+832 = 1984 B` | `1040+64+48+832 = 1984 B` | `960+112+64+64+816 = 2016 B` | Survives return at `caller_rsp - 1968` (`-O2`), `-1984..-1953` (`-O3`), `-2008` (`-Os`); post-loop clears stay within `960..1040 B`. |
| `secp521r1_ecdh` -> `p521_ecdh_hash_function_sha512` -> `p521_sha512_finalize` -> `p521_sha512_write` -> `p521_sha512_transform` | `896+320+64+48+832 = 2160 B` (IV only) | `896+304+64+48+832 = 2144 B` (IV only) | `704+320+64+64+816 = 1968 B` | At `-Os`, `v_end[4]` survives return at `caller_rsp - 1960` (post-hash clears stay `< 800 B`). |
| `secp521r1_ecdsa_sign_inner` subsequent `p521_ecmult_gen` -> `p521_gej_impl_add_ge` -> `p521_fe_mul_inner` | `784+1216+184 = 2184 B` | `1552+1296+184 = 3032 B` | `704+1152+184 = 2040 B` | Strictly deeper than `noncefp` spill depth (`2184 > 1968`, `3032 > 1984`, `2040 > 2008`): overwrites spilled slot before `secp521r1_ecdsa_sign` returns. |

## Independent Pure-Python FIPS 180-4 SHA-512, RFC 6979 & Packed P-521 ECDH Verification
This standalone Python script (zero upstream C code executed) derives the exact secret 64-bit chaining words (`s_1[6..7]`, `outer.s[6..7]`) and round-80 `v[4]` words stored into the unwiped slots on deterministic Key A / Key B inputs, asserting bit-for-bit equality with `hashlib.sha512`:
```python
import hashlib, hmac, struct

IV = [
    0x6a09e667f3bcc908, 0xbb67ae8584caa73b, 0x3c6ef372fe94f82b, 0xa54ff53a5f1d36f1,
    0x510e527fade682d1, 0x9b05688c2b3e6c1f, 0x1f83d9abfb41bd6b, 0x5be0cd19137e2179,
]
K = [
    0x428a2f98d728ae22, 0x7137449123ef65cd, 0xb5c0fbcfec4d3b2f, 0xe9b5dba58189dbbc,
    0x3956c25bf348b538, 0x59f111f1b605d019, 0x923f82a4af194f9b, 0xab1c5ed5da6d8118,
    0xd807aa98a3030242, 0x12835b0145706fbe, 0x243185be4ee4b28c, 0x550c7dc3d5ffb4e2,
    0x72be5d74f27b896f, 0x80deb1fe3b1696b1, 0x9bdc06a725c71235, 0xc19bf174cf692694,
    0xe49b69c19ef14ad2, 0xefbe4786384f25e3, 0x0fc19dc68b8cd5b5, 0x240ca1cc77ac9c65,
    0x2de92c6f592b0275, 0x4a7484aa6ea6e483, 0x5cb0a9dcbd41fbd4, 0x76f988da831153b5,
    0x983e5152ee66dfab, 0xa831c66d2db43210, 0xb00327c898fb213f, 0xbf597fc7beef0ee4,
    0xc6e00bf33da88fc2, 0xd5a79147930aa725, 0x06ca6351e003826f, 0x142929670a0e6e70,
    0x27b70a8546d22ffc, 0x2e1b21385c26c926, 0x4d2c6dfc5ac42aed, 0x53380d139d95b3df,
    0x650a73548baf63de, 0x766a0abb3c77b2a8, 0x81c2c92e47edaee6, 0x92722c851482353b,
    0xa2bfe8a14cf10364, 0xa81a664bbc423001, 0xc24b8b70d0f89791, 0xc76c51a30654be30,
    0xd192e819d6ef5218, 0xd69906245565a910, 0xf40e35855771202a, 0x106aa07032bbd1b8,
    0x19a4c116b8d2d0c8, 0x1e376c085141ab53, 0x2748774cdf8eeb99, 0x34b0bcb5e19b48a8,
    0x391c0cb3c5c95a63, 0x4ed8aa4ae3418acb, 0x5b9cca4f7763e373, 0x682e6ff3d6b2b8a3,
    0x748f82ee5defb2fc, 0x78a5636f43172f60, 0x84c87814a1f0ab72, 0x8cc702081a6439ec,
    0x90befffa23631e28, 0xa4506cebde82bde9, 0xbef9a3f7b2c67915, 0xc67178f2e372532b,
    0xca273eceea26619c, 0xd186b8c721c0c207, 0xeada7dd6cde0eb1e, 0xf57d4f7fee6ed178,
    0x06f067aa72176fba, 0x0a637dc5a2c898a6, 0x113f9804bef90dae, 0x1b710b35131c471b,
    0x28db77f523047d84, 0x32caab7b40c72493, 0x3c9ebe0a15c9bebc, 0x431d67c49c100d4c,
    0x4cc5d4becb3e42b6, 0x597f299cfc657e2a, 0x5fcb6fab3ad6faec, 0x6c44198c4a475817,
]
M64 = (1 << 64) - 1
def rotr(x, n): return ((x >> n) | (x << (64 - n))) & M64

def sha512_compress(s_in, block):
    w = list(struct.unpack(">16Q", block)) + [0] * 64
    for i in range(16, 80):
        s0 = rotr(w[i - 15], 1) ^ rotr(w[i - 15], 8) ^ (w[i - 15] >> 7)
        s1 = rotr(w[i - 2], 19) ^ rotr(w[i - 2], 61) ^ (w[i - 2] >> 6)
        w[i] = (w[i - 16] + s0 + w[i - 7] + s1) & M64
    v = list(s_in)
    for i in range(80):
        S1 = rotr(v[4], 14) ^ rotr(v[4], 18) ^ rotr(v[4], 41)
        ch = (v[4] & v[5]) ^ ((~v[4] & M64) & v[6])
        S0 = rotr(v[0], 28) ^ rotr(v[0], 34) ^ rotr(v[0], 39)
        maj = (v[0] & v[1]) ^ (v[0] & v[2]) ^ (v[1] & v[2])
        t1 = (v[7] + S1 + ch + K[i] + w[i]) & M64
        t2 = (S0 + maj) & M64
        v[7]=v[6]; v[6]=v[5]; v[5]=v[4]; v[4]=(v[3]+t1)&M64
        v[3]=v[2]; v[2]=v[1]; v[1]=v[0]; v[0]=(t1+t2)&M64
    return [(s_in[i] + v[i]) & M64 for i in range(8)], v

def sha512_trace(msg):
    pad = b"\x80" + b"\x00" * ((111 - len(msg)) % 128) + (len(msg) * 8).to_bytes(16, "big")
    padded = msg + pad
    s = list(IV)
    out = []
    for off in range(0, len(padded), 128):
        s_in = list(s)
        s, v_end = sha512_compress(s_in, padded[off:off + 128])
        out.append((s_in, v_end, list(s)))
    assert b"".join(x.to_bytes(8, "big") for x in s) == hashlib.sha512(msg).digest()
    return out

sec, msg200 = [], []
for w in (0, 1):
    s = bytearray(66)
    s[0] = 0x01; s[1] = 0x23 if w else 0x67
    for i in range(2, 66):
        s[i] = ((i * (71 if w else 37) + (0x1D if w else 0x5B)) ^ 0xA3) & 0xFF
    sec.append(bytes(s))
    msg200.append(bytes(((i * 31 + 13 + w * 137) & 0xFF) for i in range(200)))

msg64 = sec[0][:64]
for idx, name in [(0, "Key A"), (1, "Key B")]:
    tr200 = sha512_trace(msg200[idx])
    tr66 = sha512_trace(sec[idx])
    keydata = sec[idx] + b"\x00\x00" + msg64
    V, Km = b"\x01" * 64, b"\x00" * 64
    Km = hmac.new(Km, V + b"\x00" + keydata, hashlib.sha512).digest()
    V = hmac.new(Km, V, hashlib.sha512).digest()
    Km = hmac.new(Km, V + b"\x01" + keydata, hashlib.sha512).digest()
    V = hmac.new(Km, V, hashlib.sha512).digest()
    V = hmac.new(Km, V, hashlib.sha512).digest()
    inner_h = hashlib.sha512(bytes(b ^ 0x36 for b in (Km + b"\x00" * 64)) + V).digest()
    outer_s1, _ = sha512_compress(IV, bytes(b ^ 0x5c for b in (Km + b"\x00" * 64)))
    outer_blk2 = inner_h + b"\x80" + b"\x00" * 47 + (192 * 8).to_bytes(16, "big")
    _, outer_vend = sha512_compress(outer_s1, outer_blk2)
    print(f"{name}:")
    print(f"  sha512(200B) s_1[6..7]   = 0x{tr200[1][0][6]:016x}, 0x{tr200[1][0][7]:016x}  v_end[4]=0x{tr200[1][1][4]:016x}")
    print(f"  sha512(66B)  v_end[4]    = 0x{tr66[0][1][4]:016x}")
    print(f"  rfc6979      outer[6..7] = 0x{outer_s1[6]:016x}, 0x{outer_s1[7]:016x}  outer_v[4]=0x{outer_vend[4]:016x}")
    # Packed P-521 ECDH shared secret hashed by p521_ecdh_hash_function_sha512
    p521 = (1 << 521) - 1
    Gx = 0x00c6858e06b70404e9cd9e3ecb662395b4429c648139053fb521f828af606b4d3dbaa14b5e77efe75928fe1dc127a2ffa8de3348b3c1856a429bf97e7e31c2e5bd66
    Gy = 0x011839296a789a3bc0045c8a5fb42c7d1bd998f54449579b446817afbd17273e662c97ee72995ef42640c550b9013fad0761353c7086a272c24088be94769fd16650
    def padd(P, Q):
        if P is None: return Q
        if Q is None: return P
        x1, y1 = P; x2, y2 = Q
        lam = ((3 * x1 * x1 + (p521 - 3)) * pow(2 * y1, -1, p521) % p521) if x1 == x2 else ((y2 - y1) * pow(x2 - x1, -1, p521) % p521)
        x3 = (lam * lam - x1 - x2) % p521
        return (x3, (lam * (x1 - x3) - y1) % p521)
    def pmul(k, P):
        R, Q = None, P
        while k:
            if k & 1: R = padd(R, Q)
            Q = padd(Q, Q); k >>= 1
        return R
    PA = pmul(int.from_bytes(sec[0], "big"), (Gx, Gy))
    S = pmul(int.from_bytes(sec[idx], "big"), PA)
    packed = bytearray(S[0].to_bytes(66, "big"))
    packed[0] |= ((S[1] & 1) << 7)
    tr_ecdh = sha512_trace(bytes(packed))
    print(f"  ecdh(sha512) v_end[4]    = 0x{tr_ecdh[0][1][4]:016x}  (out[4] = 0x{tr_ecdh[0][2][4]:016x})")
```

### Pure-Python Output
```text
Key A:
  sha512(200B) s_1[6..7]   = 0xebfb4506fad5b228, 0x53b969383f6589a1  v_end[4]=0x119f56cc5cae411e
  sha512(66B)  v_end[4]    = 0xf8c55d7a64ac636c
  rfc6979      outer[6..7] = 0xc12ce33e8a6656c7, 0x04886c5d2f6211c0  outer_v[4]=0x64d8406eb03b797d
  ecdh(sha512) v_end[4]    = 0x80e26c0700661bb3  (out[4] = 0xd1f0be86ae4c9e84)
Key B:
  sha512(200B) s_1[6..7]   = 0x705b8bbcc4597090, 0x1582c9d7e15b7979  v_end[4]=0xf244749dba16cdf2
  sha512(66B)  v_end[4]    = 0xcef1a75ea1f994df
  rfc6979      outer[6..7] = 0x31021e4a413c079e, 0xad2e865b54318991  outer_v[4]=0xed2f4d8a21c61862
  ecdh(sha512) v_end[4]    = 0xa1477a0ddd1f5a6e  (out[4] = 0xf255cc8d8b05dd3f)
```
