	.file	"w1542_probe.c"
	.text
	.text
	.align 1
	.align 2
	.global	_wscmov
	.type	_wscmov, @function
_wscmov:
	mov.l	r8,@-r15
	mov	#9,r7
	mov.l	r9,@-r15
	mov	#-1,r9
	mov.l	r10,@-r15
	mov	#-1,r10
	mov.l	r11,@-r15
	add	#-4,r15
	mov.l	r6,@r15
	mov.l	@r15,r1
	mov	r1,r8
	shll	r1
	subc	r0,r0
	clrt
	addc	r8,r10
	addc	r0,r9
	clrt
	negc	r8,r8
	negc	r0,r0
	.align 2
.L2:
	mov.l	@r4,r2
	dt	r7
	mov.l	@(4,r4),r1
	add	#8,r4
	mov.l	@r5,r11
	and	r9,r2
	mov.l	@(4,r5),r3
	and	r10,r1
	and	r0,r11
	mov	r4,r6
	and	r8,r3
	add	#-8,r6
	or	r11,r2
	or	r3,r1
	mov.l	r2,@r6
	mov.l	r1,@(4,r6)
	bf/s	.L2
	add	#8,r5
	mov	#0,r0
	add	#4,r15
	mov.l	@r15+,r11
	mov.l	@r15+,r10
	mov.l	@r15+,r9
	rts	
	mov.l	@r15+,r8
	.size	_wscmov, .-_wscmov
	.align 1
	.align 2
	.global	_wfecmov
	.type	_wfecmov, @function
_wfecmov:
	mov.l	r8,@-r15
	mov	#9,r7
	mov.l	r9,@-r15
	mov	#-1,r9
	mov.l	r10,@-r15
	mov	#-1,r10
	mov.l	r11,@-r15
	add	#-4,r15
	mov.l	r6,@r15
	mov.l	@r15,r1
	mov	r1,r8
	shll	r1
	subc	r0,r0
	clrt
	addc	r8,r10
	addc	r0,r9
	clrt
	negc	r8,r8
	negc	r0,r0
	.align 2
.L7:
	mov.l	@r4,r2
	dt	r7
	mov.l	@(4,r4),r1
	add	#8,r4
	mov.l	@r5,r11
	and	r9,r2
	mov.l	@(4,r5),r3
	and	r10,r1
	and	r0,r11
	mov	r4,r6
	and	r8,r3
	add	#-8,r6
	or	r11,r2
	or	r3,r1
	mov.l	r2,@r6
	mov.l	r1,@(4,r6)
	bf/s	.L7
	add	#8,r5
	mov	#0,r0
	add	#4,r15
	mov.l	@r15+,r11
	mov.l	@r15+,r10
	mov.l	@r15+,r9
	rts	
	mov.l	@r15+,r8
	.size	_wfecmov, .-_wfecmov
	.align 1
	.align 2
	.global	_wneg
	.type	_wneg, @function
_wneg:
	mov.l	.L14,r1
	add	#1,r6
	mov.l	r8,@-r15
	mov	#-1,r2
	tst	r1,r6
	mov.l	r9,@-r15
	movt	r1
	mov	r6,r9
	tst	r1,r1
	mov.l	.L15,r1
	add	r9,r9
	mov.l	r10,@-r15
	mul.l	r1,r9
	mov.l	r11,@-r15
	subc	r11,r11
	mov	r5,r10
	mov	#8,r6
	sts	macl,r1
	dmulu.l	r2,r9
	sub	r11,r1
	add	#64,r10
	sts	mach,r7
	sts	macl,r0
	add	r1,r7
	mov	r4,r1
	.align 2
.L11:
	mov.l	@r5+,r2
	mov.l	@r5+,r3
	clrt
	mov	r0,r8
	subc	r3,r8
	mov	r7,r3
	subc	r2,r3
	mov.l	r8,@(4,r1)
	mov.l	r3,@r1
	dt	r6
	bf/s	.L11
	add	#8,r1
	mov.l	.L16,r2
	mov	#-1,r1
	mov.l	@(4,r10),r7
	clrt
	mul.l	r2,r9
	add	#64,r4
	mov	#0,r0
	sts	macl,r3
	dmulu.l	r1,r9
	sub	r11,r3
	sts	mach,r1
	sts	macl,r2
	add	r3,r1
	mov.l	@(0,r10),r3
	subc	r7,r2
	subc	r3,r1
	mov.l	r2,@(4,r4)
	mov.l	r1,@(0,r4)
	mov.l	@r15+,r11
	mov.l	@r15+,r10
	mov.l	@r15+,r9
	rts	
	mov.l	@r15+,r8
