# Evidence: x86-64 `clang-18 -O2` (`9x58`) Callee-Saved `%r13` Stack Spill of `s_prehalf.d[7]` Below `p521_ecmult_const`

## Environment & Pinned Target
- **Repository:** `rbitcoin-org/libsecp521r1` at commit `5576d1da62415864b2046e0e208ad63f89d95258` (`PIN-EXT-ext-libsecp521r1`)
- **Methodology:** Strictly static object compilation (`-c`) + `objdump -dr` inspection of unmodified pinned `p521/src/secp521r1.c` plus pure-Python Hamburg offset arithmetic (zero upstream binaries executed).
- **Pinned files & independently verified `git hash-object` blob SHAs (100% in-manifest):**
  - `p521/src/p521_impl.h` (`96863a2cd061c76388cd4fe181b1edc6cbefa648`, lines `728-749`: `secp521r1_ec_pubkey_tweak_mul`)
  - `p521/src/eckey_impl.h` (`ffa2d7c46d333bc5c2ac4d9864092369fae28f3c`, lines `130-139`: `p521_eckey_pubkey_tweak_mul`)
  - `p521/src/ecmult_const_impl.h` (`9873ecf5e63834a4207bb501beac3e371c8aac2c`, lines `60-124`: `p521_ecmult_const`)
  - `p521/src/group_impl.h` (`e4879a33d4acb762f2fd5531d3a1b34d925a21b7`, lines `500-504`: `p521_gej_double`)
  - `p521/src/scalar_impl.h` (`8278df4baf268279963cdadd4825db7f699ccb2d`, lines `568-587`: `p521_scalar_half`)
  - `p521/src/secp521r1.c` (`6b26ba3e853d80ac7edbd0381e8336998f962657`)
  - `p521/README.md` (`7a31248104e815790ffd60f8a6753c8530e94a42`, lines `74-75`)
- **Primary compiler:** `Ubuntu clang version 18.1.3 (1ubuntu1)` (`Target: x86_64-pc-linux-gnu`)
- **Control compilers:** `gcc (Ubuntu 13.3.0-6ubuntu2~24.04.1) 13.3.0`, `clang version 22.1.8` (`zig cc 0.17.1`, `-target x86_64-linux-gnu`)

## Pure-Python Verification of Hamburg Offset `k_off = (2^525 - 1) mod n`
```python
n = 0x01fffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffa51868783bf2f966b7fcc0148f709a5d03bb5c9b8899c47aebb6fb71e91386409
k_off = ((1 << 525) - 1) % n
limbs = [(k_off >> (64 * i)) & ((1 << 64) - 1) for i in range(9)]
for i, v in enumerate(limbs):
    print(f"k_off.d[{i}] = 0x{v:016x}")

def make_k(case):
    b = bytearray(66)
    if case == "K1":
        b[0] = 0x00; b[1] = 0x8B
        for i in range(2, 66): b[i] = ((i * 29 + 0x11) ^ 0x3C) & 0xFF
        b[18] = 0x01; b[26] = 0x01; b[34] = 0x01
    elif case == "K2":
        b[0] = 0x00; b[1] = 0x47
        for i in range(2, 66): b[i] = ((i * 61 + 0x77) ^ 0xA9) & 0xFF
    elif case == "K3":
        b[0] = 0x00; b[1] = 0x22
        b[2:10] = bytes([0x12,0x34,0x56,0x78,0x9A,0xBC,0xDE,0xF0])
        for i in range(10, 66): b[i] = 0xFF
        b[65] = 0xE1
    return bytes(b)

for name in ("K1", "K2", "K3"):
    q = int.from_bytes(make_k(name), "big")
    d7 = (q >> (64 * 7)) & ((1 << 64) - 1)
    sp7 = (((q + k_off) % n) >> (64 * 7)) & ((1 << 64) - 1)
    print(f"{name}: valid={0 < q < n}, d[7]=0x{d7:016x}, s_prehalf.d[7]=0x{sp7:016x} (delta={sp7 - d7})")
print(f"k_off bit_length={k_off.bit_length()}, k_off/2^448={k_off/(1<<448):.6e}, k_off/n={k_off/n:.6e}")
```

