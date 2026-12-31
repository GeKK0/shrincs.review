// sh4_gcc13.3.0_9x58_modinv_de_O3.s
// compiler: ./tc/usr/bin/sh4-linux-gnu-gcc-13
// command:  sh4-linux-gnu-gcc-13 -m4 -O3
// full:     ./tc/usr/bin/sh4-linux-gnu-gcc-13 -m4 -O3 -DUSE_FORCE_WIDEMUL_INT128_STRUCT -S -Irepo/p521/src -Irepo/src probe.c
// source:   rbitcoin-org/libsecp521r1 @ 5576d1da62415864b2046e0e208ad63f89d95258
// probe.c:  #include "int128_impl.h"  + #include "modinv64_impl.h" and three
//           non-static wrappers that call the static helpers (see finding body)
// conditional-branch census for this body is in census.txt (same directory)

p521_modinv64_update_de_62:
	mov.l	r8,@-r15
	mov	#96,r0
	mov.l	r9,@-r15
	mov	#124,r2
	mov.l	r10,@-r15
	mov.l	r11,@-r15
	mov.l	r12,@-r15
	mov.l	r13,@-r15
	mov.w	.L20,r1
	mov.l	r14,@-r15
	sub	r1,r15
	mov.w	.L34,r1
	mov.l	@r6,r3
	add	r15,r2
	add	r15,r1
	mov.l	@(16,r6),r8
	mov.l	@(20,r6),r9
	mov.l	@(24,r6),r10
	mov.l	r4,@(r0,r15)
	mov.l	r5,@(40,r1)
	mov.l	@(4,r6),r4
	mov.l	@(8,r6),r5
	mov.l	r7,@(16,r1)
	mov	#0,r1
	mov.l	@(12,r6),r7
	mov.l	r3,@(32,r2)
	mov.l	r4,@(12,r2)
	mov.l	r5,@(36,r2)
	mov.l	r7,@(16,r2)
	mov.l	r8,@(40,r2)
	mov.l	r9,@(20,r2)
	mov.l	r10,@(44,r2)
	mov.l	@(28,r6),r6
	mov.l	@(r0,r15),r12
	mov.w	.L22,r0
	add	#64,r12
	mov.l	r6,@(24,r2)
	mov.l	r12,@(r0,r15)
	add	#-76,r0
	mov.l	@(r0,r15),r0
	mov.l	@(4,r12),r2
	mov.w	.L37,r13
	add	#64,r0
	cmp/gt	r2,r1
	mov.l	@(4,r0),r2
	add	r15,r13
	subc	r11,r11
	mov.l	r0,@(56,r13)
	mov	#96,r0
	cmp/gt	r2,r1
	mov.l	@(r0,r15),r2
	subc	r12,r12
	mov.w	.L24,r0
	mov.l	@(4,r2),r14
	mov.l	@(r0,r15),r5
	add	#-72,r0
	mov.l	@r2,r3
	cmp/gt	r14,r1
	mov.l	@(r0,r15),r7
	subc	r9,r9
	add	#56,r0
	mov.l	@(4,r5),r6
	dmulu.l	r3,r7
	mov.l	r9,@(r0,r15)
	add	#-56,r0
	mov.l	@(r0,r15),r10
	cmp/gt	r4,r1
	sts	macl,r13
	mul.l	r10,r9
	mov.l	r6,@(4,r15)
	add	#112,r0
	sts	mach,r7
	sts	macl,r6
	dmulu.l	r14,r10
	mov	r4,r10
	subc	r4,r4
	mov.l	@r5,r2
	clrt
	sts	macl,r8
	sts	mach,r5
	mul.l	r3,r4
	mov.w	.L34,r9
	add	r5,r6
	mov.l	r4,@(r0,r15)
	mov	#0,r5
	add	r15,r9
	mov	r7,r4
	mov.l	r6,@(36,r9)
	mov	r8,r7
	sts	macl,r6
	dmulu.l	r10,r3
	addc	r4,r7
	sts	mach,r10
	sts	macl,r0
	add	r10,r6
	mov.l	r6,@(48,r9)
	mov	#0,r6
	addc	r5,r6
	clrt
	addc	r0,r7
	mov.w	.L26,r0
	addc	r5,r6
	mov.l	r6,@(r0,r15)
	mov.w	.L27,r0
	mov.l	@(4,r15),r6
	mov.l	@(r0,r15),r4
	add	#80,r0
	cmp/gt	r6,r1
	dmulu.l	r2,r4
	subc	r10,r10
	mov.l	r10,@(28,r9)
	sts	macl,r8
	mul.l	r4,r10
	mov.l	@(4,r15),r9
	sts	mach,r5
	sts	macl,r6
	dmulu.l	r9,r4
	sts	mach,r4
	sts	macl,r10
	add	r4,r6
	mov.w	.L37,r4
	mov.l	r6,@(r0,r15)
	add	#-100,r0
	mov.l	@(r0,r15),r0
	add	r15,r4
	cmp/gt	r0,r1
	subc	r6,r6
	mul.l	r2,r6
	mov.l	r6,@(20,r4)
	clrt
	sts	macl,r6
	dmulu.l	r0,r2
	sts	mach,r0
	add	r0,r6
	mov.l	r6,@(0,r4)
	mov	r5,r4
	mov	#0,r0
	mov	r10,r5
	mov	#0,r6
	addc	r4,r5
	sts	macl,r4
	addc	r0,r6
	clrt
	addc	r5,r4
	addc	r0,r6
	mov.w	.L29,r0
	mov	#0,r5
	clrt
	addc	r8,r5
	mov.l	r6,@(r0,r15)
	mov	#64,r8
	mov	r4,r6
	mov	#0,r4
	mov.w	.L30,r0
	add	r15,r8
	addc	r4,r6
	mov.l	r5,@(48,r8)
	clrt
	mov	#0,r5
	mov.l	r6,@(52,r8)
	addc	r13,r5
	mov.l	@(r0,r15),r13
	mov	r7,r6
	add	#24,r0
	mov.l	@(48,r8),r9
	dmulu.l	r3,r13
	mov	#0,r7
	mov.l	@(52,r8),r10
	addc	r7,r6
	add	r15,r0
	clrt
	mov.l	@(24,r0),r4
	addc	r5,r9
	mov.l	r9,@(36,r8)
	addc	r6,r10
	sts	macl,r9
	mul.l	r13,r4
	sts	mach,r7
	mov.l	r10,@(40,r8)
	sts	macl,r6
	dmulu.l	r14,r13
	mov.w	.L37,r13
	mov	r7,r5
	mov	#0,r7
	sts	mach,r8
	sts	macl,r4
	add	r15,r13
	add	r8,r6
	mov.w	.L37,r8
	mov.l	r6,@(56,r0)
	mov.w	.L33,r0
	add	r15,r8
	mov.l	@(r0,r15),r10
	cmp/gt	r10,r1
	subc	r0,r0
	mul.l	r3,r0
	mov.l	r0,@(12,r13)
	clrt
	mov.w	.L34,r13
	sts	macl,r6
	dmulu.l	r3,r10
	add	r15,r13
	mov	r4,r3
	addc	r5,r3
	sts	mach,r10
	sts	macl,r0
	add	r10,r6
	mov.l	@(4,r15),r10
	mov.l	r6,@(60,r13)
	mov	#0,r6
	addc	r6,r7
	clrt
	addc	r0,r3
	mov.w	.L35,r0
	addc	r6,r7
	mov.l	@(28,r13),r6
	mov.l	r7,@(r0,r15)
	mov.w	.L36,r0
	mov.l	@(r0,r15),r4
	mov.l	@(r0,r15),r5
	dmulu.l	r4,r2
	sts	macl,r4
	mul.l	r5,r6
	sts	mach,r7
	sts	macl,r6
	dmulu.l	r5,r10
	mov	#124,r10
	add	r15,r10
	mov.l	@(24,r10),r10
	sts	macl,r0
	cmp/gt	r10,r1
	subc	r13,r13
	mul.l	r2,r13
	sts	mach,r5
	mov.l	r13,@(24,r8)
	clrt
	add	r5,r6
	mov.l	r6,@(4,r8)
	mov	#0,r5
	sts	macl,r6
	dmulu.l	r10,r2
	mov.w	.L37,r2
	mov	#124,r8
	add	r15,r8
	sts	mach,r13
	add	r15,r2
	add	r13,r6
	mov.l	r6,@(8,r2)
	mov	r7,r6
	mov	#0,r2
	mov	r0,r7
	addc	r6,r7
	mov.w	.L38,r0
	sts	macl,r6
	addc	r5,r2
	clrt
	addc	r7,r6
	addc	r5,r2
	mov	#0,r7
	clrt
	mov.l	r2,@(r0,r15)
	addc	r4,r7
	bra	.L19
	mov	r6,r2
	.align 1
