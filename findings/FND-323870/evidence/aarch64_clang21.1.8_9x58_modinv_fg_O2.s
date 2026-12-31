// aarch64_clang21.1.8_9x58_modinv_fg_O2.s
// compiler: Ubuntu clang 21.1.8 --target=aarch64-linux-gnu
// command:  Ubuntu clang 21.1.8 --target=aarch64-linux-gnu -O2
// full:     clang --target=aarch64-linux-gnu -O2 -DUSE_FORCE_WIDEMUL_INT128_STRUCT -S -Irepo/p521/src -Irepo/src probe.c
// source:   rbitcoin-org/libsecp521r1 @ 5576d1da62415864b2046e0e208ad63f89d95258
// probe.c:  #include "int128_impl.h"  + #include "modinv64_impl.h" and three
//           non-static wrappers that call the static helpers (see finding body)
// conditional-branch census for this body is in census.txt (same directory)

p521_modinv64_update_fg_62:
	.cfi_startproc
// %bb.0:
	str	x30, [sp, #-96]!                // 8-byte Folded Spill
	.cfi_def_cfa_offset 96
	stp	x28, x27, [sp, #16]             // 16-byte Folded Spill
	stp	x26, x25, [sp, #32]             // 16-byte Folded Spill
	stp	x24, x23, [sp, #48]             // 16-byte Folded Spill
	stp	x22, x21, [sp, #64]             // 16-byte Folded Spill
	stp	x20, x19, [sp, #80]             // 16-byte Folded Spill
	.cfi_offset w19, -8
	.cfi_offset w20, -16
	.cfi_offset w21, -24
	.cfi_offset w22, -32
	.cfi_offset w23, -40
	.cfi_offset w24, -48
	.cfi_offset w25, -56
	.cfi_offset w26, -64
	.cfi_offset w27, -72
	.cfi_offset w28, -80
	.cfi_offset w30, -96
	mov	x8, x0
	ldp	x17, x4, [x2]
	ldr	x3, [x8], #8
	str	x1, [sp, #8]                    // 8-byte Folded Spill
	ldp	x22, x2, [x2, #16]
	mov	x9, x1
	asr	x19, x3, #32
	mov	w11, w17
	asr	x1, x17, #32
	ldr	x5, [x9], #8
	mov	w16, w3
	mul	x21, x19, x11
	mov	w14, w22
	asr	x15, x22, #32
	asr	x6, x5, #32
	mov	w12, w4
	asr	x13, x4, #32
	mul	x24, x19, x14
	mov	w23, w5
	mul	x18, x16, x1
	smull	x28, w19, w1
	mul	x25, x16, x15
	mov	w16, w2
	umull	x27, w3, w17
	asr	x17, x2, #32
	smull	x19, w19, w15
	mul	x20, x6, x12
	umull	x4, w5, w4
	add	x19, x19, x24, asr #32
	umull	x2, w5, w2
	add	x5, x28, x21, asr #32
	mul	x26, x6, x16
	add	x19, x19, x25, asr #32
	add	x5, x5, x18, asr #32
	umull	x3, w3, w22
	lsr	x22, x27, #32
	mul	x7, x23, x13
	add	x21, x22, w21, uxtw
	lsr	x22, x4, #32
	mul	x23, x23, x17
	lsr	x28, x3, #32
	add	x18, x21, w18, uxtw
	add	x21, x22, w20, uxtw
	smaddl	x5, w6, w13, x5
	smaddl	x6, w6, w17, x19
	lsr	x19, x2, #32
	add	x21, x21, w7, uxtw
	bfi	x27, x18, #32, #32
	add	x5, x5, x20, asr #32
	add	x20, x28, w24, uxtw
	add	x19, x19, w26, uxtw
	add	x6, x6, x26, asr #32
	bfi	x4, x21, #32, #32
	add	x5, x5, x7, asr #32
	add	x7, x20, w25, uxtw
	add	x19, x19, w23, uxtw
	add	x6, x6, x23, asr #32
	lsr	x20, x21, #32
	adds	x21, x27, x4
	add	x18, x5, x18, lsr #32
	bfi	x3, x7, #32, #32
	bfi	x2, x19, #32, #32
	lsr	x4, x19, #32
	add	x6, x6, x7, lsr #32
	adc	x5, x18, x20
	adds	x18, x3, x2
	adc	x4, x6, x4
	extr	x3, x5, x21, #62
	extr	x2, x4, x18, #62
	mov	w18, #8                         // =0x8
.LBB3_1:                                // =>This Inner Loop Header: Depth=1
	ldr	x6, [x8]
	ldr	x19, [x9]
	asr	x21, x6, #32
	asr	x24, x19, #32
	mov	w7, w6
	mul	x6, x7, x1
	mov	w23, w19
	smull	x27, w21, w1
	mul	x22, x21, x11
	mul	x25, x21, x14
	add	x5, x27, x5, asr #62
	smull	x21, w21, w15
	smaddl	x5, w24, w13, x5
	umull	x27, w7, w11
	add	x4, x21, x4, asr #62
	mul	x20, x24, x12
	add	x5, x5, x22, asr #32
	mul	x26, x7, x15
	add	x5, x5, x6, asr #32
	smaddl	x4, w24, w17, x4
	umull	x21, w23, w12
	add	x5, x5, x20, asr #32
	mul	x19, x23, x13
	add	x4, x4, x25, asr #32
	mul	x28, x24, x16
	lsr	x24, x27, #32
	add	x4, x4, x26, asr #32
	umull	x7, w7, w14
	add	x22, x24, w22, uxtw
	lsr	x24, x21, #32
	umull	x30, w23, w16
	add	x5, x5, x19, asr #32
	mul	x23, x23, x17
	add	x6, x22, w6, uxtw
	add	x20, x24, w20, uxtw
	lsr	x10, x7, #32
	add	x4, x4, x28, asr #32
	lsr	x22, x30, #32
	add	x19, x20, w19, uxtw
	bfi	x27, x6, #32, #32
	add	x10, x10, w25, uxtw
	add	x5, x5, x6, lsr #32
	add	x20, x22, w28, uxtw
	bfi	x21, x19, #32, #32
	adds	x3, x27, x3
	add	x10, x10, w26, uxtw
	add	x4, x4, x23, asr #32
	add	x5, x5, x19, lsr #32
	add	x6, x20, w23, uxtw
	bfi	x7, x10, #32, #32
	add	x10, x4, x10, lsr #32
	cset	w4, hs
	adds	x3, x3, x21
	bfi	x30, x6, #32, #32
	adc	x5, x5, x4
	adds	x2, x7, x2
	add	x10, x10, x6, lsr #32
	cset	w4, hs
	adds	x2, x2, x30
	and	x6, x3, #0x3fffffffffffffff
	adc	x4, x10, x4
	extr	x3, x5, x3, #62
	and	x10, x2, #0x3fffffffffffffff
	extr	x2, x4, x2, #62
	stur	x6, [x8, #-8]
	subs	x18, x18, #1
	stur	x10, [x9, #-8]
	add	x9, x9, #8
	add	x8, x8, #8
	b.ne	.LBB3_1
// %bb.2:
	ldr	x8, [sp, #8]                    // 8-byte Folded Reload
	ldp	x20, x19, [sp, #80]             // 16-byte Folded Reload
	ldp	x22, x21, [sp, #64]             // 16-byte Folded Reload
	str	x3, [x0, #64]
	str	x2, [x8, #64]
	ldp	x24, x23, [sp, #48]             // 16-byte Folded Reload
	ldp	x26, x25, [sp, #32]             // 16-byte Folded Reload
	ldp	x28, x27, [sp, #16]             // 16-byte Folded Reload
	ldr	x30, [sp], #96                  // 8-byte Folded Reload
	.cfi_def_cfa_offset 0
	.cfi_restore w19
	.cfi_restore w20
	.cfi_restore w21
	.cfi_restore w22
	.cfi_restore w23
	.cfi_restore w24
	.cfi_restore w25
	.cfi_restore w26
	.cfi_restore w27
	.cfi_restore w28
	.cfi_restore w30
	ret
.Lfunc_end3:
	.size	p521_modinv64_update_fg_62, .Lfunc_end3-p521_modinv64_update_fg_62
	.cfi_endproc
                                        // -- End function

