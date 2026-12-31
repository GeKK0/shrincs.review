// sh4_gcc13.3.0_9x58_modinv_fg_Os.s
// compiler: ./tc/usr/bin/sh4-linux-gnu-gcc-13
// command:  sh4-linux-gnu-gcc-13 -m4 -Os
// full:     ./tc/usr/bin/sh4-linux-gnu-gcc-13 -m4 -Os -DUSE_FORCE_WIDEMUL_INT128_STRUCT -S -Irepo/p521/src -Irepo/src probe.c
// source:   rbitcoin-org/libsecp521r1 @ 5576d1da62415864b2046e0e208ad63f89d95258
// probe.c:  #include "int128_impl.h"  + #include "modinv64_impl.h" and three
//           non-static wrappers that call the static helpers (see finding body)
// conditional-branch census for this body is in census.txt (same directory)

p521_modinv64_update_fg_62:
	mov.l	r8,@-r15
	mov	r4,r8
	mov.l	r9,@-r15
	mov.l	r10,@-r15
	mov	r5,r10
	mov.l	r11,@-r15
	mov.l	r12,@-r15
	mov.l	r13,@-r15
	mov.l	r14,@-r15
	mov	r8,r14
	sts.l	pr,@-r15
	mov.l	@r6,r1
	add	#-84,r15
	mov.l	@(4,r6),r2
	mov.l	r1,@(20,r15)
	mov.l	@(8,r6),r1
	mov.l	r2,@(24,r15)
	mov.l	@(12,r6),r2
	mov.l	r1,@(28,r15)
	mov.l	@(16,r6),r1
	mov.l	r2,@(32,r15)
	mov.l	@(20,r6),r2
	mov.l	r1,@(36,r15)
	mov.l	@(24,r6),r1
	mov.l	r2,@(40,r15)
	mov.l	@(28,r6),r2
	mov.l	r1,@(44,r15)
	mov.l	.L15,r11
	mov.l	r2,@(48,r15)
	mov.l	@r4,r2
	mov.l	@(4,r4),r3
	mov	r15,r4
	mov.l	@r5,r12
	add	#52,r4
	mov.l	@(4,r5),r13
	mov.l	@(24,r15),r6
	mov.l	r2,@r15
	mov.l	r3,@(4,r15)
	mov.l	r2,@(16,r15)
	mov.l	r3,@(12,r15)
	jsr	@r11
	mov.l	@(20,r15),r5
	mov.l	.L16,r9
	mov	r15,r4
	mov.l	@(28,r15),r5
	add	#52,r4
	mov.l	@(32,r15),r6
	mov.l	r12,@r15
	jsr	@r9
	mov.l	r13,@(4,r15)
	mov.l	@(16,r15),r2
	mov	r15,r4
	mov.l	@(12,r15),r3
	add	#68,r4
	mov.l	r2,@r15
	mov.l	r3,@(4,r15)
	mov.l	@(36,r15),r5
	jsr	@r11
	mov.l	@(40,r15),r6
	mov.l	@(44,r15),r5
	mov	r15,r4
	mov.l	@(48,r15),r6
	add	#68,r4
	mov.l	r12,@r15
	jsr	@r9
	mov.l	r13,@(4,r15)
	mov.l	.L18,r11
	mov	r15,r4
	jsr	@r11
	add	#52,r4
	mov	r15,r4
	jsr	@r11
	add	#68,r4
	mov	r8,r7
	add	#64,r7
	mov	r10,r11
.L13:
	mov.l	@(8,r14),r2
	mov	r15,r4
	mov.l	@(12,r14),r3
	add	#52,r4
	mov.l	@(8,r11),r12
	mov.l	@(12,r11),r13
	mov.l	@(20,r15),r5
	mov.l	r7,@(8,r15)
	mov.l	r2,@r15
	mov.l	r3,@(4,r15)
	mov.l	r2,@(16,r15)
	mov.l	r3,@(12,r15)
	jsr	@r9
	mov.l	@(24,r15),r6
	mov.l	@(28,r15),r5
	mov	r15,r4
	mov.l	@(32,r15),r6
	add	#52,r4
	mov.l	r12,@r15
	jsr	@r9
	mov.l	r13,@(4,r15)
	mov.l	@(16,r15),r2
	mov	r15,r4
	mov.l	@(12,r15),r3
	add	#68,r4
	mov.l	r2,@r15
	mov.l	r3,@(4,r15)
	mov.l	@(36,r15),r5
	jsr	@r9
	mov.l	@(40,r15),r6
	mov.l	@(44,r15),r5
	mov	r15,r4
	mov.l	@(48,r15),r6
	add	#68,r4
	mov.l	r12,@r15
	jsr	@r9
	mov.l	r13,@(4,r15)
	mov.l	.L18,r12
	mov	r15,r4
	mov.l	.L20,r1
	add	#52,r4
	mov.l	@(56,r15),r2
	mov.l	@(52,r15),r3
	and	r1,r2
	mov.l	r3,@r14
	mov.l	r2,@(4,r14)
	jsr	@r12
	add	#8,r14
	mov	#64,r2
	mov.l	.L20,r1
	add	r15,r2
	mov	r15,r4
	mov.l	@(4,r2),r3
	add	#68,r4
	mov.l	@(8,r2),r2
	mov.l	r3,@r11
	and	r1,r2
	mov.l	r2,@(4,r11)
	jsr	@r12
	add	#8,r11
	mov.l	@(8,r15),r7
	cmp/eq	r7,r14
	bf/s	.L13
	mov.l	@(52,r15),r2
	mov	#68,r1
	mov.l	@(56,r15),r3
	add	#64,r8
	add	r15,r1
	mov.l	r2,@(0,r8)
	mov.l	r3,@(4,r8)
	add	#64,r10
	mov.l	@(0,r1),r2
	mov.l	@(4,r1),r3
	mov.l	r2,@(0,r10)
	mov.l	r3,@(4,r10)
	add	#84,r15
	lds.l	@r15+,pr
	mov.l	@r15+,r14
	mov.l	@r15+,r13
	mov.l	@r15+,r12
	mov.l	@r15+,r11
	mov.l	@r15+,r10
	mov.l	@r15+,r9
	rts	
	mov.l	@r15+,r8
.L21:
	.align 2
.L15:
	.long	secp256k1_i128_mul
.L16:
	.long	secp256k1_i128_accum_mul
.L18:
	.long	secp256k1_i128_rshift.part.0.constprop.0
.L20:
	.long	1073741823
	.size	p521_modinv64_update_fg_62, .-p521_modinv64_update_fg_62
	.align 1
	.type	p521_modinv64_update_de_62, @function

