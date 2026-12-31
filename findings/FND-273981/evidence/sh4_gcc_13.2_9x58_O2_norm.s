// sh4_gcc_13.2_9x58_O2_norm
// compiler: sh-elf-gcc (GCC 13.2.0-3ubuntu1 Debian 8ubuntu1) 13.2.0
// cmd: sh-elf-gcc -m4 -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/include -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/src -I/home/marian/.hermes/cache/scratch/w1373/repo/src -DSECP521R1_BUILD -DSECP256K1_BUILD -S -o - /home/marian/.hermes/cache/scratch/w1405/probe_norm.c -DUSE_FORCE_WIDEMUL_INT128_STRUCT -O2
// source: rbitcoin-org/libsecp521r1 @ 5576d1da62415864b2046e0e208ad63f89d95258 (unmodified headers; probe_norm.c wraps the impl function)
// rc=0
_w1405_probe_norm:
	mov.l	r8,@-r15
	mov	r4,r1
	mov.l	r9,@-r15
	add	#64,r1
	mov.l	r10,@-r15
	clrt
	mov.l	r11,@-r15
	mov.l	r12,@-r15
	mov.l	r13,@-r15
	mov.l	r14,@-r15
	mov	#-25,r14
	mov.l	@(0,r1),r6
	add	#-48,r15
	mov.l	.L9,r11
	mov.l	@(4,r4),r7
	mov	r6,r3
	mov.l	@r4,r2
	and	r6,r11
	shld	r14,r3
	mov.l	r1,@(32,r15)
	addc	r7,r3
	mov.l	r11,@(44,r15)
	mov.l	@(4,r1),r11
	mov	#0,r1
	mov.l	@(12,r4),r8
	mov	r1,r6
	mov	#-26,r1
	mov.l	@(8,r4),r0
	addc	r2,r6
	mov.l	@(20,r4),r5
	mov	r6,r7
	clrt
	shld	r1,r7
	mov.l	.L7,r1
	addc	r8,r7
	mov.l	@(16,r4),r9
	mov	#0,r2
	mov.l	r3,@(20,r15)
	addc	r0,r2
	mov.l	@(20,r15),r8
	mov	#-26,r0
	clrt
	and	r1,r6
	mov.l	@(28,r4),r10
	mov.l	r6,@(36,r15)
	mov	r2,r6
	shld	r0,r6
	mov.l	@(24,r4),r12
	addc	r5,r6
	mov.l	r7,@(24,r15)
	mov	#0,r3
	mov.l	@(36,r4),r13
	addc	r9,r3
	mov.l	@(36,r15),r9
	and	r1,r2
	clrt
	and	r7,r8
	mov	r3,r7
	shld	r0,r7
	mov.l	r2,@(40,r15)
	addc	r10,r7
	mov.l	r6,@(28,r15)
	and	r2,r9
	mov	r3,r14
	mov	#0,r2
	mov.l	@(44,r4),r5
	addc	r12,r2
	mov.l	@(40,r4),r12
	and	r6,r8
	clrt
	mov	r2,r6
	shld	r0,r6
	addc	r13,r6
	mov.l	@(32,r4),r13
	mov	#0,r3
	mov.l	r7,@r15
	addc	r13,r3
	mov.l	r6,@(4,r15)
	mov	r2,r13
	mov	#-26,r2
	and	r7,r8
	clrt
	mov	r3,r7
	shld	r2,r7
	addc	r5,r7
	mov	#0,r2
	addc	r12,r2
	mov	r3,r12
	mov	#-26,r3
	mov	r2,r0
	and	r6,r8
	mov.l	@(52,r4),r6
	shld	r3,r0
	mov.l	@(48,r4),r3
	clrt
	mov	#0,r5
	addc	r6,r0
	mov.l	r7,@(16,r15)
	addc	r3,r5
	mov	r2,r3
	and	r7,r8
	mov.l	@(60,r4),r2
	mov	#-26,r7
	mov	r5,r6
	clrt
	shld	r7,r6
	addc	r2,r6
	mov.l	@(56,r4),r2
	and	r1,r14
	mov	r0,r10
	mov	#0,r7
	addc	r2,r7
	mov	r5,r2
	and	r14,r9
	clrt
	mov	#-26,r5
	and	r1,r13
	and	r0,r8
	mov	r7,r0
	and	r13,r9
	shld	r5,r0
	and	r1,r12
	addc	r11,r0
	mov.l	@(44,r15),r11
	and	r12,r9
	mov.l	r0,@(12,r15)
	and	r1,r3
	mov	r6,r0
	mov	#0,r5
	and	r3,r9
	and	r1,r2
	addc	r5,r11
	mov	r7,r5
	and	r2,r9
	mov	r8,r7
	and	r1,r5
	mov.l	.L7,r8
	mov	r9,r6
	and	r5,r6
	mov.l	r11,@(8,r15)
	cmp/eq	r8,r6
	and	r0,r7
	mov	#-1,r9
	bf	.L2
	cmp/eq	r9,r7
