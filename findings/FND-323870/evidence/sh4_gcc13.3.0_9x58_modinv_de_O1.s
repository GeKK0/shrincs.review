// sh4_gcc13.3.0_9x58_modinv_de_O1.s
// compiler: ./tc/usr/bin/sh4-linux-gnu-gcc-13
// command:  sh4-linux-gnu-gcc-13 -m4 -O1
// full:     ./tc/usr/bin/sh4-linux-gnu-gcc-13 -m4 -O1 -DUSE_FORCE_WIDEMUL_INT128_STRUCT -S -Irepo/p521/src -Irepo/src probe.c
// source:   rbitcoin-org/libsecp521r1 @ 5576d1da62415864b2046e0e208ad63f89d95258
// probe.c:  #include "int128_impl.h"  + #include "modinv64_impl.h" and three
//           non-static wrappers that call the static helpers (see finding body)
// conditional-branch census for this body is in census.txt (same directory)

p521_modinv64_update_de_62:
	mov.l	r8,@-r15
	mov.l	r9,@-r15
	mov.l	r10,@-r15
	mov.l	r11,@-r15
	mov.l	r12,@-r15
	mov.l	r13,@-r15
	mov.l	r14,@-r15
	mov.w	.L24,r1
	sub	r1,r15
	mov.w	.L46,r0
	add	r15,r0
	mov.l	r4,@(24,r0)
	mov.l	r5,@(28,r0)
	mov.w	.L43,r1
	add	r15,r1
	mov.l	r7,@(12,r1)
	mov.l	@r6,r3
	mov	#124,r2
	add	r15,r2
	mov.l	r3,@(48,r2)
	mov.l	@(4,r6),r4
	mov.l	r4,@(32,r2)
	mov.l	@(8,r6),r5
	mov.l	r5,@(52,r2)
	mov.l	@(12,r6),r7
	mov.l	r7,@(36,r2)
	mov.l	@(16,r6),r8
	mov.l	r8,@(56,r2)
	mov.l	@(20,r6),r9
	mov.l	r9,@(40,r2)
	mov.l	@(24,r6),r10
	mov.l	r10,@(60,r2)
	mov.l	@(28,r6),r6
	mov.l	r6,@(44,r2)
	mov.l	@(24,r0),r1
	add	#64,r1
	mov.l	@(4,r1),r2
	mov	#0,r1
	cmp/gt	r2,r1
	subc	r11,r11
	mov.l	@(28,r0),r2
	add	#64,r2
	mov.l	@(4,r2),r2
	cmp/gt	r2,r1
	subc	r13,r13
	mov.l	@(24,r0),r0
	mov.l	@r0,r3
	mov.l	@(4,r0),r1
	mov.l	r1,@(4,r15)
	mov.w	.L27,r0
	mov.l	@(r0,r15),r2
	mov.l	@r2,r1
	mov.l	@(4,r2),r4
	mov.l	r4,@r15
	mov	#0,r2
	mov.w	.L28,r0
	mov.l	@(r0,r15),r5
	dmulu.l	r3,r5
	sts	macl,r7
	mov.w	.L43,r6
	add	r15,r6
	mov.l	r7,@(0,r6)
	sts	mach,r7
	mov.l	@(4,r15),r8
	cmp/gt	r8,r2
	subc	r9,r9
	mov.l	r9,@(24,r6)
	mul.l	r5,r9
	sts	macl,r6
	dmulu.l	r8,r5
	sts	macl,r8
	sts	mach,r5
	add	r6,r5
	mov.w	.L47,r9
	add	r15,r9
	mov.l	r5,@(16,r9)
	add	#72,r0
	add	#-88,r0
	mov.l	@(r0,r15),r0
	cmp/gt	r0,r2
	subc	r4,r4
	mov.l	r4,@(44,r9)
	mul.l	r3,r4
	sts	macl,r6
	dmulu.l	r0,r3
	sts	macl,r0
	sts	mach,r9
	add	r6,r9
	mov.w	.L47,r10
	add	r15,r10
	mov.l	r9,@(20,r10)
	mov.w	.L43,r4
	add	r15,r4
	mov.l	r9,@(60,r4)
	mov	#0,r5
	mov	r7,r4
	mov	#0,r6
	mov	r8,r7
	clrt
	addc	r4,r7
	addc	r5,r6
	clrt
	addc	r0,r7
	addc	r5,r6
	mov.l	r6,@(60,r10)
	mov.w	.L33,r0
	mov.l	@(r0,r15),r5
	dmulu.l	r1,r5
	sts	macl,r8
	sts	mach,r5
	mov.l	@r15,r6
	cmp/gt	r6,r2
	subc	r10,r10
	add	#40,r0
	mov.l	r10,@(r0,r15)
	add	#-40,r0
	mov.l	@(r0,r15),r0
	mul.l	r0,r10
	sts	macl,r6
	mov.l	@r15,r4
	dmulu.l	r4,r0
	sts	macl,r10
	sts	mach,r0
	mov.w	.L47,r9
	add	r15,r9
	add	r6,r0
	mov.l	r0,@(24,r9)
	mov.l	r0,@(0,r9)
	mov.w	.L35,r0
	mov.l	@(r0,r15),r4
	cmp/gt	r4,r2
	subc	r6,r6
	mov.l	r6,@(48,r9)
	mul.l	r1,r6
	sts	macl,r6
	dmulu.l	r4,r1
	sts	mach,r4
	add	#92,r0
	add	r15,r0
	add	r6,r4
	mov.l	r4,@(28,r0)
	mov.l	r4,@(4,r0)
	mov	#0,r6
	mov	r5,r4
	mov	#0,r0
	mov	r10,r5
	clrt
	addc	r4,r5
	addc	r0,r6
	sts	macl,r4
	clrt
	addc	r5,r4
	addc	r0,r6
	mov.w	.L36,r0
	mov.l	r6,@(r0,r15)
	mov	#0,r5
	mov	r4,r6
	mov	#0,r4
	clrt
	addc	r8,r5
	mov	#124,r8
	add	r15,r8
	mov.l	r5,@(8,r8)
	addc	r4,r6
	mov.l	r6,@(12,r8)
	mov	#0,r5
	mov	r7,r6
	mov	#0,r7
	mov.w	.L43,r0
	mov.l	@(r0,r15),r4
	clrt
	addc	r4,r5
	addc	r7,r6
	clrt
	mov.l	@(8,r8),r10
	addc	r5,r10
	mov.l	r10,@(8,r15)
	mov.l	@(12,r8),r0
	addc	r6,r0
	mov.l	r0,@(12,r15)
	mov.l	@(56,r8),r4
	dmulu.l	r3,r4
	sts	macl,r9
	sts	mach,r7
	mov.w	.L38,r0
	mov.l	@(r0,r15),r5
	mul.l	r4,r5
	sts	macl,r6
	mov.l	@(4,r15),r8
	dmulu.l	r8,r4
	sts	macl,r4
	sts	mach,r0
	add	r6,r0
	mov.w	.L46,r5
	add	r15,r5
	mov.l	r0,@(0,r5)
	mov.w	.L43,r6
	add	r15,r6
	mov.l	r0,@(40,r6)
	mov.w	.L41,r0
	mov.l	@(r0,r15),r8
	cmp/gt	r8,r2
	subc	r0,r0
	mov.w	.L47,r10
	add	r15,r10
	mov.l	r0,@(40,r10)
	mul.l	r3,r0
	sts	macl,r6
	dmulu.l	r3,r8
	sts	macl,r0
	sts	mach,r10
	add	r6,r10
	mov.l	r10,@(4,r5)
	mov.w	.L43,r3
	add	r15,r3
	mov.l	r10,@(52,r3)
	mov	#0,r6
	mov	r7,r5
	mov	#0,r7
	mov	r4,r3
	clrt
	addc	r5,r3
	addc	r6,r7
	clrt
	addc	r0,r3
	addc	r6,r7
	mov.w	.L44,r0
	mov.l	r7,@(r0,r15)
	mov.w	.L45,r0
	mov.l	@(r0,r15),r5
	dmulu.l	r5,r1
	sts	macl,r4
	sts	mach,r7
	add	#32,r0
	mov.l	@(r0,r15),r8
	mul.l	r5,r8
	sts	macl,r6
	mov.l	@r15,r0
	dmulu.l	r5,r0
	sts	macl,r0
	sts	mach,r8
	add	r6,r8
	mov.w	.L46,r10
	add	r15,r10
	mov.l	r8,@(8,r10)
	mov.w	.L47,r5
	add	r15,r5
	mov.l	r8,@(8,r5)
	mov	#124,r6
	add	r15,r6
	mov.l	@(44,r6),r6
	cmp/gt	r6,r2
	subc	r8,r8
	mov.l	r8,@(52,r5)
	mul.l	r1,r8
	sts	macl,r6
	mov	#124,r10
	add	r15,r10
	mov.l	@(44,r10),r10
	dmulu.l	r10,r1
	sts	mach,r1
	bra	.L23
	add	r6,r1
	.align 1
