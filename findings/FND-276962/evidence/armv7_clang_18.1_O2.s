// clang-18 --target=armv7-linux-gnueabihf -ffreestanding -nostdinc -isystem shim -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/include -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/src -I/home/marian/.hermes/cache/scratch/w1373/repo/src -S -o - scprobe.c -O2
// compiler: Ubuntu clang version 18.1.3 (1ubuntu1)
// source: rbitcoin-org/libsecp521r1 @ 5576d1da62415864b2046e0e208ad63f89d95258, unmodified p521/src/scalar_impl.h / field_impl.h via scprobe.c (or minimal mincmov.c)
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
	ldm	r0, {r1, r12}
	ldr	r3, [r0, #8]
	ldr	r5, [r0, #16]
	orr	r1, r3, r1
	ldr	r6, [r0, #24]
	orr	r1, r1, r5
	ldr	r3, [r0, #32]
	orr	r1, r1, r6
	ldr	r5, [r0, #40]
	orr	r1, r1, r3
	ldr	r6, [r0, #48]
	orr	r1, r1, r5
	ldr	r3, [r0, #56]
	orr	r1, r1, r6
	ldr	r2, [r0, #12]
	orr	r1, r1, r3
	ldr	r5, [r0, #64]
	ldr	r3, [r0, #20]
	orr	r2, r2, r12
	orr	r1, r1, r5
	ldr	lr, [r0, #52]
	orr	r2, r2, r3
	ldr	r4, [r0, #60]
	ldr	r6, [r0, #44]
	ldr	r5, [r0, #36]
	ldr	r3, [r0, #68]
	ldr	r0, [r0, #28]
	orr	r0, r2, r0
	orr	r0, r0, r5
	orr	r0, r0, r6
	orr	r0, r0, lr
	orr	r0, r0, r4
	orr	r0, r0, r3
	orr	r0, r0, r1
	clz	r0, r0
	lsr	r0, r0, #5
	pop	{r4, r5, r6, pc}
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
	ldr	r8, [r1, #64]
	sub	r3, r3, r2
	mvn	r2, #-134217725
	add	r3, r3, r2
	str	r3, [sp, #16]                   @ 4-byte Spill
	ldr	r3, [r1]
	str	r3, [sp, #116]                  @ 4-byte Spill
	ldr	r3, [r1, #4]
	str	r3, [sp, #112]                  @ 4-byte Spill
	ldr	r3, [r1, #8]
	str	r3, [sp, #108]                  @ 4-byte Spill
	ldr	r3, [r1, #12]
	str	r3, [sp, #100]                  @ 4-byte Spill
	ldr	r3, [r1, #16]
	str	r3, [sp, #92]                   @ 4-byte Spill
	ldr	r3, [r1, #20]
	str	r3, [sp, #88]                   @ 4-byte Spill
	ldr	r3, [r1, #24]
	str	r3, [sp, #84]                   @ 4-byte Spill
	ldr	r3, [r1, #28]
	str	r3, [sp, #76]                   @ 4-byte Spill
	ldr	r3, [r1, #80]
	str	r3, [sp, #104]                  @ 4-byte Spill
	ldr	r3, [r1, #32]
	str	r3, [sp, #60]                   @ 4-byte Spill
	ldr	r3, [r1, #36]
	str	r3, [sp, #52]                   @ 4-byte Spill
	ldr	r3, [r1, #40]
	str	r3, [sp, #44]                   @ 4-byte Spill
	ldr	r3, [r1, #44]
	str	r3, [sp, #36]                   @ 4-byte Spill
	ldr	r3, [r1, #48]
	str	r3, [sp, #28]                   @ 4-byte Spill
	ldr	r3, [r1, #52]
	str	r3, [sp, #24]                   @ 4-byte Spill
	ldr	r3, [r1, #56]
	str	r3, [sp, #12]                   @ 4-byte Spill
	ldr	r3, [r1, #60]
	ldr	r7, [r1, #68]
	ldr	r4, [r1, #72]
	ldr	r1, [r0]
	str	r1, [sp, #96]                   @ 4-byte Spill
	ldr	r1, [r0, #4]
	str	r1, [sp, #80]                   @ 4-byte Spill
	ldr	r1, [r0, #8]
	str	r1, [sp, #72]                   @ 4-byte Spill
	ldr	r1, [r0, #12]
	str	r1, [sp, #64]                   @ 4-byte Spill
	ldr	r1, [r0, #16]
	str	r1, [sp, #56]                   @ 4-byte Spill
	ldr	r1, [r0, #20]
	str	r1, [sp, #48]                   @ 4-byte Spill
	ldr	r1, [r0, #24]
	str	r1, [sp, #40]                   @ 4-byte Spill
	ldr	r1, [r0, #28]
	str	r1, [sp, #32]                   @ 4-byte Spill
	ldr	r1, [r0, #80]
	str	r1, [sp, #68]                   @ 4-byte Spill
	ldr	r1, [r0, #32]
	str	r1, [sp, #20]                   @ 4-byte Spill
	ldr	r1, [r0, #36]
	str	r3, [sp, #4]                    @ 4-byte Spill
	str	r1, [sp, #8]                    @ 4-byte Spill
	ldr	r11, [r0, #40]
	ldr	r9, [r0, #44]
	ldr	r6, [r0, #48]
	ldr	r5, [r0, #52]
	ldr	lr, [r0, #56]
	ldr	r12, [r0, #60]
	ldr	r3, [r0, #64]
	ldr	r1, [r0, #68]
	ldr	r0, [r0, #72]
	ldr	r10, [sp, #16]                  @ 4-byte Reload
	sub	r0, r4, r0
	add	r4, sp, #120
	add	r0, r0, r2
	str	r0, [sp, #192]
	sub	r0, r7, r1
	ldr	r1, [sp, #8]                    @ 4-byte Reload
	add	r0, r0, r2
	str	r0, [sp, #188]
	sub	r0, r8, r3
	ldr	r3, [sp, #96]                   @ 4-byte Reload
	add	r0, r0, r2
	str	r0, [sp, #184]
	ldr	r0, [sp, #4]                    @ 4-byte Reload
	movw	r8, #65535
	movt	r8, #31
	mov	r7, #0
	sub	r0, r0, r12
	str	r10, [sp, #196]
	add	r0, r0, r2
	str	r0, [sp, #180]
	ldr	r0, [sp, #12]                   @ 4-byte Reload
	sub	r0, r0, lr
	add	r0, r0, r2
	str	r0, [sp, #176]
	ldr	r0, [sp, #24]                   @ 4-byte Reload
	sub	r0, r0, r5
	mvn	r5, #-33554432
	add	r0, r0, r2
	str	r0, [sp, #172]
	ldr	r0, [sp, #28]                   @ 4-byte Reload
	sub	r0, r0, r6
	add	r0, r0, r2
	str	r0, [sp, #168]
	ldr	r0, [sp, #36]                   @ 4-byte Reload
	sub	r0, r0, r9
	add	r0, r0, r2
	str	r0, [sp, #164]
	ldr	r0, [sp, #44]                   @ 4-byte Reload
	sub	r0, r0, r11
	add	r0, r0, r2
	str	r0, [sp, #160]
	ldr	r0, [sp, #52]                   @ 4-byte Reload
	sub	r0, r0, r1
	ldr	r1, [sp, #20]                   @ 4-byte Reload
	add	r0, r0, r2
	str	r0, [sp, #156]
	ldr	r0, [sp, #60]                   @ 4-byte Reload
	sub	r0, r0, r1
	ldr	r1, [sp, #32]                   @ 4-byte Reload
	add	r0, r0, r2
	str	r0, [sp, #152]
	ldr	r0, [sp, #76]                   @ 4-byte Reload
	sub	r0, r0, r1
	ldr	r1, [sp, #40]                   @ 4-byte Reload
	add	r0, r0, r2
	str	r0, [sp, #148]
	ldr	r0, [sp, #84]                   @ 4-byte Reload
	sub	r0, r0, r1
	ldr	r1, [sp, #48]                   @ 4-byte Reload
	add	r0, r0, r2
	str	r0, [sp, #144]
	ldr	r0, [sp, #88]                   @ 4-byte Reload
	sub	r0, r0, r1
	ldr	r1, [sp, #56]                   @ 4-byte Reload
	add	r0, r0, r2
	str	r0, [sp, #140]
	ldr	r0, [sp, #92]                   @ 4-byte Reload
	sub	r0, r0, r1
	ldr	r1, [sp, #64]                   @ 4-byte Reload
	add	r0, r0, r2
	str	r0, [sp, #136]
	ldr	r0, [sp, #100]                  @ 4-byte Reload
	sub	r0, r0, r1
	ldr	r1, [sp, #72]                   @ 4-byte Reload
	add	r0, r0, r2
	str	r0, [sp, #132]
	ldr	r0, [sp, #108]                  @ 4-byte Reload
	sub	r0, r0, r1
	ldr	r1, [sp, #80]                   @ 4-byte Reload
	add	r0, r0, r2
	str	r0, [sp, #128]
	ldr	r0, [sp, #112]                  @ 4-byte Reload
	sub	r0, r0, r1
	ldr	r1, [sp, #68]                   @ 4-byte Reload
	add	r0, r0, r2
	str	r0, [sp, #124]
	ldr	r0, [sp, #104]                  @ 4-byte Reload
	sub	r0, r0, r1
	movw	r1, #65532
	movt	r1, #127
	add	r0, r0, r1
	mov	r1, r0
	bfc	r1, #21, #11
	str	r1, [sp, #200]
	ldr	r1, [sp, #116]                  @ 4-byte Reload
	sub	r1, r1, r3
	add	r0, r1, r0, lsr #21
	mov	r1, #0
	add	r0, r0, r2
	str	r0, [sp, #120]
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
	ldr	r6, [sp, #200]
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
	add	sp, sp, #204
	pop	{r4, r5, r6, r7, r8, r9, r10, r11, pc}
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
	ldr	r3, [sp]
	ldm	r0, {r4, r5, r9}
	rsbs	r12, r3, #0
	ldr	r7, [r1]
	sbc	lr, r2, r3, asr #31
	subs	r2, r3, #1
	asr	r3, r3, #31
	and	r4, r2, r4
	and	r7, r7, r12
	ldr	r6, [r1, #4]
	orr	r4, r7, r4
	sbc	r3, r3, #0
	str	r4, [r0]
	and	r4, r6, lr
	and	r5, r3, r5
	orr	r4, r4, r5
	str	r4, [r0, #4]
	ldr	r5, [r1, #8]
	and	r4, r9, r2
	ldr	r8, [r0, #12]
	and	r5, r5, r12
	ldr	r7, [r0, #44]
	orr	r4, r5, r4
	str	r4, [r0, #8]
	ldr	r4, [r1, #12]
	and	r5, r8, r3
	and	r7, r7, r3
	and	r4, r4, lr
	orr	r4, r4, r5
	ldr	r5, [r0, #16]
	str	r4, [r0, #12]
	and	r4, r5, r2
	ldr	r5, [r1, #16]
	and	r5, r5, r12
	orr	r4, r5, r4
	ldr	r5, [r1, #20]
	str	r4, [r0, #16]
	and	r4, r5, lr
	ldr	r5, [r0, #20]
	and	r5, r5, r3
	orr	r4, r4, r5
	ldr	r5, [r0, #24]
	str	r4, [r0, #20]
	and	r4, r5, r2
	ldr	r5, [r1, #24]
	and	r5, r5, r12
	orr	r4, r5, r4
	ldr	r5, [r1, #28]
	str	r4, [r0, #24]
	and	r4, r5, lr
	ldr	r5, [r0, #28]
	and	r5, r5, r3
	orr	r4, r4, r5
	ldr	r5, [r0, #32]
	str	r4, [r0, #28]
	and	r4, r5, r2
	ldr	r5, [r1, #32]
	ldr	r6, [r1, #36]
	and	r5, r5, r12
	orr	r4, r5, r4
	ldr	r5, [r0, #36]
	str	r4, [r0, #32]
	and	r4, r6, lr
	and	r5, r5, r3
	ldr	r6, [r0, #40]
	orr	r4, r4, r5
	str	r4, [r0, #36]
	ldr	r5, [r1, #44]
	ldr	r4, [r1, #40]
	and	r5, r5, lr
	orr	r5, r5, r7
	str	r5, [r0, #44]
	and	r5, r6, r2
	and	r4, r4, r12
	orr	r4, r4, r5
	str	r4, [r0, #40]
	ldr	r5, [r1, #52]
	ldr	r7, [r0, #52]
	ldr	r4, [r1, #48]
	and	r5, r5, lr
	and	r7, r7, r3
	ldr	r6, [r0, #48]
	orr	r5, r5, r7
	str	r5, [r0, #52]
	and	r5, r6, r2
	and	r4, r4, r12
	orr	r4, r4, r5
	str	r4, [r0, #48]
	ldr	r5, [r1, #60]
	ldr	r7, [r0, #60]
	ldr	r4, [r1, #56]
	and	r5, r5, lr
	and	r7, r7, r3
	ldr	r6, [r0, #56]
	orr	r5, r5, r7
	str	r5, [r0, #60]
	and	r5, r6, r2
	and	r4, r4, r12
	orr	r4, r4, r5
	str	r4, [r0, #56]
	ldrd	r4, r5, [r1, #64]
	and	r1, r5, lr
	ldrd	r6, r7, [r0, #64]
	and	r3, r7, r3
	orr	r1, r1, r3
	and	r3, r4, r12
	and	r2, r6, r2
	orr	r2, r3, r2
	str	r2, [r0, #64]
	str	r1, [r0, #68]
	add	sp, sp, #4
	pop	{r4, r5, r6, r7, r8, r9, r11, pc}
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
	.save	{r4, r5, r6, r7, r8, r9, r11, lr}
	push	{r4, r5, r6, r7, r8, r9, r11, lr}
	add	r7, r2, #8
	ldr	lr, [r2]
	ldr	r5, [r2, #24]
	orr	r0, r1, r0
	ldm	r7, {r3, r4, r7}
	clz	r0, r0
	orr	r3, r3, lr
	ldr	r6, [r2, #32]
	orr	r3, r3, r7
	ldr	r7, [r2, #40]
	orr	r3, r3, r5
	ldr	r5, [r2, #48]
	orr	r3, r3, r6
	ldr	r6, [r2, #56]
	orr	r3, r3, r7
	ldr	r12, [r2, #4]
	orr	r3, r3, r5
	ldr	r7, [r2, #64]
	orr	r3, r3, r6
	ldr	r6, [r2, #20]
	orr	r3, r3, r7
	orr	r7, r4, r12
	orr	r7, r7, r6
	ldr	r8, [r2, #52]
	ldr	r9, [r2, #60]
	lsr	r0, r0, #5
	ldr	r5, [r2, #44]
	ldr	r4, [r2, #36]
	ldr	r6, [r2, #68]
	ldr	r2, [r2, #28]
	orr	r2, r7, r2
	orr	r2, r2, r4
	orr	r2, r2, r5
	orr	r2, r2, r8
	orr	r2, r2, r9
	orr	r2, r2, r6
	orrs	r2, r2, r3
	movwne	r2, #1
	and	r0, r0, r2
	pop	{r4, r5, r6, r7, r8, r9, r11, pc}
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
	mov	r2, #0
	mov	lr, #0
.LBB5_1:                                @ =>This Inner Loop Header: Depth=1
	ldrb	r12, [r0, -r2]
	ldrb	r3, [r1, -r2]
	sub	r2, r2, #1
	cmn	r2, #66
	eor	r3, r3, r12
	orr	lr, r3, lr
	bne	.LBB5_1
@ %bb.2:
	clz	r0, lr
	lsr	r0, r0, #5
	pop	{r11, pc}
.Lfunc_end5:
	.size	w1432_r_eq, .Lfunc_end5-w1432_r_eq
	.cantunwind
	.fnend
                                        @ -- End function
	.ident	"Ubuntu clang version 18.1.3 (1ubuntu1)"
	.section	".note.GNU-stack","",%progbits
	.addrsig
	.eabi_attribute	30, 1	@ Tag_ABI_optimization_goals
