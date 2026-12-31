# Evidence: x86-64 Secret Stack Spills in `p521_scalar_mul` (`libsecp521r1`)

## Environment & Pinned Source
- **Repository:** `rbitcoin-org/libsecp521r1` at commit `5576d1da62415864b2046e0e208ad63f89d95258` (`PIN-EXT-ext-libsecp521r1`)
- **Architecture:** `x86_64-linux-gnu`
- **Compilers used (read-only static compilation `-c` / `-shared -flto` + `objdump -dr`; no upstream binaries executed):**
  - `gcc (Ubuntu 13.3.0-6ubuntu2~24.04.1) 13.3.0`
  - `Ubuntu clang version 18.1.3 (1ubuntu1)`
- **Pinned files & independently verified `git hash-object` blob SHAs:**
  - `p521/src/scalar_impl.h` (`8278df4baf268279963cdadd4825db7f699ccb2d`, lines `288-332`, `p521_scalar_mul`; helpers `p521_u64_subb`, `p521_sc_gte_n`, and `p521_sc_csub_n` at lines `60-102`)
  - `p521/src/p521_impl.h` (`96863a2cd061c76388cd4fe181b1edc6cbefa648`, lines `710-726`, `secp521r1_ec_seckey_tweak_mul`)
  - `p521/src/eckey_impl.h` (`ffa2d7c46d333bc5c2ac4d9864092369fae28f3c`, lines `124-128`, `p521_eckey_privkey_tweak_mul`)
  - `p521/README.md` (`7a31248104e815790ffd60f8a6753c8530e94a42`, lines `74-75`, explicit stack scrubbing claim)
  - `p521/src/modules/schnorrsig/main_impl.h` (`1388b9f9aba2f0ae14d5b561a090cee6b1fba50e`, lines `66-78`, `secp521r1_schnorrsig_sign` self-verify overwrite comparison)

### Pinned Target Function (`p521/src/scalar_impl.h:288-332`)
```c
static void p521_scalar_mul(p521_scalar *r, const p521_scalar *a, const p521_scalar *b) {
    uint64_t prod[18];
    uint64_t h0[9], m1[14], h1[5], m2[10];
    int i, ge;
    P521_SCALAR_VERIFY(a);
    P521_SCALAR_VERIFY(b);

    memset(prod, 0, sizeof(prod));
    p521_mul_acc(prod, 18, a->d, 9, b->d, 9);
    ...
    p521_mul_acc(m2, 10, h1, 5, p521_sc_nc, 5);
    VERIFY_CHECK(m2[9] == 0);

    ge = p521_sc_gte_n(m2);
    p521_sc_csub_n(r->d, m2, ge);

    secp256k1_memclear_explicit(prod, sizeof(prod));
    secp256k1_memclear_explicit(h0, sizeof(h0));
    secp256k1_memclear_explicit(m1, sizeof(m1));
    secp256k1_memclear_explicit(h1, sizeof(h1));
    secp256k1_memclear_explicit(m2, sizeof(m2));
    P521_SCALAR_VERIFY(r);
}
```

