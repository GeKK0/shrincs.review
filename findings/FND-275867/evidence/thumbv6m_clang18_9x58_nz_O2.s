// thumbv6m_clang18_9x58_struct -O2 clang-18 -ffreestanding -nostdinc -isystem <clang-shim> --target=thumbv6m-none-eabi -mcpu=cortex-m0 -I<repo>/p521/include -I<repo>/p521/src -I<repo>/p521/src -DSECP521R1_BUILD -DSECP256K1_BUILD -S -o - -DUSE_FORCE_WIDEMUL_INT128_STRUCT -O2 probe.c (blob field_9x58_impl 9add48b4, field_21x25_impl 0ba766e7)
// Ubuntu clang version 18.1.3 (1ubuntu1)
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
	.file	"probe.c"
	.globl	w1415_probe_norm                @ -- Begin function w1415_probe_norm
	.p2align	2
	.type	w1415_probe_norm,%function
	.code	16                              @ @w1415_probe_norm
	.thumb_func
w1415_probe_norm:
	.fnstart
@ %bb.0:
	.save	{r4, r5, r6, r7, lr}
	push	{r4, r5, r6, r7, lr}
	.setfp	r7, sp, #12
	add	r7, sp, #12
	.pad	#72
	sub	sp, #72
	mov	r1, r0
	ldm	r0, {r0, r3}
	ldr	r2, [r1, #68]
	str	r2, [sp, #68]                   @ 4-byte Spill
	lsrs	r2, r2, #25
	movs	r4, #0
	str	r4, [sp, #28]                   @ 4-byte Spill
	adds	r0, r2, r0
	str	r0, [sp, #32]                   @ 4-byte Spill
	adcs	r3, r4
	lsrs	r0, r3, #26
	str	r3, [sp]                        @ 4-byte Spill
	ldr	r5, [r1, #12]
	ldr	r2, [r1, #8]
	adds	r0, r0, r2
	str	r0, [sp, #36]                   @ 4-byte Spill
	adcs	r5, r4
	mov	r2, r5
	ands	r2, r3
	lsrs	r0, r5, #26
	ldr	r6, [r1, #20]
	ldr	r3, [r1, #16]
	adds	r0, r0, r3
	str	r0, [sp, #40]                   @ 4-byte Spill
	mov	r0, r6
	adcs	r0, r4
	str	r0, [sp, #4]                    @ 4-byte Spill
	ands	r2, r0
	lsrs	r0, r0, #26
	ldr	r6, [r1, #28]
	ldr	r3, [r1, #24]
	adds	r0, r0, r3
	str	r0, [sp, #48]                   @ 4-byte Spill
	mov	r0, r6
	adcs	r0, r4
	str	r0, [sp, #8]                    @ 4-byte Spill
	ands	r2, r0
	lsrs	r0, r0, #26
	ldr	r6, [r1, #36]
	ldr	r3, [r1, #32]
	adds	r0, r0, r3
	str	r0, [sp, #52]                   @ 4-byte Spill
	mov	r0, r6
	adcs	r0, r4
	str	r0, [sp, #12]                   @ 4-byte Spill
	ands	r2, r0
	lsrs	r0, r0, #26
	ldr	r6, [r1, #44]
	ldr	r3, [r1, #40]
	adds	r0, r0, r3
	str	r0, [sp, #56]                   @ 4-byte Spill
	mov	r0, r6
	adcs	r0, r4
	str	r0, [sp, #16]                   @ 4-byte Spill
	ands	r2, r0
	lsrs	r0, r0, #26
	ldr	r6, [r1, #52]
	ldr	r3, [r1, #48]
	adds	r0, r0, r3
	str	r0, [sp, #64]                   @ 4-byte Spill
	mov	r0, r6
	adcs	r0, r4
	str	r0, [sp, #20]                   @ 4-byte Spill
	ands	r2, r0
	lsrs	r0, r0, #26
	ldr	r6, [r1, #60]
	ldr	r3, [r1, #56]
	adds	r0, r0, r3
	str	r0, [sp, #60]                   @ 4-byte Spill
	mov	r0, r6
	adcs	r0, r4
	ldr	r4, .LCPI0_0
	lsrs	r3, r0, #26
	str	r3, [sp, #44]                   @ 4-byte Spill
	ands	r0, r4
	str	r0, [sp, #24]                   @ 4-byte Spill
	ands	r2, r0
	eors	r2, r4
	ldr	r3, .LCPI0_1
	ldr	r0, [sp, #68]                   @ 4-byte Reload
	ands	r0, r3
	ldr	r3, [r1, #64]
	ldr	r6, [sp, #44]                   @ 4-byte Reload
	adds	r3, r6, r3
	str	r3, [sp, #44]                   @ 4-byte Spill
	ldr	r3, [sp, #28]                   @ 4-byte Reload
	adcs	r0, r3
	str	r0, [sp, #68]                   @ 4-byte Spill
	mov	r3, r0
	ldr	r0, .LCPI0_1
	eors	r3, r0
	orrs	r3, r2
	ldr	r2, [sp, #36]                   @ 4-byte Reload
	ldr	r0, [sp, #32]                   @ 4-byte Reload
	ands	r2, r0
	ldr	r0, [sp, #40]                   @ 4-byte Reload
	ands	r2, r0
	ldr	r0, [sp, #48]                   @ 4-byte Reload
	ands	r2, r0
	ldr	r0, [sp, #52]                   @ 4-byte Reload
	ands	r2, r0
	ldr	r0, [sp, #56]                   @ 4-byte Reload
	ands	r2, r0
	ldr	r0, [sp, #64]                   @ 4-byte Reload
	ands	r2, r0
	ldr	r0, [sp, #60]                   @ 4-byte Reload
	ands	r2, r0
	mvns	r2, r2
	ldr	r0, [sp, #44]                   @ 4-byte Reload
	mvns	r0, r0
	orrs	r0, r2
	orrs	r0, r3
	rsbs	r2, r0, #0
	adcs	r2, r0
	ldr	r0, [sp, #68]                   @ 4-byte Reload
	lsrs	r0, r0, #25
	orrs	r0, r2
	ldr	r6, [sp]                        @ 4-byte Reload
	ands	r6, r4
	ldr	r2, [sp, #32]                   @ 4-byte Reload
	adds	r0, r0, r2
	str	r0, [r1]
	ldr	r3, [sp, #28]                   @ 4-byte Reload
	adcs	r6, r3
	lsrs	r0, r6, #26
	ands	r6, r4
	str	r6, [r1, #4]
	ands	r5, r4
	ldr	r2, [sp, #36]                   @ 4-byte Reload
	adds	r0, r0, r2
	str	r0, [r1, #8]
	adcs	r5, r3
	lsrs	r0, r5, #26
	ands	r5, r4
	str	r5, [r1, #12]
	ldr	r2, [sp, #4]                    @ 4-byte Reload
	ands	r2, r4
	ldr	r5, [sp, #40]                   @ 4-byte Reload
	adds	r0, r0, r5
	str	r0, [r1, #16]
	adcs	r2, r3
	lsrs	r0, r2, #26
	ands	r2, r4
	str	r2, [r1, #20]
	ldr	r2, [sp, #8]                    @ 4-byte Reload
	ands	r2, r4
	ldr	r5, [sp, #48]                   @ 4-byte Reload
	adds	r0, r0, r5
	str	r0, [r1, #24]
	adcs	r2, r3
	lsrs	r0, r2, #26
	ands	r2, r4
	str	r2, [r1, #28]
	ldr	r2, [sp, #12]                   @ 4-byte Reload
	ands	r2, r4
	ldr	r5, [sp, #52]                   @ 4-byte Reload
	adds	r0, r0, r5
	str	r0, [r1, #32]
	adcs	r2, r3
	lsrs	r0, r2, #26
	ands	r2, r4
	str	r2, [r1, #36]
	ldr	r2, [sp, #16]                   @ 4-byte Reload
	ands	r2, r4
	ldr	r5, [sp, #56]                   @ 4-byte Reload
	adds	r0, r0, r5
	str	r0, [r1, #40]
	adcs	r2, r3
	lsrs	r0, r2, #26
	ands	r2, r4
	str	r2, [r1, #44]
	ldr	r2, [sp, #20]                   @ 4-byte Reload
	ands	r2, r4
	ldr	r5, [sp, #64]                   @ 4-byte Reload
	adds	r0, r0, r5
	str	r0, [r1, #48]
	adcs	r2, r3
	lsrs	r0, r2, #26
	ands	r2, r4
	str	r2, [r1, #52]
	ldr	r2, [sp, #60]                   @ 4-byte Reload
	adds	r0, r0, r2
	str	r0, [r1, #56]
	ldr	r0, [sp, #24]                   @ 4-byte Reload
	adcs	r0, r3
	ands	r4, r0
	str	r4, [r1, #60]
	lsrs	r0, r0, #26
	ldr	r2, [sp, #44]                   @ 4-byte Reload
	adds	r0, r0, r2
	str	r0, [r1, #64]
	ldr	r2, [sp, #68]                   @ 4-byte Reload
	adcs	r2, r3
	ldr	r0, .LCPI0_1
	ands	r2, r0
	str	r2, [r1, #68]
	add	sp, #72
	pop	{r4, r5, r6, r7, pc}
	.p2align	2
@ %bb.1:
.LCPI0_0:
	.long	67108863                        @ 0x3ffffff
.LCPI0_1:
	.long	33554431                        @ 0x1ffffff
.Lfunc_end0:
	.size	w1415_probe_norm, .Lfunc_end0-w1415_probe_norm
	.cantunwind
	.fnend
                                        @ -- End function
	.globl	w1415_probe_nz                  @ -- Begin function w1415_probe_nz
	.p2align	2
	.type	w1415_probe_nz,%function
	.code	16                              @ @w1415_probe_nz
	.thumb_func
w1415_probe_nz:
	.fnstart
@ %bb.0:
	.save	{r4, r5, r6, r7, lr}
	push	{r4, r5, r6, r7, lr}
	.setfp	r7, sp, #12
	add	r7, sp, #12
	.pad	#60
	sub	sp, #60
	ldr	r3, [r0, #68]
	ldr	r1, .LCPI1_0
	ldm	r0!, {r2, r5}
	lsrs	r4, r3, #25
	ands	r3, r1
	movs	r1, #0
	subs	r0, #8
	adds	r2, r4, r2
	adcs	r5, r1
	str	r5, [sp, #16]                   @ 4-byte Spill
	lsrs	r4, r5, #26
	ldr	r6, [r0, #12]
	ldr	r5, [r0, #8]
	adds	r4, r4, r5
	str	r4, [sp, #28]                   @ 4-byte Spill
	adcs	r6, r1
	lsrs	r4, r6, #26
	ldr	r5, [r0, #20]
	str	r5, [sp, #56]                   @ 4-byte Spill
	ldr	r5, [r0, #16]
	adds	r4, r4, r5
	str	r4, [sp, #32]                   @ 4-byte Spill
	ldr	r4, [sp, #56]                   @ 4-byte Reload
	adcs	r4, r1
	str	r4, [sp, #56]                   @ 4-byte Spill
	lsrs	r4, r4, #26
	ldr	r5, [r0, #28]
	str	r5, [sp, #52]                   @ 4-byte Spill
	ldr	r5, [r0, #24]
	adds	r4, r4, r5
	str	r4, [sp, #20]                   @ 4-byte Spill
	ldr	r4, [sp, #52]                   @ 4-byte Reload
	adcs	r4, r1
	str	r4, [sp, #52]                   @ 4-byte Spill
	lsrs	r4, r4, #26
	ldr	r5, [r0, #36]
	str	r5, [sp, #48]                   @ 4-byte Spill
	ldr	r5, [r0, #32]
	adds	r4, r4, r5
	str	r4, [sp, #24]                   @ 4-byte Spill
	ldr	r4, [sp, #48]                   @ 4-byte Reload
	adcs	r4, r1
	str	r4, [sp, #48]                   @ 4-byte Spill
	lsrs	r4, r4, #26
	ldr	r5, [r0, #44]
	str	r5, [sp, #44]                   @ 4-byte Spill
	ldr	r5, [r0, #40]
	adds	r4, r4, r5
	str	r4, [sp, #8]                    @ 4-byte Spill
	ldr	r4, [sp, #44]                   @ 4-byte Reload
	adcs	r4, r1
	str	r4, [sp, #44]                   @ 4-byte Spill
	lsrs	r4, r4, #26
	ldr	r5, [r0, #52]
	str	r5, [sp, #40]                   @ 4-byte Spill
	ldr	r5, [r0, #48]
	adds	r4, r4, r5
	str	r4, [sp, #12]                   @ 4-byte Spill
	ldr	r4, [sp, #40]                   @ 4-byte Reload
	adcs	r4, r1
	str	r4, [sp, #40]                   @ 4-byte Spill
	lsrs	r4, r4, #26
	ldr	r5, [r0, #60]
	str	r5, [sp, #36]                   @ 4-byte Spill
	ldr	r5, [r0, #56]
	adds	r4, r4, r5
	str	r4, [sp]                        @ 4-byte Spill
	ldr	r5, [sp, #36]                   @ 4-byte Reload
	adcs	r5, r1
	lsrs	r4, r5, #26
	str	r5, [sp, #36]                   @ 4-byte Spill
	ldr	r0, [r0, #64]
	adds	r0, r4, r0
	str	r0, [sp, #4]                    @ 4-byte Spill
	adcs	r3, r1
	mov	r1, r6
	ldr	r0, [sp, #16]                   @ 4-byte Reload
	orrs	r1, r0
	ldr	r0, [sp, #56]                   @ 4-byte Reload
	orrs	r1, r0
	ldr	r0, [sp, #52]                   @ 4-byte Reload
	orrs	r1, r0
	ldr	r0, [sp, #48]                   @ 4-byte Reload
	orrs	r1, r0
	ldr	r0, [sp, #44]                   @ 4-byte Reload
	orrs	r1, r0
	ldr	r0, [sp, #40]                   @ 4-byte Reload
	orrs	r1, r0
	orrs	r1, r5
	ldr	r4, .LCPI1_1
	ands	r1, r4
	orrs	r1, r3
	ldr	r0, [sp, #28]                   @ 4-byte Reload
	orrs	r0, r2
	ldr	r5, [sp, #32]                   @ 4-byte Reload
	orrs	r0, r5
	ldr	r5, [sp, #20]                   @ 4-byte Reload
	orrs	r0, r5
	ldr	r5, [sp, #24]                   @ 4-byte Reload
	orrs	r0, r5
	ldr	r5, [sp, #8]                    @ 4-byte Reload
	orrs	r0, r5
	ldr	r5, [sp, #12]                   @ 4-byte Reload
	orrs	r0, r5
	ldr	r5, [sp]                        @ 4-byte Reload
	orrs	r0, r5
	ldr	r5, [sp, #4]                    @ 4-byte Reload
	orrs	r0, r5
	orrs	r0, r1
	rsbs	r1, r0, #0
	adcs	r1, r0
	ldr	r0, [sp, #16]                   @ 4-byte Reload
	ands	r6, r0
	ldr	r0, [sp, #56]                   @ 4-byte Reload
	ands	r6, r0
	ldr	r0, [sp, #52]                   @ 4-byte Reload
	ands	r6, r0
	ldr	r0, [sp, #48]                   @ 4-byte Reload
	ands	r6, r0
	ldr	r0, [sp, #44]                   @ 4-byte Reload
	ands	r6, r0
	ldr	r0, [sp, #40]                   @ 4-byte Reload
	ands	r6, r0
	ldr	r0, [sp, #36]                   @ 4-byte Reload
	ands	r6, r0
	bics	r4, r6
	ldr	r0, .LCPI1_0
	eors	r3, r0
	orrs	r3, r4
	ldr	r0, [sp, #28]                   @ 4-byte Reload
	ands	r2, r0
	ldr	r0, [sp, #32]                   @ 4-byte Reload
	ands	r2, r0
	ldr	r0, [sp, #20]                   @ 4-byte Reload
	ands	r2, r0
	ldr	r0, [sp, #24]                   @ 4-byte Reload
	ands	r2, r0
	ldr	r0, [sp, #8]                    @ 4-byte Reload
	ands	r2, r0
	ldr	r0, [sp, #12]                   @ 4-byte Reload
	ands	r2, r0
	ldr	r0, [sp]                        @ 4-byte Reload
	ands	r2, r0
	mvns	r0, r2
	ldr	r2, [sp, #4]                    @ 4-byte Reload
	mvns	r2, r2
	orrs	r2, r0
	orrs	r2, r3
	rsbs	r0, r2, #0
	adcs	r0, r2
	orrs	r0, r1
	add	sp, #60
	pop	{r4, r5, r6, r7, pc}
	.p2align	2
@ %bb.1:
.LCPI1_0:
	.long	33554431                        @ 0x1ffffff
.LCPI1_1:
	.long	67108863                        @ 0x3ffffff
.Lfunc_end1:
	.size	w1415_probe_nz, .Lfunc_end1-w1415_probe_nz
	.cantunwind
	.fnend
                                        @ -- End function
	.ident	"Ubuntu clang version 18.1.3 (1ubuntu1)"
	.section	".note.GNU-stack","",%progbits
	.addrsig
	.eabi_attribute	30, 1	@ Tag_ABI_optimization_goals
