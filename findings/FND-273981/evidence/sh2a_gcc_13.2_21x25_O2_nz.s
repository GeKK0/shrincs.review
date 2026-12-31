// sh2a_gcc_13.2_21x25_O2_nz
// compiler: sh-elf-gcc (GCC 13.2.0-3ubuntu1 Debian 8ubuntu1) 13.2.0
// cmd: sh-elf-gcc -m2a -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/include -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/src -I/home/marian/.hermes/cache/scratch/w1373/repo/src -DSECP521R1_BUILD -DSECP256K1_BUILD -S -o - /home/marian/.hermes/cache/scratch/w1405/probe_norm.c -O2
// source: rbitcoin-org/libsecp521r1 @ 5576d1da62415864b2046e0e208ad63f89d95258 (unmodified headers; probe_norm.c wraps the impl function)
// rc=0
_w1405_probe_nz:
	mov.l	r8,@-r15
	mov	#84,r6
	sts.l	pr,@-r15
	mov.l	.L29,r0
	add	#-84,r15
	mov	r4,r5
	mov	r15,r4
	jsr	@r0
	mov	r15,r8
	mov.l	@(80,r8),r1
	mov	#0,r7
	mov.l	.L33,r2
	mov	#20,r3
	mov.l	.L32,r6
	and	r1,r2
	mov.l	r2,@(80,r8)
	mov	#-21,r2
	shld	r2,r1
	mov.l	@r8,r2
	mov	r6,r4
	add	r2,r1
	mov	r15,r2
	mov.l	r1,@r8
	.align 2
.L23:
	mov	#-25,r5
	mov	r1,r0
	shld	r5,r1
	mov.l	@(4,r2),r5
	and	r4,r0
	dt	r3
	add	r5,r1
	mov.l	r1,@(4,r2)
	or	r0,r7
	mov.l	r0,@r2+
	bf.s	.L23
	and	r0,r6
	mov.l	@(80,r8),r3
	mov	#0,r0
	mov	#21,r1
	mov	r15,r2
.L25:
	dt	r1
	bf.s	.L25
	mov.l	r0,@r2+
	mov.l	.L32,r1
	or	r3,r7
	mov.l	.L33,r2
	cmp/eq	r1,r6
	movt	r1
	cmp/eq	r2,r3
	movt	r2
	tst	r7,r7
	and	r2,r1
	movt	r0
	or	r1,r0
	add	#84,r15
	lds.l	@r15+,pr
	rts	
	mov.l	@r15+,r8
.L34:
	.align 2
.L29:
	.long	_memcpy
.L33:
	.long	2097151
.L32:
	.long	33554431
	.size	_w1405_probe_nz, .-_w1405_probe_nz