.L24:
	.short	364
.L46:
	.short	316
.L43:
	.short	188
.L27:
	.short	344
.L28:
	.short	172
.L47:
	.short	252
.L33:
	.short	176
.L35:
	.short	160
.L36:
	.short	348
.L38:
	.short	212
.L41:
	.short	164
.L44:
	.short	332
.L45:
	.short	184
	.align 1
.L23:
	mov.w	.L64,r5
	add	r15,r5
	mov.l	r1,@(12,r5)
	mov.w	.L66,r6
	add	r15,r6
	mov.l	r1,@(12,r6)
	mov	#0,r1
	mov	r7,r6
	mov	#0,r5
	mov	r0,r7
	clrt
	addc	r6,r7
	addc	r5,r1
	sts	macl,r6
	clrt
	addc	r7,r6
	addc	r5,r1
	mov.w	.L51,r0
	mov.l	r1,@(r0,r15)
	mov	#0,r7
	mov	r6,r1
	mov	#0,r6
	clrt
	addc	r4,r7
	mov	#64,r8
	add	r15,r8
	mov.l	r7,@(0,r8)
	addc	r6,r1
	mov.l	r1,@(4,r8)
	mov	#0,r7
	mov	r3,r1
	mov	#0,r3
	clrt
	addc	r9,r7
	addc	r3,r1
	clrt
	mov.l	@(0,r8),r9
	addc	r7,r9
	mov.l	r9,@(16,r15)
	mov.l	@(4,r8),r10
	addc	r1,r10
	mov.l	r10,@(20,r15)
	mov.w	.L52,r0
	mov.l	@(r0,r15),r1
	add	#64,r1
	mov.l	@(8,r1),r6
	mov.l	@(12,r1),r4
	mov.l	@(8,r15),r1
	mul.l	r1,r4
	sts	macl,r1
	mov.l	@(12,r15),r3
	mul.l	r3,r6
	sts	macl,r3
	add	r3,r1
	mov.l	@(8,r15),r5
	dmulu.l	r5,r6
	sts	macl,r5
	sts	mach,r7
	add	r1,r7
	mov	#124,r8
	add	r15,r8
	mov.l	@(48,r8),r1
	and	r11,r1
	mov.l	@(32,r8),r3
	and	r11,r3
	mov	#124,r9
	add	r15,r9
	mov.l	@(52,r9),r8
	and	r13,r8
	mov.l	@(36,r9),r0
	and	r13,r0
	clrt
	addc	r8,r1
	addc	r0,r3
	mov.l	@(16,r15),r10
	mul.l	r10,r4
	sts	macl,r4
	mov.l	@(20,r15),r0
	mul.l	r0,r6
	sts	macl,r0
	add	r0,r4
	dmulu.l	r10,r6
	sts	macl,r8
	mov.w	.L53,r0
	mov.l	r8,@(r0,r15)
	sts	mach,r10
	add	r4,r10
	mov.l	r10,@(4,r9)
	mov.l	@(56,r9),r4
	and	r11,r4
	mov.l	@(40,r9),r6
	and	r11,r6
	mov.l	@(60,r9),r8
	and	r13,r8
	mov.l	@(44,r9),r0
	and	r13,r0
	clrt
	addc	r8,r4
	mov.w	.L65,r12
	add	r15,r12
	mov.l	r4,@(20,r12)
	mov	r6,r11
	addc	r0,r11
	mov.l	@(12,r12),r13
	mov.l	@r13,r9
	mov.l	@(4,r13),r14
	clrt
	negc	r5,r6
	mov.w	.L64,r0
	add	r15,r0
	mov.l	r6,@(20,r0)
	mov.w	.L66,r4
	add	r15,r4
	mov.l	r6,@(32,r4)
	dmulu.l	r6,r9
	sts	macl,r8
	mov.l	r8,@(40,r0)
	sts	mach,r4
	clrt
	addc	r1,r5
	addc	r3,r7
	mov.l	.L57,r0
	and	r7,r0
	clrt
	subc	r5,r1
	mov	r3,r10
	subc	r0,r10
	mov.l	r10,@(0,r12)
	cmp/gt	r10,r2
	subc	r13,r13
	mov.w	.L66,r12
	add	r15,r12
	mov.l	r13,@(56,r12)
	mul.l	r9,r13
	sts	macl,r1
	dmulu.l	r10,r9
	sts	macl,r5
	sts	mach,r0
	mov	r1,r3
	add	r0,r3
	mov	r3,r0
	cmp/gt	r14,r2
	subc	r13,r13
	mul.l	r6,r13
	sts	macl,r1
	dmulu.l	r14,r6
	sts	mach,r8
	mov	r1,r12
	add	r8,r12
	mov	#0,r1
	mov	r4,r7
	mov	#0,r4
	sts	macl,r3
	clrt
	addc	r7,r3
	addc	r4,r1
	mov	#0,r6
	mov	r5,r7
	clrt
	addc	r3,r7
	addc	r6,r1
	mov.w	.L64,r4
	add	r15,r4
	mov.l	r1,@(44,r4)
	mov	#0,r3
	mov	r7,r1
	mov	#0,r7
	mov.l	@(40,r4),r6
	clrt
	addc	r6,r3
	mov	#64,r5
	add	r15,r5
	mov.l	r3,@(8,r5)
	addc	r7,r1
	mov.l	r1,@(12,r5)
	clrt
	mov.l	@(8,r15),r7
	addc	r3,r7
	mov.w	.L65,r6
	add	r15,r6
	mov.l	r7,@(32,r6)
	mov.l	@(12,r15),r7
	addc	r1,r7
	mov.l	r7,@(36,r6)
	mov.l	@(28,r6),r4
	mov	#124,r3
	add	r15,r3
	mov.l	@(36,r3),r3
	mul.l	r3,r4
	sts	macl,r3
	mov.w	.L66,r4
	add	r15,r4
	mov.l	@(48,r4),r4
	mov.l	@r15,r5
	mul.l	r5,r4
	sts	macl,r1
	add	r1,r3
	mov	#124,r6
	add	r15,r6
	mov.l	@(36,r6),r6
	dmulu.l	r6,r5
	sts	macl,r6
	sts	mach,r1
	add	r3,r1
	mov.w	.L66,r3
	add	r15,r3
	mov.l	@(24,r3),r7
	cmp/gt	r7,r2
	subc	r3,r3
	clrt
	addc	r7,r6
	addc	r3,r1
	mov.w	.L66,r5
	add	r15,r5
	mov.l	@(28,r5),r7
	cmp/gt	r7,r2
	subc	r3,r3
	clrt
	addc	r7,r6
	addc	r3,r1
	mov	#0,r3
	mov.w	.L64,r4
	add	r15,r4
	mov.l	@(32,r4),r7
	clrt
	mov	r6,r5
	addc	r7,r5
	addc	r3,r1
	mov	#124,r4
	add	r15,r4
	mov.l	@(8,r4),r6
	mov.l	@(12,r4),r7
	mov.l	@(8,r15),r3
	mov.l	@(12,r15),r4
	cmp/eq	r4,r7
	bf/s	0f
	cmp/hi	r4,r7
	cmp/hi	r3,r6
