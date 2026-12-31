	.arch armv6-m
	.fpu softvfp
	.eabi_attribute 20, 1
	.eabi_attribute 21, 1
	.eabi_attribute 23, 3
	.eabi_attribute 24, 1
	.eabi_attribute 25, 1
	.eabi_attribute 26, 1
	.eabi_attribute 30, 2
	.eabi_attribute 34, 0
	.eabi_attribute 18, 4
	.file	"wrap4.c"
	.text
	.align	1
	.p2align 2,,3
	.global	w1735_norm
	.syntax unified
	.code	16
	.thumb_func
	.type	w1735_norm, %function
w1735_norm:
	@ args = 0, pretend = 0, frame = 144
	@ frame_needed = 0, uses_anonymous_args = 0
	push	{r4, r5, r6, r7, lr}
	mov	lr, fp
	mov	r7, r10
	mov	r6, r9
	mov	r5, r8
	push	{r5, r6, r7, lr}
	sub	sp, sp, #148
	add	r4, sp, #60
	mov	fp, r0
	movs	r1, r0
	movs	r2, #84
	movs	r0, r4
	bl	memcpy
	ldr	r1, [r4, #80]
	ldr	r3, [sp, #60]
	lsrs	r2, r1, #21
	ldr	r0, [r4, #4]
	adds	r2, r2, r3
	lsrs	r3, r2, #25
	adds	r3, r3, r0
	lsrs	r0, r3, #25
	lsls	r2, r2, #7
	lsls	r3, r3, #7
	lsrs	r2, r2, #7
	lsrs	r3, r3, #7
	mov	r10, r2
	mov	r9, r3
	ldr	r2, [r4, #8]
	mov	r3, r10
	adds	r0, r0, r2
	mov	r2, r9
	ldr	r5, [r4, #12]
	ands	r3, r2
	lsrs	r2, r0, #25
	lsls	r0, r0, #7
	adds	r2, r2, r5
	lsrs	r0, r0, #7
	ldr	r5, [r4, #16]
	mov	r8, r0
	ands	r3, r0
	lsrs	r0, r2, #25
	lsls	r2, r2, #7
	adds	r0, r0, r5
	lsrs	r2, r2, #7
	ldr	r5, [r4, #20]
	str	r2, [sp, #4]
	ands	r3, r2
	lsrs	r2, r0, #25
	lsls	r0, r0, #7
	adds	r2, r2, r5
	lsrs	r5, r0, #7
	str	r5, [sp, #8]
	ands	r3, r5
	ldr	r5, [r4, #24]
	lsrs	r0, r2, #25
	adds	r0, r0, r5
	lsls	r2, r2, #7
	ldr	r5, [r4, #28]
	lsrs	r6, r2, #7
	lsrs	r2, r0, #25
	adds	r2, r2, r5
	lsls	r0, r0, #7
	ldr	r5, [r4, #32]
	lsrs	r7, r0, #7
	ands	r3, r6
	lsrs	r0, r2, #25
	lsls	r2, r2, #7
	adds	r0, r0, r5
	lsrs	r2, r2, #7
	ldr	r5, [r4, #36]
	ands	r3, r7
	str	r2, [sp, #20]
	ands	r3, r2
	lsrs	r2, r0, #25
	lsls	r0, r0, #7
	adds	r2, r2, r5
	lsrs	r5, r0, #7
	str	r5, [sp, #24]
	ands	r3, r5
	ldr	r5, [r4, #40]
	lsrs	r0, r2, #25
	adds	r0, r0, r5
	lsls	r2, r2, #7
	ldr	r5, [r4, #44]
	str	r6, [sp, #12]
	lsrs	r6, r2, #7
	lsrs	r2, r0, #25
	adds	r2, r2, r5
	lsls	r0, r0, #7
	ldr	r5, [r4, #48]
	str	r7, [sp, #16]
	ands	r3, r6
	lsrs	r7, r0, #7
	lsrs	r0, r2, #25
	lsls	r2, r2, #7
	adds	r0, r0, r5
	lsrs	r2, r2, #7
	ldr	r5, [r4, #52]
	ands	r3, r7
	str	r2, [sp, #36]
	ands	r3, r2
	lsrs	r2, r0, #25
	lsls	r0, r0, #7
	adds	r2, r2, r5
	lsrs	r5, r0, #7
	str	r5, [sp, #40]
	ands	r3, r5
	ldr	r5, [r4, #56]
	lsrs	r0, r2, #25
	adds	r0, r0, r5
	lsls	r2, r2, #7
	ldr	r5, [r4, #60]
	str	r6, [sp, #28]
	lsrs	r6, r2, #7
	lsrs	r2, r0, #25
	lsls	r0, r0, #7
	str	r7, [sp, #32]
	adds	r2, r2, r5
	lsrs	r7, r0, #7
	ands	r3, r6
	ldr	r0, [r4, #64]
	str	r7, [sp, #48]
	ands	r3, r7
	lsrs	r7, r2, #25
	lsls	r2, r2, #7
	lsrs	r2, r2, #7
	adds	r7, r7, r0
	str	r2, [sp, #52]
	ands	r3, r2
	ldr	r2, [r4, #68]
	str	r6, [sp, #44]
	lsrs	r6, r7, #25
	adds	r6, r6, r2
	ldr	r2, [r4, #72]
	lsrs	r5, r6, #25
	adds	r5, r5, r2
	lsls	r7, r7, #7
	ldr	r2, [r4, #76]
	lsrs	r7, r7, #7
	lsrs	r0, r5, #25
	lsls	r6, r6, #7
	lsrs	r6, r6, #7
	ands	r3, r7
	adds	r0, r0, r2
	lsls	r5, r5, #7
	lsls	r1, r1, #11
	lsrs	r5, r5, #7
	lsrs	r2, r0, #25
	ands	r3, r6
	lsls	r0, r0, #7
	lsrs	r1, r1, #11
	adds	r1, r1, r2
	ands	r3, r5
	lsrs	r2, r0, #7
	str	r2, [sp]
	ands	r3, r2
	ldr	r2, .L3
	mov	ip, r2
	add	r3, r3, ip
	rsbs	r2, r3, #0
	adcs	r3, r3, r2
	ldr	r2, .L3+4
	adds	r2, r1, r2
	movs	r0, r2
	rsbs	r2, r0, #0
	adcs	r2, r2, r0
	ldr	r0, [sp, #4]
	ands	r2, r3
	mov	ip, r0
	lsrs	r3, r1, #21
	orrs	r2, r3
	add	r2, r2, r10
	lsrs	r3, r2, #25
	lsls	r2, r2, #7
	add	r3, r3, r9
	lsrs	r2, r2, #7
	str	r2, [sp, #60]
	lsrs	r2, r3, #25
	lsls	r3, r3, #7
	ldr	r0, [sp, #8]
	add	r2, r2, r8
	lsrs	r3, r3, #7
	str	r3, [r4, #4]
	lsrs	r3, r2, #25
	add	r3, r3, ip
	mov	ip, r0
	lsls	r2, r2, #7
	ldr	r0, [sp, #12]
	lsrs	r2, r2, #7
	str	r2, [r4, #8]
	lsrs	r2, r3, #25
	add	r2, r2, ip
	mov	ip, r0
	lsls	r3, r3, #7
	ldr	r0, [sp, #16]
	lsrs	r3, r3, #7
	str	r3, [r4, #12]
	lsrs	r3, r2, #25
	add	r3, r3, ip
	mov	ip, r0
	lsls	r2, r2, #7
	ldr	r0, [sp, #20]
	lsrs	r2, r2, #7
	str	r2, [r4, #16]
	lsrs	r2, r3, #25
	add	r2, r2, ip
	mov	ip, r0
	lsls	r3, r3, #7
	ldr	r0, [sp, #24]
	lsrs	r3, r3, #7
	str	r3, [r4, #20]
	lsrs	r3, r2, #25
	add	r3, r3, ip
	mov	ip, r0
	lsls	r2, r2, #7
	ldr	r0, [sp, #28]
	lsrs	r2, r2, #7
	str	r2, [r4, #24]
	lsrs	r2, r3, #25
	add	r2, r2, ip
	mov	ip, r0
	lsls	r3, r3, #7
	ldr	r0, [sp, #32]
	lsrs	r3, r3, #7
	str	r3, [r4, #28]
	lsrs	r3, r2, #25
	add	r3, r3, ip
	mov	ip, r0
	lsls	r2, r2, #7
	ldr	r0, [sp, #36]
	lsrs	r2, r2, #7
	str	r2, [r4, #32]
	lsrs	r2, r3, #25
	add	r2, r2, ip
	mov	ip, r0
	lsls	r3, r3, #7
	ldr	r0, [sp, #40]
	lsrs	r3, r3, #7
	str	r3, [r4, #36]
	lsrs	r3, r2, #25
	add	r3, r3, ip
	mov	ip, r0
	lsls	r2, r2, #7
	ldr	r0, [sp, #44]
	lsrs	r2, r2, #7
	str	r2, [r4, #40]
	lsrs	r2, r3, #25
	add	r2, r2, ip
	mov	ip, r0
	lsls	r3, r3, #7
	ldr	r0, [sp, #48]
	lsrs	r3, r3, #7
	str	r3, [r4, #44]
	lsrs	r3, r2, #25
	add	r3, r3, ip
	mov	ip, r0
	lsls	r2, r2, #7
	ldr	r0, [sp, #52]
	lsrs	r2, r2, #7
	str	r2, [r4, #48]
	lsrs	r2, r3, #25
	add	r2, r2, ip
	mov	ip, r0
	lsls	r3, r3, #7
	lsrs	r3, r3, #7
	str	r3, [r4, #52]
	lsrs	r3, r2, #25
	lsls	r2, r2, #7
	add	r3, r3, ip
	lsrs	r2, r2, #7
	str	r2, [r4, #56]
	lsrs	r2, r3, #25
	lsls	r3, r3, #7
	adds	r2, r2, r7
	lsrs	r3, r3, #7
	str	r3, [r4, #60]
	lsrs	r3, r2, #25
	lsls	r2, r2, #7
	lsrs	r2, r2, #7
	str	r2, [r4, #64]
	ldr	r0, [sp]
	adds	r3, r3, r6
	mov	ip, r0
	lsrs	r2, r3, #25
	lsls	r3, r3, #7
	adds	r2, r2, r5
	lsrs	r3, r3, #7
	str	r3, [r4, #68]
	lsrs	r3, r2, #25
	lsls	r2, r2, #7
	add	r3, r3, ip
	lsrs	r2, r2, #7
	str	r2, [r4, #72]
	lsls	r2, r3, #7
	lsrs	r3, r3, #25
	adds	r3, r3, r1
	lsrs	r2, r2, #7
	lsls	r3, r3, #11
	lsrs	r3, r3, #11
	movs	r1, r4
	str	r2, [r4, #76]
	mov	r0, fp
	movs	r2, #84
	str	r3, [r4, #80]
	bl	memcpy
	movs	r2, #84
	movs	r1, #0
	movs	r0, r4
	bl	memset
	add	sp, sp, #148
	@ sp needed
	pop	{r4, r5, r6, r7}
	mov	fp, r7
	mov	r10, r6
	mov	r9, r5
	mov	r8, r4
	pop	{r4, r5, r6, r7, pc}
.L4:
	.align	2
.L3:
	.word	-33554431
	.word	-2097151
	.size	w1735_norm, .-w1735_norm
	.align	1
	.p2align 2,,3
	.global	w1735_norm_weak
	.syntax unified
	.code	16
	.thumb_func
	.type	w1735_norm_weak, %function
w1735_norm_weak:
	@ args = 0, pretend = 0, frame = 88
	@ frame_needed = 0, uses_anonymous_args = 0
	push	{r4, r5, lr}
	sub	sp, sp, #92
	add	r4, sp, #4
	movs	r5, r0
	movs	r1, r0
	movs	r2, #84
	movs	r0, r4
	bl	memcpy
	ldr	r2, [r4, #80]
	ldr	r3, [sp, #4]
	lsrs	r1, r2, #21
	ldr	r0, [r4, #4]
	adds	r1, r1, r3
	lsrs	r3, r1, #25
	lsls	r1, r1, #7
	adds	r3, r3, r0
	lsrs	r1, r1, #7
	ldr	r0, [r4, #8]
	str	r1, [sp, #4]
	lsrs	r1, r3, #25
	lsls	r3, r3, #7
	adds	r1, r1, r0
	lsrs	r3, r3, #7
	ldr	r0, [r4, #12]
	str	r3, [r4, #4]
	lsrs	r3, r1, #25
	lsls	r1, r1, #7
	adds	r3, r3, r0
	lsrs	r1, r1, #7
	ldr	r0, [r4, #16]
	str	r1, [r4, #8]
	lsrs	r1, r3, #25
	lsls	r3, r3, #7
	adds	r1, r1, r0
	lsrs	r3, r3, #7
	ldr	r0, [r4, #20]
	str	r3, [r4, #12]
	lsrs	r3, r1, #25
	lsls	r1, r1, #7
	adds	r3, r3, r0
	lsrs	r1, r1, #7
	ldr	r0, [r4, #24]
	str	r1, [r4, #16]
	lsrs	r1, r3, #25
	lsls	r3, r3, #7
	adds	r1, r1, r0
	lsrs	r3, r3, #7
	ldr	r0, [r4, #28]
	str	r3, [r4, #20]
	lsrs	r3, r1, #25
	lsls	r1, r1, #7
	adds	r3, r3, r0
	lsrs	r1, r1, #7
	ldr	r0, [r4, #32]
	str	r1, [r4, #24]
	lsrs	r1, r3, #25
	lsls	r3, r3, #7
	adds	r1, r1, r0
	lsrs	r3, r3, #7
	ldr	r0, [r4, #36]
	str	r3, [r4, #28]
	lsrs	r3, r1, #25
	lsls	r1, r1, #7
	adds	r3, r3, r0
	lsrs	r1, r1, #7
	ldr	r0, [r4, #40]
	str	r1, [r4, #32]
	lsrs	r1, r3, #25
	lsls	r3, r3, #7
	adds	r1, r1, r0
	lsrs	r3, r3, #7
	ldr	r0, [r4, #44]
	str	r3, [r4, #36]
	lsrs	r3, r1, #25
	lsls	r1, r1, #7
	adds	r3, r3, r0
	lsrs	r1, r1, #7
	ldr	r0, [r4, #48]
	str	r1, [r4, #40]
	lsrs	r1, r3, #25
	lsls	r3, r3, #7
	adds	r1, r1, r0
	lsrs	r3, r3, #7
	ldr	r0, [r4, #52]
	str	r3, [r4, #44]
	lsrs	r3, r1, #25
	lsls	r1, r1, #7
	adds	r3, r3, r0
	lsrs	r1, r1, #7
	ldr	r0, [r4, #56]
	str	r1, [r4, #48]
	lsrs	r1, r3, #25
	lsls	r3, r3, #7
	adds	r1, r1, r0
	lsrs	r3, r3, #7
	ldr	r0, [r4, #60]
	str	r3, [r4, #52]
	lsrs	r3, r1, #25
	lsls	r1, r1, #7
	lsrs	r1, r1, #7
	adds	r3, r3, r0
	str	r1, [r4, #56]
	ldr	r0, [r4, #64]
	lsrs	r1, r3, #25
	lsls	r3, r3, #7
	adds	r1, r1, r0
	lsrs	r3, r3, #7
	ldr	r0, [r4, #68]
	str	r3, [r4, #60]
	lsrs	r3, r1, #25
	lsls	r1, r1, #7
	adds	r3, r3, r0
	lsrs	r1, r1, #7
	ldr	r0, [r4, #72]
	str	r1, [r4, #64]
	lsrs	r1, r3, #25
	lsls	r3, r3, #7
	adds	r1, r1, r0
	lsrs	r3, r3, #7
	ldr	r0, [r4, #76]
	str	r3, [r4, #68]
	lsrs	r3, r1, #25
	lsls	r1, r1, #7
	adds	r3, r3, r0
	lsrs	r1, r1, #7
	lsls	r2, r2, #11
	str	r1, [r4, #72]
	lsrs	r2, r2, #11
	lsrs	r1, r3, #25
	adds	r2, r2, r1
	lsls	r3, r3, #7
	lsrs	r3, r3, #7
	movs	r1, r4
	str	r2, [r4, #80]
	movs	r0, r5
	movs	r2, #84
	str	r3, [r4, #76]
	bl	memcpy
	movs	r2, #84
	movs	r1, #0
	movs	r0, r4
	bl	memset
	add	sp, sp, #92
	@ sp needed
	pop	{r4, r5, pc}
	.size	w1735_norm_weak, .-w1735_norm_weak
	.align	1
	.p2align 2,,3
	.global	w1735_norm_var
	.syntax unified
	.code	16
	.thumb_func
	.type	w1735_norm_var, %function
w1735_norm_var:
	@ args = 0, pretend = 0, frame = 144
	@ frame_needed = 0, uses_anonymous_args = 0
	push	{r4, r5, r6, r7, lr}
	mov	lr, fp
	mov	r7, r10
	mov	r6, r9
	mov	r5, r8
	push	{r5, r6, r7, lr}
	sub	sp, sp, #148
	add	r4, sp, #60
	movs	r1, r0
	movs	r2, #84
	mov	r8, r0
	movs	r0, r4
	bl	memcpy
	ldr	r2, [r4, #80]
	ldr	r1, [sp, #60]
	lsrs	r3, r2, #21
	adds	r3, r3, r1
	ldr	r1, [r4, #4]
	lsrs	r0, r3, #25
	ldr	r5, [r4, #8]
	adds	r0, r0, r1
	lsrs	r1, r0, #25
	lsls	r0, r0, #7
	adds	r1, r1, r5
	lsrs	r0, r0, #7
	ldr	r5, [r4, #12]
	str	r0, [r4, #4]
	mov	r9, r0
	lsrs	r0, r1, #25
	lsls	r1, r1, #7
	lsrs	r1, r1, #7
	adds	r0, r0, r5
	str	r1, [r4, #8]
	mov	ip, r1
	ldr	r1, [r4, #16]
	lsrs	r7, r0, #25
	adds	r7, r7, r1
	ldr	r1, [r4, #20]
	lsrs	r5, r7, #25
	ldr	r6, [r4, #24]
	adds	r5, r5, r1
	lsrs	r1, r5, #25
	lsls	r5, r5, #7
	adds	r1, r1, r6
	lsrs	r5, r5, #7
	ldr	r6, [r4, #28]
	str	r5, [sp, #12]
	str	r5, [r4, #20]
	lsrs	r5, r1, #25
	lsls	r1, r1, #7
	adds	r5, r5, r6
	lsrs	r1, r1, #7
	ldr	r6, [r4, #32]
	str	r1, [sp, #16]
	str	r1, [r4, #24]
	lsrs	r1, r5, #25
	lsls	r5, r5, #7
	adds	r1, r1, r6
	lsrs	r5, r5, #7
	ldr	r6, [r4, #36]
	str	r5, [sp, #20]
	str	r5, [r4, #28]
	lsrs	r5, r1, #25
	lsls	r1, r1, #7
	adds	r5, r5, r6
	lsrs	r1, r1, #7
	ldr	r6, [r4, #40]
	str	r1, [sp, #24]
	str	r1, [r4, #32]
	lsrs	r1, r5, #25
	lsls	r5, r5, #7
	adds	r1, r1, r6
	lsrs	r5, r5, #7
	lsls	r3, r3, #7
	lsrs	r3, r3, #7
	ldr	r6, [r4, #44]
	lsls	r0, r0, #7
	str	r5, [sp, #28]
	str	r5, [r4, #36]
	lsls	r7, r7, #7
	lsrs	r5, r1, #25
	lsls	r1, r1, #7
	lsrs	r1, r1, #7
	str	r3, [sp, #4]
	str	r3, [sp, #60]
	lsrs	r7, r7, #7
	lsrs	r3, r0, #7
	adds	r5, r5, r6
	str	r1, [sp, #32]
	str	r1, [r4, #40]
	str	r3, [sp, #8]
	str	r3, [r4, #12]
	str	r7, [r4, #16]
	ldr	r6, [r4, #48]
	lsrs	r1, r5, #25
	lsls	r5, r5, #7
	adds	r1, r1, r6
	lsrs	r5, r5, #7
	ldr	r6, [r4, #52]
	str	r5, [sp, #36]
	str	r5, [r4, #44]
	lsrs	r5, r1, #25
	lsls	r1, r1, #7
	adds	r5, r5, r6
	lsrs	r1, r1, #7
	ldr	r6, [r4, #56]
	str	r1, [sp, #40]
	str	r1, [r4, #48]
	lsrs	r1, r5, #25
	lsls	r5, r5, #7
	adds	r1, r1, r6
	lsrs	r5, r5, #7
	ldr	r6, [r4, #60]
	str	r5, [sp, #44]
	str	r5, [r4, #52]
	lsrs	r5, r1, #25
	lsls	r1, r1, #7
	adds	r5, r5, r6
	lsrs	r1, r1, #7
	ldr	r6, [r4, #64]
	str	r1, [sp, #48]
	str	r1, [r4, #56]
	lsrs	r1, r5, #25
	lsls	r5, r5, #7
	lsrs	r5, r5, #7
	adds	r1, r1, r6
	lsrs	r6, r1, #25
	str	r5, [sp, #52]
	str	r5, [r4, #60]
	lsls	r1, r1, #7
	ldr	r5, [r4, #68]
	lsrs	r1, r1, #7
	adds	r6, r6, r5
	mov	fp, r1
	str	r1, [r4, #64]
	ldr	r1, [r4, #72]
	lsrs	r5, r6, #25
	adds	r5, r5, r1
	lsrs	r1, r5, #25
	mov	r10, r1
	ldr	r1, [r4, #76]
	lsls	r2, r2, #11
	add	r1, r1, r10
	lsrs	r0, r1, #25
	mov	r10, r0
	lsls	r6, r6, #7
	lsls	r5, r5, #7
	lsrs	r2, r2, #11
	lsls	r1, r1, #7
	add	r2, r2, r10
	lsrs	r6, r6, #7
	lsrs	r5, r5, #7
	lsrs	r1, r1, #7
	str	r6, [r4, #68]
	str	r5, [r4, #72]
	str	r2, [r4, #80]
	str	r1, [r4, #76]
	lsrs	r0, r2, #21
	bne	.L7
	ldr	r0, .L10
	cmp	r2, r0
	beq	.L9
.L8:
	movs	r1, r4
	movs	r2, #84
	mov	r0, r8
	bl	memcpy
	movs	r2, #84
	movs	r1, #0
	movs	r0, r4
	bl	memset
	add	sp, sp, #148
	@ sp needed
	pop	{r4, r5, r6, r7}
	mov	fp, r7
	mov	r10, r6
	mov	r9, r5
	mov	r8, r4
	pop	{r4, r5, r6, r7, pc}
.L9:
	mov	r0, r9
	ldr	r3, [sp, #4]
	ands	r0, r3
	mov	r3, ip
	ands	r0, r3
	ldr	r3, [sp, #8]
	ands	r0, r3
	ldr	r3, [sp, #12]
	ands	r0, r7
	ands	r0, r3
	ldr	r3, [sp, #16]
	ands	r0, r3
	ldr	r3, [sp, #20]
	ands	r0, r3
	ldr	r3, [sp, #24]
	ands	r0, r3
	ldr	r3, [sp, #28]
	ands	r0, r3
	ldr	r3, [sp, #32]
	ands	r0, r3
	ldr	r3, [sp, #36]
	ands	r0, r3
	ldr	r3, [sp, #40]
	ands	r0, r3
	ldr	r3, [sp, #44]
	ands	r0, r3
	ldr	r3, [sp, #48]
	ands	r0, r3
	ldr	r3, [sp, #52]
	ands	r0, r3
	mov	r3, fp
	ands	r0, r3
	ands	r0, r6
	ldr	r3, .L10+4
	ands	r0, r5
	ands	r0, r1
	cmp	r0, r3
	bne	.L8
.L7:
	ldr	r3, [sp, #4]
	adds	r3, r3, #1
	lsrs	r0, r3, #25
	mov	r10, r0
	lsls	r3, r3, #7
	add	r10, r10, r9
	lsrs	r3, r3, #7
	str	r3, [sp, #60]
	mov	r0, r10
	mov	r3, r10
	lsls	r0, r0, #7
	lsrs	r3, r3, #25
	add	r3, r3, ip
	lsrs	r0, r0, #7
	str	r0, [r4, #4]
	lsrs	r0, r3, #25
	mov	ip, r0
	ldr	r0, [sp, #8]
	lsls	r3, r3, #7
	add	r0, r0, ip
	lsrs	r3, r3, #7
	str	r3, [r4, #8]
	lsrs	r3, r0, #25
	adds	r3, r3, r7
	ldr	r7, [sp, #12]
	lsls	r0, r0, #7
	mov	ip, r7
	lsrs	r0, r0, #7
	ldr	r7, [sp, #16]
	str	r0, [r4, #12]
	lsrs	r0, r3, #25
	add	r0, r0, ip
	mov	ip, r7
	lsls	r3, r3, #7
	ldr	r7, [sp, #20]
	lsrs	r3, r3, #7
	str	r3, [r4, #16]
	lsrs	r3, r0, #25
	add	r3, r3, ip
	mov	ip, r7
	lsls	r0, r0, #7
	ldr	r7, [sp, #24]
	lsrs	r0, r0, #7
	str	r0, [r4, #20]
	lsrs	r0, r3, #25
	add	r0, r0, ip
	mov	ip, r7
	lsls	r3, r3, #7
	ldr	r7, [sp, #28]
	lsrs	r3, r3, #7
	str	r3, [r4, #24]
	lsrs	r3, r0, #25
	add	r3, r3, ip
	mov	ip, r7
	lsls	r0, r0, #7
	ldr	r7, [sp, #32]
	lsrs	r0, r0, #7
	str	r0, [r4, #28]
	lsrs	r0, r3, #25
	add	r0, r0, ip
	mov	ip, r7
	lsls	r3, r3, #7
	ldr	r7, [sp, #36]
	lsrs	r3, r3, #7
	str	r3, [r4, #32]
	lsrs	r3, r0, #25
	add	r3, r3, ip
	mov	ip, r7
	lsls	r0, r0, #7
	lsrs	r0, r0, #7
	str	r0, [r4, #36]
	lsrs	r0, r3, #25
	lsls	r3, r3, #7
	lsrs	r3, r3, #7
	str	r3, [r4, #40]
	ldr	r3, [sp, #40]
	add	r0, r0, ip
	mov	ip, r3
	lsrs	r7, r0, #25
	lsls	r0, r0, #7
	lsrs	r0, r0, #7
	str	r0, [r4, #44]
	ldr	r0, [sp, #44]
	add	r7, r7, ip
	mov	ip, r0
	lsrs	r3, r7, #25
	lsls	r7, r7, #7
	lsrs	r7, r7, #7
	str	r7, [r4, #48]
	ldr	r7, [sp, #48]
	add	r3, r3, ip
	mov	ip, r7
	ldr	r7, [sp, #52]
	lsrs	r0, r3, #25
	add	r0, r0, ip
	mov	ip, r7
	lsls	r3, r3, #7
	lsrs	r3, r3, #7
	str	r3, [r4, #52]
	lsrs	r3, r0, #25
	lsls	r0, r0, #7
	add	r3, r3, ip
	lsrs	r0, r0, #7
	str	r0, [r4, #56]
	lsrs	r0, r3, #25
	lsls	r3, r3, #7
	add	r0, r0, fp
	lsrs	r3, r3, #7
	str	r3, [r4, #60]
	lsrs	r3, r0, #25
	lsls	r0, r0, #7
	adds	r3, r3, r6
	lsrs	r0, r0, #7
	str	r0, [r4, #64]
	lsrs	r0, r3, #25
	lsls	r3, r3, #7
	adds	r0, r0, r5
	lsrs	r3, r3, #7
	str	r3, [r4, #68]
	lsrs	r3, r0, #25
	adds	r3, r3, r1
	lsls	r1, r3, #7
	lsrs	r3, r3, #25
	adds	r3, r3, r2
	lsls	r0, r0, #7
	lsls	r3, r3, #11
	lsrs	r0, r0, #7
	lsrs	r1, r1, #7
	lsrs	r3, r3, #11
	str	r0, [r4, #72]
	str	r1, [r4, #76]
	str	r3, [r4, #80]
	b	.L8
.L11:
	.align	2
.L10:
	.word	2097151
	.word	33554431
	.size	w1735_norm_var, .-w1735_norm_var
	.align	1
	.p2align 2,,3
	.global	w1735_ntz
	.syntax unified
	.code	16
	.thumb_func
	.type	w1735_ntz, %function
w1735_ntz:
	@ args = 0, pretend = 0, frame = 152
	@ frame_needed = 0, uses_anonymous_args = 0
	push	{r4, r5, r6, r7, lr}
	mov	r5, r8
	mov	lr, fp
	mov	r7, r10
	mov	r6, r9
	push	{r5, r6, r7, lr}
	sub	sp, sp, #156
	add	r5, sp, #68
	movs	r1, r0
	movs	r2, #84
	movs	r0, r5
	bl	memcpy
	ldr	r6, [r5, #80]
	ldr	r3, [sp, #68]
	lsrs	r2, r6, #21
	adds	r1, r2, r3
	ldr	r3, [r5, #4]
	lsrs	r2, r1, #25
	adds	r0, r2, r3
	ldr	r3, [r5, #8]
	lsrs	r2, r0, #25
	adds	r3, r2, r3
	str	r3, [sp, #4]
	lsrs	r2, r3, #25
	ldr	r3, [r5, #12]
	lsls	r6, r6, #11
	adds	r4, r2, r3
	ldr	r3, [r5, #16]
	lsrs	r2, r4, #25
	adds	r7, r2, r3
	ldr	r3, [r5, #20]
	lsrs	r2, r7, #25
	adds	r2, r2, r3
	ldr	r3, [r5, #24]
	str	r2, [sp, #16]
	lsrs	r2, r2, #25
	str	r4, [sp, #8]
	adds	r4, r2, r3
	ldr	r3, [r5, #28]
	lsrs	r2, r4, #25
	str	r7, [sp, #12]
	adds	r7, r2, r3
	ldr	r3, [r5, #32]
	lsrs	r2, r7, #25
	adds	r3, r2, r3
	str	r3, [sp, #28]
	lsrs	r2, r3, #25
	ldr	r3, [r5, #36]
	str	r4, [sp, #20]
	adds	r2, r2, r3
	ldr	r3, [r5, #40]
	str	r2, [sp, #32]
	lsrs	r2, r2, #25
	adds	r4, r2, r3
	ldr	r3, [r5, #44]
	lsrs	r2, r4, #25
	str	r7, [sp, #24]
	adds	r7, r2, r3
	ldr	r3, [r5, #48]
	lsrs	r2, r7, #25
	adds	r3, r2, r3
	str	r3, [sp, #44]
	lsrs	r2, r3, #25
	ldr	r3, [r5, #52]
	str	r4, [sp, #36]
	adds	r4, r2, r3
	ldr	r3, [r5, #56]
	lsrs	r2, r4, #25
	str	r7, [sp, #40]
	adds	r7, r2, r3
	lsrs	r2, r7, #25
	mov	fp, r2
	ldr	r3, [r5, #60]
	str	r4, [sp, #48]
	add	fp, fp, r3
	mov	r2, fp
	lsrs	r2, r2, #25
	mov	r10, r2
	ldr	r3, [r5, #64]
	str	r7, [sp, #52]
	add	r10, r10, r3
	mov	r2, r10
	lsrs	r2, r2, #25
	mov	r9, r2
	ldr	r3, [r5, #68]
	movs	r4, r1
	add	r9, r9, r3
	mov	r2, r9
	ldr	r3, [r5, #72]
	lsrs	r7, r2, #25
	adds	r7, r7, r3
	lsrs	r2, r7, #25
	mov	r8, r2
	ldr	r3, [r5, #76]
	lsrs	r6, r6, #11
	add	r8, r8, r3
	mov	r2, r8
	lsrs	r3, r2, #25
	adds	r6, r6, r3
	ldr	r3, [sp, #4]
	ldr	r2, [sp, #8]
	orrs	r4, r0
	str	r1, [sp, #56]
	orrs	r4, r3
	ldr	r1, [sp, #12]
	ldr	r3, [sp, #16]
	orrs	r4, r2
	str	r0, [sp, #60]
	orrs	r4, r1
	ldr	r0, [sp, #20]
	orrs	r4, r3
	ldr	r3, [sp, #24]
	orrs	r4, r0
	orrs	r4, r3
	ldr	r3, [sp, #28]
	ldr	r1, [sp, #32]
	ldr	r0, [sp, #36]
	orrs	r4, r3
	orrs	r4, r1
	ldr	r1, [sp, #40]
	ldr	r3, [sp, #44]
	orrs	r4, r0
	orrs	r4, r1
	orrs	r4, r3
	mov	r3, fp
	ldr	r0, [sp, #48]
	ldr	r1, [sp, #52]
	orrs	r4, r0
	orrs	r4, r1
	orrs	r4, r3
	mov	r3, r10
	orrs	r4, r3
	mov	r3, r9
	orrs	r4, r3
	mov	r3, r8
	orrs	r4, r7
	orrs	r4, r3
	movs	r2, #84
	movs	r1, #0
	movs	r0, r5
	lsls	r4, r4, #7
	bl	memset
	lsrs	r4, r4, #7
	mov	r5, r8
	ldr	r1, [sp, #56]
	lsls	r3, r5, #7
	ldr	r0, [sp, #60]
	lsrs	r3, r3, #7
	ldr	r2, [sp, #4]
	ands	r3, r1
	ands	r3, r0
	ands	r3, r2
	ldr	r2, [sp, #8]
	ldr	r1, [sp, #12]
	ands	r3, r2
	ldr	r2, [sp, #16]
	ldr	r0, [sp, #20]
	ands	r3, r1
	ands	r3, r2
	ldr	r2, [sp, #24]
	ands	r3, r0
	ands	r3, r2
	ldr	r2, [sp, #28]
	ldr	r1, [sp, #32]
	ldr	r0, [sp, #36]
	ands	r3, r2
	ands	r3, r1
	ldr	r1, [sp, #40]
	ldr	r2, [sp, #44]
	ands	r3, r0
	ands	r3, r1
	ands	r3, r2
	mov	r2, fp
	ldr	r0, [sp, #48]
	ldr	r1, [sp, #52]
	ands	r3, r0
	ands	r3, r1
	ands	r3, r2
	mov	r2, r10
	ands	r3, r2
	mov	r2, r9
	ands	r3, r2
	ands	r7, r3
	ldr	r3, .L13
	movs	r0, r6
	mov	ip, r3
	add	r7, r7, ip
	rsbs	r3, r7, #0
	adcs	r7, r7, r3
	ldr	r3, .L13+4
	orrs	r0, r4
	adds	r3, r6, r3
	rsbs	r2, r3, #0
	adcs	r3, r3, r2
	rsbs	r2, r0, #0
	adcs	r0, r0, r2
	ands	r3, r7
	orrs	r0, r3
	add	sp, sp, #156
	@ sp needed
	pop	{r4, r5, r6, r7}
	mov	fp, r7
	mov	r10, r6
	mov	r9, r5
	mov	r8, r4
	pop	{r4, r5, r6, r7, pc}
.L14:
	.align	2
.L13:
	.word	-33554431
	.word	-2097151
	.size	w1735_ntz, .-w1735_ntz
	.ident	"GCC: (15:13.2.rel1-2) 13.2.1 20231009"