.L20:
	.short	332
.L34:
	.short	188
.L22:
	.short	304
.L37:
	.short	252
.L24:
	.short	228
.L26:
	.short	316
.L27:
	.short	160
.L29:
	.short	320
.L30:
	.short	164
.L33:
	.short	144
.L35:
	.short	312
.L36:
	.short	168
.L38:
	.short	324
	.align 1
.L19:
	mov	#0,r6
	addc	r6,r2
	mov.l	r7,@(48,r8)
	clrt
	mov	#0,r7
	mov.l	r2,@(52,r8)
	addc	r9,r7
	mov	r3,r2
	mov	#0,r3
	addc	r3,r2
	mov.l	@(48,r8),r9
	mov.l	@(52,r8),r10
	clrt
	addc	r7,r9
	add	#-120,r0
	mov.l	r9,@(8,r15)
	addc	r2,r10
	mov.l	@(r0,r15),r2
	mov	#100,r0
	mov.l	r10,@(12,r15)
	add	#64,r2
	mov.l	@(r0,r15),r0
	mov.l	@(12,r2),r4
	mov	#64,r5
	add	r15,r5
	mov.l	@(8,r2),r3
	mul.l	r0,r4
	mov.l	@(40,r5),r5
	mov	#124,r9
	add	r15,r9
	clrt
	sts	macl,r2
	mul.l	r5,r3
	sts	macl,r7
	dmulu.l	r0,r3
	add	r7,r2
	sts	mach,r6
	sts	macl,r5
	add	r2,r6
	mov.l	@(32,r8),r2
	mov.l	@(12,r8),r7
	mov.l	@(8,r15),r10
	and	r11,r2
	mov.l	@(12,r15),r13
	and	r11,r7
	mul.l	r10,r4
	mov.l	@(36,r9),r8
	mov.l	@(16,r9),r0
	sts	macl,r4
	mul.l	r13,r3
	and	r12,r8
	addc	r8,r2
	and	r12,r0
	addc	r0,r7
	sts	macl,r0
	dmulu.l	r10,r3
	add	r0,r4
	mov.w	.L61,r0
	clrt
	sts	mach,r8
	sts	macl,r3
	add	r4,r8
	mov.l	@(40,r9),r4
	mov.l	r3,@(r0,r15)
	mov.l	r8,@(28,r9)
	and	r11,r4
	mov.l	@(20,r9),r3
	mov.l	@(44,r9),r8
	mov.l	@(24,r9),r0
	and	r11,r3
	mov.w	.L60,r9
	and	r12,r8
	addc	r8,r4
	mov	r3,r11
	add	r15,r9
	mov.l	@(16,r9),r10
	and	r12,r0
	addc	r0,r11
	mov.l	r4,@(20,r9)
	clrt
	mov.l	@r10,r9
	negc	r5,r4
	mov.w	.L42,r0
	dmulu.l	r4,r9
	mov.l	@(4,r10),r13
	clrt
	mov.l	r4,@(r0,r15)
	add	#-52,r0
	sts	macl,r10
	mov.l	r4,@(r0,r15)
	addc	r2,r5
	add	#96,r0
	mov.w	.L60,r12
	mov.l	r10,@(r0,r15)
	addc	r7,r6
	mov.l	.L44,r0
	clrt
	subc	r5,r2
	mov	r7,r10
	and	r6,r0
	subc	r0,r10
	mov.w	.L57,r0
	cmp/gt	r10,r1
	add	r15,r12
	subc	r2,r2
	mov.l	r10,@(12,r12)
	mul.l	r9,r2
	mov.l	r2,@(r0,r15)
	cmp/gt	r13,r1
	sts	mach,r3
	sts	macl,r2
	dmulu.l	r10,r9
	subc	r6,r6
	mov	r3,r7
	mov.l	r6,@(32,r12)
	clrt
	sts	macl,r0
	mul.l	r4,r6
	sts	mach,r5
	mov	#124,r8
	add	r15,r8
	add	r2,r5
	sts	macl,r2
	dmulu.l	r13,r4
	mov	#0,r4
	sts	mach,r6
	sts	macl,r3
	add	r2,r6
	addc	r7,r3
	mov	r0,r7
	mov	#0,r2
	mov.w	.L46,r0
	addc	r4,r2
	clrt
	mov	r2,r12
	addc	r3,r7
	addc	r4,r12
	mov.l	@(r0,r15),r4
	mov	#0,r3
	clrt
	addc	r4,r3
	mov	r7,r2
	mov	#0,r7
	mov.l	r3,@(56,r8)
	addc	r7,r2
	mov.l	@(16,r8),r4
	mov	#100,r0
	mov.l	r2,@(60,r8)
	mov.l	@(r0,r15),r2
	clrt
	mov.w	.L47,r0
	addc	r3,r2
	add	r15,r0
	mov.l	r2,@(44,r0)
	mov	#64,r2
	add	r15,r2
	mov.l	@(20,r0),r7
	mov.l	@(40,r2),r3
	mov.l	@(60,r8),r2
	addc	r2,r3
	mov.l	r3,@(48,r0)
	mov.w	.L60,r3
	add	r15,r3
	mov.l	@(28,r3),r3
	mov.l	@(4,r15),r8
	mul.l	r4,r3
	sts	macl,r3
	mul.l	r8,r7
	sts	macl,r2
	dmulu.l	r4,r8
	add	r2,r3
	sts	mach,r2
	sts	macl,r4
	add	r3,r2
	mov.w	.L60,r3
	add	r15,r3
	mov.l	@(52,r3),r7
	cmp/gt	r7,r1
	subc	r3,r3
	clrt
	addc	r7,r4
	mov.l	@(0,r0),r7
	addc	r3,r2
	mov.w	.L50,r0
	cmp/gt	r7,r1
	subc	r3,r3
	clrt
	addc	r7,r4
	mov.l	@(r0,r15),r7
	addc	r3,r2
	clrt
	mov	#0,r3
	addc	r7,r4
	mov	r2,r0
	mov	#68,r2
	addc	r3,r0
	mov	#64,r3
	add	r15,r3
	add	r15,r2
	mov.l	@(48,r3),r7
	mov.l	@(52,r3),r8
	mov.l	@(36,r2),r3
	mov.l	@(32,r2),r2
	cmp/eq	r3,r8
	bf/s	0f
	cmp/hi	r3,r8
	cmp/hi	r2,r7
