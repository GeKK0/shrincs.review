# Evidence: x86-64 `21x25` (`-DUSE_FORCE_WIDEMUL_INT64`) Clang `-O2`/`-O3` Secret Stack Spills in `p521_scalar_half` (`libsecp521r1`)

## Environment & Pinned Source
- **Repository:** `rbitcoin-org/libsecp521r1` at commit `5576d1da62415864b2046e0e208ad63f89d95258` (`PIN-EXT-ext-libsecp521r1`)
- **Methodology:** Strictly static object compilation (`-c`) + `objdump -dr` inspection of unmodified pinned `p521/src/secp521r1.c` plus pure-Python P-521 scalar arithmetic (zero upstream binaries executed).
- **Architecture:** `x86_64-linux-gnu`
- **Compilers statically tested:**
  - `Ubuntu clang version 18.1.3 (1ubuntu1)`
  - `clang version 22.1.8` (via `zig cc` `0.17.1`, tested both with `-target x86_64-linux-gnu` and native AVX host target)
  - `gcc (Ubuntu 13.3.0-6ubuntu2~24.04.1) 13.3.0`
- **Pinned files & independently verified `git hash-object` blob SHAs:**
  - `p521/src/scalar_impl.h` (blob `8278df4baf268279963cdadd4825db7f699ccb2d`, lines `568-587`, `p521_scalar_half`; lines `31-42`, `p521_u64_addc`)
  - `p521/src/ecmult_const_impl.h` (blob `9873ecf5e63834a4207bb501beac3e371c8aac2c`, lines `86-124`, `p521_ecmult_const` calling `p521_scalar_half` at line `97`)
  - `p521/src/p521_impl.h` (blob `96863a2cd061c76388cd4fe181b1edc6cbefa648`, lines `728-749`, `secp521r1_ec_pubkey_tweak_mul`)
  - `p521/src/eckey_impl.h` (blob `ffa2d7c46d333bc5c2ac4d9864092369fae28f3c`, lines `130-139`, `p521_eckey_pubkey_tweak_mul`)
  - `p521/src/secp521r1.c` (blob `6b26ba3e853d80ac7edbd0381e8336998f962657`)
  - `p521/README.md` (blob `7a31248104e815790ffd60f8a6753c8530e94a42`, lines `74-75`, explicit stack scrubbing statement)

### Pinned Target Function (`p521/src/scalar_impl.h:568-587`)
```c
static void p521_scalar_half(p521_scalar *r, const p521_scalar *a) {
    volatile int vodd = (int)(a->d[0] & 1ULL);
    uint64_t mask = -(uint64_t)vodd;
    uint64_t t[9];
    uint64_t carry = 0;
    int i;
    P521_SCALAR_VERIFY(a);
    for (i = 0; i < 9; i++) {
        uint64_t add = p521_sc_n[i] & mask;
        p521_u64_addc(&t[i], &carry, a->d[i], add, carry);
    }
    VERIFY_CHECK(carry == 0);
    VERIFY_CHECK((t[0] & 1ULL) == 0);
    for (i = 0; i < 8; i++) {
        r->d[i] = (t[i] >> 1) | (t[i + 1] << 63);
    }
    r->d[8] = t[8] >> 1;
    secp256k1_memclear_explicit(t, sizeof(t));
    P521_SCALAR_VERIFY(r);
}
```

When `-DUSE_FORCE_WIDEMUL_INT64` (`21x25` backend) is enabled, `p521_u64_addc` (`p521/src/scalar_impl.h:31-42`) compiles its split-32-bit fallback:
```c
    uint64_t lo = (a & 0xffffffffULL) + (b & 0xffffffffULL) + cin;
    uint64_t hi = (a >> 32) + (b >> 32) + (lo >> 32);
    *sum = (lo & 0xffffffffULL) | (hi << 32);
    *cout = hi >> 32;
```

## Pure-Python Reference Algebraic Verification (Vectors A and B)
P-521 group order `n = 0x01fffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffa51868783bf2f966b7fcc0148f709a5d03bb5c9b8899c47aebb6fb71e91386409`, with `p521_sc_n[4] = 0xfffffffffffffffa` (even LSB `0`).

