// sh2a_gcc_13.2_9x58_O3
// compiler: sh-elf-gcc (GCC 13.2.0-3ubuntu1 Debian 8ubuntu1) 13.2.0
// cmd: sh-elf-gcc -m2a -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/include -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/src -I/home/marian/.hermes/cache/scratch/w1373/repo/src -DUSE_FORCE_WIDEMUL_INT128_STRUCT -O3
// source: rbitcoin-org/libsecp521r1 @ 5576d1da62415864b2046e0e208ad63f89d95258 p521/src/secp521r1.c (unmodified)
// rc=0
_p521_fe_impl_set_bytes_limit:
	mov.l	r8,@-r15
	mov	r4,r8
	mov.l	r9,@-r15
	sts.l	pr,@-r15
	mov.l	.L748,r1
	add	#-72,r15
	mov	r15,r4
	jsr	@r1
	mov	r15,r9
	mov.l	.L749,r1
	mov	r15,r5
	jsr	@r1
	mov	r8,r4
	mov.l	@(8,r8),r1
	mov.l	@r8,r2
	mov.l	@(4,r8),r3
	mov.l	@(48,r8),r7
	and	r1,r2
	mov.l	@(12,r8),r1
	mov.l	@(56,r8),r6
	and	r1,r3
	mov.l	@(16,r8),r1
	and	r2,r1
	mov.l	@(20,r8),r2
	and	r3,r2
	mov.l	@(24,r8),r3
	and	r1,r3
	mov.l	@(28,r8),r1
	and	r2,r1
	mov.l	@(32,r8),r2
	and	r3,r2
	mov.l	@(36,r8),r3
	and	r1,r3
	mov.l	@(40,r8),r1
	and	r2,r1
	mov.l	@(44,r8),r2
	and	r1,r7
	mov.l	@(52,r8),r1
	and	r3,r2
	mov.l	@(60,r8),r3
	and	r2,r1
	mov	r6,r2
	mov.l	.L750,r6
	and	r7,r2
	and	r1,r3
	cmp/eq	r6,r2
	bf.s	.L745
	mov	#-1,r7
	cmp/eq	r7,r3
.L745:
	mov.l	@(64,r8),r4
	movt	r7
	mov.l	.L751,r2
	mov.l	@(68,r8),r5
	cmp/eq	r2,r4
	bf.s	.L746
	mov	#-1,r3
	cmp/eq	r3,r5
.L746:
	movt	r1
	mov.l	@(68,r9),r5
	and	r1,r7
	mov.l	@(64,r9),r1
	mov	#23,r2
	mov	r5,r3
	shlr8	r3
	shlr	r3
	mov	r1,r6
	shld	r2,r6
	mov	r1,r2
	shlr8	r2
	shlr	r2
	tst	r2,r2
	bf.s	.L747
	or	r6,r3
	tst	r3,r3
.L747:
	movrt	r1
	mov	r15,r3
	or	r7,r1
	mov	#0,r0
	mov	#18,r2
.L742:
	dt	r2
	bf.s	.L742
	mov.l	r0,@r3+
	mov	r1,r0
	xor	#1,r0
	add	#72,r15
	lds.l	@r15+,pr
	mov.l	@r15+,r9
	rts	
	mov.l	@r15+,r8
.L752:
	.align 2
.L748:
	.long	_p521_bytes_to_words
.L749:
	.long	_p521_fe_unpack_words
.L750:
	.long	67108863
.L751:
	.long	33554431
	.size	_p521_fe_impl_set_bytes_limit, .-_p521_fe_impl_set_bytes_limit