0:
	mov	#0,r3
	mov	r0,r2
	mov.w	.L51,r0
	movt	r7
	clrt
	addc	r7,r4
	mov.l	@(r0,r15),r7
	add	#-76,r0
	addc	r3,r2
	mov.l	@(r0,r15),r3
	mov.w	.L52,r0
	mul.l	r3,r7
	mov.l	@(r0,r15),r8
	mov.w	.L53,r0
	sts	macl,r7
	mul.l	r14,r8
	mov.l	@(r0,r15),r0
	sts	macl,r3
	dmulu.l	r0,r14
	add	r3,r7
	sts	mach,r3
	sts	macl,r0
	add	r7,r3
	mov.w	.L60,r7
	add	r15,r7
	mov.l	@(36,r7),r8
	cmp/gt	r8,r1
	subc	r7,r7
	clrt
	addc	r8,r0
	addc	r7,r3
	mov.w	.L60,r7
	add	r15,r7
	mov.l	@(48,r7),r8
	cmp/gt	r8,r1
	subc	r7,r7
	clrt
	addc	r8,r0
	mov.w	.L56,r8
	addc	r7,r3
	add	r15,r8
	clrt
	mov.l	@(0,r8),r7
	mov	#0,r8
	addc	r0,r7
	addc	r8,r3
	clrt
	mov	#100,r0
	addc	r7,r4
	addc	r3,r2
	mov.l	r2,@(r0,r15)
	cmp/gt	r5,r1
	mov.w	.L57,r0
	mov.l	@(r0,r15),r2
	add	#-60,r0
	mov.l	@(r0,r15),r3
	subc	r0,r0
	mul.l	r13,r2
	clrt
	mov.w	.L58,r2
	sts	macl,r7
	mul.l	r10,r3
	add	r15,r2
	sts	macl,r3
	dmulu.l	r13,r10
	add	r3,r7
	mov	r4,r10
	sts	macl,r8
	sts	mach,r3
	add	r7,r3
	mov	r5,r7
	addc	r8,r7
	addc	r0,r3
	mov	r6,r0
	cmp/gt	r6,r1
	subc	r5,r5
	clrt
	addc	r7,r0
	addc	r3,r5
	clrt
	mov	#0,r3
	addc	r12,r0
	addc	r3,r5
	mov.w	.L59,r3
	add	r15,r3
	mov.l	@r3,r6
	mov.l	@(4,r3),r7
	mov.l	@(44,r2),r3
	mov.l	@(40,r2),r2
	cmp/eq	r3,r7
	bf/s	0f
	cmp/hi	r3,r7
	cmp/hi	r2,r6
0:
	mov	#0,r3
	mov.w	.L60,r6
	movt	r7
	clrt
	addc	r7,r0
	addc	r3,r5
	mov	#64,r3
	clrt
	add	r15,r3
	addc	r0,r10
	mov.w	.L61,r0
	bra	.L39
	mov.l	@(36,r3),r12
	.align 1
.L61:
	.short	196
.L60:
	.short	188
.L42:
	.short	284
.L57:
	.short	280
.L46:
	.short	328
.L47:
	.short	252
.L50:
	.short	320
.L51:
	.short	212
.L52:
	.short	268
.L53:
	.short	136
.L56:
	.short	316
.L58:
	.short	256
.L59:
	.short	180
.L62:
	.align 2