## Independent Pure-Python P-521 Scalar Reduction Verification
Using P-521 group order `n = 0x01fffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffa51868783bf2f966b7fcc0148f709a5d03bb5c9b8899c47aebb6fb71e91386409` (`p521_sc_n[5..7] = 0xffffffffffffffff`, `p521_sc_n[8] = 0x1ff`):
```python
N = 0x01fffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffa51868783bf2f966b7fcc0148f709a5d03bb5c9b8899c47aebb6fb71e91386409
NC = (1 << 521) - N
n_limbs = [(N >> (64 * i)) & ((1 << 64) - 1) for i in range(9)]

for w, label in [(0, "Key A"), (1, "Key B")]:
    s = bytearray(66); t = bytearray(66)
    s[0] = 0x01; s[1] = 0x23 if w else 0x47
    t[0] = 0x01; t[1] = 0x91 if w else 0x83
    for i in range(2, 66):
        s[i] = ((i * (71 if w else 37) + (0x1D if w else 0x5B)) ^ 0xA3) & 0xFF
        t[i] = ((i * (43 if w else 53) + (0x8F if w else 0x29)) ^ 0x6D) & 0xFF
    a = int.from_bytes(s, "big") % N
    b = int.from_bytes(t, "big") % N
    b_d = [(b >> (64 * i)) & ((1 << 64) - 1) for i in range(9)]
    prod = a * b
    m1 = (prod & ((1 << 521) - 1)) + (prod >> 521) * NC
    m2 = (m1 & ((1 << 521) - 1)) + (m1 >> 521) * NC
    ge = 1 if m2 >= N else 0
    out = m2 - N if ge else m2
    m2_d = [(m2 >> (64 * i)) & ((1 << 64) - 1) for i in range(9)]
    out_d = [(out >> (64 * i)) & ((1 << 64) - 1) for i in range(9)]
    diff_d, borrows, borrow = [], [], 0
    for i in range(9):
        val = m2_d[i] - n_limbs[i] - borrow
        diff_d.append((val + (1 << 64)) & ((1 << 64) - 1) if val < 0 else val)
        borrow = 1 if val < 0 else 0
        borrows.append(borrow)
    print(f"{label}: ge={ge} b->d[4]=0x{b_d[4]:016x} borrow[3]={borrows[3]}")
    print("  out[3..8]:   ", [f"0x{out_d[i]:016x}" for i in range(3, 9)])
    print("  (m2-n)[3..8]:", [f"0x{diff_d[i]:016x}" for i in range(3, 9)])
```

### Observed Pure-Python Output
```text
Key A: ge=0 b->d[4]=0xe6ad984732f9a493 borrow[3]=0
  out[3..8]:    ['0x5c2f9310a5e86d2d', '0xffd476e05642f936', '0x550445fae8fb94c8', '0xc046e5587b35c658', '0xd067a53cac6cdbb7', '0x0000000000000105']
  (m2-n)[3..8]: ['0x0aa90b8ce6b8d6c1', '0xffd476e05642f93c', '0x550445fae8fb94c8', '0xc046e5587b35c658', '0xd067a53cac6cdbb7', '0xffffffffffffff05']
Key B: ge=0 b->d[4]=0x80752e03f4a98277 borrow[3]=1
  out[3..8]:    ['0x12143a371a1d9ac3', '0x8f749c218726fed9', '0x023b668cd9d643d1', '0xad067f536de32f8f', '0x3d526bdc1899a5e6', '0x0000000000000121']
  (m2-n)[3..8]: ['0xc08db2b35aee0458', '0x8f749c218726fede', '0x023b668cd9d643d1', '0xad067f536de32f8f', '0x3d526bdc1899a5e6', '0xffffffffffffff21']
```
Notice that `(m2 - n)[5..7]` equals `out[5..7]` (192 bits) verbatim, `(m2 - n)[8] & 0x1ff` equals `out[8]` (9 bits) verbatim, and knowing `borrow[3]` (`0` or `-1` at `0x48(%rsp)`) reconstructs `out[4]` exactly (`out[4] = (m2 - n)[4] - 6 + borrow[3]`).

