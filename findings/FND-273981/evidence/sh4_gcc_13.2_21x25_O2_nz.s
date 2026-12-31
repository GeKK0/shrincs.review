// sh4_gcc_13.2_21x25_O2_nz
// compiler: sh-elf-gcc (GCC 13.2.0-3ubuntu1 Debian 8ubuntu1) 13.2.0
// cmd: sh-elf-gcc -m4 -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/include -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/src -I/home/marian/.hermes/cache/scratch/w1373/repo/src -DSECP521R1_BUILD -DSECP256K1_BUILD -S -o - /home/marian/.hermes/cache/scratch/w1405/probe_norm.c -O2
// source: rbitcoin-org/libsecp521r1 @ 5576d1da62415864b2046e0e208ad63f89d95258 (unmodified headers; probe_norm.c wraps the impl function)
// rc=0
_w1405_probe_nz:
	mov.l	r8,@-r15
	mov	r4,r5
	mov.l	r9,@-r15
	mov	#84,r6
	sts.l	pr,@-r15
	mov.l	.L21,r0
	add	#-84,r15
	mov	r15,r4
	mov	r15,r9
	add	#64,r9
	jsr	@r0
	mov	r15,r8
	mov.l	@(16,r9),r1
	mov	#0,r6
	mov.l	.L24,r2
	mov	#20,r7
	mov.l	.L23,r5
	mov	r15,r3
	and	r1,r2
	mov.l	r2,@(16,r9)
	mov	#-21,r2
	shld	r2,r1
	mov.l	@r8,r2
	mov	r5,r0
	add	r2,r1
	mov.l	r1,@r8
	.align 2
.L19:
	mov	#-25,r4
	mov	r1,r2
	shld	r4,r1
	mov.l	@(4,r3),r4
	and	r0,r2
	add	r4,r1
	mov.l	r2,@r3
	mov.l	r1,@(4,r3)
	dt	r7
	add	#4,r3
	or	r2,r6
	bf/s	.L19
	and	r2,r5
	mov	#0,r2
	mov.l	@(16,r9),r7
	mov	#0,r3
	mov.l	r2,@r8
	mov.l	r3,@(4,r8)
	mov	#0,r1
	mov.l	r2,@(8,r8)
	mov.l	r3,@(12,r8)
	mov.l	r2,@(16,r8)
	mov.l	r3,@(20,r8)
	mov.l	r2,@(24,r8)
	mov.l	r3,@(28,r8)
	mov.l	r2,@(32,r8)
	mov.l	r3,@(36,r8)
	mov.l	r2,@(40,r8)
	mov.l	r3,@(44,r8)
	mov.l	r2,@(48,r8)
	mov.l	r3,@(52,r8)
	mov.l	r2,@(56,r8)
	mov.l	r3,@(60,r8)
	mov.l	r2,@(0,r9)
	mov.l	r3,@(4,r9)
	mov.l	r2,@(8,r9)
	mov.l	r3,@(12,r9)
	mov.l	r1,@(16,r9)
	mov.l	.L24,r2
	cmp/eq	r0,r5
	movt	r1
	or	r7,r6
	cmp/eq	r2,r7
	movt	r2
	tst	r6,r6
	and	r2,r1
	movt	r0
	or	r1,r0
	add	#84,r15
	lds.l	@r15+,pr
	mov.l	@r15+,r9
	rts	
	mov.l	@r15+,r8
.L25:
	.align 2
.L21:
	.long	_memcpy
.L24:
	.long	2097151
.L23:
	.long	33554431
	.size	_w1405_probe_nz, .-_w1405_probe_nz