.L44:
	.long	1073741823
	.align 1
.L39:
	add	r15,r6
	addc	r5,r12
	mov.l	@(r0,r15),r4
	add	#-44,r0
	mov.l	@(r0,r15),r5
	clrt
	add	#56,r0
	negc	r4,r7
	mov.l	@(r0,r15),r0
	clrt
	mov.l	r7,@(52,r6)
	mov.l	r7,@(36,r6)
	mov	r4,r6
	addc	r0,r6
	mov	r5,r2
	mov.l	.L64,r5
	addc	r11,r2
	clrt
	dmulu.l	r9,r7
	and	r2,r5
	mov	r0,r2
	subc	r6,r2
	subc	r5,r11
	mov.w	.L82,r5
	cmp/gt	r11,r1
	mov	#100,r0
	subc	r2,r2
	mov.l	r11,@(r0,r15)
	sts	macl,r8
	mul.l	r9,r2
	mov.w	.L66,r0
	add	r15,r5
	mov.l	r8,@(48,r3)
	clrt
	sts	mach,r3
	mov.l	r2,@(r0,r15)
	mov	#0,r6
	sts	macl,r2
	dmulu.l	r11,r9
	mov.l	@(32,r5),r5
	mov	#64,r8
	add	r15,r8
	mov.w	.L82,r9
	sts	macl,r0
	mul.l	r7,r5
	sts	mach,r4
	add	r15,r9
	add	r2,r4
	sts	macl,r2
	dmulu.l	r7,r13
	mov	r3,r7
	sts	mach,r5
	sts	macl,r3
	add	r2,r5
	addc	r7,r3
	mov	r0,r7
	mov	#0,r2
	mov.w	.L81,r0
	addc	r6,r2
	clrt
	add	r15,r0
	addc	r3,r7
	addc	r6,r2
	mov.l	r2,@(44,r8)
	mov	#0,r3
	mov.l	@(48,r8),r6
	clrt
	mov	r7,r2
	mov	#0,r7
	addc	r6,r3
	mov.l	@(4,r15),r8
	mov	#124,r6
	mov.l	r3,@(0,r9)
	addc	r7,r2
	mov.l	@(28,r9),r7
	add	r15,r6
	mov.l	r2,@(4,r9)
	mov.l	@(24,r6),r6
	clrt
	mov.l	@(8,r15),r2
	mul.l	r6,r7
	addc	r3,r2
	mov.l	@(4,r9),r3
	mov.l	r2,@(36,r0)
	mov.l	@(12,r15),r2
	mov.l	@(24,r0),r7
	addc	r3,r2
	mov.l	r2,@(40,r0)
	sts	macl,r2
	mul.l	r8,r7
	sts	macl,r3
	dmulu.l	r6,r8
	add	r3,r2
	mov.w	.L81,r8
	mov.w	.L81,r6
	sts	mach,r7
	sts	macl,r0
	add	r15,r8
	add	r2,r7
	mov.w	.L81,r2
	add	r15,r6
	add	r15,r2
	mov.l	@(12,r6),r6
	mov.l	@(4,r2),r3
	mul.l	r14,r6
	cmp/gt	r3,r1
	subc	r2,r2
	clrt
	addc	r3,r0
	mov.l	@(8,r8),r3
	addc	r2,r7
	cmp/gt	r3,r1
	subc	r2,r2
	clrt
	addc	r3,r0
	addc	r2,r7
	mov.w	.L72,r2
	clrt
	add	r15,r2
	mov.l	@(8,r2),r3
	mov	#0,r2
	sts	macl,r6
	addc	r3,r0
	mov	#124,r3
	add	r15,r3
	mov.l	@(48,r3),r8
	addc	r2,r7
	mov.l	@(8,r15),r2
	mov.l	@(52,r3),r9
	mov.l	@(12,r15),r3
	cmp/eq	r3,r9
	bf/s	0f
	cmp/hi	r3,r9
	cmp/hi	r2,r8
0:
	mov.w	.L82,r8
	movt	r3
	clrt
	add	r15,r8
	mov.l	@(24,r8),r9
	mov	#124,r8
	add	r15,r8
	mov.l	@(20,r8),r8
	addc	r3,r0
	mov	#0,r2
	mul.l	r8,r9
	addc	r2,r7
	sts	macl,r2
	dmulu.l	r14,r8
	add	r2,r6
	sts	mach,r2
	sts	macl,r3
	add	r6,r2
	mov.w	.L82,r6
	add	r15,r6
	mov.l	@(56,r6),r8
	cmp/gt	r8,r1
	subc	r6,r6
	clrt
	addc	r8,r3
	addc	r6,r2
	mov.w	.L82,r6
	add	r15,r6
	mov.l	@(60,r6),r8
	cmp/gt	r8,r1
	subc	r6,r6
	clrt
	addc	r8,r3
	mov.w	.L81,r8
	addc	r6,r2
	add	r15,r8
	clrt
	mov.l	@(60,r8),r6
	mov	#0,r8
	addc	r6,r3
	addc	r8,r2
	clrt
	addc	r0,r3
	mov.w	.L77,r0
	addc	r7,r2
	mov.l	@(r0,r15),r9
	add	#16,r0
	mov.l	@(r0,r15),r0
	cmp/gt	r4,r1
	mul.l	r11,r9
	mov.w	.L82,r9
	sts	macl,r6
	mul.l	r13,r0
	subc	r0,r0
	clrt
	add	r15,r9
	sts	macl,r7
	dmulu.l	r11,r13
	add	r7,r6
	mov.w	.L82,r13
	sts	macl,r8
	sts	mach,r7
	add	r15,r13
	add	r6,r7
	mov	r4,r6
	addc	r8,r6
	mov.w	.L80,r8
	addc	r0,r7
	mov	r5,r0
	cmp/gt	r5,r1
	mov	#64,r5
	subc	r4,r4
	clrt
	add	r15,r5
	addc	r6,r0
	mov.l	@(44,r5),r6
	addc	r7,r4
	mov	r10,r5
	clrt
	mov	#0,r7
	addc	r6,r0
	mov.l	@(0,r9),r6
	add	r15,r8
	addc	r7,r4
	mov.l	@(4,r9),r7
	mov.l	@(36,r8),r9
	mov.l	@(32,r8),r8
	cmp/eq	r9,r7
	bf/s	0f
	cmp/hi	r9,r7
	cmp/hi	r8,r6