.L2:
	mov.l	.L9,r6
	movt	r11
	mov.l	@(8,r15),r8
	mov	#-1,r7
	mov.l	@(12,r15),r9
	cmp/eq	r6,r8
	bf	.L3
	cmp/eq	r7,r9
.L3:
	mov.l	@(8,r15),r8
	movt	r7
	mov	#-25,r9
	mov	r11,r6
	and	r7,r6
	clrt
	shld	r9,r8
	mov	r6,r7
	mov.l	@(20,r15),r6
	or	r8,r7
	mov	#0,r11
	addc	r7,r6
	mov.l	@(36,r15),r7
	mov.l	r6,@(20,r15)
	mov	#-26,r8
	mov.l	@(24,r15),r6
	addc	r7,r11
	mov	r11,r7
	clrt
	shld	r8,r7
	addc	r7,r6
	mov.l	@(40,r15),r7
	mov	#0,r9
	mov.l	r6,@(24,r15)
	addc	r7,r9
	mov.l	@(28,r15),r6
	mov	#-26,r8
	mov	r9,r7
	clrt
	shld	r8,r7
	addc	r7,r6
	mov	#0,r8
	mov.l	r6,@(28,r15)
	addc	r14,r8
	mov	#-26,r14
	mov	r8,r7
	shld	r14,r7
	mov.l	@r15,r14
	clrt
	mov	#0,r6
	addc	r7,r14
	mov.l	r14,@r15
	addc	r13,r6
	mov.l	@(4,r15),r14
	mov	#-26,r7
	mov	r6,r13
	clrt
	shld	r7,r13
	addc	r13,r14
	mov	#0,r7
	mov.l	r14,@(4,r15)
	addc	r12,r7
	mov.l	@(16,r15),r14
	mov	#-26,r13
	mov	r7,r12
	clrt
	shld	r13,r12
	addc	r12,r14
	mov	#0,r13
	mov.l	r14,@(16,r15)
	addc	r3,r13
	mov	#-26,r3
	mov	r13,r14
	clrt
	shld	r3,r14
	addc	r14,r10
	mov	#0,r3
	addc	r2,r3
	mov	#-26,r12
	mov	r3,r14
	clrt
	shld	r12,r14
	addc	r14,r0
	mov	#0,r2
	addc	r5,r2
	mov	r2,r14
	shld	r12,r14
	mov.l	@(12,r15),r12
	and	r1,r11
	clrt
	mov.l	r11,@r4
	addc	r12,r14
	mov.l	@(20,r15),r11
	mov.l	@(8,r15),r12
	and	r1,r9
	and	r1,r8
	mov.l	r11,@(4,r4)
	mov	#0,r5
	mov.l	@(4,r15),r11
	addc	r12,r5
	mov.l	r9,@(8,r4)
	mov.l	@(24,r15),r12
	and	r1,r6
	mov.l	@r15,r9
	and	r1,r7
	mov.l	r8,@(16,r4)
	and	r1,r13
	mov.l	@(28,r15),r8
	and	r1,r3
	mov.l	r12,@(12,r4)
	and	r1,r2
	mov.l	r8,@(20,r4)
	mov.l	r6,@(24,r4)
	mov.l	r9,@(28,r4)
	mov.l	r7,@(32,r4)
	mov.l	r11,@(36,r4)
	mov.l	r13,@(40,r4)
	mov.l	@(16,r15),r12
	mov.l	.L9,r13
	mov.l	r0,@(60,r4)
	mov.l	@(32,r15),r0
	and	r13,r5
	mov.l	r12,@(44,r4)
	mov.l	r3,@(48,r4)
	mov.l	r10,@(52,r4)
	mov.l	r2,@(56,r4)
	mov.l	r5,@(0,r0)
	mov.l	r14,@(4,r0)
	add	#48,r15
	mov.l	@r15+,r14
	mov.l	@r15+,r13
	mov.l	@r15+,r12
	mov.l	@r15+,r11
	mov.l	@r15+,r10
	mov.l	@r15+,r9
	rts	
	mov.l	@r15+,r8
.L10:
	.align 2
.L9:
	.long	33554431
.L7:
	.long	67108863
	.size	_w1405_probe_norm, .-_w1405_probe_norm
