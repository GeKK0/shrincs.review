// sh4_gcc13.3.0_9x58_accum_mul_Os.s
// compiler: ./tc/usr/bin/sh4-linux-gnu-gcc-13
// command:  sh4-linux-gnu-gcc-13 -m4 -Os
// full:     ./tc/usr/bin/sh4-linux-gnu-gcc-13 -m4 -Os -DUSE_FORCE_WIDEMUL_INT128_STRUCT -S -Irepo/p521/src -Irepo/src probe.c
// source:   rbitcoin-org/libsecp521r1 @ 5576d1da62415864b2046e0e208ad63f89d95258
// probe.c:  #include "int128_impl.h"  + #include "modinv64_impl.h" and three
//           non-static wrappers that call the static helpers (see finding body)
// conditional-branch census for this body is in census.txt (same directory)

secp256k1_i128_accum_mul:
	mov.l	r8,@-r15
	mov	r4,r8
	mov.l	r9,@-r15
	mov	r5,r4
	mov.l	r10,@-r15
	mov	r6,r5
	mov.l	r11,@-r15
	sts.l	pr,@-r15
	mov.l	.L6,r0
	add	#-12,r15
	mov	r15,r9
	add	#4,r9
	mov.l	@(36,r15),r7
	mov.l	@(32,r15),r6
	jsr	@r0
	mov.l	r9,@r15
	mov.l	@r8,r7
	mov	r1,r3
	clrt
	mov.l	@(4,r8),r1
	mov	r0,r2
	mov	r2,r10
	addc	r7,r10
	mov	r3,r11
	addc	r1,r11
	mov.l	r10,@r8
	cmp/eq	r11,r3
	bf/s	0f
	cmp/hi	r11,r3
	cmp/hi	r10,r2
0:
	mov.l	@r9,r3
	mov.l	@(4,r9),r2
	movt	r7
	clrt
	addc	r3,r7
	mov.l	@(8,r8),r3
	mov	#0,r1
	mov.l	r11,@(4,r8)
	addc	r2,r1
	mov.l	@(12,r8),r2
	clrt
	addc	r7,r3
	addc	r1,r2
	mov.l	r3,@(8,r8)
	mov.l	r2,@(12,r8)
	add	#12,r15
	lds.l	@r15+,pr
	mov.l	@r15+,r11
	mov.l	@r15+,r10
	mov.l	@r15+,r9
	rts	
	mov.l	@r15+,r8
.L7:
	.align 2
.L6:
	.long	secp256k1_mul128
	.size	secp256k1_i128_accum_mul, .-secp256k1_i128_accum_mul
	.align 1
	.type	secp256k1_memzero_explicit, @function