0:
	mov	#0,r6
	mov	#-30,r9
	movt	r7
	clrt
	addc	r0,r7
	addc	r6,r4
	mov	r12,r6
	clrt
	shld	r9,r5
	addc	r7,r3
	mov	r10,r7
	mov.w	.L81,r10
	addc	r4,r2
	cmp/gt	r12,r1
	shll2	r7
	add	r15,r10
	mov	r7,r11
	mov.l	@(48,r10),r4
	mov	#-30,r7
	shll2	r6
	mov	r5,r14
	shld	r9,r4
	mov	r2,r9
	subc	r5,r5
	or	r4,r11
	mov.l	r5,@(24,r13)
	or	r6,r14
	mov	r12,r4
	mov	r3,r5
	shad	r7,r4
	mov	r2,r6
	shld	r7,r5
	shll2	r6
	mov.l	r4,@(20,r13)
	mov.l	@(40,r10),r4
	mov	r5,r10
	or	r6,r10
	mov.w	.L82,r6
	cmp/gt	r2,r1
	shad	r7,r9
	add	r15,r6
	mov.l	@(16,r6),r0
	subc	r12,r12
	mov.l	@(40,r6),r1
	mov	#8,r2
	add	#8,r0
	mov.l	r9,@(28,r6)
	shld	r7,r4
	mov.l	r12,@(32,r6)
	shll2	r3
	mov.l	r0,@(16,r6)
	mov.l	r2,@(40,r6)
	bra	.L63
	mov	r3,r13
	.align 1
.L82:
	.short	188
.L66:
	.short	236
.L81:
	.short	252
.L72:
	.short	316
.L77:
	.short	220
.L80:
	.short	256
.L83:
	.align 2
.L64:
	.long	1073741823
	.align 1
.L63:
	or	r4,r13
	mov	r11,r4
	mov	r14,r11
	mov	r1,r14
	mov	#96,r0
	.align 2
