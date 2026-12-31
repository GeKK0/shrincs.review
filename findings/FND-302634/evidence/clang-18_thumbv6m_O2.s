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
	.pad	#156
	sub	sp, #156
	mov	r1, r0
	add	r0, sp, #72
	movs	r2, #84
	str	r1, [sp, #4]                    @ 4-byte Spill
	bl	__aeabi_memcpy4
	ldr	r2, .LCPI0_0
	ldr	r0, [sp, #152]
	lsrs	r1, r0, #21
	ands	r0, r2
	str	r0, [sp, #152]
	ldr	r0, [sp, #72]
	adds	r6, r0, r1
	str	r6, [sp, #72]
	movs	r0, #79
	mvns	r0, r0
	ldr	r3, .LCPI0_1
	str	r0, [sp, #44]                   @ 4-byte Spill
	mov	r1, r0
.LBB0_1:                                @ =>This Inner Loop Header: Depth=1
	str	r1, [sp, #40]                   @ 4-byte Spill
	add	r0, sp, #72
	adds	r0, r0, r1
	ldr	r1, [r0, #88]
	ldr	r5, [r0, #84]
	str	r6, [sp, #68]                   @ 4-byte Spill
	lsrs	r6, r6, #25
	adds	r2, r5, r6
	lsrs	r5, r2, #25
	mov	r4, r2
	str	r2, [sp, #36]                   @ 4-byte Spill
	adds	r2, r1, r5
	lsrs	r1, r2, #25
	mov	r6, r2
	str	r2, [sp, #32]                   @ 4-byte Spill
	ldr	r5, [r0, #92]
	adds	r1, r5, r1
	str	r1, [sp, #64]                   @ 4-byte Spill
	lsrs	r1, r1, #25
	ldr	r5, [r0, #96]
	adds	r1, r5, r1
	str	r1, [sp, #60]                   @ 4-byte Spill
	lsrs	r1, r1, #25
	ldr	r5, [r0, #100]
	adds	r1, r5, r1
	str	r1, [sp, #56]                   @ 4-byte Spill
	lsrs	r1, r1, #25
	ldr	r5, [r0, #104]
	adds	r1, r5, r1
	str	r1, [sp, #52]                   @ 4-byte Spill
	lsrs	r1, r1, #25
	ldr	r5, [r0, #108]
	adds	r1, r5, r1
	str	r1, [sp, #48]                   @ 4-byte Spill
	lsrs	r1, r1, #25
	ldr	r5, [r0, #112]
	adds	r1, r5, r1
	str	r1, [sp, #28]                   @ 4-byte Spill
	lsrs	r1, r1, #25
	ldr	r5, [r0, #116]
	adds	r1, r5, r1
	str	r1, [sp, #24]                   @ 4-byte Spill
	str	r1, [r0, #116]
	ldr	r2, [sp, #68]                   @ 4-byte Reload
	ldr	r1, .LCPI0_1
	ands	r2, r1
	str	r2, [sp, #20]                   @ 4-byte Spill
	ands	r4, r1
	str	r4, [sp, #16]                   @ 4-byte Spill
	ands	r6, r1
	str	r6, [sp, #12]                   @ 4-byte Spill
	ldr	r2, [sp, #64]                   @ 4-byte Reload
	ands	r2, r1
	str	r2, [sp, #8]                    @ 4-byte Spill
	ldr	r5, [sp, #60]                   @ 4-byte Reload
	ands	r5, r1
	ldr	r4, [sp, #56]                   @ 4-byte Reload
	ands	r4, r1
	ldr	r2, [sp, #52]                   @ 4-byte Reload
	ands	r2, r1
	mov	r6, r1
	ldr	r1, [sp, #48]                   @ 4-byte Reload
	ands	r1, r6
	ldr	r6, [sp, #20]                   @ 4-byte Reload
	str	r6, [r0, #80]
	ldr	r6, [sp, #16]                   @ 4-byte Reload
	str	r6, [r0, #84]
	ldr	r6, [sp, #12]                   @ 4-byte Reload
	str	r6, [r0, #88]
	ldr	r6, [sp, #8]                    @ 4-byte Reload
	str	r6, [r0, #92]
	str	r5, [r0, #96]
	str	r4, [r0, #100]
	str	r2, [r0, #104]
	str	r1, [r0, #108]
	ldr	r5, [sp, #28]                   @ 4-byte Reload
	mov	r1, r5
	ldr	r2, .LCPI0_1
	ands	r1, r2
	str	r1, [r0, #112]
	ldr	r4, [sp, #24]                   @ 4-byte Reload
	lsrs	r1, r4, #25
	ands	r4, r2
	str	r4, [r0, #116]
	ldr	r2, [r0, #120]
	adds	r6, r2, r1
	ldr	r1, [sp, #40]                   @ 4-byte Reload
	str	r6, [r0, #120]
	ldr	r0, [sp, #68]                   @ 4-byte Reload
	ands	r3, r0
	ldr	r0, [sp, #36]                   @ 4-byte Reload
	ands	r3, r0
	ldr	r0, [sp, #32]                   @ 4-byte Reload
	ands	r3, r0
	ldr	r0, [sp, #64]                   @ 4-byte Reload
	ands	r3, r0
	ldr	r0, [sp, #60]                   @ 4-byte Reload
	ands	r3, r0
	ldr	r0, [sp, #56]                   @ 4-byte Reload
	ands	r3, r0
	ldr	r0, [sp, #52]                   @ 4-byte Reload
	ands	r3, r0
	ldr	r0, [sp, #48]                   @ 4-byte Reload
	ands	r3, r0
	ands	r3, r5
	ands	r3, r4
	adds	r1, #40
	bne	.LBB0_1
@ %bb.2:
	ldr	r0, [sp, #152]
	mov	r1, r0
	ldr	r2, .LCPI0_0
	eors	r1, r2
	ldr	r2, .LCPI0_1
	eors	r3, r2
	orrs	r3, r1
	rsbs	r1, r3, #0
	adcs	r1, r3
	lsrs	r0, r0, #21
	orrs	r0, r1
	ldr	r1, [sp, #72]
	adds	r1, r0, r1
	str	r1, [sp, #72]
	ldr	r2, [sp, #44]                   @ 4-byte Reload
.LBB0_3:                                @ =>This Inner Loop Header: Depth=1
	str	r2, [sp, #44]                   @ 4-byte Spill
	add	r0, sp, #72
	adds	r0, r0, r2
	ldr	r2, [r0, #88]
	ldr	r3, [r0, #84]
	lsrs	r4, r1, #25
	adds	r3, r3, r4
	str	r3, [sp, #68]                   @ 4-byte Spill
	lsrs	r3, r3, #25
	adds	r2, r2, r3
	str	r2, [sp, #52]                   @ 4-byte Spill
	lsrs	r2, r2, #25
	ldr	r3, [r0, #92]
	adds	r2, r3, r2
	str	r2, [sp, #64]                   @ 4-byte Spill
	lsrs	r2, r2, #25
	ldr	r3, [r0, #96]
	adds	r2, r3, r2
	str	r2, [sp, #40]                   @ 4-byte Spill
	lsrs	r2, r2, #25
	ldr	r3, [r0, #100]
	adds	r2, r3, r2
	str	r2, [sp, #60]                   @ 4-byte Spill
	lsrs	r2, r2, #25
	ldr	r3, [r0, #104]
	adds	r2, r3, r2
	str	r2, [sp, #36]                   @ 4-byte Spill
	lsrs	r2, r2, #25
	ldr	r3, [r0, #108]
	adds	r2, r3, r2
	str	r2, [sp, #56]                   @ 4-byte Spill
	lsrs	r2, r2, #25
	ldr	r4, [r0, #112]
	adds	r2, r4, r2
	str	r2, [sp, #48]                   @ 4-byte Spill
	lsrs	r3, r2, #25
	ldr	r2, [r0, #116]
	adds	r2, r2, r3
	str	r2, [r0, #116]
	ldr	r3, .LCPI0_1
	ands	r1, r3
	ldr	r6, [sp, #68]                   @ 4-byte Reload
	ands	r6, r3
	str	r6, [sp, #68]                   @ 4-byte Spill
	ldr	r4, [sp, #52]                   @ 4-byte Reload
	ands	r4, r3
	str	r4, [sp, #52]                   @ 4-byte Spill
	ldr	r4, [sp, #64]                   @ 4-byte Reload
	ands	r4, r3
	str	r4, [sp, #64]                   @ 4-byte Spill
	ldr	r4, [sp, #40]                   @ 4-byte Reload
	ands	r4, r3
	ldr	r5, [sp, #60]                   @ 4-byte Reload
	ands	r5, r3
	str	r5, [sp, #60]                   @ 4-byte Spill
	ldr	r5, [sp, #36]                   @ 4-byte Reload
	ands	r5, r3
	ldr	r3, [sp, #56]                   @ 4-byte Reload
	ldr	r6, .LCPI0_1
	ands	r3, r6
	str	r3, [sp, #56]                   @ 4-byte Spill
	str	r1, [r0, #80]
	ldr	r1, [sp, #68]                   @ 4-byte Reload
	str	r1, [r0, #84]
	ldr	r1, [sp, #52]                   @ 4-byte Reload
	str	r1, [r0, #88]
	ldr	r1, [sp, #64]                   @ 4-byte Reload
	str	r1, [r0, #92]
	str	r4, [r0, #96]
	ldr	r1, [sp, #60]                   @ 4-byte Reload
	str	r1, [r0, #100]
	str	r5, [r0, #104]
	ldr	r1, [sp, #56]                   @ 4-byte Reload
	str	r1, [r0, #108]
	ldr	r1, [sp, #48]                   @ 4-byte Reload
	ldr	r3, .LCPI0_1
	ands	r1, r3
	str	r1, [r0, #112]
	lsrs	r1, r2, #25
	ands	r2, r3
	str	r2, [r0, #116]
	ldr	r2, [r0, #120]
	adds	r1, r2, r1
	ldr	r2, [sp, #44]                   @ 4-byte Reload
	str	r1, [r0, #120]
	adds	r2, #40
	bne	.LBB0_3
@ %bb.4:
	ldr	r0, [sp, #152]
	ldr	r1, .LCPI0_0
	ands	r0, r1
	str	r0, [sp, #152]
	add	r5, sp, #72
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
	add	sp, #156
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
	.pad	#124
	sub	sp, #124
	mov	r1, r0
	add	r0, sp, #40
	movs	r2, #84
	str	r1, [sp]                        @ 4-byte Spill
	bl	__aeabi_memcpy4
	ldr	r0, .LCPI1_0
	ldr	r1, [sp, #120]
	ands	r0, r1
	str	r0, [sp, #120]
	lsrs	r0, r1, #21
	ldr	r1, [sp, #40]
	adds	r2, r1, r0
	str	r2, [sp, #40]
	movs	r0, #79
	mvns	r1, r0
.LBB1_1:                                @ =>This Inner Loop Header: Depth=1
	str	r1, [sp, #16]                   @ 4-byte Spill
	add	r0, sp, #40
	adds	r3, r0, r1
	ldr	r0, [r3, #88]
	ldr	r1, [r3, #84]
	lsrs	r4, r2, #25
	adds	r1, r1, r4
	str	r1, [sp, #36]                   @ 4-byte Spill
	lsrs	r1, r1, #25
	adds	r0, r0, r1
	str	r0, [sp, #20]                   @ 4-byte Spill
	lsrs	r0, r0, #25
	ldr	r1, [r3, #92]
	adds	r0, r1, r0
	str	r0, [sp, #32]                   @ 4-byte Spill
	lsrs	r0, r0, #25
	ldr	r1, [r3, #96]
	adds	r0, r1, r0
	str	r0, [sp, #8]                    @ 4-byte Spill
	lsrs	r0, r0, #25
	ldr	r1, [r3, #100]
	adds	r0, r1, r0
	str	r0, [sp, #28]                   @ 4-byte Spill
	lsrs	r0, r0, #25
	ldr	r1, [r3, #104]
	adds	r0, r1, r0
	str	r0, [sp, #4]                    @ 4-byte Spill
	lsrs	r0, r0, #25
	ldr	r1, [r3, #108]
	adds	r0, r1, r0
	str	r0, [sp, #24]                   @ 4-byte Spill
	lsrs	r0, r0, #25
	ldr	r4, [r3, #112]
	adds	r0, r4, r0
	str	r0, [sp, #12]                   @ 4-byte Spill
	lsrs	r1, r0, #25
	ldr	r0, [r3, #116]
	adds	r0, r0, r1
	str	r0, [r3, #116]
	ldr	r1, .LCPI1_1
	ands	r2, r1
	ldr	r6, [sp, #36]                   @ 4-byte Reload
	ands	r6, r1
	str	r6, [sp, #36]                   @ 4-byte Spill
	ldr	r4, [sp, #20]                   @ 4-byte Reload
	ands	r4, r1
	str	r4, [sp, #20]                   @ 4-byte Spill
	ldr	r4, [sp, #32]                   @ 4-byte Reload
	ands	r4, r1
	str	r4, [sp, #32]                   @ 4-byte Spill
	ldr	r4, [sp, #8]                    @ 4-byte Reload
	ands	r4, r1
	ldr	r5, [sp, #28]                   @ 4-byte Reload
	ands	r5, r1
	str	r5, [sp, #28]                   @ 4-byte Spill
	ldr	r5, [sp, #4]                    @ 4-byte Reload
	ands	r5, r1
	ldr	r1, [sp, #24]                   @ 4-byte Reload
	ldr	r6, .LCPI1_1
	ands	r1, r6
	str	r1, [sp, #24]                   @ 4-byte Spill
	str	r2, [r3, #80]
	ldr	r2, [sp, #36]                   @ 4-byte Reload
	str	r2, [r3, #84]
	ldr	r1, [sp, #20]                   @ 4-byte Reload
	str	r1, [r3, #88]
	ldr	r2, [sp, #32]                   @ 4-byte Reload
	str	r2, [r3, #92]
	str	r4, [r3, #96]
	ldr	r2, [sp, #28]                   @ 4-byte Reload
	str	r2, [r3, #100]
	str	r5, [r3, #104]
	ldr	r1, [sp, #24]                   @ 4-byte Reload
	str	r1, [r3, #108]
	ldr	r2, [sp, #12]                   @ 4-byte Reload
	ldr	r1, .LCPI1_1
	ands	r2, r1
	str	r2, [r3, #112]
	lsrs	r2, r0, #25
	ands	r0, r1
	str	r0, [r3, #116]
	ldr	r0, [r3, #120]
	adds	r2, r0, r2
	ldr	r1, [sp, #16]                   @ 4-byte Reload
	str	r2, [r3, #120]
	adds	r1, #40
	bne	.LBB1_1
@ %bb.2:
	add	r5, sp, #40
	movs	r6, #84
	ldr	r0, [sp]                        @ 4-byte Reload
	mov	r1, r5
	mov	r2, r6
	bl	__aeabi_memcpy4
	mov	r0, r5
	mov	r1, r6
	bl	__aeabi_memclr4
	@APP
	@NO_APP
	add	sp, #124
	pop	{r4, r5, r6, r7, pc}
	.p2align	2
@ %bb.3:
.LCPI1_0:
	.long	2097151                         @ 0x1fffff
.LCPI1_1:
	.long	33554431                        @ 0x1ffffff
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
	.pad	#156
	sub	sp, #156
	mov	r1, r0
	add	r0, sp, #72
	movs	r2, #84
	str	r1, [sp, #4]                    @ 4-byte Spill
	bl	__aeabi_memcpy4
	ldr	r2, .LCPI2_0
	ldr	r0, [sp, #152]
	lsrs	r1, r0, #21
	ands	r0, r2
	str	r0, [sp, #152]
	ldr	r0, [sp, #72]
	adds	r6, r0, r1
	str	r6, [sp, #72]
	movs	r0, #79
	mvns	r0, r0
	ldr	r4, .LCPI2_1
	str	r0, [sp, #8]                    @ 4-byte Spill
	mov	r1, r0
	mov	r3, r4
.LBB2_1:                                @ =>This Inner Loop Header: Depth=1
	str	r1, [sp, #36]                   @ 4-byte Spill
	add	r0, sp, #72
	adds	r0, r0, r1
	ldr	r1, [r0, #88]
	ldr	r5, [r0, #84]
	str	r6, [sp, #64]                   @ 4-byte Spill
	lsrs	r6, r6, #25
	adds	r2, r5, r6
	str	r2, [sp, #52]                   @ 4-byte Spill
	lsrs	r5, r2, #25
	adds	r1, r1, r5
	str	r1, [sp, #68]                   @ 4-byte Spill
	lsrs	r1, r1, #25
	ldr	r5, [r0, #92]
	adds	r1, r5, r1
	str	r1, [sp, #60]                   @ 4-byte Spill
	lsrs	r1, r1, #25
	ldr	r5, [r0, #96]
	adds	r1, r5, r1
	str	r1, [sp, #56]                   @ 4-byte Spill
	lsrs	r1, r1, #25
	ldr	r5, [r0, #100]
	adds	r2, r5, r1
	lsrs	r1, r2, #25
	str	r2, [sp, #32]                   @ 4-byte Spill
	ldr	r5, [r0, #104]
	adds	r1, r5, r1
	str	r1, [sp, #48]                   @ 4-byte Spill
	lsrs	r1, r1, #25
	ldr	r5, [r0, #108]
	adds	r1, r5, r1
	str	r1, [sp, #44]                   @ 4-byte Spill
	lsrs	r1, r1, #25
	ldr	r5, [r0, #112]
	adds	r1, r5, r1
	str	r1, [sp, #40]                   @ 4-byte Spill
	lsrs	r1, r1, #25
	ldr	r5, [r0, #116]
	adds	r1, r5, r1
	str	r1, [sp, #28]                   @ 4-byte Spill
	str	r1, [r0, #116]
	ldr	r1, [sp, #64]                   @ 4-byte Reload
	ands	r1, r4
	str	r1, [sp, #24]                   @ 4-byte Spill
	ldr	r1, [sp, #52]                   @ 4-byte Reload
	ands	r1, r4
	str	r1, [sp, #20]                   @ 4-byte Spill
	ldr	r1, [sp, #68]                   @ 4-byte Reload
	ands	r1, r4
	str	r1, [sp, #16]                   @ 4-byte Spill
	ldr	r1, [sp, #60]                   @ 4-byte Reload
	ands	r1, r4
	str	r1, [sp, #12]                   @ 4-byte Spill
	ldr	r5, [sp, #56]                   @ 4-byte Reload
	ands	r5, r4
	mov	r4, r2
	ldr	r1, .LCPI2_1
	ands	r4, r1
	ldr	r2, [sp, #48]                   @ 4-byte Reload
	ands	r2, r1
	ldr	r1, [sp, #44]                   @ 4-byte Reload
	ldr	r6, .LCPI2_1
	ands	r1, r6
	ldr	r6, [sp, #24]                   @ 4-byte Reload
	str	r6, [r0, #80]
	ldr	r6, [sp, #20]                   @ 4-byte Reload
	str	r6, [r0, #84]
	ldr	r6, [sp, #16]                   @ 4-byte Reload
	str	r6, [r0, #88]
	ldr	r6, [sp, #12]                   @ 4-byte Reload
	str	r6, [r0, #92]
	str	r5, [r0, #96]
	str	r4, [r0, #100]
	ldr	r4, .LCPI2_1
	str	r2, [r0, #104]
	str	r1, [r0, #108]
	ldr	r1, [sp, #40]                   @ 4-byte Reload
	ands	r1, r4
	str	r1, [r0, #112]
	ldr	r5, [sp, #28]                   @ 4-byte Reload
	lsrs	r1, r5, #25
	ands	r5, r4
	str	r5, [r0, #116]
	ldr	r2, [r0, #120]
	adds	r6, r2, r1
	ldr	r1, [sp, #36]                   @ 4-byte Reload
	str	r6, [r0, #120]
	ldr	r0, [sp, #64]                   @ 4-byte Reload
	ands	r3, r0
	ldr	r0, [sp, #52]                   @ 4-byte Reload
	ands	r3, r0
	ldr	r0, [sp, #68]                   @ 4-byte Reload
	ands	r3, r0
	ldr	r0, [sp, #60]                   @ 4-byte Reload
	ands	r3, r0
	ldr	r0, [sp, #56]                   @ 4-byte Reload
	ands	r3, r0
	ldr	r0, [sp, #32]                   @ 4-byte Reload
	ands	r3, r0
	ldr	r0, [sp, #48]                   @ 4-byte Reload
	ands	r3, r0
	ldr	r0, [sp, #44]                   @ 4-byte Reload
	ands	r3, r0
	ldr	r0, [sp, #40]                   @ 4-byte Reload
	ands	r3, r0
	ands	r3, r5
	adds	r1, #40
	bne	.LBB2_1
@ %bb.2:
	ldr	r0, .LCPI2_0
	adds	r1, r0, #1
	ldr	r0, [sp, #152]
	cmp	r0, r1
	bhs	.LBB2_5
@ %bb.3:
	ldr	r1, .LCPI2_0
	cmp	r0, r1
	bne	.LBB2_8
@ %bb.4:
	cmp	r3, r4
	bne	.LBB2_8
.LBB2_5:
	ldr	r0, [sp, #72]
	adds	r1, r0, #1
	str	r1, [sp, #72]
	ldr	r2, [sp, #8]                    @ 4-byte Reload
.LBB2_6:                                @ =>This Inner Loop Header: Depth=1
	str	r2, [sp, #8]                    @ 4-byte Spill
	add	r0, sp, #72
	adds	r0, r0, r2
	ldr	r2, [r0, #88]
	ldr	r3, [r0, #84]
	lsrs	r4, r1, #25
	adds	r3, r3, r4
	str	r3, [sp, #68]                   @ 4-byte Spill
	lsrs	r3, r3, #25
	adds	r2, r2, r3
	str	r2, [sp, #52]                   @ 4-byte Spill
	lsrs	r2, r2, #25
	ldr	r3, [r0, #92]
	adds	r2, r3, r2
	str	r2, [sp, #64]                   @ 4-byte Spill
	lsrs	r2, r2, #25
	ldr	r3, [r0, #96]
	adds	r2, r3, r2
	str	r2, [sp, #44]                   @ 4-byte Spill
	lsrs	r2, r2, #25
	ldr	r3, [r0, #100]
	adds	r2, r3, r2
	str	r2, [sp, #60]                   @ 4-byte Spill
	lsrs	r2, r2, #25
	ldr	r3, [r0, #104]
	adds	r2, r3, r2
	str	r2, [sp, #40]                   @ 4-byte Spill
	lsrs	r2, r2, #25
	ldr	r3, [r0, #108]
	adds	r2, r3, r2
	str	r2, [sp, #56]                   @ 4-byte Spill
	lsrs	r2, r2, #25
	ldr	r4, [r0, #112]
	adds	r2, r4, r2
	str	r2, [sp, #48]                   @ 4-byte Spill
	lsrs	r3, r2, #25
	ldr	r2, [r0, #116]
	adds	r2, r2, r3
	str	r2, [r0, #116]
	ldr	r6, .LCPI2_1
	ands	r1, r6
	ldr	r5, [sp, #68]                   @ 4-byte Reload
	ands	r5, r6
	str	r5, [sp, #68]                   @ 4-byte Spill
	ldr	r3, [sp, #52]                   @ 4-byte Reload
	ands	r3, r6
	str	r3, [sp, #52]                   @ 4-byte Spill
	ldr	r3, [sp, #64]                   @ 4-byte Reload
	ands	r3, r6
	str	r3, [sp, #64]                   @ 4-byte Spill
	ldr	r3, [sp, #44]                   @ 4-byte Reload
	ands	r3, r6
	ldr	r4, [sp, #60]                   @ 4-byte Reload
	ands	r4, r6
	str	r4, [sp, #60]                   @ 4-byte Spill
	ldr	r4, [sp, #40]                   @ 4-byte Reload
	ands	r4, r6
	ldr	r5, [sp, #56]                   @ 4-byte Reload
	ands	r5, r6
	str	r5, [sp, #56]                   @ 4-byte Spill
	str	r1, [r0, #80]
	ldr	r1, [sp, #68]                   @ 4-byte Reload
	str	r1, [r0, #84]
	ldr	r1, [sp, #52]                   @ 4-byte Reload
	str	r1, [r0, #88]
	ldr	r1, [sp, #64]                   @ 4-byte Reload
	str	r1, [r0, #92]
	str	r3, [r0, #96]
	ldr	r1, [sp, #60]                   @ 4-byte Reload
	str	r1, [r0, #100]
	str	r4, [r0, #104]
	ldr	r1, [sp, #56]                   @ 4-byte Reload
	str	r1, [r0, #108]
	ldr	r1, .LCPI2_1
	ldr	r3, [sp, #48]                   @ 4-byte Reload
	ands	r3, r1
	str	r3, [r0, #112]
	lsrs	r1, r2, #25
	ldr	r3, .LCPI2_1
	ands	r2, r3
	str	r2, [r0, #116]
	ldr	r2, [r0, #120]
	adds	r1, r2, r1
	ldr	r2, [sp, #8]                    @ 4-byte Reload
	str	r1, [r0, #120]
	adds	r2, #40
	bne	.LBB2_6
@ %bb.7:
	ldr	r0, [sp, #152]
	ldr	r1, .LCPI2_0
	ands	r0, r1
	str	r0, [sp, #152]
.LBB2_8:
	add	r5, sp, #72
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
	add	sp, #156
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
	.pad	#164
	sub	sp, #164
	mov	r1, r0
	add	r0, sp, #80
	movs	r2, #84
	bl	__aeabi_memcpy4
	ldr	r2, .LCPI3_0
	ldr	r0, [sp, #160]
	lsrs	r1, r0, #21
	ands	r0, r2
	str	r0, [sp, #160]
	ldr	r0, [sp, #80]
	adds	r2, r0, r1
	str	r2, [sp, #80]
	movs	r0, #79
	mvns	r1, r0
	movs	r0, #0
	ldr	r6, .LCPI3_1
.LBB3_1:                                @ =>This Inner Loop Header: Depth=1
	str	r0, [sp, #16]                   @ 4-byte Spill
	str	r1, [sp, #20]                   @ 4-byte Spill
	add	r0, sp, #80
	adds	r5, r0, r1
	ldr	r0, [r5, #88]
	ldr	r1, [r5, #84]
	str	r2, [sp, #68]                   @ 4-byte Spill
	lsrs	r2, r2, #25
	adds	r1, r1, r2
	str	r1, [sp, #76]                   @ 4-byte Spill
	lsrs	r1, r1, #25
	adds	r0, r0, r1
	str	r0, [sp, #72]                   @ 4-byte Spill
	lsrs	r0, r0, #25
	ldr	r1, [r5, #92]
	adds	r0, r1, r0
	str	r0, [sp, #64]                   @ 4-byte Spill
	lsrs	r0, r0, #25
	ldr	r1, [r5, #96]
	adds	r0, r1, r0
	str	r0, [sp, #60]                   @ 4-byte Spill
	lsrs	r0, r0, #25
	ldr	r1, [r5, #100]
	adds	r0, r1, r0
	str	r0, [sp, #56]                   @ 4-byte Spill
	lsrs	r0, r0, #25
	ldr	r1, [r5, #104]
	adds	r0, r1, r0
	str	r0, [sp, #52]                   @ 4-byte Spill
	lsrs	r0, r0, #25
	ldr	r1, [r5, #108]
	adds	r0, r1, r0
	str	r0, [sp, #48]                   @ 4-byte Spill
	lsrs	r0, r0, #25
	ldr	r1, [r5, #112]
	adds	r0, r1, r0
	str	r0, [sp, #44]                   @ 4-byte Spill
	lsrs	r0, r0, #25
	ldr	r1, [r5, #116]
	adds	r0, r1, r0
	str	r0, [sp, #4]                    @ 4-byte Spill
	str	r0, [r5, #116]
	ldr	r4, [sp, #68]                   @ 4-byte Reload
	ldr	r2, .LCPI3_1
	ands	r4, r2
	ldr	r0, [sp, #76]                   @ 4-byte Reload
	ands	r0, r2
	str	r0, [sp, #40]                   @ 4-byte Spill
	ldr	r0, [sp, #72]                   @ 4-byte Reload
	ands	r0, r2
	str	r0, [sp, #36]                   @ 4-byte Spill
	ldr	r0, [sp, #64]                   @ 4-byte Reload
	ands	r0, r2
	str	r0, [sp, #32]                   @ 4-byte Spill
	ldr	r0, [sp, #60]                   @ 4-byte Reload
	ands	r0, r2
	str	r0, [sp, #28]                   @ 4-byte Spill
	ldr	r0, [sp, #56]                   @ 4-byte Reload
	ands	r0, r2
	str	r0, [sp, #24]                   @ 4-byte Spill
	ldr	r0, [sp, #52]                   @ 4-byte Reload
	ands	r0, r2
	str	r0, [sp, #8]                    @ 4-byte Spill
	ldr	r1, [sp, #48]                   @ 4-byte Reload
	ands	r1, r2
	str	r1, [sp, #12]                   @ 4-byte Spill
	str	r4, [r5, #80]
	ldr	r3, [sp, #40]                   @ 4-byte Reload
	str	r3, [r5, #84]
	ldr	r3, [sp, #36]                   @ 4-byte Reload
	str	r3, [r5, #88]
	ldr	r3, [sp, #32]                   @ 4-byte Reload
	str	r3, [r5, #92]
	ldr	r3, [sp, #28]                   @ 4-byte Reload
	str	r3, [r5, #96]
	ldr	r3, [sp, #24]                   @ 4-byte Reload
	str	r3, [r5, #100]
	str	r0, [r5, #104]
	str	r1, [r5, #108]
	ldr	r0, [sp, #44]                   @ 4-byte Reload
	ands	r0, r2
	str	r0, [r5, #112]
	ldr	r3, [sp, #4]                    @ 4-byte Reload
	lsrs	r1, r3, #25
	ands	r3, r2
	str	r3, [r5, #116]
	ldr	r2, [r5, #120]
	adds	r2, r2, r1
	ldr	r1, [sp, #20]                   @ 4-byte Reload
	str	r2, [r5, #120]
	mov	r5, r2
	ldr	r2, [sp, #68]                   @ 4-byte Reload
	ands	r6, r2
	ldr	r2, [sp, #76]                   @ 4-byte Reload
	ands	r6, r2
	ldr	r2, [sp, #72]                   @ 4-byte Reload
	ands	r6, r2
	ldr	r2, [sp, #64]                   @ 4-byte Reload
	ands	r6, r2
	ldr	r2, [sp, #60]                   @ 4-byte Reload
	ands	r6, r2
	ldr	r2, [sp, #56]                   @ 4-byte Reload
	ands	r6, r2
	ldr	r2, [sp, #52]                   @ 4-byte Reload
	ands	r6, r2
	ldr	r2, [sp, #48]                   @ 4-byte Reload
	ands	r6, r2
	ldr	r2, [sp, #44]                   @ 4-byte Reload
	ands	r6, r2
	ands	r6, r3
	ldr	r2, [sp, #16]                   @ 4-byte Reload
	orrs	r4, r2
	ldr	r2, [sp, #40]                   @ 4-byte Reload
	orrs	r4, r2
	ldr	r2, [sp, #36]                   @ 4-byte Reload
	orrs	r4, r2
	ldr	r2, [sp, #32]                   @ 4-byte Reload
	orrs	r4, r2
	ldr	r2, [sp, #28]                   @ 4-byte Reload
	orrs	r4, r2
	ldr	r2, [sp, #24]                   @ 4-byte Reload
	orrs	r4, r2
	ldr	r2, [sp, #8]                    @ 4-byte Reload
	orrs	r4, r2
	ldr	r2, [sp, #12]                   @ 4-byte Reload
	orrs	r4, r2
	orrs	r4, r0
	orrs	r4, r3
	adds	r1, #40
	mov	r2, r5
	mov	r0, r4
	beq	.LBB3_2
	b	.LBB3_1
.LBB3_2:
	ldr	r0, [sp, #160]
	str	r0, [sp, #76]                   @ 4-byte Spill
	add	r5, sp, #80
	movs	r1, #84
	mov	r0, r5
	bl	__aeabi_memclr4
	@APP
	@NO_APP
	ldr	r0, .LCPI3_0
	ldr	r2, [sp, #76]                   @ 4-byte Reload
	eors	r0, r2
	ldr	r1, .LCPI3_1
	eors	r6, r1
	orrs	r6, r0
	rsbs	r1, r6, #0
	adcs	r1, r6
	orrs	r4, r2
	rsbs	r0, r4, #0
	adcs	r0, r4
	orrs	r0, r1
	add	sp, #164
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
	.eabi_attribute	30, 1	@ Tag_ABI_optimization_goals
