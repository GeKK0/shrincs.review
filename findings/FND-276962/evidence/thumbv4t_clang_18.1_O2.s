// clang-18 --target=thumbv4t-linux-gnueabi -ffreestanding -nostdinc -isystem shim -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/include -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/src -I/home/marian/.hermes/cache/scratch/w1373/repo/src -S -o - scprobe.c -O2
// compiler: Ubuntu clang version 18.1.3 (1ubuntu1)
// source: rbitcoin-org/libsecp521r1 @ 5576d1da62415864b2046e0e208ad63f89d95258, unmodified p521/src/scalar_impl.h / field_impl.h via scprobe.c (or minimal mincmov.c)
	.text
	.syntax unified
	.eabi_attribute	67, "2.09"	@ Tag_conformance
	.cpu	arm7tdmi
	.eabi_attribute	6, 2	@ Tag_CPU_arch
	.eabi_attribute	8, 1	@ Tag_ARM_ISA_use
	.eabi_attribute	9, 1	@ Tag_THUMB_ISA_use
	.eabi_attribute	34, 0	@ Tag_CPU_unaligned_access
	.eabi_attribute	15, 1	@ Tag_ABI_PCS_RW_data
	.eabi_attribute	16, 1	@ Tag_ABI_PCS_RO_data
	.eabi_attribute	17, 2	@ Tag_ABI_PCS_GOT_use
	.eabi_attribute	20, 1	@ Tag_ABI_FP_denormal
	.eabi_attribute	21, 0	@ Tag_ABI_FP_exceptions
	.eabi_attribute	23, 3	@ Tag_ABI_FP_number_model
	.eabi_attribute	24, 1	@ Tag_ABI_align_needed
	.eabi_attribute	25, 1	@ Tag_ABI_align_preserved
	.eabi_attribute	38, 1	@ Tag_ABI_FP_16bit_format
	.eabi_attribute	18, 4	@ Tag_ABI_PCS_wchar_t
	.eabi_attribute	26, 2	@ Tag_ABI_enum_size
	.eabi_attribute	14, 0	@ Tag_ABI_PCS_R9_use
	.file	"scprobe.c"
	.globl	w1432_siszero                   @ -- Begin function w1432_siszero
	.p2align	2
	.type	w1432_siszero,%function
	.code	32                              @ @w1432_siszero
w1432_siszero:
	.fnstart