.L125:
	mov.l	@(12,r14),r2
	mov.l	@(r0,r15),r3
	add	#60,r0
	mov.l	@(r0,r15),r6
	mov	#0,r8
	mov.l	@(12,r3),r5
	mov	#64,r12
	mov.l	@(8,r3),r7
	add	r15,r12
	mov.l	r5,@r15
	dmulu.l	r7,r6
	mov.l	@r15,r9
	mov.l	@(8,r14),r3
	cmp/gt	r9,r8
	mov	#124,r8
	subc	r1,r1
	sts	macl,r0
	mul.l	r6,r1
	add	r15,r8
	mov.l	r1,@(44,r12)
	mov.l	@(32,r8),r8
	clrt
	sts	mach,r5
	sts	macl,r6
	dmulu.l	r9,r8
	mov	#124,r8
	add	r15,r8
	sts	mach,r9
	sts	macl,r1
	mov.l	@(12,r8),r8
	add	r9,r6
	mov.l	r6,@(48,r12)
	mov	#124,r9
	mov.w	.L97,r12
	add	r15,r9
	addc	r5,r1
	add	r15,r12
	mov.l	@(16,r12),r12
	mov	#0,r5
	mul.l	r7,r12
	sts	macl,r6
	dmulu.l	r7,r8
	sts	mach,r12
	sts	macl,r8
	add	r12,r6
	mov.w	.L93,r12
	mov.l	r6,@(48,r9)
	mov	#0,r9
	mov	#0,r6
	addc	r9,r6
	clrt
	add	r15,r12
	addc	r8,r1
	addc	r5,r6
	mov.l	r6,@(56,r12)
	clrt
	mov	#0,r6
	addc	r0,r6
	addc	r5,r1
	mov	r6,r0
	clrt
	mov	#124,r8
	addc	r4,r0
	mov.l	r6,@(56,r15)
	mov.l	r0,@(40,r15)
	add	r15,r8
	mov.w	.L87,r0
	mov	#0,r6
	mov.l	r1,@(60,r15)
	addc	r11,r1
	mov.l	@(r0,r15),r4
	cmp/gt	r2,r6
	mov.l	@(36,r8),r11
	subc	r9,r9
	dmulu.l	r3,r4
	add	#112,r0
	mov.l	r1,@(44,r15)
	mov.l	@(r0,r15),r0
	clrt
	sts	macl,r4
	mul.l	r11,r9
	sts	mach,r5
	mov.l	r9,@(28,r8)
	sts	macl,r6
	dmulu.l	r2,r11
	mov.l	@(16,r8),r8
	sts	macl,r1
	mul.l	r3,r0
	sts	mach,r12
	addc	r5,r1
	mov	#0,r5
	add	r6,r12
	sts	macl,r6
	dmulu.l	r3,r8
	mov	#0,r8
	sts	mach,r11
	sts	macl,r0
	add	r6,r11
	mov	#0,r6
	addc	r8,r6
	clrt
	mov	#124,r8
	addc	r0,r1
	mov.w	.L88,r0
	addc	r5,r6
	mov.l	r6,@(r0,r15)
	clrt
	mov	#0,r6
	addc	r4,r6
	mov	#64,r0
	add	r15,r0
	addc	r5,r1
	mov.l	r6,@(0,r0)
	mov.l	r1,@(4,r0)
	clrt
	mov.l	@(40,r15),r1
	add	r15,r8
	mov.l	@(44,r15),r5
	addc	r6,r1
	mov.l	@(4,r0),r6
	mov.l	r1,@(32,r15)
	addc	r6,r5
	mov.l	r5,@(36,r15)
	clrt
	mov.l	@(40,r8),r8
	mov.l	@(44,r0),r0
	dmulu.l	r7,r8
	mov.l	@r15,r1
	sts	macl,r5
	mul.l	r8,r0
	sts	mach,r6
	mov.w	.L89,r0
	sts	macl,r4
	dmulu.l	r1,r8
	mov	#124,r8
	add	r15,r8
	sts	mach,r9
	sts	macl,r1
	mov.l	@(20,r8),r8
	add	r9,r4
	mov.l	r4,@(r0,r15)
	add	#84,r0
	mov.l	@(r0,r15),r4
	addc	r6,r1
	mov	#0,r6
	mul.l	r7,r4
	sts	macl,r0
	dmulu.l	r7,r8
	mov.w	.L93,r8
	sts	mach,r7
	add	r15,r8
	sts	macl,r4
	add	r7,r0
	mov.l	r0,@(0,r8)
	mov	#0,r7
	mov	#0,r0
	addc	r0,r7
	mov.w	.L97,r0
	clrt
	addc	r4,r1
	addc	r6,r7
	mov.l	r7,@(r0,r15)
	clrt
	mov	#0,r7
	addc	r5,r7
	addc	r6,r1
	mov	r7,r0
	clrt
	mov.l	r7,@(48,r15)
	addc	r13,r0
	mov.l	r1,@(52,r15)
	mov.l	r0,@(24,r15)
	addc	r10,r1
	mov.w	.L92,r0
	clrt
	mov.l	r1,@(28,r15)
	mov.l	@(r0,r15),r4
	add	#-16,r0
	mov.l	@(r0,r15),r6
	add	#16,r0
	dmulu.l	r3,r4
	mov.l	@(r0,r15),r5
	add	#108,r0
	mov.l	@(r0,r15),r10
	add	#-128,r0
	sts	macl,r7
	mul.l	r5,r6
	sts	mach,r4
	mov.l	@(r0,r15),r13
	add	#108,r0
	sts	macl,r6
	dmulu.l	r2,r5
	sts	macl,r1
	mul.l	r3,r10
	sts	mach,r9
	sts	macl,r5
	dmulu.l	r3,r13
	add	r9,r6
	mov	r4,r3
	mov.l	r6,@(8,r8)
	addc	r3,r1
	sts	mach,r8
	sts	macl,r6
	mov	#0,r4
	mov.w	.L93,r9
	add	r5,r8
	mov	#0,r5
	addc	r5,r4
	mov.l	@(24,r15),r5
	clrt
	mov	#0,r3
	addc	r6,r1
	addc	r3,r4
	clrt
	mov.l	r4,@(r0,r15)
	addc	r7,r3
	mov.l	@(28,r15),r7
	mov	#0,r6
	mov	#64,r4
	addc	r6,r1
	add	r15,r4
	clrt
	mov.l	r3,@(8,r4)
	add	#-52,r0
	mov.l	r1,@(12,r4)
	addc	r3,r5
	mov.w	.L97,r4
	addc	r1,r7
	mov.l	@(r0,r15),r10
	add	#-16,r0
	add	r15,r4
	mov.l	r5,@(16,r15)
	mov.l	@r10,r3
	add	r15,r0
	mov.l	@(32,r4),r4
	add	r15,r9
	mov.w	.L97,r5
	dmulu.l	r4,r3
	add	r15,r5
	mov.l	@(12,r0),r6
	mov.l	@(28,r5),r5
	sts	macl,r13
	mul.l	r3,r5
	sts	mach,r4
	mov.l	r7,@(20,r15)
	sts	macl,r7
	dmulu.l	r3,r6
	mov.l	@(4,r10),r1
	add	#8,r10
	mov.l	r10,@(16,r0)
	sts	mach,r10
	mov.l	@(44,r9),r9
	sts	macl,r6
	add	r7,r10
	mov	#0,r7
	cmp/gt	r1,r7
	subc	r0,r0
	mul.l	r9,r0
	clrt
	addc	r4,r6
	sts	macl,r5
	dmulu.l	r1,r9
	mov.w	.L97,r9
	mov	#0,r4
	sts	macl,r7
	add	r15,r9
	mov.l	r7,@(8,r9)
	mov	#0,r7
	sts	mach,r9
	add	r5,r9
	mov	#0,r5
	addc	r7,r5
	sts	macl,r7
	clrt
	addc	r6,r7
	addc	r5,r4
	mov.l	r4,@(8,r15)
	mov	#0,r6
	clrt
	mov	#64,r4
	addc	r13,r6
	mov.w	.L97,r13
	add	r15,r4
	mov.l	r6,@(16,r4)
	mov	#0,r5
	addc	r5,r7
	mov.l	@(32,r15),r6
	bra	.L84
	mov.l	@(16,r4),r5
	.align 1
.L97:
	.short	252
.L93:
	.short	188
.L87:
	.short	160
.L88:
	.short	248
.L89:
	.short	180
.L92:
	.short	168
	.align 1
.L84:
	clrt
	add	r15,r13
	mov.l	r7,@(20,r4)
	addc	r5,r6
	mov.l	@(20,r13),r13
	mov	#124,r5
	add	r15,r5
	mov.l	r6,@(4,r5)
	mov.l	@(36,r15),r6
	mul.l	r2,r13
	addc	r7,r6
	mov.l	@(28,r5),r4
	mov.l	r6,@(8,r5)
	mov	#0,r13
	mov.l	@(16,r5),r5
	cmp/gt	r12,r13
	sts	macl,r7
	mul.l	r5,r4
	mov.w	.L108,r4
	sts	macl,r6
	dmulu.l	r2,r5
	add	r6,r7
	add	r15,r4
	sts	mach,r6
	sts	macl,r5
	add	r7,r6
	mov	r12,r7
	subc	r12,r12
	clrt
	addc	r5,r7
	mov	r11,r5
	addc	r6,r12
	cmp/gt	r11,r13
	mov	r12,r11
	subc	r6,r6
	clrt
	mov	#64,r13
	addc	r7,r5
	mov.l	@(60,r4),r7
	addc	r6,r11
	mov.l	@(32,r15),r4
	clrt
	mov	#0,r6
	addc	r5,r7
	mov	#64,r5
	add	r15,r5
	addc	r11,r6
	mov.l	@(0,r5),r11
	mov.l	@(4,r5),r12
	add	r15,r13
	mov.l	@(36,r15),r5
	cmp/eq	r5,r12
	bf/s	0f
	cmp/hi	r5,r12
	cmp/hi	r4,r11