Both odd test scalars A and B have `odd = 1` (holding `vodd == 1` constant, isolating multi-bit limb spills completely from `FND-165351`'s 1-bit `vodd` local):
```python
n = 0x01fffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffa51868783bf2f966b7fcc0148f709a5d03bb5c9b8899c47aebb6fb71e91386409
sc_n = [(n >> (64 * i)) & ((1 << 64) - 1) for i in range(9)]
for w, tag in ((0, "A"), (1, "B")):
    b = bytearray(66)
    b[0], b[1] = 0x01, (0x23 if w else 0x67)
    for i in range(2, 66):
        b[i] = ((i * (71 if w else 37) + (0x1D if w else 0x5B)) ^ 0xA3) & 0xFF
    val = int.from_bytes(b, "big") % n
    a = [(val >> (64 * i)) & ((1 << 64) - 1) for i in range(9)]
    t, carry, lo4_carry = [], 0, 0
    mask = (1 << 64) - 1 if (a[0] & 1) else 0
    for i in range(9):
        add = sc_n[i] & mask
        lo = (a[i] & 0xFFFFFFFF) + (add & 0xFFFFFFFF) + carry
        hi = (a[i] >> 32) + (add >> 32) + (lo >> 32)
        if i == 4:
            lo4_carry = (a[4] & 0xFFFFFFFF) + carry
        t.append((lo & 0xFFFFFFFF) | ((hi & 0xFFFFFFFF) << 32))
        carry = hi >> 32
    print(f"{tag}: odd={a[0]&1} t[0]=0x{t[0]:016x} t[1]=0x{t[1]:016x} t[3]=0x{t[3]:016x} lo4+c3=0x{lo4_carry:016x}")
```
Output:
```text
A: odd=1 t[0]=0xd9b15bae840d9c6c t[1]=0x71cf4660148a17e9 t[3]=0x384fb39b398d1757 lo4+c3=0x0000000012755884
B: odd=1 t[0]=0x4c4919ca7d6de290 t[1]=0x9496f42c3e994dfe t[3]=0x79f84246c37d2d4a lo4+c3=0x00000000cc155ee7
```

## Static Object Compilation Commands (`-c` Only, Zero Upstream Binary Execution)
From a directory `$REPO` containing the pinned files at commit `5576d1da62415864b2046e0e208ad63f89d95258`:
```sh
INC="-I$REPO/p521/include -I$REPO/p521/src -I$REPO/src"
WARN="-std=c89 -pedantic -Wall -Wextra -Wno-long-long -Wno-unused-function -Wno-overlength-strings"
MODS="-DECMULT_WINDOW_SIZE=13 -DENABLE_MODULE_EXTRAKEYS -DENABLE_MODULE_HD -DENABLE_MODULE_SCHNORRSIG -DENABLE_MODULE_SILENTPAYMENTS"

# Spilling builds (21x25 / INT64)
clang-18 -O2 -DUSE_FORCE_WIDEMUL_INT64 $WARN $MODS $INC -c "$REPO/p521/src/secp521r1.c" -o c18_O2_i64.o
clang-18 -O3 -DUSE_FORCE_WIDEMUL_INT64 $WARN $MODS $INC -c "$REPO/p521/src/secp521r1.c" -o c18_O3_i64.o
zig cc -target x86_64-linux-gnu -O2 -DUSE_FORCE_WIDEMUL_INT64 $WARN $MODS $INC -c "$REPO/p521/src/secp521r1.c" -o c22_O2_i64_gnu.o
zig cc -target x86_64-linux-gnu -O3 -DUSE_FORCE_WIDEMUL_INT64 $WARN $MODS $INC -c "$REPO/p521/src/secp521r1.c" -o c22_O3_i64_gnu.o
zig cc -O2 -DUSE_FORCE_WIDEMUL_INT64 $WARN $MODS $INC -c "$REPO/p521/src/secp521r1.c" -o c22_O2_i64_native.o
zig cc -O3 -DUSE_FORCE_WIDEMUL_INT64 $WARN $MODS $INC -c "$REPO/p521/src/secp521r1.c" -o c22_O3_i64_native.o

# Clean controls (-Os, 9x58 / INT128, and GCC 13.3.0)
clang-18 -Os -DUSE_FORCE_WIDEMUL_INT64 $WARN $MODS $INC -c "$REPO/p521/src/secp521r1.c" -o c18_Os_i64.o
clang-18 -O2 $WARN $MODS $INC -c "$REPO/p521/src/secp521r1.c" -o c18_O2_i128.o
clang-18 -O3 $WARN $MODS $INC -c "$REPO/p521/src/secp521r1.c" -o c18_O3_i128.o
clang-18 -Os $WARN $MODS $INC -c "$REPO/p521/src/secp521r1.c" -o c18_Os_i128.o
zig cc -target x86_64-linux-gnu -Os -DUSE_FORCE_WIDEMUL_INT64 $WARN $MODS $INC -c "$REPO/p521/src/secp521r1.c" -o c22_Os_i64_gnu.o
zig cc -target x86_64-linux-gnu -O2 $WARN $MODS $INC -c "$REPO/p521/src/secp521r1.c" -o c22_O2_i128_gnu.o
zig cc -target x86_64-linux-gnu -O3 $WARN $MODS $INC -c "$REPO/p521/src/secp521r1.c" -o c22_O3_i128_gnu.o
zig cc -target x86_64-linux-gnu -Os $WARN $MODS $INC -c "$REPO/p521/src/secp521r1.c" -o c22_Os_i128_gnu.o
gcc -O2 -DUSE_FORCE_WIDEMUL_INT64 $WARN $MODS $INC -c "$REPO/p521/src/secp521r1.c" -o gcc_O2_i64.o
gcc -O3 -DUSE_FORCE_WIDEMUL_INT64 $WARN $MODS $INC -c "$REPO/p521/src/secp521r1.c" -o gcc_O3_i64.o
gcc -Os -DUSE_FORCE_WIDEMUL_INT64 $WARN $MODS $INC -c "$REPO/p521/src/secp521r1.c" -o gcc_Os_i64.o
gcc -O2 $WARN $MODS $INC -c "$REPO/p521/src/secp521r1.c" -o gcc_O2_i128.o
gcc -O3 $WARN $MODS $INC -c "$REPO/p521/src/secp521r1.c" -o gcc_O3_i128.o
gcc -Os $WARN $MODS $INC -c "$REPO/p521/src/secp521r1.c" -o gcc_Os_i128.o
```

## Verbatim `objdump -dr` Disassembly Extracts (`p521_scalar_half`)

### 1. `clang-18` (18.1.3) `-O2` & `-O3` `-DUSE_FORCE_WIDEMUL_INT64` (`c18_O2_i64.o` / `c18_O3_i64.o`, instruction-identical)
Cleared `t[9]` spans `-0x48(%rsp)..-0x01(%rsp)`. Spilled `t[0]` (`-0x58(%rsp)`, `+0x5d`) and `t[1]` (`-0x60(%rsp)`, `+0xa5`) sit completely outside the cleared range in the x86-64 red zone and are never wiped:
```asm
0000000000028d00 <p521_scalar_half>:
   28d00: 55                            push   %rbp
   28d01: 41 57                         push   %r15
   28d03: 41 56                         push   %r14
   28d05: 41 55                         push   %r13
   28d07: 41 54                         push   %r12
   28d09: 53                            push   %rbx
   28d0a: 48 89 7c 24 b0                mov    %rdi,-0x50(%rsp)       ; saved r pointer
   ...
   28d19: 89 54 24 94                   mov    %edx,-0x6c(%rsp)       ; volatile int vodd (4B, FND-165351)
   28d1d: 4c 63 44 24 94                movslq -0x6c(%rsp),%r8
   ...
   28d5d: 48 89 4c 24 a8                mov    %rcx,-0x58(%rsp)       ; UNWIPED SPILL of t[0] (64 bits)
   28d62: 48 89 4c 24 b8                mov    %rcx,-0x48(%rsp)       ; t[0] inside cleared t[9]
   ...
   28da5: 48 89 54 24 a0                mov    %rdx,-0x60(%rsp)       ; UNWIPED SPILL of t[1] (64 bits)
   28daa: 48 89 54 24 c0                mov    %rdx,-0x40(%rsp)       ; t[1] inside cleared t[9]
   ...
   28eaf: 48 89 4c 24 98                mov    %rcx,-0x68(%rsp)       ; saved a pointer (non-secret)
   ...
   28f2d: 4c 8b 44 24 a8                mov    -0x58(%rsp),%r8        ; reload spilled t[0] for shift
   28f32: 4c 0f a4 c7 3f                shld   $0x3f,%r8,%rdi
   ...
   28f59: 4c 8b 6c 24 a0                mov    -0x60(%rsp),%r13       ; reload spilled t[1] for shift
   28f5e: 49 0f ac fd 01                shrd   $0x1,%rdi,%r13
   ...
   ; secp256k1_memclear_explicit(t, sizeof(t)) wipes ONLY -0x48(%rsp)..-0x01(%rsp):
   28fa4: 0f 57 c0                      xorps  %xmm0,%xmm0
   28fa7: 0f 29 44 24 e8                movaps %xmm0,-0x18(%rsp)
   28fac: 0f 29 44 24 d8                movaps %xmm0,-0x28(%rsp)
   28fb1: 0f 29 44 24 c8                movaps %xmm0,-0x38(%rsp)
   28fb6: 0f 29 44 24 b8                movaps %xmm0,-0x48(%rsp)
   28fbb: 48 c7 44 24 f8 00 00 00 00    movq   $0x0,-0x8(%rsp)
   28fc4: 48 8d 44 24 b8                lea    -0x48(%rsp),%rax
   28fc9..28fd2: pop %rbx..%rbp
   28fd3: c3                            ret
```
`diff -u` of the disassembled instruction stream between `c18_O2_i64.o` and `c18_O3_i64.o` is empty (only the section offset differs).

### 2. `clang 22.1.8` (`zig cc 0.17.1`) `-O2` & `-O3` `-DUSE_FORCE_WIDEMUL_INT64` (`c22_O2_i64_gnu.o` / `c22_O2_i64_native.o`, instruction-identical between `-O2` and `-O3`)
Cleared `t[9]` spans `-0xb0(%rbp)..-0x69(%rbp)`. Spilled `t[0]` (`-0x58(%rbp)`), `t[1]` (`-0x50(%rbp)`), `t[3]` (`-0x48(%rbp)`), and `(uint32_t)a->d[4] + carry_3` (`-0x40(%rbp)`) sit completely outside the cleared range on BOTH `-target x86_64-linux-gnu` (SSE2 `movaps %xmm0`) and native AVX (`vmovups %ymm0`):
```asm
000000000002ba50 <p521_scalar_half>:  ; native AVX (zig cc -O2 -DUSE_FORCE_WIDEMUL_INT64)
   2ba50: 55                            push   %rbp
   2ba51: 48 89 e5                      mov    %rsp,%rbp
   2ba54..2ba5d: push %r15..%rbx; push %rax
   2ba5e: 48 89 7d a0                   mov    %rdi,-0x60(%rbp)       ; saved r pointer
   2ba6c: 89 55 d4                      mov    %edx,-0x2c(%rbp)       ; volatile int vodd (4B, FND-165351)
   ...
   2baaa: 48 89 4d a8                   mov    %rcx,-0x58(%rbp)       ; UNWIPED SPILL of t[0] (64 bits)
   2baae: 48 89 8d 50 ff ff ff          mov    %rcx,-0xb0(%rbp)       ; t[0] inside cleared t[9]
   ...
   2baf5: 48 89 55 b0                   mov    %rdx,-0x50(%rbp)       ; UNWIPED SPILL of t[1] (64 bits)
   2baf9: 48 89 95 58 ff ff ff          mov    %rdx,-0xa8(%rbp)       ; t[1] inside cleared t[9]
   ...
   2bb86: 48 89 55 b8                   mov    %rdx,-0x48(%rbp)       ; UNWIPED SPILL of t[3] (64 bits)
   2bb8a: 48 89 95 68 ff ff ff          mov    %rdx,-0x98(%rbp)       ; t[3] inside cleared t[9]
   2bb91: 48 c1 e8 20                   shr    $0x20,%rax             ; carry_3
   2bb95: 48 8b 4e 20                   mov    0x20(%rsi),%rcx        ; a->d[4]
   2bb99: 89 ca                         mov    %ecx,%edx              ; (uint32_t)a->d[4]
   2bb9b: 48 01 c2                      add    %rax,%rdx              ; (uint32_t)a->d[4] + carry_3
   2bb9e: 48 89 55 c0                   mov    %rdx,-0x40(%rbp)       ; UNWIPED SPILL of lo32(a->d[4])+c3 (32+ bits)
   ...
   2bc0e: 48 89 55 c8                   mov    %rdx,-0x38(%rbp)       ; saved a pointer (non-secret)
   ...
   2bc95: 48 8b 45 a8                   mov    -0x58(%rbp),%rax       ; reload spilled t[0]
   2bcb4: 4c 8b 5d b0                   mov    -0x50(%rbp),%r11       ; reload spilled t[1]
   2bcca: 48 8b 45 b8                   mov    -0x48(%rbp),%rax       ; reload spilled t[3]
   2bcce: 4c 8b 55 c0                   mov    -0x40(%rbp),%r10       ; reload spilled lo32(a->d[4])+c3 for bit 0
   2bcd2: 49 0f a4 c2 3f                shld   $0x3f,%rax,%r10        ; r->d[3] = (t[3] >> 1) | (t[4] << 63)
   ...
   ; secp256k1_memclear_explicit(t, sizeof(t)) wipes ONLY -0xb0(%rbp)..-0x69(%rbp):
   2bd06: c5 f8 57 c0                   vxorps %xmm0,%xmm0,%xmm0
   2bd0a: c5 fc 11 85 70 ff ff ff       vmovups %ymm0,-0x90(%rbp)
   2bd12: c5 fc 11 85 50 ff ff ff       vmovups %ymm0,-0xb0(%rbp)
   2bd1a: 48 c7 45 90 00 00 00 00       movq   $0x0,-0x70(%rbp)
   ...
   2bd3a: c3                            ret
```
(`c22_O2_i64_gnu.o` / `c22_O3_i64_gnu.o` at `-target x86_64-linux-gnu` emit the identical four spill slots `-0x58(%rbp)`, `-0x50(%rbp)`, `-0x48(%rbp)`, `-0x40(%rbp)` outside cleared `-0xb0..-0x69(%rbp)`, zeroing `t[9]` with four `movaps %xmm0` at `-0x80..-0xb0(%rbp)` + `movq $0, -0x70(%rbp)`.)

### 3. Clean Controls (`objdump -dr` Summary Across All 14 Remaining Configurations)
- **`clang-18 -Os -DUSE_FORCE_WIDEMUL_INT64` (`c18_Os_i64.o`):** Keeps loop rolled; stores only into `-0x48(%rsp,%rcx,1)` (cleared via `movaps %xmm0` at `0x00..0x30(%rax)` + `0x40(%rax)`) and `-0x4c(%rsp)` (`vodd`). Zero multi-limb spills.
- **`clang-18` `9x58` (`INT128`) `-O2`/`-O3`/`-Os` (`c18_O2_i128.o`, etc.):** Stores exclusively into cleared `-0x50..-0x10(%rsp)` (9 qwords zeroed by `movaps` `-0x20..-0x50` + `movq $0, -0x10(%rsp)`) plus `-0x54(%rsp)` (`vodd`). Zero multi-limb spills.
- **`clang 22.1.8` `-Os` `INT64` (`c22_Os_i64_gnu.o`) & `9x58` (`INT128`) `-O2`/`-O3`/`-Os` (`c22_O2_i128_gnu.o`, etc.):** Stores exclusively into cleared `-0x50(%rbp,%rdx,1)` / `-0x70..-0x30(%rbp)` plus `vodd`. Zero multi-limb spills.
- **`gcc 13.3.0` `-O2`/`-O3`/`-Os` (`INT64` and `INT128`):** Stores exclusively into cleared `0x10..0x50(%rsp)` plus `0xc(%rsp)` (`vodd`) and `0x58(%rsp)` (stack canary). Zero multi-limb spills.

## Static Caller-Callee Stack-Overlap Proof (`p521_ecmult_const` L97)
In `p521/src/secp521r1.c`, `p521_ecmult_const` calls `p521_scalar_half(&s, &s)` out-of-line at L97 and then calls `p521_ecmult_const_table_get`, `p521_gej_double`, and `p521_gej_add_ge` at the exact same `%rsp` (`sp_call`):

1. **`clang-18 -O2` & `-O3` (`INT64`, `c18_O2_i64.o`):**
   - `p521_ecmult_const`: `sub $0x1318, %rsp`, `call 28d00 <p521_scalar_half>`.
   - `p521_ecmult_const_table_get` (`28fe0`, identical 6-push leaf frame): executes `movdqa %xmm1, -0x68(%rsp)` (`-0x68..-0x59`) and `movdqa %xmm3, -0x58(%rsp)` (`-0x58..-0x49`) (and clears both with `movdqa %xmm0`), statically overwriting BOTH `-0x60(%rsp)` (`t[1]`) and `-0x58(%rsp)` (`t[0]`) on iteration 0 before `p521_ecmult_const` returns.

2. **`clang 22.1.8` (`zig cc -O2`/`-O3` `-DUSE_FORCE_WIDEMUL_INT64`, native AVX `c22_O2_i64_native.o`):**
   - `p521_ecmult_const`: `sub $0x1308, %rsp`, `call 2ba50 <p521_scalar_half>`, then calls `p521_ecmult_const_table_get`, `p521_gej_double`, and `p521_gej_add_ge` at the identical `%rsp`, so all four functions share `%rbp = sp_call - 16`.
   - `p521_ecmult_const_table_get` (`2bd40`) writes in `-0x70..-0x28(%rbp)`:
     - `2be03: mov %rbx, -0x40(%rbp)` -> overwrites `(uint32_t)a->d[4] + carry_3`
     - `2c0a4: vmovdqa %xmm0, -0x60(%rbp)` (`-0x60..-0x51`) -> overwrites `t[0]` (`-0x58(%rbp)`)
     - `2c0b4: mov %eax, -0x50(%rbp)` & `2c16a: vmovdqu %ymm0, -0x6c(%rbp)` (`-0x6c..-0x4d`) -> overwrites `t[1]` (`-0x50(%rbp)`)
     - **ZERO writes in `-0x48..-0x41(%rbp)` (`t[3]`)!**
   - `p521_gej_double` (`29850`: `and $-32, %rsp; sub $0x360, %rsp`) and `p521_gej_add_ge` (`18590`: `and $-32, %rsp; sub $0x600, %rsp`) emit **zero `%rbp`-relative writes** in `-0x70..-0x28(%rbp)`, and their `%rsp`-relative accesses top out at `0xf4(%rsp)` / `0xfc(%rsp)` (hundreds of bytes below `-0x48(%rbp)`). Therefore, **64-bit `t[3]` at `-0x48(%rbp)` is statically untouched across the entire 105-group loop**.
   - By contrast, on baseline SSE2 (`c22_O2_i64_gnu.o`, `-target x86_64-linux-gnu`), `p521_ecmult_const_table_get`, `p521_gej_double`, and `p521_gej_add_ge` emit 16-byte `movdqa %xmm, -0x50(%rbp)` covering `-0x50..-0x41(%rbp)`, which overlaps `-0x48(%rbp)` too.
