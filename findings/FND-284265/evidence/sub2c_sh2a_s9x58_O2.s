	.file	"sub2c.c"
	.text
	.text
	.align 1
	.align 2
	.global	_w
	.type	_w, @function
_w:
	mov.l	r8,@-r15
	mov	#8,r8
	mov.l	r9,@-r15
	mov	#-6,r9
	mov.l	r10,@-r15
	mov	r4,r7
	mov.l	.L6,r10
	mov.l	r11,@-r15
	mov	r6,r11
	mov.l	r12,@-r15
	mov	r5,r12
	.align 2
.L2:
	mov.l	@r12+,r2
	mov.l	@r12+,r3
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
	bf.s	.L2
	add	#8,r7
	mov.l	@(68,r5),r1
	mov	#-6,r7
	mov.l	@(64,r5),r2
	clrt
	mov.l	.L7,r3
	addc	r7,r1
	mov.l	@(68,r6),r7
	mov.l	@(64,r6),r6
	addc	r3,r2
	mov.l	@r15+,r12
	shll	r7
	mov.l	@r15+,r11
	rotcl	r6
	mov.l	@r15+,r10
	clrt
	mov.l	@r15+,r9
	subc	r7,r1
	mov.l	@r15+,r8
	subc	r6,r2
	mov.l	r1,@(68,r4)
	mov.l	r2,@(64,r4)
	rts	
	mov	#0,r0
.L8:
	.align 2
.L6:
	.long	402653183
.L7:
	.long	201326591
	.size	_w, .-_w
	.ident	"GCC: (GCC 13.2.0-3ubuntu1 Debian 8ubuntu1) 13.2.0"
