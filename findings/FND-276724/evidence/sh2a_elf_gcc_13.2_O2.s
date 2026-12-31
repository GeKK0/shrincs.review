// sh-elf-gcc -m2a -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/include -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/src -I/home/marian/.hermes/cache/scratch/w1373/repo/src -S -o - probe.c -O2
// compiler: sh-elf-gcc (GCC 13.2.0-3ubuntu1 Debian 8ubuntu1) 13.2.0
// source: rbitcoin-org/libsecp521r1 @ 5576d1da62415864b2046e0e208ad63f89d95258, unmodified p521/src/scalar_impl.h via probe.c
	.file	"probe.c"
	.text
	.text
	.align 1
	.align 2
	.type	_p521_sc_gte_n, @function
_p521_sc_gte_n:
	mov.l	r8,@-r15
	mov	#0,r0
	mov.l	.L6,r3
	mov	#0,r6
	mov.l	r9,@-r15
	mov	#9,r7
	mov.l	r10,@-r15
	mov	#0,r10
	.align 2
.L2:
	mov.l	@(4,r4),r2
	clrt
	mov.l	@(4,r3),r9
	mov	#0,r1
	mov.l	@r4,r8
	add	#8,r4
	subc	r0,r2
	mov.l	@r3,r5
	subc	r10,r1
	clrt
	mov	#0,r10
	subc	r9,r2
	subc	r10,r1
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
	bf.s	.L2
	add	#8,r3
	mov.l	@r15+,r10
	xor	#1,r0
	mov.l	@r15+,r9
	rts	
	mov.l	@r15+,r8
.L7:
	.align 2
.L6:
	.long	_p521_sc_n
	.size	_p521_sc_gte_n, .-_p521_sc_gte_n
	.align 1
	.align 2
	.type	_p521_sc_csub_n, @function
_p521_sc_csub_n:
	mov.l	r8,@-r15
	mov	#-1,r3
	mov.l	r9,@-r15
	mov	#9,r8
	mov.l	r10,@-r15
	mov.l	r11,@-r15
	mov.l	r12,@-r15
	mov	#0,r12
	mov.l	r13,@-r15
	mov.l	r14,@-r15
	add	#-8,r15
	mov.l	.L11,r0
	mov.l	r6,@(4,r15)
	mov.l	@(4,r15),r2
	mov	r2,r9
	shll	r2
	subc	r1,r1
	clrt
	mov	#-1,r2
	negc	r9,r11
	negc	r1,r10
	clrt
	addc	r3,r9
	addc	r2,r1
	mov.l	r1,@r15
	mov	#0,r1
	.align 2
.L9:
	mov.l	@(4,r5),r3
	clrt
	mov.l	@(4,r0),r13
	mov	#0,r14
	mov.l	@r5,r7
	add	#8,r5
	mov	r3,r2
	subc	r1,r2
	mov	r14,r1
	subc	r12,r1
	clrt
	mov.l	@r0,r6
	subc	r13,r2
	mov	r1,r13
	mov	#0,r12
	subc	r12,r13
	mov	r7,r12
	clrt
	mov	#0,r1
	subc	r6,r12
	subc	r14,r1
	cmp/gt	r13,r14
	and	r11,r2
	subc	r6,r6
	clrt
	mov	r6,r13
	addc	r12,r6
	addc	r13,r1
	mov.l	@r15,r13
	and	r10,r6
	and	r9,r3
	and	r13,r7
	shll	r1
	or	r7,r6
	or	r3,r2
	mov.l	r6,@r4
	movt	r1
	mov.l	r2,@(4,r4)
	dt	r8
	add	#8,r0
	mov	#0,r12
	bf.s	.L9
	add	#8,r4
	add	#8,r15
	mov.l	@r15+,r14
	mov.l	@r15+,r13
	mov.l	@r15+,r12
	mov.l	@r15+,r11
	mov.l	@r15+,r10
	mov.l	@r15+,r9
	rts	
	mov.l	@r15+,r8
.L12:
	.align 2
.L11:
	.long	_p521_sc_n
	.size	_p521_sc_csub_n, .-_p521_sc_csub_n
	.align 1
	.align 2
	.global	_w1432_subb
	.type	_w1432_subb, @function
