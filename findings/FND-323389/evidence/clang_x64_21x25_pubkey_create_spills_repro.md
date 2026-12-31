# Evidence: x86-64 `21x25` (`-DUSE_FORCE_WIDEMUL_INT64`) Clang 18/22 Raw Secret-Key Stack Spills in `secp521r1_ec_pubkey_create` and `secp521r1_keypair_create`

## Environment & Pinned Target
- **Repository:** `rbitcoin-org/libsecp521r1` at commit `5576d1da62415864b2046e0e208ad63f89d95258` (`PIN-EXT-ext-libsecp521r1`)
- **Pinned files & independently verified `git hash-object` blob SHAs:**
  - `p521/src/p521_impl.h` (`96863a2cd061c76388cd4fe181b1edc6cbefa648`, lines `600-628`: `secp521r1_ec_pubkey_create_helper`, `secp521r1_ec_pubkey_create`)
  - `p521/src/modules/extrakeys/main_impl.h` (`7816ab856a9da5ae98e15dbf68fcd644b8305c80`, lines `40-62`: `secp521r1_keypair_create`)
  - `p521/src/group_impl.h` (`e4879a33d4acb762f2fd5531d3a1b34d925a21b7`, lines `113-129`: `p521_ge_set_gej`)
  - `p521/src/field_21x25_impl.h` (`0ba766e7357c1d18aebd5e841677ca7de5f9924e`, lines `258-260`: `p521_fe_impl_sqr`; lines `369-378`: `p521_fe_impl_inv`)
  - `p521/src/modinv32_impl.h` (`c12dd1872493b669593e0f4769da8660484751cf`, lines `397-437`: `p521_modinv32`)
  - `p521/src/scalar_impl.h` (`8278df4baf268279963cdadd4825db7f699ccb2d`, lines `209-233`: `p521_scalar_set_b66`, `p521_scalar_set_b66_seckey`)
  - `p521/README.md` (`7a31248104e815790ffd60f8a6753c8530e94a42`, lines `74-75`)
- **Compilers used (read-only static compilation `-c` + `objdump -dr`; no upstream binaries executed):**
  - `Ubuntu clang version 18.1.3 (1ubuntu1)` (`Target: x86_64-pc-linux-gnu`)
  - `clang version 22.1.8` (via `zig cc` 0.17.1; portable `-target x86_64-linux-gnu`, `-mcpu=x86_64_v3`, and `-mcpu=native` on AVX2 host)
  - `gcc (Ubuntu 13.3.0-6ubuntu2~24.04.1) 13.3.0` (`Target: x86_64-linux-gnu`)

## Read-Only Static Compilation & Disassembly Commands
Assuming `$REPO` points to `rbitcoin-org/libsecp521r1` at `5576d1da62415864b2046e0e208ad63f89d95258`, `$ZIG` points to `zig` 0.17.1, and `$BUILD` is a scratch directory:
```sh
INC="-I$REPO/p521/include -I$REPO/p521/src -I$REPO/src"
WARN="-std=c89 -pedantic -Wall -Wextra -Wno-long-long -Wno-unused-function"
PIN_DEFS="-DECMULT_WINDOW_SIZE=13 -DENABLE_MODULE_EXTRAKEYS -DENABLE_MODULE_HD -DENABLE_MODULE_SCHNORRSIG -DENABLE_MODULE_SILENTPAYMENTS"

# Clang 18.1.3 & GCC 13.3.0 builds (12 configs):
for cfg in \
  "c18_21x25_O2:clang-18:-O2 -DUSE_FORCE_WIDEMUL_INT64" \
  "c18_21x25_O3:clang-18:-O3 -DUSE_FORCE_WIDEMUL_INT64" \
  "c18_21x25_O2_genregs:clang-18:-O2 -DUSE_FORCE_WIDEMUL_INT64 -mgeneral-regs-only" \
  "c18_21x25_O2_zcur:clang-18:-O2 -DUSE_FORCE_WIDEMUL_INT64 -fzero-call-used-regs=all" \
  "c18_21x25_O1:clang-18:-O1 -DUSE_FORCE_WIDEMUL_INT64" \
  "c18_21x25_Os:clang-18:-Os -DUSE_FORCE_WIDEMUL_INT64" \
  "gcc_21x25_O2:gcc:-O2 -DUSE_FORCE_WIDEMUL_INT64" \
  "gcc_21x25_O3:gcc:-O3 -DUSE_FORCE_WIDEMUL_INT64" \
  "c18_9x58_O2:clang-18:-O2" \
  "c18_9x58_O3:clang-18:-O3" \
  "gcc_9x58_O2:gcc:-O2" \
  "gcc_9x58_O3:gcc:-O3"
do
  IFS=':' read -r name cc flags <<< "$cfg"
  $cc $flags $WARN $PIN_DEFS $INC -c "$REPO/p521/src/secp521r1.c" -o "$BUILD/${name}.o"
done

# Clang 22.1.8 via zig cc 0.17.1 (8 configs):
for cfg in \
  "c22_port_21x25_O2:-target x86_64-linux-gnu -O2 -DUSE_FORCE_WIDEMUL_INT64" \
  "c22_port_21x25_O3:-target x86_64-linux-gnu -O3 -DUSE_FORCE_WIDEMUL_INT64" \
  "c22_port_21x25_Os:-target x86_64-linux-gnu -Os -DUSE_FORCE_WIDEMUL_INT64" \
  "c22_nat_21x25_O2:-target x86_64-linux-gnu -mcpu=native -O2 -DUSE_FORCE_WIDEMUL_INT64" \
  "c22_nat_21x25_O3:-target x86_64-linux-gnu -mcpu=native -O3 -DUSE_FORCE_WIDEMUL_INT64" \
  "c22_v3_21x25_O2:-target x86_64-linux-gnu -mcpu=x86_64_v3 -O2 -DUSE_FORCE_WIDEMUL_INT64" \
  "c22_port_9x58_O2:-target x86_64-linux-gnu -O2" \
  "c22_nat_9x58_O2:-target x86_64-linux-gnu -mcpu=native -O2"
do
  name="${cfg%%:*}"
  flags="${cfg#*:}"
  "$ZIG" cc $flags $WARN $PIN_DEFS $INC -c "$REPO/p521/src/secp521r1.c" -o "$BUILD/${name}.o"
done
```