0:
	movt	r7
	mov	#0,r3
	clrt
	mov	r5,r6
	addc	r7,r6
	addc	r3,r1
	mov.w	.L65,r5
	add	r15,r5
	mov.l	@(24,r5),r7
	mov	#124,r5
	add	r15,r5
	mov.l	@(32,r5),r5
	mul.l	r5,r7
	sts	macl,r7
	mov.w	.L66,r3
	add	r15,r3
	bra	.L48
	mov.l	@(44,r3),r3
	.align 1
.L64:
	.short	316
.L66:
	.short	252
.L51:
	.short	352
.L52:
	.short	200
.L53:
	.short	204
.L65:
	.short	188
.L67:
	.align 2
.L57:
	.long	1073741823
	.align 1
.L48:
	mov.l	@(4,r15),r4
	mul.l	r4,r3
	sts	macl,r3
	add	r3,r7
	dmulu.l	r5,r4
	sts	macl,r5
	sts	mach,r3
	add	r7,r3
	mov.w	.L86,r7
	add	r15,r7
	mov.l	@(16,r7),r4
	cmp/gt	r4,r2
	subc	r7,r7
	clrt
	addc	r4,r5
	addc	r7,r3
	mov.w	.L86,r7
	add	r15,r7
	mov.l	@(20,r7),r4
	cmp/gt	r4,r2
	subc	r7,r7
	clrt
	addc	r4,r5
	addc	r7,r3
	mov.w	.L86,r4
	add	r15,r4
	mov.l	@(60,r4),r7
	mov	#0,r4
	clrt
	addc	r5,r7
	addc	r4,r3
	clrt
	addc	r6,r7
	mov.l	r7,@(8,r15)
	addc	r1,r3
	mov.w	.L86,r5
	add	r15,r5
	mov.l	@(56,r5),r5
	mul.l	r14,r5
	sts	macl,r5
	mul.l	r10,r13
	sts	macl,r1
	add	r1,r5
	dmulu.l	r14,r10
	sts	macl,r6
	sts	mach,r1
	add	r5,r1
	cmp/gt	r0,r2
	subc	r5,r5
	clrt
	addc	r0,r6
	addc	r5,r1
	cmp/gt	r12,r2
	subc	r5,r5
	clrt
	addc	r12,r6
	addc	r5,r1
	mov	#0,r5
	mov.w	.L73,r0
	mov.l	@(r0,r15),r4
	clrt
	addc	r4,r6
	addc	r5,r1
	mov	#64,r8
	add	r15,r8
	mov.l	@(8,r8),r4
	mov.l	@(12,r8),r5
	mov.w	.L87,r7
	add	r15,r7
	mov.l	@(36,r7),r8
	mov.l	@(32,r7),r7
	cmp/eq	r8,r5
	bf/s	0f
	cmp/hi	r8,r5
	cmp/hi	r7,r4
