	.file	"probe_tg.c"
	.text
	.text
	.align 1
	.type	_p521_fe_impl_cmov, @function
_p521_fe_impl_cmov:
	add	#-4,r15
	mov.l	r6,@r15
	mov	#21,r3
	mov.l	@r15,r1
	mov	r1,r0
	neg	r1,r2
	add	#-1,r0
.L2:
	mov.l	@r4+,r1
	dt	r3
	mov.l	@r5+,r7
	mov	r4,r6
	add	#-64,r6
	and	r0,r1
	and	r2,r7
	or	r7,r1
	bf.s	.L2
	mov.l	r1,@(60,r6)
	rts	
	add	#4,r15
	.size	_p521_fe_impl_cmov, .-_p521_fe_impl_cmov
	.align 1
	.global	_w1625_tg
	.type	_w1625_tg, @function
_w1625_tg:
	mov.l	r8,@-r15
	mov	r6,r0
	mov.l	r9,@-r15
	shlr2	r0
	mov.l	r10,@-r15
	shlr2	r0
	mov.l	r11,@-r15
	xor	#1,r0
	mov.l	r12,@-r15
	mov	#0,r1
	mov.l	r13,@-r15
	mov	#15,r12
	mov.l	r14,@-r15
	mov	r4,r8
	sts.l	pr,@-r15
	add	#-92,r15
	mov.l	.L9,r11
	mov.l	r0,@(4,r15)
	mov	r5,r10
	mov.l	@(4,r15),r0
	mov	r8,r9
	mov.l	r1,@(168,r4)
	add	#84,r9
	mov.l	.L10,r13
	mov	#1,r14
	neg	r0,r0
	xor	r6,r0
	and	r0,r12
	jsr	@r11
	mov	#84,r6
	mov	r10,r5
	mov	#84,r6
	add	#84,r5
	jsr	@r11
	mov	r9,r4
	movi20	#172,r1
	add	r1,r10
	mov	r13,r11
.L5:
	cmp/eq	r14,r12
	mov	r10,r5
	movt	r7
	mov	r8,r4
	mov	r7,r6
	jsr	@r13
	mov.l	r7,@r15
	mov	r10,r5
	mov.l	@r15,r6
	add	#84,r5
	jsr	@r13
	mov	r9,r4
	add	#1,r14
	movi20	#172,r1
	mov	r14,r0
	cmp/eq	#16,r0
	bf.s	.L5
	add	r1,r10
	mov	r8,r1
	sub	r9,r1
	movi20	#160,r7
	mov.l	.L11,r6
	add	r7,r1
	mov	r15,r2
	shlr2	r1
	mov	r9,r3
	add	#8,r2
	add	#1,r1
	mov	r2,r10
.L6:
	mov.l	@r3+,r7
	mov	r6,r0
	dt	r1
	sub	r7,r0
	bf.s	.L6
	mov.l	r0,@r2+
	mov.l	@(164,r8),r2
	mov	r10,r5
	mov.l	.L12,r1
	mov	r9,r4
	mov.l	@(4,r15),r6
	sub	r2,r1
	mov.l	r1,@(80,r10)
	jsr/n	@r11
	mov.l	.L13,r0
	mov	#84,r6
	mov	#0,r5
	jsr	@r0
	mov	r10,r4
	add	#92,r15
	lds.l	@r15+,pr
	mov.l	@r15+,r14
	mov.l	@r15+,r13
	mov.l	@r15+,r12
	mov.l	@r15+,r11
	mov.l	@r15+,r10
	mov.l	@r15+,r9
	rts	
	mov.l	@r15+,r8
.L14:
	.align 2
.L9:
	.long	_memcpy
.L10:
	.long	_p521_fe_impl_cmov
.L11:
	.long	134217724
.L12:
	.long	8388604
.L13:
	.long	_memset
	.size	_w1625_tg, .-_w1625_tg
	.ident	"GCC: (GCC 13.2.0-3ubuntu1 Debian 8ubuntu1) 13.2.0"
