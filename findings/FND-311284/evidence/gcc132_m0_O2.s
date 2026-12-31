	.cpu cortex-m0
	.arch armv6s-m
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
	.file	"wrap9.c"
	.text
	.align	1
	.p2align 2,,3
	.syntax unified
	.code	16
	.thumb_func
	.type	p521_fe_unpack_words, %function
p521_fe_unpack_words:
	@ args = 0, pretend = 0, frame = 0
	@ frame_needed = 0, uses_anonymous_args = 0
	ldr	r3, [r1, #4]
	ldr	r2, [r1]
	lsls	r3, r3, #6
	lsrs	r3, r3, #6
	str	r2, [r0]
	str	r3, [r0, #4]
	ldr	r3, [r1, #12]
	push	{r4, r5, lr}
	ldr	r4, [r1, #8]
	ldr	r2, [r1, #4]
	lsrs	r5, r4, #26
	lsls	r3, r3, #6
	orrs	r3, r5
	lsls	r4, r4, #6
	lsrs	r2, r2, #26
	lsls	r3, r3, #6
	orrs	r2, r4
	lsrs	r3, r3, #6
	str	r2, [r0, #8]
	str	r3, [r0, #12]
	ldr	r4, [r1, #16]
	ldr	r3, [r1, #20]
	ldr	r2, [r1, #12]
	lsrs	r5, r4, #20
	lsls	r3, r3, #12
	orrs	r3, r5
	lsls	r4, r4, #12
	lsrs	r2, r2, #20
	lsls	r3, r3, #6
	orrs	r2, r4
	lsrs	r3, r3, #6
	str	r2, [r0, #16]
	str	r3, [r0, #20]
	ldr	r4, [r1, #24]
	ldr	r3, [r1, #28]
	ldr	r2, [r1, #20]
	lsrs	r5, r4, #14
	lsls	r3, r3, #18
	orrs	r3, r5
	lsls	r4, r4, #18
	lsrs	r2, r2, #14
	lsls	r3, r3, #6
	orrs	r2, r4
	lsrs	r3, r3, #6
	str	r2, [r0, #24]
	str	r3, [r0, #28]
	ldr	r4, [r1, #32]
	ldr	r3, [r1, #36]
	ldr	r2, [r1, #28]
	lsrs	r5, r4, #8
	lsls	r3, r3, #24
	orrs	r3, r5
	lsls	r4, r4, #24
	lsrs	r2, r2, #8
	lsls	r3, r3, #6
	orrs	r2, r4
	lsrs	r3, r3, #6
	str	r2, [r0, #32]
	str	r3, [r0, #36]
	ldr	r3, [r1, #40]
	ldr	r2, [r1, #36]
	lsls	r4, r3, #30
	lsrs	r2, r2, #2
	lsls	r3, r3, #4
	orrs	r2, r4
	lsrs	r3, r3, #6
	str	r2, [r0, #40]
	str	r3, [r0, #44]
	ldr	r3, [r1, #44]
	ldr	r2, [r1, #40]
	lsls	r4, r3, #4
	lsrs	r2, r2, #28
	orrs	r2, r4
	ldr	r4, [r1, #48]
	lsrs	r3, r3, #28
	lsls	r4, r4, #4
	orrs	r3, r4
	lsls	r3, r3, #6
	lsrs	r3, r3, #6
	str	r2, [r0, #48]
	str	r3, [r0, #52]
	ldr	r3, [r1, #52]
	ldr	r2, [r1, #48]
	lsls	r4, r3, #10
	lsrs	r2, r2, #22
	orrs	r2, r4
	ldr	r4, [r1, #56]
	lsrs	r3, r3, #22
	lsls	r4, r4, #10
	orrs	r3, r4
	lsls	r3, r3, #6
	lsrs	r3, r3, #6
	str	r2, [r0, #56]
	str	r3, [r0, #60]
	ldr	r3, [r1, #64]
	ldr	r2, .L3
	lsls	r3, r3, #16
	ands	r3, r2
	ldr	r2, [r1, #60]
	ldrh	r1, [r1, #58]
	lsls	r4, r2, #16
	lsrs	r2, r2, #16
	orrs	r1, r4
	orrs	r3, r2
	str	r1, [r0, #64]
	str	r3, [r0, #68]
	@ sp needed
	pop	{r4, r5, pc}
.L4:
	.align	2
.L3:
	.word	33488896
	.size	p521_fe_unpack_words, .-p521_fe_unpack_words
	.align	1
	.p2align 2,,3
	.syntax unified
	.code	16
	.thumb_func
	.type	p521_bytes_to_words, %function
p521_bytes_to_words:
	@ args = 0, pretend = 0, frame = 0
	@ frame_needed = 0, uses_anonymous_args = 0
	push	{r4, r5, r6, r7, lr}
	movs	r3, r1
	movs	r7, r0
	movs	r6, r0
	adds	r3, r3, #58
	adds	r7, r7, #64
.L6:
	ldrb	r2, [r3, #1]
	ldrb	r4, [r3]
	lsls	r2, r2, #8
	orrs	r2, r4
	ldrb	r4, [r3, #2]
	ldrb	r5, [r3, #4]
	lsls	r4, r4, #16
	orrs	r4, r2
	ldrb	r2, [r3, #3]
	subs	r3, r3, #8
	lsls	r2, r2, #24
	orrs	r2, r4
	ldrb	r4, [r3, #13]
	rev	r2, r2
	lsls	r4, r4, #8
	orrs	r4, r5
	ldrb	r5, [r3, #14]
	lsls	r5, r5, #16
	orrs	r5, r4
	ldrb	r4, [r3, #15]
	str	r2, [r6, #4]
	lsls	r4, r4, #24
	orrs	r4, r5
	rev	r4, r4
	str	r4, [r6]
	adds	r6, r6, #8
	cmp	r6, r7
	bne	.L6
	@ sp needed
	ldrb	r3, [r1, #1]
	ldrb	r2, [r1]
	lsls	r3, r3, #8
	orrs	r3, r2
	rev16	r3, r3
	uxth	r3, r3
	str	r3, [r0, #64]
	movs	r3, #0
	str	r3, [r0, #68]
	pop	{r4, r5, r6, r7, pc}
	.size	p521_bytes_to_words, .-p521_bytes_to_words
	.align	1
	.p2align 2,,3
	.global	w1745_norm
	.syntax unified
	.code	16
	.thumb_func
	.type	w1745_norm, %function
w1745_norm:
	@ args = 0, pretend = 0, frame = 64
	@ frame_needed = 0, uses_anonymous_args = 0
	mov	ip, r0
	ldr	r2, [r0]
	ldr	r3, [r0, #4]
	push	{r4, r5, r6, r7, lr}
	mov	r7, r8
	mov	lr, r9
	mov	r4, ip
	push	{r7, lr}
	ldr	r5, [r4, #28]
	ldr	r4, [r4, #24]
	ldr	r6, [r0, #8]
	ldr	r7, [r0, #12]
	ldr	r1, [r0, #20]
	ldr	r0, [r0, #16]
	sub	sp, sp, #68
	str	r4, [sp, #16]
	str	r5, [sp, #20]
	mov	r5, ip
	ldr	r4, [r5, #32]
	ldr	r5, [r5, #36]
	str	r4, [sp, #24]
	str	r5, [sp, #28]
	mov	r5, ip
	ldr	r4, [r5, #40]
	ldr	r5, [r5, #44]
	str	r4, [sp, #32]
	str	r5, [sp, #36]
	mov	r5, ip
	ldr	r4, [r5, #48]
	ldr	r5, [r5, #52]
	str	r4, [sp, #40]
	str	r5, [sp, #44]
	mov	r5, ip
	ldr	r4, [r5, #56]
	ldr	r5, [r5, #60]
	str	r4, [sp, #56]
	str	r5, [sp, #60]
	mov	r5, ip
	ldr	r5, [r5, #68]
	str	r2, [sp]
	str	r3, [sp, #4]
	mov	r8, r5
	mov	r5, ip
	ldr	r5, [r5, #64]
	mov	r3, r8
	str	r5, [sp, #48]
	mov	r5, r8
	lsls	r4, r5, #7
	lsrs	r5, r4, #7
	str	r5, [sp, #52]
	movs	r5, #0
	lsrs	r4, r3, #25
	ldr	r2, [sp]
	ldr	r3, [sp, #4]
	adds	r4, r4, r2
	adcs	r5, r5, r3
	movs	r3, #0
	str	r4, [sp]
	lsrs	r2, r5, #26
	lsls	r4, r5, #6
	adds	r2, r2, r6
	adcs	r3, r3, r7
	lsrs	r5, r4, #6
	str	r5, [sp, #4]
	movs	r5, #0
	lsrs	r4, r3, #26
	lsls	r3, r3, #6
	adds	r4, r4, r0
	adcs	r5, r5, r1
	lsrs	r3, r3, #6
	str	r2, [sp, #8]
	str	r3, [sp, #12]
	ldr	r2, [sp]
	ldr	r3, [sp, #4]
	movs	r6, r2
	ldr	r0, [sp, #8]
	ldr	r1, [sp, #12]
	movs	r7, r3
	movs	r3, #0
	lsrs	r2, r5, #26
	ands	r6, r0
	ands	r7, r1
	ldr	r0, [sp, #16]
	ldr	r1, [sp, #20]
	adds	r2, r2, r0
	adcs	r3, r3, r1
	lsls	r1, r5, #6
	movs	r5, #0
	lsrs	r1, r1, #6
	str	r4, [sp, #16]
	str	r1, [sp, #20]
	lsrs	r4, r3, #26
	lsls	r3, r3, #6
	ldr	r0, [sp, #16]
	ldr	r1, [sp, #20]
	lsrs	r3, r3, #6
	ands	r6, r0
	ands	r7, r1
	ldr	r0, [sp, #24]
	ldr	r1, [sp, #28]
	adds	r4, r4, r0
	adcs	r5, r5, r1
	str	r2, [sp, #24]
	str	r3, [sp, #28]
	movs	r3, #0
	ldr	r1, [sp, #24]
	ldr	r2, [sp, #28]
	ands	r7, r2
	lsrs	r2, r5, #26
	ands	r6, r1
	ldr	r0, [sp, #32]
	ldr	r1, [sp, #36]
	adds	r2, r2, r0
	adcs	r3, r3, r1
	lsls	r1, r5, #6
	lsrs	r5, r1, #6
	str	r5, [sp, #36]
	movs	r5, #0
	str	r4, [sp, #32]
	lsrs	r4, r3, #26
	ldr	r0, [sp, #32]
	ldr	r1, [sp, #36]
	lsls	r3, r3, #6
	ands	r6, r0
	ands	r7, r1
	ldr	r0, [sp, #40]
	ldr	r1, [sp, #44]
	adds	r4, r4, r0
	adcs	r5, r5, r1
	lsrs	r1, r3, #6
	movs	r0, r2
	ands	r7, r1
	mov	r9, r7
	movs	r3, #0
	str	r4, [sp, #40]
	lsls	r4, r5, #6
	lsrs	r2, r5, #26
	lsrs	r5, r4, #6
	str	r5, [sp, #44]
	ands	r6, r0
	ldr	r4, [sp, #40]
	ldr	r5, [sp, #44]
	mov	r8, r6
	ldr	r6, [sp, #56]
	ldr	r7, [sp, #60]
	adds	r2, r2, r6
	adcs	r3, r3, r7
	movs	r6, r4
	mov	r4, r9
	mov	r7, r8
	ands	r5, r4
	mov	r9, r5
	movs	r5, #0
	lsrs	r4, r3, #26
	ands	r6, r7
	mov	r8, r6
	ldr	r6, [sp, #48]
	ldr	r7, [sp, #52]
	adds	r6, r6, r4
	adcs	r7, r7, r5
	mov	r5, r9
	lsls	r3, r3, #6
	str	r6, [sp, #48]
	str	r7, [sp, #52]
	movs	r6, r2
	lsrs	r7, r3, #6
	mov	r3, r8
	ands	r5, r7
	movs	r2, r5
	ands	r3, r6
	mvns	r3, r3
	ldr	r5, [sp, #48]
	ldr	r4, .L9
	eors	r2, r4
	mvns	r4, r5
	orrs	r3, r2
	ldr	r5, [sp, #52]
	rsbs	r2, r3, #0
	adcs	r3, r3, r2
	ldr	r2, .L9+4
	eors	r2, r5
	orrs	r4, r2
	rsbs	r2, r4, #0
	adcs	r4, r4, r2
	lsrs	r5, r5, #25
	ands	r4, r3
	orrs	r4, r5
	movs	r2, r4
	ldr	r4, [sp]
	ldr	r5, [sp, #4]
	movs	r3, #0
	adds	r4, r4, r2
	adcs	r5, r5, r3
	movs	r3, #0
	lsrs	r2, r5, #26
	str	r4, [sp]
	str	r5, [sp, #4]
	ldr	r4, [sp, #8]
	ldr	r5, [sp, #12]
	adds	r4, r4, r2
	adcs	r5, r5, r3
	movs	r3, #0
	lsrs	r2, r5, #26
	str	r4, [sp, #8]
	str	r5, [sp, #12]
	ldr	r4, [sp, #16]
	ldr	r5, [sp, #20]
	adds	r4, r4, r2
	adcs	r5, r5, r3
	movs	r3, #0
	lsrs	r2, r5, #26
	str	r4, [sp, #16]
	str	r5, [sp, #20]
	ldr	r4, [sp, #24]
	ldr	r5, [sp, #28]
	adds	r4, r4, r2
	adcs	r5, r5, r3
	movs	r3, #0
	lsrs	r2, r5, #26
	str	r4, [sp, #24]
	str	r5, [sp, #28]
	ldr	r4, [sp, #32]
	ldr	r5, [sp, #36]
	adds	r4, r4, r2
	adcs	r5, r5, r3
	movs	r3, #0
	lsrs	r2, r5, #26
	adds	r0, r0, r2
	adcs	r1, r1, r3
	str	r4, [sp, #32]
	str	r5, [sp, #36]
	movs	r5, #0
	lsrs	r4, r1, #26
	str	r0, [sp, #56]
	str	r1, [sp, #60]
	ldr	r1, [sp, #40]
	ldr	r2, [sp, #44]
	adds	r4, r4, r1
	adcs	r5, r5, r2
	ldr	r0, [sp]
	ldr	r1, [sp, #4]
	movs	r3, #0
	lsrs	r2, r5, #26
	adds	r2, r2, r6
	adcs	r3, r3, r7
	movs	r7, #0
	lsrs	r6, r3, #26
	str	r2, [sp, #40]
	str	r3, [sp, #44]
	ldr	r2, [sp, #48]
	ldr	r3, [sp, #52]
	adds	r6, r6, r2
	adcs	r7, r7, r3
	mov	r3, ip
	str	r0, [r3]
	lsls	r3, r1, #6
	lsrs	r3, r3, #6
	mov	r8, r3
	mov	r3, ip
	mov	r2, r8
	str	r2, [r3, #4]
	ldr	r0, [sp, #8]
	ldr	r1, [sp, #12]
	str	r0, [r3, #8]
	lsls	r3, r1, #6
	lsrs	r3, r3, #6
	mov	r8, r3
	ldr	r0, [sp, #16]
	ldr	r1, [sp, #20]
	mov	r3, ip
	mov	r2, r8
	str	r0, [r3, #16]
	str	r2, [r3, #12]
	lsls	r3, r1, #6
	lsrs	r3, r3, #6
	mov	r8, r3
	ldr	r0, [sp, #24]
	ldr	r1, [sp, #28]
	mov	r3, ip
	mov	r2, r8
	str	r0, [r3, #24]
	str	r2, [r3, #20]
	lsls	r3, r1, #6
	lsrs	r3, r3, #6
	mov	r8, r3
	ldr	r0, [sp, #32]
	ldr	r1, [sp, #36]
	mov	r3, ip
	mov	r2, r8
	str	r0, [r3, #32]
	str	r2, [r3, #28]
	lsls	r3, r1, #6
	lsrs	r3, r3, #6
	mov	r8, r3
	ldr	r0, [sp, #56]
	ldr	r1, [sp, #60]
	mov	r3, ip
	mov	r2, r8
	lsls	r1, r1, #6
	lsrs	r1, r1, #6
	str	r1, [r3, #44]
	lsls	r1, r5, #6
	lsrs	r1, r1, #6
	str	r2, [r3, #36]
	str	r1, [r3, #52]
	str	r0, [r3, #40]
	str	r4, [r3, #48]
	ldr	r1, [sp, #40]
	ldr	r2, [sp, #44]
	str	r1, [r3, #56]
	lsls	r3, r2, #6
	mov	r2, ip
	lsrs	r3, r3, #6
	str	r3, [r2, #60]
	lsls	r3, r7, #7
	lsrs	r3, r3, #7
	str	r6, [r2, #64]
	str	r3, [r2, #68]
	add	sp, sp, #68
	@ sp needed
	pop	{r6, r7}
	mov	r9, r7
	mov	r8, r6
	pop	{r4, r5, r6, r7, pc}
.L10:
	.align	2
.L9:
	.word	67108863
	.word	33554431
	.size	w1745_norm, .-w1745_norm
	.align	1
	.p2align 2,,3
	.global	w1745_norm_weak
	.syntax unified
	.code	16
	.thumb_func
	.type	w1745_norm_weak, %function
w1745_norm_weak:
	@ args = 0, pretend = 0, frame = 72
	@ frame_needed = 0, uses_anonymous_args = 0
	push	{r4, r5, r6, r7, lr}
	ldr	r2, [r0, #16]
	ldr	r3, [r0, #20]
	ldr	r6, [r0]
	ldr	r7, [r0, #4]
	ldr	r4, [r0, #8]
	ldr	r5, [r0, #12]
	sub	sp, sp, #76
	str	r2, [sp, #8]
	str	r3, [sp, #12]
	ldr	r1, [r0, #24]
	ldr	r2, [r0, #28]
	str	r1, [sp, #16]
	str	r2, [sp, #20]
	ldr	r2, [r0, #32]
	ldr	r3, [r0, #36]
	str	r2, [sp, #24]
	str	r3, [sp, #28]
	ldr	r1, [r0, #40]
	ldr	r2, [r0, #44]
	str	r1, [sp, #32]
	str	r2, [sp, #36]
	ldr	r2, [r0, #48]
	ldr	r3, [r0, #52]
	str	r2, [sp, #40]
	str	r3, [sp, #44]
	ldr	r1, [r0, #56]
	ldr	r2, [r0, #60]
	ldr	r3, [r0, #64]
	str	r1, [sp, #48]
	str	r2, [sp, #52]
	ldr	r1, [r0, #68]
	str	r3, [sp]
	lsls	r3, r1, #7
	lsrs	r3, r3, #7
	str	r3, [sp, #4]
	movs	r3, #0
	lsrs	r2, r1, #25
	adds	r2, r2, r6
	adcs	r3, r3, r7
	movs	r6, r2
	movs	r7, r3
	lsrs	r2, r3, #26
	movs	r3, #0
	adds	r2, r2, r4
	adcs	r3, r3, r5
	movs	r4, r2
	movs	r5, r3
	lsrs	r2, r3, #26
	movs	r3, #0
	str	r4, [sp, #64]
	str	r5, [sp, #68]
	ldr	r4, [sp, #8]
	ldr	r5, [sp, #12]
	adds	r4, r4, r2
	adcs	r5, r5, r3
	movs	r3, #0
	lsrs	r2, r5, #26
	str	r6, [sp, #56]
	str	r7, [sp, #60]
	str	r4, [sp, #8]
	str	r5, [sp, #12]
	ldr	r5, [sp, #16]
	ldr	r6, [sp, #20]
	adds	r5, r5, r2
	adcs	r6, r6, r3
	movs	r3, #0
	lsrs	r2, r6, #26
	str	r5, [sp, #16]
	str	r6, [sp, #20]
	ldr	r6, [sp, #24]
	ldr	r7, [sp, #28]
	adds	r6, r6, r2
	adcs	r7, r7, r3
	movs	r3, r6
	movs	r4, r7
	lsrs	r6, r7, #26
	movs	r7, #0
	str	r3, [sp, #24]
	str	r4, [sp, #28]
	ldr	r3, [sp, #32]
	ldr	r4, [sp, #36]
	adds	r6, r6, r3
	adcs	r7, r7, r4
	ldr	r2, [sp, #40]
	ldr	r3, [sp, #44]
	movs	r5, #0
	lsrs	r4, r7, #26
	adds	r4, r4, r2
	adcs	r5, r5, r3
	movs	r3, #0
	lsrs	r2, r5, #26
	str	r6, [sp, #32]
	str	r7, [sp, #36]
	ldr	r6, [sp, #48]
	ldr	r7, [sp, #52]
	adds	r2, r2, r6
	adcs	r3, r3, r7
	str	r2, [sp, #40]
	str	r3, [sp, #44]
	ldr	r1, [sp, #56]
	ldr	r2, [sp, #60]
	ldr	r6, [sp, #40]
	ldr	r7, [sp, #44]
	str	r1, [r0]
	lsls	r1, r2, #6
	lsrs	r1, r1, #6
	str	r1, [r0, #4]
	ldr	r1, [sp, #64]
	ldr	r2, [sp, #68]
	str	r1, [r0, #8]
	lsls	r1, r2, #6
	lsrs	r1, r1, #6
	ldr	r2, [sp, #8]
	ldr	r3, [sp, #12]
	str	r1, [r0, #12]
	lsls	r1, r3, #6
	lsrs	r1, r1, #6
	str	r2, [r0, #16]
	str	r1, [r0, #20]
	ldr	r1, [sp, #16]
	ldr	r2, [sp, #20]
	str	r1, [r0, #24]
	lsls	r1, r2, #6
	lsrs	r1, r1, #6
	ldr	r2, [sp, #24]
	ldr	r3, [sp, #28]
	str	r1, [r0, #28]
	lsls	r1, r3, #6
	lsrs	r1, r1, #6
	str	r2, [r0, #32]
	str	r1, [r0, #36]
	ldr	r1, [sp, #32]
	ldr	r2, [sp, #36]
	str	r1, [r0, #40]
	lsls	r1, r2, #6
	lsrs	r1, r1, #6
	str	r1, [r0, #44]
	lsls	r1, r5, #6
	movs	r5, #0
	lsls	r2, r7, #6
	str	r4, [r0, #48]
	lsrs	r2, r2, #6
	lsrs	r4, r7, #26
	str	r2, [r0, #60]
	ldr	r2, [sp]
	ldr	r3, [sp, #4]
	adds	r4, r4, r2
	adcs	r5, r5, r3
	lsrs	r1, r1, #6
	str	r4, [r0, #64]
	str	r5, [r0, #68]
	str	r1, [r0, #52]
	str	r6, [r0, #56]
	add	sp, sp, #76
	@ sp needed
	pop	{r4, r5, r6, r7, pc}
	.size	w1745_norm_weak, .-w1745_norm_weak
	.align	1
	.p2align 2,,3
	.global	w1745_norm_var
	.syntax unified
	.code	16
	.thumb_func
	.type	w1745_norm_var, %function
w1745_norm_var:
	@ args = 0, pretend = 0, frame = 64
	@ frame_needed = 0, uses_anonymous_args = 0
	mov	ip, r0
	ldr	r2, [r0]
	ldr	r3, [r0, #4]
	push	{r4, r5, r6, r7, lr}
	ldr	r6, [r0, #8]
	ldr	r7, [r0, #12]
	ldr	r1, [r0, #20]
	ldr	r0, [r0, #16]
	mov	lr, r8
	mov	r4, ip
	push	{lr}
	ldr	r5, [r4, #28]
	ldr	r4, [r4, #24]
	sub	sp, sp, #64
	str	r4, [sp, #16]
	str	r5, [sp, #20]
	mov	r5, ip
	ldr	r4, [r5, #32]
	ldr	r5, [r5, #36]
	str	r4, [sp, #24]
	str	r5, [sp, #28]
	mov	r5, ip
	ldr	r4, [r5, #40]
	ldr	r5, [r5, #44]
	str	r4, [sp, #32]
	str	r5, [sp, #36]
	mov	r5, ip
	ldr	r4, [r5, #48]
	ldr	r5, [r5, #52]
	str	r4, [sp, #40]
	str	r5, [sp, #44]
	mov	r5, ip
	ldr	r4, [r5, #56]
	ldr	r5, [r5, #60]
	str	r4, [sp, #56]
	str	r5, [sp, #60]
	mov	r5, ip
	ldr	r5, [r5, #68]
	str	r2, [sp]
	str	r3, [sp, #4]
	mov	r8, r5
	mov	r5, ip
	ldr	r5, [r5, #64]
	mov	r3, r8
	str	r5, [sp, #48]
	mov	r5, r8
	lsls	r4, r5, #7
	lsrs	r5, r4, #7
	str	r5, [sp, #52]
	movs	r5, #0
	lsrs	r4, r3, #25
	ldr	r2, [sp]
	ldr	r3, [sp, #4]
	adds	r4, r4, r2
	adcs	r5, r5, r3
	movs	r3, #0
	lsrs	r2, r5, #26
	str	r4, [sp, #8]
	lsls	r4, r5, #6
	adds	r2, r2, r6
	adcs	r3, r3, r7
	lsrs	r5, r4, #6
	str	r5, [sp, #12]
	movs	r5, #0
	lsrs	r4, r3, #26
	lsls	r3, r3, #6
	adds	r4, r4, r0
	adcs	r5, r5, r1
	ldr	r0, [sp, #16]
	ldr	r1, [sp, #20]
	lsrs	r3, r3, #6
	str	r3, [sp, #4]
	movs	r3, #0
	str	r2, [sp]
	lsrs	r2, r5, #26
	adds	r2, r2, r0
	adcs	r3, r3, r1
	lsls	r1, r5, #6
	movs	r5, #0
	str	r4, [sp, #16]
	lsrs	r1, r1, #6
	lsrs	r4, r3, #26
	lsls	r3, r3, #6
	str	r1, [sp, #20]
	lsrs	r3, r3, #6
	ldr	r0, [sp, #24]
	ldr	r1, [sp, #28]
	adds	r4, r4, r0
	adcs	r5, r5, r1
	ldr	r0, [sp, #32]
	ldr	r1, [sp, #36]
	str	r3, [sp, #28]
	movs	r3, #0
	str	r2, [sp, #24]
	lsrs	r2, r5, #26
	adds	r2, r2, r0
	adcs	r3, r3, r1
	movs	r7, #0
	lsrs	r6, r3, #26
	str	r4, [sp, #32]
	lsls	r1, r5, #6
	ldr	r4, [sp, #40]
	ldr	r5, [sp, #44]
	adds	r6, r6, r4
	adcs	r7, r7, r5
	movs	r5, #0
	lsls	r3, r3, #6
	lsrs	r3, r3, #6
	lsrs	r4, r7, #26
	lsrs	r1, r1, #6
	str	r2, [sp, #40]
	str	r3, [sp, #44]
	ldr	r2, [sp, #56]
	ldr	r3, [sp, #60]
	adds	r4, r4, r2
	adcs	r5, r5, r3
	lsls	r3, r7, #6
	str	r1, [sp, #36]
	lsrs	r1, r3, #6
	movs	r3, #0
	lsrs	r2, r5, #26
	movs	r0, r6
	ldr	r6, [sp, #48]
	ldr	r7, [sp, #52]
	adds	r6, r6, r2
	adcs	r7, r7, r3
	str	r4, [sp, #48]
	lsls	r4, r5, #6
	lsrs	r3, r4, #6
	str	r6, [sp, #56]
	str	r7, [sp, #60]
	str	r3, [sp, #52]
	lsrs	r4, r7, #25
	bne	.L13
	adds	r4, r6, #1
	beq	.L17
.L14:
	ldr	r4, [sp, #8]
	ldr	r5, [sp, #12]
	mov	r3, ip
	str	r0, [r3, #48]
	str	r1, [r3, #52]
	ldr	r1, [sp, #48]
	ldr	r2, [sp, #52]
	str	r1, [r3, #56]
	str	r2, [r3, #60]
	mov	r2, ip
	str	r4, [r3]
	str	r5, [r3, #4]
	ldr	r4, [sp]
	ldr	r5, [sp, #4]
	str	r4, [r3, #8]
	str	r5, [r3, #12]
	ldr	r4, [sp, #16]
	ldr	r5, [sp, #20]
	str	r4, [r3, #16]
	str	r5, [r3, #20]
	ldr	r4, [sp, #24]
	ldr	r5, [sp, #28]
	str	r4, [r3, #24]
	str	r5, [r3, #28]
	ldr	r4, [sp, #32]
	ldr	r5, [sp, #36]
	str	r4, [r3, #32]
	str	r5, [r3, #36]
	ldr	r4, [sp, #40]
	ldr	r5, [sp, #44]
	str	r4, [r3, #40]
	str	r5, [r3, #44]
	ldr	r3, [sp, #56]
	ldr	r4, [sp, #60]
	str	r3, [r2, #64]
	str	r4, [r2, #68]
	add	sp, sp, #64
	@ sp needed
	pop	{r7}
	mov	r8, r7
	pop	{r4, r5, r6, r7, pc}
.L17:
	ldr	r4, .L18
	ldr	r3, [sp, #60]
	cmp	r3, r4
	bne	.L14
	ldr	r6, [sp, #8]
	ldr	r7, [sp, #12]
	ldr	r2, [sp, #16]
	ldr	r3, [sp, #20]
	ldr	r4, [sp]
	ldr	r5, [sp, #4]
	ands	r4, r6
	ands	r4, r2
	ands	r5, r7
	ands	r5, r3
	ldr	r2, [sp, #24]
	ldr	r3, [sp, #28]
	ands	r4, r2
	ands	r5, r3
	ldr	r2, [sp, #32]
	ldr	r3, [sp, #36]
	ands	r4, r2
	ands	r5, r3
	ldr	r2, [sp, #40]
	ldr	r3, [sp, #44]
	ands	r4, r2
	ands	r5, r3
	ands	r4, r0
	ldr	r2, [sp, #48]
	ldr	r3, [sp, #52]
	ands	r5, r1
	ands	r4, r2
	ands	r5, r3
	adds	r4, r4, #1
	bne	.L14
	ldr	r4, .L18+4
	cmp	r5, r4
	bne	.L14
.L13:
	ldr	r4, [sp, #8]
	ldr	r5, [sp, #12]
	ldr	r2, [sp]
	ldr	r3, [sp, #4]
	movs	r6, #1
	movs	r7, #0
	adds	r6, r6, r4
	adcs	r7, r7, r5
	movs	r5, #0
	lsrs	r4, r7, #26
	adds	r4, r4, r2
	adcs	r5, r5, r3
	str	r6, [sp, #8]
	lsls	r6, r7, #6
	movs	r7, #0
	lsrs	r3, r6, #6
	lsrs	r6, r5, #26
	str	r3, [sp, #12]
	ldr	r2, [sp, #16]
	ldr	r3, [sp, #20]
	adds	r6, r6, r2
	adcs	r7, r7, r3
	str	r4, [sp]
	lsls	r4, r5, #6
	movs	r5, #0
	lsrs	r3, r4, #6
	lsrs	r4, r7, #26
	str	r3, [sp, #4]
	ldr	r2, [sp, #24]
	ldr	r3, [sp, #28]
	adds	r4, r4, r2
	adcs	r5, r5, r3
	str	r6, [sp, #16]
	lsls	r6, r7, #6
	movs	r7, #0
	lsrs	r3, r6, #6
	lsrs	r6, r5, #26
	str	r3, [sp, #20]
	ldr	r2, [sp, #32]
	ldr	r3, [sp, #36]
	adds	r6, r6, r2
	adcs	r7, r7, r3
	str	r4, [sp, #24]
	lsls	r4, r5, #6
	movs	r5, #0
	lsrs	r3, r4, #6
	lsrs	r4, r7, #26
	str	r3, [sp, #28]
	ldr	r2, [sp, #40]
	ldr	r3, [sp, #44]
	adds	r4, r4, r2
	adcs	r5, r5, r3
	str	r6, [sp, #32]
	lsls	r6, r7, #6
	movs	r7, #0
	lsrs	r3, r6, #6
	lsrs	r6, r5, #26
	adds	r6, r6, r0
	adcs	r7, r7, r1
	str	r4, [sp, #40]
	lsls	r4, r5, #6
	movs	r5, #0
	str	r3, [sp, #36]
	lsrs	r3, r4, #6
	lsrs	r4, r7, #26
	str	r3, [sp, #44]
	ldr	r2, [sp, #48]
	ldr	r3, [sp, #52]
	adds	r4, r4, r2
	adcs	r5, r5, r3
	ldr	r2, [sp, #56]
	ldr	r3, [sp, #60]
	movs	r0, r6
	lsls	r6, r7, #6
	movs	r7, #0
	lsrs	r1, r6, #6
	lsrs	r6, r5, #26
	adds	r6, r6, r2
	adcs	r7, r7, r3
	str	r4, [sp, #48]
	lsls	r4, r5, #6
	lsrs	r3, r4, #6
	lsls	r4, r7, #7
	str	r3, [sp, #52]
	lsrs	r3, r4, #7
	str	r6, [sp, #56]
	str	r3, [sp, #60]
	b	.L14
.L19:
	.align	2
.L18:
	.word	33554431
	.word	67108863
	.size	w1745_norm_var, .-w1745_norm_var
	.align	1
	.p2align 2,,3
	.global	w1745_ntz
	.syntax unified
	.code	16
	.thumb_func
	.type	w1745_ntz, %function
w1745_ntz:
	@ args = 0, pretend = 0, frame = 72
	@ frame_needed = 0, uses_anonymous_args = 0
	push	{r4, r5, r6, r7, lr}
	ldr	r6, [r0]
	ldr	r7, [r0, #4]
	ldr	r4, [r0, #8]
	ldr	r5, [r0, #12]
	mov	lr, r8
	movs	r3, r0
	ldr	r1, [r0, #20]
	ldr	r0, [r0, #16]
	push	{lr}
	sub	sp, sp, #72
	str	r0, [sp, #24]
	str	r1, [sp, #28]
	ldr	r1, [r3, #24]
	ldr	r2, [r3, #28]
	str	r1, [sp, #32]
	str	r2, [sp, #36]
	ldr	r0, [r3, #32]
	ldr	r1, [r3, #36]
	str	r0, [sp, #40]
	str	r1, [sp, #44]
	ldr	r1, [r3, #40]
	ldr	r2, [r3, #44]
	str	r1, [sp, #48]
	str	r2, [sp, #52]
	ldr	r0, [r3, #48]
	ldr	r1, [r3, #52]
	str	r0, [sp, #56]
	str	r1, [sp, #60]
	ldr	r1, [r3, #56]
	ldr	r2, [r3, #60]
	str	r1, [sp, #64]
	str	r2, [sp, #68]
	ldr	r2, [r3, #68]
	ldr	r3, [r3, #64]
	str	r3, [sp, #16]
	lsls	r3, r2, #7
	lsrs	r3, r3, #7
	str	r3, [sp, #20]
	movs	r3, #0
	lsrs	r2, r2, #25
	adds	r2, r2, r6
	adcs	r3, r3, r7
	movs	r0, r2
	movs	r1, r3
	lsrs	r2, r3, #26
	movs	r3, #0
	adds	r2, r2, r4
	adcs	r3, r3, r5
	movs	r5, r2
	movs	r6, r3
	lsrs	r2, r3, #26
	movs	r3, #0
	str	r0, [sp]
	str	r1, [sp, #4]
	ldr	r0, [sp, #24]
	ldr	r1, [sp, #28]
	adds	r0, r0, r2
	adcs	r1, r1, r3
	movs	r3, #0
	lsrs	r2, r1, #26
	str	r5, [sp, #8]
	str	r6, [sp, #12]
	ldr	r4, [sp, #32]
	ldr	r5, [sp, #36]
	adds	r4, r4, r2
	adcs	r5, r5, r3
	movs	r3, #0
	lsrs	r2, r5, #26
	str	r4, [sp, #24]
	str	r5, [sp, #28]
	ldr	r5, [sp, #40]
	ldr	r6, [sp, #44]
	adds	r5, r5, r2
	adcs	r6, r6, r3
	movs	r3, #0
	lsrs	r2, r6, #26
	str	r5, [sp, #32]
	str	r6, [sp, #36]
	ldr	r6, [sp, #48]
	ldr	r7, [sp, #52]
	adds	r6, r6, r2
	adcs	r7, r7, r3
	movs	r3, #0
	lsrs	r2, r7, #26
	str	r6, [sp, #40]
	str	r7, [sp, #44]
	ldr	r6, [sp, #56]
	ldr	r7, [sp, #60]
	adds	r2, r2, r6
	adcs	r3, r3, r7
	ldr	r6, [sp, #64]
	ldr	r7, [sp, #68]
	movs	r5, #0
	lsrs	r4, r3, #26
	adds	r4, r4, r6
	adcs	r5, r5, r7
	movs	r7, #0
	lsrs	r6, r5, #26
	str	r2, [sp, #48]
	str	r3, [sp, #52]
	str	r4, [sp, #56]
	str	r5, [sp, #60]
	ldr	r4, [sp, #16]
	ldr	r5, [sp, #20]
	adds	r6, r6, r4
	adcs	r7, r7, r5
	ldr	r4, [sp]
	ldr	r5, [sp, #4]
	movs	r3, r4
	ldr	r2, [sp, #8]
	orrs	r3, r2
	mov	ip, r3
	movs	r3, r5
	ldr	r4, [sp, #24]
	ldr	r5, [sp, #28]
	ldr	r2, [sp, #12]
	orrs	r3, r2
	mov	r8, r3
	mov	r3, ip
	orrs	r3, r0
	mov	ip, r3
	mov	r3, r8
	orrs	r3, r1
	mov	r8, r3
	mov	r3, ip
	orrs	r3, r4
	mov	ip, r3
	mov	r3, r8
	orrs	r3, r5
	mov	r8, r3
	ldr	r4, [sp, #32]
	ldr	r5, [sp, #36]
	mov	r3, ip
	orrs	r3, r4
	mov	ip, r3
	mov	r3, r8
	orrs	r3, r5
	mov	r8, r3
	ldr	r4, [sp, #40]
	ldr	r5, [sp, #44]
	mov	r3, ip
	orrs	r3, r4
	mov	ip, r3
	mov	r3, r8
	orrs	r3, r5
	mov	r8, r3
	ldr	r4, [sp, #48]
	ldr	r5, [sp, #52]
	mov	r3, ip
	orrs	r3, r4
	mov	ip, r3
	mov	r3, r8
	orrs	r3, r5
	mov	r8, r3
	ldr	r4, [sp, #56]
	ldr	r5, [sp, #60]
	mov	r3, ip
	orrs	r3, r4
	mov	ip, r3
	mov	r3, r8
	movs	r2, r4
	orrs	r3, r5
	lsls	r3, r3, #6
	lsrs	r3, r3, #6
	mov	r8, r3
	ldr	r3, [sp]
	ldr	r5, [sp, #60]
	ands	r2, r3
	movs	r4, r2
	ldr	r3, [sp, #4]
	ands	r5, r3
	ldr	r3, [sp, #8]
	ands	r4, r3
	ldr	r3, [sp, #12]
	ands	r4, r0
	ands	r5, r3
	ands	r5, r1
	ldr	r0, [sp, #24]
	ldr	r1, [sp, #28]
	ands	r4, r0
	ldr	r2, [sp, #40]
	ldr	r3, [sp, #44]
	ands	r5, r1
	ldr	r0, [sp, #32]
	ldr	r1, [sp, #36]
	ands	r4, r0
	movs	r0, r2
	ands	r5, r1
	movs	r1, r3
	ands	r0, r4
	ands	r1, r5
	ldr	r4, [sp, #48]
	ldr	r5, [sp, #52]
	ands	r0, r4
	mvns	r3, r0
	ands	r1, r5
	ldr	r2, .L21
	lsls	r1, r1, #6
	lsrs	r1, r1, #6
	eors	r2, r1
	orrs	r3, r2
	rsbs	r2, r3, #0
	adcs	r3, r3, r2
	mvns	r2, r6
	ldr	r1, .L21+4
	mov	r0, ip
	eors	r1, r7
	orrs	r2, r1
	rsbs	r1, r2, #0
	adcs	r2, r2, r1
	ands	r3, r2
	mov	r2, r8
	orrs	r0, r6
	orrs	r2, r7
	orrs	r0, r2
	rsbs	r2, r0, #0
	adcs	r0, r0, r2
	orrs	r0, r3
	add	sp, sp, #72
	@ sp needed
	pop	{r7}
	mov	r8, r7
	pop	{r4, r5, r6, r7, pc}
.L22:
	.align	2
.L21:
	.word	67108863
	.word	33554431
	.size	w1745_ntz, .-w1745_ntz
	.align	1
	.p2align 2,,3
	.global	w1745_ntzv
	.syntax unified
	.code	16
	.thumb_func
	.type	w1745_ntzv, %function
w1745_ntzv:
	@ args = 0, pretend = 0, frame = 72
	@ frame_needed = 0, uses_anonymous_args = 0
	movs	r1, #0
	ldr	r2, [r0, #64]
	push	{r4, r5, r6, r7, lr}
	ldr	r4, [r0]
	ldr	r5, [r0, #4]
	mov	r7, r9
	mov	r9, r2
	ldr	r2, [r0, #68]
	movs	r3, r0
	lsrs	r0, r2, #25
	adds	r0, r0, r4
	adcs	r1, r1, r5
	movs	r5, r1
	lsls	r1, r1, #6
	lsrs	r1, r1, #6
	movs	r4, r0
	mov	ip, r1
	mov	lr, r10
	mov	r6, r8
	movs	r1, r4
	mov	r0, ip
	push	{r6, r7, lr}
	sub	sp, sp, #72
	str	r4, [sp]
	str	r5, [sp, #4]
	orrs	r1, r0
	beq	.L31
	ldr	r1, [sp]
	mvns	r1, r1
	mov	r8, r1
	ldr	r1, .L32
	eors	r1, r0
	mov	r0, r8
	orrs	r1, r0
	movs	r0, #0
	cmp	r1, #0
	beq	.L27
.L23:
	add	sp, sp, #72
	@ sp needed
	pop	{r5, r6, r7}
	mov	r10, r7
	mov	r9, r6
	mov	r8, r5
	pop	{r4, r5, r6, r7, pc}
.L31:
	ldr	r1, [sp]
	mvns	r1, r1
	mov	r8, r1
.L27:
	ldr	r6, [r3, #8]
	ldr	r7, [r3, #12]
	ldr	r4, [r3, #16]
	ldr	r5, [r3, #20]
	ldr	r0, [r3, #24]
	ldr	r1, [r3, #28]
	str	r0, [sp, #8]
	str	r1, [sp, #12]
	ldr	r0, [r3, #32]
	ldr	r1, [r3, #36]
	str	r0, [sp, #32]
	str	r1, [sp, #36]
	ldr	r0, [r3, #40]
	ldr	r1, [r3, #44]
	str	r0, [sp, #40]
	str	r1, [sp, #44]
	ldr	r0, [r3, #48]
	ldr	r1, [r3, #52]
	str	r0, [sp, #48]
	str	r1, [sp, #52]
	ldr	r0, [r3, #56]
	ldr	r1, [r3, #60]
	mov	r3, r9
	lsls	r2, r2, #7
	str	r3, [sp, #16]
	lsrs	r3, r2, #7
	str	r3, [sp, #20]
	movs	r3, #0
	str	r0, [sp, #56]
	str	r1, [sp, #60]
	ldr	r1, [sp, #4]
	lsrs	r2, r1, #26
	adds	r2, r2, r6
	adcs	r3, r3, r7
	movs	r0, r2
	movs	r1, r3
	lsrs	r2, r3, #26
	movs	r3, #0
	adds	r2, r2, r4
	adcs	r3, r3, r5
	mvns	r4, r1
	mov	r5, ip
	str	r2, [sp, #24]
	str	r3, [sp, #28]
	ldr	r3, .L32
	lsls	r4, r4, #6
	str	r0, [sp, #64]
	str	r1, [sp, #68]
	eors	r3, r5
	mov	r1, r8
	mvns	r6, r0
	lsrs	r4, r4, #6
	orrs	r4, r3
	movs	r3, #0
	orrs	r6, r1
	ldr	r0, [sp, #24]
	ldr	r1, [sp, #28]
	lsrs	r2, r1, #26
	movs	r7, r4
	ldr	r4, [sp, #8]
	ldr	r5, [sp, #12]
	adds	r2, r2, r4
	adcs	r3, r3, r5
	mvns	r5, r0
	mvns	r0, r1
	str	r2, [sp, #8]
	str	r3, [sp, #12]
	movs	r3, #0
	ldr	r1, [sp, #12]
	lsls	r0, r0, #6
	lsrs	r2, r1, #26
	lsrs	r0, r0, #6
	orrs	r5, r6
	orrs	r0, r7
	ldr	r6, [sp, #32]
	ldr	r7, [sp, #36]
	adds	r6, r6, r2
	adcs	r7, r7, r3
	movs	r3, r7
	movs	r2, r6
	ldr	r6, [sp, #8]
	ldr	r7, [sp, #12]
	mvns	r4, r6
	mvns	r1, r7
	movs	r7, #0
	orrs	r4, r5
	lsrs	r6, r3, #26
	mov	ip, r4
	ldr	r4, [sp, #40]
	ldr	r5, [sp, #44]
	adds	r6, r6, r4
	adcs	r7, r7, r5
	movs	r5, r3
	mvns	r3, r3
	lsls	r1, r1, #6
	lsrs	r1, r1, #6
	lsls	r3, r3, #6
	movs	r4, r2
	orrs	r1, r0
	mvns	r2, r2
	mov	r0, ip
	lsrs	r3, r3, #6
	orrs	r3, r1
	movs	r1, #0
	orrs	r2, r0
	lsrs	r0, r7, #26
	str	r4, [sp, #40]
	str	r5, [sp, #44]
	ldr	r4, [sp, #48]
	ldr	r5, [sp, #52]
	adds	r0, r0, r4
	adcs	r1, r1, r5
	mvns	r4, r7
	lsls	r4, r4, #6
	mvns	r5, r6
	lsrs	r4, r4, #6
	orrs	r4, r3
	movs	r3, #0
	str	r0, [sp, #32]
	str	r1, [sp, #36]
	orrs	r5, r2
	lsrs	r2, r1, #26
	ldr	r0, [sp, #56]
	ldr	r1, [sp, #60]
	adds	r2, r2, r0
	adcs	r3, r3, r1
	ldr	r1, [sp, #32]
	mov	r9, r5
	mvns	r1, r1
	mov	r8, r1
	ldr	r1, [sp, #36]
	mov	r0, r8
	mvns	r5, r1
	lsls	r5, r5, #6
	lsrs	r5, r5, #6
	orrs	r5, r4
	mov	r1, r9
	mov	ip, r5
	movs	r5, #0
	orrs	r1, r0
	lsrs	r4, r3, #26
	mov	r8, r1
	ldr	r0, [sp, #16]
	ldr	r1, [sp, #20]
	adds	r4, r4, r0
	adcs	r5, r5, r1
	str	r4, [sp, #16]
	str	r5, [sp, #20]
	ldr	r4, [sp]
	ldr	r0, [sp, #64]
	ldr	r1, [sp, #68]
	orrs	r4, r0
	mov	r10, r4
	ldr	r4, [sp, #4]
	orrs	r4, r1
	mov	r9, r4
	ldr	r0, [sp, #24]
	ldr	r1, [sp, #28]
	mov	r4, r10
	orrs	r4, r0
	mov	r10, r4
	mov	r4, r9
	orrs	r1, r4
	mov	r4, r10
	mov	r9, r1
	ldr	r0, [sp, #8]
	ldr	r1, [sp, #12]
	orrs	r4, r0
	mov	r10, r4
	mov	r4, r9
	orrs	r1, r4
	mov	r9, r1
	ldr	r0, [sp, #40]
	ldr	r1, [sp, #44]
	mov	r4, r10
	orrs	r4, r0
	mov	r0, r9
	orrs	r1, r0
	mov	r9, r1
	movs	r1, r4
	ldr	r4, [sp, #32]
	ldr	r5, [sp, #36]
	orrs	r1, r6
	mov	r10, r1
	mov	r1, r9
	orrs	r1, r7
	movs	r6, r1
	movs	r0, r4
	mov	r1, r10
	orrs	r0, r1
	movs	r1, r0
	mvns	r7, r2
	orrs	r1, r2
	mov	r2, r8
	orrs	r6, r5
	orrs	r6, r3
	mvns	r3, r3
	ldr	r4, [sp, #16]
	ldr	r5, [sp, #20]
	orrs	r7, r2
	mov	r2, ip
	mvns	r0, r4
	lsls	r3, r3, #6
	lsrs	r3, r3, #6
	orrs	r3, r2
	ldr	r2, .L32+4
	lsls	r6, r6, #6
	lsrs	r6, r6, #6
	eors	r2, r5
	orrs	r3, r2
	orrs	r0, r7
	orrs	r1, r4
	orrs	r6, r5
	orrs	r0, r3
	orrs	r1, r6
	rsbs	r3, r0, #0
	adcs	r0, r0, r3
	rsbs	r3, r1, #0
	adcs	r1, r1, r3
	orrs	r0, r1
	b	.L23
.L33:
	.align	2
.L32:
	.word	67108863
	.word	33554431
	.size	w1745_ntzv, .-w1745_ntzv
	.align	1
	.p2align 2,,3
	.global	w1745_sbm
	.syntax unified
	.code	16
	.thumb_func
	.type	w1745_sbm, %function
w1745_sbm:
	@ args = 0, pretend = 0, frame = 72
	@ frame_needed = 0, uses_anonymous_args = 0
	push	{r4, r5, r6, r7, lr}
	sub	sp, sp, #76
	mov	r4, sp
	movs	r5, r0
	movs	r0, r4
	bl	p521_bytes_to_words
	ldr	r3, [r4, #68]
	ldr	r1, [r4, #64]
	lsls	r2, r3, #23
	lsrs	r6, r1, #9
	orrs	r6, r2
	lsrs	r7, r3, #9
	movs	r1, r4
	movs	r0, r5
	bl	p521_fe_unpack_words
	ldr	r2, [r5]
	ldr	r3, [r5, #4]
	adds	r2, r2, r6
	adcs	r3, r3, r7
	movs	r1, #0
	str	r2, [r5]
	str	r3, [r5, #4]
	movs	r0, r4
	movs	r2, #72
	bl	memset
	add	sp, sp, #76
	@ sp needed
	pop	{r4, r5, r6, r7, pc}
	.size	w1745_sbm, .-w1745_sbm
	.align	1
	.p2align 2,,3
	.global	w1745_sbl
	.syntax unified
	.code	16
	.thumb_func
	.type	w1745_sbl, %function
w1745_sbl:
	@ args = 0, pretend = 0, frame = 72
	@ frame_needed = 0, uses_anonymous_args = 0
	push	{r4, r5, lr}
	sub	sp, sp, #76
	mov	r5, sp
	movs	r4, r0
	movs	r0, r5
	bl	p521_bytes_to_words
	movs	r1, r5
	movs	r0, r4
	bl	p521_fe_unpack_words
	ldr	r2, [r4]
	ldr	r3, [r4, #8]
	ldr	r1, [r4, #4]
	ands	r3, r2
	ldr	r2, [r4, #12]
	ldr	r0, [r4, #68]
	ands	r2, r1
	ldr	r1, [r4, #16]
	ands	r3, r1
	ldr	r1, [r4, #20]
	ands	r2, r1
	ldr	r1, [r4, #24]
	ands	r3, r1
	ldr	r1, [r4, #28]
	ands	r2, r1
	ldr	r1, [r4, #32]
	ands	r3, r1
	ldr	r1, [r4, #36]
	ands	r2, r1
	ldr	r1, [r4, #40]
	ands	r3, r1
	ldr	r1, [r4, #44]
	ands	r2, r1
	ldr	r1, [r4, #48]
	ands	r3, r1
	ldr	r1, [r4, #52]
	ands	r2, r1
	ldr	r1, [r4, #56]
	ands	r3, r1
	mvns	r3, r3
	ldr	r1, [r4, #60]
	ands	r2, r1
	ldr	r1, .L36
	eors	r2, r1
	orrs	r3, r2
	rsbs	r2, r3, #0
	adcs	r3, r3, r2
	ldr	r2, [r4, #64]
	ldr	r1, .L36+4
	mvns	r2, r2
	eors	r1, r0
	orrs	r2, r1
	rsbs	r1, r2, #0
	adcs	r2, r2, r1
	ldr	r4, [r5, #68]
	ands	r2, r3
	ldr	r3, [r5, #64]
	lsls	r0, r4, #23
	lsrs	r3, r3, #9
	orrs	r3, r0
	lsrs	r4, r4, #9
	orrs	r4, r3
	subs	r3, r4, #1
	sbcs	r4, r4, r3
	movs	r1, #0
	movs	r0, r5
	orrs	r4, r2
	movs	r2, #72
	bl	memset
	movs	r0, #1
	eors	r0, r4
	add	sp, sp, #76
	@ sp needed
	pop	{r4, r5, pc}
.L37:
	.align	2
.L36:
	.word	67108863
	.word	33554431
	.size	w1745_sbl, .-w1745_sbl
	.align	1
	.p2align 2,,3
	.global	w1745_gb
	.syntax unified
	.code	16
	.thumb_func
	.type	w1745_gb, %function
w1745_gb:
	@ args = 0, pretend = 0, frame = 72
	@ frame_needed = 0, uses_anonymous_args = 0
	push	{r4, r5, r6, r7, lr}
	ldr	r4, [r1, #8]
	ldr	r5, [r1]
	ldr	r2, [r1, #4]
	sub	sp, sp, #76
	ldr	r3, [r1, #12]
	lsls	r6, r4, #26
	orrs	r2, r6
	str	r5, [sp]
	ldr	r5, [r1, #16]
	lsls	r6, r3, #26
	str	r2, [sp, #4]
	lsrs	r4, r4, #6
	ldr	r2, [r1, #20]
	orrs	r4, r6
	lsrs	r3, r3, #6
	lsls	r6, r5, #20
	orrs	r3, r6
	str	r4, [sp, #8]
	lsls	r6, r2, #20
	ldr	r4, [r1, #24]
	lsrs	r5, r5, #12
	orrs	r5, r6
	str	r3, [sp, #12]
	ldr	r3, [r1, #28]
	lsls	r6, r4, #14
	str	r5, [sp, #16]
	lsrs	r2, r2, #12
	ldr	r5, [r1, #32]
	orrs	r2, r6
	lsrs	r4, r4, #18
	lsls	r6, r3, #14
	orrs	r4, r6
	lsrs	r3, r3, #18
	lsls	r6, r5, #8
	orrs	r3, r6
	str	r2, [sp, #20]
	ldr	r2, [r1, #36]
	str	r3, [sp, #28]
	ldr	r3, [r1, #40]
	lsls	r6, r2, #8
	lsrs	r5, r5, #24
	orrs	r5, r6
	lsrs	r2, r2, #24
	lsls	r6, r3, #2
	orrs	r2, r6
	str	r4, [sp, #24]
	ldr	r4, [r1, #44]
	str	r5, [sp, #32]
	str	r2, [sp, #36]
	ldr	r5, [r1, #48]
	ldr	r2, [r1, #52]
	lsls	r6, r4, #2
	lsrs	r3, r3, #30
	orrs	r3, r6
	lsrs	r7, r5, #4
	lsls	r6, r2, #28
	orrs	r6, r7
	lsls	r5, r5, #28
	lsrs	r4, r4, #30
	orrs	r3, r5
	orrs	r4, r6
	str	r3, [sp, #40]
	str	r4, [sp, #44]
	ldr	r3, [r1, #60]
	ldr	r4, [r1, #56]
	lsls	r5, r3, #22
	lsrs	r6, r4, #10
	lsrs	r2, r2, #4
	lsls	r4, r4, #22
	orrs	r2, r4
	orrs	r5, r6
	ldr	r4, [r1, #64]
	str	r5, [sp, #52]
	str	r2, [sp, #48]
	ldr	r2, [r1, #68]
	lsrs	r5, r4, #16
	lsls	r1, r2, #16
	orrs	r1, r5
	mov	r5, sp
	lsls	r4, r4, #16
	lsrs	r3, r3, #10
	orrs	r3, r4
	str	r3, [sp, #56]
	lsrs	r3, r2, #16
	strb	r3, [r0, #1]
	str	r1, [sp, #60]
	str	r3, [sp, #64]
	movs	r1, #0
	movs	r3, r0
	movs	r4, r5
	lsrs	r2, r2, #24
	strb	r2, [r0]
	str	r1, [sp, #68]
	adds	r3, r3, #58
	subs	r0, r0, #6
.L39:
	ldr	r1, [r4]
	ldr	r2, [r4, #4]
	lsrs	r6, r1, #8
	strb	r1, [r3, #7]
	strb	r6, [r3, #6]
	lsrs	r6, r1, #16
	lsrs	r1, r1, #24
	strb	r1, [r3, #4]
	lsrs	r1, r2, #8
	strb	r2, [r3, #3]
	strb	r1, [r3, #2]
	lsrs	r1, r2, #16
	lsrs	r2, r2, #24
	strb	r6, [r3, #5]
	strb	r1, [r3, #1]
	strb	r2, [r3]
	subs	r3, r3, #8
	adds	r4, r4, #8
	cmp	r0, r3
	bne	.L39
	movs	r2, #72
	movs	r1, #0
	movs	r0, r5
	bl	memset
	add	sp, sp, #76
	@ sp needed
	pop	{r4, r5, r6, r7, pc}
	.size	w1745_gb, .-w1745_gb
	.ident	"GCC: (Arm GNU Toolchain 13.2.rel1 (Build arm-13.7)) 13.2.1 20231009"