0:
	movt	r4
	mov	#0,r5
	clrt
	addc	r4,r6
	addc	r5,r1
	clrt
	mov.l	@(8,r15),r10
	addc	r6,r10
	mov	r3,r12
	addc	r1,r12
	clrt
	mov.w	.L75,r0
	mov.l	@(r0,r15),r8
	negc	r8,r7
	add	#-76,r0
	mov.l	@(r0,r15),r0
	mov.w	.L86,r1
	add	r15,r1
	mov.l	r7,@(60,r1)
	mov.w	.L87,r3
	add	r15,r3
	mov.l	r7,@(56,r3)
	dmulu.l	r9,r7
	sts	macl,r5
	mov	#124,r4
	add	r15,r4
	mov.l	r5,@(8,r4)
	sts	mach,r3
	clrt
	mov.w	.L87,r8
	add	r15,r8
	mov.l	@(16,r8),r6
	mov.w	.L87,r8
	add	r15,r8
	mov.l	@(20,r8),r8
	addc	r8,r6
	mov	r0,r1
	addc	r11,r1
	mov.l	.L80,r5
	and	r1,r5
	clrt
	mov	r8,r1
	subc	r6,r1
	subc	r5,r11
	mov.w	.L81,r0
	mov.l	r11,@(r0,r15)
	cmp/gt	r11,r2
	subc	r5,r5
	mov.w	.L82,r0
	mov.l	r5,@(r0,r15)
	mul.l	r9,r5
	sts	macl,r1
	dmulu.l	r11,r9
	sts	macl,r5
	sts	mach,r0
	mov	r1,r9
	add	r0,r9
	mul.l	r7,r13
	sts	macl,r1
	dmulu.l	r7,r14
	sts	mach,r8
	mov	r1,r6
	add	r8,r6
	mov.l	r6,@(8,r15)
	mov	r6,r8
	mov	#0,r1
	mov	r3,r7
	mov	#0,r6
	sts	macl,r3
	clrt
	addc	r7,r3
	addc	r6,r1
	mov	r5,r7
	clrt
	addc	r3,r7
	addc	r6,r1
	mov	#64,r3
	add	r15,r3
	mov.l	r1,@(8,r3)
	mov	#0,r3
	mov	r7,r1
	mov	#0,r7
	mov	#124,r4
	add	r15,r4
	mov.l	@(8,r4),r6
	clrt
	addc	r6,r3
	mov.w	.L87,r5
	add	r15,r5
	mov.l	r3,@(4,r5)
	addc	r7,r1
	mov.l	r1,@(8,r5)
	clrt
	mov.l	@(16,r15),r6
	addc	r3,r6
	mov.l	r6,@(44,r5)
	mov.l	@(20,r15),r1
	mov.l	@(8,r5),r3
	addc	r3,r1
	mov.l	r1,@(48,r5)
	mov.l	@(28,r5),r5
	mov.l	@(44,r4),r6
	mul.l	r6,r5
	sts	macl,r1
	mov.w	.L86,r7
	add	r15,r7
	mov.l	@(52,r7),r7
	mov.l	@r15,r3
	mul.l	r3,r7
	sts	macl,r3
	add	r3,r1
	mov.l	@r15,r5
	dmulu.l	r6,r5
	sts	macl,r5
	sts	mach,r7
	add	r1,r7
	mov.w	.L89,r6
	add	r15,r6
	mov.l	@(8,r6),r3
	cmp/gt	r3,r2
	subc	r1,r1
	clrt
	addc	r3,r5
	addc	r1,r7
	mov.l	@(12,r6),r3
	cmp/gt	r3,r2
	subc	r1,r1
	clrt
	addc	r3,r5
	addc	r1,r7
	mov	#0,r1
	mov.l	@(36,r6),r3
	clrt
	addc	r3,r5
	addc	r1,r7
	mov	#64,r6
	add	r15,r6
	mov.l	r7,@(56,r6)
	mov.l	@(0,r6),r3
	mov.l	@(4,r6),r4
	mov.l	@(16,r15),r6
	mov.l	@(20,r15),r7
	cmp/eq	r7,r4
	bf/s	0f
	cmp/hi	r7,r4
	cmp/hi	r6,r3
0:
	movt	r3
	clrt
	addc	r3,r5
	mov	#64,r3
	add	r15,r3
	mov.l	@(56,r3),r7
	addc	r1,r7
	mov.w	.L86,r4
	add	r15,r4
	mov.l	@(40,r4),r4
	mov.l	@(4,r15),r6
	mul.l	r6,r4
	sts	macl,r6
	mov.w	.L87,r1
	add	r15,r1
	mov.l	@(24,r1),r3
	mov	#124,r1
	add	r15,r1
	mov.l	@(40,r1),r1
	mul.l	r1,r3
	sts	macl,r1
	add	r1,r6
	mov	#124,r3
	add	r15,r3
	mov.l	@(40,r3),r3
	mov.l	@(4,r15),r4
	dmulu.l	r4,r3
	sts	macl,r3
	sts	mach,r1
	add	r6,r1
	mov.w	.L89,r6
	add	r15,r6
	mov.l	@(0,r6),r4
	cmp/gt	r4,r2
	subc	r6,r6
	clrt
	addc	r4,r3
	addc	r6,r1
	mov.w	.L89,r6
	add	r15,r6
	mov.l	@(4,r6),r4
	bra	.L68
	cmp/gt	r4,r2
	.align 1
.L86:
	.short	252
.L73:
	.short	360
.L87:
	.short	188
.L75:
	.short	204
.L81:
	.short	128
.L82:
	.short	288
.L89:
	.short	316
.L90:
	.align 2
.L80:
	.long	1073741823
	.align 1
.L68:
	subc	r6,r6
	clrt
	addc	r4,r3
	addc	r6,r1
	mov.w	.L100,r4
	add	r15,r4
	mov.l	@(16,r4),r6
	mov	#0,r4
	clrt
	addc	r6,r3
	addc	r4,r1
	clrt
	addc	r5,r3
	addc	r7,r1
	mul.l	r11,r13
	sts	macl,r6
	mov.w	.L104,r5
	add	r15,r5
	mov.l	@(36,r5),r5
	mul.l	r14,r5
	sts	macl,r7
	add	r7,r6
	dmulu.l	r11,r14
	sts	macl,r5
	sts	mach,r7
	add	r6,r7
	cmp/gt	r9,r2
	subc	r6,r6
	clrt
	addc	r9,r5
	addc	r6,r7
	cmp/gt	r8,r2
	subc	r6,r6
	clrt
	addc	r8,r5
	addc	r6,r7
	mov	#0,r6
	mov	#72,r0
	mov.l	@(r0,r15),r4
	clrt
	addc	r4,r5
	addc	r6,r7
	mov	#0,r4
	mov.w	.L94,r14
	add	r15,r14
	mov.l	@(0,r14),r8
	mov.l	@(4,r14),r9
	mov	r14,r13
	mov.l	@(44,r14),r14
	mov.l	@(40,r13),r13
	cmp/eq	r14,r9
	bf/s	0f
	cmp/hi	r14,r9
	cmp/hi	r13,r8