## Read-Only Static Compilation & Disassembly Commands
Assuming `$REPO` contains the pinned checkout of `rbitcoin-org/libsecp521r1` at `5576d1da62415864b2046e0e208ad63f89d95258` and `$BUILD` is a scratch directory:
```sh
INC="-I$REPO/p521/include -I$REPO/p521/src -I$REPO/src"
MODS="-DECMULT_WINDOW_SIZE=13 -DENABLE_MODULE_EXTRAKEYS -DENABLE_MODULE_HD -DENABLE_MODULE_SCHNORRSIG -DENABLE_MODULE_SILENTPAYMENTS"
WARN="-std=c89 -pedantic -Wno-long-long -Wno-unused-function"

for cfg in \
  "gcc_O3_int128:gcc:-O3" \
  "gcc_O2_int128:gcc:-O2" \
  "gcc_Os_int128:gcc:-Os" \
  "gcc_O3_int64:gcc:-O3 -DUSE_FORCE_WIDEMUL_INT64" \
  "gcc_O2_int64:gcc:-O2 -DUSE_FORCE_WIDEMUL_INT64" \
  "gcc_Os_int64:gcc:-Os -DUSE_FORCE_WIDEMUL_INT64" \
  "clang18_O2_int128:clang-18:-O2" \
  "clang18_O3_int128:clang-18:-O3" \
  "clang18_Os_int128:clang-18:-Os" \
  "clang18_O2_int64:clang-18:-O2 -DUSE_FORCE_WIDEMUL_INT64" \
  "clang18_O3_int64:clang-18:-O3 -DUSE_FORCE_WIDEMUL_INT64" \
  "clang18_Os_int64:clang-18:-Os -DUSE_FORCE_WIDEMUL_INT64"
do
  IFS=':' read -r name cc flags <<< "$cfg"
  $cc $flags $WARN $MODS $INC -c "$REPO/p521/src/secp521r1.c" -o "$BUILD/${name}.o"
  objdump -dr --disassemble=p521_scalar_mul "$BUILD/${name}.o" > "$BUILD/${name}.asm"
done

# GCC -O3 -flto (static shared-object codegen, never executed):
gcc -O3 -flto -fPIC $WARN $MODS $INC -c "$REPO/p521/src/secp521r1.c" -o "$BUILD/gcc_O3_lto.o"
gcc -O3 -flto -fPIC $WARN $MODS $INC -c "$REPO/p521/src/precomputed_ecmult.c" -o "$BUILD/pre_e_lto.o"
gcc -O3 -flto -fPIC $WARN $MODS $INC -c "$REPO/p521/src/precomputed_ecmult_gen.c" -o "$BUILD/pre_eg_lto.o"
gcc -O3 -flto -shared "$BUILD/gcc_O3_lto.o" "$BUILD/pre_e_lto.o" "$BUILD/pre_eg_lto.o" -o "$BUILD/lib_gcc_O3_lto.so"
objdump -d --disassemble=p521_scalar_mul.lto_priv.0 "$BUILD/lib_gcc_O3_lto.so" > "$BUILD/gcc_O3_lto.asm"
```

## Verbatim Disassembly of `p521_scalar_mul` (All Verified Spilling Families)

### 1. GCC 13.3 `-O3` (`9x58` / `INT128`, `sub $0x278, %rsp`) and `-O3 -flto`
- **Cleared stack region (`0x90(%rsp)..0x25f(%rsp)`):** `h1[5]` (`0x90..0xb7`), `h0[9]` (`0xc0..0x107`), `m2[10]` (`0x110..0x15f`), `m1[14]` (`0x160..0x1cf`, `rep stosq` `0xe` qwords from `0x50(%rsp)`), `prod[18]` (`0x1d0..0x25f`, `rep stosq` `0x12` qwords from `0x68(%rsp)`).
- **Unwiped spill slots (`0x00(%rsp)..0x4f(%rsp)`, strictly below `0x90(%rsp)`):** Inlined `p521_sc_gte_n` + `p521_sc_csub_n` (`scalar_impl.h:323-324`) spills five 128-bit `(diff, borrow_hi)` pairs for `(m2 - n)[3..7]`:
```asm
000000000000ce90 <p521_scalar_mul>:
    cea2: 48 81 ec 78 02 00 00          sub    $0x278,%rsp
    ...
    d87c: 48 89 4c 24 40                mov    %rcx,0x40(%rsp)        # (m2 - n)[3]           -> SURVIVES (64 bits)
    d886: 48 89 5c 24 48                mov    %rbx,0x48(%rsp)        # borrow mask limb 3    -> SURVIVES (0 or -1)
    d89f: 48 89 44 24 30                mov    %rax,0x30(%rsp)        # (m2 - n)[4]           -> SURVIVES (64 bits)
    d8b4: 48 89 54 24 38                mov    %rdx,0x38(%rsp)        # borrow mask limb 4    -> SURVIVES
    d8cd: 4c 89 54 24 20                mov    %r10,0x20(%rsp)        # (m2 - n)[5] (= out[5])-> SURVIVES (64 bits)
    d8d8: 4c 89 5c 24 28                mov    %r11,0x28(%rsp)        # borrow mask limb 5    -> SURVIVES
    d8f5: 4c 89 64 24 10                mov    %r12,0x10(%rsp)        # (m2 - n)[6] (= out[6])-> SURVIVES (64 bits)
    d900: 4c 89 6c 24 18                mov    %r13,0x18(%rsp)        # borrow mask limb 6    -> SURVIVES
    d91a: 4c 89 14 24                   mov    %r10,(%rsp)            # (m2 - n)[7] (= out[7])-> SURVIVES (64 bits)
    d92b: 4c 89 5c 24 08                mov    %r11,0x8(%rsp)         # borrow mask limb 7    -> SURVIVES
    ...
    da4c: f3 48 ab                      rep stos %rax,%es:(%rdi)      # clears prod[18] at 0x1d0..0x25f(%rsp)
    da5d: 48 c7 84 24 00 01 00 00 ...   movq   $0x0,0x100(%rsp)       # clears h0[9]    at 0xc0..0x107(%rsp)
    da69..da81:                         movaps %xmm0,0xc0..0xf0(%rsp)
    da93: f3 48 ab                      rep stos %rax,%es:(%rdi)      # clears m1[14]   at 0x160..0x1cf(%rsp)
    daa0..dab4:                         movaps %xmm0,0x90..0xa0(%rsp); movq $0x0,0xb0(%rsp)  # clears h1[5]
    dac1..dae1:                         movaps %xmm0,0x110..0x150(%rsp)                      # clears m2[10]
    dafc: 48 81 c4 78 02 00 00          add    $0x278,%rsp
    db0d: c3                            ret
```
Under `gcc -O3 -flto`, `p521_scalar_mul.lto_priv.0` emits the identical 10 unwiped stores (`76dc..777a`: `0x40`, `0x48`, `0x30`, `0x38`, `0x20`, `0x28`, `0x10`, `0x18`, `(%rsp)`, `0x8`) strictly below cleared `0x90..0x25f(%rsp)` (`78ac..7941`).

