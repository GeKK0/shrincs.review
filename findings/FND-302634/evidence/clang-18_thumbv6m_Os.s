	.text
	.syntax unified
	.eabi_attribute	67, "2.09"	@ Tag_conformance
	.cpu	cortex-m0
	.eabi_attribute	6, 12	@ Tag_CPU_arch
	.eabi_attribute	7, 77	@ Tag_CPU_arch_profile
	.eabi_attribute	8, 0	@ Tag_ARM_ISA_use
	.eabi_attribute	9, 1	@ Tag_THUMB_ISA_use
	.eabi_attribute	34, 0	@ Tag_CPU_unaligned_access
	.eabi_attribute	17, 1	@ Tag_ABI_PCS_GOT_use
	.eabi_attribute	20, 1	@ Tag_ABI_FP_denormal
	.eabi_attribute	21, 0	@ Tag_ABI_FP_exceptions
	.eabi_attribute	23, 3	@ Tag_ABI_FP_number_model
	.eabi_attribute	24, 1	@ Tag_ABI_align_needed
	.eabi_attribute	25, 1	@ Tag_ABI_align_preserved
	.eabi_attribute	38, 1	@ Tag_ABI_FP_16bit_format
	.eabi_attribute	18, 4	@ Tag_ABI_PCS_wchar_t
	.eabi_attribute	26, 2	@ Tag_ABI_enum_size
	.eabi_attribute	14, 0	@ Tag_ABI_PCS_R9_use
	.file	"wrap4.c"
	.globl	w1735_norm                      @ -- Begin function w1735_norm
	.p2align	2
	.type	w1735_norm,%function
	.code	16                              @ @w1735_norm
	.thumb_func
w1735_norm:
	.fnstart