0:
	movt	r6
	clrt
	addc	r5,r6
	addc	r4,r7
	clrt
	addc	r6,r3
	addc	r7,r1
	mov	r10,r5
	mov	#-30,r14
	shld	r14,r5
	mov	r10,r7
	shll2	r7
	mov	r12,r6
	shll2	r6
	add	#116,r0
	add	r15,r0
	mov.l	@(36,r0),r4
	shld	r14,r4
	mov	r7,r14
	or	r4,r14
	mov	r5,r13
	or	r6,r13
	mov	#-30,r7
	mov	r12,r5
	shad	r7,r5
	mov.l	r5,@(32,r0)
	cmp/gt	r12,r2
	subc	r6,r6
	mov.l	r6,@(40,r0)
	mov	r3,r5
	shld	r7,r5
	shll2	r3
	mov	r1,r6
	shll2	r6
	mov.l	@(48,r0),r4
	shld	r7,r4
	mov	r3,r10
	or	r4,r10
	mov	r5,r12
	or	r6,r12
	mov	r1,r9
	shad	r7,r9
	mov.l	r9,@(44,r0)
	cmp/gt	r1,r2
	subc	r1,r1
	mov.l	r1,@(52,r0)
	mov.w	.L100,r2
	add	r15,r2
	mov.l	@(24,r2),r11
	mov.l	@(28,r2),r9
	mov.l	@(12,r0),r3
	add	#8,r3
	mov.l	r3,@(12,r0)
	mov	#0,r4
	mov	#8,r5
	mov.l	r5,@(60,r0)
	mov.l	@(8,r11),r3
.L145:
	mov.l	@(8,r9),r2
	mov.w	.L96,r0
	mov.l	@(r0,r15),r6
	dmulu.l	r3,r6
	sts	macl,r7
	mov.l	r7,@(8,r15)
	sts	mach,r6
	mov.l	@(12,r11),r8
	cmp/gt	r8,r4
	subc	r1,r1
	mov	#64,r0
	add	r15,r0
	mov.l	r1,@(56,r0)
	mov	#124,r5
	add	r15,r5
	mov.l	@(48,r5),r5
	mul.l	r5,r1
	sts	macl,r7
	dmulu.l	r8,r5
	sts	macl,r1
	sts	mach,r5
	add	r7,r5
	mov.w	.L104,r8
	add	r15,r8
	mov.l	r5,@(0,r8)
	mov.l	@(44,r8),r0
	mul.l	r3,r0
	sts	macl,r7
	mov.w	.L98,r0
	mov.l	@(r0,r15),r5
	dmulu.l	r3,r5
	sts	macl,r0
	sts	mach,r5
	add	r7,r5
	mov.w	.L104,r8
	add	r15,r8
	mov.l	r5,@(4,r8)
	mov	#0,r8
	mov	#0,r7
	clrt
	addc	r6,r1
	addc	r8,r7
	mov	#0,r6
	clrt
	addc	r0,r1
	addc	r6,r7
	mov.w	.L100,r0
	mov.l	r7,@(r0,r15)
	mov	#0,r7
	mov.l	@(8,r15),r5
	clrt
	addc	r5,r7
	mov	#64,r0
	add	r15,r0
	mov.l	r7,@(16,r0)
	addc	r6,r1
	mov.l	r1,@(20,r0)
	clrt
	mov	r7,r1
	addc	r14,r1
	mov.l	r1,@(48,r15)
	mov.l	@(20,r0),r5
	addc	r13,r5
	mov.l	r5,@(52,r15)
	mov	#124,r6
	add	r15,r6
	mov.l	@(52,r6),r6
	dmulu.l	r2,r6
	sts	macl,r7
	mov.l	r7,@(8,r15)
	sts	mach,r6
	mov.l	@(12,r9),r8
	cmp/gt	r8,r4
	subc	r13,r13
	mov.l	r13,@(60,r0)
	mov.w	.L101,r0
	mov.l	@(r0,r15),r14
	mul.l	r14,r13
	sts	macl,r7
	dmulu.l	r8,r14
	sts	macl,r1
	sts	mach,r13
	mov	r7,r5
	add	r13,r5
	mov.w	.L104,r8
	add	r15,r8
	mov.l	r5,@(8,r8)
	mov	r5,r13
	mov.l	@(48,r8),r14
	mul.l	r2,r14
	sts	macl,r7
	add	#-16,r0
	mov.l	@(r0,r15),r0
	dmulu.l	r2,r0
	sts	macl,r0
	sts	mach,r14
	mov	r7,r5
	add	r14,r5
	mov.l	r5,@(12,r8)
	mov	r5,r14
	mov	#0,r8
	mov	#0,r7
	clrt
	addc	r6,r1
	addc	r8,r7
	mov	#0,r6
	clrt
	addc	r0,r1
	addc	r6,r7
	mov.w	.L103,r0
	mov.l	r7,@(r0,r15)
	mov	#0,r7
	mov.l	@(8,r15),r5
	clrt
	addc	r5,r7
	mov	#64,r0
	add	r15,r0
	mov.l	r7,@(24,r0)
	addc	r6,r1
	mov.l	r1,@(28,r0)
	clrt
	mov.l	@(48,r15),r1
	addc	r7,r1
	mov.l	r1,@(40,r15)
	mov.l	@(52,r15),r6
	mov.l	@(28,r0),r7
	addc	r7,r6
	mov.l	r6,@(44,r15)
	mov	#124,r8
	add	r15,r8
	mov.l	@(56,r8),r8
	dmulu.l	r3,r8
	sts	macl,r7
	sts	mach,r5
	mov.l	@(56,r0),r1
	mul.l	r8,r1
	sts	macl,r6
	mov.l	@(12,r11),r0
	dmulu.l	r0,r8
	sts	macl,r1
	sts	mach,r0
	add	r6,r0
	mov.w	.L104,r8
	add	r15,r8
	mov.l	r0,@(16,r8)
	mov.w	.L105,r6
	add	r15,r6
	bra	.L91
	mov.l	r0,@(4,r6)
	.align 1
.L100:
	.short	316
.L104:
	.short	252
.L94:
	.short	192
.L96:
	.short	172
.L98:
	.short	156
.L101:
	.short	176
.L103:
	.short	320
.L105:
	.short	188
	.align 1