### 2. GCC 13.3 `-O3` (`21x25` / `INT64`, `-DUSE_FORCE_WIDEMUL_INT64`, `sub $0x258, %rsp`)
- **Cleared stack region (`0x70(%rsp)..0x23f(%rsp)`):** `h1[5]` (`0x70..0x97`), `h0[9]` (`0xa0..0xe7`), `m2[10]` (`0xf0..0x13f`), `m1[14]` (`0x140..0x1af`), `prod[18]` (`0x1b0..0x23f`).
- **Unwiped spill slots (`0x08..0x40(%rsp)`, strictly below `0x70(%rsp)`):** Inlined 32-bit `p521_u64_subb` (`scalar_impl.h:65-68`) spills low 32-bit halves of `(m2 - n)[3..7]` plus 9-bit `(m2 - n)[8]` (`5 * 32 + 9 = 169` secret bits):
```asm
    f539: 48 89 44 24 40                mov    %rax,0x40(%rsp)        # (m2 - n)[3] lo 32 bits
    f57f: 48 89 5c 24 38                mov    %rbx,0x38(%rsp)        # (m2 - n)[4] lo 32 bits
    f5b0: 48 89 4c 24 30                mov    %rcx,0x30(%rsp)        # (m2 - n)[5] lo 32 bits
    f5f8: 4c 89 6c 24 28                mov    %r13,0x28(%rsp)        # (m2 - n)[6] lo 32 bits
    f62f: 48 89 5c 24 18                mov    %rbx,0x18(%rsp)        # (m2 - n)[7] lo 32 bits
    f65c: 48 89 44 24 08                mov    %rax,0x8(%rsp)         # (m2 - n)[8] (9 bits)
    ...
    f6dd: 44 8b 44 24 40                mov    0x40(%rsp),%r8d        # reload (m2 - n)[3] lo32
    f6f6: 44 8b 44 24 38                mov    0x38(%rsp),%r8d        # reload (m2 - n)[4] lo32
    f717: 8b 7c 24 30                   mov    0x30(%rsp),%edi        # reload (m2 - n)[5] lo32
    f738: 8b 74 24 28                   mov    0x28(%rsp),%esi        # reload (m2 - n)[6] lo32
    f754: 8b 4c 24 18                   mov    0x18(%rsp),%ecx        # reload (m2 - n)[7] lo32
    f781: 8b 54 24 08                   mov    0x8(%rsp),%edx         # reload (m2 - n)[8]
    ...
    f794: f3 48 ab                      rep stos %rax,%es:(%rdi)      # clears prod[18] at 0x1b0..0x23f(%rsp)
    f7a5..f7c9:                         movq/movaps 0xa0..0xe7(%rsp)  # clears h0[9]
    f7db: f3 48 ab                      rep stos %rax,%es:(%rdi)      # clears m1[14]   at 0x140..0x1af(%rsp)
    f7e8..f7f9:                         movaps/movq 0x70..0x97(%rsp)  # clears h1[5]
    f806..f826:                         movaps 0xf0..0x13f(%rsp)      # clears m2[10]
    f841: 48 81 c4 58 02 00 00          add    $0x258,%rsp
    f852: c3                            ret
```