.L17:
	.align 2
.L14:
	.long	1073741824
.L15:
	.long	67108863
.L16:
	.long	33554431
	.size	_wneg, .-_wneg
	.align 1
	.align 2
	.global	_wsub2
	.type	_wsub2, @function
_wsub2:
	mov.l	r8,@-r15
	mov	#8,r8
	mov.l	r9,@-r15
	mov	#-6,r9
	mov.l	r10,@-r15
	mov	r4,r7
	mov.l	.L22,r10
	mov.l	r11,@-r15
	mov	r6,r11
	mov.l	r12,@-r15
	mov	r5,r12
	add	#64,r12
	.align 2
.L19:
	mov.l	@r5+,r2
	mov.l	@r5+,r3
	clrt
	mov.l	@r11+,r0
	mov.l	@r11+,r1
	addc	r9,r3
	addc	r10,r2
	shll	r1
	rotcl	r0
	clrt
	subc	r1,r3
	subc	r0,r2
	mov.l	r3,@(4,r7)
	mov.l	r2,@r7
	dt	r8
	bf/s	.L19
	add	#8,r7
	mov.l	@(4,r12),r1
	mov	#-6,r7
	mov.l	@(0,r12),r2
	add	#64,r6
	mov.l	.L23,r3
	clrt
	addc	r7,r1
	mov.l	@(4,r6),r7
	addc	r3,r2
	mov.l	@(0,r6),r6
	shll	r7
	rotcl	r6
	clrt
	add	#64,r4
	subc	r7,r1
	subc	r6,r2
	mov.l	r1,@(4,r4)
	mov.l	r2,@(0,r4)
	mov	#0,r0
	mov.l	@r15+,r12
	mov.l	@r15+,r11
	mov.l	@r15+,r10
	mov.l	@r15+,r9
	rts	
	mov.l	@r15+,r8
.L24:
	.align 2
.L22:
	.long	402653183
.L23:
	.long	201326591
	.size	_wsub2, .-_wsub2
	.align 1
	.align 2
	.global	_wnormweak
	.type	_wnormweak, @function
_wnormweak:
	mov.l	r8,@-r15
	mov	#-25,r8
	mov.l	r9,@-r15
	clrt
	mov.l	r10,@-r15
	mov.l	r11,@-r15
	mov.l	r12,@-r15
	mov.l	r13,@-r15
	mov.l	r14,@-r15
	mov	r4,r14
	add	#64,r14
	mov.l	.L26,r1
	mov.l	@(0,r14),r11
	add	#-24,r15
	mov.l	@(4,r4),r10
	and	r11,r1
	mov.l	@r4,r0
	mov.l	r1,@r15
	mov.l	@(4,r14),r1
	mov.l	@(12,r4),r9
	mov.l	r1,@(4,r15)
	mov	r11,r1
	shld	r8,r1
	addc	r10,r1
	mov.l	@(8,r4),r5
	mov	#0,r8
	mov.l	r1,@(8,r15)
	addc	r0,r8
	mov.l	@(20,r4),r6
	mov	#-26,r0
	mov	r8,r1
	clrt
	shld	r0,r1
	addc	r9,r1
	mov.l	@(16,r4),r7
	mov	#0,r0
	mov.l	r1,@(12,r15)
	addc	r5,r0
	mov.l	@(28,r4),r3
	mov	#-26,r5
	mov	r0,r1
	clrt
	shld	r5,r1
	addc	r6,r1
	mov.l	@(24,r4),r2
	mov	#0,r5
	mov.l	r1,@(16,r15)
	addc	r7,r5
	mov.l	@(36,r4),r12
	mov	#-26,r6
	mov	r5,r1
	clrt
	shld	r6,r1
	addc	r3,r1
	mov	#0,r6
	mov.l	r1,@(20,r15)
	addc	r2,r6
	mov.l	@(32,r4),r1
	mov	#-26,r7
	mov	r6,r13
	clrt
	shld	r7,r13
	addc	r12,r13
	mov	#0,r7
	addc	r1,r7
	mov.l	@(44,r4),r1
	mov	#-26,r2
	mov	r7,r12
	clrt
	shld	r2,r12
	mov.l	@(40,r4),r2
	addc	r1,r12
	mov	#0,r3
	addc	r2,r3
	mov	#-26,r1
	mov	r3,r11
	shld	r1,r11
	mov.l	@(52,r4),r1
	clrt
	mov	#0,r2
	addc	r1,r11
	mov.l	@(48,r4),r1
	mov	#0,r9
	addc	r1,r2
	mov	#-26,r1
	mov	r2,r10
	shld	r1,r10
	mov.l	@(60,r4),r1
	clrt
	addc	r1,r10
	mov.l	@(56,r4),r1
	addc	r1,r9
	mov.l	.L27,r1
	clrt
	and	r1,r8
	and	r1,r0
	mov.l	r8,@r4
	mov.l	@(8,r15),r8
	and	r1,r7
	mov.l	r0,@(8,r4)
	and	r1,r5
	mov.l	@(12,r15),r0
	and	r1,r6
	mov.l	r8,@(4,r4)
	and	r1,r3
	mov.l	r7,@(32,r4)
	and	r1,r2
	mov.l	@(4,r15),r8
	and	r9,r1
	mov	#-26,r7
	mov.l	r0,@(12,r4)
	mov.l	r5,@(16,r4)
	mov.l	r6,@(24,r4)
	mov.l	r1,@(56,r4)
	mov	r9,r1
	mov.l	@r15,r0
	shld	r7,r1
	mov.l	@(16,r15),r5
	addc	r8,r1
	mov.l	@(20,r15),r6
	mov.l	r2,@(48,r4)
	mov	#0,r2
	mov.l	r5,@(20,r4)
	addc	r0,r2
	mov.l	r6,@(28,r4)
	mov	#0,r0
	mov.l	r13,@(36,r4)
	mov.l	r3,@(40,r4)
	mov.l	r12,@(44,r4)
	mov.l	r11,@(52,r4)
	mov.l	r10,@(60,r4)
	mov.l	r2,@(0,r14)
	mov.l	r1,@(4,r14)
	add	#24,r15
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
	.long	33554431
