// sh2a_gcc_13.2_21x25_nz_O2
// compiler: sh-elf-gcc (GCC 13.2.0-3ubuntu1 Debian 8ubuntu1) 13.2.0
// cmd: sh-elf-gcc -m2a -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/include -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/src -I/home/marian/.hermes/cache/scratch/w1373/repo/src -DSECP521R1_BUILD -DSECP256K1_BUILD -S -o - /home/marian/.hermes/cache/scratch/w1415/probe.c -O2
// source: rbitcoin-org/libsecp521r1 @ 5576d1da62415864b2046e0e208ad63f89d95258 (unmodified p521/src/field_*_impl.h via probe.c)
// rc=0
	.file	"probe.c"
	.text
	.text
	.align 1
	.align 2
	.global	_w1415_probe_norm
	.type	_w1415_probe_norm, @function
_w1415_probe_norm:
	mov.l	r8,@-r15
	mov	r4,r5
	mov.l	r9,@-r15
	mov	#84,r6
	mov.l	r10,@-r15
	mov	r4,r8
	mov.l	r11,@-r15
	sts.l	pr,@-r15
	mov.l	.L11,r10
	add	#-84,r15
	mov	r15,r4
	jsr	@r10
	mov	r15,r9
	mov.l	@(80,r9),r1
	mov	r15,r7
	mov.l	.L16,r2
	add	#80,r7
	mov.l	.L15,r5
	mov	#20,r6
	mov	r15,r3
	and	r1,r2
	mov.l	r2,@(80,r9)
	mov	#-21,r2
	shld	r2,r1
	mov.l	@r9,r2
	mov	r5,r4
	add	r2,r1
	mov	r15,r2
	mov.l	r1,@r9
	.align 2
.L2:
	mov	#-25,r11
	mov	r1,r0
	shld	r11,r1
	mov.l	@(4,r3),r11
	and	r4,r0
	dt	r6
	add	r11,r1
	mov.l	r1,@(4,r3)
	and	r0,r5
	bf.s	.L2
	mov.l	r0,@r3+
	mov.l	@(80,r9),r3
	mov.l	.L16,r1
	cmp/eq	r1,r3
	movt	r1
	cmp/eq	r4,r5
	movt	r6
	and	r6,r1
	mov	#-21,r6
	shld	r6,r3
	mov.l	.L15,r6
	or	r3,r1
	mov.l	@r9,r3
	add	r3,r1
	mov	r7,r3
	sub	r9,r3
	mov.l	r1,@r9
	add	#-4,r3
	shlr2	r3
	add	#1,r3
	.align 2
.L3:
	mov	#-25,r7
	mov	r1,r0
	shld	r7,r1
	mov.l	@(4,r2),r7
	and	r6,r0
	dt	r3
	add	r7,r1
	mov.l	r1,@(4,r2)
	bf.s	.L3
	mov.l	r0,@r2+
	mov.l	@(80,r9),r1
	mov	#84,r6
	mov.l	.L16,r2
	mov	r15,r5
	and	r2,r1
	mov.l	r1,@(80,r9)
	jsr	@r10
	mov	r8,r4
	mov	#0,r0
	mov	r15,r2
	mov	#21,r1
.L5:
	dt	r1
	bf.s	.L5
	mov.l	r0,@r2+
	add	#84,r15
	lds.l	@r15+,pr
	mov.l	@r15+,r11
	mov.l	@r15+,r10
	mov.l	@r15+,r9
	rts	
	mov.l	@r15+,r8
.L17:
	.align 2
.L11:
	.long	_memcpy
.L16:
	.long	2097151
.L15:
	.long	33554431
	.size	_w1415_probe_norm, .-_w1415_probe_norm
	.align 1
	.align 2
	.global	_w1415_probe_nz
	.type	_w1415_probe_nz, @function
_w1415_probe_nz:
	mov.l	r8,@-r15
	mov	#84,r6
	sts.l	pr,@-r15
	mov.l	.L25,r0
	add	#-84,r15
	mov	r4,r5
	mov	r15,r4
	jsr	@r0
	mov	r15,r8
	mov.l	@(80,r8),r1
	mov	#0,r7
	mov.l	.L29,r2
	mov	#20,r3
	mov.l	.L28,r6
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
.L19:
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
	bf.s	.L19
	and	r0,r6
	mov.l	@(80,r8),r3
	mov	#0,r0
	mov	#21,r1
	mov	r15,r2
.L21:
	dt	r1
	bf.s	.L21
	mov.l	r0,@r2+
	mov.l	.L28,r1
	or	r3,r7
	mov.l	.L29,r2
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
.L30:
	.align 2
.L25:
	.long	_memcpy
.L29:
	.long	2097151
.L28:
	.long	33554431
	.size	_w1415_probe_nz, .-_w1415_probe_nz
	.ident	"GCC: (GCC 13.2.0-3ubuntu1 Debian 8ubuntu1) 13.2.0"
