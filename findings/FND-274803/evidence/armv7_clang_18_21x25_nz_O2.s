// armv7_clang_18_21x25_nz_O2
// compiler: Ubuntu clang version 18.1.3 (1ubuntu1)
// cmd: clang-18 -ffreestanding -nostdinc -isystem /home/marian/.hermes/cache/scratch/w1392/shimc --target=armv7-linux-gnueabihf -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/include -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/src -I/home/marian/.hermes/cache/scratch/w1373/repo/src -DSECP521R1_BUILD -DSECP256K1_BUILD -S -o - /home/marian/.hermes/cache/scratch/w1415/probe.c -O2
// source: rbitcoin-org/libsecp521r1 @ 5576d1da62415864b2046e0e208ad63f89d95258 (unmodified p521/src/field_*_impl.h via probe.c)
// rc=0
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
	.pad	#132
	sub	sp, sp, #132
	ldr	r1, [r0, #32]
	add	r7, r0, #44
	str	r1, [sp, #28]                   @ 4-byte Spill
	add	r11, r0, #8
	ldr	r1, [r0, #36]
	str	r1, [sp, #36]                   @ 4-byte Spill
	ldr	r1, [r0, #40]
	str	r1, [sp, #40]                   @ 4-byte Spill
	ldm	r7, {r1, r6, r7}
	str	r7, [sp, #100]
	add	r7, r0, #64
	ldr	r2, [r0, #56]
	str	r1, [sp, #92]
	ldr	r1, [r0, #28]
	str	r1, [sp, #4]                    @ 4-byte Spill
	str	r6, [sp, #96]
	str	r2, [sp, #104]
	ldm	r7, {r2, r6, r7}
	ldr	r1, [r0, #80]
	ldr	r12, [r0, #60]
	ldm	r0, {r4, lr}
	str	r12, [sp, #108]
	add	r12, sp, #112
	stm	r12, {r2, r6, r7}
	add	r2, r4, r1, lsr #21
	bfc	r1, #21, #11
	str	r1, [sp, #128]
	bic	r1, r2, #-33554432
	str	r2, [sp, #44]                   @ 4-byte Spill
	add	r2, lr, r2, lsr #25
	ldm	r11, {r5, r8, r11}
	str	r1, [sp, #48]
	bic	r1, r2, #-33554432
	str	r2, [sp, #32]                   @ 4-byte Spill
	add	r2, r5, r2, lsr #25
	str	r1, [sp, #52]
	bic	r1, r2, #-33554432
	str	r2, [sp, #24]                   @ 4-byte Spill
	add	r2, r8, r2, lsr #25
	str	r1, [sp, #56]
	bic	r1, r2, #-33554432
	str	r2, [sp, #20]                   @ 4-byte Spill
	add	r2, r11, r2, lsr #25
	ldr	r10, [r0, #20]
	str	r1, [sp, #60]
	bic	r1, r2, #-33554432
	str	r2, [sp, #16]                   @ 4-byte Spill
	add	r2, r10, r2, lsr #25
	ldr	r9, [r0, #24]
	str	r1, [sp, #64]
	bic	r1, r2, #-33554432
	str	r2, [sp, #12]                   @ 4-byte Spill
	add	r2, r9, r2, lsr #25
	str	r1, [sp, #68]
	bic	r1, r2, #-33554432
	str	r1, [sp, #72]
	ldr	r1, [sp, #4]                    @ 4-byte Reload
	str	r2, [sp, #8]                    @ 4-byte Spill
	add	r2, r1, r2, lsr #25
	str	r2, [sp, #4]                    @ 4-byte Spill
	bic	r1, r2, #-33554432
	str	r1, [sp, #76]
	ldr	r1, [sp, #28]                   @ 4-byte Reload
	ldr	r3, [r0, #76]
	add	r2, r1, r2, lsr #25
	str	r3, [sp, #124]
	bic	r1, r2, #-33554432
	str	r1, [sp, #80]
	ldr	r1, [sp, #36]                   @ 4-byte Reload
	str	r2, [sp, #28]                   @ 4-byte Spill
	add	r10, r1, r2, lsr #25
	ldr	r6, [sp, #116]
	bic	r1, r10, #-33554432
	str	r1, [sp, #84]
	ldr	r1, [sp, #40]                   @ 4-byte Reload
	ldr	r7, [sp, #32]                   @ 4-byte Reload
	add	r9, r1, r10, lsr #25
	ldr	r1, [sp, #92]
	bic	r2, r9, #-33554432
	str	r2, [sp, #88]
	add	r8, r1, r9, lsr #25
	bic	r1, r8, #-33554432
	str	r1, [sp, #92]
	ldr	r1, [sp, #96]
	add	lr, r1, r8, lsr #25
	bic	r1, lr, #-33554432
	str	r1, [sp, #96]
	ldr	r1, [sp, #100]
	add	r12, r1, lr, lsr #25
	bic	r1, r12, #-33554432
	str	r1, [sp, #100]
	ldr	r1, [sp, #104]
	add	r3, r1, r12, lsr #25
	bic	r1, r3, #-33554432
	str	r1, [sp, #104]
	ldr	r1, [sp, #108]
	add	r1, r1, r3, lsr #25
	bic	r2, r1, #-33554432
	str	r2, [sp, #108]
	ldr	r2, [sp, #112]
	add	r2, r2, r1, lsr #25
	bic	r11, r2, #-33554432
	str	r11, [sp, #112]
	add	r6, r6, r2, lsr #25
	bic	r5, r6, #-33554432
	str	r5, [sp, #116]
	ldr	r5, [sp, #120]
	ldr	r11, [sp, #116]
	add	r5, r5, r6, lsr #25
	bic	r4, r5, #-33554432
	str	r4, [sp, #120]
	ldr	r4, [sp, #44]                   @ 4-byte Reload
	and	r4, r4, r7
	ldr	r7, [sp, #24]                   @ 4-byte Reload
	and	r4, r7, r4
	ldr	r7, [sp, #20]                   @ 4-byte Reload
	and	r4, r7, r4
	ldr	r7, [sp, #16]                   @ 4-byte Reload
	and	r4, r4, r7
	ldr	r7, [sp, #12]                   @ 4-byte Reload
	and	r4, r7, r4
	ldr	r7, [sp, #8]                    @ 4-byte Reload
	and	r4, r7, r4
	ldr	r7, [sp, #4]                    @ 4-byte Reload
	and	r4, r4, r7
	ldr	r7, [sp, #28]                   @ 4-byte Reload
	and	r4, r7, r4
	and	r4, r10, r4
	ldr	r10, [sp, #120]
	and	r4, r4, r9
	and	r4, r8, r4
	and	r7, lr, r4
	ldr	r4, [sp, #124]
	and	r7, r7, r12
	and	r3, r3, r7
	ldr	r7, [sp, #128]
	and	r1, r1, r3
	add	r3, r4, r5, lsr #25
	and	r1, r1, r2
	bic	r4, r3, #-33554432
	and	r1, r6, r1
	add	lr, r7, r3, lsr #25
	and	r1, r5, r1
	movw	r3, #65535
	movt	r3, #31
	and	r1, r1, r4
	mvn	r5, #-33554432
	eor	r1, r1, r5
	eor	r3, lr, r3
	ldr	r2, [sp, #48]
	orrs	r1, r1, r3
	lsr	r3, lr, #21
	mov	r1, #1
	orreq	r3, r1, lr, lsr #21
	add	r1, r3, r2
	ldr	r6, [sp, #52]
	bic	r2, r1, #-33554432
	str	r2, [sp, #44]                   @ 4-byte Spill
	str	r2, [sp, #48]
	add	r1, r6, r1, lsr #25
	ldr	r2, [sp, #56]
	bic	r3, r1, #-33554432
	str	r3, [sp, #40]                   @ 4-byte Spill
	add	r1, r2, r1, lsr #25
	ldr	r2, [sp, #60]
	str	r3, [sp, #52]
	bic	r3, r1, #-33554432
	add	r1, r2, r1, lsr #25
	ldr	r2, [sp, #64]
	str	r3, [sp, #36]                   @ 4-byte Spill
	str	r3, [sp, #56]
	bic	r3, r1, #-33554432
	add	r1, r2, r1, lsr #25
	ldr	r2, [sp, #68]
	str	r4, [sp, #124]
	add	r2, r2, r1, lsr #25
	bic	r1, r1, #-33554432
	str	r1, [sp, #28]                   @ 4-byte Spill
	str	r1, [sp, #64]
	ldr	r1, [sp, #72]
	str	r3, [sp, #32]                   @ 4-byte Spill
	add	r1, r1, r2, lsr #25
	bic	r2, r2, #-33554432
	str	r2, [sp, #24]                   @ 4-byte Spill
	str	r2, [sp, #68]
	ldr	r2, [sp, #76]
	str	r3, [sp, #60]
	add	r2, r2, r1, lsr #25
	bic	r1, r1, #-33554432
	str	r1, [sp, #20]                   @ 4-byte Spill
	str	r1, [sp, #72]
	ldr	r1, [sp, #80]
	ldr	r9, [sp, #124]
	add	r1, r1, r2, lsr #25
	bic	r2, r2, #-33554432
	str	r2, [sp, #16]                   @ 4-byte Spill
	bic	r8, r1, #-33554432
	str	r2, [sp, #76]
	ldr	r2, [sp, #84]
	str	r8, [r0, #32]
	add	r2, r2, r1, lsr #25
	ldr	r1, [sp, #88]
	bic	r7, r2, #-33554432
	str	r7, [r0, #36]
	add	r1, r1, r2, lsr #25
	ldr	r2, [sp, #92]
	bic	r6, r1, #-33554432
	str	r6, [r0, #40]
	add	r2, r2, r1, lsr #25
	ldr	r1, [sp, #96]
	bic	r5, r2, #-33554432
	str	r5, [r0, #44]
	add	r1, r1, r2, lsr #25
	ldr	r2, [sp, #100]
	bic	r4, r1, #-33554432
	str	r4, [sp, #96]
	add	r2, r2, r1, lsr #25
	ldr	r1, [sp, #104]
	bic	r12, r2, #-33554432
	str	r4, [r0, #48]
	add	r1, r1, r2, lsr #25
	ldr	r2, [sp, #108]
	bic	r3, r1, #-33554432
	add	r4, sp, #48
	add	r2, r2, r1, lsr #25
	ldr	r1, [sp, #112]
	str	r12, [r0, #52]
	add	r1, r1, r2, lsr #25
	bic	r2, r2, #-33554432
	str	r2, [sp, #108]
	add	r11, r11, r1, lsr #25
	bic	r1, r1, #-33554432
	str	r1, [sp, #112]
	str	r1, [r0, #64]
	add	r10, r10, r11, lsr #25
	ldr	r1, [sp, #44]                   @ 4-byte Reload
	bic	r11, r11, #-33554432
	str	r1, [r0]
	add	r9, r9, r10, lsr #25
	ldr	r1, [sp, #40]                   @ 4-byte Reload
	bic	r10, r10, #-33554432
	str	r1, [r0, #4]
	add	lr, lr, r9, lsr #25
	ldr	r1, [sp, #36]                   @ 4-byte Reload
	bic	r9, r9, #-33554432
	str	r1, [r0, #8]
	bfc	lr, #21, #11
	ldr	r1, [sp, #32]                   @ 4-byte Reload
	str	r1, [r0, #12]
	ldr	r1, [sp, #28]                   @ 4-byte Reload
	str	r1, [r0, #16]
	ldr	r1, [sp, #24]                   @ 4-byte Reload
	str	r1, [r0, #20]
	ldr	r1, [sp, #20]                   @ 4-byte Reload
	str	r1, [r0, #24]
	ldr	r1, [sp, #16]                   @ 4-byte Reload
	str	r2, [r0, #60]
	mov	r2, #84
	str	r1, [r0, #28]
	mov	r1, #0
	str	r11, [r0, #68]
	str	r10, [r0, #72]
	str	r9, [r0, #76]
	str	lr, [r0, #80]
	str	r3, [r0, #56]
	mov	r0, r4
	str	r8, [sp, #80]
	str	r7, [sp, #84]
	str	r6, [sp, #88]
	str	r5, [sp, #92]
	str	r12, [sp, #100]
	str	r3, [sp, #104]
	str	r11, [sp, #116]
	str	r10, [sp, #120]
	str	r9, [sp, #124]
	str	lr, [sp, #128]
	bl	memset
	@APP
	@NO_APP
	add	sp, sp, #132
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
	.pad	#92
	sub	sp, sp, #92
	ldmib	r0, {r2, r3, r7}
	add	r12, r0, #40
	ldr	r1, [r0]
	str	r7, [sp, #20]
	add	r7, r0, #64
	str	r1, [sp, #4]                    @ 4-byte Spill
	str	r2, [sp, #12]
	str	r3, [sp, #16]
	ldr	r2, [r0, #32]
	ldr	r3, [r0, #36]
	ldm	r12, {r1, r8, r9, r10, r11, r12}
	ldr	r6, [r0, #16]
	str	r2, [sp, #40]
	str	r3, [sp, #44]
	str	r1, [sp, #48]
	ldm	r7, {r1, r2, r3, r7}
	ldr	r5, [r0, #20]
	ldr	r4, [r0, #24]
	ldr	lr, [r0, #28]
	str	r6, [sp, #24]
	ldr	r6, [r0, #80]
	add	r0, sp, #52
	stm	r0, {r8, r9, r10, r11, r12}
	add	r0, sp, #72
	movw	r8, #65535
	stm	r0, {r1, r2, r3, r7}
	mov	r1, #0
	movt	r8, #31
	ldr	r0, [sp, #4]                    @ 4-byte Reload
	mov	r7, #0
	str	r4, [sp, #32]
	add	r4, sp, #8
	add	r0, r0, r6, lsr #21
	str	r5, [sp, #28]
	mvn	r5, #-33554432
	bfc	r6, #21, #11
	str	lr, [sp, #36]
	str	r6, [sp, #88]
	str	r0, [sp, #8]
.LBB1_1:                                @ =>This Inner Loop Header: Depth=1
	sub	r2, r4, r1, lsl #2
	bic	r6, r0, #-33554432
	str	r6, [r4, -r1, lsl #2]
	sub	r1, r1, #1
	and	r5, r5, r6
	ldr	r3, [r2, #4]
	orr	r7, r6, r7
	cmn	r1, #20
	add	r0, r3, r0, lsr #25
	str	r0, [r2, #4]
	bne	.LBB1_1
@ %bb.2:
	mov	r0, r4
	mov	r1, #0
	mov	r2, #84
	ldr	r6, [sp, #88]
	bl	memset
	mvn	r0, #-33554432
	eor	r1, r6, r8
	eor	r0, r5, r0
	@APP
	@NO_APP
	orr	r0, r0, r1
	orr	r1, r6, r7
	clz	r0, r0
	clz	r1, r1
	lsr	r0, r0, #5
	lsr	r1, r1, #5
	orr	r0, r1, r0
	add	sp, sp, #92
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
