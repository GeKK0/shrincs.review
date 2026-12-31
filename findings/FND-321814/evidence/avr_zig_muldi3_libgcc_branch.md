# Evidence: Zig 0.17.1 AVR `__muldi3` and `<__muldi3_6>` Constant-Time Lowering on `BP-WG/schnorr448`

## 1. Environment & Toolchain

- **Repository:** `BP-WG/schnorr448` at commit `96710ea251eceb396934b4457f611421f7b0b9f8` (`PIN-EXT-ext-schnorr448`)
- **Pinned submodule (prose/evidence only, not in `PIN-EXT-ext-schnorr448` manifest):** `deps/decaf448.zig` at commit `af7a0c50c7006fb14a4b2c826fffaf4b6a1127c7`
  - `src/field.zig` blob `cb7c282c78f902d6d7b311e0d88b26e02bd2414f`
  - `src/scalar.zig` blob `9be84dfef5aeb8e8299b41af381b8ba9a959067f`
  - `src/decaf448.zig` blob `206aebe1d559a300e79e501d80109ee341b0d4e9`
- **Zig:** Official `0.17.1` (`zig-x86_64-linux-0.17.1.tar.xz`, SHA-256 `3581863e3cbcfd0fce0efc682ce7e9e93da96668a977791d356a26d2a7e9b17a`)
- **AVR Toolchain:** Ubuntu GNU `avr-gcc 7.3.0` multilib `libgcc.a` (`avr2`, `avr25`, `avr3`, `avr31`, `avr35`, `avr5`, `avr6`) and `binutils-avr` (`avr-objdump`, `avr-size`, `avr-nm`)

## 2. Reproduction Commands & Verified Archive Sizes

```sh
# Flash-viable no-MUL AVR target: atmega103 (avr31, 128 KB flash / 4 KB SRAM)
for mode in ReleaseFast ReleaseSafe ReleaseSmall; do
  zig build-lib -target avr-freestanding-none -mcpu=atmega103 -O${mode} \
    -femit-bin=atmega103_${mode}.a -femit-asm=atmega103_${mode}.s \
    --dep decaf448 -Mroot=src/c_api.zig -Mdecaf448=deps/decaf448.zig/src/root.zig
done

# Flash-viable MUL-equipped AVR target: atmega2560 (avr6, 256 KB flash)
for mode in ReleaseFast ReleaseSafe ReleaseSmall; do
  zig build-lib -target avr-freestanding-none -mcpu=atmega2560 -O${mode} \
    -femit-bin=atmega2560_${mode}.a -femit-asm=atmega2560_${mode}.s \
    --dep decaf448 -Mroot=src/c_api.zig -Mdecaf448=deps/decaf448.zig/src/root.zig
done

avr-size -t atmega103_ReleaseSmall.a
#    text    data     bss     dec     hex filename
#  121257       0       0  121257   1d9a9 root_zcu.o (ex atmega103_ReleaseSmall.a)
#  121257       0       0  121257   1d9a9 (TOTALS)

avr-size -t atmega2560_ReleaseSmall.a
#    text    data     bss     dec     hex filename
#  109901       0       0  109901   1ad4d root_zcu.o (ex atmega2560_ReleaseSmall.a)
#  109901       0       0  109901   1ad4d (TOTALS)

avr-nm -u atmega103_ReleaseSmall.a | sort -u
#          U __do_copy_data
#          U __muldi3
#          U __mulhi3
#          U memcpy
#          U memmove
#          U memset
```

Observed `.text` totals across all six builds:

| Target | `ReleaseFast` `.text` | `ReleaseSafe` `.text` | `ReleaseSmall` `.text` | Flash Capacity |
|---|---:|---:|---:|---:|
| `atmega103` (`avr31`, no-MUL) | `358,589` B | `293,449` B | **`121,257` B** | `131,072` B (128 KB) |
| `atmega2560` (`avr6`, MUL) | `339,749` B | `277,525` B | **`109,901` B** | `262,144` B (256 KB) |

## 3. Verified `__muldi3` Call Counts and `r17..r10` Operand Split

Both `atmega103` and `atmega2560` emit the exact same per-function `call __muldi3` counts:

| Function | `ReleaseFast` | `ReleaseSafe` | `ReleaseSmall` | `r17..r10` Operand Classification |
|---|---:|---:|---:|---|
| `field.Fe.mul` / `field.mul8` | `24` | `8` | `1` | **Secret** projective field limb (`b[j]` / Karatsuba sum) |
| `field.Fe.sq` / `field.sq8` | `6` | `9` | `2` | **Secret** projective field limb (`a[i]` / `2*a[i]`) |
| `scalar.Scalar.mul` | `14` | `14` | `1` | **Secret** `other` (`x`/`k2`) in RF & RSafe; **Public** `self` (`e`/`b`/`ea`) in RSmall |
| `decaf448.Element.encode` | `32` | `32` | `0` | Excluded (public constant in `r17..r10`) |
| `decaf448.Element.add` | `16` | `16` | `0` | Excluded (public constant in `r17..r10`) |
| `decaf448.Element.decode` | `16` | `16` | `0` | Excluded (public constant in `r17..r10`) |
| `field.Fe.mulSmall` | `0` | `0` | `16` | Excluded (public constant in `r17..r10`) |
| `scalar.reduce28Limbs` | `21` | `21` | `3` | Excluded (constant `c_limbs` in `r17..r10`) |
| **Total `call __muldi3`** | **`129`** | **`116`** | **`23`** | — |
| **Total Secret `r17..r10` Sites** | **`44`** | **`31`** | **`3`** | Zero-extended `u32 -> u64` (`r17..r14 = 0`) |

### `atmega103_ReleaseFast.s` `scalar.Scalar.mul` Prologue & Call-Site Excerpt (`r10..r13` = Secret `other`, `r14..r17` = `0`)

In AVR ABI for `Scalar.mul(sret: *Scalar [r25:r24], self: *const Scalar [r23:r22], other: *const Scalar [r21:r20])`, `other` is saved from `r21:r20` into `r17:r16`, moved to `Z` (`r31:r30`), stored into frame slots `Y+55..58` (and adjacent limb slots), and loaded directly into `r10..r13`:

```asm
	mov	r16, r20        ; save `other` pointer (r21:r20)
	mov	r17, r21
	...
	mov	r30, r16        ; Z = other
	mov	r31, r17
	ldd	r24, Z+2        ; other.limbs[0] bytes 2..3 -> Y+57..58
	ldd	r25, Z+3
	std	Y+58, r25
	std	Y+57, r24
	...
	mov	r22, r16        ; zero-extend `a` in r25:r18 (r16=r17=0 in loop)
	mov	r23, r17
	mov	r24, r16
	mov	r25, r17
	ldd	r10, Y+55       ; secret other.limbs[j] byte 0
	ldd	r11, Y+56       ; secret other.limbs[j] byte 1
	ldd	r12, Y+57       ; secret other.limbs[j] byte 2
	ldd	r13, Y+58       ; secret other.limbs[j] byte 3
	mov	r14, r16        ; zero-extend upper 32 bits of b (r17..r14 = 0)
	mov	r15, r17
	call	__muldi3
```

In `atmega103_ReleaseSmall.s`, `scalar.Scalar.mul` copies `self` to `Y+23` (`Y+7..8`) and `other` to `Y+79` (`Y+5..6`), then inside the inner loop loads `other` via `mov r30, r4; mov r31, r5; ld r18, Z..ldd r21, Z+3` into `r18..r21` while leaving `self` in `r10..r13`. Thus `ReleaseSmall` `Scalar.mul` is excluded from the no-MUL secret-`r17..r10` count (though still affected by the `avr5`/`avr6` two-operand `<__muldi3_6>` carry branch).

## 4. GNU `avr-gcc 7.3.0` `libgcc.a` Disassembly

### A. No-MUL Multilibs (`avr2`/`avr3`/`avr31` and `avr25`/`avr35`)

- `avr2/libgcc.a`, `avr3/libgcc.a`, and `avr31/libgcc.a` have byte-identical `<__muldi3>` (8-bit `mov` prologue/epilogue; loop `0x18..0x4e`, `brcc` at `0x28 -> 0x3c`).
- `avr25/libgcc.a` and `avr35/libgcc.a` use 16-bit `movw` in the prologue (`0xc..0x10`) and epilogue (`0x4a..0x50`) and execute the **exact same 64-iteration shift-and-add loop** at `0x12..0x48` (`brcc` at `0x22 -> 0x36`).

`avr31/libgcc.a <__muldi3>`:

```asm
00000000 <__muldi3>:
  18:	16 95       	lsr	r17
  1a:	07 95       	ror	r16
  1c:	f7 94       	ror	r15
  1e:	e7 94       	ror	r14
  20:	d7 94       	ror	r13
  22:	c7 94       	ror	r12
  24:	b7 94       	ror	r11
  26:	a7 94       	ror	r10
  28:	00 f4       	brcc	.+0      	; 0x2a <__muldi3+0x2a>
			28: R_AVR_7_PCREL	.text.libgcc.mul+0x3c
  2a:	10 68       	ori	r17, 0x80	; 128
  2c:	a2 0f       	add	r26, r18
  2e:	b3 1f       	adc	r27, r19
  30:	c4 1f       	adc	r28, r20
  32:	d5 1f       	adc	r29, r21
  34:	e6 1f       	adc	r30, r22
  36:	f7 1f       	adc	r31, r23
  38:	08 1e       	adc	r0, r24
  3a:	19 1e       	adc	r1, r25
  3c:	22 0f       	add	r18, r18
  ...
  4c:	9a 94       	dec	r9
  4e:	01 f4       	brne	.+0      	; 0x50 <__muldi3+0x50>
			4e: R_AVR_7_PCREL	.text.libgcc.mul+0x18
```

- Taken (`bit == 0`): `brcc` = 2 cycles.
- Not taken (`bit == 1`): `brcc` (1) + `ori` (1) + `add` (1) + 7 x `adc` (7) = 10 cycles.
- Delta = **8 cycles/bit**; max spread per zero-extended `u32` limb (`r17..r14 = 0`) = **`32 x 8 = 256` cycles**; across 14 limbs in `Scalar.mul` = **`14 x 8 = 112` cycles per secret bit of `x`**.

### B. MUL-Equipped Multilibs (`avr5/libgcc.a` and `avr6/libgcc.a`, byte-identical)

```asm
00000000 <__muldi3>:
  ...
  40:	0e 94 00 00 	call	0	; R_AVR_CALL __umulhisi3  (a0 * b0)
  4a:	0e 94 00 00 	call	0	; R_AVR_CALL __umulhisi3  (a0 * b2 = 0)
  56:	0e 94 00 00 	call	0	; R_AVR_CALL __muldi3_6   (a0 * b1 -> carry1 = 0%)
  60:	0e 94 00 00 	call	0	; R_AVR_CALL __umulhisi3  (a1 * b1)
  70:	0e 94 00 00 	call	0	; R_AVR_CALL __muldi3_6   (a1 * b0 -> carry2)
  ...

00000000 <__muldi3_6>:
   0:	0e 94 00 00 	call	0	; R_AVR_CALL __umulhisi3
   4:	46 0f       	add	r20, r22
   6:	57 1f       	adc	r21, r23
   8:	c8 1f       	adc	r28, r24
   a:	d9 1f       	adc	r29, r25
   c:	00 f4       	brcc	.+0      	; R_AVR_7_PCREL .text.libgcc.mul+0x10
   e:	31 96       	adiw	r30, 0x01	; 2 cycles
  10:	08 95       	ret
```

- Taken (`C == 0`): `brcc` = 2 cycles.
- Not taken (`C == 1`): `brcc` (1) + `adiw r30, 1` (2) = 3 cycles (1-cycle carry branch).
- Exact Monte Carlo verification (`random.Random(20261229)`, `N = 200,000` per pair and `N = 20,000` weighted full-operation trials) of the `<__muldi3_6>` carry condition:
  - Call `0x56` (`hi16(a0*b0) + a0*b1 >= 2^32`): `0.000%` across all `u32 * u32` inputs (algebraically impossible).
  - Call `0x70` (`w32 + a1*b0 >= 2^32`):
    - Uniform `u32 * u32`: **`24.922%`**
    - `u32 * u30` / `u30 * u30`: **`25.122%`** / **`6.161%`**
    - Weighted `Scalar.mul` 14x14 (`13 x u32 + 1 x u30` limbs): **`23.724%`**
    - Pure `u28 * u28`: **`1.576%`**
    - Karatsuba `u29 * u29` / `sq8` `u29 * u28`: **`3.096%`** / **`3.160%`**
    - Weighted Karatsuba `Fe.mul` (`128` `u28*u28` + `64` `(u28+u28)*(u28+u28)`): **`2.083%`**

## 5. Limitations

- Static compilation (`zig build-lib`), `avr-size`, `avr-nm`, `avr-objdump -dr`, and analytical/Monte Carlo instruction-model verification only; no `simavr` dynamic execution or physical AVR hardware timing trace was performed.