_w1432_subb:
	mov.l	r8,@-r15
	clrt
	mov.l	@(8,r15),r3
	mov	r7,r2
	mov.l	@(16,r15),r8
	mov	#0,r7
	mov	#0,r1
	mov.l	@(12,r15),r0
	subc	r3,r2
	subc	r7,r1
	mov	r2,r7
	clrt
	mov	r1,r3
	subc	r8,r7
	mov	r6,r2
	subc	r0,r3
	mov.l	@(4,r15),r0
	clrt
	mov	#0,r6
	mov	#0,r1
	mov.l	r7,@(4,r4)
	subc	r0,r2
	subc	r6,r1
	mov	#0,r8
	cmp/gt	r3,r8
	subc	r6,r6
	clrt
	addc	r6,r2
	addc	r6,r1
	mov.l	r2,@r4
	shll	r1
	mov.l	r8,@r5
	movt	r1
	mov.l	@r15+,r8
	rts	
	mov.l	r1,@(4,r5)
	.size	_w1432_subb, .-_w1432_subb
	.align 1
	.align 2
	.global	_w1432_gte
	.type	_w1432_gte, @function
_w1432_gte:
	mov.l	.L16,r0
	jmp	@r0
	nop
.L17:
	.align 2
.L16:
	.long	_p521_sc_gte_n
	.size	_w1432_gte, .-_w1432_gte
	.align 1
	.align 2
	.global	_w1432_csub
	.type	_w1432_csub, @function
_w1432_csub:
	mov.l	.L19,r1
	jmp	@r1
	nop
.L20:
	.align 2
.L19:
	.long	_p521_sc_csub_n
	.size	_w1432_csub, .-_w1432_csub
	.align 1
	.align 2
	.global	_w1432_sadd
	.type	_w1432_sadd, @function
_w1432_sadd:
	mov.l	r8,@-r15
	mov	#0,r2
	mov.l	r9,@-r15
	mov	r4,r8
	mov.l	r10,@-r15
	mov	#9,r4
	mov.l	r11,@-r15
	mov	#0,r11
	mov.l	r12,@-r15
	mov.l	r13,@-r15
	sts.l	pr,@-r15
	add	#-72,r15
	mov	r15,r9
	mov	r15,r7
	.align 2
.L22:
	mov.l	@(4,r5),r3
	clrt
	mov.l	@(4,r6),r12
	mov	#0,r0
	mov	#0,r13
	mov.l	@r6,r10
	mov.l	@r5,r1
	add	#8,r6
	addc	r12,r3
	addc	r13,r0
	clrt
	add	#8,r5
	addc	r2,r3
	addc	r11,r0
	mov.l	r3,@(4,r7)
	clrt
	mov	#0,r2
	addc	r10,r1
	mov	#0,r11
	addc	r11,r2
	clrt
	mov	#0,r10
	addc	r0,r1
	addc	r10,r2
	mov.l	r1,@r7
	dt	r4
	bf.s	.L22
	add	#8,r7
	mov.l	.L28,r0
	jsr	@r0
	mov	r15,r4
	mov.l	.L29,r1
	mov	r0,r10
	mov	r0,r6
	mov	r15,r5
	jsr	@r1
	mov	r8,r4
	mov	#0,r0
	mov	r15,r2
	mov	#18,r1
.L24:
	dt	r1
	bf.s	.L24
	mov.l	r0,@r2+
	mov	r10,r0
	add	#72,r15
	lds.l	@r15+,pr
	mov.l	@r15+,r13
	mov.l	@r15+,r12
	mov.l	@r15+,r11
	mov.l	@r15+,r10
	mov.l	@r15+,r9
	rts	
	mov.l	@r15+,r8
.L30:
	.align 2
.L28:
	.long	_p521_sc_gte_n
.L29:
	.long	_p521_sc_csub_n
	.size	_w1432_sadd, .-_w1432_sadd
	.align 1
	.align 2
	.global	_w1432_ishigh
	.type	_w1432_ishigh, @function
_w1432_ishigh:
	mov.l	r8,@-r15
	mov	#0,r0
	mov.l	r9,@-r15
	mov	#0,r6
	mov.l	.L35,r3
	mov	#0,r9
	mov.l	r10,@-r15
	mov	#9,r7
	mov.l	r11,@-r15
	.align 2
.L32:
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
	bf.s	.L32
	mov	#0,r9
	mov.l	@r15+,r11
	mov.l	@r15+,r10
	mov.l	@r15+,r9
	rts	
	mov.l	@r15+,r8
.L36:
	.align 2
.L35:
	.long	_p521_sc_half_n
	.size	_w1432_ishigh, .-_w1432_ishigh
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
