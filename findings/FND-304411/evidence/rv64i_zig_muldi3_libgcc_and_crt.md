# Evidence: RV64I Zig 0.17.1 `__muldi3` Lowering, GNU `libgcc` Branching, and `compiler_rt` Self-Recursion on `BP-WG/schnorr448`

## 1. Environment & Toolchain

- **Repository:** `BP-WG/schnorr448` at commit `96710ea251eceb396934b4457f611421f7b0b9f8` (`PIN-EXT-ext-schnorr448`)
- **Pinned submodule (prose/evidence only, not in `PIN-EXT-ext-schnorr448` manifest):** `deps/decaf448.zig` at commit `af7a0c50c7006fb14a4b2c826fffaf4b6a1127c7`
  - `src/field.zig` blob `cb7c282c78f902d6d7b311e0d88b26e02bd2414f`
  - `src/scalar.zig` blob `9be84dfef5aeb8e8299b41af381b8ba9a959067f`
  - `src/decaf448.zig` blob `206aebe1d559a300e79e501d80109ee341b0d4e9`
- **Zig:** `0.17.1` (`zig-x86_64-linux-0.17.1`)
- **Cross-GCC / Binutils:** `riscv64-linux-gnu-gcc (Ubuntu 13.3.0-6ubuntu2~24.04.2) 13.3.0`, GNU Binutils `2.42`

## 2. Reproduction Commands

### A. Static Library and Assembly Emission (`zig build` & `zig build-lib`)

```sh
# Official zig build (produces zig-out/lib/libschnorr448.a)
zig build -Dtarget=riscv64-freestanding-none -Dcpu=generic_rv64 -Doptimize=ReleaseFast
riscv64-linux-gnu-nm -u zig-out/lib/libschnorr448.a
riscv64-linux-gnu-objdump -dr zig-out/lib/libschnorr448.a | grep -c 'R_RISCV_CALL.*__muldi3'
# -> 384

# Assembly across modes and RV64IM control
for mode in ReleaseFast ReleaseSafe ReleaseSmall; do
  zig build-lib -target riscv64-freestanding-none -mcpu=generic_rv64 -O${mode} \
    -femit-asm=rv64i_${mode}.s -fno-emit-bin \
    --dep decaf448 -Mroot=src/c_api.zig -Mdecaf448=deps/decaf448.zig/src/root.zig
done

zig build-lib -target riscv64-freestanding-none -mcpu=generic_rv64+m -OReleaseFast \
  -femit-asm=rv64im_ReleaseFast.s -fno-emit-bin \
  --dep decaf448 -Mroot=src/c_api.zig -Mdecaf448=deps/decaf448.zig/src/root.zig
```

### B. Freestanding C Link Against GNU `libgcc.a` (`generic_rv64+f+d`)

Debian `riscv64-linux-gnu-gcc 13.3.0` ships `lp64d` `libgcc.a`, so end-to-end linking used `-mcpu=generic_rv64+f+d` (floating-point ABI match, still **without** the `M` extension):

```sh
zig build-lib -target riscv64-freestanding-none -mcpu=generic_rv64+f+d -OReleaseFast \
  -femit-bin=libschnorr448_rv64ifd.a \
  --dep decaf448 -Mroot=src/c_api.zig -Mdecaf448=deps/decaf448.zig/src/root.zig

riscv64-linux-gnu-gcc -march=rv64ifd -mabi=lp64d -ffreestanding -nostdlib \
  -Iinclude rv64i_caller.c libschnorr448_rv64ifd.a -lgcc -o rv64ifd_linked.elf
# LINK_RC=0
```

## 3. Verified `__muldi3` Counts and Call Graph

| Build | Total `__muldi3` | Per-Function Counts |
|---|---:|---|
| `rv64i_ReleaseFast.s` | `384` | `field.Fe.mul`: 192, `field.Fe.sq`: 108, `scalar.reduce28Limbs`: 70, `scalar.Scalar.mul`: 14 |
| `rv64i_ReleaseSafe.s` | `144` | `field.Fe.mul`: 24, `field.sq8`: 36, `scalar.reduce28Limbs`: 70, `scalar.Scalar.mul`: 14 |
| `rv64i_ReleaseSmall.s` | `28` (`24` crypto) | `.Lfield.Fe.mulSmall`: 16, `.Lscalar.reduce28Limbs`: 3, `.Lfield.sq8`: 2, `.Lfield.mul8`: 1, `.Lscalar.Scalar.mul`: 1, `.Lmusig2.raw.keyAggInto`: 1, `.Lsort.pdq.*`: 4 |
| `rv64im_ReleaseFast.s` | `0` | None (`mul` hardware instruction) |
| `rv64im_ReleaseSmall.s` | `0` | None (`1` non-secret `__ashlti3` in `key_sort`) |

Call graph confirmed from `rv64i_ReleaseFast.s`:
- `c_api.schnorr448_sign` -> `decaf448.Element.scalarMul`, `decaf448.Element.encode`, `scalar.Scalar.mul`, `scalar.reduce28Limbs`
- `decaf448.Element.scalarMul` -> `decaf448.Element.add`, `field.Fe.mul`, `field.Fe.sq`
- `musig2.raw.partialSignConsume` -> `musig2.elemScalarMulBaseEncode`, `musig2.verifyPartialEquation`, `scalar.Scalar.mul`
- `c_api.schnorr448_bip32_derive_xprv` -> `keys.derivePublicKey` (`src/bip32.zig:138`), `hash.expandHmacToScalar__func_64` (`src/bip32.zig:142`)

## 4. Linked ELF Disassembly (`rv64ifd_linked.elf`)