### Pure-Python Output
```text
k_off.d[0] = 0x49048e16ec79bf6f
k_off.d[1] = 0x44a36477663b8514
k_off.d[2] = 0x033feb708f65a2fc
k_off.d[3] = 0xe79787c40d069948
k_off.d[4] = 0x000000000000005a
k_off.d[5] = 0x0000000000000000
k_off.d[6] = 0x0000000000000000
k_off.d[7] = 0x0000000000000000
k_off.d[8] = 0x0000000000000000
K1: valid=True, d[7]=0x7754b99e83e0c52a, s_prehalf.d[7]=0x7754b99e83e0c52a (delta=0)
K2: valid=True, d[7]=0x5887c2014c8bf635, s_prehalf.d[7]=0x5887c2014c8bf635 (delta=0)
K3: valid=True, d[7]=0x123456789abcdef0, s_prehalf.d[7]=0x123456789abcdef1 (delta=1)
k_off bit_length=263, k_off/2^448=1.448195e-56, k_off/n=1.533336e-78
```

## Static Object Compilation Commands (`-c` Only, Zero Upstream Binary Execution)
Assuming `$REPO` contains the pinned files of `rbitcoin-org/libsecp521r1` at `5576d1da62415864b2046e0e208ad63f89d95258`:
```sh
INC="-I$REPO/p521/include -I$REPO/p521/src -I$REPO/src"
WARN="-std=c89 -pedantic -Wall -Wextra -Wno-long-long -Wno-unused-function -Wno-overlength-strings"
MODS="-DECMULT_WINDOW_SIZE=13 -DENABLE_MODULE_EXTRAKEYS -DENABLE_MODULE_HD -DENABLE_MODULE_SCHNORRSIG -DENABLE_MODULE_SILENTPAYMENTS"

# Affected builds & failed mitigations
clang-18 -O2 $WARN $MODS $INC -c "$REPO/p521/src/secp521r1.c" -o c18_O2_i128.o
clang-18 -O2 -mgeneral-regs-only $WARN $MODS $INC -c "$REPO/p521/src/secp521r1.c" -o c18_O2_i128_genregs.o
clang-18 -O2 -fzero-call-used-regs=all $WARN $MODS $INC -c "$REPO/p521/src/secp521r1.c" -o c18_O2_i128_zeroregs.o
clang-18 -O3 $WARN $MODS $INC -c "$REPO/p521/src/secp521r1.c" -o c18_O3_i128.o

# Clean controls
clang-18 -O1 $WARN $MODS $INC -c "$REPO/p521/src/secp521r1.c" -o c18_O1_i128.o
clang-18 -Os $WARN $MODS $INC -c "$REPO/p521/src/secp521r1.c" -o c18_Os_i128.o
clang-18 -O2 $WARN -DECMULT_WINDOW_SIZE=13 -DENABLE_MODULE_EXTRAKEYS $INC -c "$REPO/p521/src/secp521r1.c" -o c18_O2_i128_extrakeys.o
clang-18 -O2 -DUSE_FORCE_WIDEMUL_INT64 $WARN $MODS $INC -c "$REPO/p521/src/secp521r1.c" -o c18_O2_i64.o
gcc -O2 $WARN $MODS $INC -c "$REPO/p521/src/secp521r1.c" -o gcc_O2_i128.o
gcc -O3 $WARN $MODS $INC -c "$REPO/p521/src/secp521r1.c" -o gcc_O3_i128.o
gcc -Os $WARN $MODS $INC -c "$REPO/p521/src/secp521r1.c" -o gcc_Os_i128.o
zig cc -target x86_64-linux-gnu -O2 $WARN $MODS $INC -c "$REPO/p521/src/secp521r1.c" -o c22_O2_i128_gnu.o
```

## Verbatim `objdump -dr` Disassembly (`c18_O2_i128.o`: `clang-18 -O2`, `9x58`)

### 1. `secp521r1_ec_pubkey_tweak_mul` (prologue, `p521_ecmult_const` call, and trailing calls)
Frame: `6` callee-saved pushes (`48 B`) + `sub $0x268, %rsp` (`616 B`) = `664 B` (`672 B` including `call` return address).
```asm
00000000000075a0 <secp521r1_ec_pubkey_tweak_mul>:
    75a0: 55                            push   %rbp
    75a1: 41 57                         push   %r15
    75a3: 41 56                         push   %r14
    75a5: 41 55                         push   %r13
    75a7: 41 54                         push   %r12
    75a9: 53                            push   %rbx
    75aa: 48 81 ec 68 02 00 00          sub    $0x268,%rsp
    ...
    770e: e8 1d 9b 01 00                call   21230 <p521_ecmult_const>
    772f: e8 2c a2 01 00                call   21960 <p521_fe_impl_inv>
    7742: e8 f9 46 01 00                call   1be40 <p521_fe_impl_sqr>
    7758: e8 e3 4c 01 00                call   1c440 <p521_fe_impl_mul>
    7766: e8 d5 4c 01 00                call   1c440 <p521_fe_impl_mul>
    7779: e8 c2 4c 01 00                call   1c440 <p521_fe_impl_mul>
    78ce: e8 6d 1c 01 00                call   19540 <p521_ge_to_bytes>
```

