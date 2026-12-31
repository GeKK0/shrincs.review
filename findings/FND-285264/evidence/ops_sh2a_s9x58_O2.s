	.file	"ops.c"
	.text
	.text
	.align 1
	.align 2
	.global	_wadd
	.type	_wadd, @function
_wadd:
	mov	#9,r1
	.align 2
.L2:
	mov.l	@r4+,r2
	mov.l	@r4+,r3
	clrt
	mov.l	@r5+,r6
	mov.l	@r5+,r7
	mov	r4,r0
	add	#-8,r0
	addc	r7,r3
	addc	r6,r2
	mov.l	r3,@(4,r0)
	dt	r1
	bf.s	.L2
	mov.l	r2,@r0
	rts	
	mov	#0,r0
	.size	_wadd, .-_wadd
	.align 1
	.align 2
	.global	_wneg
	.type	_wneg, @function
_wneg:
	mov.l	r8,@-r15
	add	#1,r6
	mov.l	r9,@-r15
	mov	#-1,r2
	mov.l	.L9,r1
	mov	r5,r8
	mov.l	.L10,r0
	mov.l	r10,@-r15
	mov	r6,r10
	add	r10,r10
	tst	r1,r6
	dmulu.l	r2,r10
	nott
	mov	r10,r1
	mov.l	r11,@-r15
	subc	r11,r11
	mulr	r0,r1
	sts	mach,r7
	sts	macl,r0
	sub	r11,r1
	mov	#8,r6
	add	r1,r7
	mov	r4,r1
	.align 2
.L6:
	mov.l	@r8+,r2
	mov.l	@r8+,r3
	clrt
	mov	r0,r9
	subc	r3,r9
	mov	r7,r3
	subc	r2,r3
	mov.l	r9,@(4,r1)
	mov.l	r3,@r1
	dt	r6
	bf.s	.L6
	add	#8,r1
	mov.l	.L11,r0
	mov	#-1,r1
	dmulu.l	r1,r10
	mov	r10,r3
	mov.l	@(68,r5),r7
	clrt
	mulr	r0,r3
	sts	mach,r1
	sts	macl,r2
	sub	r11,r3
	mov.l	@r15+,r11
	add	r3,r1
	mov.l	@(64,r5),r3
	mov.l	@r15+,r10
	subc	r7,r2
	mov.l	@r15+,r9
	subc	r3,r1
	mov.l	@r15+,r8
	mov.l	r1,@(64,r4)
	mov.l	r2,@(68,r4)
	rts	
	mov	#0,r0
.L12:
	.align 2
.L9:
	.long	1073741824
.L10:
	.long	67108863
.L11:
	.long	33554431
	.size	_wneg, .-_wneg
	.align 1
	.align 2
	.global	_wsub
	.type	_wsub, @function
_wsub:
	mov.l	r8,@-r15
	add	#1,r7
	mov.l	r9,@-r15
	mov	#-1,r2
	mov.l	r10,@-r15
	mov	#8,r9
	mov.l	r11,@-r15
	mov	r6,r11
	mov.l	r12,@-r15
	mov	r7,r12
	mov.l	.L17,r1
	add	r12,r12
	mov.l	.L18,r0
	dmulu.l	r2,r12
	tst	r1,r7
	mov	r12,r1
	mov.l	r13,@-r15
	nott
	mulr	r0,r1
	sts	mach,r8
	subc	r13,r13
	mov.l	r14,@-r15
	sts	macl,r10
	sub	r13,r1
	mov	r5,r14
	add	r1,r8
	mov	r4,r7
	.align 2
