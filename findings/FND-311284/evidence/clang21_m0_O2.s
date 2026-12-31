	.syntax	unified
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
	.file	"wrap9.c"
	.text
	.globl	w1745_norm                      @ -- Begin function w1745_norm
	.p2align	2
	.type	w1745_norm,%function
	.code	16
	.thumb_func
w1745_norm:                             @ @w1745_norm
	.fnstart
@ %bb.0:
	.save	{r4, r5, r6, r7, lr}
	push	{r4, r5, r6, r7, lr}
	.pad	#68
	sub	sp, #68
	mov	r1, r0
	ldm	r0, {r0, r6}
	ldr	r2, [r1, #68]
	str	r2, [sp, #64]                   @ 4-byte Spill
	lsrs	r2, r2, #25
	movs	r7, #0
	str	r7, [sp]                        @ 4-byte Spill
	adds	r0, r2, r0
	str	r0, [sp, #28]                   @ 4-byte Spill
	adcs	r6, r7
	lsrs	r0, r6, #26
	ldr	r5, [r1, #12]
	ldr	r2, [r1, #8]
	adds	r0, r0, r2
	str	r0, [sp, #32]                   @ 4-byte Spill
	adcs	r5, r7
	mov	r2, r5
	ands	r2, r6
	lsrs	r0, r5, #26
	ldr	r4, [r1, #20]
	ldr	r3, [r1, #16]
	adds	r0, r0, r3
	str	r0, [sp, #36]                   @ 4-byte Spill
	adcs	r4, r7
	str	r4, [sp, #4]                    @ 4-byte Spill
	ands	r2, r4
	lsrs	r0, r4, #26
	ldr	r4, [r1, #28]
	ldr	r3, [r1, #24]
	adds	r0, r0, r3
	str	r0, [sp, #44]                   @ 4-byte Spill
	adcs	r4, r7
	str	r4, [sp, #8]                    @ 4-byte Spill
	ands	r2, r4
	lsrs	r0, r4, #26
	ldr	r4, [r1, #36]
	ldr	r3, [r1, #32]
	adds	r0, r0, r3
	str	r0, [sp, #48]                   @ 4-byte Spill
	adcs	r4, r7
	str	r4, [sp, #12]                   @ 4-byte Spill
	ands	r2, r4
	lsrs	r0, r4, #26
	ldr	r4, [r1, #44]
	ldr	r3, [r1, #40]
	adds	r0, r0, r3
	str	r0, [sp, #52]                   @ 4-byte Spill
	adcs	r4, r7
	str	r4, [sp, #16]                   @ 4-byte Spill
	ands	r2, r4
	lsrs	r0, r4, #26
	ldr	r4, [r1, #52]
	ldr	r3, [r1, #48]
	adds	r0, r0, r3
	str	r0, [sp, #60]                   @ 4-byte Spill
	adcs	r4, r7
	str	r4, [sp, #20]                   @ 4-byte Spill
	ands	r2, r4
	lsrs	r0, r4, #26
	ldr	r4, [r1, #60]
	ldr	r3, [r1, #56]
	adds	r0, r0, r3
	str	r0, [sp, #56]                   @ 4-byte Spill
	mov	r0, r4
	adcs	r0, r7
	ldr	r4, .LCPI0_0
	lsrs	r3, r0, #26
	str	r3, [sp, #40]                   @ 4-byte Spill
	ands	r0, r4
	str	r0, [sp, #24]                   @ 4-byte Spill
	ands	r2, r0
	eors	r2, r4
	ldr	r3, .LCPI0_1
	ldr	r0, [sp, #64]                   @ 4-byte Reload
	ands	r0, r3
	ldr	r3, [r1, #64]
	ldr	r7, [sp, #40]                   @ 4-byte Reload
	adds	r3, r7, r3
	str	r3, [sp, #40]                   @ 4-byte Spill
	ldr	r7, [sp]                        @ 4-byte Reload
	adcs	r0, r7
	str	r0, [sp, #64]                   @ 4-byte Spill
	mov	r3, r0
	ldr	r0, .LCPI0_1
	eors	r3, r0
	orrs	r3, r2
	ldr	r2, [sp, #32]                   @ 4-byte Reload
	ldr	r0, [sp, #28]                   @ 4-byte Reload
	ands	r2, r0
	ldr	r0, [sp, #36]                   @ 4-byte Reload
	ands	r2, r0
	ldr	r0, [sp, #44]                   @ 4-byte Reload
	ands	r2, r0
	ldr	r0, [sp, #48]                   @ 4-byte Reload
	ands	r2, r0
	ldr	r0, [sp, #52]                   @ 4-byte Reload
	ands	r2, r0
	ldr	r0, [sp, #60]                   @ 4-byte Reload
	ands	r2, r0
	ldr	r0, [sp, #56]                   @ 4-byte Reload
	ands	r2, r0
	mvns	r2, r2
	ldr	r0, [sp, #40]                   @ 4-byte Reload
	mvns	r0, r0
	orrs	r0, r2
	orrs	r0, r3
	rsbs	r2, r0, #0
	adcs	r2, r0
	ldr	r0, [sp, #64]                   @ 4-byte Reload
	lsrs	r0, r0, #25
	orrs	r0, r2
	ands	r6, r4
	ldr	r2, [sp, #28]                   @ 4-byte Reload
	adds	r0, r0, r2
	str	r0, [r1]
	adcs	r6, r7
	lsrs	r0, r6, #26
	ands	r6, r4
	str	r6, [r1, #4]
	ands	r5, r4
	ldr	r2, [sp, #32]                   @ 4-byte Reload
	adds	r0, r0, r2
	str	r0, [r1, #8]
	adcs	r5, r7
	lsrs	r0, r5, #26
	ands	r5, r4
	str	r5, [r1, #12]
	ldr	r2, [sp, #4]                    @ 4-byte Reload
	ands	r2, r4
	ldr	r3, [sp, #36]                   @ 4-byte Reload
	adds	r0, r0, r3
	str	r0, [r1, #16]
	adcs	r2, r7
	lsrs	r0, r2, #26
	ands	r2, r4
	str	r2, [r1, #20]
	ldr	r2, [sp, #8]                    @ 4-byte Reload
	ands	r2, r4
	ldr	r3, [sp, #44]                   @ 4-byte Reload
	adds	r0, r0, r3
	str	r0, [r1, #24]
	adcs	r2, r7
	lsrs	r0, r2, #26
	ands	r2, r4
	str	r2, [r1, #28]
	ldr	r2, [sp, #12]                   @ 4-byte Reload
	ands	r2, r4
	ldr	r3, [sp, #48]                   @ 4-byte Reload
	adds	r0, r0, r3
	str	r0, [r1, #32]
	adcs	r2, r7
	lsrs	r0, r2, #26
	ands	r2, r4
	str	r2, [r1, #36]
	ldr	r2, [sp, #16]                   @ 4-byte Reload
	ands	r2, r4
	ldr	r3, [sp, #52]                   @ 4-byte Reload
	adds	r0, r0, r3
	str	r0, [r1, #40]
	adcs	r2, r7
	lsrs	r0, r2, #26
	ands	r2, r4
	str	r2, [r1, #44]
	ldr	r2, [sp, #20]                   @ 4-byte Reload
	ands	r2, r4
	ldr	r3, [sp, #60]                   @ 4-byte Reload
	adds	r0, r0, r3
	str	r0, [r1, #48]
	adcs	r2, r7
	lsrs	r0, r2, #26
	ands	r2, r4
	str	r2, [r1, #52]
	ldr	r2, [sp, #56]                   @ 4-byte Reload
	adds	r0, r0, r2
	str	r0, [r1, #56]
	ldr	r0, [sp, #24]                   @ 4-byte Reload
	adcs	r0, r7
	ands	r4, r0
	str	r4, [r1, #60]
	lsrs	r0, r0, #26
	ldr	r2, [sp, #40]                   @ 4-byte Reload
	adds	r0, r0, r2
	str	r0, [r1, #64]
	ldr	r2, [sp, #64]                   @ 4-byte Reload
	adcs	r2, r7
	ldr	r0, .LCPI0_1
	ands	r2, r0
	str	r2, [r1, #68]
	add	sp, #68
	pop	{r4, r5, r6, r7, pc}
	.p2align	2
@ %bb.1:
.LCPI0_0:
	.long	67108863                        @ 0x3ffffff
.LCPI0_1:
	.long	33554431                        @ 0x1ffffff
.Lfunc_end0:
	.size	w1745_norm, .Lfunc_end0-w1745_norm
	.cantunwind
	.fnend
                                        @ -- End function
	.globl	w1745_norm_weak                 @ -- Begin function w1745_norm_weak
	.p2align	2
	.type	w1745_norm_weak,%function
	.code	16
	.thumb_func
w1745_norm_weak:                        @ @w1745_norm_weak
	.fnstart
@ %bb.0:
	.save	{r4, r5, r7, lr}
	push	{r4, r5, r7, lr}
	ldr	r3, [r0]
	ldr	r1, [r0, #68]
	lsrs	r4, r1, #25
	movs	r2, #0
	adds	r3, r4, r3
	str	r3, [r0]
	ldr	r4, [r0, #4]
	adcs	r4, r2
	ldr	r3, .LCPI1_0
	lsrs	r5, r4, #26
	ands	r4, r3
	str	r4, [r0, #4]
	ldr	r4, [r0, #8]
	adds	r4, r5, r4
	str	r4, [r0, #8]
	ldr	r4, [r0, #12]
	adcs	r4, r2
	lsrs	r5, r4, #26
	ands	r4, r3
	str	r4, [r0, #12]
	ldr	r4, [r0, #16]
	adds	r4, r5, r4
	str	r4, [r0, #16]
	ldr	r4, [r0, #20]
	adcs	r4, r2
	lsrs	r5, r4, #26
	ands	r4, r3
	str	r4, [r0, #20]
	ldr	r4, [r0, #24]
	adds	r4, r5, r4
	str	r4, [r0, #24]
	ldr	r4, [r0, #28]
	adcs	r4, r2
	lsrs	r5, r4, #26
	ands	r4, r3
	str	r4, [r0, #28]
	ldr	r4, [r0, #32]
	adds	r4, r5, r4
	str	r4, [r0, #32]
	ldr	r4, [r0, #36]
	adcs	r4, r2
	lsrs	r5, r4, #26
	ands	r4, r3
	str	r4, [r0, #36]
	ldr	r4, [r0, #40]
	adds	r4, r5, r4
	str	r4, [r0, #40]
	ldr	r4, [r0, #44]
	adcs	r4, r2
	lsrs	r5, r4, #26
	ands	r4, r3
	str	r4, [r0, #44]
	ldr	r4, [r0, #48]
	adds	r4, r5, r4
	str	r4, [r0, #48]
	ldr	r4, [r0, #52]
	adcs	r4, r2
	lsrs	r5, r4, #26
	ands	r4, r3
	str	r4, [r0, #52]
	ldr	r4, [r0, #56]
	adds	r4, r5, r4
	str	r4, [r0, #56]
	ldr	r4, [r0, #60]
	adcs	r4, r2
	ands	r3, r4
	str	r3, [r0, #60]
	movs	r3, #127
	lsls	r3, r3, #25
	bics	r1, r3
	lsrs	r3, r4, #26
	ldr	r4, [r0, #64]
	adds	r3, r3, r4
	str	r3, [r0, #64]
	adcs	r1, r2
	str	r1, [r0, #68]
	pop	{r4, r5, r7, pc}
	.p2align	2
@ %bb.1:
.LCPI1_0:
	.long	67108863                        @ 0x3ffffff
.Lfunc_end1:
	.size	w1745_norm_weak, .Lfunc_end1-w1745_norm_weak
	.cantunwind
	.fnend
                                        @ -- End function
	.globl	w1745_norm_var                  @ -- Begin function w1745_norm_var
	.p2align	2
	.type	w1745_norm_var,%function
	.code	16
	.thumb_func
w1745_norm_var:                         @ @w1745_norm_var
	.fnstart
@ %bb.0:
	.save	{r4, r5, r6, r7, lr}
	push	{r4, r5, r6, r7, lr}
	.pad	#108
	sub	sp, #108
	ldr	r4, [r0, #68]
	ldr	r3, .LCPI2_0
	ldm	r0!, {r1, r5}
	lsrs	r2, r4, #25
	ands	r4, r3
	mov	r3, r4
	movs	r4, #0
	subs	r0, #8
	adds	r1, r2, r1
	str	r1, [sp, #104]                  @ 4-byte Spill
	adcs	r5, r4
	str	r5, [sp, #28]                   @ 4-byte Spill
	lsrs	r1, r5, #26
	ldr	r5, [r0, #12]
	ldr	r2, [r0, #8]
	adds	r1, r1, r2
	str	r1, [sp, #92]                   @ 4-byte Spill
	adcs	r5, r4
	str	r5, [sp, #36]                   @ 4-byte Spill
	lsrs	r1, r5, #26
	ldr	r5, [r0, #20]
	ldr	r2, [r0, #16]
	adds	r1, r1, r2
	str	r1, [sp, #100]                  @ 4-byte Spill
	adcs	r5, r4
	str	r5, [sp, #24]                   @ 4-byte Spill
	lsrs	r1, r5, #26
	ldr	r5, [r0, #28]
	ldr	r2, [r0, #24]
	adds	r1, r1, r2
	str	r1, [sp, #88]                   @ 4-byte Spill
	adcs	r5, r4
	str	r5, [sp, #20]                   @ 4-byte Spill
	lsrs	r1, r5, #26
	ldr	r5, [r0, #36]
	ldr	r2, [r0, #32]
	adds	r1, r1, r2
	str	r1, [sp, #84]                   @ 4-byte Spill
	adcs	r5, r4
	str	r5, [sp, #16]                   @ 4-byte Spill
	lsrs	r1, r5, #26
	ldr	r6, [r0, #44]
	ldr	r2, [r0, #40]
	adds	r1, r1, r2
	str	r1, [sp, #80]                   @ 4-byte Spill
	adcs	r6, r4
	lsrs	r1, r6, #26
	ldr	r5, [r0, #52]
	ldr	r2, [r0, #48]
	adds	r1, r1, r2
	str	r1, [sp, #76]                   @ 4-byte Spill
	adcs	r5, r4
	lsrs	r1, r5, #26
	ldr	r7, [r0, #60]
	ldr	r2, [r0, #56]
	adds	r1, r1, r2
	str	r1, [sp, #72]                   @ 4-byte Spill
	adcs	r7, r4
	lsrs	r1, r7, #26
	ldr	r2, [r0, #64]
	adds	r1, r1, r2
	str	r1, [sp, #96]                   @ 4-byte Spill
	mov	r1, r7
	adcs	r3, r4
	str	r3, [sp, #68]                   @ 4-byte Spill
	mvns	r2, r4
	str	r2, [sp, #40]                   @ 4-byte Spill
	adds	r2, r2, #1
	ldr	r2, .LCPI2_0
	str	r4, [sp, #8]                    @ 4-byte Spill
	adcs	r2, r4
	ldr	r3, .LCPI2_1
	ldr	r7, [sp, #28]                   @ 4-byte Reload
	ands	r7, r3
	str	r7, [sp, #64]                   @ 4-byte Spill
	ldr	r4, [sp, #36]                   @ 4-byte Reload
	ands	r4, r3
	ldr	r7, [sp, #24]                   @ 4-byte Reload
	ands	r7, r3
	str	r7, [sp, #60]                   @ 4-byte Spill
	ldr	r7, [sp, #20]                   @ 4-byte Reload
	ands	r7, r3
	str	r7, [sp, #52]                   @ 4-byte Spill
	ldr	r7, [sp, #16]                   @ 4-byte Reload
	ands	r7, r3
	str	r7, [sp, #56]                   @ 4-byte Spill
	str	r6, [sp, #4]                    @ 4-byte Spill
	ands	r6, r3
	str	r6, [sp, #48]                   @ 4-byte Spill
	str	r5, [sp]                        @ 4-byte Spill
	ands	r5, r3
	str	r5, [sp, #12]                   @ 4-byte Spill
	ldr	r7, [sp, #100]                  @ 4-byte Reload
	ands	r1, r3
	str	r1, [sp, #32]                   @ 4-byte Spill
	ldr	r1, [sp, #68]                   @ 4-byte Reload
	cmp	r1, r2
	bhs	.LBB2_3
@ %bb.1:
	str	r4, [sp, #44]                   @ 4-byte Spill
	ldr	r2, [sp, #96]                   @ 4-byte Reload
	ldr	r4, [sp, #40]                   @ 4-byte Reload
	eors	r2, r4
	ldr	r4, [sp, #68]                   @ 4-byte Reload
	ldr	r7, .LCPI2_0
	eors	r4, r7
	orrs	r4, r2
	bne	.LBB2_4
@ %bb.2:
	ldr	r2, [sp, #92]                   @ 4-byte Reload
	ldr	r4, [sp, #104]                  @ 4-byte Reload
	ands	r2, r4
	ldr	r1, [sp, #100]                  @ 4-byte Reload
	mov	r7, r1
	ands	r2, r1
	ldr	r4, [sp, #88]                   @ 4-byte Reload
	ands	r2, r4
	ldr	r4, [sp, #84]                   @ 4-byte Reload
	ands	r2, r4
	ldr	r4, [sp, #80]                   @ 4-byte Reload
	ands	r2, r4
	ldr	r4, [sp, #76]                   @ 4-byte Reload
	ands	r2, r4
	ldr	r4, [sp, #72]                   @ 4-byte Reload
	ands	r2, r4
	ldr	r5, [sp, #36]                   @ 4-byte Reload
	ldr	r1, [sp, #28]                   @ 4-byte Reload
	ands	r5, r1
	ldr	r1, [sp, #24]                   @ 4-byte Reload
	ands	r5, r1
	ldr	r1, [sp, #20]                   @ 4-byte Reload
	ands	r5, r1
	ldr	r1, [sp, #16]                   @ 4-byte Reload
	ands	r5, r1
	ldr	r1, [sp, #4]                    @ 4-byte Reload
	ands	r5, r1
	ldr	r1, [sp]                        @ 4-byte Reload
	ands	r5, r1
	ldr	r1, [sp, #32]                   @ 4-byte Reload
	ands	r5, r1
	ldr	r4, [sp, #40]                   @ 4-byte Reload
	eors	r2, r4
	eors	r5, r3
	orrs	r5, r2
	ldr	r4, [sp, #44]                   @ 4-byte Reload
	bne	.LBB2_4
.LBB2_3:
	ldr	r1, [sp, #104]                  @ 4-byte Reload
	adds	r1, r1, #1
	str	r1, [sp, #104]                  @ 4-byte Spill
	ldr	r1, [sp, #64]                   @ 4-byte Reload
	ldr	r6, [sp, #8]                    @ 4-byte Reload
	adcs	r1, r6
	lsrs	r2, r1, #26
	ands	r1, r3
	str	r1, [sp, #64]                   @ 4-byte Spill
	ldr	r1, [sp, #92]                   @ 4-byte Reload
	adds	r1, r1, r2
	adcs	r4, r6
	mov	r5, r4
	ldr	r4, [sp, #40]                   @ 4-byte Reload
	ands	r1, r4
	str	r1, [sp, #92]                   @ 4-byte Spill
	lsrs	r2, r5, #26
	ands	r5, r3
	str	r5, [sp, #44]                   @ 4-byte Spill
	adds	r1, r7, r2
	ldr	r7, [sp, #60]                   @ 4-byte Reload
	adcs	r7, r6
	ands	r1, r4
	str	r1, [sp, #100]                  @ 4-byte Spill
	lsrs	r2, r7, #26
	ands	r7, r3
	str	r7, [sp, #60]                   @ 4-byte Spill
	ldr	r7, [sp, #88]                   @ 4-byte Reload
	adds	r2, r7, r2
	ldr	r7, [sp, #52]                   @ 4-byte Reload
	adcs	r7, r6
	ands	r2, r4
	str	r2, [sp, #88]                   @ 4-byte Spill
	lsrs	r2, r7, #26
	ands	r7, r3
	str	r7, [sp, #52]                   @ 4-byte Spill
	ldr	r7, [sp, #84]                   @ 4-byte Reload
	adds	r7, r7, r2
	ldr	r2, [sp, #56]                   @ 4-byte Reload
	adcs	r2, r6
	ands	r7, r4
	str	r7, [sp, #84]                   @ 4-byte Spill
	lsrs	r7, r2, #26
	ands	r2, r3
	str	r2, [sp, #56]                   @ 4-byte Spill
	ldr	r2, [sp, #32]                   @ 4-byte Reload
	ldr	r5, [sp, #80]                   @ 4-byte Reload
	adds	r5, r5, r7
	ldr	r7, [sp, #48]                   @ 4-byte Reload
	adcs	r7, r6
	ands	r5, r4
	str	r5, [sp, #80]                   @ 4-byte Spill
	lsrs	r1, r7, #26
	ands	r7, r3
	str	r7, [sp, #48]                   @ 4-byte Spill
	ldr	r7, [sp, #76]                   @ 4-byte Reload
	adds	r7, r7, r1
	ldr	r5, [sp, #12]                   @ 4-byte Reload
	adcs	r5, r6
	ands	r7, r4
	str	r7, [sp, #76]                   @ 4-byte Spill
	lsrs	r1, r5, #26
	ands	r5, r3
	ldr	r7, [sp, #72]                   @ 4-byte Reload
	adds	r7, r7, r1
	adcs	r2, r6
	ands	r7, r4
	str	r7, [sp, #72]                   @ 4-byte Spill
	ands	r3, r2
	lsrs	r2, r2, #26
	ldr	r7, [sp, #96]                   @ 4-byte Reload
	adds	r7, r2, r7
	ldr	r1, [sp, #68]                   @ 4-byte Reload
	adcs	r1, r6
	ands	r7, r4
	str	r7, [sp, #96]                   @ 4-byte Spill
	ldr	r2, .LCPI2_0
	ands	r1, r2
	mov	r2, r1
	ldr	r1, [sp, #104]                  @ 4-byte Reload
	ands	r1, r4
	str	r1, [sp, #104]                  @ 4-byte Spill
	ldr	r4, [sp, #64]                   @ 4-byte Reload
	ldr	r1, [sp, #84]                   @ 4-byte Reload
	ldr	r7, [sp, #80]                   @ 4-byte Reload
	b	.LBB2_5
.LBB2_4:
	ldr	r3, [sp, #32]                   @ 4-byte Reload
	ldr	r2, [sp, #68]                   @ 4-byte Reload
	ldr	r1, [sp, #84]                   @ 4-byte Reload
	ldr	r7, [sp, #80]                   @ 4-byte Reload
	ldr	r4, [sp, #64]                   @ 4-byte Reload
	ldr	r5, [sp, #12]                   @ 4-byte Reload
.LBB2_5:
	ldr	r6, [sp, #96]                   @ 4-byte Reload
	str	r6, [r0, #64]
	str	r2, [r0, #68]
	str	r1, [r0, #32]
	ldr	r1, [sp, #56]                   @ 4-byte Reload
	str	r1, [r0, #36]
	str	r7, [r0, #40]
	ldr	r1, [sp, #48]                   @ 4-byte Reload
	str	r1, [r0, #44]
	ldr	r1, [sp, #76]                   @ 4-byte Reload
	str	r1, [r0, #48]
	str	r5, [r0, #52]
	ldr	r1, [sp, #72]                   @ 4-byte Reload
	str	r1, [r0, #56]
	str	r3, [r0, #60]
	ldr	r1, [sp, #104]                  @ 4-byte Reload
	stm	r0!, {r1, r4}
	ldr	r1, [sp, #92]                   @ 4-byte Reload
	str	r1, [r0]
	ldr	r1, [sp, #44]                   @ 4-byte Reload
	str	r1, [r0, #4]
	ldr	r1, [sp, #100]                  @ 4-byte Reload
	str	r1, [r0, #8]
	ldr	r1, [sp, #60]                   @ 4-byte Reload
	str	r1, [r0, #12]
	ldr	r1, [sp, #88]                   @ 4-byte Reload
	str	r1, [r0, #16]
	ldr	r1, [sp, #52]                   @ 4-byte Reload
	str	r1, [r0, #20]
	add	sp, #108
	pop	{r4, r5, r6, r7, pc}
	.p2align	2
@ %bb.6:
.LCPI2_0:
	.long	33554431                        @ 0x1ffffff
.LCPI2_1:
	.long	67108863                        @ 0x3ffffff
.Lfunc_end2:
	.size	w1745_norm_var, .Lfunc_end2-w1745_norm_var
	.cantunwind
	.fnend
                                        @ -- End function
	.globl	w1745_ntz                       @ -- Begin function w1745_ntz
	.p2align	2
	.type	w1745_ntz,%function
	.code	16
	.thumb_func
w1745_ntz:                              @ @w1745_ntz
	.fnstart
@ %bb.0:
	.save	{r4, r5, r6, r7, lr}
	push	{r4, r5, r6, r7, lr}
	.pad	#56
	sub	sp, #56
	ldr	r3, [r0, #68]
	ldr	r1, .LCPI3_0
	ldm	r0!, {r2, r5}
	lsrs	r4, r3, #25
	ands	r3, r1
	movs	r1, #0
	subs	r0, #8
	adds	r2, r4, r2
	adcs	r5, r1
	str	r5, [sp, #36]                   @ 4-byte Spill
	lsrs	r4, r5, #26
	ldr	r6, [r0, #12]
	ldr	r5, [r0, #8]
	adds	r4, r4, r5
	str	r4, [sp, #48]                   @ 4-byte Spill
	adcs	r6, r1
	lsrs	r4, r6, #26
	ldr	r7, [r0, #20]
	ldr	r5, [r0, #16]
	adds	r4, r4, r5
	str	r4, [sp, #52]                   @ 4-byte Spill
	adcs	r7, r1
	str	r7, [sp, #16]                   @ 4-byte Spill
	lsrs	r4, r7, #26
	ldr	r7, [r0, #28]
	ldr	r5, [r0, #24]
	adds	r4, r4, r5
	str	r4, [sp, #40]                   @ 4-byte Spill
	adcs	r7, r1
	str	r7, [sp, #12]                   @ 4-byte Spill
	lsrs	r4, r7, #26
	ldr	r7, [r0, #36]
	ldr	r5, [r0, #32]
	adds	r4, r4, r5
	str	r4, [sp, #44]                   @ 4-byte Spill
	adcs	r7, r1
	str	r7, [sp, #8]                    @ 4-byte Spill
	lsrs	r4, r7, #26
	ldr	r7, [r0, #44]
	ldr	r5, [r0, #40]
	adds	r4, r4, r5
	str	r4, [sp, #28]                   @ 4-byte Spill
	adcs	r7, r1
	str	r7, [sp, #4]                    @ 4-byte Spill
	lsrs	r4, r7, #26
	ldr	r7, [r0, #52]
	ldr	r5, [r0, #48]
	adds	r4, r4, r5
	str	r4, [sp, #32]                   @ 4-byte Spill
	adcs	r7, r1
	str	r7, [sp]                        @ 4-byte Spill
	lsrs	r4, r7, #26
	ldr	r5, [r0, #60]
	ldr	r7, [r0, #56]
	adds	r4, r4, r7
	str	r4, [sp, #20]                   @ 4-byte Spill
	adcs	r5, r1
	lsrs	r4, r5, #26
	ldr	r0, [r0, #64]
	adds	r0, r4, r0
	str	r0, [sp, #24]                   @ 4-byte Spill
	adcs	r3, r1
	mov	r1, r6
	ldr	r0, [sp, #36]                   @ 4-byte Reload
	orrs	r1, r0
	ldr	r0, [sp, #16]                   @ 4-byte Reload
	orrs	r1, r0
	ldr	r0, [sp, #12]                   @ 4-byte Reload
	orrs	r1, r0
	ldr	r0, [sp, #8]                    @ 4-byte Reload
	orrs	r1, r0
	ldr	r0, [sp, #4]                    @ 4-byte Reload
	orrs	r1, r0
	ldr	r0, [sp]                        @ 4-byte Reload
	orrs	r1, r0
	orrs	r1, r5
	ldr	r4, .LCPI3_1
	ands	r1, r4
	orrs	r1, r3
	ldr	r0, [sp, #48]                   @ 4-byte Reload
	orrs	r0, r2
	ldr	r7, [sp, #52]                   @ 4-byte Reload
	orrs	r0, r7
	ldr	r7, [sp, #40]                   @ 4-byte Reload
	orrs	r0, r7
	ldr	r7, [sp, #44]                   @ 4-byte Reload
	orrs	r0, r7
	ldr	r7, [sp, #28]                   @ 4-byte Reload
	orrs	r0, r7
	ldr	r7, [sp, #32]                   @ 4-byte Reload
	orrs	r0, r7
	ldr	r7, [sp, #20]                   @ 4-byte Reload
	orrs	r0, r7
	ldr	r7, [sp, #24]                   @ 4-byte Reload
	orrs	r0, r7
	orrs	r0, r1
	rsbs	r1, r0, #0
	adcs	r1, r0
	ldr	r0, [sp, #36]                   @ 4-byte Reload
	ands	r6, r0
	ldr	r0, [sp, #16]                   @ 4-byte Reload
	ands	r6, r0
	ldr	r0, [sp, #12]                   @ 4-byte Reload
	ands	r6, r0
	ldr	r0, [sp, #8]                    @ 4-byte Reload
	ands	r6, r0
	ldr	r0, [sp, #4]                    @ 4-byte Reload
	ands	r6, r0
	ldr	r0, [sp]                        @ 4-byte Reload
	ands	r6, r0
	ands	r6, r5
	bics	r4, r6
	ldr	r0, .LCPI3_0
	eors	r3, r0
	orrs	r3, r4
	ldr	r0, [sp, #48]                   @ 4-byte Reload
	ands	r2, r0
	ldr	r0, [sp, #52]                   @ 4-byte Reload
	ands	r2, r0
	ldr	r0, [sp, #40]                   @ 4-byte Reload
	ands	r2, r0
	ldr	r0, [sp, #44]                   @ 4-byte Reload
	ands	r2, r0
	ldr	r0, [sp, #28]                   @ 4-byte Reload
	ands	r2, r0
	ldr	r0, [sp, #32]                   @ 4-byte Reload
	ands	r2, r0
	ldr	r0, [sp, #20]                   @ 4-byte Reload
	ands	r2, r0
	mvns	r0, r2
	ldr	r2, [sp, #24]                   @ 4-byte Reload
	mvns	r2, r2
	orrs	r2, r0
	orrs	r2, r3
	rsbs	r0, r2, #0
	adcs	r0, r2
	orrs	r0, r1
	add	sp, #56
	pop	{r4, r5, r6, r7, pc}
	.p2align	2
@ %bb.1:
.LCPI3_0:
	.long	33554431                        @ 0x1ffffff
.LCPI3_1:
	.long	67108863                        @ 0x3ffffff
.Lfunc_end3:
	.size	w1745_ntz, .Lfunc_end3-w1745_ntz
	.cantunwind
	.fnend
                                        @ -- End function
	.globl	w1745_ntzv                      @ -- Begin function w1745_ntzv
	.p2align	2
	.type	w1745_ntzv,%function
	.code	16
	.thumb_func
w1745_ntzv:                             @ @w1745_ntzv
	.fnstart
@ %bb.0:
	.save	{r4, r5, r6, r7, lr}
	push	{r4, r5, r6, r7, lr}
	.pad	#56
	sub	sp, #56
	ldm	r0!, {r3, r7}
	ldr	r2, [r0, #60]
	lsrs	r4, r2, #25
	movs	r1, #0
	subs	r0, #8
	adds	r3, r4, r3
	adcs	r7, r1
	adds	r4, r3, #1
	mov	r5, r7
	adcs	r5, r1
	movs	r6, #63
	lsls	r6, r6, #26
	bics	r5, r6
	movs	r6, #1
	subs	r4, r6, r4
	mov	r4, r1
	sbcs	r4, r5
	bhs	.LBB4_1
	b	.LBB4_2
.LBB4_1:
	ldr	r1, [r0, #64]
	str	r1, [sp, #16]                   @ 4-byte Spill
	ldr	r1, .LCPI4_0
	ands	r2, r1
	ldr	r6, [r0, #12]
	ldr	r1, [r0, #8]
	lsrs	r4, r7, #26
	str	r7, [sp, #28]                   @ 4-byte Spill
	movs	r7, #0
	adds	r1, r1, r4
	str	r1, [sp, #48]                   @ 4-byte Spill
	adcs	r6, r7
	lsrs	r1, r6, #26
	ldr	r5, [r0, #20]
	ldr	r4, [r0, #16]
	adds	r1, r1, r4
	str	r1, [sp, #44]                   @ 4-byte Spill
	adcs	r5, r7
	str	r5, [sp, #12]                   @ 4-byte Spill
	lsrs	r1, r5, #26
	ldr	r5, [r0, #28]
	ldr	r4, [r0, #24]
	adds	r1, r1, r4
	str	r1, [sp, #40]                   @ 4-byte Spill
	adcs	r5, r7
	str	r5, [sp, #8]                    @ 4-byte Spill
	lsrs	r1, r5, #26
	ldr	r5, [r0, #36]
	ldr	r4, [r0, #32]
	adds	r1, r1, r4
	str	r1, [sp, #36]                   @ 4-byte Spill
	adcs	r5, r7
	str	r5, [sp, #4]                    @ 4-byte Spill
	lsrs	r1, r5, #26
	ldr	r5, [r0, #44]
	ldr	r4, [r0, #40]
	adds	r1, r1, r4
	str	r1, [sp, #32]                   @ 4-byte Spill
	adcs	r5, r7
	str	r5, [sp]                        @ 4-byte Spill
	lsrs	r4, r5, #26
	ldr	r1, [r0, #52]
	str	r1, [sp, #52]                   @ 4-byte Spill
	ldr	r5, [r0, #48]
	adds	r1, r4, r5
	str	r1, [sp, #24]                   @ 4-byte Spill
	ldr	r1, [sp, #52]                   @ 4-byte Reload
	adcs	r1, r7
	lsrs	r5, r1, #26
	str	r1, [sp, #52]                   @ 4-byte Spill
	ldr	r4, [r0, #60]
	ldr	r0, [r0, #56]
	adds	r0, r5, r0
	str	r0, [sp, #20]                   @ 4-byte Spill
	adcs	r4, r7
	lsrs	r0, r4, #26
	ldr	r5, [sp, #16]                   @ 4-byte Reload
	adds	r0, r0, r5
	str	r0, [sp, #16]                   @ 4-byte Spill
	adcs	r2, r7
	mov	r7, r6
	ldr	r0, [sp, #28]                   @ 4-byte Reload
	orrs	r7, r0
	ldr	r0, [sp, #12]                   @ 4-byte Reload
	orrs	r7, r0
	ldr	r0, [sp, #8]                    @ 4-byte Reload
	orrs	r7, r0
	ldr	r0, [sp, #4]                    @ 4-byte Reload
	orrs	r7, r0
	ldr	r0, [sp]                        @ 4-byte Reload
	orrs	r7, r0
	orrs	r7, r1
	orrs	r7, r4
	ldr	r0, .LCPI4_1
	ands	r7, r0
	orrs	r7, r2
	ldr	r5, [sp, #48]                   @ 4-byte Reload
	orrs	r5, r3
	ldr	r1, [sp, #44]                   @ 4-byte Reload
	orrs	r5, r1
	ldr	r1, [sp, #40]                   @ 4-byte Reload
	orrs	r5, r1
	ldr	r1, [sp, #36]                   @ 4-byte Reload
	orrs	r5, r1
	ldr	r1, [sp, #32]                   @ 4-byte Reload
	orrs	r5, r1
	ldr	r1, [sp, #24]                   @ 4-byte Reload
	orrs	r5, r1
	ldr	r1, [sp, #20]                   @ 4-byte Reload
	orrs	r5, r1
	ldr	r1, [sp, #16]                   @ 4-byte Reload
	orrs	r5, r1
	orrs	r5, r7
	rsbs	r7, r5, #0
	adcs	r7, r5
	ldr	r1, [sp, #28]                   @ 4-byte Reload
	ands	r6, r1
	ldr	r1, [sp, #12]                   @ 4-byte Reload
	ands	r6, r1
	ldr	r1, [sp, #8]                    @ 4-byte Reload
	ands	r6, r1
	ldr	r1, [sp, #4]                    @ 4-byte Reload
	ands	r6, r1
	ldr	r1, [sp]                        @ 4-byte Reload
	ands	r6, r1
	ldr	r1, [sp, #52]                   @ 4-byte Reload
	ands	r6, r1
	ands	r6, r4
	bics	r0, r6
	ldr	r1, .LCPI4_0
	eors	r2, r1
	orrs	r2, r0
	ldr	r0, [sp, #48]                   @ 4-byte Reload
	ands	r3, r0
	ldr	r0, [sp, #44]                   @ 4-byte Reload
	ands	r3, r0
	ldr	r0, [sp, #40]                   @ 4-byte Reload
	ands	r3, r0
	ldr	r0, [sp, #36]                   @ 4-byte Reload
	ands	r3, r0
	ldr	r0, [sp, #32]                   @ 4-byte Reload
	ands	r3, r0
	ldr	r0, [sp, #24]                   @ 4-byte Reload
	ands	r3, r0
	ldr	r0, [sp, #20]                   @ 4-byte Reload
	ands	r3, r0
	mvns	r0, r3
	ldr	r1, [sp, #16]                   @ 4-byte Reload
	mvns	r3, r1
	orrs	r3, r0
	orrs	r3, r2
	rsbs	r1, r3, #0
	adcs	r1, r3
	orrs	r1, r7
.LBB4_2:
	mov	r0, r1
	add	sp, #56
	pop	{r4, r5, r6, r7, pc}
	.p2align	2
@ %bb.3:
.LCPI4_0:
	.long	33554431                        @ 0x1ffffff
.LCPI4_1:
	.long	67108863                        @ 0x3ffffff
.Lfunc_end4:
	.size	w1745_ntzv, .Lfunc_end4-w1745_ntzv
	.cantunwind
	.fnend
                                        @ -- End function
	.globl	w1745_sbm                       @ -- Begin function w1745_sbm
	.p2align	2
	.type	w1745_sbm,%function
	.code	16
	.thumb_func
w1745_sbm:                              @ @w1745_sbm
	.fnstart
@ %bb.0:
	.save	{r4, r5, r6, r7, lr}
	push	{r4, r5, r6, r7, lr}
	.pad	#124
	sub	sp, #124
	str	r1, [sp, #44]                   @ 4-byte Spill
	str	r0, [sp, #40]                   @ 4-byte Spill
	movs	r2, #0
	add	r3, sp, #48
.LBB5_1:                                @ =>This Inner Loop Header: Depth=1
	ldr	r0, [sp, #44]                   @ 4-byte Reload
	adds	r4, r0, r2
	movs	r5, #58
	ldrb	r5, [r4, r5]
	lsls	r5, r5, #24
	movs	r6, #59
	ldrb	r6, [r4, r6]
	lsls	r6, r6, #16
	adds	r5, r6, r5
	movs	r6, #60
	ldrb	r6, [r4, r6]
	lsls	r6, r6, #8
	adds	r5, r5, r6
	movs	r6, #61
	ldrb	r6, [r4, r6]
	adds	r5, r5, r6
	str	r5, [r3, #4]
	movs	r5, #63
	ldrb	r5, [r4, r5]
	lsls	r5, r5, #16
	movs	r6, #62
	ldrb	r6, [r4, r6]
	lsls	r6, r6, #24
	adds	r5, r6, r5
	movs	r6, #64
	ldrb	r6, [r4, r6]
	lsls	r6, r6, #8
	adds	r5, r5, r6
	movs	r6, #65
	ldrb	r6, [r4, r6]
	adds	r5, r5, r6
	str	r5, [r3]
	movs	r5, #50
	ldrb	r5, [r4, r5]
	lsls	r5, r5, #24
	movs	r6, #51
	ldrb	r6, [r4, r6]
	lsls	r6, r6, #16
	adds	r5, r6, r5
	movs	r6, #52
	ldrb	r6, [r4, r6]
	lsls	r6, r6, #8
	adds	r5, r5, r6
	movs	r6, #53
	ldrb	r6, [r4, r6]
	adds	r5, r5, r6
	movs	r6, #57
	ldrb	r1, [r4, r6]
	movs	r7, #56
	ldrb	r7, [r4, r7]
	movs	r6, #54
	ldrb	r6, [r4, r6]
	movs	r0, #55
	ldrb	r0, [r4, r0]
	str	r5, [r3, #12]
	lsls	r0, r0, #16
	lsls	r4, r6, #24
	adds	r0, r4, r0
	lsls	r4, r7, #8
	adds	r0, r0, r4
	adds	r0, r0, r1
	str	r0, [r3, #8]
	adds	r3, #16
	subs	r2, #16
	mov	r0, r2
	adds	r0, #64
	bne	.LBB5_1
@ %bb.2:
	ldr	r2, [sp, #52]
	lsrs	r0, r2, #26
	ldr	r5, [sp, #56]
	lsls	r1, r5, #6
	adds	r0, r1, r0
	ldr	r3, [sp, #44]                   @ 4-byte Reload
	ldrb	r1, [r3, #1]
	str	r1, [sp, #36]                   @ 4-byte Spill
	ldrb	r1, [r3]
	str	r1, [sp, #44]                   @ 4-byte Spill
	ldr	r4, [sp, #40]                   @ 4-byte Reload
	str	r0, [r4, #8]
	ldr	r0, [sp, #60]
	str	r0, [sp, #8]                    @ 4-byte Spill
	lsrs	r0, r0, #20
	ldr	r1, [sp, #64]
	str	r1, [sp, #28]                   @ 4-byte Spill
	lsls	r1, r1, #12
	adds	r0, r1, r0
	str	r0, [r4, #16]
	ldr	r0, [sp, #68]
	str	r0, [sp, #16]                   @ 4-byte Spill
	lsrs	r0, r0, #14
	ldr	r1, [sp, #72]
	str	r1, [sp, #24]                   @ 4-byte Spill
	lsls	r1, r1, #18
	adds	r0, r1, r0
	str	r0, [r4, #24]
	ldr	r0, [sp, #76]
	str	r0, [sp, #12]                   @ 4-byte Spill
	lsrs	r0, r0, #8
	ldr	r1, [sp, #80]
	str	r1, [sp, #20]                   @ 4-byte Spill
	lsls	r1, r1, #24
	adds	r0, r1, r0
	str	r0, [r4, #32]
	ldr	r0, [sp, #88]
	lsls	r1, r0, #4
	lsrs	r1, r1, #6
	str	r1, [r4, #44]
	ldr	r1, [sp, #84]
	str	r1, [sp, #4]                    @ 4-byte Spill
	lsrs	r1, r1, #2
	lsls	r3, r0, #30
	adds	r1, r3, r1
	str	r1, [r4, #40]
	lsrs	r0, r0, #28
	ldr	r7, [sp, #92]
	lsls	r1, r7, #4
	adds	r0, r1, r0
	str	r0, [r4, #48]
	ldr	r0, [sp, #108]
	str	r0, [sp, #32]                   @ 4-byte Spill
	lsls	r0, r0, #16
	ldr	r1, [sp, #104]
	str	r1, [sp]                        @ 4-byte Spill
	lsrs	r1, r1, #16
	adds	r0, r1, r0
	str	r0, [r4, #64]
	ldr	r1, [sp, #96]
	lsrs	r0, r1, #22
	ldr	r3, [sp, #100]
	lsls	r6, r3, #10
	adds	r0, r6, r0
	str	r0, [r4, #56]
	lsrs	r0, r5, #26
	ldr	r5, [sp, #8]                    @ 4-byte Reload
	lsls	r6, r5, #6
	adds	r0, r6, r0
	ldr	r6, .LCPI5_0
	ands	r0, r6
	str	r0, [r4, #12]
	ldr	r0, [sp, #28]                   @ 4-byte Reload
	lsrs	r0, r0, #20
	ldr	r5, [sp, #16]                   @ 4-byte Reload
	lsls	r5, r5, #12
	adds	r0, r5, r0
	ands	r0, r6
	str	r0, [r4, #20]
	ldr	r0, [sp, #24]                   @ 4-byte Reload
	lsrs	r0, r0, #14
	ldr	r5, [sp, #12]                   @ 4-byte Reload
	lsls	r5, r5, #18
	adds	r0, r5, r0
	ands	r0, r6
	str	r0, [r4, #28]
	ldr	r0, [sp, #20]                   @ 4-byte Reload
	lsrs	r0, r0, #8
	ldr	r5, [sp, #4]                    @ 4-byte Reload
	lsls	r5, r5, #24
	adds	r0, r5, r0
	ands	r0, r6
	str	r0, [r4, #36]
	lsrs	r0, r7, #28
	lsls	r1, r1, #4
	adds	r0, r1, r0
	ands	r0, r6
	str	r0, [r4, #52]
	lsrs	r0, r3, #22
	ldr	r1, [sp]                        @ 4-byte Reload
	lsls	r1, r1, #10
	adds	r0, r1, r0
	ands	r0, r6
	str	r0, [r4, #60]
	ands	r2, r6
	ldr	r5, [sp, #44]                   @ 4-byte Reload
	lsrs	r0, r5, #1
	movs	r1, #0
	ldr	r3, [sp, #48]
	adds	r0, r3, r0
	str	r0, [r4]
	adcs	r2, r1
	str	r2, [r4, #4]
	lsls	r0, r5, #8
	ldr	r2, [sp, #36]                   @ 4-byte Reload
	adds	r0, r0, r2
	str	r0, [sp, #112]
	lsls	r0, r0, #23
	lsrs	r0, r0, #7
	ldr	r2, [sp, #32]                   @ 4-byte Reload
	lsrs	r2, r2, #16
	adds	r0, r2, r0
	str	r0, [r4, #68]
	str	r1, [sp, #116]
	add	r4, sp, #48
	movs	r2, #72
	mov	r0, r4
	bl	memset
	@APP
	@NO_APP
	add	sp, #124
	pop	{r4, r5, r6, r7, pc}
	.p2align	2
@ %bb.3:
.LCPI5_0:
	.long	67108863                        @ 0x3ffffff
.Lfunc_end5:
	.size	w1745_sbm, .Lfunc_end5-w1745_sbm
	.cantunwind
	.fnend
                                        @ -- End function
	.globl	w1745_sbl                       @ -- Begin function w1745_sbl
	.p2align	2
	.type	w1745_sbl,%function
	.code	16
	.thumb_func
w1745_sbl:                              @ @w1745_sbl
	.fnstart
@ %bb.0:
	.save	{r4, r5, r6, r7, lr}
	push	{r4, r5, r6, r7, lr}
	.pad	#172
	sub	sp, #172
	str	r1, [sp, #92]                   @ 4-byte Spill
	str	r0, [sp, #88]                   @ 4-byte Spill
	movs	r2, #0
	add	r3, sp, #96
.LBB6_1:                                @ =>This Inner Loop Header: Depth=1
	ldr	r0, [sp, #92]                   @ 4-byte Reload
	adds	r4, r0, r2
	movs	r5, #58
	ldrb	r5, [r4, r5]
	lsls	r5, r5, #24
	movs	r6, #59
	ldrb	r6, [r4, r6]
	lsls	r6, r6, #16
	adds	r5, r6, r5
	movs	r6, #60
	ldrb	r6, [r4, r6]
	lsls	r6, r6, #8
	adds	r5, r5, r6
	movs	r6, #61
	ldrb	r6, [r4, r6]
	adds	r5, r5, r6
	str	r5, [r3, #4]
	movs	r5, #63
	ldrb	r5, [r4, r5]
	lsls	r5, r5, #16
	movs	r6, #62
	ldrb	r6, [r4, r6]
	lsls	r6, r6, #24
	adds	r5, r6, r5
	movs	r6, #64
	ldrb	r6, [r4, r6]
	lsls	r6, r6, #8
	adds	r5, r5, r6
	movs	r6, #65
	ldrb	r6, [r4, r6]
	adds	r5, r5, r6
	str	r5, [r3]
	movs	r5, #50
	ldrb	r5, [r4, r5]
	lsls	r5, r5, #24
	movs	r6, #51
	ldrb	r6, [r4, r6]
	lsls	r6, r6, #16
	adds	r5, r6, r5
	movs	r6, #52
	ldrb	r6, [r4, r6]
	lsls	r6, r6, #8
	adds	r5, r5, r6
	movs	r6, #53
	ldrb	r6, [r4, r6]
	adds	r5, r5, r6
	movs	r6, #57
	ldrb	r1, [r4, r6]
	movs	r7, #56
	ldrb	r7, [r4, r7]
	movs	r6, #54
	ldrb	r6, [r4, r6]
	movs	r0, #55
	ldrb	r0, [r4, r0]
	str	r5, [r3, #12]
	lsls	r0, r0, #16
	lsls	r4, r6, #24
	adds	r0, r4, r0
	lsls	r4, r7, #8
	adds	r0, r0, r4
	adds	r0, r0, r1
	str	r0, [r3, #8]
	adds	r3, #16
	subs	r2, #16
	mov	r0, r2
	adds	r0, #64
	bne	.LBB6_1
@ %bb.2:
	ldr	r5, .LCPI6_0
	ldr	r2, [sp, #100]
	str	r2, [sp, #68]                   @ 4-byte Spill
	mov	r0, r2
	ands	r0, r5
	ldr	r3, [sp, #92]                   @ 4-byte Reload
	ldrb	r1, [r3, #1]
	str	r1, [sp, #52]                   @ 4-byte Spill
	ldrb	r1, [r3]
	str	r1, [sp, #92]                   @ 4-byte Spill
	ldr	r3, [sp, #88]                   @ 4-byte Reload
	str	r0, [r3, #4]
	ldr	r0, [sp, #96]
	str	r0, [sp, #84]                   @ 4-byte Spill
	str	r0, [r3]
	lsrs	r0, r2, #26
	ldr	r1, [sp, #104]
	str	r1, [sp, #24]                   @ 4-byte Spill
	lsls	r1, r1, #6
	adds	r7, r1, r0
	str	r7, [r3, #8]
	ldr	r4, [sp, #108]
	lsrs	r0, r4, #20
	ldr	r1, [sp, #112]
	str	r1, [sp, #36]                   @ 4-byte Spill
	lsls	r1, r1, #12
	adds	r0, r1, r0
	str	r0, [sp, #80]                   @ 4-byte Spill
	str	r0, [r3, #16]
	ldr	r0, [sp, #116]
	str	r0, [sp, #20]                   @ 4-byte Spill
	lsrs	r0, r0, #14
	ldr	r1, [sp, #120]
	str	r1, [sp, #32]                   @ 4-byte Spill
	lsls	r1, r1, #18
	adds	r0, r1, r0
	str	r0, [sp, #76]                   @ 4-byte Spill
	str	r0, [r3, #24]
	ldr	r0, [sp, #124]
	str	r0, [sp, #16]                   @ 4-byte Spill
	lsrs	r0, r0, #8
	ldr	r1, [sp, #128]
	str	r1, [sp, #28]                   @ 4-byte Spill
	lsls	r1, r1, #24
	adds	r0, r1, r0
	str	r0, [sp, #72]                   @ 4-byte Spill
	str	r0, [r3, #32]
	ldr	r0, [sp, #136]
	lsrs	r1, r0, #2
	str	r1, [sp, #44]                   @ 4-byte Spill
	ands	r1, r5
	str	r1, [r3, #44]
	ldr	r1, [sp, #132]
	str	r1, [sp, #12]                   @ 4-byte Spill
	lsrs	r1, r1, #2
	lsls	r2, r0, #30
	adds	r1, r2, r1
	str	r1, [sp, #64]                   @ 4-byte Spill
	str	r1, [r3, #40]
	lsrs	r0, r0, #28
	ldr	r1, [sp, #140]
	str	r1, [sp, #4]                    @ 4-byte Spill
	lsls	r1, r1, #4
	adds	r0, r1, r0
	str	r0, [sp, #60]                   @ 4-byte Spill
	str	r0, [r3, #48]
	ldr	r0, [sp, #156]
	str	r0, [sp, #40]                   @ 4-byte Spill
	lsls	r0, r0, #16
	ldr	r1, [sp, #152]
	str	r1, [sp, #8]                    @ 4-byte Spill
	lsrs	r1, r1, #16
	adds	r0, r1, r0
	str	r0, [sp, #56]                   @ 4-byte Spill
	str	r0, [r3, #64]
	ldr	r2, [sp, #144]
	lsrs	r0, r2, #22
	ldr	r5, [sp, #148]
	lsls	r6, r5, #10
	adds	r0, r6, r0
	str	r0, [sp, #48]                   @ 4-byte Spill
	str	r0, [r3, #56]
	ldr	r0, [sp, #24]                   @ 4-byte Reload
	lsrs	r0, r0, #26
	lsls	r6, r4, #6
	adds	r6, r6, r0
	mov	r0, r6
	ldr	r1, .LCPI6_0
	ands	r0, r1
	str	r0, [r3, #12]
	ldr	r0, [sp, #36]                   @ 4-byte Reload
	lsrs	r0, r0, #20
	ldr	r4, [sp, #20]                   @ 4-byte Reload
	lsls	r4, r4, #12
	adds	r0, r4, r0
	str	r0, [sp, #36]                   @ 4-byte Spill
	ands	r0, r1
	str	r0, [r3, #20]
	ldr	r0, [sp, #32]                   @ 4-byte Reload
	lsrs	r0, r0, #14
	ldr	r4, [sp, #16]                   @ 4-byte Reload
	lsls	r4, r4, #18
	adds	r0, r4, r0
	str	r0, [sp, #32]                   @ 4-byte Spill
	ands	r0, r1
	str	r0, [r3, #28]
	ldr	r0, [sp, #28]                   @ 4-byte Reload
	lsrs	r0, r0, #8
	ldr	r1, [sp, #12]                   @ 4-byte Reload
	lsls	r4, r1, #24
	adds	r0, r4, r0
	str	r0, [sp, #28]                   @ 4-byte Spill
	ldr	r4, .LCPI6_0
	ands	r0, r4
	str	r0, [r3, #36]
	ldr	r0, [sp, #4]                    @ 4-byte Reload
	lsrs	r0, r0, #28
	lsls	r1, r2, #4
	adds	r0, r1, r0
	str	r0, [sp, #24]                   @ 4-byte Spill
	ands	r0, r4
	mov	r2, r4
	str	r0, [r3, #52]
	lsrs	r0, r5, #22
	ldr	r1, [sp, #8]                    @ 4-byte Reload
	lsls	r1, r1, #10
	adds	r4, r1, r0
	ands	r4, r2
	str	r4, [r3, #60]
	ldr	r0, [sp, #92]                   @ 4-byte Reload
	lsls	r0, r0, #8
	ldr	r1, [sp, #52]                   @ 4-byte Reload
	adds	r0, r0, r1
	str	r0, [sp, #160]
	lsls	r0, r0, #23
	lsrs	r0, r0, #7
	ldr	r1, [sp, #40]                   @ 4-byte Reload
	lsrs	r1, r1, #16
	adds	r0, r1, r0
	str	r0, [sp, #52]                   @ 4-byte Spill
	str	r0, [r3, #68]
	movs	r1, #0
	str	r1, [sp, #164]
	add	r5, sp, #96
	movs	r2, #72
	mov	r0, r5
	str	r1, [sp, #88]                   @ 4-byte Spill
	bl	memset
	@APP
	@NO_APP
	ldr	r0, [sp, #68]                   @ 4-byte Reload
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
	ands	r6, r4
	ldr	r0, .LCPI6_0
	eors	r6, r0
	ldr	r0, .LCPI6_1
	ldr	r1, [sp, #52]                   @ 4-byte Reload
	eors	r0, r1
	orrs	r0, r6
	ldr	r1, [sp, #84]                   @ 4-byte Reload
	ands	r7, r1
	ldr	r1, [sp, #80]                   @ 4-byte Reload
	ands	r7, r1
	ldr	r1, [sp, #76]                   @ 4-byte Reload
	ands	r7, r1
	ldr	r1, [sp, #72]                   @ 4-byte Reload
	ands	r7, r1
	ldr	r1, [sp, #64]                   @ 4-byte Reload
	ands	r7, r1
	ldr	r1, [sp, #60]                   @ 4-byte Reload
	ands	r7, r1
	ldr	r1, [sp, #48]                   @ 4-byte Reload
	ands	r7, r1
	mvns	r2, r7
	ldr	r1, [sp, #56]                   @ 4-byte Reload
	mvns	r1, r1
	orrs	r1, r2
	orrs	r1, r0
	subs	r0, r1, #1
	sbcs	r1, r0
	ldr	r0, [sp, #92]                   @ 4-byte Reload
	cmp	r0, #2
	blo	.LBB6_4
@ %bb.3:
	ldr	r0, [sp, #88]                   @ 4-byte Reload
	b	.LBB6_5
.LBB6_4:
	movs	r0, #1
.LBB6_5:
	ands	r0, r1
	add	sp, #172
	pop	{r4, r5, r6, r7, pc}
	.p2align	2
@ %bb.6:
.LCPI6_0:
	.long	67108863                        @ 0x3ffffff
.LCPI6_1:
	.long	33554431                        @ 0x1ffffff
.Lfunc_end6:
	.size	w1745_sbl, .Lfunc_end6-w1745_sbl
	.cantunwind
	.fnend
                                        @ -- End function
	.globl	w1745_gb                        @ -- Begin function w1745_gb
	.p2align	1
	.type	w1745_gb,%function
	.code	16
	.thumb_func
w1745_gb:                               @ @w1745_gb
	.fnstart
@ %bb.0:
	.save	{r4, r5, r6, r7, lr}
	push	{r4, r5, r6, r7, lr}
	.pad	#140
	sub	sp, #140
	mov	r3, r0
	ldr	r0, [r1, #32]
	str	r0, [sp, #20]                   @ 4-byte Spill
	ldr	r0, [r1, #36]
	str	r0, [sp, #24]                   @ 4-byte Spill
	ldr	r0, [r1, #40]
	str	r0, [sp, #28]                   @ 4-byte Spill
	ldr	r2, [r1, #44]
	str	r2, [sp, #60]                   @ 4-byte Spill
	ldr	r2, [r1, #48]
	str	r2, [sp, #52]                   @ 4-byte Spill
	ldr	r2, [r1, #52]
	str	r2, [sp, #44]                   @ 4-byte Spill
	ldr	r2, [r1, #56]
	str	r2, [sp, #36]                   @ 4-byte Spill
	ldr	r2, [r1, #60]
	str	r2, [sp, #40]                   @ 4-byte Spill
	ldr	r2, [r1, #64]
	str	r2, [sp, #48]                   @ 4-byte Spill
	ldr	r7, [r1]
	ldr	r0, [r1, #4]
	str	r0, [sp, #8]                    @ 4-byte Spill
	ldr	r5, [r1, #8]
	ldr	r4, [r1, #12]
	ldr	r0, [r1, #16]
	str	r0, [sp, #4]                    @ 4-byte Spill
	ldr	r6, [r1, #20]
	ldr	r0, [r1, #24]
	str	r0, [sp, #12]                   @ 4-byte Spill
	ldr	r0, [r1, #28]
	str	r0, [sp, #16]                   @ 4-byte Spill
	ldr	r2, [r1, #68]
	lsrs	r1, r2, #24
	str	r2, [sp, #32]                   @ 4-byte Spill
	strb	r1, [r3]
	lsrs	r0, r2, #16
	str	r3, [sp, #56]                   @ 4-byte Spill
	strb	r0, [r3, #1]
	movs	r1, #0
	str	r1, [sp, #132]
	str	r7, [sp, #64]
	str	r0, [sp, #128]
	lsls	r2, r5, #26
	ldr	r0, [sp, #8]                    @ 4-byte Reload
	orrs	r2, r0
	str	r2, [sp, #68]
	lsrs	r2, r4, #6
	ldr	r0, [sp, #4]                    @ 4-byte Reload
	lsls	r7, r0, #20
	orrs	r7, r2
	str	r7, [sp, #76]
	lsls	r2, r4, #26
	lsrs	r3, r5, #6
	adds	r2, r3, r2
	str	r2, [sp, #72]
	lsrs	r2, r6, #12
	ldr	r4, [sp, #12]                   @ 4-byte Reload
	lsls	r3, r4, #14
	orrs	r3, r2
	str	r3, [sp, #84]
	lsls	r2, r6, #20
	lsrs	r3, r0, #12
	adds	r2, r3, r2
	str	r2, [sp, #80]
	ldr	r5, [sp, #16]                   @ 4-byte Reload
	lsrs	r2, r5, #18
	ldr	r0, [sp, #20]                   @ 4-byte Reload
	lsls	r3, r0, #8
	orrs	r3, r2
	str	r3, [sp, #92]
	lsls	r2, r5, #14
	lsrs	r3, r4, #18
	adds	r2, r3, r2
	str	r2, [sp, #88]
	ldr	r5, [sp, #24]                   @ 4-byte Reload
	lsrs	r2, r5, #24
	ldr	r4, [sp, #28]                   @ 4-byte Reload
	lsls	r3, r4, #2
	orrs	r3, r2
	str	r3, [sp, #100]
	lsls	r2, r5, #8
	lsrs	r3, r0, #24
	adds	r2, r3, r2
	str	r2, [sp, #96]
	ldr	r0, [sp, #36]                   @ 4-byte Reload
	lsrs	r2, r0, #10
	ldr	r6, [sp, #40]                   @ 4-byte Reload
	lsls	r3, r6, #22
	adds	r2, r3, r2
	str	r2, [sp, #116]
	ldr	r5, [sp, #44]                   @ 4-byte Reload
	lsrs	r2, r5, #4
	lsls	r3, r0, #22
	orrs	r3, r2
	str	r3, [sp, #112]
	ldr	r0, [sp, #48]                   @ 4-byte Reload
	lsrs	r2, r0, #16
	ldr	r3, [sp, #32]                   @ 4-byte Reload
	lsls	r3, r3, #16
	adds	r2, r3, r2
	str	r2, [sp, #124]
	lsrs	r2, r6, #10
	lsls	r3, r0, #16
	orrs	r3, r2
	str	r3, [sp, #120]
	ldr	r0, [sp, #52]                   @ 4-byte Reload
	lsrs	r2, r0, #4
	lsls	r3, r5, #28
	adds	r2, r3, r2
	ldr	r5, [sp, #60]                   @ 4-byte Reload
	lsrs	r3, r5, #30
	orrs	r3, r2
	str	r3, [sp, #108]
	lsls	r2, r5, #2
	lsrs	r3, r4, #30
	adds	r2, r3, r2
	lsls	r3, r0, #28
	orrs	r3, r2
	str	r3, [sp, #104]
	add	r2, sp, #64
.LBB7_1:                                @ =>This Inner Loop Header: Depth=1
	str	r1, [sp, #60]                   @ 4-byte Spill
	ldr	r0, [sp, #56]                   @ 4-byte Reload
	adds	r3, r0, r1
	ldr	r7, [r2]
	movs	r4, #65
	strb	r7, [r3, r4]
	ldr	r6, [r2, #4]
	movs	r4, #61
	strb	r6, [r3, r4]
	ldr	r5, [r2, #8]
	movs	r4, #57
	strb	r5, [r3, r4]
	ldr	r4, [r2, #12]
	movs	r1, #53
	strb	r4, [r3, r1]
	lsrs	r1, r7, #8
	movs	r0, #64
	strb	r1, [r3, r0]
	lsrs	r0, r7, #16
	movs	r1, #63
	strb	r0, [r3, r1]
	lsrs	r0, r7, #24
	movs	r1, #62
	strb	r0, [r3, r1]
	lsrs	r0, r6, #8
	movs	r1, #60
	strb	r0, [r3, r1]
	lsrs	r0, r6, #16
	movs	r1, #59
	strb	r0, [r3, r1]
	lsrs	r0, r6, #24
	movs	r1, #58
	strb	r0, [r3, r1]
	lsrs	r0, r5, #8
	movs	r1, #56
	strb	r0, [r3, r1]
	lsrs	r0, r5, #16
	movs	r1, #55
	strb	r0, [r3, r1]
	lsrs	r0, r5, #24
	movs	r1, #54
	strb	r0, [r3, r1]
	lsrs	r0, r4, #8
	movs	r1, #52
	strb	r0, [r3, r1]
	lsrs	r0, r4, #16
	movs	r1, #51
	strb	r0, [r3, r1]
	lsrs	r0, r4, #24
	movs	r1, #50
	strb	r0, [r3, r1]
	ldr	r4, [r2, #20]
	ldr	r0, [r2, #16]
	lsrs	r1, r0, #8
	movs	r5, #48
	strb	r1, [r3, r5]
	movs	r1, #49
	strb	r0, [r3, r1]
	lsrs	r1, r0, #16
	movs	r5, #47
	strb	r1, [r3, r5]
	lsrs	r0, r0, #24
	movs	r1, #46
	strb	r0, [r3, r1]
	movs	r0, #45
	strb	r4, [r3, r0]
	lsrs	r0, r4, #8
	movs	r1, #44
	strb	r0, [r3, r1]
	lsrs	r0, r4, #16
	movs	r1, #43
	strb	r0, [r3, r1]
	lsrs	r0, r4, #24
	movs	r1, #42
	strb	r0, [r3, r1]
	ldr	r0, [r2, #24]
	movs	r1, #41
	strb	r0, [r3, r1]
	ldr	r4, [r2, #28]
	movs	r1, #37
	strb	r4, [r3, r1]
	lsrs	r1, r0, #8
	movs	r5, #40
	strb	r1, [r3, r5]
	lsrs	r1, r0, #16
	movs	r5, #39
	strb	r1, [r3, r5]
	lsrs	r0, r0, #24
	movs	r1, #38
	strb	r0, [r3, r1]
	lsrs	r0, r4, #8
	movs	r1, #36
	strb	r0, [r3, r1]
	lsrs	r0, r4, #16
	movs	r1, #35
	strb	r0, [r3, r1]
	lsrs	r0, r4, #24
	movs	r1, #34
	strb	r0, [r3, r1]
	ldr	r1, [sp, #60]                   @ 4-byte Reload
	adds	r2, #32
	subs	r1, #32
	mov	r0, r1
	adds	r0, #64
	bne	.LBB7_1
@ %bb.2:
	add	r4, sp, #64
	movs	r1, #0
	movs	r2, #72
	mov	r0, r4
	bl	memset
	@APP
	@NO_APP
	add	sp, #140
	pop	{r4, r5, r6, r7, pc}
.Lfunc_end7:
	.size	w1745_gb, .Lfunc_end7-w1745_gb
	.cantunwind
	.fnend
                                        @ -- End function
	.ident	"Ubuntu clang version 21.1.8 (6ubuntu1)"
	.section	".note.GNU-stack","",%progbits
	.addrsig
	.eabi_attribute	30, 1	@ Tag_ABI_optimization_goals