### 2. `p521_ecmult_const` (`mov 0x48(%rsp), %r13` at `+0x345` → 105-group loop → explicit clears)
Frame: `6` callee-saved pushes (`48 B`) + `sub $0x10d8, %rsp` (`4312 B`) = `4360 B` (`4368 B` including callee `call` return address).
```asm
0000000000021230 <p521_ecmult_const>:
   21230: 55                            push   %rbp
   21231: 41 57                         push   %r15
   21233: 41 56                         push   %r14
   21235: 41 55                         push   %r13
   21237: 41 54                         push   %r12
   21239: 53                            push   %rbx
   2123a: 48 81 ec d8 10 00 00          sub    $0x10d8,%rsp
   ...
   # p521_scalar_add(&s, q, &k_off); s is at 0x10(%rsp)..0x57(%rsp), so s.d[7] is at 0x48(%rsp)
   214d7: e8 34 bc fe ff                call   d110 <p521_scalar_add>
   ...
   # Inlined p521_scalar_half(&s, &s): loads s_prehalf.d[7] into callee-saved %r13 (+0x345)!
   21575: 4c 8b 6c 24 48                mov    0x48(%rsp),%r13
   2157a: 4d 89 ef                      mov    %r13,%r15
   ...
   2159c: 4d 11 ea                      adc    %r13,%r10
   # %r13 is NEVER written again anywhere before pop %r13 at 21955!
   ...
   # 105-group loop: every callee pushes %r13 at entry_rsp - 5072
   21709: e8 b2 07 00 00                call   21ec0 <p521_ecmult_const_table_get>
   21717: e8 44 23 ff ff                call   13a60 <p521_gej_add_ge>
   2171c: ff cd                         dec    %ebp
   2171e: 41 83 c4 fb                   add    $0xfffffffb,%r12d
   21722: 41 83 fc fb                   cmp    $0xfffffffb,%r12d
   21726: 74 69                         je     21791 <p521_ecmult_const+0x561>
   2172e: e8 cd ed ff ff                call   20500 <p521_gej_double>
   21739: e8 c2 ed ff ff                call   20500 <p521_gej_double>
   21744: e8 b7 ed ff ff                call   20500 <p521_gej_double>
   2174f: e8 ac ed ff ff                call   20500 <p521_gej_double>
   2175a: e8 a1 ed ff ff                call   20500 <p521_gej_double>
   ...
   # Explicit clears wipe s (0x10..0x57), k_off (0x100..0x147), pre (0x2d0, 0x980), zr (0xc50, 0x480)
   21791: 0f 57 c0                      xorps  %xmm0,%xmm0
   21794: 0f 29 44 24 40                movaps %xmm0,0x40(%rsp)
   21799: 0f 29 44 24 30                movaps %xmm0,0x30(%rsp)
   2179e: 0f 29 44 24 20                movaps %xmm0,0x20(%rsp)
   217a3: 0f 29 44 24 10                movaps %xmm0,0x10(%rsp)
   217a8: 48 c7 44 24 50 00 00 00 00    movq   $0x0,0x50(%rsp)
   ...
   2192f: e8 00 00 00 00                call   21934 <p521_ecmult_const+0x704>   # R_X86_64_PLT32 memset (pre)
   ...
   21946: e8 00 00 00 00                call   2194b <p521_ecmult_const+0x71b>   # R_X86_64_PLT32 memset (zr)
   2194b: 48 81 c4 d8 10 00 00          add    $0x10d8,%rsp
   21952..2195b: pop %rbx; pop %r12; pop %r13; pop %r14; pop %r15; pop %rbp; ret
```

### 3. Identical 6-Register Prologues of All Three Loop Callees
Each pushes `%r13` as the 4th qword (`32 B` below the `call` return address = `entry_rsp - 5072`):
```asm
0000000000020500 <p521_gej_double>:
   20500: 55                            push   %rbp      # entry_rsp - 5048
   20501: 41 57                         push   %r15      # entry_rsp - 5056
   20503: 41 56                         push   %r14      # entry_rsp - 5064
   20505: 41 55                         push   %r13      # entry_rsp - 5072 <-- STAMPS s_prehalf.d[7]!
   20507: 41 54                         push   %r12      # entry_rsp - 5080
   20509: 53                            push   %rbx      # entry_rsp - 5088
   2050a: 48 81 ec 28 02 00 00          sub    $0x228,%rsp
```
(`p521_ecmult_const_table_get` at `21ec0` and `p521_gej_add_ge` at `13a60` emit the exact same six `push` instructions in identical order.)

