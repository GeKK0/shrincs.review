// armv7_clang18_9x58_struct -O2 clang-18 -ffreestanding -nostdinc -isystem <clang-shim> --target=armv7-linux-gnueabihf -I<repo>/p521/include -I<repo>/p521/src -I<repo>/p521/src -DSECP521R1_BUILD -DSECP256K1_BUILD -S -o - -DUSE_FORCE_WIDEMUL_INT128_STRUCT -O2 probe.c (blob field_9x58_impl 9add48b4, field_21x25_impl 0ba766e7)
// Ubuntu clang version 18.1.3 (1ubuntu1)
	.text
	.syntax unified
	.eabi_attribute	67, "2.09"	@ Tag_conformance
	.eabi_attribute	6, 10	@ Tag_CPU_arch
	.eabi_attribute	7, 65	@ Tag_CPU_arch_profile
	.eabi_attribute	8, 1	@ Tag_ARM_ISA_use
	.eabi_attribute	9, 2	@ Tag_THUMB_ISA_use
	.fpu	vfpv3-d16
	.eabi_attribute	34, 1	@ Tag_CPU_unaligned_access
	.eabi_attribute	15, 1	@ Tag_ABI_PCS_RW_data
	.eabi_attribute	16, 1	@ Tag_ABI_PCS_RO_data
	.eabi_attribute	17, 2	@ Tag_ABI_PCS_GOT_use
	.eabi_attribute	20, 1	@ Tag_ABI_FP_denormal
	.eabi_attribute	21, 0	@ Tag_ABI_FP_exceptions
	.eabi_attribute	23, 3	@ Tag_ABI_FP_number_model
	.eabi_attribute	24, 1	@ Tag_ABI_align_needed
	.eabi_attribute	25, 1	@ Tag_ABI_align_preserved
	.eabi_attribute	28, 1	@ Tag_ABI_VFP_args
	.eabi_attribute	38, 1	@ Tag_ABI_FP_16bit_format
	.eabi_attribute	18, 4	@ Tag_ABI_PCS_wchar_t
	.eabi_attribute	26, 2	@ Tag_ABI_enum_size
	.eabi_attribute	14, 0	@ Tag_ABI_PCS_R9_use
	.file	"probe.c"
	.globl	w1415_probe_norm                @ -- Begin function w1415_probe_norm
	.p2align	2
	.type	w1415_probe_norm,%function
	.code	32                              @ @w1415_probe_norm
w1415_probe_norm:
	.fnstart