### 3. GCC 13.3 `-Os` (`21x25` / `INT64`, out-of-line `p521_sc_csub_n`)
`p521_scalar_mul` calls out-of-line `p521_sc_csub_n` (`833`, `sub $0x20, %rsp`), which passes `0x10(%rsp)` (`&diff`) to `p521_u64_subb` in its 9-iteration loop (`i = 0..8`) without clearing `0x10(%rsp)` before returning, leaving the final 9-bit limb `(m2 - n)[8]` on the stack:
```asm
0000000000000833 <p521_sc_csub_n>:
     84b: 48 83 ec 20                   sub    $0x20,%rsp
     ...
     883: 48 8d 7c 24 10                lea    0x10(%rsp),%rdi        # &diff (unwiped)
     890: e8 f2 fe ff ff                call   787 <p521_u64_subb>    # writes (m2 - n)[i]; final i=8 -> 9 bits
     895: 48 8b 54 24 10                mov    0x10(%rsp),%rdx
     ...
     8ca: 48 83 c4 20                   add    $0x20,%rsp
     8d6: c3                            ret
```

### 4. Clang 18.1.3 `-O2` (`9x58` / `INT128`, `sub $0x168, %rsp`)
- **Cleared arrays:** `m2[10]` (`-0x80..-0x31(%rsp)`, red zone), `prod[18]` (`-0x20..+0x6f(%rsp)`), `m1[14]` (`0x70..0xdf(%rsp)`), `h1[5]` (`0xe0..0x107(%rsp)`), `h0[9]` (`0x120..0x167(%rsp)`).
- **Unwiped 24-byte gap `0x108(%rsp)..0x11f(%rsp)`** between `h1[5]` and `h0[9]`: holds `r` (`0x108`), **`b->d[4]` (`0x110`, 64 raw secret bits)**, and `a` (`0x118`):
```asm
000000000000ee30 <p521_scalar_mul>:
    ee3a: 48 81 ec 68 01 00 00          sub    $0x168,%rsp
    ee41: 48 89 b4 24 18 01 00 00       mov    %rsi,0x118(%rsp)       # a pointer
    ee49: 48 89 bc 24 08 01 00 00       mov    %rdi,0x108(%rsp)       # r pointer
    ...
    ee80: 48 8b 42 20                   mov    0x20(%rdx),%rax        # load b->d[4]
    ee84: 48 89 84 24 10 01 00 00       mov    %rax,0x110(%rsp)       # SPILL raw 64-bit b->d[4] -> SURVIVES
    ...
    f645..f674:                         movdqa %xmm0,-0x20..0x60(%rsp)          # clears prod[18]
    f67f..f6a3:                         movdqa/movq  0x120..0x167(%rsp)         # clears h0[9]
    f6b7..f6ed:                         movdqa %xmm0,0x70..0xd0(%rsp)           # clears m1[14]
    f6f8..f70a:                         movdqa/movq  0xe0..0x107(%rsp)          # clears h1[5]
    f71e..f736:                         movdqa %xmm0,-0x80..-0x40(%rsp)         # clears m2[10]
    f741: 48 81 c4 68 01 00 00          add    $0x168,%rsp
```
By contrast, **`clang-18 -O3` (`INT128`)** keeps `b->d[4]` in `%rsi` (`100e0: mov 0x20(%rdx), %rsi`) and stores only the non-secret `r` pointer at `0x110(%rsp)` (`100a9: mov %rdi, 0x110(%rsp)`) and `volatile int vcond` (`0`/`1`) at `-0x24(%rsp)`.

