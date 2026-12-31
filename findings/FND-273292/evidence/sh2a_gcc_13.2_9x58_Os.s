// sh2a_gcc_13.2_9x58_Os
// compiler: sh-elf-gcc (GCC 13.2.0-3ubuntu1 Debian 8ubuntu1) 13.2.0
// cmd: sh-elf-gcc -m2a -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/include -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/src -I/home/marian/.hermes/cache/scratch/w1373/repo/src -DUSE_FORCE_WIDEMUL_INT128_STRUCT -Os
// source: rbitcoin-org/libsecp521r1 @ 5576d1da62415864b2046e0e208ad63f89d95258 p521/src/secp521r1.c (unmodified)
// rc=0
_p521_fe_impl_set_bytes_limit:
	mov.l	r8,@-r15
	mov	r4,r8
	sts.l	pr,@-r15
	mov.l	.L454,r1
	add	#-72,r15
	jsr	@r1
	mov	r15,r4
	mov.l	.L455,r1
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
	mov.l	.L456,r6
	and	r7,r2
	and	r1,r3
	cmp/eq	r6,r2
	bf.s	.L451
	mov	#-1,r7
	cmp/eq	r7,r3
.L451:
	mov.l	@(64,r8),r6
	movt	r1
	mov.l	.L457,r2
	mov.l	@(68,r8),r7
	cmp/eq	r2,r6
	bf.s	.L452
	mov	#-1,r3
	cmp/eq	r3,r7
.L452:
	mov.l	@(68,r15),r5
	movt	r2
	mov.l	@(64,r15),r7
	and	r2,r1
	mov	#23,r2
	mov	r5,r3
	shlr8	r3
	shlr	r3
	mov	r7,r6
	shld	r2,r6
	mov	r7,r2
	shlr8	r2
	shlr	r2
	tst	r2,r2
	bf.s	.L453
	or	r6,r3
	tst	r3,r3
.L453:
	movrt	r8
	mov	r15,r4
	or	r1,r8
	mov.l	.L458,r1
	jsr	@r1
	mov	#72,r5
	mov	r8,r0
	xor	#1,r0
	add	#72,r15
	lds.l	@r15+,pr
	rts	
	mov.l	@r15+,r8
.L459:
	.align 2
.L454:
	.long	_p521_bytes_to_words
.L455:
	.long	_p521_fe_unpack_words
.L456:
	.long	67108863
.L457:
	.long	33554431
.L458:
	.long	_secp256k1_memzero_explicit
	.size	_p521_fe_impl_set_bytes_limit, .-_p521_fe_impl_set_bytes_limit
