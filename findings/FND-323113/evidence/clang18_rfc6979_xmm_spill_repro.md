# Evidence: x86-64 `clang-18` SSE2 XMM Stack Spill of RFC 6979 Nonce Bytes `T[49..64]` in `p521_nonce_function_rfc6979`

## Environment & Pinned Target
- **Repository:** `rbitcoin-org/libsecp521r1` at commit `5576d1da62415864b2046e0e208ad63f89d95258` (`PIN-EXT-ext-libsecp521r1`)
- **Pinned files & independently verified `git hash-object` blob SHAs:**
  - `p521/src/p521_impl.h` (`96863a2cd061c76388cd4fe181b1edc6cbefa648`, lines `475-514`: `p521_nonce_function_rfc6979`; lines `516-517`: `secp521r1_nonce_function_rfc6979` and `secp521r1_nonce_function_default`)
  - `p521/include/secp521r1.h` (`af846ba67a23e32a20e0dd7029c91af005a806dd`, lines `258-260`)
  - `p521/README.md` (`7a31248104e815790ffd60f8a6753c8530e94a42`, lines `74-75`)
- **Compilers used (static `-c` compilation + `objdump -dr`; no upstream binaries executed):**
  - `Ubuntu clang version 18.1.3 (1ubuntu1)` (`Target: x86_64-pc-linux-gnu`)
  - `gcc (Ubuntu 13.3.0-6ubuntu2~24.04.1) 13.3.0` (`Target: x86_64-linux-gnu`)

## Pinned Source (`p521/src/p521_impl.h:475-517`)
```c
static int p521_nonce_function_rfc6979(unsigned char *nonce66, const unsigned char *msg64, const unsigned char *key66, const unsigned char *algo16, void *data, unsigned int counter) {
    unsigned char keydata[66 + 66 + 32 + 16];
    unsigned char T[128];
    p521_rfc6979_hmac_sha512 rng;
    size_t keylen = 132;
    unsigned int i;

    /* int2octets(x) || bits2octets(h1) = key66 || 0x00 0x00 || msg64 */
    memcpy(keydata, key66, 66);
    keydata[66] = 0;
    keydata[67] = 0;
    memcpy(keydata + 68, msg64, 64);
    if (data != NULL) {
        memcpy(keydata + keylen, data, 32);
        keylen += 32;
    }
    if (algo16 != NULL) {
        memcpy(keydata + keylen, algo16, 16);
        keylen += 16;
    }

    p521_rfc6979_hmac_sha512_initialize(&rng, keydata, keylen);
    for (i = 0; ; i++) {
        p521_rfc6979_hmac_sha512_generate(&rng, T, sizeof(T));
        if (i == counter) {
            break;
        }
    }
    p521_rfc6979_hmac_sha512_finalize(&rng);

    /* bits2int(T): take leftmost 521 bits of 1024-bit T -> 66-byte big-endian nonce66. */
    nonce66[0] = (unsigned char)(T[0] >> 7);
    for (i = 1; i < 66; i++) {
        nonce66[i] = (unsigned char)(((T[i - 1] & 0x7fU) << 1) | (T[i] >> 7));
    }

    secp256k1_memclear_explicit(keydata, sizeof(keydata));
    secp256k1_memclear_explicit(T, sizeof(T));
    return 1;
}

const secp521r1_nonce_function secp521r1_nonce_function_rfc6979 = p521_nonce_function_rfc6979;
const secp521r1_nonce_function secp521r1_nonce_function_default = p521_nonce_function_rfc6979;
```

