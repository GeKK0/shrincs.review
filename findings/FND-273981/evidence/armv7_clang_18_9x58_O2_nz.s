// armv7_clang_18_9x58_O2_nz
// compiler: Ubuntu clang version 18.1.3 (1ubuntu1)
// cmd: clang-18 -ffreestanding -nostdinc -isystem /home/marian/.hermes/cache/scratch/w1392/shimc --target=armv7-linux-gnueabihf -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/include -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/src -I/home/marian/.hermes/cache/scratch/w1373/repo/src -DSECP521R1_BUILD -DSECP256K1_BUILD -S -o - /home/marian/.hermes/cache/scratch/w1405/probe_norm.c -DUSE_FORCE_WIDEMUL_INT128_STRUCT -O2
// source: rbitcoin-org/libsecp521r1 @ 5576d1da62415864b2046e0e208ad63f89d95258 (unmodified headers; probe_norm.c wraps the impl function)
// rc=0
w1405_probe_nz:
	.fnstart
@ %bb.0:
	.save	{r4, r5, r6, r7, r8, r9, r10, r11, lr}
	push	{r4, r5, r6, r7, r8, r9, r10, r11, lr}
	.pad	#44
	sub	sp, sp, #44
	ldr	r4, [r0, #68]
	add	lr, r0, #16
	ldm	r0, {r1, r2, r3, r7}
	adds	r5, r1, r4, lsr #25
	ldm	lr, {r6, r8, lr}
	adc	r1, r2, #0
	str	r1, [sp, #4]                    @ 4-byte Spill
	adds	r2, r3, r1, lsr #26
	mov	r11, r1
	adc	r1, r7, #0
	str	r2, [sp, #40]                   @ 4-byte Spill
	str	r1, [sp, #12]                   @ 4-byte Spill
	add	r7, r0, #32
	adds	r3, r6, r1, lsr #26
	and	r1, r5, r2
	adc	r2, r8, #0
	ldr	r12, [r0, #28]
	str	r3, [sp, #32]                   @ 4-byte Spill
	and	r1, r1, r3
	adds	r3, lr, r2, lsr #26
	str	r2, [sp, #8]                    @ 4-byte Spill
	str	r3, [sp, #24]                   @ 4-byte Spill
	and	r8, r1, r3
	adc	r10, r12, #0
	ldm	r7, {r2, r3, r7}
	add	lr, r0, #48
	adds	r2, r2, r10, lsr #26
	str	r5, [sp, #36]                   @ 4-byte Spill
	adc	r5, r3, #0
	ldr	r6, [r0, #44]
	ldm	lr, {r1, r12, lr}
	adds	r3, r7, r5, lsr #26
	adc	r6, r6, #0
	str	r2, [sp, #20]                   @ 4-byte Spill
	and	r2, r8, r2
	str	r4, [sp, #28]                   @ 4-byte Spill
	adds	r9, r1, r6, lsr #26
	and	r2, r2, r3
	adc	r7, r12, #0
	and	r1, r2, r9
	ldr	r4, [r0, #60]
	adds	r8, lr, r7, lsr #26
	ldr	r0, [r0, #64]
	and	r1, r1, r8
	ldr	r12, [sp, #12]                  @ 4-byte Reload
	str	r3, [sp, #16]                   @ 4-byte Spill
	mvn	r2, r1
	adc	r1, r4, #0
	ldr	r3, [sp, #28]                   @ 4-byte Reload
	adds	lr, r0, r1, lsr #26
	mvn	r4, lr
	orr	r0, r2, r4
	str	r0, [sp]                        @ 4-byte Spill
	and	r4, r11, r12
	ldr	r0, [sp, #8]                    @ 4-byte Reload
	mvn	r2, #-67108864
	mvn	r11, #-33554432
	and	r4, r4, r0
	and	r4, r4, r10
	and	r4, r4, r5
	and	r4, r4, r6
	and	r4, r4, r7
	and	r4, r4, r1
	bic	r2, r2, r4
	bic	r4, r3, #-33554432
	adc	r4, r4, #0
	eor	r3, r4, r11
	orr	r2, r2, r3
	ldr	r3, [sp]                        @ 4-byte Reload
	orr	r2, r3, r2
	ldr	r3, [sp, #36]                   @ 4-byte Reload
	clz	r11, r2
	ldr	r2, [sp, #40]                   @ 4-byte Reload
	orr	r3, r2, r3
	ldr	r2, [sp, #32]                   @ 4-byte Reload
	orr	r3, r3, r2
	ldr	r2, [sp, #24]                   @ 4-byte Reload
	orr	r3, r3, r2
	ldr	r2, [sp, #20]                   @ 4-byte Reload
	orr	r3, r3, r2
	ldr	r2, [sp, #16]                   @ 4-byte Reload
	orr	r3, r3, r2
	orr	r3, r3, r9
	orr	r3, r3, r8
	orr	r2, r3, lr
	ldr	r3, [sp, #4]                    @ 4-byte Reload
	orr	r3, r12, r3
	orr	r3, r3, r0
	orr	r3, r3, r10
	orr	r3, r3, r5
	orr	r3, r3, r6
	orr	r3, r3, r7
	orr	r1, r3, r1
	bic	r1, r1, #-67108864
	orr	r1, r1, r4
	orr	r0, r2, r1
	lsr	r1, r11, #5
	clz	r0, r0
	lsr	r0, r0, #5
	orr	r0, r0, r1
	add	sp, sp, #44
	pop	{r4, r5, r6, r7, r8, r9, r10, r11, pc}
.Lfunc_end2:
	.size	w1405_probe_nz, .Lfunc_end2-w1405_probe_nz
