// aarch64_clang_18_21x25_nz_O2
// compiler: Ubuntu clang version 18.1.3 (1ubuntu1)
// cmd: clang-18 -ffreestanding -nostdinc -isystem /home/marian/.hermes/cache/scratch/w1392/shimc --target=aarch64-linux-gnu -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/include -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/src -I/home/marian/.hermes/cache/scratch/w1373/repo/src -DSECP521R1_BUILD -DSECP256K1_BUILD -S -o - /home/marian/.hermes/cache/scratch/w1415/probe.c -O2
// source: rbitcoin-org/libsecp521r1 @ 5576d1da62415864b2046e0e208ad63f89d95258 (unmodified p521/src/field_*_impl.h via probe.c)
// rc=0
	.text
	.file	"probe.c"
	.globl	w1415_probe_norm                // -- Begin function w1415_probe_norm
	.p2align	2
	.type	w1415_probe_norm,@function
w1415_probe_norm:                       // @w1415_probe_norm
// %bb.0:
	ldp	x18, x9, [x0, #56]
	mov	x8, #144115188075855871         // =0x1ffffffffffffff
	ldp	x10, x11, [x0]
	ldr	x16, [x0, #48]
	ldp	x12, x13, [x0, #16]
	ldp	x14, x15, [x0, #32]
	add	x10, x10, x9, lsr #57
	and	x9, x9, #0x1ffffffffffffff
	add	x11, x11, x10, lsr #58
	add	x12, x12, x11, lsr #58
	and	x17, x11, x10
	and	x11, x11, #0x3ffffffffffffff
	add	x13, x13, x12, lsr #58
	and	x17, x17, x12
	add	x14, x14, x13, lsr #58
	and	x17, x17, x13
	add	x15, x15, x14, lsr #58
	and	x17, x17, x14
	add	x16, x16, x15, lsr #58
	and	x17, x17, x15
	add	x18, x18, x16, lsr #58
	and	x17, x17, x16
	add	x9, x9, x18, lsr #58
	and	x18, x18, #0x3ffffffffffffff
	and	x17, x17, x18
	lsr	x1, x9, #57
	cmp	x9, x8
	mov	x8, #288230376151711743         // =0x3ffffffffffffff
	ccmp	x17, x8, #0, eq
	and	x8, x10, #0x3ffffffffffffff
	csinc	x10, x1, xzr, ne
	add	x8, x10, x8
	add	x10, x11, x8, lsr #58
	and	x11, x12, #0x3ffffffffffffff
	and	x12, x13, #0x3ffffffffffffff
	and	x13, x14, #0x3ffffffffffffff
	and	x14, x15, #0x3ffffffffffffff
	and	x8, x8, #0x3ffffffffffffff
	add	x11, x11, x10, lsr #58
	and	x15, x16, #0x3ffffffffffffff
	and	x10, x10, #0x3ffffffffffffff
	stp	x8, x10, [x0]
	add	x12, x12, x11, lsr #58
	and	x8, x11, #0x3ffffffffffffff
	add	x13, x13, x12, lsr #58
	and	x10, x12, #0x3ffffffffffffff
	stp	x8, x10, [x0, #16]
	add	x14, x14, x13, lsr #58
	and	x8, x13, #0x3ffffffffffffff
	add	x11, x15, x14, lsr #58
	and	x10, x14, #0x3ffffffffffffff
	stp	x8, x10, [x0, #32]
	add	x12, x18, x11, lsr #58
	and	x8, x11, #0x3ffffffffffffff
	add	x9, x9, x12, lsr #58
	and	x10, x12, #0x3ffffffffffffff
	stp	x8, x10, [x0, #48]
	and	x8, x9, #0x1ffffffffffffff
	str	x8, [x0, #64]
	ret
.Lfunc_end0:
	.size	w1415_probe_norm, .Lfunc_end0-w1415_probe_norm
                                        // -- End function
	.globl	w1415_probe_nz                  // -- Begin function w1415_probe_nz
	.p2align	2
	.type	w1415_probe_nz,@function
w1415_probe_nz:                         // @w1415_probe_nz
// %bb.0:
	ldp	x17, x9, [x0, #56]
	mov	x8, #288230376151711743         // =0x3ffffffffffffff
	ldp	x10, x11, [x0]
	ldp	x12, x13, [x0, #16]
	ldp	x14, x15, [x0, #32]
	add	x10, x10, x9, lsr #57
	and	x9, x9, #0x1ffffffffffffff
	add	x11, x11, x10, lsr #58
	add	x12, x12, x11, lsr #58
	orr	x16, x11, x10
	and	x10, x10, x11
	ldr	x11, [x0, #48]
	add	x13, x13, x12, lsr #58
	orr	x16, x16, x12
	and	x10, x10, x12
	add	x14, x14, x13, lsr #58
	orr	x12, x16, x13
	and	x10, x10, x13
	add	x15, x15, x14, lsr #58
	orr	x12, x12, x14
	and	x10, x10, x14
	add	x11, x11, x15, lsr #58
	orr	x12, x12, x15
	and	x10, x10, x15
	add	x13, x17, x11, lsr #58
	orr	x12, x12, x11
	and	x10, x10, x11
	add	x9, x9, x13, lsr #58
	orr	x11, x12, x13
	and	x10, x10, x13
	and	x11, x11, #0x3ffffffffffffff
	bics	xzr, x8, x10
	mov	x8, #144115188075855871         // =0x1ffffffffffffff
	orr	x10, x11, x9
	ccmp	x9, x8, #0, eq
	ccmp	x10, #0, #4, ne
	cset	w0, eq
	ret
.Lfunc_end1:
	.size	w1415_probe_nz, .Lfunc_end1-w1415_probe_nz
                                        // -- End function
	.ident	"Ubuntu clang version 18.1.3 (1ubuntu1)"
	.section	".note.GNU-stack","",@progbits
	.addrsig
