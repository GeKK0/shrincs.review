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
	.pad	#172
	sub	sp, #172
	mov	r1, r0
	str	r0, [sp, #76]                   @ 4-byte Spill
	add	r0, sp, #88
	str	r0, [sp, #84]                   @ 4-byte Spill
	movs	r2, #84
	str	r2, [sp, #80]                   @ 4-byte Spill
	bl	__aeabi_memcpy4
	ldr	r0, [sp, #168]
	str	r0, [sp, #52]                   @ 4-byte Spill
	lsrs	r0, r0, #21
	ldr	r1, [sp, #88]
	adds	r3, r1, r0
	ldr	r0, .LCPI0_0
	lsrs	r1, r3, #25
	ands	r3, r0
	str	r3, [sp]                        @ 4-byte Spill
	ldr	r2, [sp, #92]
	adds	r2, r1, r2
	str	r2, [sp, #4]                    @ 4-byte Spill
	mov	r1, r2
	ands	r1, r3
	lsrs	r4, r2, #25
	ldr	r5, [sp, #96]
	adds	r4, r4, r5
	ands	r1, r4
	lsrs	r5, r4, #25
	ldr	r6, [sp, #100]
	adds	r2, r5, r6
	str	r2, [sp, #8]                    @ 4-byte Spill
	ands	r1, r2
	lsrs	r6, r2, #25
	ldr	r5, [sp, #104]
	adds	r2, r6, r5
	str	r2, [sp, #12]                   @ 4-byte Spill
	ands	r1, r2
	lsrs	r5, r2, #25
	ldr	r6, [sp, #108]
	adds	r2, r5, r6
	str	r2, [sp, #24]                   @ 4-byte Spill
	ands	r1, r2
	lsrs	r5, r2, #25
	ldr	r6, [sp, #112]
	adds	r2, r5, r6
	lsrs	r5, r2, #25
	ands	r2, r0
	str	r2, [sp, #16]                   @ 4-byte Spill
	ands	r1, r2
	ldr	r6, [sp, #116]
	adds	r2, r5, r6
	str	r2, [sp, #20]                   @ 4-byte Spill
	ands	r1, r2
	lsrs	r5, r2, #25
	ldr	r6, [sp, #120]
	adds	r2, r5, r6
	str	r2, [sp, #28]                   @ 4-byte Spill
	ands	r1, r2
	lsrs	r5, r2, #25
	ldr	r6, [sp, #124]
	adds	r2, r5, r6
	str	r2, [sp, #32]                   @ 4-byte Spill
	ands	r1, r2
	lsrs	r5, r2, #25
	ldr	r6, [sp, #128]
	adds	r2, r5, r6
	str	r2, [sp, #44]                   @ 4-byte Spill
	ands	r1, r2
	lsrs	r5, r2, #25
	ldr	r6, [sp, #132]
	adds	r2, r5, r6
	lsrs	r5, r2, #25
	ands	r2, r0
	str	r2, [sp, #36]                   @ 4-byte Spill
	ands	r1, r2
	ldr	r6, [sp, #136]
	adds	r2, r5, r6
	str	r2, [sp, #40]                   @ 4-byte Spill
	ands	r1, r2
	lsrs	r5, r2, #25
	ldr	r6, [sp, #140]
	adds	r2, r5, r6
	str	r2, [sp, #48]                   @ 4-byte Spill
	ands	r1, r2
	lsrs	r5, r2, #25
	ldr	r6, [sp, #144]
	adds	r2, r5, r6
	str	r2, [sp, #56]                   @ 4-byte Spill
	ands	r1, r2
	lsrs	r5, r2, #25
	ldr	r6, [sp, #148]
	adds	r2, r5, r6
	str	r2, [sp, #68]                   @ 4-byte Spill
	ands	r1, r2
	lsrs	r5, r2, #25
	ldr	r6, [sp, #152]
	adds	r2, r5, r6
	lsrs	r5, r2, #25
	ands	r2, r0
	str	r2, [sp, #60]                   @ 4-byte Spill
	ands	r1, r2
	ldr	r6, [sp, #156]
	adds	r2, r5, r6
	str	r2, [sp, #64]                   @ 4-byte Spill
	ands	r1, r2
	lsrs	r5, r2, #25
	ldr	r6, [sp, #160]
	adds	r2, r5, r6
	str	r2, [sp, #72]                   @ 4-byte Spill
	ands	r1, r2
	lsrs	r5, r2, #25
	ldr	r6, [sp, #164]
	adds	r6, r5, r6
	ands	r1, r6
	eors	r1, r0
	ldr	r3, .LCPI0_1
	ldr	r2, [sp, #52]                   @ 4-byte Reload
	ands	r2, r3
	lsrs	r5, r6, #25
	adds	r2, r5, r2
	str	r2, [sp, #52]                   @ 4-byte Spill
	mov	r5, r2
	eors	r5, r3
	orrs	r5, r1
	rsbs	r1, r5, #0
	adcs	r1, r5
	lsrs	r5, r2, #21
	orrs	r5, r1
	ldr	r1, [sp]                        @ 4-byte Reload
	adds	r1, r5, r1
	lsrs	r3, r1, #25
	ands	r1, r0
	str	r1, [sp, #88]
	ldr	r1, [sp, #4]                    @ 4-byte Reload
	ands	r1, r0
	adds	r1, r3, r1
	lsrs	r2, r1, #25
	ands	r1, r0
	str	r1, [sp, #92]
	ands	r4, r0
	adds	r1, r2, r4
	lsrs	r2, r1, #25
	ands	r1, r0
	str	r1, [sp, #96]
	ldr	r1, [sp, #8]                    @ 4-byte Reload
	ands	r1, r0
	adds	r1, r2, r1
	lsrs	r2, r1, #25
	ands	r1, r0
	str	r1, [sp, #100]
	ldr	r1, [sp, #12]                   @ 4-byte Reload
	ands	r1, r0
	adds	r1, r2, r1
	lsrs	r2, r1, #25
	ands	r1, r0
	str	r1, [sp, #104]
	ldr	r1, [sp, #24]                   @ 4-byte Reload
	ands	r1, r0
	adds	r1, r2, r1
	lsrs	r2, r1, #25
	ands	r1, r0
	str	r1, [sp, #108]
	ldr	r1, [sp, #16]                   @ 4-byte Reload
	adds	r1, r2, r1
	lsrs	r2, r1, #25
	ands	r1, r0
	str	r1, [sp, #112]
	ldr	r1, [sp, #20]                   @ 4-byte Reload
	ands	r1, r0
	adds	r1, r2, r1
	lsrs	r2, r1, #25
	ands	r1, r0
	str	r1, [sp, #116]
	ldr	r1, [sp, #28]                   @ 4-byte Reload
	ands	r1, r0
	adds	r1, r2, r1
	lsrs	r2, r1, #25
	ands	r1, r0
	str	r1, [sp, #120]
	ldr	r1, [sp, #32]                   @ 4-byte Reload
	ands	r1, r0
	adds	r1, r2, r1
	lsrs	r2, r1, #25
	ands	r1, r0
	str	r1, [sp, #124]
	ldr	r1, [sp, #44]                   @ 4-byte Reload
	ands	r1, r0
	adds	r1, r2, r1
	lsrs	r2, r1, #25
	ands	r1, r0
	str	r1, [sp, #128]
	ldr	r1, [sp, #36]                   @ 4-byte Reload
	adds	r1, r2, r1
	lsrs	r2, r1, #25
	ands	r1, r0
	str	r1, [sp, #132]
	ldr	r1, [sp, #40]                   @ 4-byte Reload
	ands	r1, r0
	adds	r1, r2, r1
	lsrs	r2, r1, #25
	ands	r1, r0
	str	r1, [sp, #136]
	ldr	r1, [sp, #48]                   @ 4-byte Reload
	ands	r1, r0
	adds	r1, r2, r1
	lsrs	r2, r1, #25
	ands	r1, r0
	str	r1, [sp, #140]
	ldr	r1, [sp, #56]                   @ 4-byte Reload
	ands	r1, r0
	adds	r1, r2, r1
	lsrs	r2, r1, #25
	ands	r1, r0
	str	r1, [sp, #144]
	ldr	r1, [sp, #68]                   @ 4-byte Reload
	ands	r1, r0
	adds	r1, r2, r1
	lsrs	r2, r1, #25
	ands	r1, r0
	str	r1, [sp, #148]
	ldr	r1, [sp, #60]                   @ 4-byte Reload
	adds	r1, r2, r1
	lsrs	r2, r1, #25
	ands	r1, r0
	str	r1, [sp, #152]
	ldr	r1, [sp, #64]                   @ 4-byte Reload
	ands	r1, r0
	adds	r1, r2, r1
	lsrs	r2, r1, #25
	ands	r1, r0
	str	r1, [sp, #156]
	ldr	r1, [sp, #72]                   @ 4-byte Reload
	ands	r1, r0
	adds	r1, r2, r1
	lsrs	r2, r1, #25
	ands	r1, r0
	str	r1, [sp, #160]
	ands	r6, r0
	adds	r1, r2, r6
	ands	r0, r1
	str	r0, [sp, #164]
	lsrs	r0, r1, #25
	ldr	r1, [sp, #52]                   @ 4-byte Reload
	adds	r0, r0, r1
	ldr	r1, .LCPI0_1
	ands	r0, r1
	str	r0, [sp, #168]
	ldr	r0, [sp, #76]                   @ 4-byte Reload
	ldr	r4, [sp, #84]                   @ 4-byte Reload
	mov	r1, r4
	ldr	r5, [sp, #80]                   @ 4-byte Reload
	mov	r2, r5
	bl	__aeabi_memcpy4
	mov	r0, r4
	mov	r1, r5
	bl	__aeabi_memclr4
	@APP
	@NO_APP
	add	sp, #172
	pop	{r4, r5, r6, r7, pc}
	.p2align	2
@ %bb.1:
.LCPI0_0:
	.long	33554431                        @ 0x1ffffff
.LCPI0_1:
	.long	2097151                         @ 0x1fffff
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
	mov	r6, r0
	mov	r4, sp
	movs	r5, #84
	mov	r0, r4
	mov	r1, r6
	mov	r2, r5
	bl	__aeabi_memcpy4
	ldr	r0, [sp, #80]
	lsrs	r1, r0, #21
	ldr	r2, [sp]
	adds	r2, r2, r1
	ldr	r1, .LCPI1_0
	lsrs	r3, r2, #25
	ands	r2, r1
	str	r2, [sp]
	ldr	r2, [sp, #4]
	adds	r2, r3, r2
	lsrs	r3, r2, #25
	ands	r2, r1
	str	r2, [sp, #4]
	ldr	r2, [sp, #8]
	adds	r2, r3, r2
	lsrs	r3, r2, #25
	ands	r2, r1
	str	r2, [sp, #8]
	ldr	r2, [sp, #12]
	adds	r2, r3, r2
	lsrs	r3, r2, #25
	ands	r2, r1
	str	r2, [sp, #12]
	ldr	r2, [sp, #16]
	adds	r2, r3, r2
	lsrs	r3, r2, #25
	ands	r2, r1
	str	r2, [sp, #16]
	ldr	r2, [sp, #20]
	adds	r2, r3, r2
	lsrs	r3, r2, #25
	ands	r2, r1
	str	r2, [sp, #20]
	ldr	r2, [sp, #24]
	adds	r2, r3, r2
	lsrs	r3, r2, #25
	ands	r2, r1
	str	r2, [sp, #24]
	ldr	r2, [sp, #28]
	adds	r2, r3, r2
	lsrs	r3, r2, #25
	ands	r2, r1
	str	r2, [sp, #28]
	ldr	r2, [sp, #32]
	adds	r2, r3, r2
	lsrs	r3, r2, #25
	ands	r2, r1
	str	r2, [sp, #32]
	ldr	r2, [sp, #36]
	adds	r2, r3, r2
	lsrs	r3, r2, #25
	ands	r2, r1
	str	r2, [sp, #36]
	ldr	r2, [sp, #40]
	adds	r2, r3, r2
	lsrs	r3, r2, #25
	ands	r2, r1
	str	r2, [sp, #40]
	ldr	r2, [sp, #44]
	adds	r2, r3, r2
	lsrs	r3, r2, #25
	ands	r2, r1
	str	r2, [sp, #44]
	ldr	r2, [sp, #48]
	adds	r2, r3, r2
	lsrs	r3, r2, #25
	ands	r2, r1
	str	r2, [sp, #48]
	ldr	r2, [sp, #52]
	adds	r2, r3, r2
	lsrs	r3, r2, #25
	ands	r2, r1
	str	r2, [sp, #52]
	ldr	r2, [sp, #56]
	adds	r2, r3, r2
	lsrs	r3, r2, #25
	ands	r2, r1
	str	r2, [sp, #56]
	ldr	r2, [sp, #60]
	adds	r2, r3, r2
	lsrs	r3, r2, #25
	ands	r2, r1
	str	r2, [sp, #60]
	ldr	r2, [sp, #64]
	adds	r2, r3, r2
	lsrs	r3, r2, #25
	ands	r2, r1
	str	r2, [sp, #64]
	ldr	r2, [sp, #68]
	adds	r2, r3, r2
	lsrs	r3, r2, #25
	ands	r2, r1
	str	r2, [sp, #68]
	ldr	r2, [sp, #72]
	adds	r2, r3, r2
	lsrs	r3, r2, #25
	ands	r2, r1
	str	r2, [sp, #72]
	ldr	r2, [sp, #76]
	adds	r2, r3, r2
	ands	r1, r2
	str	r1, [sp, #76]
	ldr	r1, .LCPI1_1
	ands	r1, r0
	lsrs	r0, r2, #25
	adds	r0, r0, r1
	str	r0, [sp, #80]
	mov	r0, r6
	mov	r1, r4
	mov	r2, r5
	bl	__aeabi_memcpy4
	mov	r0, r4
	mov	r1, r5
	bl	__aeabi_memclr4
	@APP
	@NO_APP
	add	sp, #84
	pop	{r4, r5, r6, r7, pc}
	.p2align	2
@ %bb.1:
.LCPI1_0:
	.long	33554431                        @ 0x1ffffff
.LCPI1_1:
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
	.pad	#228
	sub	sp, #228
	mov	r1, r0
	add	r0, sp, #144
	movs	r2, #84
	str	r1, [sp, #128]                  @ 4-byte Spill
	bl	__aeabi_memcpy4
	ldr	r0, [sp, #224]
	str	r0, [sp, #124]                  @ 4-byte Spill
	lsrs	r0, r0, #21
	ldr	r1, [sp, #144]
	adds	r2, r1, r0
	ldr	r0, .LCPI2_0
	lsrs	r1, r2, #25
	ands	r2, r0
	str	r2, [sp, #120]                  @ 4-byte Spill
	str	r2, [sp, #144]
	ldr	r2, [sp, #148]
	adds	r4, r1, r2
	mov	r1, r4
	ands	r1, r0
	str	r1, [sp, #116]                  @ 4-byte Spill
	str	r1, [sp, #148]
	lsrs	r1, r4, #25
	ldr	r2, [sp, #152]
	adds	r2, r1, r2
	mov	r1, r2
	ands	r1, r0
	str	r1, [sp, #112]                  @ 4-byte Spill
	str	r1, [sp, #152]
	str	r2, [sp, #52]                   @ 4-byte Spill
	lsrs	r1, r2, #25
	ldr	r2, [sp, #156]
	adds	r2, r1, r2
	mov	r1, r2
	ands	r1, r0
	str	r1, [sp, #108]                  @ 4-byte Spill
	str	r1, [sp, #156]
	str	r2, [sp, #48]                   @ 4-byte Spill
	lsrs	r1, r2, #25
	ldr	r2, [sp, #160]
	adds	r2, r1, r2
	mov	r1, r2
	ands	r1, r0
	str	r1, [sp, #104]                  @ 4-byte Spill
	str	r1, [sp, #160]
	str	r2, [sp, #44]                   @ 4-byte Spill
	lsrs	r1, r2, #25
	ldr	r2, [sp, #164]
	adds	r2, r1, r2
	mov	r1, r2
	ands	r1, r0
	str	r1, [sp, #100]                  @ 4-byte Spill
	str	r1, [sp, #164]
	str	r2, [sp, #40]                   @ 4-byte Spill
	lsrs	r1, r2, #25
	ldr	r2, [sp, #168]
	adds	r2, r1, r2
	lsrs	r1, r2, #25
	ands	r2, r0
	str	r2, [sp, #140]                  @ 4-byte Spill
	str	r2, [sp, #168]
	ldr	r2, [sp, #172]
	adds	r2, r1, r2
	mov	r1, r2
	ands	r1, r0
	str	r1, [sp, #96]                   @ 4-byte Spill
	str	r1, [sp, #172]
	str	r2, [sp, #36]                   @ 4-byte Spill
	lsrs	r1, r2, #25
	ldr	r2, [sp, #176]
	adds	r2, r1, r2
	mov	r1, r2
	ands	r1, r0
	str	r1, [sp, #92]                   @ 4-byte Spill
	str	r1, [sp, #176]
	str	r2, [sp, #32]                   @ 4-byte Spill
	lsrs	r1, r2, #25
	ldr	r2, [sp, #180]
	adds	r2, r1, r2
	mov	r1, r2
	ands	r1, r0
	str	r1, [sp, #88]                   @ 4-byte Spill
	str	r1, [sp, #180]
	str	r2, [sp, #28]                   @ 4-byte Spill
	lsrs	r1, r2, #25
	ldr	r2, [sp, #184]
	adds	r2, r1, r2
	mov	r1, r2
	ands	r1, r0
	str	r1, [sp, #84]                   @ 4-byte Spill
	str	r1, [sp, #184]
	str	r2, [sp, #24]                   @ 4-byte Spill
	lsrs	r1, r2, #25
	ldr	r2, [sp, #188]
	adds	r2, r1, r2
	lsrs	r1, r2, #25
	ands	r2, r0
	str	r2, [sp, #136]                  @ 4-byte Spill
	str	r2, [sp, #188]
	ldr	r2, [sp, #192]
	adds	r2, r1, r2
	mov	r1, r2
	ands	r1, r0
	str	r1, [sp, #80]                   @ 4-byte Spill
	str	r1, [sp, #192]
	str	r2, [sp, #20]                   @ 4-byte Spill
	lsrs	r1, r2, #25
	ldr	r2, [sp, #196]
	adds	r2, r1, r2
	mov	r1, r2
	ands	r1, r0
	str	r1, [sp, #76]                   @ 4-byte Spill
	str	r1, [sp, #196]
	str	r2, [sp, #16]                   @ 4-byte Spill
	lsrs	r1, r2, #25
	ldr	r2, [sp, #200]
	adds	r2, r1, r2
	mov	r1, r2
	ands	r1, r0
	str	r1, [sp, #72]                   @ 4-byte Spill
	str	r1, [sp, #200]
	str	r2, [sp, #12]                   @ 4-byte Spill
	lsrs	r1, r2, #25
	ldr	r3, [sp, #204]
	adds	r2, r1, r3
	mov	r1, r2
	ands	r1, r0
	str	r1, [sp, #68]                   @ 4-byte Spill
	str	r1, [sp, #204]
	str	r2, [sp, #8]                    @ 4-byte Spill
	lsrs	r1, r2, #25
	ldr	r3, [sp, #208]
	adds	r2, r1, r3
	lsrs	r1, r2, #25
	ands	r2, r0
	str	r2, [sp, #132]                  @ 4-byte Spill
	str	r2, [sp, #208]
	ldr	r3, [sp, #212]
	adds	r2, r1, r3
	mov	r1, r2
	ands	r1, r0
	str	r1, [sp, #64]                   @ 4-byte Spill
	str	r1, [sp, #212]
	str	r2, [sp, #4]                    @ 4-byte Spill
	lsrs	r3, r2, #25
	ldr	r6, [sp, #216]
	adds	r5, r3, r6
	mov	r1, r5
	ands	r1, r0
	str	r1, [sp, #60]                   @ 4-byte Spill
	str	r1, [sp, #216]
	lsrs	r6, r5, #25
	ldr	r2, [sp, #220]
	adds	r6, r6, r2
	mov	r1, r6
	ands	r1, r0
	str	r1, [sp, #56]                   @ 4-byte Spill
	str	r1, [sp, #220]
	ldr	r3, .LCPI2_1
	ldr	r1, [sp, #124]                  @ 4-byte Reload
	ands	r1, r3
	lsrs	r2, r6, #25
	adds	r1, r2, r1
	str	r1, [sp, #224]
	adds	r2, r3, #1
	cmp	r1, r2
	ldr	r3, [sp, #120]                  @ 4-byte Reload
	bhs	.LBB2_3
@ %bb.1:
	ldr	r2, .LCPI2_1
	cmp	r1, r2
	beq	.LBB2_2
	b	.LBB2_4
.LBB2_2:
	ands	r4, r3
	ldr	r2, [sp, #52]                   @ 4-byte Reload
	ands	r4, r2
	ldr	r2, [sp, #48]                   @ 4-byte Reload
	ands	r4, r2
	ldr	r2, [sp, #44]                   @ 4-byte Reload
	ands	r4, r2
	ldr	r2, [sp, #40]                   @ 4-byte Reload
	ands	r4, r2
	ldr	r2, [sp, #140]                  @ 4-byte Reload
	ands	r4, r2
	ldr	r2, [sp, #36]                   @ 4-byte Reload
	ands	r4, r2
	ldr	r2, [sp, #32]                   @ 4-byte Reload
	ands	r4, r2
	ldr	r2, [sp, #28]                   @ 4-byte Reload
	ands	r4, r2
	ldr	r2, [sp, #24]                   @ 4-byte Reload
	ands	r4, r2
	ldr	r2, [sp, #136]                  @ 4-byte Reload
	ands	r4, r2
	ldr	r2, [sp, #20]                   @ 4-byte Reload
	ands	r4, r2
	ldr	r2, [sp, #16]                   @ 4-byte Reload
	ands	r4, r2
	ldr	r2, [sp, #12]                   @ 4-byte Reload
	ands	r4, r2
	ldr	r2, [sp, #8]                    @ 4-byte Reload
	ands	r4, r2
	mov	r2, r1
	ldr	r1, [sp, #132]                  @ 4-byte Reload
	ands	r4, r1
	mov	r1, r2
	ldr	r2, [sp, #4]                    @ 4-byte Reload
	ands	r4, r2
	ands	r4, r5
	ands	r4, r6
	cmp	r4, r0
	bne	.LBB2_4
.LBB2_3:
	mov	r4, r1
	adds	r1, r3, #1
	lsrs	r2, r1, #25
	ands	r1, r0
	str	r1, [sp, #144]
	ldr	r1, [sp, #116]                  @ 4-byte Reload
	adds	r1, r1, r2
	lsrs	r2, r1, #25
	ands	r1, r0
	str	r1, [sp, #148]
	ldr	r1, [sp, #112]                  @ 4-byte Reload
	adds	r1, r1, r2
	lsrs	r2, r1, #25
	ands	r1, r0
	str	r1, [sp, #152]
	ldr	r1, [sp, #108]                  @ 4-byte Reload
	adds	r1, r1, r2
	lsrs	r2, r1, #25
	ands	r1, r0
	str	r1, [sp, #156]
	ldr	r1, [sp, #104]                  @ 4-byte Reload
	adds	r1, r1, r2
	lsrs	r2, r1, #25
	ands	r1, r0
	str	r1, [sp, #160]
	ldr	r1, [sp, #100]                  @ 4-byte Reload
	adds	r1, r1, r2
	lsrs	r2, r1, #25
	ands	r1, r0
	str	r1, [sp, #164]
	ldr	r1, [sp, #140]                  @ 4-byte Reload
	adds	r1, r1, r2
	lsrs	r2, r1, #25
	ands	r1, r0
	str	r1, [sp, #168]
	ldr	r1, [sp, #96]                   @ 4-byte Reload
	adds	r1, r1, r2
	lsrs	r2, r1, #25
	ands	r1, r0
	str	r1, [sp, #172]
	ldr	r1, [sp, #92]                   @ 4-byte Reload
	adds	r1, r1, r2
	lsrs	r2, r1, #25
	ands	r1, r0
	str	r1, [sp, #176]
	ldr	r1, [sp, #88]                   @ 4-byte Reload
	adds	r1, r1, r2
	lsrs	r2, r1, #25
	ands	r1, r0
	str	r1, [sp, #180]
	ldr	r1, [sp, #84]                   @ 4-byte Reload
	adds	r1, r1, r2
	lsrs	r2, r1, #25
	ands	r1, r0
	str	r1, [sp, #184]
	ldr	r1, [sp, #136]                  @ 4-byte Reload
	adds	r1, r1, r2
	lsrs	r2, r1, #25
	ands	r1, r0
	str	r1, [sp, #188]
	ldr	r1, [sp, #80]                   @ 4-byte Reload
	adds	r1, r1, r2
	lsrs	r2, r1, #25
	ands	r1, r0
	str	r1, [sp, #192]
	ldr	r1, [sp, #76]                   @ 4-byte Reload
	adds	r1, r1, r2
	lsrs	r2, r1, #25
	ands	r1, r0
	str	r1, [sp, #196]
	ldr	r1, [sp, #72]                   @ 4-byte Reload
	adds	r1, r1, r2
	lsrs	r2, r1, #25
	ands	r1, r0
	str	r1, [sp, #200]
	ldr	r1, [sp, #68]                   @ 4-byte Reload
	adds	r1, r1, r2
	lsrs	r2, r1, #25
	ands	r1, r0
	str	r1, [sp, #204]
	ldr	r1, [sp, #132]                  @ 4-byte Reload
	adds	r1, r1, r2
	lsrs	r2, r1, #25
	ands	r1, r0
	str	r1, [sp, #208]
	ldr	r1, [sp, #64]                   @ 4-byte Reload
	adds	r1, r1, r2
	lsrs	r2, r1, #25
	ands	r1, r0
	str	r1, [sp, #212]
	ldr	r1, [sp, #60]                   @ 4-byte Reload
	adds	r1, r1, r2
	lsrs	r2, r1, #25
	ands	r1, r0
	str	r1, [sp, #216]
	ldr	r1, [sp, #56]                   @ 4-byte Reload
	adds	r1, r1, r2
	ands	r0, r1
	str	r0, [sp, #220]
	lsrs	r0, r1, #25
	adds	r0, r0, r4
	ldr	r1, .LCPI2_1
	ands	r0, r1
	str	r0, [sp, #224]
.LBB2_4:
	add	r5, sp, #144
	movs	r6, #84
	ldr	r0, [sp, #128]                  @ 4-byte Reload
	mov	r1, r5
	mov	r2, r6
	bl	__aeabi_memcpy4
	mov	r0, r5
	mov	r1, r6
	bl	__aeabi_memclr4
	@APP
	@NO_APP
	add	sp, #228
	pop	{r4, r5, r6, r7, pc}
	.p2align	2
@ %bb.5:
.LCPI2_0:
	.long	33554431                        @ 0x1ffffff
.LCPI2_1:
	.long	2097151                         @ 0x1fffff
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
	add	r5, sp, #80
	movs	r2, #84
	str	r2, [sp, #60]                   @ 4-byte Spill
	mov	r0, r5
	bl	__aeabi_memcpy4
	ldr	r0, [sp, #156]
	str	r0, [sp, #76]                   @ 4-byte Spill
	ldr	r0, [sp, #152]
	str	r0, [sp, #72]                   @ 4-byte Spill
	ldr	r0, [sp, #148]
	str	r0, [sp, #68]                   @ 4-byte Spill
	ldr	r0, [sp, #144]
	str	r0, [sp, #64]                   @ 4-byte Spill
	ldr	r0, [sp, #140]
	str	r0, [sp, #52]                   @ 4-byte Spill
	ldr	r0, [sp, #136]
	str	r0, [sp, #36]                   @ 4-byte Spill
	ldr	r0, [sp, #132]
	str	r0, [sp, #24]                   @ 4-byte Spill
	ldr	r0, [sp, #128]
	str	r0, [sp, #8]                    @ 4-byte Spill
	ldr	r0, [sp, #124]
	str	r0, [sp, #4]                    @ 4-byte Spill
	ldr	r0, [sp, #120]
	str	r0, [sp, #12]                   @ 4-byte Spill
	ldr	r0, [sp, #116]
	str	r0, [sp, #16]                   @ 4-byte Spill
	ldr	r0, [sp, #112]
	str	r0, [sp, #20]                   @ 4-byte Spill
	ldr	r0, [sp, #108]
	str	r0, [sp, #28]                   @ 4-byte Spill
	ldr	r0, [sp, #104]
	str	r0, [sp, #32]                   @ 4-byte Spill
	ldr	r0, [sp, #100]
	str	r0, [sp, #40]                   @ 4-byte Spill
	ldr	r0, [sp, #96]
	str	r0, [sp, #44]                   @ 4-byte Spill
	ldr	r0, [sp, #92]
	str	r0, [sp, #48]                   @ 4-byte Spill
	ldr	r0, [sp, #88]
	str	r0, [sp, #56]                   @ 4-byte Spill
	ldr	r0, [sp, #84]
	str	r0, [sp]                        @ 4-byte Spill
	ldr	r6, [sp, #80]
	ldr	r4, [sp, #160]
	mov	r0, r5
	ldr	r1, [sp, #60]                   @ 4-byte Reload
	bl	__aeabi_memclr4
	@APP
	@NO_APP
	lsrs	r0, r4, #21
	adds	r0, r6, r0
	lsrs	r1, r0, #25
	ldr	r2, [sp]                        @ 4-byte Reload
	adds	r1, r1, r2
	str	r1, [sp, #60]                   @ 4-byte Spill
	mov	r3, r1
	orrs	r3, r0
	lsrs	r1, r1, #25
	ldr	r2, [sp, #56]                   @ 4-byte Reload
	adds	r1, r1, r2
	str	r1, [sp, #56]                   @ 4-byte Spill
	orrs	r3, r1
	lsrs	r1, r1, #25
	ldr	r2, [sp, #48]                   @ 4-byte Reload
	adds	r1, r1, r2
	str	r1, [sp, #48]                   @ 4-byte Spill
	orrs	r3, r1
	lsrs	r1, r1, #25
	ldr	r2, [sp, #44]                   @ 4-byte Reload
	adds	r1, r1, r2
	str	r1, [sp, #44]                   @ 4-byte Spill
	orrs	r3, r1
	lsrs	r1, r1, #25
	ldr	r2, [sp, #40]                   @ 4-byte Reload
	adds	r1, r1, r2
	str	r1, [sp, #40]                   @ 4-byte Spill
	orrs	r3, r1
	lsrs	r1, r1, #25
	ldr	r2, [sp, #32]                   @ 4-byte Reload
	adds	r1, r1, r2
	str	r1, [sp, #32]                   @ 4-byte Spill
	orrs	r3, r1
	lsrs	r1, r1, #25
	ldr	r2, [sp, #28]                   @ 4-byte Reload
	adds	r1, r1, r2
	str	r1, [sp, #28]                   @ 4-byte Spill
	orrs	r3, r1
	lsrs	r1, r1, #25
	ldr	r2, [sp, #20]                   @ 4-byte Reload
	adds	r1, r1, r2
	str	r1, [sp, #20]                   @ 4-byte Spill
	orrs	r3, r1
	lsrs	r1, r1, #25
	ldr	r2, [sp, #16]                   @ 4-byte Reload
	adds	r1, r1, r2
	str	r1, [sp, #16]                   @ 4-byte Spill
	orrs	r3, r1
	lsrs	r1, r1, #25
	ldr	r2, [sp, #12]                   @ 4-byte Reload
	adds	r1, r1, r2
	str	r1, [sp, #12]                   @ 4-byte Spill
	orrs	r3, r1
	lsrs	r1, r1, #25
	ldr	r2, [sp, #4]                    @ 4-byte Reload
	adds	r1, r1, r2
	str	r1, [sp, #4]                    @ 4-byte Spill
	orrs	r3, r1
	lsrs	r1, r1, #25
	ldr	r2, [sp, #8]                    @ 4-byte Reload
	adds	r1, r1, r2
	str	r1, [sp, #8]                    @ 4-byte Spill
	orrs	r3, r1
	lsrs	r1, r1, #25
	ldr	r2, [sp, #24]                   @ 4-byte Reload
	adds	r1, r1, r2
	str	r1, [sp, #24]                   @ 4-byte Spill
	orrs	r3, r1
	lsrs	r1, r1, #25
	ldr	r2, [sp, #36]                   @ 4-byte Reload
	adds	r1, r1, r2
	str	r1, [sp, #36]                   @ 4-byte Spill
	orrs	r3, r1
	lsrs	r1, r1, #25
	ldr	r2, [sp, #52]                   @ 4-byte Reload
	adds	r1, r1, r2
	str	r1, [sp, #52]                   @ 4-byte Spill
	orrs	r3, r1
	lsrs	r1, r1, #25
	ldr	r2, [sp, #64]                   @ 4-byte Reload
	adds	r1, r1, r2
	str	r1, [sp, #64]                   @ 4-byte Spill
	orrs	r3, r1
	lsrs	r1, r1, #25
	ldr	r2, [sp, #68]                   @ 4-byte Reload
	adds	r1, r1, r2
	str	r1, [sp, #68]                   @ 4-byte Spill
	orrs	r3, r1
	lsrs	r1, r1, #25
	ldr	r2, [sp, #72]                   @ 4-byte Reload
	adds	r6, r1, r2
	orrs	r3, r6
	lsrs	r1, r6, #25
	ldr	r2, [sp, #76]                   @ 4-byte Reload
	adds	r5, r1, r2
	orrs	r3, r5
	ldr	r2, .LCPI3_0
	ands	r3, r2
	ldr	r1, .LCPI3_1
	ands	r4, r1
	lsrs	r1, r5, #25
	adds	r1, r1, r4
	orrs	r3, r1
	rsbs	r4, r3, #0
	adcs	r4, r3
	ldr	r3, [sp, #60]                   @ 4-byte Reload
	ands	r0, r3
	ldr	r3, [sp, #56]                   @ 4-byte Reload
	ands	r0, r3
	ldr	r3, [sp, #48]                   @ 4-byte Reload
	ands	r0, r3
	ldr	r3, [sp, #44]                   @ 4-byte Reload
	ands	r0, r3
	ldr	r3, [sp, #40]                   @ 4-byte Reload
	ands	r0, r3
	ldr	r3, [sp, #32]                   @ 4-byte Reload
	ands	r0, r3
	ldr	r3, [sp, #28]                   @ 4-byte Reload
	ands	r0, r3
	ldr	r3, [sp, #20]                   @ 4-byte Reload
	ands	r0, r3
	ldr	r3, [sp, #16]                   @ 4-byte Reload
	ands	r0, r3
	ldr	r3, [sp, #12]                   @ 4-byte Reload
	ands	r0, r3
	ldr	r3, [sp, #4]                    @ 4-byte Reload
	ands	r0, r3
	ldr	r3, [sp, #8]                    @ 4-byte Reload
	ands	r0, r3
	ldr	r3, [sp, #24]                   @ 4-byte Reload
	ands	r0, r3
	ldr	r3, [sp, #36]                   @ 4-byte Reload
	ands	r0, r3
	ldr	r3, [sp, #52]                   @ 4-byte Reload
	ands	r0, r3
	ldr	r3, [sp, #64]                   @ 4-byte Reload
	ands	r0, r3
	ldr	r3, [sp, #68]                   @ 4-byte Reload
	ands	r0, r3
	ands	r0, r6
	ands	r0, r5
	bics	r2, r0
	ldr	r0, .LCPI3_1
	eors	r1, r0
	orrs	r1, r2
	rsbs	r0, r1, #0
	adcs	r0, r1
	orrs	r0, r4
	add	sp, #164
	pop	{r4, r5, r6, r7, pc}
	.p2align	2
@ %bb.1:
.LCPI3_0:
	.long	33554431                        @ 0x1ffffff
.LCPI3_1:
	.long	2097151                         @ 0x1fffff
.Lfunc_end3:
	.size	w1735_ntz, .Lfunc_end3-w1735_ntz
	.cantunwind
	.fnend
                                        @ -- End function
	.ident	"Ubuntu clang version 18.1.3 (1ubuntu1)"
	.section	".note.GNU-stack","",%progbits
	.addrsig
	.eabi_attribute	30, 2	@ Tag_ABI_optimization_goals