0:
	mov.l	@r15,r12
	movt	r11
	clrt
	addc	r11,r7
	mov.w	.L110,r11
	mov.l	@(44,r13),r4
	mov	#124,r13
	add	r15,r11
	mov.l	@(16,r11),r11
	add	r15,r13
	mov.l	@(12,r13),r13
	mov	#0,r5
	mul.l	r12,r11
	addc	r5,r6
	sts	macl,r5
	mul.l	r13,r4
	mov	#0,r4
	sts	macl,r11
	dmulu.l	r12,r13
	add	r11,r5
	mov	#64,r13
	sts	mach,r11
	add	r15,r13
	sts	macl,r12
	add	r5,r11
	mov.l	@(48,r13),r5
	cmp/gt	r5,r4
	mov	#124,r4
	subc	r13,r13
	add	r15,r4
	clrt
	addc	r12,r5
	mov.l	@(48,r4),r12
	addc	r11,r13
	mov	#0,r11
	cmp/gt	r12,r11
	mov	#64,r4
	subc	r11,r11
	clrt
	add	r15,r4
	addc	r12,r5
	addc	r13,r11
	mov.w	.L108,r13
	clrt
	add	r15,r13
	mov.l	@(56,r13),r12
	mov	#0,r13
	addc	r5,r12
	mov.l	@(44,r15),r5
	mov.l	r12,@(48,r4)
	addc	r13,r11
	mov.l	@(56,r15),r12
	mov.l	@(40,r15),r4
	mov.l	@(60,r15),r13
	cmp/eq	r5,r13
	bf/s	0f
	cmp/hi	r5,r13
	cmp/hi	r4,r12
0:
	mov	#64,r12
	add	r15,r12
	mov.l	@(48,r12),r12
	movt	r5
	clrt
	mov	#0,r13
	addc	r12,r5
	mov.w	.L108,r4
	addc	r13,r11
	mov.w	.L110,r13
	add	r15,r4
	clrt
	add	r15,r13
	mov.l	@(28,r13),r13
	addc	r7,r5
	mov.l	@(12,r4),r4
	addc	r6,r11
	mul.l	r1,r13
	mov	#0,r13
	cmp/gt	r10,r13
	sts	macl,r7
	mul.l	r4,r0
	sts	macl,r6
	dmulu.l	r1,r4
	add	r6,r7
	mov.l	@(8,r15),r4
	sts	mach,r6
	sts	macl,r12
	add	r7,r6
	mov	r10,r7
	subc	r10,r10
	clrt
	addc	r12,r7
	mov.w	.L104,r12
	addc	r6,r10
	mov	r9,r6
	cmp/gt	r9,r13
	mov	#64,r13
	subc	r9,r9
	clrt
	add	r15,r13
	addc	r7,r6
	addc	r10,r9
	clrt
	mov	#0,r7
	addc	r6,r4
	mov.l	@(16,r13),r6
	add	r15,r12
	addc	r7,r9
	mov.l	@(20,r13),r7
	mov.l	@(4,r12),r13
	mov.l	@(0,r12),r12
	cmp/eq	r13,r7
	bf/s	0f
	cmp/hi	r13,r7
	cmp/hi	r12,r6
0:
	mov	#0,r7
	mov.w	.L108,r13
	movt	r6
	clrt
	addc	r6,r4
	addc	r7,r9
	clrt
	add	r15,r13
	addc	r5,r4
	mov.w	.L108,r5
	addc	r9,r11
	mov.l	@(20,r13),r13
	add	r15,r5
	clrt
	mov.l	@(52,r5),r6
	addc	r13,r4
	mov.l	@(48,r5),r10
	dmulu.l	r3,r6
	mov.l	@(24,r5),r7
	mov.w	.L108,r13
	addc	r11,r7
	sts	macl,r12
	mov	#64,r11
	clrt
	mul.l	r3,r10
	add	r15,r11
	mov.l	@(36,r11),r11
	add	r15,r13
	sts	mach,r9
	sts	macl,r5
	dmulu.l	r3,r11
	mov.l	@(36,r13),r13
	sts	macl,r6
	mul.l	r13,r0
	sts	mach,r11
	addc	r9,r6
	mov	#0,r9
	add	r5,r11
	sts	macl,r5
	dmulu.l	r1,r13
	mov	#0,r13
	sts	mach,r10
	sts	macl,r3
	add	r5,r10
	mov	#0,r5
	addc	r13,r5
	mov.w	.L108,r13
	clrt
	addc	r6,r3
	addc	r5,r9
	mov	#0,r6
	clrt
	addc	r12,r6
	mov.l	r9,@(8,r15)
	mov	#0,r5
	mov.l	@(16,r15),r12
	mov	#64,r9
	add	r15,r9
	addc	r5,r3
	mov.l	r6,@(24,r9)
	mov.l	r3,@(28,r9)
	clrt
	mov.l	@(28,r9),r5
	addc	r6,r12
	mov.l	@(20,r15),r3
	add	r15,r13
	mov.w	.L110,r6
	addc	r5,r3
	mov.l	r12,@(56,r9)
	add	r15,r6
	mov.l	r3,@(60,r9)
	mov.l	@(24,r6),r6
	mov	#124,r9
	add	r15,r9
	mul.l	r2,r6
	mov.l	@(28,r9),r12
	mov	#124,r9
	add	r15,r9
	mov.l	@(24,r9),r9
	mov	#0,r5
	sts	macl,r3
	mul.l	r9,r12
	mov.l	@(16,r15),r12
	sts	macl,r6
	dmulu.l	r2,r9
	add	r6,r3
	sts	mach,r2
	sts	macl,r6
	add	r3,r2
	mov.l	@(8,r13),r3
	mov.w	.L110,r13
	cmp/gt	r3,r5
	subc	r5,r5
	clrt
	add	r15,r13
	addc	r6,r3
	mov	r2,r6
	addc	r5,r6
	mov	r8,r2
	shll	r8
	subc	r5,r5
	clrt
	addc	r2,r3
	bra	.L98
	addc	r6,r5
	.align 1
.L108:
	.short	188
.L110:
	.short	252
.L104:
	.short	128
.L98:
	mov.l	@(4,r13),r6
	mov	#64,r13
	clrt
	add	r15,r13
	mov.l	@(8,r13),r8
	addc	r6,r3
	mov	#0,r2
	mov.l	@(12,r13),r9
	addc	r2,r5
	mov.l	@(20,r15),r13
	cmp/eq	r13,r9
	bf/s	0f
	cmp/hi	r13,r9
	cmp/hi	r12,r8