## Read-Only Static Compilation & Disassembly Commands
Assuming `$REPO` contains the commit-pinned checkout of `rbitcoin-org/libsecp521r1` at `5576d1da62415864b2046e0e208ad63f89d95258` and `$BUILD` is a scratch directory:
```sh
INC="-I$REPO/p521/include -I$REPO/p521/src -I$REPO/src"
WARN="-Wno-long-long -Wno-unused-function -Wno-overlength-strings"

for cfg in \
  "clang18_O2_9x58:-O2" \
  "clang18_O3_9x58:-O3" \
  "clang18_O2_21x25:-O2 -DUSE_FORCE_WIDEMUL_INT64" \
  "clang18_O3_21x25:-O3 -DUSE_FORCE_WIDEMUL_INT64" \
  "clang18_O2_mods:-O2 -DECMULT_WINDOW_SIZE=13 -DENABLE_MODULE_EXTRAKEYS -DENABLE_MODULE_HD -DENABLE_MODULE_SCHNORRSIG -DENABLE_MODULE_SILENTPAYMENTS" \
  "clang18_Os_9x58:-Os" \
  "clang18_O2_genregs:-O2 -mgeneral-regs-only" \
  "clang18_O2_novec:-O2 -fno-vectorize" \
  "clang18_O2_sse41:-O2 -msse4.1"
do
  name="${cfg%%:*}"
  flags="${cfg#*:}"
  clang-18 $flags $WARN $INC -c "$REPO/p521/src/secp521r1.c" -o "$BUILD/${name}.o"
  objdump -dr --disassemble=p521_nonce_function_rfc6979 "$BUILD/${name}.o" > "$BUILD/${name}.asm"
done

# GCC 13.3 controls:
gcc -O2 $WARN $INC -c "$REPO/p521/src/secp521r1.c" -o "$BUILD/gcc13_O2_9x58.o"
gcc -O3 $WARN $INC -c "$REPO/p521/src/secp521r1.c" -o "$BUILD/gcc13_O3_9x58.o"
objdump -dr --disassemble=p521_nonce_function_rfc6979 "$BUILD/gcc13_O2_9x58.o" > "$BUILD/gcc13_O2_9x58.asm"
objdump -dr --disassemble=p521_nonce_function_rfc6979 "$BUILD/gcc13_O3_9x58.o" > "$BUILD/gcc13_O3_9x58.asm"
```

## Independent Pure-Python RFC 6979 (`HMAC-SHA-512`) Verification
```python
import hmac, hashlib, struct

def rfc6979_p521_T(msg64: bytes, key66: bytes, counter: int = 0):
    keydata = key66 + b"\x00\x00" + msg64
    V = b"\x01" * 64
    K = b"\x00" * 64
    K = hmac.new(K, V + b"\x00" + keydata, hashlib.sha512).digest()
    V = hmac.new(K, V, hashlib.sha512).digest()
    K = hmac.new(K, V + b"\x01" + keydata, hashlib.sha512).digest()
    V = hmac.new(K, V, hashlib.sha512).digest()
    for i in range(counter + 1):
        if i > 0:
            K = hmac.new(K, V + b"\x00", hashlib.sha512).digest()
            V = hmac.new(K, V, hashlib.sha512).digest()
        V = hmac.new(K, V, hashlib.sha512).digest()
        t0 = V
        V = hmac.new(K, V, hashlib.sha512).digest()
        t1 = V
        T = t0 + t1
    nonce66 = bytearray(66)
    nonce66[0] = T[0] >> 7
    for i in range(1, 66):
        nonce66[i] = ((T[i - 1] & 0x7f) << 1) | (T[i] >> 7)
    return T, bytes(nonce66)

sec = []
for w in (0, 1):
    s = bytearray(66)
    s[0] = 0x01
    s[1] = 0x23 if w else 0x67
    for i in range(2, 66):
        s[i] = ((i * (71 if w else 37) + (0x1D if w else 0x5B)) ^ 0xA3) & 0xFF
    sec.append(bytes(s))

msg64 = sec[0][:64]
for label, k in [("Key A", sec[0]), ("Key B", sec[1])]:
    T, n66 = rfc6979_p521_T(msg64, k, 0)
    w0, w1 = struct.unpack("<QQ", T[49:65])
    k_int = int.from_bytes(n66, "big")
    t49_64_int = int.from_bytes(T[49:65], "big")
    assert ((k_int >> 1) & ((1 << 128) - 1)) == t49_64_int
    print(f"{label}: T[49..64]={T[49:65].hex()} le64=0x{w0:016x}, 0x{w1:016x} nonce66[50..65]={n66[50:66].hex()}")
```

### Observed Pure-Python Output
```text
Key A: T[49..64]=fb1f437b5a07f155f13073d25691e866 le64=0x55f1075a7b431ffb, 0x66e89156d27330f1 nonce66[50..65]=f63e86f6b40fe2abe260e7a4ad23d0cd
Key B: T[49..64]=5c951ae417ff2715e7137023f924610c le64=0x1527ff17e41a955c, 0x0c6124f9237013e7 nonce66[50..65]=b92a35c82ffe4e2bce26e047f248c218
```
Because `nonce66[0] = T[0] >> 7` and `nonce66[i] = ((T[i-1] & 0x7f) << 1) | (T[i] >> 7)` for `i = 1..65`, the 16 spilled bytes `T[49..64]` carry bits `1..128` of the 521-bit signing nonce `k` verbatim (`((k >> 1) & ((1 << 128) - 1)) == int.from_bytes(T[49:65], "big")`).