.L27:
	.long	67108863
	.size	_wnormweak, .-_wnormweak
	.align 1
	.align 2
	.global	_wmulint
	.type	_wmulint, @function
_wmulint:
	mov	r5,r0
	shll	r0
	subc	r0,r0
	mov	#9,r3
	.align 2
.L30:
	mov.l	@(4,r4),r1
	dt	r3
	mov.l	@r4,r6
	add	#8,r4
	mul.l	r1,r0
	mov	r4,r7
	add	#-8,r7
	sts	macl,r2
	mul.l	r5,r6
	sts	macl,r6
	dmulu.l	r1,r5
	add	r6,r2
	sts	mach,r1
	sts	macl,r6
	add	r2,r1
	mov.l	r1,@r7
	bf/s	.L30
	mov.l	r6,@(4,r7)
	rts	
	mov	#0,r0
	.size	_wmulint, .-_wmulint
	.align 1
	.align 2
	.global	_wiszero
	.type	_wiszero, @function
_wiszero:
	mov.l	@(8,r4),r1
	mov.l	@r4,r3
	mov.l	@(12,r4),r2
	or	r1,r3
	mov.l	@(4,r4),r1
	mov.l	@(56,r4),r7
	or	r2,r1
	mov.l	@(16,r4),r2
	or	r3,r2
	mov.l	@(20,r4),r3
	or	r1,r3
	mov.l	@(24,r4),r1
	or	r2,r1
	mov.l	@(28,r4),r2
	or	r3,r2
	mov.l	@(32,r4),r3
	or	r1,r3
	mov.l	@(36,r4),r1
	or	r2,r1
	mov.l	@(40,r4),r2
	or	r3,r2
	mov.l	@(44,r4),r3
	or	r1,r3
	mov.l	@(48,r4),r1
	or	r2,r1
	mov.l	@(52,r4),r2
	or	r1,r7
	mov.l	@(60,r4),r1
	add	#64,r4
	mov.l	@(0,r4),r6
	or	r3,r2
	or	r2,r1
	mov.l	@(4,r4),r3
	mov	r6,r2
	or	r7,r2
	tst	r2,r2
	or	r1,r3
	bf	.L33
	tst	r3,r3
.L33:
	rts	
	movt	r0
	.size	_wiszero, .-_wiszero
	.ident	"GCC: (GCC 13.2.0-3ubuntu1 Debian 8ubuntu1) 13.2.0"
