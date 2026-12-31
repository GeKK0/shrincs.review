// sh4_gcc_13.2_21x25_O2
// compiler: sh-elf-gcc (GCC 13.2.0-3ubuntu1 Debian 8ubuntu1) 13.2.0
// cmd: sh-elf-gcc -m4 -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/include -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/src -I/home/marian/.hermes/cache/scratch/w1373/repo/src -O2
// source: rbitcoin-org/libsecp521r1 @ 5576d1da62415864b2046e0e208ad63f89d95258 p521/src/secp521r1.c (unmodified)
// rc=0
_p521_fe_impl_set_bytes_limit:
	mov.l	.L407,r1
	mov.l	r8,@-r15
	mov	r4,r8
	mov.l	r9,@-r15
	sts.l	pr,@-r15
	jsr	@r1
	mov	r5,r9
	mov.l	.L410,r2
	mov	#20,r1
	mov	r8,r3
	.align 2
.L404:
	mov.l	@r3+,r7
	dt	r1
	bf/s	.L404
	and	r7,r2
	add	#64,r8
	mov.l	.L409,r1
	mov.l	@(16,r8),r3
	mov.b	@r9,r0
	cmp/eq	r1,r3
	mov.l	.L410,r3
	movt	r1
	cmp/eq	r3,r2
	movt	r2
	tst	#254,r0
	mov	#-1,r0
	and	r2,r1
	negc	r0,r0
	or	r1,r0
	xor	#1,r0
	lds.l	@r15+,pr
	mov.l	@r15+,r9
	rts	
	mov.l	@r15+,r8
.L411:
	.align 2
.L407:
	.long	_p521_fe32_unpack_bytes
.L410:
	.long	33554431
.L409:
	.long	2097151
	.size	_p521_fe_impl_set_bytes_limit, .-_p521_fe_impl_set_bytes_limit
