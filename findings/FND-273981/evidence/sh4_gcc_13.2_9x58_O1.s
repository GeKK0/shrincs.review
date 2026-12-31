// sh4_gcc_13.2_9x58_O1
// compiler: sh-elf-gcc (GCC 13.2.0-3ubuntu1 Debian 8ubuntu1) 13.2.0
// cmd: sh-elf-gcc -m4 -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/include -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/src -I/home/marian/.hermes/cache/scratch/w1373/repo/src -DSECP521R1_BUILD -DSECP256K1_BUILD -S -o - /home/marian/.hermes/cache/scratch/w1405/probe_norm.c -DUSE_FORCE_WIDEMUL_INT128_STRUCT -O1
// source: rbitcoin-org/libsecp521r1 @ 5576d1da62415864b2046e0e208ad63f89d95258 (unmodified headers; probe_norm.c wraps the impl function)
// rc=0
_w1405_probe_nz:
	mov.l	r8,@-r15
	mov.l	r9,@-r15
	mov.l	r10,@-r15
	mov.l	r11,@-r15
	mov.l	r12,@-r15
	mov.l	r13,@-r15
	mov.l	r14,@-r15
	add	#-52,r15
	mov.l	@r4,r8
	mov.l	@(4,r4),r12
	mov.l	@(8,r4),r0
	mov.l	@(12,r4),r11
	mov.l	@(16,r4),r5
	mov.l	@(20,r4),r10
	mov.l	@(24,r4),r7
	mov.l	@(28,r4),r6
	mov.l	@(32,r4),r2
	mov.l	@(36,r4),r3
	mov.l	@(40,r4),r1
	mov.l	r1,@(12,r15)
	mov.l	@(44,r4),r14
	mov.l	r14,@(16,r15)
	mov.l	@(48,r4),r1
	mov.l	r1,@(20,r15)
	mov.l	@(52,r4),r14
	mov.l	r14,@(24,r15)
	mov.l	@(56,r4),r1
	mov.l	r1,@(28,r15)
	mov.l	@(60,r4),r14
	mov.l	r14,@(32,r15)
	add	#64,r4
	mov.l	@(0,r4),r13
	mov.l	.L31,r1
	and	r13,r1
	mov.l	r1,@(8,r15)
	mov.l	@(4,r4),r14
	mov	#0,r9
	mov	r13,r1
	mov	#-25,r4
	shld	r4,r1
	clrt
	addc	r12,r1
	mov.l	r1,@(36,r15)
	addc	r8,r9
	mov	r9,r1
	mov	#-26,r8
	shld	r8,r1
	mov	#0,r8
	clrt
	addc	r11,r1
	mov.l	r1,@(40,r15)
	addc	r0,r8
	mov	r8,r1
	mov	#-26,r0
	shld	r0,r1
	mov	#0,r0
	clrt
	addc	r10,r1
	mov.l	r1,@(44,r15)
	addc	r5,r0
	mov	r0,r1
	mov	#-26,r4
	shld	r4,r1
	mov	#0,r4
	clrt
	addc	r6,r1
	mov.l	r1,@(48,r15)
	addc	r7,r4
	mov	r4,r12
	mov	#-26,r5
	shld	r5,r12
	mov	#0,r5
	clrt
	addc	r3,r12
	addc	r2,r5
	mov	#0,r6
	mov	r5,r11
	mov	#-26,r1
	shld	r1,r11
	clrt
	mov.l	@(16,r15),r2
	addc	r2,r11
	mov.l	@(12,r15),r3
	addc	r3,r6
	mov	#0,r7
	mov	r6,r10
	shld	r1,r10
	clrt
	mov.l	@(24,r15),r1
	addc	r1,r10
	mov.l	@(20,r15),r2
	addc	r2,r7
	mov	#0,r1
	mov	r7,r13
	mov	#-26,r3
	shld	r3,r13
	clrt
	mov.l	@(32,r15),r2
	addc	r2,r13
	mov.l	@(28,r15),r3
	addc	r3,r1
	mov	r1,r3
	mov	#-26,r2
	shld	r2,r3
	mov	#0,r2
	clrt
	addc	r14,r3
	mov.l	r3,@(4,r15)
	mov.l	@(8,r15),r3
	addc	r2,r3
	mov.l	r3,@r15
	mov	r9,r2
	or	r8,r2
	mov.l	@(36,r15),r3
	mov.l	@(40,r15),r14
	or	r14,r3
	or	r0,r2
	mov.l	@(44,r15),r14
	or	r14,r3
	or	r4,r2
	mov.l	@(48,r15),r14
	or	r14,r3
	or	r5,r2
	or	r12,r3
	or	r6,r2
	or	r11,r3
	or	r7,r2
	or	r10,r3
	or	r1,r2
	or	r13,r3
	mov.l	.L30,r14
	and	r14,r2
	and	r9,r1
	mov.l	@(36,r15),r9
	and	r13,r9
	and	r8,r1
	mov.l	@(40,r15),r8
	and	r8,r9
	and	r0,r1
	mov.l	@(44,r15),r0
	and	r0,r9
	and	r4,r1
	mov.l	@(48,r15),r4
	and	r4,r9
	and	r5,r1
	and	r12,r9
	and	r6,r1
	and	r11,r9
	and	r7,r1
	mov	r1,r6
	and	r14,r6
	mov	r9,r7
	and	r10,r7
	mov.l	.L30,r4
	cmp/eq	r4,r6
	bt/s	.L26
	mov	#-1,r5
.L23:
	movt	r1
	mov.l	.L31,r6
	mov	#-1,r7
	mov.l	@r15,r4
	cmp/eq	r6,r4
	bt/s	.L27
	mov.l	@(4,r15),r5
.L24:
	movt	r7
	and	r7,r1
	mov	r4,r6
	or	r2,r6
	mov	r5,r7
	or	r3,r7
	tst	r6,r6
	bf	.L25
	tst	r7,r7
.L25:
	movt	r0
	or	r1,r0
	add	#52,r15
	mov.l	@r15+,r14
	mov.l	@r15+,r13
	mov.l	@r15+,r12
	mov.l	@r15+,r11
	mov.l	@r15+,r10
	mov.l	@r15+,r9
	rts	
	mov.l	@r15+,r8
	.align 1
.L26:
	bra	.L23
	cmp/eq	r5,r7
	.align 1
.L27:
	bra	.L24
	cmp/eq	r7,r5
.L32:
	.align 2
.L31:
	.long	33554431
.L30:
	.long	67108863
	.size	_w1405_probe_nz, .-_w1405_probe_nz
