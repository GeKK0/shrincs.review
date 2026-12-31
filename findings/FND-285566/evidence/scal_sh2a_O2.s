	.file	"scal.c"
	.text
	.text
	.align 1
	.align 2
	.global	_wcmov
	.type	_wcmov, @function
_wcmov:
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
	mov	r4,r6
	mov.l	@(4,r5),r3
	and	r9,r2
	and	r10,r1
	and	r0,r11
	and	r8,r3
	add	#-8,r6
	or	r11,r2
	or	r3,r1
	mov.l	r2,@r6
	mov.l	r1,@(4,r6)
	bf.s	.L2
	add	#8,r5
	mov	#0,r0
	add	#4,r15
	mov.l	@r15+,r11
	mov.l	@r15+,r10
	mov.l	@r15+,r9
	rts	
	mov.l	@r15+,r8
	.size	_wcmov, .-_wcmov
	.align 1
	.align 2
	.global	_whigh
	.type	_whigh, @function
_whigh:
	mov.l	r8,@-r15
	mov	#0,r0
	mov.l	r9,@-r15
	mov	#0,r6
	mov.l	.L10,r3
	mov	#0,r9
	mov.l	r10,@-r15
	mov	#9,r7
	mov.l	r11,@-r15
	.align 2
.L7:
	mov.l	@(4,r3),r2
	clrt
	mov.l	@(4,r4),r10
	mov	#0,r1
	mov	#0,r11
	mov.l	@r3,r8
	mov.l	@r4,r5
	add	#8,r3
	subc	r10,r2
	subc	r11,r1
	clrt
	add	#8,r4
	subc	r0,r2
	subc	r9,r1
	cmp/gt	r1,r6
	mov	#0,r2
	subc	r9,r9
	mov	r8,r1
	clrt
	mov	#0,r8
	subc	r5,r1
	mov	r9,r0
	subc	r8,r2
	clrt
	addc	r1,r9
	addc	r2,r0
	shll	r0
	movt	r0
	dt	r7
	bf.s	.L7
	mov	#0,r9
	mov.l	@r15+,r11
	mov.l	@r15+,r10
	mov.l	@r15+,r9
	rts	
	mov.l	@r15+,r8
.L11:
	.align 2
.L10:
	.long	_p521_sc_half_n
	.size	_whigh, .-_whigh
	.align 1
	.align 2
	.global	_wzero
	.type	_wzero, @function
_wzero:
	mov	#0,r2
	mov	#0,r3
	mov	#9,r1
	.align 2
.L13:
	mov.l	@r4,r6
	dt	r1
	mov.l	@(4,r4),r7
	add	#8,r4
	or	r6,r2
	bf.s	.L13
	or	r7,r3
	or	r3,r2
	tst	r2,r2
	rts	
	movt	r0
	.size	_wzero, .-_wzero
	.align 1
	.align 2
	.global	_wneg
	.type	_wneg, @function
_wneg:
	mov.l	r8,@-r15
	mov	r5,r6
	mov.l	r9,@-r15
	add	#72,r6
	mov.l	r10,@-r15
	mov	#0,r3
	mov.l	r11,@-r15
	mov	#0,r7
	mov.l	r12,@-r15
	mov	#9,r2
	mov.l	r13,@-r15
	mov	r5,r1
	mov.l	r14,@-r15
	add	#-4,r15
	.align 2
.L16:
	mov.l	@r1,r8
	dt	r2
	mov.l	@(4,r1),r0
	add	#8,r1
	or	r8,r3
	bf.s	.L16
	or	r0,r7
	or	r7,r3
	mov.l	.L21,r7
	tst	r3,r3
	sub	r5,r6
	movrt	r1
	mov.l	r1,@r15
	add	#-8,r6
	mov.l	@r15,r1
	shlr2	r6
	mov	#0,r12
	mov	#0,r9
	mov	r1,r8
	shll	r1
	subc	r0,r0
	clrt
	mov	#0,r1
	negc	r8,r8
	negc	r0,r0
	shlr	r6
	add	#1,r6
	.align 2
.L17:
	mov.l	@(4,r7),r3
	clrt
	mov.l	@(4,r5),r14
	mov	#0,r10
	mov	#0,r13
	mov.l	@r7,r2
	mov.l	@r5,r11
	add	#8,r7
	subc	r14,r3
	subc	r13,r10
	clrt
	add	#8,r5
	subc	r1,r3
	subc	r12,r10
	clrt
	mov	#0,r1
	subc	r11,r2
	mov	#0,r12
	subc	r12,r1
	cmp/gt	r10,r9
	and	r8,r3
	subc	r10,r10
	mov.l	r3,@(4,r4)
	clrt
	addc	r10,r2
	addc	r10,r1
	shll	r1
	and	r0,r2
	movt	r1
	mov.l	r2,@r4
	dt	r6
	bf.s	.L17
	add	#8,r4
	mov	#0,r0
	add	#4,r15
	mov.l	@r15+,r14
	mov.l	@r15+,r13
	mov.l	@r15+,r12
	mov.l	@r15+,r11
	mov.l	@r15+,r10
	mov.l	@r15+,r9
	rts	
	mov.l	@r15+,r8
.L22:
	.align 2
.L21:
	.long	_p521_sc_n
	.size	_wneg, .-_wneg
	.section	.rodata
	.align 2
	.type	_p521_sc_half_n, @object
	.size	_p521_sc_half_n, 72
_p521_sc_half_n:
	.long	1572330383
	.long	1218195972
	.long	500884700
	.long	1154360279
	.long	-1075445596
	.long	2072302312
	.long	683885505
	.long	-543700171
	.long	-1
	.long	-3
	.long	-1
	.long	-1
	.long	-1
	.long	-1
	.long	-1
	.long	-1
	.long	0
	.long	255
	.align 2
	.type	_p521_sc_n, @object
	.size	_p521_sc_n, 72
_p521_sc_n:
	.long	-1150306530
	.long	-1858575351
	.long	1001769400
	.long	-1986246738
	.long	2144076104
	.long	-150362672
	.long	1367771011
	.long	-1087400341
	.long	-1
	.long	-6
	.long	-1
	.long	-1
	.long	-1
	.long	-1
	.long	-1
	.long	-1
	.long	0
	.long	511
	.ident	"GCC: (GCC 13.2.0-3ubuntu1 Debian 8ubuntu1) 13.2.0"