.L91:
	mov.l	@(40,r8),r8
	mul.l	r3,r8
	sts	macl,r0
	mov	#124,r6
	add	r15,r6
	mov.l	@(40,r6),r6
	dmulu.l	r3,r6
	sts	macl,r6
	sts	mach,r3
	add	r0,r3
	mov.w	.L107,r0
	mov.l	r3,@(r0,r15)
	add	#-68,r0
	mov.l	r3,@(r0,r15)
	mov	r5,r3
	mov	#0,r5
	mov	#0,r0
	clrt
	addc	r3,r1
	addc	r5,r0
	mov	#0,r3
	clrt
	addc	r6,r1
	addc	r3,r0
	mov.w	.L121,r5
	add	r15,r5
	mov.l	r0,@(8,r5)
	mov	#0,r6
	clrt
	addc	r7,r3
	mov.l	r3,@(56,r15)
	addc	r6,r1
	mov.l	r1,@(60,r15)
	clrt
	mov	r3,r6
	addc	r10,r6
	mov.l	r6,@(32,r15)
	mov	r1,r7
	addc	r12,r7
	mov.l	r7,@(36,r15)
	mov.w	.L109,r0
	mov.l	@(r0,r15),r8
	dmulu.l	r2,r8
	sts	macl,r3
	sts	mach,r6
	mov	#124,r0
	mov.l	@(r0,r15),r12
	mul.l	r8,r12
	sts	macl,r7
	mov.l	@(12,r9),r0
	dmulu.l	r0,r8
	sts	macl,r1
	sts	mach,r8
	add	r7,r8
	mov.w	.L118,r10
	add	r15,r10
	mov.l	r8,@(24,r10)
	mov.w	.L117,r12
	add	r15,r12
	mov.l	r8,@(20,r12)
	mov.l	@(52,r10),r0
	mul.l	r2,r0
	sts	macl,r5
	mov.w	.L112,r0
	mov.l	@(r0,r15),r7
	dmulu.l	r2,r7
	sts	macl,r7
	sts	mach,r8
	add	r5,r8
	mov.l	r8,@(28,r10)
	mov.l	r8,@(24,r12)
	mov	r6,r2
	mov	#0,r6
	mov	#0,r5
	clrt
	addc	r2,r1
	addc	r6,r5
	mov	#0,r2
	clrt
	addc	r7,r1
	addc	r2,r5
	mov.w	.L121,r10
	add	r15,r10
	mov.l	r5,@(12,r10)
	mov	#0,r7
	clrt
	addc	r3,r2
	mov	#64,r12
	add	r15,r12
	mov.l	r2,@(32,r12)
	addc	r7,r1
	mov.l	r1,@(36,r12)
	clrt
	mov.l	@(32,r15),r0
	addc	r2,r0
	mov.l	r0,@(24,r15)
	mov.l	@(36,r15),r2
	mov.l	@(36,r12),r3
	addc	r3,r2
	mov.l	r2,@(28,r15)
	mov.w	.L114,r0
	mov.l	@(r0,r15),r5
	mov.l	@r5,r7
	mov.l	@(4,r5),r2
	add	#8,r5
	mov.l	r5,@(r0,r15)
	mov.l	@(20,r10),r10
	dmulu.l	r10,r7
	sts	macl,r10
	sts	mach,r8
	add	#108,r0
	mov.l	@(r0,r15),r12
	mul.l	r7,r12
	sts	macl,r0
	mov.w	.L117,r1
	add	r15,r1
	mov.l	@(0,r1),r1
	dmulu.l	r7,r1
	sts	macl,r5
	sts	mach,r12
	mov	r0,r3
	add	r12,r3
	mov	r3,r12
	cmp/gt	r2,r4
	subc	r0,r0
	mov	#124,r6
	add	r15,r6
	mov.l	r0,@(8,r6)
	mov.w	.L118,r1
	add	r15,r1
	mov.l	@(32,r1),r1
	mul.l	r1,r0
	sts	macl,r3
	dmulu.l	r2,r1
	sts	mach,r6
	add	r6,r3
	mov.w	.L117,r1
	add	r15,r1
	mov.l	r3,@(28,r1)
	mov	#0,r6
	mov	#0,r1
	clrt
	addc	r8,r5
	addc	r6,r1
	sts	macl,r6
	mov	#0,r8
	clrt
	addc	r5,r6
	addc	r8,r1
	mov.l	r1,@(16,r15)
	mov	#0,r5
	clrt
	addc	r10,r5
	mov	#64,r0
	add	r15,r0
	mov.l	r5,@(40,r0)
	addc	r8,r6
	mov.l	r6,@(44,r0)
	clrt
	mov.l	@(40,r15),r5
	mov.l	@(40,r0),r1
	addc	r1,r5
	mov	#124,r1
	add	r15,r1
	mov.l	r5,@(24,r1)
	mov.l	@(44,r15),r5
	addc	r6,r5
	mov.l	r5,@(28,r1)
	mov.w	.L118,r8
	add	r15,r8
	mov.l	@(48,r8),r8
	mov.l	@(12,r9),r10
	mul.l	r10,r8
	sts	macl,r6
	mov.l	@(60,r0),r0
	mov.l	@(36,r1),r1
	mul.l	r1,r0
	sts	macl,r5
	add	r5,r6
	dmulu.l	r10,r1
	sts	macl,r5
	sts	mach,r8
	add	r6,r8
	mov	r13,r6
	cmp/gt	r13,r4
	subc	r10,r10
	clrt
	addc	r5,r6
	addc	r8,r10
	cmp/gt	r14,r4
	subc	r8,r8
	clrt
	addc	r14,r6
	addc	r8,r10
	mov.w	.L119,r0
	mov.l	@(r0,r15),r5
	mov	#0,r8
	clrt
	mov	r5,r0
	addc	r6,r0
	addc	r10,r8
	mov	#64,r14
	add	r15,r14
	mov.l	@(24,r14),r5
	mov.l	@(28,r14),r6
	mov.l	@(40,r15),r13
	mov.l	@(44,r15),r14
	cmp/eq	r14,r6
	bf/s	0f
	cmp/hi	r14,r6
	cmp/hi	r13,r5