## Independent Pure-Python P-521 Key-Limb Verification
Using P-521 group order `n = 0x01fffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffa51868783bf2f966b7fcc0148f709a5d03bb5c9b8899c47aebb6fb71e91386409`:
```python
N = 0x01fffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffffa51868783bf2f966b7fcc0148f709a5d03bb5c9b8899c47aebb6fb71e91386409

def b66_to_u64(b):
    w = [int.from_bytes(b[2 + 8 * (7 - i) : 2 + 8 * (7 - i) + 8], "big") for i in range(8)]
    w.append((b[0] << 8) | b[1])
    return w

k1 = bytearray(66); k1[0], k1[1] = 0x00, 0x8B
for i in range(2, 66): k1[i] = ((i * 29 + 0x11) ^ 0x3C) & 0xFF
k1[18] = k1[26] = k1[34] = 0x01

k2 = bytearray(66); k2[0], k2[1] = 0x00, 0x47
for i in range(2, 66): k2[i] = ((i * 61 + 0x77) ^ 0xA9) & 0xFF

kinv_hi = bytearray(66); kinv_hi[0], kinv_hi[1] = 0x03, 0xED
for i in range(2, 66): kinv_hi[i] = ((i * 43 + 0x25) ^ 0x6D) & 0xFF

kinv_mod = bytearray(66); kinv_mod[0] = 0x01
for i in range(1, 33): kinv_mod[i] = 0xFF
for i in range(33, 66): kinv_mod[i] = 0xFE

for name, b in [("K1", k1), ("K2", k2), ("KinvHi", kinv_hi), ("KinvMod", kinv_mod)]:
    val = int.from_bytes(b, "big")
    w = b66_to_u64(b)
    print(f"{name:8s}: valid={1 <= val < N} d[0]=0x{w[0]:016x} d[3]=0x{w[3]:016x} d[6]=0x{w[6]:016x} d[8]=0x{w[8]:04x}")
```
Observed output:
```text
K1      : valid=True  d[0]=0x9ffce1c62b086d52 d[3]=0x0134197e6340a58a d[6]=0x0f6c51b69bf8ddc2 d[8]=0x008b
K2      : valid=True  d[0]=0xe02f6aa994d31e5d d[3]=0x3867a2e12c6b5695 d[6]=0x70bffa3964a3ee2d d[8]=0x0047
KinvHi  : valid=False d[0]=0x8e635409e2d7887d d[3]=0xb66b5c31eadfb065 d[6]=0xbe93443912c7b86d d[8]=0x03ed
KinvMod : valid=False d[0]=0xfefefefefefefefe d[3]=0xfefefefefefefefe d[6]=0xffffffffffffffff d[8]=0x01ff
```

## Exact Byte-for-Byte Stack Offset Proofs & Verbatim Disassembly