.L14:
	mov.l	@r14+,r2
	mov.l	@r14+,r3
	clrt
	mov.l	@r11+,r0
	mov.l	@r11+,r1
	addc	r10,r3
	addc	r8,r2
	clrt
	subc	r1,r3
	subc	r0,r2
	mov.l	r3,@(4,r7)
	mov.l	r2,@r7
	dt	r9
	bf.s	.L14
	add	#8,r7
	mov.l	@(68,r6),r7
	clrt
	mov.l	@(68,r5),r1
	mov.l	@(64,r6),r3
	mov.l	@(64,r5),r2
	mov.l	.L19,r0
	subc	r7,r1
	mov	r12,r7
	mov.l	@r15+,r14
	subc	r3,r2
	mov	#-1,r3
	clrt
	dmulu.l	r3,r12
	mulr	r0,r7
	sts	macl,r6
	sts	mach,r3
	sub	r13,r7
	mov.l	@r15+,r13
	mov.l	@r15+,r12
	addc	r6,r1
	mov.l	@r15+,r11
	add	r7,r3
	mov.l	@r15+,r10
	addc	r3,r2
	mov.l	@r15+,r9
	mov.l	@r15+,r8
	mov.l	r2,@(64,r4)
	mov.l	r1,@(68,r4)
	rts	
	mov	#0,r0
.L20:
	.align 2
.L17:
	.long	1073741824
.L18:
	.long	67108863
.L19:
	.long	33554431
	.size	_wsub, .-_wsub
	.align 1
	.align 2
	.global	_wmul
	.type	_wmul, @function
_wmul:
	mov.l	r8,@-r15
	mov	r5,r8
	shll	r8
	subc	r8,r8
	mov	#9,r7
	.align 2
.L22:
	mov.l	@(4,r4),r3
	mov	r8,r1
	mov.l	@r4,r2
	add	#8,r4
	mov	r4,r6
	add	#-8,r6
	mov	r3,r0
	dt	r7
	mulr	r0,r1
	mov	r5,r0
	dmulu.l	r3,r5
	mulr	r0,r2
	sts	macl,r3
	add	r1,r2
	sts	mach,r1
	mov.l	r3,@(4,r6)
	add	r2,r1
	bf.s	.L22
	mov.l	r1,@r6
	mov	#0,r0
	rts	
	mov.l	@r15+,r8
	.size	_wmul, .-_wmul
	.align 1
	.align 2
	.global	_whalf
	.type	_whalf, @function
