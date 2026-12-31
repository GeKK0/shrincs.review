# Evidence: SPARCv7 Zig 0.17.1 `__muldi3` Lowering and 6× Unresolved External `.umul` Calls on `BP-WG/schnorr448`

## 1. Environment & Toolchain

- **Repository:** `BP-WG/schnorr448` at commit `96710ea251eceb396934b4457f611421f7b0b9f8` (`PIN-EXT-ext-schnorr448`)
- **Pinned submodule (prose/evidence only, not in `PIN-EXT-ext-schnorr448` manifest):** `deps/decaf448.zig` at commit `af7a0c50c7006fb14a4b2c826fffaf4b6a1127c7`
  - `src/field.zig` blob `cb7c282c78f902d6d7b311e0d88b26e02bd2414f`
  - `src/scalar.zig` blob `9be84dfef5aeb8e8299b41af381b8ba9a959067f`
  - `src/decaf448.zig` blob `206aebe1d559a300e79e501d80109ee341b0d4e9`
- **Zig:** `0.17.1` (`zig-x86_64-linux-0.17.1`)
- **Limitation (explicit):** SPARC cross-GCC (`sparc64-linux-gnu-gcc`) and `qemu-sparc` were not available locally. All `BP-WG/schnorr448` and Zig 0.17.1 `compiler_rt.zig` compilations and assembly inspections were executed directly with Zig 0.17.1; GNU `libgcc` `.umul` (`libgcc/config/sparc/lb1spc.S` `andncc %o4, 0xfff; be mul_shortway`) is cited from upstream `libgcc` and prior `qemu-sparc` reproductions (`FND-191470`, `FND-191575`).

## 2. Reproduction Commands

```sh
# BP-WG/schnorr448 SPARCv7 assembly across ReleaseFast, ReleaseSafe, ReleaseSmall
for mode in ReleaseFast ReleaseSafe ReleaseSmall; do
  zig build-lib -target sparc-freestanding-none -mcpu=v7 -O${mode} \
    -femit-asm=sparcv7_${mode}.s -fno-emit-bin \
    --dep decaf448 -Mroot=src/c_api.zig -Mdecaf448=deps/decaf448.zig/src/root.zig
done

# SPARCv8 control (hardware umul/smul)
for mode in ReleaseFast ReleaseSmall; do
  zig build-lib -target sparc-freestanding-none -mcpu=v8 -O${mode} \
    -femit-asm=sparcv8_${mode}.s -fno-emit-bin \
    --dep decaf448 -Mroot=src/c_api.zig -Mdecaf448=deps/decaf448.zig/src/root.zig
done

# Zig 0.17.1 bundled compiler_rt for SPARCv7
zig build-obj -target sparc-freestanding-none -mcpu=v7 -OReleaseFast \
  -femit-asm=crt_sparcv7.s -fno-emit-bin <zig-lib-dir>/compiler_rt.zig
```

## 3. Verified `__muldi3` and `.umul` Call Counts

| Build | `__muldi3` | Direct `.umul` | Hardware `umul`/`smul` | Per-Function `__muldi3` Breakdown |
|---|---:|---:|---:|---|
| `sparcv7_ReleaseFast.s` | `159` | `38` | `0` / `0` | `field.sq8`: 36, `decaf448.Element.encode`: 32, `field.Fe.mul`: 24, `scalar.reduce28Limbs`: 21, `decaf448.Element.add`: 16, `decaf448.Element.decode`: 16, `scalar.Scalar.mul`: 14 |
| `sparcv7_ReleaseSafe.s` | `216` (`215` crypto) | `7` | `0` / `0` | `field.Fe.sq`: 108, `decaf448.Element.encode`: 32, `scalar.reduce28Limbs`: 21, `decaf448.Element.add`: 16, `decaf448.Element.decode`: 16, `scalar.Scalar.mul`: 14, `field.mul8`: 8, `Io.Writer.fixedDrain`: 1 |
| `sparcv7_ReleaseSmall.s` | `23` | `6` | `0` / `0` | `.Lfield.Fe.mulSmall`: 16, `.Lscalar.reduce28Limbs`: 3, `.Lfield.sq8`: 2, `.Lfield.mul8`: 1, `.Lscalar.Scalar.mul`: 1 |
| `sparcv8_ReleaseFast.s` | `0` | `0` | `159` / `31` | None |
| `sparcv8_ReleaseSmall.s` | `0` | `0` | `23` / `2` | None |

*(Default CPU for `sparc-freestanding-none` without `-mcpu=v7` also selects SPARCv8: `0` `__muldi3`, `159` hardware `umul` in `ReleaseFast`.)*

Call graph confirmed from `sparcv7_ReleaseFast.s`:
- `c_api.schnorr448_sign` -> `decaf448.Element.scalarMul`, `decaf448.Element.encode`, `scalar.Scalar.mul`, `scalar.reduce28Limbs`
- `decaf448.Element.scalarMul` -> `decaf448.Element.add` (16 `__muldi3`), `field.Fe.mul`, `field.Fe.sq`
- `musig2.raw.partialSignConsume` -> `musig2.elemScalarMulBaseEncode`, `musig2.verifyPartialEquation`, `scalar.Scalar.mul`
- `c_api.schnorr448_bip32_derive_xprv` -> `keys.derivePublicKey` (`src/bip32.zig:138`), `hash.expandHmacToScalar__func_64` (`src/bip32.zig:142`)

