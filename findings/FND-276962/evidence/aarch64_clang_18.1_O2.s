// clang-18 --target=aarch64-linux-gnu -ffreestanding -nostdinc -isystem shim -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/include -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/src -I/home/marian/.hermes/cache/scratch/w1373/repo/src -S -o - scprobe.c -O2
// compiler: Ubuntu clang version 18.1.3 (1ubuntu1)
// source: rbitcoin-org/libsecp521r1 @ 5576d1da62415864b2046e0e208ad63f89d95258, unmodified p521/src/scalar_impl.h / field_impl.h via scprobe.c (or minimal mincmov.c)
	.text
	.file	"scprobe.c"
	.globl	w1432_siszero                   // -- Begin function w1432_siszero
	.p2align	2
	.type	w1432_siszero,@function
w1432_siszero:                          // @w1432_siszero
// %bb.0:
	ldp	q0, q1, [x0, #32]
	ldr	x8, [x0, #64]
	ldp	q2, q3, [x0]
	orr	v1.16b, v3.16b, v1.16b
	orr	v0.16b, v2.16b, v0.16b
	orr	v0.16b, v0.16b, v1.16b
	ext	v1.16b, v0.16b, v0.16b, #8
	orr	v0.8b, v0.8b, v1.8b
	fmov	x9, d0
	orr	x8, x9, x8
	and	x9, x8, #0xffffffff
	orr	x8, x9, x8, lsr #32
	cmp	x8, #0
	cset	w0, eq
	ret
.Lfunc_end0:
	.size	w1432_siszero, .Lfunc_end0-w1432_siszero
                                        // -- End function
	.globl	w1432_feequal                   // -- Begin function w1432_feequal
	.p2align	2
	.type	w1432_feequal,@function
w1432_feequal:                          // @w1432_feequal
// %bb.0:
	ldr	x9, [x0, #64]
	ldr	x10, [x1, #64]
	mov	x8, #576460752303423484         // =0x7fffffffffffffc
	ldp	x12, x13, [x0]
	sub	x9, x10, x9
	ldp	x11, x10, [x1]
	add	x9, x9, x8
	mov	x8, #1152921504606846972        // =0xffffffffffffffc
	sub	x11, x11, x12
	sub	x10, x10, x13
	add	x11, x11, x9, lsr #57
	ldp	x12, x15, [x1, #16]
	ldp	x13, x14, [x0, #16]
	and	x9, x9, #0x1ffffffffffffff
	add	x11, x11, x8
	add	x10, x10, x11, lsr #58
	sub	x12, x12, x13
	sub	x13, x15, x14
	add	x10, x10, x8
	ldp	x14, x17, [x1, #32]
	add	x12, x12, x10, lsr #58
	ldp	x15, x16, [x0, #32]
	add	x12, x12, x8
	add	x13, x13, x12, lsr #58
	sub	x14, x14, x15
	sub	x15, x17, x16
	ldp	x17, x18, [x0, #48]
	add	x13, x13, x8
	ldp	x16, x0, [x1, #48]
	add	x14, x14, x13, lsr #58
	add	x14, x14, x8
	sub	x16, x16, x17
	sub	x17, x0, x18
	add	x15, x15, x14, lsr #58
	orr	x18, x10, x11
	and	x10, x11, x10
	orr	x11, x18, x12
	and	x10, x10, x12
	add	x15, x15, x8
	orr	x11, x11, x13
	and	x10, x10, x13
	add	x16, x16, x15, lsr #58
	orr	x11, x11, x14
	and	x10, x10, x14
	orr	x11, x11, x15
	and	x10, x10, x15
	add	x12, x16, x8
	add	x13, x17, x12, lsr #58
	orr	x11, x11, x12
	and	x10, x10, x12
	add	x8, x13, x8
	add	x9, x9, x8, lsr #58
	orr	x11, x11, x8
	and	x8, x10, x8
	mov	x10, #288230376151711743        // =0x3ffffffffffffff
	and	x11, x11, #0x3ffffffffffffff
	bics	xzr, x10, x8
	mov	x8, #144115188075855871         // =0x1ffffffffffffff
	orr	x10, x11, x9
	ccmp	x9, x8, #0, eq
	ccmp	x10, #0, #4, ne
	cset	w0, eq
	ret
.Lfunc_end1:
	.size	w1432_feequal, .Lfunc_end1-w1432_feequal
                                        // -- End function
	.globl	w1432_scmov                     // -- Begin function w1432_scmov
	.p2align	2
	.type	w1432_scmov,@function
w1432_scmov:                            // @w1432_scmov
// %bb.0:
	sub	sp, sp, #16
	str	w2, [sp, #12]
	ldrsw	x9, [sp, #12]
	ldp	x11, x12, [x0]
	ldr	x10, [x1]
	sub	x8, x9, #1
	neg	x9, x9
	and	x11, x8, x11
	and	x10, x10, x9
	orr	x10, x10, x11
	and	x11, x12, x8
	str	x10, [x0]
	ldr	x10, [x1, #8]
	and	x10, x10, x9
	orr	x10, x10, x11
	ldp	x11, x12, [x0, #16]
	str	x10, [x0, #8]
	ldr	x10, [x1, #16]
	and	x11, x11, x8
	and	x10, x10, x9
	orr	x10, x10, x11
	and	x11, x12, x8
	str	x10, [x0, #16]
	ldr	x10, [x1, #24]
	and	x10, x10, x9
	orr	x10, x10, x11
	ldp	x11, x12, [x0, #32]
	str	x10, [x0, #24]
	ldr	x10, [x1, #32]
	and	x11, x11, x8
	and	x10, x10, x9
	orr	x10, x10, x11
	and	x11, x12, x8
	str	x10, [x0, #32]
	ldr	x10, [x1, #40]
	and	x10, x10, x9
	orr	x10, x10, x11
	ldp	x11, x12, [x0, #48]
	str	x10, [x0, #40]
	ldr	x10, [x1, #48]
	and	x11, x11, x8
	and	x10, x10, x9
	orr	x10, x10, x11
	and	x11, x12, x8
	str	x10, [x0, #48]
	ldr	x10, [x1, #56]
	and	x10, x10, x9
	orr	x10, x10, x11
	str	x10, [x0, #56]
	ldr	x10, [x0, #64]
	ldr	x11, [x1, #64]
	and	x8, x10, x8
	and	x9, x11, x9
	orr	x8, x9, x8
	str	x8, [x0, #64]
	add	sp, sp, #16
	ret
.Lfunc_end2:
	.size	w1432_scmov, .Lfunc_end2-w1432_scmov
                                        // -- End function
	.globl	w1432_memczero                  // -- Begin function w1432_memczero
	.p2align	2
	.type	w1432_memczero,@function
w1432_memczero:                         // @w1432_memczero
// %bb.0:
	sub	sp, sp, #16
	str	w2, [sp, #12]
	ldr	w8, [sp, #12]
	cbz	x1, .LBB3_14
// %bb.1:
	cmp	x1, #8
	sub	w8, w8, #1
	b.hs	.LBB3_3
// %bb.2:
	mov	x9, x1
	mov	x10, x0
	b	.LBB3_13
.LBB3_3:
	cmp	x1, #32
	b.hs	.LBB3_5
// %bb.4:
	mov	x11, xzr
	b	.LBB3_9
.LBB3_5:
	dup	v0.16b, w8
	and	x11, x1, #0xffffffffffffffe0
	add	x9, x0, #16
	mov	x10, x11
.LBB3_6:                                // =>This Inner Loop Header: Depth=1
	ldp	q1, q2, [x9, #-16]
	subs	x10, x10, #32
	and	v1.16b, v1.16b, v0.16b
	and	v2.16b, v2.16b, v0.16b
	stp	q1, q2, [x9, #-16]
	add	x9, x9, #32
	b.ne	.LBB3_6
// %bb.7:
	cmp	x11, x1
	b.eq	.LBB3_14
// %bb.8:
	tst	x1, #0x18
	b.eq	.LBB3_12
.LBB3_9:
	dup	v0.8b, w8
	and	x12, x1, #0xfffffffffffffff8
	and	x9, x1, #0x7
	add	x10, x0, x12
	add	x13, x0, x11
	sub	x11, x11, x12
.LBB3_10:                               // =>This Inner Loop Header: Depth=1
	ldr	d1, [x13]
	adds	x11, x11, #8
	and	v1.8b, v1.8b, v0.8b
	str	d1, [x13], #8
	b.ne	.LBB3_10
// %bb.11:
	cmp	x12, x1
	b.ne	.LBB3_13
	b	.LBB3_14
.LBB3_12:
	add	x10, x0, x11
	and	x9, x1, #0x1f
.LBB3_13:                               // =>This Inner Loop Header: Depth=1
	ldrb	w11, [x10]
	subs	x9, x9, #1
	and	w11, w11, w8
	strb	w11, [x10], #1
	b.ne	.LBB3_13
.LBB3_14:
	add	sp, sp, #16
	ret
.Lfunc_end3:
	.size	w1432_memczero, .Lfunc_end3-w1432_memczero
                                        // -- End function
	.globl	w1432_ok                        // -- Begin function w1432_ok
	.p2align	2
	.type	w1432_ok,@function
w1432_ok:                               // @w1432_ok
// %bb.0:
	ldp	q0, q1, [x2, #32]
	orr	w10, w1, w0
	ldp	q2, q3, [x2]
	cmp	w10, #0
	ldr	x8, [x2, #64]
	orr	v1.16b, v3.16b, v1.16b
	orr	v0.16b, v2.16b, v0.16b
	orr	v0.16b, v0.16b, v1.16b
	ext	v1.16b, v0.16b, v0.16b, #8
	orr	v0.8b, v0.8b, v1.8b
	fmov	x9, d0
	orr	x8, x9, x8
	and	x9, x8, #0xffffffff
	orr	x8, x9, x8, lsr #32
	ccmp	x8, #0, #4, eq
	cset	w0, ne
	ret
.Lfunc_end4:
	.size	w1432_ok, .Lfunc_end4-w1432_ok
                                        // -- End function
	.globl	w1432_r_eq                      // -- Begin function w1432_r_eq
	.p2align	2
	.type	w1432_r_eq,@function
w1432_r_eq:                             // @w1432_r_eq
// %bb.0:
	ldp	q1, q0, [x1, #32]
	add	x8, x0, #64
	ldp	q3, q2, [x0, #32]
	add	x9, x1, #64
	ldp	q5, q4, [x1]
	add	x10, x1, #65
	ldp	q7, q6, [x0]
	eor	v0.16b, v0.16b, v2.16b
	eor	v1.16b, v1.16b, v3.16b
	eor	v2.16b, v4.16b, v6.16b
	eor	v3.16b, v5.16b, v7.16b
	orr	v0.16b, v0.16b, v1.16b
	orr	v2.16b, v2.16b, v3.16b
	orr	v0.16b, v0.16b, v2.16b
	ext	v1.16b, v0.16b, v0.16b, #8
	orr	v0.8b, v0.8b, v1.8b
	ld1	{ v1.b }[0], [x8]
	fmov	x8, d0
	ld1	{ v0.b }[0], [x9]
	add	x9, x0, #65
	ld1	{ v1.b }[4], [x9]
	orr	x8, x8, x8, lsr #32
	ld1	{ v0.b }[4], [x10]
	orr	x8, x8, x8, lsr #16
	eor	v0.8b, v0.8b, v1.8b
	lsr	x9, x8, #8
	orr	w8, w8, w9
	fmov	s1, w8
	fmov	x8, d0
	orr	v1.8b, v0.8b, v1.8b
	lsr	x8, x8, #32
	fmov	x9, d1
	orr	w8, w9, w8
	tst	w8, #0xff
	cset	w0, eq
	ret
.Lfunc_end5:
	.size	w1432_r_eq, .Lfunc_end5-w1432_r_eq
                                        // -- End function
	.ident	"Ubuntu clang version 18.1.3 (1ubuntu1)"
	.section	".note.GNU-stack","",@progbits
	.addrsig