_whalf:
	mov.l	@(4,r4),r0
	clrt
	mov.l	r8,@-r15
	mov	#0,r5
	mov.l	r9,@-r15
	mov.l	r10,@-r15
	and	#1,r0
	mov.l	r11,@-r15
	negc	r0,r0
	mov.l	@(12,r4),r10
	mov	#0,r11
	mov.l	.L26,r1
	negc	r11,r11
	mov.l	@(8,r4),r6
	clrt
	mov.l	r12,@-r15
	mov	r10,r7
	and	r11,r1
	mov.l	@(20,r4),r2
	addc	r0,r7
	mov.l	r13,@-r15
	mov.l	@(16,r4),r3
	addc	r1,r6
	mov.l	r14,@-r15
	clrt
	add	#-40,r15
	mov.l	@(60,r4),r13
	addc	r0,r2
	mov.l	@(56,r4),r12
	addc	r1,r3
	mov.l	r2,@(4,r15)
	mov.l	@(28,r4),r2
	clrt
	mov.l	r3,@r15
	mov.l	@(24,r4),r3
	addc	r0,r2
	mov.l	.L27,r10
	mov.l	r2,@(12,r15)
	addc	r1,r3
	mov.l	@(36,r4),r2
	mov.l	r3,@(8,r15)
	clrt
	mov.l	@(32,r4),r3
	and	r11,r10
	addc	r0,r2
	mov.l	r2,@(20,r15)
	addc	r1,r3
	mov.l	@(44,r4),r2
	mov.l	r3,@(16,r15)
	clrt
	mov.l	@(40,r4),r3
	addc	r0,r2
	mov.l	r2,@(28,r15)
	addc	r1,r3
	mov.l	@(52,r4),r2
	mov.l	r3,@(24,r15)
	clrt
	mov.l	@(48,r4),r3
	addc	r0,r2
	mov.l	r2,@(36,r15)
	addc	r1,r3
	clrt
	mov.l	r3,@(32,r15)
	addc	r0,r13
	mov.l	@(68,r4),r9
	addc	r1,r12
	mov.l	@(64,r4),r8
	clrt
	mov.l	@(4,r4),r3
	addc	r0,r9
	mov.l	@r4,r2
	addc	r10,r8
	mov	r7,r10
	clrt
	addc	r0,r3
	addc	r1,r2
	shlr	r2
	rotcr	r3
	mov	#25,r1
	clrt
	shld	r1,r10
	movi20s	#33554432,r1
	addc	r3,r5
	mov	r10,r0
	and	r1,r0
	mov.l	r5,@(4,r4)
	addc	r0,r2
	mov.l	@(4,r15),r5
	shlr	r6
	mov.l	r2,@r4
	rotcr	r7
	mov	#25,r2
	clrt
	shld	r2,r5
	mov	#0,r2
	mov	r5,r3
	addc	r7,r2
	mov.l	r2,@(12,r4)
	and	r1,r3
	mov.l	@(12,r15),r2
	addc	r6,r3
	mov.l	r3,@(8,r4)
	mov	#25,r3
	mov	#0,r7
	shld	r3,r2
	mov.l	@(4,r15),r3
	mov	r2,r6
	mov.l	@r15,r2
	and	r1,r6
	mov	#0,r0
	shlr	r2
	rotcr	r3
	clrt
	addc	r3,r7
	addc	r2,r6
	mov.l	@(20,r15),r2
	mov	#25,r3
	mov.l	r6,@(16,r4)
	mov.l	r7,@(20,r4)
	mov	#0,r7
	shld	r3,r2
	mov.l	@(12,r15),r3
	mov	r2,r6
	mov.l	@(8,r15),r2
	and	r1,r6
	shlr	r2
	rotcr	r3
	clrt
	addc	r3,r7
	addc	r2,r6
	mov.l	@(28,r15),r2
	mov	#25,r3
	mov.l	r6,@(24,r4)
	mov.l	r7,@(28,r4)
	mov	#0,r7
	shld	r3,r2
	mov.l	@(20,r15),r3
	mov	r2,r6
	mov.l	@(16,r15),r2
	and	r1,r6
	shlr	r2
	rotcr	r3
	clrt
	addc	r3,r7
	addc	r2,r6
	mov.l	@(36,r15),r2
	mov	#25,r3
	mov.l	r6,@(32,r4)
	mov.l	r7,@(36,r4)
	mov	#0,r7
	shld	r3,r2
	mov.l	@(28,r15),r3
	mov	r2,r6
	mov.l	@(24,r15),r2
	and	r1,r6
	shlr	r2
	rotcr	r3
	clrt
	addc	r3,r7
	addc	r2,r6
	mov.l	r7,@(44,r4)
	mov	#25,r2
	mov.l	r6,@(40,r4)
	mov	r13,r7
	mov.l	@(32,r15),r6
	shld	r2,r7
	mov	r7,r3
	mov.l	@(36,r15),r7
	shlr	r6
	mov	#0,r2
	rotcr	r7
	clrt
	and	r1,r3
	addc	r7,r2
	addc	r6,r3
	mov.l	r3,@(48,r4)
	mov	#25,r3
	mov.l	r2,@(52,r4)
	mov	r9,r2
	shld	r3,r2
	mov	r13,r3
	mov	r2,r6
	mov	r12,r2
	shlr	r2
	rotcr	r3
	mov	#0,r7
	clrt
	addc	r3,r7
	and	r1,r6
	mov.l	r7,@(60,r4)
	addc	r2,r6
	shlr	r8
	mov.l	r6,@(56,r4)
	rotcr	r9
	mov.l	r8,@(64,r4)
	mov.l	r9,@(68,r4)
	add	#40,r15
	mov.l	@r15+,r14
	mov.l	@r15+,r13
	mov.l	@r15+,r12
	mov.l	@r15+,r11
	mov.l	@r15+,r10
	mov.l	@r15+,r9
	rts	
	mov.l	@r15+,r8
.L28:
	.align 2
.L26:
	.long	67108863
.L27:
	.long	33554431
	.size	_whalf, .-_whalf
	.ident	"GCC: (GCC 13.2.0-3ubuntu1 Debian 8ubuntu1) 13.2.0"