All offsets below are measured both from the entry `%rsp` of `secp521r1_ec_pubkey_create` / `secp521r1_keypair_create` (`entry-...`, immediately upon entry after the caller's `call` pushed the 8-byte return address) and from a 24-byte clean-stack wrapper base (`sp-... = entry + 24`).

### 1. `clang-18` `21x25` `-O2` (`c18_21x25_O2.o`) & `-O3` (`c18_21x25_O3.o`) — `%r13` = raw `d[0]`
- `secp521r1_ec_pubkey_create` (`6c00` / `8530`): 4 pushes (`32 B`) + `sub $0x118, %rsp` (`280 B`) = `312 B`.
- `secp521r1_keypair_create` (`e080` / `e4a0`): 6 pushes (`48 B`) + `sub $0x1a8, %rsp` (`424 B`) = `472 B` (`+160 B`).
- `secp521r1_ec_pubkey_create_helper` (`6e00` / `8730`): `call` (`8 B`) + 6 pushes (`48 B`) + `sub $0x118, %rsp` (`280 B`) = `336 B` → `%rsp = entry-648` (`ec_pubkey_create`) / `entry-808` (`keypair_create`).
- **Stamp #1 (`p521_ge_set_gej`, `cfa0` / `cff0`, `push %r13` = 4th push = `32 B`):** `648 + 8 + 32 = entry-688` (`sp-712`); `entry-848` (`sp-872`) for `keypair_create`.
- **Stamp #2 (`p521_fe_impl_sqr`, `221c0` / `275b0`, from `p521_ge_set_gej` frame `312 B`, `push %r13` = 4th push):** `648 + 8 + 312 + 8 + 32 = entry-1008` (`sp-1032`); `entry-1168` (`sp-1192`).
- **Stamp #3 (`p521_modinv32`, `27ea0` / `2e200`, from `p521_fe_impl_inv` frame `8 + 0xc0 = 200 B` at `-O2` or `8 + 0xb0 = 184 B` at `-O3`, `push %r13` = 4th push):**
  - `-O2`: `648 + 8 + 312 + 8 + 200 + 8 + 32 = entry-1216` (`sp-1240`); `entry-1376` (`sp-1400`).
  - `-O3`: `648 + 8 + 312 + 8 + 184 + 8 + 32 = entry-1200` (`sp-1224`); `entry-1360` (`sp-1384`).
- **Post-helper `p521_ge_to_bytes` (`1ee00`):** Leaf function (`sub $0x98, %rsp` = `160 B` with return address), stopping `216 B` above Stamp #1.

```asm
0000000000006e00 <secp521r1_ec_pubkey_create_helper>:
    6ed4: 4d 21 e2                      and    %r12,%r10         # r10 = d[0] & mask0
    6ed7: 41 83 e5 01                   and    $0x1,%r13d        # r13 = 0 when valid
    6edb: 4d 09 d5                      or     %r10,%r13         # %r13 = RAW seckey_scalar.d[0]
    6ede: 4d 89 2e                      mov    %r13,(%r14)       # store d[0]
    6f27: e8 44 7f 00 00                call   ee70 <p521_ecmult_gen>
    6f32: e8 69 60 00 00                call   cfa0 <p521_ge_set_gej>

000000000000cfa0 <p521_ge_set_gej>:
    cfa0..cfa9: push %rbp; %r15; %r14; %r13; %r12; %rbx          # STAMP #1 at cfa5 (entry-688 / -848)
    cfaa: 48 81 ec 08 01 00 00          sub    $0x108,%rsp
    cfdc: e8 5f b8 01 00                call   28840 <p521_fe_impl_inv>
    cfef: e8 cc 51 01 00                call   221c0 <p521_fe_impl_sqr>

0000000000028840 <p521_fe_impl_inv>:
   28840: 53                            push   %rbx              # never touches %r13
   28841: 48 81 ec c0 00 00 00          sub    $0xc0,%rsp        # 0xb0 at -O3 (2eba1, -16 B)
   28ae5: e8 b6 f3 ff ff                call   27ea0 <p521_modinv32>

0000000000027ea0 <p521_modinv32>:
   27ea0..27ea9: push %rbp; %r15; %r14; %r13; %r12; %rbx         # STAMP #3 at 27ea5 (entry-1216 / -1376)

00000000000221c0 <p521_fe_impl_sqr>:
   221c0..221ca: push %rbp; %r15; %r14; %r13; %r12; %rbx; %rax   # STAMP #2 at 221c5 (entry-1008 / -1168)

000000000001ee00 <p521_ge_to_bytes>:
   1ee00: 48 81 ec 98 00 00 00          sub    $0x98,%rsp        # leaf (160 B with call) -> never reaches Stamp #1
```
- **Mitigation controls:**
  - `c18_21x25_O2_genregs.o` (`-mgeneral-regs-only`): `p521_ge_set_gej` (`d9f0`) still pushes `%r13` at `d9f5` (`entry-656` / `sp-680` for `ec_pubkey_create`; `entry-784` / `sp-808` for `keypair_create`) before overwriting `%r13` at `da04: movabs $0x7fffffffff0, %r13` → **1x copy still survives**.
  - `c18_21x25_O2_zcur.o` (`-fzero-call-used-regs=all`): identical frames and `%r13` propagation (`8047..80a2` → `e675` → `2c3e0` → `2b965` and `25475`) → **all 3x copies still survive**.

### 2. Portable `clang-22` (`-target x86_64-linux-gnu`, `21x25`, `-O2` & `-O3`, instruction-identical) — `%rbx` = raw `d[3]`
- `secp521r1_ec_pubkey_create` (`6cb0`): 5 pushes (`40 B`) + `sub $0x100, %rsp` (`256 B`) = `296 B`.
- `secp521r1_keypair_create` (`e1f0`): 6 pushes (`48 B`) + `sub $0x198, %rsp` (`408 B`) = `456 B` (`+160 B`).
- `secp521r1_ec_pubkey_create_helper` (`6eb0`): `call` (`8 B`) + 6 pushes (`48 B`) + `sub $0x118, %rsp` (`280 B`) = `336 B` → `%rsp = entry-632` (`sp-656`) / `entry-792` (`sp-816`).
- **Stamp #1 (`p521_ge_set_gej`, `d06c: push %rbx`, 6th push = `48 B`):** `632 + 8 + 48 = entry-688` (`sp-712`); `entry-848` (`sp-872`) for `keypair_create`.
- **Stamp #2 (`p521_fe_impl_sqr`, `2215c: push %rbx`, from `p521_ge_set_gej` frame `48 + 0x128 = 344 B`, 6th push = `48 B`):** `632 + 8 + 344 + 8 + 48 = entry-1040` (`sp-1064`); `entry-1200` (`sp-1224`) for `keypair_create`.
- **Post-helper `p521_ge_to_bytes` (`1eb30`):** `push %rbp; sub $0xa0, %rsp` = `176 B` leaf, stopping `216 B` above Stamp #1.

```asm
0000000000006eb0 <secp521r1_ec_pubkey_create_helper>:
    6efd: 49 8b 5e 18                   mov    0x18(%r14),%rbx   # load seckey_scalar.d[3]
    ...
    6fa9: 4c 21 eb                      and    %r13,%rbx         # %rbx = RAW seckey_scalar.d[3]
    6fac: 49 89 5e 18                   mov    %rbx,0x18(%r14)
    6fe3: e8 78 7f 00 00                call   ef60 <p521_ecmult_gen>
    6fef: e8 6c 60 00 00                call   d060 <p521_ge_set_gej>

000000000000d060 <p521_ge_set_gej>:
    d060..d06c: push %rbp; %r15; %r14; %r13; %r12; %rbx          # STAMP #1 at d06c (entry-688 / -848)
    d06d: 48 81 ec 28 01 00 00          sub    $0x128,%rsp
    d097: e8 14 b9 01 00                call   289b0 <p521_fe_impl_inv>  # 289f9: mov %rdi,%rbx (blocks 3rd stamp)
    d0a9: e8 a2 50 01 00                call   22150 <p521_fe_impl_sqr>  # 2215c: push %rbx -> STAMP #2 (entry-1040 / -1200)
```

### 3. AVX2 / `x86_64_v3` `clang-22` (`-mcpu=native` `-O2`/`-O3` and `-mcpu=x86_64_v3` `-O2`, instruction-identical) — `p521_scalar_set_b66` Spill of `w[6]` (`d[6]`)
- `secp521r1_ec_pubkey_create` (`5c20`): 5 pushes + `sub $0x100, %rsp` = `296 B`; `secp521r1_keypair_create` (`ea40`): 6 pushes + `sub $0x188, %rsp` = `440 B` (`+144 B`).
- `secp521r1_ec_pubkey_create_helper` (`5d90`): `call` (`8 B`) + 6 pushes + `sub $0x108, %rsp` = `320 B` → `%rsp = entry-616` (`sp-640`) / `entry-760` (`sp-784`).
- On `call` (`-8 B`) + `push %rbp; mov %rsp, %rbp` (`-8 B`) inside `p521_scalar_set_b66`, `p521_ecmult_gen`, and `p521_ge_set_gej`: shared `%rbp = entry-632` (`sp-656`) / `entry-776` (`sp-800`).
- Unwiped spill slot **`-0x48(%rbp)`** (`-72 B`): `632 + 72 = entry-704` (`sp-728`) for `ec_pubkey_create` and `776 + 72 = entry-848` (`sp-872`) for `keypair_create`.

```asm
0000000000001a00 <p521_scalar_set_b66>:
    1a00..1a0c: push %rbp; mov %rsp,%rbp; push %r15..%rbx
    1a0d: 48 81 ec 88 00 00 00          sub    $0x88,%rsp
    # w[9] lives at [-0xb0(%rbp) .. -0x69(%rbp)] (72 B).
    # Unrolled p521_sc_gte_n(w) spills w[4..7] OUTSIDE w[9] at -0x38..-0x50(%rbp):
    1a52: 4c 8b 45 88                   mov    -0x78(%rbp),%r8   # w[7]
    1a56: 4c 89 45 b0                   mov    %r8,-0x50(%rbp)   # spill w[7]
    1a62: 4c 8b 55 80                   mov    -0x80(%rbp),%r10  # w[6] = raw d[6]
    1a66: 4c 89 55 b8                   mov    %r10,-0x48(%rbp)  # SPILL w[6] -> entry-704 / -848!
    1a6e: 4c 8b 9d 78 ff ff ff          mov    -0x88(%rbp),%r11  # w[5]
    1a75: 4c 89 5d c0                   mov    %r11,-0x40(%rbp)  # spill w[5]
    1a7d: 4c 8b b5 70 ff ff ff          mov    -0x90(%rbp),%r14  # w[4]
    1a84: 4c 89 75 c8                   mov    %r14,-0x38(%rbp)  # spill w[4]
    ...
    # secp256k1_memclear_explicit(w, sizeof(w)) clears ONLY [-0xb0(%rbp) .. -0x69(%rbp)]:
    1bc2: c5 f8 57 c0                   vxorps  %xmm0,%xmm0,%xmm0
    1bc6: c5 fc 11 85 70 ff ff ff       vmovups %ymm0,-0x90(%rbp) # -0x90..-0x71
    1bce: c5 fc 11 85 50 ff ff ff       vmovups %ymm0,-0xb0(%rbp) # -0xb0..-0x91
    1bd6: 48 c7 45 90 00 00 00 00       movq    $0x0,-0x70(%rbp)  # -0x70..-0x69
    # SKIPS -0x50..-0x38(%rbp)!

# Static non-overwrite proof in subsequent callees sharing identical %rbp:
# 1) p521_ecmult_gen (f500): 6 pushes + sub $0x3a0,%rsp -> %rsp = %rbp - 0x3c8; -0x48(%rbp) == 0x380(%rsp).
#    Highest stack store in p521_ecmult_gen:
    f5ea: c5 fd 7f 84 24 60 03 00 00    vmovdqa %ymm0,0x360(%rsp) # 0x360..0x37f(%rsp) = -0x68..-0x49(%rbp): stops 1 B below -0x48(%rbp)!
# 2) p521_ge_set_gej (d410): writes -0x30, -0x38 (d4ea), -0x40 (d7cf), -0x50 (dccc) — ZERO accesses to -0x48(%rbp)!
# 3) p521_ge_to_bytes (1f920): push %rbp; sub $0xa0,%rsp -> 176 B leaf, stopping 232 B above -0x48(%rbp).
```

### 4. Clean Controls Verified by Disassembly (11 Configurations)
- **`clang-18 9x58 -O2/-O3`:** `p521_ge_set_gej` is inlined; `p521_fe_impl_inv` overwrites `%r13` (`21a4d: mov %r12, %r13`) before `p521_modinv64`, and helper overwrites `%r13` (`6712: lea 0x130(%rsp), %r13`) before `p521_fe_impl_mul` overwrites the saved slot.
- **`clang-22` portable & native `9x58 -O2`:** `p521_ge_set_gej` is inlined, and `p521_scalar_set_b66` stores `w[9]` at `-0x50..-0x09(%rbp)` and clears the full buffer (`1796..179e` / `15b1..15b6`) with zero spills outside `w[9]`.
- **`clang-18 21x25 -O1/-Os` & `clang-22 21x25 -Os`:** `-O1` never uses `%r13` in helper; `clang-18 -Os` overwrites `%r13` (`22d2: mov %rsp, %r13`) before `p521_ecmult_gen`; `clang-22 -Os` never holds secret limbs in `%rbx`.
- **`gcc-13 21x25` & `9x58` `-O2/-O3`:** GCC performs `p521_scalar_cmov` in XMM registers (`pand %xmm2, %xmm0`) and inlines `p521_ge_set_gej`.