## Caller Frame Preservation (`secp521r1_ec_seckey_tweak_mul` vs `secp521r1_schnorrsig_sign`)
- **`secp521r1_ec_seckey_tweak_mul`:** Disassembly in both `gcc_O3_int128.o` (`1ea06: call p521_scalar_mul` → `1ea91: call p521_scalar_get_b66`) and `clang18_O2_int128.o` (`7495: call p521_scalar_mul` → `7506: call p521_scalar_get_b66`) confirms that `p521_scalar_get_b66` is a leaf function with **zero** stack-frame allocation (`0` pushes, no `sub $..., %rsp`), followed only by inline `p521_scalar_clear` writes to `secp521r1_ec_seckey_tweak_mul`'s own frame — leaving `p521_scalar_mul`'s spilled slots intact upon API return.
- **`secp521r1_schnorrsig_sign` (`p521/src/modules/schnorrsig/main_impl.h:66-78`):** After `p521_scalar_mul(&s, &e, &sk)` (line 66), line 77 invokes `secp521r1_schnorrsig_verify`, whose own frame allocates `sub $0x258, %rsp` (GCC `-O3`) / `sub $0x218, %rsp` (Clang 18 `-O2`) plus downstream `p521_ecmult` calls, overwriting `p521_scalar_mul`'s stack frame before `secp521r1_schnorrsig_sign` returns.

## Complete 13-Configuration Static Verification Matrix

| Compiler | Backend | Flags | Unwiped `p521_scalar_mul` / `p521_sc_csub_n` Spill | Verdict |
|---|---|---|---|---|
| `gcc 13.3` | `9x58` (`INT128`) | **`-O3`** | **5 words = 320 bits `(m2-n)[3..7]`** + borrow mask (`0x00..0x48(%rsp)`) | **SPILLS** |
| `gcc 13.3` | `9x58` (`INT128`) | **`-O3 -flto`** | **5 words = 320 bits `(m2-n)[3..7]`** + borrow mask (`0x00..0x48(%rsp)`) | **SPILLS** |
| `gcc 13.3` | `21x25` (`INT64`) | **`-O3`** | **5 lo32 + limb 8 = 169 bits `(m2-n)[3..8]`** (`0x08..0x40(%rsp)`) | **SPILLS** |
| `gcc 13.3` | `21x25` (`INT64`) | `-Os` | **9 bits `(m2-n)[8]`** (`0x10(%rsp)` in `p521_sc_csub_n`) | Minor spill |
| `gcc 13.3` | `9x58` (`INT128`) | `-O2` | `0` secret limb words (only pointers at `(%rsp)` / `0x8(%rsp)`) | Clean control |
| `gcc 13.3` | `9x58` (`INT128`) | `-Os` | `0` secret limb words | Clean control |
| `gcc 13.3` | `21x25` (`INT64`) | `-O2` | `0` secret limb words | Clean control |
| `clang 18.1.3` | `9x58` (`INT128`) | **`-O2`** | **1 word = 64 raw bits `b->d[4]`** (`0x110(%rsp)`) | **SPILLS** |
| `clang 18.1.3` | `9x58` (`INT128`) | `-O3` | `0` secret limb words (`r` ptr at `0x110`, `vcond` at `-0x24`) | Clean control |
| `clang 18.1.3` | `9x58` (`INT128`) | `-Os` | `0` secret limb words | Clean control |
| `clang 18.1.3` | `21x25` (`INT64`) | `-O2` | `0` secret limb words | Clean control |
| `clang 18.1.3` | `21x25` (`INT64`) | `-O3` | `0` secret limb words | Clean control |
| `clang 18.1.3` | `21x25` (`INT64`) | `-Os` | `0` secret limb words | Clean control |