0:
	movt	r10
	mov	#0,r6
	clrt
	mov	r0,r5
	addc	r10,r5
	addc	r6,r8
	mov.w	.L120,r0
	mov.l	@(r0,r15),r0
	mov.l	@(12,r11),r1
	mul.l	r1,r0
	sts	macl,r6
	mov	#120,r0
	mov.l	@(r0,r15),r13
	add	#36,r0
	mov.l	@(r0,r15),r10
	mul.l	r10,r13
	sts	macl,r10
	add	r10,r6
	mov.l	@(r0,r15),r13
	dmulu.l	r1,r13
	sts	macl,r14
	sts	mach,r13
	add	r6,r13
	add	#96,r0
	add	r15,r0
	mov.l	@(0,r0),r6
	cmp/gt	r6,r4
	subc	r10,r10
	clrt
	addc	r6,r14
	addc	r10,r13
	mov.l	@(4,r0),r10
	cmp/gt	r10,r4
	subc	r6,r6
	clrt
	addc	r14,r10
	addc	r13,r6
	mov.w	.L121,r0
	mov.l	@(r0,r15),r14
	mov	#0,r13
	clrt
	addc	r10,r14
	mov	#64,r0
	mov.l	r14,@(r0,r15)
	addc	r13,r6
	mov	r0,r1
	add	r15,r1
	mov.l	@(16,r1),r13
	mov.l	@(20,r1),r14
	mov.l	@(52,r15),r1
	bra	.L106
	mov.l	@(48,r15),r0
	.align 1
.L107:
	.short	272
.L121:
	.short	316
.L109:
	.short	184
.L118:
	.short	252
.L117:
	.short	188
.L112:
	.short	168
.L114:
	.short	200
.L119:
	.short	320
.L120:
	.short	296
	.align 1
.L106:
	cmp/eq	r1,r14
	bf/s	0f
	cmp/hi	r1,r14
	cmp/hi	r0,r13
0:
	movt	r10
	mov	#0,r13
	clrt
	mov	#64,r0
	mov.l	@(r0,r15),r14
	addc	r14,r10
	addc	r13,r6
	clrt
	addc	r5,r10
	addc	r8,r6
	mov.l	r6,@(r0,r15)
	mov.w	.L123,r0
	mov.l	@(r0,r15),r1
	mul.l	r2,r1
	sts	macl,r13
	mov.w	.L136,r0
	mov.l	@(r0,r15),r6
	add	#56,r0
	mov.l	@(r0,r15),r5
	mul.l	r5,r6
	sts	macl,r5
	add	r5,r13
	mov.l	@(r0,r15),r6
	dmulu.l	r2,r6
	sts	macl,r5
	sts	mach,r8
	add	r13,r8
	mov	r12,r0
	cmp/gt	r12,r4
	subc	r12,r12
	clrt
	addc	r0,r5
	addc	r8,r12
	cmp/gt	r3,r4
	subc	r0,r0
	clrt
	addc	r5,r3
	addc	r12,r0
	mov.l	@(16,r15),r1
	mov	#0,r5
	clrt
	addc	r3,r1
	addc	r5,r0
	mov	#64,r6
	add	r15,r6
	mov.l	@(40,r6),r12
	mov.l	@(44,r6),r13
	mov	#124,r5
	add	r15,r5
	mov.l	@(28,r5),r6
	mov.l	@(24,r5),r5
	cmp/eq	r6,r13
	bf/s	0f
	cmp/hi	r6,r13
	cmp/hi	r5,r12
0:
	movt	r14
	mov	#0,r3
	clrt
	addc	r14,r1
	addc	r3,r0
	clrt
	addc	r10,r1
	mov	#64,r8
	add	r15,r8
	mov.l	@(0,r8),r6
	addc	r0,r6
	clrt
	mov.w	.L128,r10
	add	r15,r10
	mov.l	@(32,r10),r14
	addc	r1,r14
	mov.l	@(40,r10),r3
	addc	r6,r3
	mov.w	.L126,r0
	mov.l	@(r0,r15),r12
	dmulu.l	r7,r12
	sts	macl,r0
	sts	mach,r12
	mov.w	.L133,r13
	add	r15,r13
	mov.l	@(36,r13),r13
	mul.l	r7,r13
	sts	macl,r8
	mov	#124,r1
	add	r15,r1
	mov.l	@(4,r1),r1
	dmulu.l	r7,r1
	sts	macl,r7
	sts	mach,r6
	add	r6,r8
	mov	#64,r10
	add	r15,r10
	mov.l	r8,@(0,r10)
	mov	#124,r13
	add	r15,r13
	mov.l	@(8,r13),r1
	mov.w	.L128,r13
	add	r15,r13
	mov.l	@(56,r13),r13
	mul.l	r13,r1
	sts	macl,r5
	dmulu.l	r2,r13
	sts	macl,r1
	sts	mach,r10
	add	r10,r5
	mov	#0,r13
	mov	#0,r6
	clrt
	addc	r12,r7
	addc	r13,r6
	mov	#0,r12
	clrt
	addc	r7,r1
	addc	r12,r6
	mov	#64,r7
	add	r15,r7
	mov.l	r6,@(8,r7)
	mov	#0,r7
	mov	#0,r6
	clrt
	addc	r0,r7
	mov	#64,r12
	add	r15,r12
	mov.l	r7,@(48,r12)
	addc	r6,r1
	mov.l	r1,@(52,r12)
	clrt
	mov.l	@(24,r15),r0
	addc	r7,r0
	mov	#124,r13
	add	r15,r13
	mov.l	r0,@(16,r13)
	mov.l	@(28,r15),r0
	addc	r1,r0
	mov.l	r0,@(20,r13)
	mov.w	.L129,r0
	mov.l	@(r0,r15),r6
	mov.l	@(12,r9),r7
	mul.l	r7,r6
	sts	macl,r6
	mov.l	@(60,r12),r12
	mov.l	@(44,r13),r13
	mul.l	r13,r12
	sts	macl,r1
	add	r1,r6
	dmulu.l	r7,r13
	sts	macl,r7
	sts	mach,r1
	add	r6,r1
	mov.w	.L133,r12
	add	r15,r12
	mov.l	@(24,r12),r6
	cmp/gt	r6,r4
	subc	r0,r0
	clrt
	addc	r6,r7
	addc	r0,r1
	mov.l	@(28,r12),r6
	cmp/gt	r6,r4
	subc	r0,r0
	clrt
	addc	r6,r7
	addc	r0,r1
	mov.w	.L131,r0
	mov.l	@(r0,r15),r6
	mov	#0,r0
	clrt
	addc	r7,r6
	mov.l	r6,@(8,r15)
	addc	r1,r0
	mov	#64,r13
	add	r15,r13
	mov.l	@(32,r13),r6
	mov.l	@(36,r13),r7
	mov.l	@(24,r15),r12
	mov.l	@(28,r15),r13
	cmp/eq	r13,r7
	bf/s	0f
	cmp/hi	r13,r7
	cmp/hi	r12,r6