@ %bb.0:
	.save	{r4, r5, r6, lr}
	push	{r4, r5, r6, lr}
	add	r6, r0, #16
	ldm	r0, {r1, r12}
	ldr	r3, [r0, #8]
	ldr	lr, [r0, #12]
	ldm	r6, {r2, r4, r5, r6}
	orr	r1, r3, r1
	ldr	r3, [r0, #36]
	orr	r1, r1, r2
	ldr	r2, [r0, #32]
	orr	r1, r1, r5
	orr	r1, r1, r2
	ldr	r2, [r0, #40]
	orr	r1, r1, r2
	ldr	r2, [r0, #48]
	orr	r1, r1, r2
	ldr	r2, [r0, #56]
	orr	r1, r1, r2
	ldr	r2, [r0, #64]
	orr	r1, r1, r2
	orr	r2, lr, r12
	orr	r2, r2, r4
	orr	r2, r2, r6
	orr	r2, r2, r3
	ldr	r3, [r0, #44]
	orr	r2, r2, r3
	ldr	r3, [r0, #52]
	orr	r2, r2, r3
	ldr	r3, [r0, #60]
	ldr	r0, [r0, #68]
	orr	r2, r2, r3
	orr	r0, r2, r0
	orr	r0, r0, r1
	rsbs	r1, r0, #0
	adc	r0, r0, r1
	pop	{r4, r5, r6, lr}
	bx	lr
.Lfunc_end0:
	.size	w1432_siszero, .Lfunc_end0-w1432_siszero
	.cantunwind
	.fnend
                                        @ -- End function
	.globl	w1432_feequal                   @ -- Begin function w1432_feequal
	.p2align	2
	.type	w1432_feequal,%function
	.code	32                              @ @w1432_feequal
w1432_feequal:
	.fnstart
@ %bb.0:
	.save	{r4, r5, r6, r7, r8, r9, r10, r11, lr}
	push	{r4, r5, r6, r7, r8, r9, r10, r11, lr}
	.pad	#204
	sub	sp, sp, #204
	ldr	r2, [r0, #76]
	ldr	r3, [r1, #76]
	ldr	r10, [r1, #56]
	ldr	r7, [r1, #60]
	ldr	r9, [r0, #48]
	ldr	r8, [r0, #52]
	ldr	r6, [r0, #56]
	ldr	r5, [r0, #60]
	ldr	r4, [r1, #64]
	ldr	lr, [r0, #64]
	ldr	r12, [r1, #68]
	sub	r3, r3, r2
	mvn	r2, #-134217725
	add	r3, r3, r2
	str	r3, [sp, #28]                   @ 4-byte Spill
	ldr	r3, [r1, #80]
	ldr	r11, [sp, #28]                  @ 4-byte Reload
	str	r3, [sp, #112]                  @ 4-byte Spill
	ldr	r3, [r0, #80]
	str	r11, [sp, #196]
	str	r3, [sp, #108]                  @ 4-byte Spill
	ldr	r3, [r1]
	str	r3, [sp, #116]                  @ 4-byte Spill
	ldr	r3, [r1, #4]
	str	r3, [sp, #100]                  @ 4-byte Spill
	ldr	r3, [r1, #8]
	str	r3, [sp, #96]                   @ 4-byte Spill
	ldr	r3, [r1, #12]
	str	r3, [sp, #92]                   @ 4-byte Spill
	ldr	r3, [r1, #16]
	str	r3, [sp, #80]                   @ 4-byte Spill
	ldr	r3, [r1, #20]
	str	r3, [sp, #72]                   @ 4-byte Spill
	ldr	r3, [r1, #24]
	str	r3, [sp, #64]                   @ 4-byte Spill
	ldr	r3, [r1, #28]
	str	r3, [sp, #56]                   @ 4-byte Spill
	ldr	r3, [r0]
	str	r3, [sp, #104]                  @ 4-byte Spill
	ldr	r3, [r0, #4]
	str	r3, [sp, #88]                   @ 4-byte Spill
	ldr	r3, [r0, #8]
	str	r3, [sp, #84]                   @ 4-byte Spill
	ldr	r3, [r0, #12]
	str	r3, [sp, #76]                   @ 4-byte Spill
	ldr	r3, [r0, #16]
	str	r3, [sp, #68]                   @ 4-byte Spill
	ldr	r3, [r0, #20]
	str	r3, [sp, #60]                   @ 4-byte Spill
	ldr	r3, [r0, #24]
	str	r3, [sp, #52]                   @ 4-byte Spill
	ldr	r3, [r0, #28]
	str	r3, [sp, #48]                   @ 4-byte Spill
	ldr	r3, [r1, #32]
	str	r3, [sp, #44]                   @ 4-byte Spill
	ldr	r3, [r1, #36]
	str	r3, [sp, #40]                   @ 4-byte Spill
	ldr	r3, [r1, #40]
	str	r3, [sp, #32]                   @ 4-byte Spill
	ldr	r3, [r1, #44]
	str	r3, [sp, #20]                   @ 4-byte Spill
	ldr	r3, [r1, #48]
	str	r3, [sp, #12]                   @ 4-byte Spill
	ldr	r3, [r1, #52]
	ldr	r1, [r1, #72]
	str	r3, [sp, #4]                    @ 4-byte Spill
	ldr	r3, [r0, #32]
	str	r3, [sp, #36]                   @ 4-byte Spill
	ldr	r3, [r0, #36]
	str	r3, [sp, #24]                   @ 4-byte Spill
	ldr	r3, [r0, #40]
	str	r3, [sp, #16]                   @ 4-byte Spill
	ldr	r3, [r0, #44]
	str	r3, [sp, #8]                    @ 4-byte Spill
	ldr	r3, [r0, #68]
	ldr	r0, [r0, #72]
	sub	r0, r1, r0
	ldr	r1, [sp, #8]                    @ 4-byte Reload
	add	r0, r0, r2
	str	r0, [sp, #192]
	sub	r0, r12, r3
	ldr	r3, [sp, #104]                  @ 4-byte Reload
	add	r0, r0, r2
	str	r0, [sp, #188]
	sub	r0, r4, lr
	add	r4, sp, #120
	add	r0, r0, r2
	str	r0, [sp, #184]
	sub	r0, r7, r5
	mov	r7, #0
	add	r0, r0, r2
	str	r0, [sp, #180]
	sub	r0, r10, r6
	mvn	r6, #-33554432
	add	r0, r0, r2
	str	r0, [sp, #176]
	ldr	r0, [sp, #4]                    @ 4-byte Reload
	sub	r0, r0, r8
	ldr	r8, .LCPI1_1
	add	r0, r0, r2
	str	r0, [sp, #172]
	ldr	r0, [sp, #12]                   @ 4-byte Reload
	sub	r0, r0, r9
	add	r0, r0, r2
	str	r0, [sp, #168]
	ldr	r0, [sp, #20]                   @ 4-byte Reload
	sub	r0, r0, r1
	ldr	r1, [sp, #16]                   @ 4-byte Reload
	add	r0, r0, r2
	str	r0, [sp, #164]
	ldr	r0, [sp, #32]                   @ 4-byte Reload
	sub	r0, r0, r1
	ldr	r1, [sp, #24]                   @ 4-byte Reload
	add	r0, r0, r2
	str	r0, [sp, #160]
	ldr	r0, [sp, #40]                   @ 4-byte Reload
	sub	r0, r0, r1
	ldr	r1, [sp, #36]                   @ 4-byte Reload
	add	r0, r0, r2
	str	r0, [sp, #156]
	ldr	r0, [sp, #44]                   @ 4-byte Reload
	sub	r0, r0, r1
	ldr	r1, [sp, #48]                   @ 4-byte Reload
	add	r0, r0, r2
	str	r0, [sp, #152]
	ldr	r0, [sp, #56]                   @ 4-byte Reload
	sub	r0, r0, r1
	ldr	r1, [sp, #52]                   @ 4-byte Reload
	add	r0, r0, r2
	str	r0, [sp, #148]
	ldr	r0, [sp, #64]                   @ 4-byte Reload
	sub	r0, r0, r1
	ldr	r1, [sp, #60]                   @ 4-byte Reload
	add	r0, r0, r2
	str	r0, [sp, #144]
	ldr	r0, [sp, #72]                   @ 4-byte Reload
	sub	r0, r0, r1
	ldr	r1, [sp, #68]                   @ 4-byte Reload
	add	r0, r0, r2
	str	r0, [sp, #140]
	ldr	r0, [sp, #80]                   @ 4-byte Reload
	sub	r0, r0, r1
	ldr	r1, [sp, #76]                   @ 4-byte Reload
	add	r0, r0, r2
	str	r0, [sp, #136]
	ldr	r0, [sp, #92]                   @ 4-byte Reload
	sub	r0, r0, r1
	ldr	r1, [sp, #84]                   @ 4-byte Reload
	add	r0, r0, r2
	str	r0, [sp, #132]
	ldr	r0, [sp, #96]                   @ 4-byte Reload
	sub	r0, r0, r1
	ldr	r1, [sp, #88]                   @ 4-byte Reload
	add	r0, r0, r2
	str	r0, [sp, #128]
	ldr	r0, [sp, #100]                  @ 4-byte Reload
	sub	r0, r0, r1
	ldr	r1, [sp, #108]                  @ 4-byte Reload
	add	r0, r0, r2
	str	r0, [sp, #124]
	ldr	r0, [sp, #112]                  @ 4-byte Reload
	sub	r0, r0, r1
	ldr	r1, .LCPI1_0
	add	r0, r0, r1
	and	r1, r0, r8
	str	r1, [sp, #200]
	ldr	r1, [sp, #116]                  @ 4-byte Reload
	sub	r1, r1, r3
	add	r0, r1, r0, lsr #21
	mov	r1, #0
	add	r0, r0, r2
	str	r0, [sp, #120]
.LBB1_1:                                @ =>This Inner Loop Header: Depth=1
	sub	r3, r4, r1, lsl #2
	bic	r2, r0, #-33554432
	ldr	r5, [r3, #4]
	str	r2, [r4, -r1, lsl #2]
	sub	r1, r1, #1
	and	r6, r6, r2
	orr	r7, r2, r7
	cmn	r1, #20
	add	r0, r5, r0, lsr #25
	str	r0, [r3, #4]
	bne	.LBB1_1
@ %bb.2:
	ldr	r5, [sp, #200]
	mov	r0, r4
	mov	r1, #0
	mov	r2, #84
	bl	memset
	mvn	r1, #-33554432
	eor	r0, r5, r8
	@APP
	@NO_APP
	eor	r1, r6, r1
	orr	r0, r1, r0
	rsbs	r1, r0, #0
	adc	r0, r0, r1
	orr	r1, r5, r7
	rsbs	r2, r1, #0
	adc	r1, r1, r2
	orr	r0, r1, r0
	add	sp, sp, #204
	pop	{r4, r5, r6, r7, r8, r9, r10, r11, lr}
	bx	lr
	.p2align	2
@ %bb.3:
.LCPI1_0:
	.long	8388604                         @ 0x7ffffc
.LCPI1_1:
	.long	2097151                         @ 0x1fffff
.Lfunc_end1:
	.size	w1432_feequal, .Lfunc_end1-w1432_feequal
	.cantunwind
	.fnend
                                        @ -- End function
	.globl	w1432_scmov                     @ -- Begin function w1432_scmov
	.p2align	2
	.type	w1432_scmov,%function
	.code	32                              @ @w1432_scmov
w1432_scmov:
	.fnstart
@ %bb.0:
	.save	{r4, r5, r6, r7, r8, r9, r11, lr}
	push	{r4, r5, r6, r7, r8, r9, r11, lr}
	.pad	#4
	sub	sp, sp, #4
	str	r2, [sp]
	mov	r2, #0
	ldr	r4, [sp]
	ldr	r7, [r1]
	ldr	r6, [r1, #4]
	ldr	r8, [r0, #12]
	rsbs	r12, r4, #0
	sbc	r3, r2, r4, asr #31
	ldm	r0, {r2, r5, r9}
	subs	lr, r4, #1
	and	r7, r7, r12
	and	r6, r6, r3
	and	r2, lr, r2
	orr	r2, r7, r2
	ldr	r7, [r0, #44]
	str	r2, [r0]
	asr	r2, r4, #31
	sbc	r2, r2, #0
	and	r4, r2, r5
	orr	r4, r6, r4
	and	r7, r7, r2
	str	r4, [r0, #4]
	and	r4, r9, lr
	ldr	r5, [r1, #8]
	and	r5, r5, r12
	orr	r4, r5, r4
	and	r5, r8, r2
	str	r4, [r0, #8]
	ldr	r4, [r1, #12]
	and	r4, r4, r3
	orr	r4, r4, r5
	str	r4, [r0, #12]
	ldr	r4, [r0, #16]
	ldr	r5, [r1, #16]
	and	r4, r4, lr
	and	r5, r5, r12
	orr	r4, r5, r4
	ldr	r5, [r0, #20]
	str	r4, [r0, #16]
	ldr	r4, [r1, #20]
	and	r5, r5, r2
	and	r4, r4, r3
	orr	r4, r4, r5
	str	r4, [r0, #20]
	ldr	r4, [r0, #24]
	ldr	r5, [r1, #24]
	and	r4, r4, lr
	and	r5, r5, r12
	orr	r4, r5, r4
	ldr	r5, [r0, #28]
	str	r4, [r0, #24]
	ldr	r4, [r1, #28]
	and	r5, r5, r2
	and	r4, r4, r3
	orr	r4, r4, r5
	str	r4, [r0, #28]
	ldr	r4, [r0, #32]
	ldr	r5, [r1, #32]
	ldr	r6, [r1, #36]
	and	r4, r4, lr
	and	r5, r5, r12
	orr	r4, r5, r4
	ldr	r5, [r0, #36]
	str	r4, [r0, #32]
	and	r4, r6, r3
	ldr	r6, [r0, #40]
	and	r5, r5, r2
	orr	r4, r4, r5
	str	r4, [r0, #36]
	ldr	r5, [r1, #44]
	ldr	r4, [r1, #40]
	and	r5, r5, r3
	and	r4, r4, r12
	orr	r5, r5, r7
	ldr	r7, [r0, #52]
	str	r5, [r0, #44]
	and	r5, r6, lr
	ldr	r6, [r0, #48]
	orr	r4, r4, r5
	str	r4, [r0, #40]
	ldr	r5, [r1, #52]
	ldr	r4, [r1, #48]
	and	r7, r7, r2
	and	r5, r5, r3
	and	r4, r4, r12
	orr	r5, r5, r7
	ldr	r7, [r0, #60]
	str	r5, [r0, #52]
	and	r5, r6, lr
	ldr	r6, [r0, #56]
	orr	r4, r4, r5
	str	r4, [r0, #48]
	ldr	r5, [r1, #60]
	ldr	r4, [r1, #56]
	and	r7, r7, r2
	and	r5, r5, r3
	and	r4, r4, r12
	orr	r5, r5, r7
	str	r5, [r0, #60]
	and	r5, r6, lr
	orr	r4, r4, r5
	ldr	r5, [r0, #68]
	str	r4, [r0, #56]
	ldr	r4, [r1, #64]
	ldr	r1, [r1, #68]
	and	r2, r5, r2
	and	r1, r1, r3
	ldr	r3, [r0, #64]
	orr	r1, r1, r2
	str	r1, [r0, #68]
	and	r2, r3, lr
	and	r3, r4, r12
	orr	r2, r3, r2
	str	r2, [r0, #64]
	add	sp, sp, #4
	pop	{r4, r5, r6, r7, r8, r9, r11, lr}
	bx	lr
.Lfunc_end2:
	.size	w1432_scmov, .Lfunc_end2-w1432_scmov
	.cantunwind
	.fnend
                                        @ -- End function
	.globl	w1432_memczero                  @ -- Begin function w1432_memczero
	.p2align	2
	.type	w1432_memczero,%function
	.code	32                              @ @w1432_memczero
w1432_memczero:
	.fnstart
@ %bb.0:
	.pad	#4
	sub	sp, sp, #4
	str	r2, [sp]
	cmp	r1, #0
	ldr	r2, [sp]
	beq	.LBB3_3
@ %bb.1:
	sub	r2, r2, #1
.LBB3_2:                                @ =>This Inner Loop Header: Depth=1
	ldrb	r3, [r0]
	subs	r1, r1, #1
	and	r3, r3, r2
	strb	r3, [r0], #1
	bne	.LBB3_2
.LBB3_3:
	add	sp, sp, #4
	bx	lr
.Lfunc_end3:
	.size	w1432_memczero, .Lfunc_end3-w1432_memczero
	.cantunwind
	.fnend
                                        @ -- End function
	.globl	w1432_ok                        @ -- Begin function w1432_ok
	.p2align	2
	.type	w1432_ok,%function
	.code	32                              @ @w1432_ok
w1432_ok:
	.fnstart
@ %bb.0:
	.save	{r4, r5, r6, r7, r11, lr}
	push	{r4, r5, r6, r7, r11, lr}
	orr	r0, r1, r0
	add	r7, r2, #8
	rsbs	r1, r0, #0
	adc	r12, r0, r1
	ldm	r2, {r1, lr}
	ldm	r7, {r0, r3, r4, r5, r6, r7}
	orr	r0, r0, r1
	ldr	r1, [r2, #32]
	orr	r0, r0, r4
	orr	r0, r0, r6
	orr	r0, r0, r1
	ldr	r1, [r2, #40]
	orr	r0, r0, r1
	ldr	r1, [r2, #48]
	orr	r0, r0, r1
	ldr	r1, [r2, #56]
	orr	r0, r0, r1
	ldr	r1, [r2, #64]
	orr	r0, r0, r1
	orr	r1, r3, lr
	ldr	r3, [r2, #36]
	orr	r1, r1, r5
	orr	r1, r1, r7
	orr	r1, r1, r3
	ldr	r3, [r2, #44]
	orr	r1, r1, r3
	ldr	r3, [r2, #52]
	orr	r1, r1, r3
	ldr	r3, [r2, #60]
	ldr	r2, [r2, #68]
	orr	r1, r1, r3
	orr	r1, r1, r2
	orrs	r0, r1, r0
	movne	r0, #1
	and	r0, r12, r0
	pop	{r4, r5, r6, r7, r11, lr}
	bx	lr
.Lfunc_end4:
	.size	w1432_ok, .Lfunc_end4-w1432_ok
	.cantunwind
	.fnend
                                        @ -- End function
	.globl	w1432_r_eq                      @ -- Begin function w1432_r_eq
	.p2align	2
	.type	w1432_r_eq,%function
	.code	32                              @ @w1432_r_eq
w1432_r_eq:
	.fnstart
@ %bb.0:
	.save	{r11, lr}
	push	{r11, lr}
	mov	r3, #0
	mov	lr, #0
.LBB5_1:                                @ =>This Inner Loop Header: Depth=1
	ldrb	r12, [r0, -r3]
	ldrb	r2, [r1, -r3]
	sub	r3, r3, #1
	cmn	r3, #66
	eor	r2, r2, r12
	orr	lr, r2, lr
	bne	.LBB5_1
@ %bb.2:
	rsbs	r0, lr, #0
	adc	r0, lr, r0
	pop	{r11, lr}
	bx	lr
.Lfunc_end5:
	.size	w1432_r_eq, .Lfunc_end5-w1432_r_eq
	.cantunwind
	.fnend
                                        @ -- End function
	.ident	"Ubuntu clang version 18.1.3 (1ubuntu1)"
	.section	".note.GNU-stack","",%progbits
	.addrsig
	.eabi_attribute	30, 1	@ Tag_ABI_optimization_goals
