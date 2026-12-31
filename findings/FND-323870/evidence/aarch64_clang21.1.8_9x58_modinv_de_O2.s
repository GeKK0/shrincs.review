// aarch64_clang21.1.8_9x58_modinv_de_O2.s
// compiler: Ubuntu clang 21.1.8 --target=aarch64-linux-gnu
// command:  Ubuntu clang 21.1.8 --target=aarch64-linux-gnu -O2
// full:     clang --target=aarch64-linux-gnu -O2 -DUSE_FORCE_WIDEMUL_INT128_STRUCT -S -Irepo/p521/src -Irepo/src probe.c
// source:   rbitcoin-org/libsecp521r1 @ 5576d1da62415864b2046e0e208ad63f89d95258
// probe.c:  #include "int128_impl.h"  + #include "modinv64_impl.h" and three
//           non-static wrappers that call the static helpers (see finding body)
// conditional-branch census for this body is in census.txt (same directory)

p521_modinv64_update_de_62:
	.cfi_startproc
// %bb.0:
	sub	sp, sp, #240
	.cfi_def_cfa_offset 240
	str	x30, [sp, #144]                 // 8-byte Folded Spill
	stp	x28, x27, [sp, #160]            // 16-byte Folded Spill
	stp	x26, x25, [sp, #176]            // 16-byte Folded Spill
	stp	x24, x23, [sp, #192]            // 16-byte Folded Spill
	stp	x22, x21, [sp, #208]            // 16-byte Folded Spill
	stp	x20, x19, [sp, #224]            // 16-byte Folded Spill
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
	ldp	x6, x19, [x2]
	ldr	x21, [x1]
	ldp	x20, x2, [x2, #16]
	ldr	x7, [x0]
	asr	x4, x21, #32
	mov	w12, w21
	str	x3, [sp, #120]                  // 8-byte Folded Spill
	asr	x16, x7, #32
	mov	w9, w19
	mov	w8, w6
	asr	x13, x20, #32
	str	x9, [sp, #96]                   // 8-byte Folded Spill
	mul	x18, x4, x9
	mov	w9, w20
	asr	x15, x6, #32
	str	x8, [sp, #112]                  // 8-byte Folded Spill
	stp	x13, x9, [sp, #80]              // 16-byte Folded Spill
	mul	x9, x16, x9
	mov	w10, w2
	str	x10, [sp, #72]                  // 8-byte Folded Spill
	asr	x27, x2, #32
	asr	x28, x19, #32
	mul	x17, x16, x8
	mov	w8, w7
	str	x15, [sp, #104]                 // 8-byte Folded Spill
	str	x27, [sp, #64]                  // 8-byte Folded Spill
	mul	x5, x8, x15
	stp	x0, x1, [sp, #8]                // 16-byte Folded Spill
	mul	x8, x8, x13
	mul	x10, x4, x10
	umull	x11, w7, w20
	umull	x14, w21, w2
	smull	x13, w16, w13
	mul	x23, x12, x27
	lsr	x22, x11, #32
	lsr	x24, x14, #32
	add	x13, x13, x9, asr #32
	umull	x25, w7, w6
	add	x9, x22, w9, uxtw
	add	x7, x24, w10, uxtw
	umull	x26, w21, w19
	add	x13, x13, x8, asr #32
	add	x8, x9, w8, uxtw
	mul	x22, x12, x28
	add	x9, x7, w23, uxtw
	lsr	x12, x25, #32
	smaddl	x13, w4, w27, x13
	lsr	x7, x26, #32
	bfi	x11, x8, #32, #32
	bfi	x14, x9, #32, #32
	add	x12, x12, w17, uxtw
	lsr	x9, x9, #32
	add	x10, x13, x10, asr #32
	add	x13, x7, w18, uxtw
	adds	x7, x11, x14
	ldr	x11, [x0, #64]
	ldr	x14, [x1, #64]
	add	x10, x10, x23, asr #32
	add	x23, x12, w5, uxtw
	add	x24, x13, w22, uxtw
	add	x8, x10, x8, lsr #32
	asr	x10, x11, #63
	asr	x11, x14, #63
	bfi	x25, x23, #32, #32
	bfi	x26, x24, #32, #32
	adc	x21, x8, x9
	ldr	x8, [x3, #72]
	and	x12, x11, x19
	and	x11, x11, x2
	smull	x2, w16, w15
	and	x9, x10, x6
	adds	x6, x25, x26
	add	x9, x12, x9
	and	x10, x10, x20
	madd	x13, x6, x8, x9
	add	x10, x11, x10
	ldr	x12, [x3]
	add	x11, x2, x17, asr #32
	madd	x8, x7, x8, x10
	mov	w2, w12
	asr	x3, x12, #32
	add	x11, x11, x5, asr #32
	lsr	x5, x24, #32
	smaddl	x11, w4, w28, x11
	and	x16, x13, #0x3fffffffffffffff
	sub	x9, x9, x16
	and	x8, x8, #0x3fffffffffffffff
	asr	x14, x9, #32
	mov	w13, w9
	sub	x8, x10, x8
	add	x10, x11, x18, asr #32
	umull	x9, w9, w12
	asr	x15, x8, #32
	mul	x4, x14, x2
	stp	x13, x28, [sp, #48]             // 16-byte Folded Spill
	add	x10, x10, x22, asr #32
	mov	w16, w8
	add	x28, x1, #8
	umull	x11, w8, w12
	stp	x16, x15, [sp, #24]             // 16-byte Folded Spill
	mul	x12, x15, x2
	add	x8, x10, x23, lsr #32
	lsr	x10, x9, #32
	ldp	x2, x18, [sp, #64]              // 16-byte Folded Reload
	str	x14, [sp, #40]                  // 8-byte Folded Spill
	mul	x13, x13, x3
	lsr	x20, x11, #32
	adc	x8, x8, x5
	add	x10, x10, w4, uxtw
	mul	x19, x16, x3
	add	x5, x20, w12, uxtw
	smaddl	x8, w14, w3, x8
	smaddl	x3, w15, w3, x21
	add	x10, x10, w13, uxtw
	add	x8, x8, x4, asr #32
	add	x4, x5, w19, uxtw
	bfi	x9, x10, #32, #32
	add	x12, x3, x12, asr #32
	lsr	x10, x10, #32
	add	x5, x0, #8
	add	x8, x8, x13, asr #32
	bfi	x11, x4, #32, #32
	adds	x9, x9, x6
	add	x13, x12, x19, asr #32
	lsr	x12, x4, #32
	mov	w6, #8                          // =0x8
	adc	x20, x8, x10
	adds	x8, x11, x7
	ldr	x7, [sp, #56]                   // 8-byte Folded Reload
	adc	x21, x13, x12
	ldp	x4, x19, [sp, #24]              // 16-byte Folded Reload
	extr	x10, x20, x9, #62
	extr	x9, x21, x8, #62
.LBB1_1:                                // =>This Inner Loop Header: Depth=1
	ldr	x8, [x5]
	ldp	x13, x17, [sp, #80]             // 16-byte Folded Reload
	ldp	x14, x15, [sp, #104]            // 16-byte Folded Reload
	str	x9, [sp, #152]                  // 8-byte Folded Spill
	mov	w23, w8
	asr	x8, x8, #32
	ldr	x9, [x28]
	mul	x25, x23, x13
	str	x10, [sp, #136]                 // 8-byte Folded Spill
	ldr	x16, [sp, #96]                  // 8-byte Folded Reload
	asr	x0, x9, #32
	mov	w30, w9
	ldr	x9, [sp, #120]                  // 8-byte Folded Reload
	smull	x13, w8, w13
	mul	x22, x23, x14
	ldr	x10, [x9, x6]
	add	x6, x6, #8
	smull	x14, w8, w14
	add	x13, x13, x21, asr #62
	mul	x26, x8, x17
	mul	x24, x8, x15
	add	x14, x14, x20, asr #62
	mul	x9, x30, x2
	smaddl	x13, w0, w2, x13
	smaddl	x14, w0, w7, x14
	umull	x8, w23, w15
	ldr	x15, [sp, #40]                  // 8-byte Folded Reload
	add	x13, x13, x26, asr #32
	mul	x27, x0, x18
	str	x9, [sp, #128]                  // 8-byte Folded Spill
	mov	w9, w10
	asr	x10, x10, #32
	add	x14, x14, x24, asr #32
	mul	x12, x0, x16
	lsr	x0, x8, #32
	add	x13, x13, x25, asr #32
	add	x14, x14, x22, asr #32
	umull	x23, w23, w17
	add	x24, x0, w24, uxtw
	ldr	x17, [sp, #128]                 // 8-byte Folded Reload
	smaddl	x13, w10, w19, x13
	mul	x11, x30, x7
	add	x22, x24, w22, uxtw
	smaddl	x14, w10, w15, x14
	add	x13, x13, x27, asr #32
	bfi	x8, x22, #32, #32
	mul	x3, x9, x19
	add	x13, x13, x17, asr #32
	mul	x21, x9, x15
	lsr	x15, x23, #32
	add	x14, x14, x12, asr #32
	umull	x20, w30, w18
	add	x15, x15, w26, uxtw
	add	x14, x14, x11, asr #32
	umull	x24, w30, w16
	ldr	x16, [sp, #48]                  // 8-byte Folded Reload
	add	x13, x13, x3, asr #32
	mul	x1, x10, x4
	add	x15, x15, w25, uxtw
	lsr	x26, x20, #32
	add	x14, x14, x21, asr #32
	umull	x0, w9, w4
	bfi	x23, x15, #32, #32
	mul	x10, x10, x16
	add	x26, x26, w27, uxtw
	lsr	x27, x24, #32
	umull	x9, w9, w16
	lsr	x25, x0, #32
	add	x13, x13, x1, asr #32
	add	x12, x27, w12, uxtw
	add	x26, x26, w17, uxtw
	add	x3, x25, w3, uxtw
	add	x13, x13, x15, lsr #32
	lsr	x25, x9, #32
	add	x14, x14, x10, asr #32
	add	x11, x12, w11, uxtw
	add	x1, x3, w1, uxtw
	add	x13, x13, x26, lsr #32
	bfi	x20, x26, #32, #32
	add	x3, x25, w21, uxtw
	add	x12, x14, x22, lsr #32
	ldr	x14, [sp, #152]                 // 8-byte Folded Reload
	lsr	x15, x1, #32
	bfi	x24, x11, #32, #32
	bfi	x0, x1, #32, #32
	add	x10, x3, w10, uxtw
	adds	x14, x23, x14
	add	x11, x12, x11, lsr #32
	adc	x13, x13, x15
	ldr	x15, [sp, #136]                 // 8-byte Folded Reload
	lsr	x12, x10, #32
	bfi	x9, x10, #32, #32
	adds	x8, x8, x15
	adc	x11, x11, x12
	adds	x8, x8, x24
	cset	w10, hs
	adds	x12, x14, x20
	cset	w14, hs
	adds	x8, x8, x9
	adc	x20, x11, x10
	adds	x9, x12, x0
	and	x10, x8, #0x3fffffffffffffff
	adc	x21, x13, x14
	stur	x10, [x5, #-8]
	extr	x10, x20, x8, #62
	and	x8, x9, #0x3fffffffffffffff
	extr	x9, x21, x9, #62
	cmp	x6, #72
	stur	x8, [x28, #-8]
	add	x28, x28, #8
	add	x5, x5, #8
	b.ne	.LBB1_1
// %bb.2:
	ldp	x11, x8, [sp, #8]               // 16-byte Folded Reload
	ldr	x30, [sp, #144]                 // 8-byte Folded Reload
	ldp	x20, x19, [sp, #224]            // 16-byte Folded Reload
	ldp	x22, x21, [sp, #208]            // 16-byte Folded Reload
	ldp	x24, x23, [sp, #192]            // 16-byte Folded Reload
	str	x10, [x11, #64]
	str	x9, [x8, #64]
	ldp	x26, x25, [sp, #176]            // 16-byte Folded Reload
	ldp	x28, x27, [sp, #160]            // 16-byte Folded Reload
	add	sp, sp, #240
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
.Lfunc_end1:
	.size	p521_modinv64_update_de_62, .Lfunc_end1-p521_modinv64_update_de_62
	.cfi_endproc
                                        // -- End function
	.globl	w_fg                            // -- Begin function w_fg
	.p2align	2
	.type	w_fg,@function