## Verbatim Disassembly (`objdump -dr --disassemble=p521_nonce_function_rfc6979`)

### 1. `clang-18 -O2` (`9x58`, `21x25`, and modular builds emit identical spill/clear offsets)
Frame: 6 callee-saved pushes (`48 B`) + `sub $0x418, %rsp` (`1048 B`) + caller return address (`8 B`) = `1104 B` (`0x450`).
Cleared stack slots:
- `rng`: `0x220(%rsp)..0x2a3(%rsp)` (`movaps %xmm0, 0x220(%rsp)` .. `movl $0x0, 0x2a0(%rsp)` at `4c53..4c66`)
- `keydata[180]`: `0x2c0(%rsp)..0x373(%rsp)` (`movaps %xmm0, 0x360(%rsp)..0x2c0(%rsp)` + `movl $0x0, 0x370(%rsp)` at `4d8a..4ded`)
- `T[128]`: `0x390(%rsp)..0x40f(%rsp)` (`movaps %xmm0, 0x400(%rsp)..0x390(%rsp)` at `4df5..4e35`)

Unwiped 16-byte gap: **`0x380(%rsp)..0x38f(%rsp)`** (`0x450 - 0x380 = 0xd0 = 208` bytes below the direct caller's `%rsp`, i.e., `rsp-208` and `rsp-200`).
```asm
0000000000002c50 <p521_nonce_function_rfc6979>:
    2c50: 55                            push   %rbp
    2c51: 41 57                         push   %r15
    2c53: 41 56                         push   %r14
    2c55: 41 55                         push   %r13
    2c57: 41 54                         push   %r12
    2c59: 53                            push   %rbx
    2c5a: 48 81 ec 18 04 00 00          sub    $0x418,%rsp
    ...
    4d32: f3 0f 6f 8c 24 c1 03 00 00    movdqu 0x3c1(%rsp),%xmm1   # load T[49..64] (0x390 + 49)
    ...
    4d62: f3 0f 7f 5a 31                movdqu %xmm3,0x31(%rdx)    # store nonce66[49..64]
    4d67: 66 0f 7f 8c 24 80 03 00 00    movdqa %xmm1,0x380(%rsp)   # SPILL ALL 16 BYTES T[49..64] -> UNWIPED GAP
    4d70: 0f b6 84 24 8f 03 00 00       movzbl 0x38f(%rsp),%eax    # extract lane 15 (T[64]) from spill
    4d78: 0f b6 8c 24 d1 03 00 00       movzbl 0x3d1(%rsp),%ecx    # load T[65] (0x390 + 65)
    4d80: 00 c0                         add    %al,%al             # (T[64] & 0x7f) << 1
    4d82: c0 e9 07                      shr    $0x7,%cl            # T[65] >> 7
    4d85: 08 c1                         or     %al,%cl
    4d87: 88 4a 41                      mov    %cl,0x41(%rdx)      # store nonce66[65]
    # secp256k1_memclear_explicit(keydata, 180): clears 0x2c0(%rsp)..0x373(%rsp)
    4d8a: 0f 29 84 24 60 03 00 00       movaps %xmm0,0x360(%rsp)
    ...
    4dda: 0f 29 84 24 c0 02 00 00       movaps %xmm0,0x2c0(%rsp)
    4de2: c7 84 24 70 03 00 00 00 00 00 00  movl $0x0,0x370(%rsp)
    # secp256k1_memclear_explicit(T, 128): clears 0x390(%rsp)..0x40f(%rsp) -- SKIPS 0x380..0x38f
    4df5: 0f 29 84 24 00 04 00 00       movaps %xmm0,0x400(%rsp)
    ...
    4e2d: 0f 29 84 24 90 03 00 00       movaps %xmm0,0x390(%rsp)
    4e3d: b8 01 00 00 00                mov    $0x1,%eax
    4e42: 48 81 c4 18 04 00 00          add    $0x418,%rsp
    4e49..4e53: pop %rbx..%rbp; ret
```

### 2. `clang-18 -O3` (`9x58` and `21x25` emit identical spill/clear offsets)
Frame: 6 callee-saved pushes (`48 B`) + `sub $0x408, %rsp` (`1032 B`) + caller return address (`8 B`) = `1088 B` (`0x440`).
Cleared stack slots:
- `rng`: `0x220(%rsp)..0x2a3(%rsp)` (`5726..5739`)
- `keydata[180]`: `0x2b0(%rsp)..0x363(%rsp)` (`585d..58c0`)
- `T[128]`: `0x370(%rsp)..0x3ef(%rsp)` (`58c8..5908`)

Unwiped 16-byte temporary: **`0x3f0(%rsp)..0x3ff(%rsp)`** (`0x440 - 0x3f0 = 0x50 = 80` bytes below the direct caller's `%rsp`, i.e., `rsp-80` and `rsp-72`).
```asm
0000000000003360 <p521_nonce_function_rfc6979>:
    3360: 55                            push   %rbp
    3361: 41 57                         push   %r15
    3363: 41 56                         push   %r14
    3365: 41 55                         push   %r13
    3367: 41 54                         push   %r12
    3369: 53                            push   %rbx
    336a: 48 81 ec 08 04 00 00          sub    $0x408,%rsp
    ...
    5805: f3 0f 6f 8c 24 a1 03 00 00    movdqu 0x3a1(%rsp),%xmm1   # load T[49..64] (0x370 + 49)
    ...
    5835: f3 0f 7f 5a 31                movdqu %xmm3,0x31(%rdx)    # store nonce66[49..64]
    583a: 66 0f 7f 8c 24 f0 03 00 00    movdqa %xmm1,0x3f0(%rsp)   # SPILL ALL 16 BYTES T[49..64] ABOVE T
    5843: 0f b6 84 24 ff 03 00 00       movzbl 0x3ff(%rsp),%eax    # extract lane 15 (T[64]) from spill
    584b: 0f b6 8c 24 b1 03 00 00       movzbl 0x3b1(%rsp),%ecx    # load T[65] (0x370 + 65)
    5853: 00 c0                         add    %al,%al
    5855: c0 e9 07                      shr    $0x7,%cl
    5858: 08 c1                         or     %al,%cl
    585a: 88 4a 41                      mov    %cl,0x41(%rdx)
    # secp256k1_memclear_explicit(keydata, 180): clears 0x2b0(%rsp)..0x363(%rsp)
    585d..58b5: movaps %xmm0, 0x350(%rsp)..0x2b0(%rsp); movl $0x0, 0x360(%rsp)
    # secp256k1_memclear_explicit(T, 128): clears 0x370(%rsp)..0x3ef(%rsp) -- SKIPS 0x3f0..0x3ff
    58c8..5900: movaps %xmm0, 0x3e0(%rsp)..0x370(%rsp)
    5910: b8 01 00 00 00                mov    $0x1,%eax
    5915: 48 81 c4 08 04 00 00          add    $0x408,%rsp
    591c..5926: pop %rbx..%rbp; ret
```

### 3. Clean Controls & `secp521r1_ecdsa_sign` Frame-Depth Overwrite
- **`clang-18 -Os`:** Keeps `for (i = 1; i < 66; i++)` as a scalar byte loop (`1bde: cmp $0x42, %rax; 1be2: jne 1bc3`) with zero XMM loads/stores of `T`.
- **`clang-18 -O2 -mgeneral-regs-only` & `-O2 -fno-vectorize`:** Keep scalar byte reads (`movzbl`) from `T` with zero XMM spill.
- **`clang-18 -O2 -msse4.1`:** Uses register-only `4d27: pextrb $0xf, %xmm1, %eax` — zero stack spill.
- **`gcc 13.3 -O2` / `-O3`:** No XMM spill of `T[49..64]` outside `T` (`-O3` reloads chunks directly from `T` at `0x290..0x2c1(%rsp)`).
- **`p521_ecmult_gen` inside `secp521r1_ecdsa_sign` (`clang-18 -O2`):**
  ```asm
  0000000000011460 <p521_ecmult_gen>:
     11460..11469: push %rbp, %r15, %r14, %r13, %r12, %rbx  # 48 B
     1146a: 48 81 ec f8 02 00 00       sub    $0x2f8,%rsp   # 760 B (total 808 B frame)
     11477: 0f 57 c0                   xorps  %xmm0,%xmm0
     1147a: 0f 29 84 24 10 01 00 00    movaps %xmm0,0x110(%rsp)
     11482: 0f 29 84 24 20 01 00 00    movaps %xmm0,0x120(%rsp)
  ```
  Because `p521_ecmult_gen` descends well past `rsp-208` (`-O2`) and `rsp-80` (`-O3`), the spilled slot is overwritten before `secp521r1_ecdsa_sign` returns.
