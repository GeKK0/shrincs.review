	.file	"scmov.c"
	.text
	.text
	.align 1
	.align 2
	.global	_fsc
	.type	_fsc, @function
_fsc:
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
	add	#4,r15
	mov.l	@r15+,r11
	mov.l	@r15+,r10
	mov.l	@r15+,r9
	rts	
	mov.l	@r15+,r8
	.size	_fsc, .-_fsc
	.align 1
	.align 2
	.global	_gsc
	.type	_gsc, @function
_gsc:
	mov.l	r8,@-r15
	mov	r4,r3
	mov.l	r9,@-r15
	add	#72,r3
	mov.l	r10,@-r15
	mov	#9,r0
	mov.l	r11,@-r15
	mov	#-1,r11
	mov.l	r12,@-r15
	mov	#-1,r12
	mov.l	r13,@-r15
	mov	r5,r7
	mov.l	r14,@-r15
	add	#-8,r15
	mov.l	r6,@(4,r15)
	mov.l	@(4,r15),r1
	mov	r1,r10
	shll	r1
	subc	r9,r9
	clrt
	addc	r10,r12
	addc	r9,r11
	clrt
	negc	r10,r10
	negc	r9,r9
	.align 2
.L7:
	mov.l	@r4,r2
	dt	r0
	mov.l	@(4,r4),r1
	add	#8,r4
	mov.l	@r7,r14
	mov	r4,r8
	mov.l	@(4,r7),r13
	and	r11,r2
	and	r12,r1
	and	r9,r14
	and	r10,r13
	add	#-8,r8
	or	r14,r2
	or	r13,r1
	mov.l	r2,@r8
	mov.l	r1,@(4,r8)
	bf.s	.L7
	add	#8,r7
	mov.l	r6,@r15
	mov	#-1,r10
	mov.l	@r15,r1
	mov	#-1,r9
	add	#72,r5
	mov	#9,r6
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
.L8:
	mov.l	@r3,r2
	dt	r6
	mov.l	@(4,r3),r1
	add	#8,r3
	mov.l	@r5,r11
	mov	r3,r4
	mov.l	@(4,r5),r7
	and	r9,r2
	and	r10,r1
	and	r0,r11
	and	r8,r7
	add	#-8,r4
	or	r11,r2
	or	r7,r1
	mov.l	r2,@r4
	mov.l	r1,@(4,r4)
	bf.s	.L8
	add	#8,r5
	add	#8,r15
	mov.l	@r15+,r14
	mov.l	@r15+,r13
	mov.l	@r15+,r12
	mov.l	@r15+,r11
	mov.l	@r15+,r10
	mov.l	@r15+,r9
	rts	
	mov.l	@r15+,r8
	.size	_gsc, .-_gsc
	.ident	"GCC: (GCC 13.2.0-3ubuntu1 Debian 8ubuntu1) 13.2.0"