## 4. Sample `BP-WG/schnorr448` SPARCv7 Call Sites (`sparcv7_ReleaseFast.s`)

All widening 32×32→64 calls zero-extend the upper 32-bit halves (`%o0 = 0`, `%o2 = 0`) and pass the 32-bit limbs in `%o1` and `%o3`:

```sparc
# field.Fe.mul (L5833-5837):
  mov  %g0, %o0
  mov  %i4, %o1
  mov  %g0, %o2
  call __muldi3
  ld   [%fp+-248], %o3

# field.sq8 (L19417-19421):
  mov  %g0, %o0
  mov  %l6, %o1
  mov  %g0, %o2
  call __muldi3
  mov  %l6, %o3

# scalar.Scalar.mul (L19958-19962):
  mov  %g0, %o0
  ld   [%fp+-232], %o1
  mov  %g0, %o2
  call __muldi3
  mov  %i1, %o3
```

## 5. Zig 0.17.1 `compiler_rt.mulXi3.__muldi3` SPARCv7 Disassembly (`crt/sparcv7.s`, L142015–142100)

Verified counts inside `compiler_rt.mulXi3.__muldi3`:
- `call .umul`: **6**
- `__mulsi3` references: **0**
- `.umul:` defined anywhere in `crt/sparcv7.s`: **False** (unresolved external SPARC V7 ABI symbol)

```sparc
compiler_rt.mulXi3.__muldi3:
  save %sp, -96, %sp
  mov  %i1, %l1
  sethi 63, %i1
  or   %i1, 1023, %i1      ! %i1 = 0x0000ffff (16-bit mask)
  and  %l1, %i1, %i4       ! %i4 = a_lo & 0xffff (16-bit)
  and  %i3, %i1, %i5       ! %i5 = b_lo & 0xffff (16-bit)
  mov  %i5, %o0
  call .umul               ! (1) (b_lo & 0xffff) * (a_lo & 0xffff)
  mov  %i4, %o1
  srl  %o0, 16, %l2
  and  %o0, %i1, %l3
  srl  %l1, 16, %l0        ! %l0 = a_lo >> 16 (12-bit for 28-bit Fe limb -> always < 4096)
  mov  %i5, %o0
  call .umul               ! (2) (b_lo & 0xffff) * (a_lo >> 16)
  mov  %l0, %o1
  add  %l2, %o0, %i5
  srl  %i5, 16, %l2
  and  %i5, %i1, %i1
  srl  %i3, 16, %i5        ! %i5 = b_lo >> 16 (12-bit for 28-bit Fe limb -> always < 4096)
  mov  %i5, %o0
  call .umul               ! (3) (b_lo >> 16) * (a_lo & 0xffff)
  mov  %i4, %o1
  add  %i1, %o0, %i4
  sll  %i4, 16, %i1
  or   %i1, %l3, %i1
  srl  %i4, 16, %l3
  mov  %i5, %o0
  call .umul               ! (4) (b_lo >> 16) * (a_lo >> 16)
  mov  %l0, %o1
  mov  %o0, %i4
  mov  %i0, %o0
  call .umul               ! (5) a_hi * b_lo (0 * b_lo for 32x32->64)
  mov  %i3, %o1
  mov  %o0, %i0
  mov  %i2, %o0
  call .umul               ! (6) b_hi * a_lo (0 * a_lo for 32x32->64)
  mov  %l1, %o1
  add  %o0, %i0, %i0
  add  %i0, %i4, %i0
  add  %i0, %l2, %i0
  add  %i0, %l3, %i0
  ret
  restore
```

## 6. Analytical `mul_shortway` Trigger Derivation (`1/16 = 6.25%` vs. `2^-13`)

In upstream GNU `libgcc/config/sparc/lb1spc.S` `.umul` (reproduced on `qemu-sparc` in `FND-191470` and `FND-191575`), `%o4 = %o0 | %o1` is tested via `andncc %o4, 0xfff, %g0; be mul_shortway`, selecting a 13-step path over the 33-step path iff `(%o0 | %o1) < 4096`:
- For normalized 28-bit Decaf448 field limbs (`< 2^28`), `a_lo >> 16 < 2^12 = 4096` and `b_lo >> 16 < 4096` always hold.
- Therefore Call 2 takes `mul_shortway` iff `(b_lo & 0xffff) < 4096` (`4096 / 65536 = 1/16 = 6.25%`), and Call 3 takes `mul_shortway` iff `(a_lo & 0xffff) < 4096` (`1/16 = 6.25%`).
- Compared to `FND-191470`'s unsplit 25-bit limbs (`4096 / 2^25 = 2^-13`), Zig 0.17.1's 16-bit half-limb split increases the per-operand trigger rate by `512×`.

Applying the exact 6-call `.umul` `mul_shortway` predicate to our RFC 9496-verified Python Decaf448 `Element.scalarMulBase(k)` model (`Fe.mul`/`Fe.sq` only) over 100 deterministic secret scalars:

```text
RFC 9496 Appendix B.1 self-check B[0]..B[4]: PASS (bit-exact)

=== SPARCv7 compiler_rt.__muldi3 -> libgcc .umul mul_shortway (Fe.mul/Fe.sq in scalarMulBase) ===
Total .umul calls/scalarMulBase (Fe.mul/Fe.sq only): {7835328}
Distinct mul_shortway counts: 100/100
mul_shortway taken: min=1238256, max=1247010, range=8754, mean=1242816.36, stdev=1839.81
```
