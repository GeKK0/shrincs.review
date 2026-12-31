	.file	"t_div.c"
	.text
	.text
	.align 1
	.align 2
	.type	_p521_modinv64_divsteps_59, @function
_p521_modinv64_divsteps_59:
	mov.l	r8,@-r15
	mov	#68,r0
	mov.l	r9,@-r15
	mov	#0,r2
	mov.l	r10,@-r15
	mov	#0,r1
	mov.l	r11,@-r15
	mov	#8,r3
	mov.l	r12,@-r15
	mov	#59,r11
	mov.l	r13,@-r15
	mov	#0,r9
	mov.l	r14,@-r15
	mov	#0,r8
	add	#-80,r15
	mov	r5,r14
	add	r15,r0
	mov.l	r2,@(12,r15)
	mov.l	@(40,r0),r12
	mov	#0,r2
	mov.l	@(44,r0),r13
	mov	#8,r5
	mov	#0,r10
	mov.l	r1,@(8,r15)
	mov.l	r2,@r15
	mov.l	r3,@(4,r15)
	mov.l	r14,@(60,r15)
	mov.l	r11,@(32,r15)
	mov	r9,r11
	mov	#0,r3
	.align 2
.L7:
	mov	r13,r0
	cmp/gt	r4,r3
	mov	#64,r3
	subc	r9,r9
	mov.l	r9,@(24,r15)
	add	r15,r3
	mov.l	@(24,r15),r1
	and	#1,r0
	mov.l	r9,@(28,r15)
	mov	#0,r9
	mov.l	@(28,r15),r2
	clrt
	mov.l	r1,@(0,r3)
	mov	r0,r1
	mov.l	r2,@(4,r3)
	mov	#64,r3
	mov.l	r9,@(36,r15)
	mov	#64,r9
	add	r15,r9
	mov.l	r0,@(40,r15)
	add	r15,r3
	mov	#0,r0
	mov.l	@(0,r3),r2
	mov.l	@(4,r3),r3
	mov.l	r0,@(8,r9)
	mov.l	r1,@(12,r9)
	mov	r3,r14
	mov.l	@(8,r9),r0
	xor	r7,r14
	mov.l	@(12,r9),r1
	mov	r2,r9
	xor	r6,r9
	negc	r1,r1
	negc	r0,r0
	clrt
	subc	r3,r14
	subc	r2,r9
	and	r1,r14
	clrt
	addc	r13,r14
	mov.l	@(4,r15),r13
	and	r0,r9
	mov.l	r14,@(20,r15)
	addc	r12,r9
	mov.l	@(4,r15),r12
	mov.l	r9,@(16,r15)
	clrt
	mov.l	@r15,r9
	xor	r3,r12
	subc	r3,r12
	xor	r2,r9
	subc	r2,r9
	and	r1,r12
	clrt
	and	r0,r9
	addc	r12,r11
	mov.l	@(12,r15),r12
	addc	r9,r10
	mov.l	@(8,r15),r9
	xor	r3,r12
	clrt
	subc	r3,r12
	xor	r2,r9
	subc	r2,r9
	and	r1,r12
	clrt
	and	r3,r1
	mov.l	@(60,r15),r3
	and	r0,r9
	addc	r12,r5
	addc	r9,r8
	mov.l	@(16,r15),r9
	and	r2,r0
	clrt
	mov	#-1,r12
	mov	r4,r2
	xor	r1,r3
	addc	r12,r3
	xor	r0,r2
	mov.l	r3,@(60,r15)
	addc	r12,r2
	mov	r14,r12
	clrt
	and	r1,r12
	and	r0,r9
	mov	r2,r4
	addc	r12,r7
	mov	r11,r12
	addc	r9,r6
	mov	r10,r9
	and	r1,r12
	clrt
	addc	r12,r13
	mov.l	@r15,r12
	and	r0,r9
	mov.l	r13,@(48,r15)
	addc	r9,r12
	mov.l	@(12,r15),r13
	and	r5,r1
	clrt
	addc	r1,r13
	mov.l	@(8,r15),r1
	and	r8,r0
	mov.l	r12,@(44,r15)
	addc	r0,r1
	mov.l	@(16,r15),r12
	mov.l	r1,@(52,r15)
	mov.l	r13,@(56,r15)
	shlr	r12
	mov.l	@(20,r15),r13
	mov.l	@(48,r15),r1
	rotcr	r13
	mov.l	@(44,r15),r0
	shll	r1
	mov.l	r1,@(4,r15)
	rotcl	r0
	mov.l	@(56,r15),r1
	mov.l	r0,@r15
	shll	r1
	mov.l	@(52,r15),r0
	mov.l	r1,@(12,r15)
	mov.l	@(32,r15),r1
	rotcl	r0
	mov.l	r0,@(8,r15)
	dt	r1
	bt/s	.L6
	mov.l	r1,@(32,r15)
	bra	.L7
	mov	#0,r3
.L6:
	mov	#116,r0
	mov.l	@r15,r6
	mov.l	@(r0,r15),r12
	mov	r3,r1
	mov.l	@(4,r15),r7
	mov	r2,r0
	mov.l	r6,@r12
	mov.l	@(8,r15),r6
	mov.l	r7,@(4,r12)
	mov.l	@(12,r15),r7
	mov.l	r6,@(8,r12)
	mov.l	r7,@(12,r12)
	mov.l	r10,@(16,r12)
	mov.l	r11,@(20,r12)
	mov.l	r8,@(24,r12)
	mov.l	r5,@(28,r12)
	add	#80,r15
	mov.l	@r15+,r14
	mov.l	@r15+,r13
	mov.l	@r15+,r12
	mov.l	@r15+,r11
	mov.l	@r15+,r10
	mov.l	@r15+,r9
	rts	
	mov.l	@r15+,r8
	.size	_p521_modinv64_divsteps_59, .-_p521_modinv64_divsteps_59
	.global	_w1292_keep
	.data
	.align 2
	.type	_w1292_keep, @object
	.size	_w1292_keep, 4
_w1292_keep:
	.long	_p521_modinv64_divsteps_59
	.ident	"GCC: (GCC 13.2.0-3ubuntu1 Debian 8ubuntu1) 13.2.0"
