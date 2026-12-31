// aarch64_clang_18_9x58_O2
// compiler: Ubuntu clang version 18.1.3 (1ubuntu1)
// cmd: clang-18 -ffreestanding -nostdinc -isystem /home/marian/.hermes/cache/scratch/w1392/shimc --target=aarch64-linux-gnu -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/include -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/src -I/home/marian/.hermes/cache/scratch/w1373/repo/src -DUSE_FORCE_WIDEMUL_INT128_STRUCT -O2 /home/marian/.hermes/cache/scratch/w1392/probe_s.c
// source: rbitcoin-org/libsecp521r1 @ 5576d1da62415864b2046e0e208ad63f89d95258
// rc=0
w1392_probe_sbl:                        // @w1392_probe_sbl
// %bb.0:
	sub	sp, sp, #128
	mov	x8, xzr
	add	x9, x0, #2
	add	x10, sp, #8
	stp	x29, x30, [sp, #80]             // 16-byte Folded Spill
	add	x29, sp, #80
	stp	x22, x21, [sp, #96]             // 16-byte Folded Spill
	stp	x20, x19, [sp, #112]            // 16-byte Folded Spill
.LBB0_1:                                // =>This Inner Loop Header: Depth=1
	eor	x11, x8, #0x38
	ldr	x11, [x9, x11]
	rev	x11, x11
	str	x11, [x10, x8]
	add	x8, x8, #8
	cmp	x8, #64
	b.ne	.LBB0_1
// %bb.2:
	ldp	x8, x9, [sp, #8]
	mov	w2, #72                         // =0x48
	ldp	x11, x12, [sp, #24]
	add	x22, sp, #8
	ldp	x14, x15, [sp, #40]
	ldrh	w10, [x0]
	extr	x13, x9, x8, #58
	and	x16, x8, #0x3ffffffffffffff
	extr	x9, x11, x9, #52
	extr	x11, x12, x11, #46
	rev16	w19, w10
	extr	x12, x14, x12, #40
	and	x17, x13, #0x3ffffffffffffff
	extr	x14, x15, x14, #34
	ldp	x18, x0, [sp, #56]
	stp	x16, x17, [x1]
	and	x16, x9, #0x3ffffffffffffff
	and	x17, x11, #0x3ffffffffffffff
	and	x8, x13, x8
	stp	x16, x17, [x1, #16]
	and	x16, x12, #0x3ffffffffffffff
	and	x17, x14, #0x3ffffffffffffff
	stp	x16, x17, [x1, #32]
	extr	x10, x18, x15, #28
	extr	x15, x0, x18, #22
	extr	x16, x19, x0, #16
	and	x9, x9, x11
	and	x11, x12, x14
	and	x13, x10, #0x3ffffffffffffff
	and	x15, x15, #0x3ffffffffffffff
	and	x8, x8, x9
	and	x9, x11, x10
	and	x20, x16, #0x1ffffffffffffff
	stp	x13, x15, [x1, #48]
	and	x8, x8, x9
	str	x20, [x1, #64]
	add	x0, sp, #8
	mov	w1, wzr
	str	x19, [sp, #72]
	and	x21, x8, x15
	bl	memset
	mov	x8, #144115188075855871         // =0x1ffffffffffffff
	//APP
	//NO_APP
	cmp	x20, x8
	mov	x8, #288230376151711743         // =0x3ffffffffffffff
	ccmp	x21, x8, #0, eq
	mov	w8, #512                        // =0x200
	ccmp	w19, w8, #2, ne
	ldp	x20, x19, [sp, #112]            // 16-byte Folded Reload
	ldp	x22, x21, [sp, #96]             // 16-byte Folded Reload
	cset	w0, lo
	ldp	x29, x30, [sp, #80]             // 16-byte Folded Reload
	add	sp, sp, #128
	ret
.Lfunc_end0:
	.size	w1392_probe_sbl, .Lfunc_end0-w1392_probe_sbl
