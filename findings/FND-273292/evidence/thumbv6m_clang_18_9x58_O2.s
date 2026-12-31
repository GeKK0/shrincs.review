// thumbv6m_clang_18_9x58_O2
// compiler: Ubuntu clang version 18.1.3 (1ubuntu1)
// cmd: clang-18 -ffreestanding -nostdinc -isystem /home/marian/.hermes/cache/scratch/w1392/shimc --target=thumbv6m-none-eabi -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/include -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/src -I/home/marian/.hermes/cache/scratch/w1373/repo/src -DUSE_FORCE_WIDEMUL_INT128_STRUCT -O2 /home/marian/.hermes/cache/scratch/w1392/probe_s.c
// source: rbitcoin-org/libsecp521r1 @ 5576d1da62415864b2046e0e208ad63f89d95258
// rc=0
w1392_probe_sbl:
	.fnstart
@ %bb.0:
	.save	{r4, r5, r6, r7, lr}
	push	{r4, r5, r6, r7, lr}
	.setfp	r7, sp, #12
	add	r7, sp, #12
	.pad	#172
	sub	sp, #172
	str	r1, [sp, #88]                   @ 4-byte Spill
	str	r0, [sp, #84]                   @ 4-byte Spill
	adds	r0, r0, #2
	str	r0, [sp, #92]                   @ 4-byte Spill
	movs	r3, #0
.LBB0_1:                                @ =>This Inner Loop Header: Depth=1
	movs	r4, #56
	mov	r6, r3
	eors	r6, r4
	ldr	r1, [sp, #92]                   @ 4-byte Reload
	adds	r5, r1, r6
	ldrb	r2, [r5, #5]
	lsls	r2, r2, #16
	ldrb	r0, [r5, #4]
	lsls	r0, r0, #24
	adds	r0, r0, r2
	ldrb	r2, [r5, #6]
	lsls	r2, r2, #8
	adds	r0, r0, r2
	ldrb	r2, [r5, #7]
	adds	r0, r0, r2
	add	r2, sp, #96
	str	r0, [r2, r3]
	ldrb	r0, [r1, r6]
	lsls	r0, r0, #24
	ldrb	r6, [r5, #1]
	lsls	r6, r6, #16
	adds	r0, r6, r0
	ldrb	r6, [r5, #2]
	lsls	r6, r6, #8
	adds	r0, r0, r6
	ldrb	r5, [r5, #3]
	adds	r0, r0, r5
	adds	r5, r2, r3
	str	r0, [r5, #4]
	mov	r0, r3
	adds	r0, #8
	eors	r0, r4
	ldrb	r2, [r1, r0]
	lsls	r2, r2, #24
	adds	r0, r1, r0
	ldrb	r4, [r0, #1]
	lsls	r4, r4, #16
	adds	r2, r4, r2
	ldrb	r4, [r0, #2]
	lsls	r4, r4, #8
	adds	r2, r2, r4
	ldrb	r4, [r0, #3]
	adds	r2, r2, r4
	ldrb	r4, [r0, #7]
	ldrb	r6, [r0, #6]
	ldrb	r1, [r0, #4]
	ldrb	r0, [r0, #5]
	str	r2, [r5, #12]
	lsls	r0, r0, #16
	lsls	r1, r1, #24
	adds	r0, r1, r0
	lsls	r1, r6, #8
	adds	r0, r0, r1
	adds	r0, r0, r4
	str	r0, [r5, #8]
	adds	r3, #16
	cmp	r3, #64
	bne	.LBB0_1
@ %bb.2:
	ldr	r2, .LCPI0_0
	ldr	r1, [sp, #100]
	str	r1, [sp, #72]                   @ 4-byte Spill
	mov	r0, r1
	ands	r0, r2
	mov	r6, r2
	ldr	r3, [sp, #84]                   @ 4-byte Reload
	ldrb	r2, [r3, #1]
	str	r2, [sp, #56]                   @ 4-byte Spill
	ldrb	r2, [r3]
	str	r2, [sp, #52]                   @ 4-byte Spill
	ldr	r3, [sp, #88]                   @ 4-byte Reload
	str	r0, [r3, #4]
	ldr	r0, [sp, #96]
	str	r0, [sp, #92]                   @ 4-byte Spill
	str	r0, [r3]
	lsrs	r0, r1, #26
	ldr	r1, [sp, #104]
	str	r1, [sp, #24]                   @ 4-byte Spill
	lsls	r1, r1, #6
	adds	r5, r1, r0
	str	r5, [r3, #8]
	ldr	r4, [sp, #108]
	lsrs	r0, r4, #20
	ldr	r1, [sp, #112]
	str	r1, [sp, #36]                   @ 4-byte Spill
	lsls	r1, r1, #12
	adds	r0, r1, r0
	str	r0, [sp, #84]                   @ 4-byte Spill
	str	r0, [r3, #16]
	ldr	r0, [sp, #116]
	str	r0, [sp, #20]                   @ 4-byte Spill
	lsrs	r0, r0, #14
	ldr	r1, [sp, #120]
	str	r1, [sp, #32]                   @ 4-byte Spill
	lsls	r1, r1, #18
	adds	r0, r1, r0
	str	r0, [sp, #80]                   @ 4-byte Spill
	str	r0, [r3, #24]
	ldr	r0, [sp, #124]
	str	r0, [sp, #16]                   @ 4-byte Spill
	lsrs	r0, r0, #8
	ldr	r1, [sp, #128]
	str	r1, [sp, #28]                   @ 4-byte Spill
	lsls	r1, r1, #24
	adds	r0, r1, r0
	str	r0, [sp, #76]                   @ 4-byte Spill
	str	r0, [r3, #32]
	ldr	r0, [sp, #136]
	lsrs	r1, r0, #2
	str	r1, [sp, #44]                   @ 4-byte Spill
	ands	r1, r6
	str	r1, [r3, #44]
	ldr	r1, [sp, #132]
	str	r1, [sp, #12]                   @ 4-byte Spill
	lsrs	r1, r1, #2
	lsls	r2, r0, #30
	adds	r1, r2, r1
	str	r1, [sp, #68]                   @ 4-byte Spill
	str	r1, [r3, #40]
	lsrs	r0, r0, #28
	ldr	r1, [sp, #140]
	str	r1, [sp, #4]                    @ 4-byte Spill
	lsls	r1, r1, #4
	adds	r0, r1, r0
	str	r0, [sp, #64]                   @ 4-byte Spill
	str	r0, [r3, #48]
	ldr	r0, [sp, #156]
	str	r0, [sp, #40]                   @ 4-byte Spill
	lsls	r0, r0, #16
	ldr	r1, [sp, #152]
	str	r1, [sp, #8]                    @ 4-byte Spill
	lsrs	r1, r1, #16
	adds	r0, r1, r0
	str	r0, [sp, #60]                   @ 4-byte Spill
	str	r0, [r3, #64]
	ldr	r2, [sp, #144]
	lsrs	r1, r2, #22
	ldr	r0, [sp, #148]
	str	r0, [sp]                        @ 4-byte Spill
	lsls	r6, r0, #10
	adds	r1, r6, r1
	str	r1, [sp, #48]                   @ 4-byte Spill
	str	r1, [r3, #56]
	ldr	r0, [sp, #24]                   @ 4-byte Reload
	lsrs	r1, r0, #26
	lsls	r6, r4, #6
	adds	r6, r6, r1
	mov	r1, r6
	ldr	r0, .LCPI0_0
	ands	r1, r0
	str	r1, [r3, #12]
	ldr	r1, [sp, #36]                   @ 4-byte Reload
	lsrs	r1, r1, #20
	ldr	r4, [sp, #20]                   @ 4-byte Reload
	lsls	r4, r4, #12
	adds	r1, r4, r1
	str	r1, [sp, #36]                   @ 4-byte Spill
	ands	r1, r0
	str	r1, [r3, #20]
	ldr	r1, [sp, #32]                   @ 4-byte Reload
	lsrs	r1, r1, #14
	ldr	r4, [sp, #16]                   @ 4-byte Reload
	lsls	r4, r4, #18
	adds	r1, r4, r1
	str	r1, [sp, #32]                   @ 4-byte Spill
	ands	r1, r0
	str	r1, [r3, #28]
	ldr	r0, [sp, #28]                   @ 4-byte Reload
	lsrs	r1, r0, #8
	ldr	r0, [sp, #12]                   @ 4-byte Reload
	lsls	r4, r0, #24
	adds	r1, r4, r1
	str	r1, [sp, #28]                   @ 4-byte Spill
	ldr	r4, .LCPI0_0
	ands	r1, r4
	str	r1, [r3, #36]
	ldr	r0, [sp, #4]                    @ 4-byte Reload
	lsrs	r1, r0, #28
	lsls	r0, r2, #4
	adds	r0, r0, r1
	str	r0, [sp, #24]                   @ 4-byte Spill
	ands	r0, r4
	str	r0, [r3, #52]
	ldr	r0, [sp]                        @ 4-byte Reload
	lsrs	r0, r0, #22
	ldr	r1, [sp, #8]                    @ 4-byte Reload
	lsls	r1, r1, #10
	adds	r0, r1, r0
	ands	r0, r4
	str	r0, [sp, #20]                   @ 4-byte Spill
	str	r0, [r3, #60]
	ldr	r0, [sp, #52]                   @ 4-byte Reload
	lsls	r1, r0, #8
	str	r1, [sp, #52]                   @ 4-byte Spill
	ldr	r0, [sp, #56]                   @ 4-byte Reload
	adds	r0, r1, r0
	str	r0, [sp, #160]
	lsls	r0, r0, #23
	lsrs	r0, r0, #7
	ldr	r1, [sp, #40]                   @ 4-byte Reload
	lsrs	r1, r1, #16
	adds	r0, r1, r0
	str	r0, [sp, #56]                   @ 4-byte Spill
	str	r0, [r3, #68]
	movs	r1, #0
	str	r1, [sp, #164]
	add	r4, sp, #96
	movs	r2, #72
	mov	r0, r4
	bl	memset
	@APP
	@NO_APP
	ldr	r0, [sp, #72]                   @ 4-byte Reload
	ands	r6, r0
	ldr	r0, [sp, #36]                   @ 4-byte Reload
	ands	r6, r0
	ldr	r0, [sp, #32]                   @ 4-byte Reload
	ands	r6, r0
	ldr	r0, [sp, #28]                   @ 4-byte Reload
	ands	r6, r0
	ldr	r0, [sp, #44]                   @ 4-byte Reload
	ands	r6, r0
	ldr	r0, [sp, #24]                   @ 4-byte Reload
	ands	r6, r0
	ldr	r0, [sp, #20]                   @ 4-byte Reload
	ands	r6, r0
	ldr	r0, .LCPI0_0
	eors	r6, r0
	ldr	r0, .LCPI0_1
	ldr	r1, [sp, #56]                   @ 4-byte Reload
	eors	r0, r1
	orrs	r0, r6
	ldr	r1, [sp, #92]                   @ 4-byte Reload
	ands	r5, r1
	ldr	r1, [sp, #84]                   @ 4-byte Reload
	ands	r5, r1
	ldr	r1, [sp, #80]                   @ 4-byte Reload
	ands	r5, r1
	ldr	r1, [sp, #76]                   @ 4-byte Reload
	ands	r5, r1
	ldr	r1, [sp, #68]                   @ 4-byte Reload
	ands	r5, r1
	ldr	r1, [sp, #64]                   @ 4-byte Reload
	ands	r5, r1
	ldr	r1, [sp, #48]                   @ 4-byte Reload
	ands	r5, r1
	mvns	r1, r5
	ldr	r2, [sp, #60]                   @ 4-byte Reload
	mvns	r2, r2
	orrs	r2, r1
	orrs	r2, r0
	subs	r0, r2, #1
	sbcs	r2, r0
	ldr	r0, [sp, #52]                   @ 4-byte Reload
	lsrs	r1, r0, #9
	rsbs	r0, r1, #0
	adcs	r0, r1
	ands	r0, r2
	add	sp, #172
	pop	{r4, r5, r6, r7, pc}
	.p2align	2
@ %bb.3:
.LCPI0_0:
	.long	67108863                        @ 0x3ffffff
.LCPI0_1:
	.long	33554431                        @ 0x1ffffff
.Lfunc_end0:
	.size	w1392_probe_sbl, .Lfunc_end0-w1392_probe_sbl