@ %bb.0:
	.save	{r4, r5, r6, r7, lr}
	push	{r4, r5, r6, r7, lr}
	.setfp	r7, sp, #12
	add	r7, sp, #12
	.pad	#92
	sub	sp, #92
	mov	r1, r0
	add	r0, sp, #8
	movs	r2, #84
	str	r1, [sp, #4]                    @ 4-byte Spill
	bl	__aeabi_memcpy4
	ldr	r0, .LCPI0_0
	ldr	r1, [sp, #88]
	lsrs	r2, r1, #21
	ands	r1, r0
	str	r1, [sp, #88]
	ldr	r1, [sp, #8]
	adds	r3, r1, r2
	str	r3, [sp, #8]
	movs	r5, #0
	ldr	r1, .LCPI0_1
	mov	r2, r1
.LBB0_1:                                @ =>This Inner Loop Header: Depth=1
	mov	r6, r3
	ands	r6, r1
	add	r0, sp, #8
	str	r6, [r0, r5]
	adds	r0, r0, r5
	ldr	r4, [r0, #4]
	lsrs	r3, r3, #25
	adds	r3, r4, r3
	str	r3, [r0, #4]
	ands	r2, r6
	adds	r5, r5, #4
	cmp	r5, #80
	bne	.LBB0_1
@ %bb.2:
	ldr	r0, [sp, #88]
	mov	r3, r0
	ldr	r5, .LCPI0_0
	eors	r3, r5
	eors	r2, r1
	orrs	r2, r3
	rsbs	r3, r2, #0
	adcs	r3, r2
	lsrs	r0, r0, #21
	orrs	r0, r3
	ldr	r2, [sp, #8]
	adds	r2, r0, r2
	str	r2, [sp, #8]
	movs	r3, #0
.LBB0_3:                                @ =>This Inner Loop Header: Depth=1
	mov	r0, r2
	ands	r0, r1
	add	r4, sp, #8
	str	r0, [r4, r3]
	adds	r0, r4, r3
	ldr	r4, [r0, #4]
	lsrs	r2, r2, #25
	adds	r2, r4, r2
	str	r2, [r0, #4]
	adds	r3, r3, #4
	cmp	r3, #80
	bne	.LBB0_3
@ %bb.4:
	ldr	r0, [sp, #88]
	ands	r0, r5
	str	r0, [sp, #88]
	add	r5, sp, #8
	movs	r6, #84
	ldr	r0, [sp, #4]                    @ 4-byte Reload
	mov	r1, r5
	mov	r2, r6
	bl	__aeabi_memcpy4
	mov	r0, r5
	mov	r1, r6
	bl	__aeabi_memclr4
	@APP
	@NO_APP
	add	sp, #92
	pop	{r4, r5, r6, r7, pc}
	.p2align	2
@ %bb.5:
.LCPI0_0:
	.long	2097151                         @ 0x1fffff
.LCPI0_1:
	.long	33554431                        @ 0x1ffffff
.Lfunc_end0:
	.size	w1735_norm, .Lfunc_end0-w1735_norm
	.cantunwind
	.fnend
                                        @ -- End function
	.globl	w1735_norm_weak                 @ -- Begin function w1735_norm_weak
	.p2align	2
	.type	w1735_norm_weak,%function
	.code	16                              @ @w1735_norm_weak
	.thumb_func
w1735_norm_weak:
	.fnstart
@ %bb.0:
	.save	{r4, r5, r6, r7, lr}
	push	{r4, r5, r6, r7, lr}
	.setfp	r7, sp, #12
	add	r7, sp, #12
	.pad	#84
	sub	sp, #84
	mov	r4, r0
	mov	r0, sp
	movs	r2, #84
	mov	r1, r4
	bl	__aeabi_memcpy4
	ldr	r0, .LCPI1_0
	ldr	r1, [sp, #80]
	ands	r0, r1
	str	r0, [sp, #80]
	lsrs	r0, r1, #21
	ldr	r1, [sp]
	adds	r0, r1, r0
	str	r0, [sp]
	movs	r1, #0
.LBB1_1:                                @ =>This Inner Loop Header: Depth=1
	movs	r2, #127
	lsls	r2, r2, #25
	mov	r3, r0
	bics	r3, r2
	mov	r2, sp
	str	r3, [r2, r1]
	adds	r2, r2, r1
	ldr	r3, [r2, #4]
	lsrs	r0, r0, #25
	adds	r0, r3, r0
	str	r0, [r2, #4]
	adds	r1, r1, #4
	cmp	r1, #80
	bne	.LBB1_1
@ %bb.2:
	mov	r5, sp
	movs	r6, #84
	mov	r0, r4
	mov	r1, r5
	mov	r2, r6
	bl	__aeabi_memcpy4
	mov	r0, r5
	mov	r1, r6
	bl	__aeabi_memclr4
	@APP
	@NO_APP
	add	sp, #84
	pop	{r4, r5, r6, r7, pc}
	.p2align	2
@ %bb.3:
.LCPI1_0:
	.long	2097151                         @ 0x1fffff
.Lfunc_end1:
	.size	w1735_norm_weak, .Lfunc_end1-w1735_norm_weak
	.cantunwind
	.fnend
                                        @ -- End function
	.globl	w1735_norm_var                  @ -- Begin function w1735_norm_var
	.p2align	2
	.type	w1735_norm_var,%function
	.code	16                              @ @w1735_norm_var
	.thumb_func
w1735_norm_var:
	.fnstart
@ %bb.0:
	.save	{r4, r5, r6, r7, lr}
	push	{r4, r5, r6, r7, lr}
	.setfp	r7, sp, #12
	add	r7, sp, #12
	.pad	#92
	sub	sp, #92
	mov	r1, r0
	add	r0, sp, #8
	movs	r2, #84
	str	r1, [sp, #4]                    @ 4-byte Spill
	bl	__aeabi_memcpy4
	ldr	r0, .LCPI2_0
	ldr	r1, [sp, #88]
	lsrs	r2, r1, #21
	ands	r1, r0
	str	r1, [sp, #88]
	ldr	r1, [sp, #8]
	adds	r3, r1, r2
	str	r3, [sp, #8]
	movs	r5, #0
	ldr	r1, .LCPI2_1
	mov	r2, r1
.LBB2_1:                                @ =>This Inner Loop Header: Depth=1
	mov	r6, r3
	ands	r6, r1
	add	r0, sp, #8
	str	r6, [r0, r5]
	adds	r0, r0, r5
	ldr	r4, [r0, #4]
	lsrs	r3, r3, #25
	adds	r3, r4, r3
	str	r3, [r0, #4]
	ands	r2, r6
	adds	r5, r5, #4
	cmp	r5, #80
	bne	.LBB2_1
@ %bb.2:
	ldr	r5, .LCPI2_0
	adds	r0, r5, #1
	ldr	r3, [sp, #88]
	cmp	r3, r0
	bhs	.LBB2_5
@ %bb.3:
	cmp	r3, r5
	bne	.LBB2_8
@ %bb.4:
	cmp	r2, r1
	bne	.LBB2_8
.LBB2_5:
	ldr	r0, [sp, #8]
	adds	r2, r0, #1
	str	r2, [sp, #8]
	movs	r3, #0
.LBB2_6:                                @ =>This Inner Loop Header: Depth=1
	mov	r0, r2
	ands	r0, r1
	add	r4, sp, #8
	str	r0, [r4, r3]
	adds	r0, r4, r3
	ldr	r4, [r0, #4]
	lsrs	r2, r2, #25
	adds	r2, r4, r2
	str	r2, [r0, #4]
	adds	r3, r3, #4
	cmp	r3, #80
	bne	.LBB2_6
@ %bb.7:
	ldr	r0, [sp, #88]
	ands	r0, r5
	str	r0, [sp, #88]
.LBB2_8:
	add	r5, sp, #8
	movs	r6, #84
	ldr	r0, [sp, #4]                    @ 4-byte Reload
	mov	r1, r5
	mov	r2, r6
	bl	__aeabi_memcpy4
	mov	r0, r5
	mov	r1, r6
	bl	__aeabi_memclr4
	@APP
	@NO_APP
	add	sp, #92
	pop	{r4, r5, r6, r7, pc}
	.p2align	2
@ %bb.9:
.LCPI2_0:
	.long	2097151                         @ 0x1fffff
.LCPI2_1:
	.long	33554431                        @ 0x1ffffff
.Lfunc_end2:
	.size	w1735_norm_var, .Lfunc_end2-w1735_norm_var
	.cantunwind
	.fnend
                                        @ -- End function
	.globl	w1735_ntz                       @ -- Begin function w1735_ntz
	.p2align	2
	.type	w1735_ntz,%function
	.code	16                              @ @w1735_ntz
	.thumb_func
w1735_ntz:
	.fnstart
@ %bb.0:
	.save	{r4, r5, r6, r7, lr}
	push	{r4, r5, r6, r7, lr}
	.setfp	r7, sp, #12
	add	r7, sp, #12
	.pad	#92
	sub	sp, #92
	mov	r1, r0
	add	r0, sp, #8
	movs	r2, #84
	bl	__aeabi_memcpy4
	ldr	r2, .LCPI3_0
	ldr	r0, [sp, #88]
	lsrs	r1, r0, #21
	ands	r0, r2
	str	r0, [sp, #88]
	ldr	r0, [sp, #8]
	adds	r0, r0, r1
	str	r0, [sp, #8]
	movs	r1, #0
	ldr	r5, .LCPI3_1
	mov	r6, r1
.LBB3_1:                                @ =>This Inner Loop Header: Depth=1
	mov	r2, r0
	ldr	r3, .LCPI3_1
	ands	r2, r3
	add	r3, sp, #8
	str	r2, [r3, r1]
	adds	r3, r3, r1
	ldr	r4, [r3, #4]
	lsrs	r0, r0, #25
	adds	r0, r4, r0
	str	r0, [r3, #4]
	ands	r5, r2
	orrs	r6, r2
	adds	r1, r1, #4
	cmp	r1, #80
	bne	.LBB3_1
@ %bb.2:
	ldr	r0, [sp, #88]
	str	r0, [sp, #4]                    @ 4-byte Spill
	add	r4, sp, #8
	movs	r1, #84
	mov	r0, r4
	bl	__aeabi_memclr4
	@APP
	@NO_APP
	ldr	r0, .LCPI3_0
	ldr	r2, [sp, #4]                    @ 4-byte Reload
	eors	r0, r2
	ldr	r1, .LCPI3_1
	eors	r5, r1
	orrs	r5, r0
	rsbs	r1, r5, #0
	adcs	r1, r5
	orrs	r6, r2
	rsbs	r0, r6, #0
	adcs	r0, r6
	orrs	r0, r1
	add	sp, #92
	pop	{r4, r5, r6, r7, pc}
	.p2align	2
@ %bb.3:
.LCPI3_0:
	.long	2097151                         @ 0x1fffff
.LCPI3_1:
	.long	33554431                        @ 0x1ffffff
.Lfunc_end3:
	.size	w1735_ntz, .Lfunc_end3-w1735_ntz
	.cantunwind
	.fnend
                                        @ -- End function
	.ident	"Ubuntu clang version 18.1.3 (1ubuntu1)"
	.section	".note.GNU-stack","",%progbits
	.addrsig
	.eabi_attribute	30, 3	@ Tag_ABI_optimization_goals
