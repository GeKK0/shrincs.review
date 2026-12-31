// aarch64_clang_18_9x58_O2_nz
// compiler: Ubuntu clang version 18.1.3 (1ubuntu1)
// cmd: clang-18 -ffreestanding -nostdinc -isystem /home/marian/.hermes/cache/scratch/w1392/shimc --target=aarch64-linux-gnu -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/include -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/src -I/home/marian/.hermes/cache/scratch/w1373/repo/src -DSECP521R1_BUILD -DSECP256K1_BUILD -S -o - /home/marian/.hermes/cache/scratch/w1405/probe_norm.c -DUSE_FORCE_WIDEMUL_INT128_STRUCT -O2
// source: rbitcoin-org/libsecp521r1 @ 5576d1da62415864b2046e0e208ad63f89d95258 (unmodified headers; probe_norm.c wraps the impl function)
// rc=0
w1405_probe_nz:                         // @w1405_probe_nz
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
.Lfunc_end2:
	.size	w1405_probe_nz, .Lfunc_end2-w1405_probe_nz