### 4. Static Trailing-Call Stack-Depth Proof (`secp521r1_ec_pubkey_tweak_mul`)
After `p521_ecmult_const` returns to `secp521r1_ec_pubkey_tweak_mul` (`%rsp = entry_rsp - 664`), every trailing call stays `> 3.5 KB` above `entry_rsp - 5072`:
- `p521_fe_impl_inv` (`21960`): `6` pushes (`48 B`) + `sub $0x98` (`152 B`) + `call p521_modinv64` (`8 B`) = `208 B`
  - `p521_modinv64` (`20dd0`): `6` pushes (`48 B`) + `sub $0x1a8` (`424 B`) + `call` (`8 B`) = `480 B`
  - Leaf `p521_modinv64_update_de_62` (`1ef40`) / `p521_modinv64_normalize_62` (`1f140`): `6` pushes (`48 B`) + `<= 128 B` red zone = `176 B`
  - **Max total depth:** `672 + 208 + 480 + 176 = 1536 B` below `entry_rsp` (leaves `3536 B` untouched above `entry_rsp - 5072`).
- `p521_fe_impl_sqr` (`1be40`): `48 + 0x40 + 128 = 240 B` (`<= 912 B`).
- `p521_fe_impl_mul` (`1c440`): `48 + 0xc0 + 128 = 368 B` (`<= 1040 B`).
- `p521_ge_to_bytes` (`19540`) → `p521_fe_impl_get_bytes` (`1d0b0`): `48 + 0xd8 + 8 + (8 + 128) = 408 B` (`<= 1080 B`).

### 5. Mitigations, `-O3`, and Clean Controls (`objdump -dr`)
- **`-mgeneral-regs-only` (`c18_O2_i128_genregs.o`):** `secp521r1_ec_pubkey_tweak_mul` shrinks `16 B` (`sub $0x268` → `sub $0x258`) and `p521_ecmult_const` shrinks `32 B` (`sub $0x10d8` → `sub $0x10b8`), while still executing `20b15: mov 0x48(%rsp), %r13` and leaving `%r13` untouched across all `p521_gej_double` calls → leaks at `entry_rsp - 5024` (`48 B` shallower).
- **`-fzero-call-used-regs=all` (`c18_O2_i128_zeroregs.o`):** Identical `sub $0x10d8` frame, executes `25075: mov 0x48(%rsp), %r13` and leaves `%r13` untouched across all `p521_gej_double` calls → leaks at `entry_rsp - 5072`.
- **`clang-18 -O3` (`c18_O3_i128.o`):** Identical frames (`sub $0x268` + `sub $0x10d8`); instead of pre-halving `s_prehalf.d[7]`, inlined `p521_scalar_half` computes halved `s_posthalf.d[0]` in `%r13` (`26a6e: shrd $0x1, %rbp, %r13; 26a78: mov %r13, 0x10(%rsp)`) and never rewrites `%r13` before `26e25: pop %r13`, so the same 6-push callees stamp `s_posthalf.d[0]` at `entry_rsp - 5072`.
- **Clean controls:**
  - `clang-18 -O1` (`c18_O1_i128.o`): `%r13` holds stack address `lea 0x318(%rsp), %r13`.
  - `clang-18 -Os` (`c18_Os_i128.o`): `p521_scalar_half` stays out-of-line (`call f310`); `%r13` holds `%rsp`.
  - `clang-18 -O2` `EXTRAKEYS`-only (`c18_O2_i128_extrakeys.o`): `p521_ecmult_const` is inlined into `secp521r1_ec_pubkey_tweak_mul`, which executes `7d4b: mov $0x67, %r13d` right before the loop.
  - `clang-18` `21x25` (`c18_O2_i64.o`): `p521_scalar_half` stays out-of-line (`call 28d00`).
  - `gcc-13 -O2/-O3/-Os` (`gcc_O2_i128.o`, etc.): `p521_ecmult_const.part.0` keeps `p521_scalar_half` out-of-line.
  - `clang-22` (`c22_O2_i128_gnu.o`): `p521_ecmult_const` overwrites `%r13d` with `2132c: mov $0x203, %r13d` before the loop.