@ %bb.0:
	.save	{r4, r5, r6, r7, r8, r9, r10, r11, lr}
	push	{r4, r5, r6, r7, r8, r9, r10, r11, lr}
	.pad	#56
	sub	sp, sp, #56
	ldr	r3, [r0, #68]
	add	lr, r0, #16
	ldm	r0, {r1, r2, r7}
	str	r3, [sp, #12]                   @ 4-byte Spill
	adds	r3, r1, r3, lsr #25
	adc	r11, r2, #0
	ldr	r6, [r0, #12]
	ldm	lr, {r5, r8, lr}
	adds	r4, r7, r11, lsr #26
	adc	r1, r6, #0
	str	r1, [sp, #8]                    @ 4-byte Spill
	and	r2, r4, r3
	ldr	r12, [r0, #28]
	adds	r1, r5, r1, lsr #26
	str	r1, [sp, #28]                   @ 4-byte Spill
	and	r5, r2, r1
	adc	r1, r8, #0
	str	r1, [sp]                        @ 4-byte Spill
	adds	r1, lr, r1, lsr #26
	add	lr, r0, #32
	str	r4, [sp, #24]                   @ 4-byte Spill
	adc	r6, r12, #0
	str	r3, [sp, #20]                   @ 4-byte Spill
	and	r4, r5, r1
	ldm	lr, {r3, r5, r7, r12, lr}
	str	r1, [sp, #32]                   @ 4-byte Spill
	adds	r1, r3, r6, lsr #26
	and	r3, r4, r1
	adc	r4, r5, #0
	str	r1, [sp, #36]                   @ 4-byte Spill
	adds	r1, r7, r4, lsr #26
	ldr	r9, [r0, #52]
	adc	r7, r12, #0
	str	r1, [sp, #44]                   @ 4-byte Spill
	and	r3, r3, r1
	ldr	r8, [r0, #56]
	adds	r1, lr, r7, lsr #26
	ldr	r10, [r0, #60]
	adc	r5, r9, #0
	str	r1, [sp, #40]                   @ 4-byte Spill
	and	r1, r3, r1
	ldr	r3, [r0, #64]
	adds	r2, r8, r5, lsr #26
	str	r2, [sp, #48]                   @ 4-byte Spill
	and	r1, r1, r2
	adc	r2, r10, #0
	ldr	r9, [sp, #8]                    @ 4-byte Reload
	adds	r3, r3, r2, lsr #26
	str	r3, [sp, #52]                   @ 4-byte Spill
	mvn	r1, r1
	ldr	lr, [sp]                        @ 4-byte Reload
	mvn	r3, r3
	orr	r1, r3, r1
	and	r3, r9, r11
	bic	r2, r2, #-67108864
	and	r3, r3, lr
	str	r2, [sp, #16]                   @ 4-byte Spill
	and	r3, r3, r6
	str	r6, [sp, #4]                    @ 4-byte Spill
	and	r3, r3, r4
	mvn	r6, #-33554432
	and	r3, r3, r7
	bic	r7, r7, #-67108864
	and	r3, r3, r5
	bic	r5, r5, #-67108864
	and	r2, r3, r2
	mvn	r3, #-67108864
	eor	r2, r2, r3
	ldr	r3, [sp, #12]                   @ 4-byte Reload
	bic	r3, r3, #-33554432
	adc	r3, r3, #0
	str	r3, [sp, #12]                   @ 4-byte Spill
	eor	r6, r3, r6
	orr	r2, r6, r2
	orr	r1, r1, r2
	bic	r2, r11, #-67108864
	clz	r1, r1
	lsr	r1, r1, #5
	orr	r1, r1, r3, lsr #25
	ldr	r3, [sp, #20]                   @ 4-byte Reload
	adds	r8, r1, r3
	ldr	r1, [sp, #24]                   @ 4-byte Reload
	adc	r2, r2, #0
	bic	r3, r9, #-67108864
	bic	r6, r2, #-67108864
	str	r8, [r0]
	adds	r10, r1, r2, lsr #26
	ldr	r1, [sp, #28]                   @ 4-byte Reload
	adc	r3, r3, #0
	bic	r2, lr, #-67108864
	bic	r12, r3, #-67108864
	stmib	r0, {r6, r10, r12}
	adds	r9, r1, r3, lsr #26
	ldr	r1, [sp, #4]                    @ 4-byte Reload
	adc	r2, r2, #0
	bic	r3, r2, #-67108864
	str	r3, [r0, #20]
	bic	r11, r1, #-67108864
	ldr	r1, [sp, #32]                   @ 4-byte Reload
	str	r9, [r0, #16]
	adds	r2, r1, r2, lsr #26
	str	r2, [r0, #24]
	adc	r11, r11, #0
	ldr	r2, [sp, #36]                   @ 4-byte Reload
	bic	r1, r11, #-67108864
	str	r1, [r0, #28]
	adds	r12, r2, r11, lsr #26
	bic	r1, r4, #-67108864
	adc	r1, r1, #0
	ldr	r2, [sp, #44]                   @ 4-byte Reload
	bic	r8, r1, #-67108864
	str	r12, [r0, #32]
	adds	r1, r2, r1, lsr #26
	ldr	r2, [sp, #40]                   @ 4-byte Reload
	adc	r7, r7, #0
	add	r12, r0, #40
	bic	r6, r7, #-67108864
	str	r8, [r0, #36]
	adds	r7, r2, r7, lsr #26
	ldr	r2, [sp, #48]                   @ 4-byte Reload
	adc	r5, r5, #0
	stm	r12, {r1, r6, r7}
	bic	r4, r5, #-67108864
	adds	r5, r2, r5, lsr #26
	ldr	r2, [sp, #16]                   @ 4-byte Reload
	ldr	r1, [sp, #52]                   @ 4-byte Reload
	adc	r2, r2, #0
	str	r4, [r0, #52]
	bic	r3, r2, #-67108864
	str	r3, [r0, #60]
	adds	r2, r1, r2, lsr #26
	ldr	r1, [sp, #12]                   @ 4-byte Reload
	str	r5, [r0, #56]
	adc	r1, r1, #0
	bic	r3, r1, #-33554432
	strd	r2, r3, [r0, #64]
	add	sp, sp, #56
	pop	{r4, r5, r6, r7, r8, r9, r10, r11, pc}
.Lfunc_end0:
	.size	w1415_probe_norm, .Lfunc_end0-w1415_probe_norm
	.cantunwind
	.fnend
                                        @ -- End function
	.globl	w1415_probe_nz                  @ -- Begin function w1415_probe_nz
	.p2align	2
	.type	w1415_probe_nz,%function
	.code	32                              @ @w1415_probe_nz
w1415_probe_nz:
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
.Lfunc_end1:
	.size	w1415_probe_nz, .Lfunc_end1-w1415_probe_nz
	.cantunwind
	.fnend
                                        @ -- End function
	.ident	"Ubuntu clang version 18.1.3 (1ubuntu1)"
	.section	".note.GNU-stack","",%progbits
	.addrsig
	.eabi_attribute	30, 1	@ Tag_ABI_optimization_goals