```text
Hardware mul* instruction count: 0
Calls to <__muldi3>: 384

Attribute Section: riscv
File Attributes
  Tag_RISCV_stack_align: 16-bytes
  Tag_RISCV_arch: "rv64i2p1_m2p0_a2p1_f2p2_d2p2_c2p0_zicsr2p0_zifencei2p0_zmmul1p0"
```

*(Note: `m2p0` and `c2p0` in `Tag_RISCV_arch` are merged from Debian `libgcc.a` object attributes; actual disassembly of the entire ELF contains 0 `mul`/`mulh`/`mulhu`/`mulhsu`/`mulw` instructions.)*

Disassembly of `<__muldi3>` in `rv64ifd_linked.elf`:

```asm
0000000000042e64 <__muldi3>:
   42e64: 862a        mv    a2,a0
   42e66: 4501        li    a0,0
   42e68: 0015f693    andi  a3,a1,1
   42e6c: c291        beqz  a3,42e70 <__muldi3+0xc>
   42e6e: 9532        add   a0,a0,a2
   42e70: 8185        srli  a1,a1,0x1
   42e72: 0606        slli  a2,a2,0x1
   42e74: f9f5        bnez  a1,42e68 <__muldi3+0x4>
   42e76: 8082        ret
```

## 5. Secret-`a1` vs. Public/Constant-`a1` Call-Site Excerpts (`rv64i_ReleaseFast.s`)

- **`field.Fe.sq` (108 secret-`a1` sites, `0` immediate `a1`):**
  ```asm
  # Diagonal square (L24634-24637):
  mv   a1, a0
  call __muldi3
  # Off-diagonal 2*a[i] * a[j] (L24640-24647):
  slli a1, s6, 33
  srli a1, a1, 32
  mv   a0, s7
  call __muldi3
  ```
- **`field.Fe.mul` (192 secret-`a1` sites, `0` immediate `a1`):**
  ```asm
  # Karatsuba mul8(a, b): a0 = a[i], a1 = b[j] (L7315-7327):
  mv   a0, s1
  call __muldi3
  mv   a0, s1
  mv   a1, s6
  call __muldi3
  ```
- **`scalar.Scalar.mul` (14 sites — public `self[i]` in `a1` in `ReleaseFast`):**
  ```asm
  # L26111-26115: a0 = other[j] (secret), a1 = self[i] (public e/b/ea)
  ld   a0, -336(s0)
  mv   a1, s5
  call __muldi3
  ```
- **`scalar.reduce28Limbs` (70 sites — constant `c_limbs[j]` in `a1` in `ReleaseFast`):**
  ```asm
  # L5075-5080: a0 = hi[i] (secret), a1 = c_limbs[j] (constant)
  lwu  s9, 0(s11)
  mv   a0, s9
  mv   a1, s7
  call __muldi3
  ```

## 6. Zig 0.17.1 `compiler_rt.mulXi3.__muldi3` 6-Call Infinite Self-Recursion (`crt/rv64i.s`)

Compiled Zig 0.17.1's `lib/compiler_rt.zig` for `riscv64-freestanding-none -mcpu=generic_rv64 -OReleaseFast` (`crt/rv64i.s`, lines 96841–96995):

```asm
compiler_rt.mulXi3.__muldi3:
  addi  sp, sp, -96
  ...
  and   s5, s1, s8
  and   s6, a1, s8
  mv    a0, s6
  mv    a1, s5
  call  __muldi3     # recursive call #1
  ...
  mv    a0, s6
  mv    a1, s7
  call  __muldi3     # recursive call #2
  ...
  mv    a0, s6
  mv    a1, s5
  call  __muldi3     # recursive call #3
  ...
  mv    a0, s6
  mv    a1, s7
  call  __muldi3     # recursive call #4
  ...
  mv    a0, s3
  mv    a1, s2
  call  __muldi3     # recursive call #5
  ...
  mv    a0, s4
  mv    a1, s1
  call  __muldi3     # recursive call #6
```

All 6 calls target `__muldi3` unconditionally before any base-case return, exhausting the stack immediately on invocation.

## 7. Pure Secret-`a1` 100-Scalar Decaf448 Trace Model Output

Implemented `deps/decaf448.zig/src/field.zig` (`Fe.mul`, `Fe.sq`, `Fe.add`, `Fe.sub`, `Fe.mulSmall`, `carryFold32`, `carryFold64`, `mul8`, `sq8`, `recombineKaratsuba`) and `src/decaf448.zig` (`Point.dbl`, `Point.add`, `Element.scalarMulBase`) in Python, counting `<__muldi3>` `bnez` iterations and `beqz` skips strictly on the 877,728 secret-`a1` `Fe.mul`/`Fe.sq` calls per `Element.scalarMulBase(k)` (excluding `Scalar.mul`, `reduce28Limbs`, and the 5 public-`generator` `Fe.mul` calls in `Point.add`):

```text
RFC 9496 Appendix B.1 self-check B[0]..B[4]: PASS (bit-exact)

=== RV64I libgcc <__muldi3> (pure secret-a1 Fe.mul/Fe.sq in Element.scalarMulBase) ===
Secret-a1 __muldi3 calls/scalarMulBase: {877728}
Distinct (iters, beqz_skips) pairs: 100/100
Distinct total loop iters (= bnez+calls): 100/100
Distinct bnez taken branches: 100/100
Distinct beqz-skipped adds: 99/100
Total loop iters: min=24211962, max=24235679, range=23717, mean=24221834.12, stdev=4389.75
bnez taken:       min=23334234, max=23357951, range=23717, mean=23344106.12, stdev=4389.75
beqz skips:       min=11652666, max=11800834, range=148168, mean=11763590.57, stdev=27849.27
```