0:
	mov	#124,r9
	add	r15,r9
	movt	r6
	clrt
	mov	r6,r13
	addc	r3,r13
	mov.w	.L113,r3
	addc	r5,r2
	mov	#64,r6
	mov.l	@r15,r5
	add	r15,r3
	mov.l	@(12,r3),r3
	add	r15,r6
	mov.l	@(44,r6),r8
	mov	#124,r6
	mul.l	r5,r3
	add	r15,r6
	mov.l	@(20,r6),r6
	mov	#0,r12
	sts	macl,r5
	mul.l	r6,r8
	mov.l	@r15,r8
	sts	macl,r3
	dmulu.l	r8,r6
	add	r3,r5
	mov.l	@(28,r15),r6
	sts	mach,r3
	sts	macl,r8
	add	r5,r3
	mov.l	@(56,r9),r5
	mov.w	.L119,r9
	cmp/gt	r5,r12
	subc	r12,r12
	add	r15,r9
	clrt
	addc	r8,r5
	mov	r3,r8
	mov.l	@(0,r9),r3
	addc	r12,r8
	mov	#0,r12
	mov.w	.L113,r9
	cmp/gt	r3,r12
	subc	r12,r12
	clrt
	add	r15,r9
	addc	r5,r3
	addc	r8,r12
	mov.l	@(0,r9),r8
	clrt
	mov	#0,r5
	addc	r8,r3
	mov.l	@(48,r15),r8
	addc	r5,r12
	mov.l	@(24,r15),r5
	mov.l	@(52,r15),r9
	cmp/eq	r6,r9
	bf/s	0f
	cmp/hi	r6,r9
	cmp/hi	r5,r8
0:
	mov.w	.L119,r6
	add	r15,r6
	mov.l	@(48,r6),r6
	movt	r8
	clrt
	mov	#0,r5
	mul.l	r1,r6
	addc	r8,r3
	mov.l	@(8,r15),r9
	mov	#64,r8
	addc	r5,r12
	add	r15,r8
	clrt
	mov.l	@(36,r8),r8
	addc	r13,r3
	addc	r2,r12
	sts	macl,r2
	mul.l	r8,r0
	cmp/gt	r11,r5
	subc	r5,r5
	sts	macl,r6
	dmulu.l	r1,r8
	add	r6,r2
	clrt
	sts	macl,r6
	sts	mach,r1
	add	r2,r1
	mov	r11,r2
	addc	r6,r2
	addc	r1,r5
	mov	r10,r1
	shll	r10
	subc	r6,r6
	clrt
	mov	#64,r11
	addc	r2,r1
	addc	r5,r6
	mov	#120,r10
	clrt
	add	r15,r11
	add	r15,r10
	mov.l	@(24,r11),r0
	addc	r1,r9
	mov.l	@(28,r11),r1
	mov	#0,r2
	mov.l	@(4,r10),r11
	mov.l	@r10,r10
	addc	r2,r6
	mov	#64,r5
	cmp/eq	r11,r1
	bf/s	0f
	cmp/hi	r11,r1
	cmp/hi	r10,r0
0:
	mov.w	.L115,r0
	mov.l	@(r0,r15),r11
	movt	r2
	clrt
	add	#4,r0
	mov.w	.L119,r10
	mov.l	@(r0,r15),r13
	addc	r2,r9
	mov	#0,r1
	add	#-92,r0
	addc	r1,r6
	mov.l	@(r0,r15),r1
	mov	#96,r0
	clrt
	mov.l	@(r0,r15),r0
	mov	#124,r2
	add	r15,r2
	mov.l	r1,@r0
	addc	r3,r9
	mov.l	@(8,r2),r2
	addc	r6,r12
	mov.l	.L118,r1
	clrt
	addc	r11,r9
	mov	r4,r3
	and	r2,r1
	mov.l	r1,@(4,r0)
	add	r15,r5
	add	#8,r0
	mov	r7,r1
	mov	#-30,r6
	mov.l	r0,@(32,r5)
	addc	r13,r12
	mov	r7,r13
	mov	#0,r0
	cmp/gt	r7,r0
	shld	r6,r3
	shll2	r1
	mov	r3,r11
	add	r15,r10
	mov.l	@(60,r5),r3
	or	r1,r11
	mov	r12,r7
	subc	r1,r1
	mov.l	r1,@(24,r10)
	shld	r6,r2
	mov.l	.L118,r1
	shll2	r4
	or	r2,r4
	mov.l	@(56,r5),r2
	mov.w	.L119,r5
	and	r3,r1
	cmp/gt	r12,r0
	mov.l	r1,@(4,r14)
	add	r15,r5
	mov	r9,r1
	shad	r6,r13
	mov.l	r2,@r14
	shll2	r9
	mov.l	r13,@(20,r10)
	subc	r8,r8
	mov	r9,r13
	shad	r6,r7
	mov.l	r8,@(32,r5)
	mov.l	r7,@(28,r5)
	shld	r6,r1
	mov.l	@(40,r5),r9
	shld	r6,r3
	mov	r12,r2
	shll2	r2
	dt	r9
	mov	r1,r10
	mov.l	r9,@(40,r5)
	add	#8,r14
	or	r3,r13
	bt/s	.L124
	or	r2,r10
	bra	.L125
	mov	#96,r0
.L124:
	mov.w	.L120,r0
	mov.l	@(r0,r15),r12
	add	#4,r0
	mov.l	@(r0,r15),r1
	mov.l	r4,@(0,r12)
	mov.l	r11,@(4,r12)
	mov.l	r13,@(0,r1)
	mov.l	r10,@(4,r1)
	mov.w	.L121,r7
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
.L113:
	.short	252
.L119:
	.short	188
.L115:
	.short	216
.L120:
	.short	304
.L121:
	.short	332
.L122:
	.align 2
.L118:
	.long	1073741823
	.size	p521_modinv64_update_de_62, .-p521_modinv64_update_de_62
	.align 1
	.align 2
	.type	p521_modinv64, @function