0:
	movt	r7
	mov	#0,r1
	clrt
	mov.l	@(8,r15),r6
	addc	r7,r6
	mov.l	r6,@(8,r15)
	addc	r1,r0
	mov.w	.L133,r7
	add	r15,r7
	mov.l	@(40,r7),r7
	mov.l	@(12,r11),r12
	mul.l	r12,r7
	sts	macl,r7
	mov	#64,r13
	add	r15,r13
	mov.l	@(56,r13),r1
	mov	#124,r13
	add	r15,r13
	mov.l	@(40,r13),r13
	mul.l	r13,r1
	sts	macl,r1
	add	r1,r7
	dmulu.l	r12,r13
	sts	macl,r13
	sts	mach,r1
	add	r7,r1
	mov.w	.L133,r6
	add	r15,r6
	mov.l	@(16,r6),r7
	cmp/gt	r7,r4
	subc	r12,r12
	clrt
	addc	r7,r13
	addc	r12,r1
	mov.l	@(20,r6),r7
	cmp/gt	r7,r4
	subc	r12,r12
	clrt
	addc	r7,r13
	addc	r12,r1
	mov.w	.L134,r12
	add	r15,r12
	mov.l	@(8,r12),r7
	mov	#0,r12
	clrt
	addc	r13,r7
	mov.l	r7,@(16,r15)
	addc	r12,r1
	mov.l	@(56,r15),r12
	mov.l	@(60,r15),r13
	mov.l	@(32,r15),r6
	mov.l	@(36,r15),r7
	cmp/eq	r7,r13
	bf/s	0f
	cmp/hi	r7,r13
	cmp/hi	r6,r12
0:
	movt	r13
	mov	#0,r12
	clrt
	mov.l	@(16,r15),r7
	addc	r13,r7
	addc	r12,r1
	clrt
	mov.l	@(8,r15),r12
	addc	r12,r7
	addc	r0,r1
	mov.l	r1,@(8,r15)
	mov.w	.L135,r0
	mov.l	@(r0,r15),r13
	mul.l	r2,r13
	sts	macl,r6
	mov.w	.L136,r0
	mov.l	@(r0,r15),r1
	add	#-4,r0
	mov.l	@(r0,r15),r0
	mul.l	r0,r1
	sts	macl,r0
	add	r0,r6
	mov.w	.L137,r0
	mov.l	@(r0,r15),r1
	dmulu.l	r2,r1
	sts	macl,r2
	sts	mach,r0
	add	r6,r0
	cmp/gt	r8,r4
	bra	.L122
	subc	r6,r6
	.align 1
.L123:
	.short	308
.L136:
	.short	132
.L128:
	.short	188
.L126:
	.short	312
.L133:
	.short	252
.L129:
	.short	304
.L131:
	.short	328
.L134:
	.short	316
.L135:
	.short	288
.L137:
	.short	128
	.align 1
.L122:
	clrt
	addc	r8,r2
	addc	r0,r6
	cmp/gt	r5,r4
	subc	r0,r0
	clrt
	addc	r2,r5
	addc	r6,r0
	mov	#64,r8
	add	r15,r8
	mov.l	@(8,r8),r6
	mov	#0,r2
	clrt
	addc	r6,r5
	addc	r2,r0
	mov.l	@(48,r8),r12
	mov.l	@(52,r8),r13
	mov	#124,r1
	add	r15,r1
	mov.l	@(20,r1),r2
	mov.l	@(16,r1),r1
	cmp/eq	r2,r13
	bf/s	0f
	cmp/hi	r2,r13
	cmp/hi	r1,r12
0:
	movt	r6
	mov	#0,r2
	clrt
	addc	r6,r5
	addc	r2,r0
	clrt
	addc	r7,r5
	mov.l	@(8,r15),r1
	addc	r0,r1
	clrt
	mov.w	.L138,r0
	mov.l	@(r0,r15),r2
	addc	r2,r5
	add	#8,r0
	mov.l	@(r0,r15),r6
	addc	r6,r1
	add	#-92,r0
	mov.l	@(r0,r15),r7
	mov.l	r7,@r11
	add	#4,r0
	mov.l	@(r0,r15),r2
	mov.l	.L139,r8
	and	r8,r2
	mov.l	r2,@(4,r11)
	add	#8,r11
	mov	r14,r13
	mov	#-30,r10
	shld	r10,r13
	shll2	r14
	mov	r3,r2
	shll2	r2
	mov	#124,r12
	add	r15,r12
	mov.l	@(28,r12),r7
	shld	r10,r7
	or	r7,r14
	or	r2,r13
	mov	r3,r2
	shad	r10,r2
	add	#36,r0
	add	r15,r0
	mov.l	r2,@(32,r0)
	cmp/gt	r3,r4
	subc	r3,r3
	mov.l	r3,@(40,r0)
	mov.l	@(16,r12),r6
	mov.l	r6,@r9
	mov.l	@(20,r12),r2
	and	r8,r2
	mov.l	r2,@(4,r9)
	add	#8,r9
	mov	r5,r2
	shld	r10,r2
	shll2	r5
	mov	r1,r3
	shll2	r3
	mov.l	@(20,r12),r7
	shld	r10,r7
	mov	r5,r10
	or	r7,r10
	mov	r2,r12
	or	r3,r12
	mov	r1,r7
	mov	#-30,r8
	shad	r8,r7
	mov.l	r7,@(44,r0)
	cmp/gt	r1,r4
	subc	r1,r1
	mov.l	r1,@(52,r0)
	mov.l	@(60,r0),r2
	dt	r2
	bt/s	.L144
	mov.l	r2,@(60,r0)
	bra	.L145
	mov.l	@(8,r11),r3
.L144:
	mov.w	.L140,r3
	add	r15,r3
	mov.l	@(24,r3),r1
	add	#64,r1
	mov.l	r14,@(0,r1)
	mov.l	r13,@(4,r1)
	mov.l	@(28,r3),r1
	add	#64,r1
	mov.l	r10,@(0,r1)
	mov.l	r12,@(4,r1)
	mov.w	.L141,r7
	add	r7,r15
	mov.l	@r15+,r14
	mov.l	@r15+,r13
	mov.l	@r15+,r12
	mov.l	@r15+,r11
	mov.l	@r15+,r10
	mov.l	@r15+,r9
	rts	
	mov.l	@r15+,r8
	.align 1
.L138:
	.short	232
.L140:
	.short	316
.L141:
	.short	364
.L142:
	.align 2
.L139:
	.long	1073741823
	.size	p521_modinv64_update_de_62, .-p521_modinv64_update_de_62
	.align 1
	.type	p521_modinv64, @function

