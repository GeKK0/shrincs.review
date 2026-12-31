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
	.type	p521_bytes_to_words, %function
p521_bytes_to_words:
	@ args = 0, pretend = 0, frame = 0
	@ frame_needed = 0, uses_anonymous_args = 0
	movs	r3, r1
	push	{r4, r5, lr}
	adds	r3, r3, #58
	ldrb	r4, [r3, #1]
	ldrb	r2, [r3]
	lsls	r4, r4, #8
	orrs	r4, r2
	ldrb	r2, [r3, #2]
	ldrb	r5, [r3, #3]
	lsls	r2, r2, #16
	orrs	r2, r4
	lsls	r5, r5, #24
	ldrb	r4, [r3, #5]
	orrs	r5, r2
	ldrb	r2, [r3, #4]
	lsls	r4, r4, #8
	orrs	r4, r2
	ldrb	r2, [r3, #6]
	ldrb	r3, [r3, #7]
	lsls	r2, r2, #16
	orrs	r2, r4
	lsls	r3, r3, #24
	orrs	r3, r2
	rev	r3, r3
	str	r3, [r0]
	movs	r3, r1
	@ sp needed
	rev	r5, r5
	str	r5, [r0, #4]
	adds	r3, r3, #50
	ldrb	r4, [r3, #1]
	ldrb	r2, [r3]
	lsls	r4, r4, #8
	orrs	r4, r2
	ldrb	r2, [r3, #2]
	ldrb	r5, [r3, #3]
	lsls	r2, r2, #16
	orrs	r2, r4
	lsls	r5, r5, #24
	ldrb	r4, [r3, #5]
	orrs	r5, r2
	ldrb	r2, [r3, #4]
	lsls	r4, r4, #8
	orrs	r4, r2
	ldrb	r2, [r3, #6]
	ldrb	r3, [r3, #7]
	lsls	r2, r2, #16
	orrs	r2, r4
	lsls	r3, r3, #24
	orrs	r3, r2
	rev	r3, r3
	str	r3, [r0, #8]
	movs	r3, r1
	rev	r5, r5
	str	r5, [r0, #12]
	adds	r3, r3, #42
	ldrb	r4, [r3, #1]
	ldrb	r2, [r3]
	lsls	r4, r4, #8
	orrs	r4, r2
	ldrb	r2, [r3, #2]
	ldrb	r5, [r3, #3]
	lsls	r2, r2, #16
	orrs	r2, r4
	lsls	r5, r5, #24
	ldrb	r4, [r3, #5]
	orrs	r5, r2
	ldrb	r2, [r3, #4]
	lsls	r4, r4, #8
	orrs	r4, r2
	ldrb	r2, [r3, #6]
	ldrb	r3, [r3, #7]
	lsls	r2, r2, #16
	orrs	r2, r4
	lsls	r3, r3, #24
	orrs	r3, r2
	rev	r3, r3
	str	r3, [r0, #16]
	movs	r3, r1
	rev	r5, r5
	adds	r3, r3, #34
	str	r5, [r0, #20]
	ldrb	r2, [r3]
	ldrb	r4, [r3, #1]
	ldrb	r5, [r3, #3]
	lsls	r4, r4, #8
	orrs	r4, r2
	ldrb	r2, [r3, #2]
	lsls	r5, r5, #24
	lsls	r2, r2, #16
	orrs	r2, r4
	ldrb	r4, [r3, #5]
	orrs	r5, r2
	ldrb	r2, [r3, #4]
	lsls	r4, r4, #8
	orrs	r4, r2
	ldrb	r2, [r3, #6]
	ldrb	r3, [r3, #7]
	lsls	r2, r2, #16
	orrs	r2, r4
	movs	r4, r1
	lsls	r3, r3, #24
	orrs	r3, r2
	rev	r5, r5
	rev	r3, r3
	str	r3, [r0, #24]
	str	r5, [r0, #28]
	ldrb	r2, [r1, #27]
	ldrb	r3, [r1, #26]
	lsls	r2, r2, #8
	orrs	r2, r3
	ldrb	r3, [r1, #28]
	ldrb	r5, [r1, #29]
	lsls	r3, r3, #16
	orrs	r3, r2
	lsls	r5, r5, #24
	orrs	r5, r3
	ldrb	r3, [r1, #31]
	ldrb	r2, [r1, #30]
	adds	r4, r4, #26
	lsls	r3, r3, #8
	orrs	r3, r2
	ldrb	r2, [r4, #6]
	rev	r5, r5
	lsls	r2, r2, #16
	orrs	r2, r3
	ldrb	r3, [r4, #7]
	str	r5, [r0, #36]
	lsls	r3, r3, #24
	orrs	r3, r2
	rev	r3, r3
	str	r3, [r0, #32]
	ldrb	r3, [r1, #19]
	ldrb	r2, [r1, #18]
	lsls	r3, r3, #8
	orrs	r3, r2
	ldrb	r2, [r1, #20]
	ldrb	r4, [r1, #22]
	lsls	r2, r2, #16
	orrs	r2, r3
	ldrb	r3, [r1, #21]
	lsls	r3, r3, #24
	orrs	r3, r2
	ldrb	r2, [r1, #23]
	rev	r3, r3
	lsls	r2, r2, #8
	orrs	r2, r4
	ldrb	r4, [r1, #24]
	lsls	r4, r4, #16
	orrs	r4, r2
	ldrb	r2, [r1, #25]
	str	r3, [r0, #44]
	lsls	r2, r2, #24
	orrs	r2, r4
	rev	r2, r2
	str	r2, [r0, #40]
	ldrb	r3, [r1, #11]
	ldrb	r2, [r1, #10]
	lsls	r3, r3, #8
	orrs	r3, r2
	ldrb	r2, [r1, #12]
	lsls	r2, r2, #16
	orrs	r2, r3
	ldrb	r3, [r1, #13]
	ldrb	r4, [r1, #14]
	lsls	r3, r3, #24
	orrs	r3, r2
	ldrb	r2, [r1, #15]
	rev	r3, r3
	lsls	r2, r2, #8
	orrs	r2, r4
	ldrb	r4, [r1, #16]
	lsls	r4, r4, #16
	orrs	r4, r2
	ldrb	r2, [r1, #17]
	str	r3, [r0, #52]
	lsls	r2, r2, #24
	orrs	r2, r4
	rev	r2, r2
	str	r2, [r0, #48]
	ldrb	r3, [r1, #3]
	ldrb	r2, [r1, #2]
	lsls	r3, r3, #8
	orrs	r3, r2
	ldrb	r2, [r1, #4]
	ldrb	r4, [r1, #6]
	lsls	r2, r2, #16
	orrs	r2, r3
	ldrb	r3, [r1, #5]
	lsls	r3, r3, #24
	orrs	r3, r2
	ldrb	r2, [r1, #7]
	rev	r3, r3
	lsls	r2, r2, #8
	orrs	r2, r4
	ldrb	r4, [r1, #8]
	lsls	r4, r4, #16
	orrs	r4, r2
	ldrb	r2, [r1, #9]
	str	r3, [r0, #60]
	lsls	r2, r2, #24
	orrs	r2, r4
	rev	r2, r2
	str	r2, [r0, #56]
	ldrb	r3, [r1, #1]
	ldrb	r2, [r1]
	lsls	r3, r3, #8
	orrs	r3, r2
	rev16	r3, r3
	uxth	r3, r3
	str	r3, [r0, #64]
	movs	r3, #0
	str	r3, [r0, #68]
	pop	{r4, r5, pc}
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
	ldr	r4, .L4
	eors	r2, r4
	mvns	r4, r5
	orrs	r3, r2
	ldr	r5, [sp, #52]
	rsbs	r2, r3, #0
	adcs	r3, r3, r2
	ldr	r2, .L4+4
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
.L5:
	.align	2
.L4:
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
	bne	.L8
	adds	r4, r6, #1
	beq	.L12
.L9:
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
.L12:
	ldr	r4, .L13
	ldr	r3, [sp, #60]
	cmp	r3, r4
	bne	.L9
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
	bne	.L9
	ldr	r4, .L13+4
	cmp	r5, r4
	bne	.L9
.L8:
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
	b	.L9
.L14:
	.align	2
.L13:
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
	ldr	r2, .L16
	lsls	r1, r1, #6
	lsrs	r1, r1, #6
	eors	r2, r1
	orrs	r3, r2
	rsbs	r2, r3, #0
	adcs	r3, r3, r2
	mvns	r2, r6
	ldr	r1, .L16+4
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
.L17:
	.align	2
.L16:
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
	beq	.L26
	ldr	r1, [sp]
	mvns	r1, r1
	mov	r8, r1
	ldr	r1, .L27
	eors	r1, r0
	mov	r0, r8
	orrs	r1, r0
	movs	r0, #0
	cmp	r1, #0
	beq	.L22
.L18:
	add	sp, sp, #72
	@ sp needed
	pop	{r5, r6, r7}
	mov	r10, r7
	mov	r9, r6
	mov	r8, r5
	pop	{r4, r5, r6, r7, pc}
.L26:
	ldr	r1, [sp]
	mvns	r1, r1
	mov	r8, r1
.L22:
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
	ldr	r3, .L27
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
	ldr	r2, .L27+4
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
	b	.L18
.L28:
	.align	2
.L27:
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
	mov	lr, r10
	mov	r7, r9
	mov	r6, r8
	push	{r6, r7, lr}
	sub	sp, sp, #72
	mov	r5, sp
	movs	r4, r0
	movs	r0, r5
	bl	p521_bytes_to_words
	ldr	r3, [r5, #68]
	ldr	r6, [sp, #4]
	ldr	r7, [sp, #8]
	mov	r9, r3
	lsrs	r3, r6, #26
	mov	ip, r3
	lsrs	r3, r7, #26
	mov	r8, r3
	mov	r1, r8
	ldr	r2, [sp, #12]
	lsls	r7, r7, #6
	lsls	r3, r2, #6
	orrs	r3, r1
	lsls	r3, r3, #6
	lsrs	r3, r3, #6
	str	r3, [r4, #12]
	ldr	r3, [sp, #16]
	mov	r1, ip
	mov	ip, r3
	lsrs	r3, r3, #20
	mov	r8, r3
	orrs	r7, r1
	mov	r1, r8
	str	r7, [r4, #8]
	ldr	r7, [sp, #20]
	lsrs	r2, r2, #20
	lsls	r3, r7, #12
	orrs	r3, r1
	lsls	r3, r3, #6
	lsrs	r3, r3, #6
	str	r3, [r4, #20]
	ldr	r3, [sp, #24]
	mov	r1, ip
	mov	ip, r3
	lsrs	r3, r3, #14
	mov	r8, r3
	lsls	r1, r1, #12
	orrs	r2, r1
	mov	r1, r8
	str	r2, [r4, #16]
	ldr	r2, [sp, #28]
	lsrs	r7, r7, #14
	lsls	r3, r2, #18
	orrs	r3, r1
	mov	r1, ip
	lsls	r3, r3, #6
	lsls	r1, r1, #18
	orrs	r7, r1
	lsrs	r3, r3, #6
	str	r7, [r4, #24]
	str	r3, [r4, #28]
	ldr	r7, [sp, #32]
	ldr	r3, [sp, #36]
	lsrs	r2, r2, #8
	mov	ip, r3
	lsrs	r3, r7, #8
	mov	r8, r3
	mov	r3, ip
	mov	r1, r8
	lsls	r3, r3, #24
	orrs	r3, r1
	lsls	r3, r3, #6
	lsrs	r3, r3, #6
	str	r3, [r4, #36]
	mov	r3, ip
	lsls	r7, r7, #24
	orrs	r2, r7
	ldr	r7, [sp, #40]
	lsrs	r3, r3, #2
	lsls	r1, r7, #30
	orrs	r3, r1
	str	r3, [r4, #40]
	lsls	r3, r7, #4
	lsrs	r3, r3, #6
	str	r3, [r4, #44]
	ldr	r3, [sp, #48]
	str	r2, [r4, #32]
	mov	ip, r3
	ldr	r2, [sp, #44]
	lsrs	r7, r7, #28
	lsls	r1, r2, #4
	orrs	r7, r1
	mov	r1, ip
	ldr	r3, [sp, #52]
	lsls	r1, r1, #4
	lsrs	r2, r2, #28
	orrs	r2, r1
	lsls	r1, r3, #10
	mov	r8, r1
	mov	r1, ip
	lsrs	r1, r1, #22
	mov	ip, r1
	mov	r10, r3
	mov	r1, r8
	mov	r3, ip
	orrs	r1, r3
	mov	r3, r10
	mov	ip, r1
	str	r7, [r4, #48]
	ldr	r7, [sp, #56]
	lsrs	r3, r3, #22
	lsls	r1, r7, #10
	orrs	r3, r1
	mov	r1, ip
	lsls	r2, r2, #6
	ldr	r0, [r5, #64]
	lsrs	r2, r2, #6
	lsls	r3, r3, #6
	str	r2, [r4, #52]
	str	r1, [r4, #56]
	ldr	r2, [sp, #60]
	lsrs	r3, r3, #6
	ldr	r1, .L30
	str	r3, [r4, #60]
	lsls	r3, r0, #16
	ands	r1, r3
	lsrs	r7, r7, #16
	lsls	r3, r2, #16
	orrs	r7, r3
	mov	r3, r9
	lsrs	r2, r2, #16
	orrs	r2, r1
	str	r7, [r4, #64]
	lsls	r6, r6, #6
	str	r2, [r4, #68]
	lsls	r7, r3, #23
	lsrs	r2, r0, #9
	ldr	r0, [sp]
	lsrs	r1, r6, #6
	orrs	r2, r7
	lsrs	r3, r3, #9
	adds	r2, r2, r0
	adcs	r3, r3, r1
	movs	r1, #0
	str	r2, [r4]
	str	r3, [r4, #4]
	movs	r0, r5
	movs	r2, #72
	bl	memset
	add	sp, sp, #72
	@ sp needed
	pop	{r5, r6, r7}
	mov	r10, r7
	mov	r9, r6
	mov	r8, r5
	pop	{r4, r5, r6, r7, pc}
.L31:
	.align	2
.L30:
	.word	33488896
	.size	w1745_sbm, .-w1745_sbm
	.align	1
	.p2align 2,,3
	.global	w1745_sbl
	.syntax unified
	.code	16
	.thumb_func
	.type	w1745_sbl, %function
w1745_sbl:
	@ args = 0, pretend = 0, frame = 120
	@ frame_needed = 0, uses_anonymous_args = 0
	push	{r4, r5, r6, r7, lr}
	mov	lr, fp
	mov	r7, r10
	mov	r6, r9
	mov	r5, r8
	movs	r4, r0
	push	{r5, r6, r7, lr}
	sub	sp, sp, #124
	add	r0, sp, #48
	bl	p521_bytes_to_words
	ldr	r1, [sp, #52]
	ldr	r3, [sp, #48]
	lsls	r2, r1, #6
	lsrs	r0, r2, #6
	str	r0, [sp, #4]
	ldr	r2, [sp, #56]
	str	r0, [r4, #4]
	ldr	r0, [sp, #60]
	str	r3, [sp]
	str	r3, [r4]
	lsrs	r5, r2, #26
	lsls	r3, r0, #6
	lsls	r2, r2, #6
	lsrs	r1, r1, #26
	orrs	r1, r2
	orrs	r3, r5
	ldr	r2, [sp, #64]
	str	r1, [sp, #28]
	str	r1, [r4, #8]
	lsls	r3, r3, #6
	ldr	r1, [sp, #68]
	lsrs	r3, r3, #6
	str	r3, [sp, #8]
	str	r3, [r4, #12]
	lsrs	r5, r2, #20
	lsrs	r0, r0, #20
	lsls	r3, r1, #12
	orrs	r3, r5
	movs	r5, r0
	lsls	r2, r2, #12
	ldr	r0, [sp, #76]
	orrs	r5, r2
	ldr	r2, [sp, #72]
	lsls	r3, r3, #6
	lsrs	r6, r3, #6
	str	r5, [sp, #32]
	str	r5, [r4, #16]
	lsls	r3, r0, #18
	lsrs	r5, r2, #14
	orrs	r3, r5
	lsls	r2, r2, #18
	lsrs	r1, r1, #14
	orrs	r1, r2
	lsls	r3, r3, #6
	str	r6, [sp, #12]
	str	r6, [r4, #20]
	str	r1, [sp, #36]
	lsrs	r6, r3, #6
	str	r1, [r4, #24]
	ldr	r3, [sp, #84]
	ldr	r1, [sp, #80]
	lsrs	r0, r0, #8
	lsrs	r5, r1, #8
	lsls	r2, r3, #24
	orrs	r2, r5
	movs	r5, r0
	str	r6, [sp, #16]
	str	r6, [r4, #28]
	lsls	r2, r2, #6
	ldr	r6, [sp, #88]
	lsrs	r2, r2, #6
	str	r2, [sp, #20]
	str	r2, [r4, #36]
	lsrs	r3, r3, #2
	lsls	r2, r6, #30
	orrs	r3, r2
	lsls	r1, r1, #24
	orrs	r5, r1
	movs	r1, r3
	str	r5, [sp, #40]
	str	r5, [r4, #32]
	ldr	r5, [sp, #92]
	lsls	r3, r6, #4
	str	r1, [sp, #44]
	ldr	r2, [sp, #96]
	lsrs	r7, r3, #6
	lsrs	r6, r6, #28
	lsls	r3, r5, #4
	ldr	r0, [sp, #100]
	orrs	r6, r3
	lsrs	r5, r5, #28
	lsls	r3, r2, #4
	orrs	r5, r3
	ldr	r3, [sp, #104]
	str	r1, [r4, #40]
	lsrs	r2, r2, #22
	lsls	r1, r0, #10
	orrs	r2, r1
	lsrs	r0, r0, #22
	lsls	r1, r3, #10
	orrs	r0, r1
	mov	r8, r7
	str	r7, [r4, #44]
	lsls	r0, r0, #6
	ldr	r7, [sp, #108]
	lsrs	r1, r0, #6
	mov	r10, r7
	str	r1, [sp, #24]
	ldr	r7, [sp, #116]
	str	r1, [r4, #60]
	ldr	r1, [sp, #112]
	mov	r9, r7
	lsls	r7, r1, #16
	mov	ip, r7
	ldr	r7, .L33
	lsrs	r3, r3, #16
	mov	fp, r7
	mov	r7, ip
	mov	r0, fp
	ands	r7, r0
	mov	ip, r7
	mov	r7, r10
	lsls	r7, r7, #16
	orrs	r3, r7
	mov	r7, r10
	lsrs	r7, r7, #16
	mov	r10, r7
	mov	r7, ip
	mov	r0, r10
	lsls	r5, r5, #6
	orrs	r7, r0
	lsrs	r5, r5, #6
	ldr	r0, [sp, #32]
	str	r6, [r4, #48]
	str	r5, [r4, #52]
	str	r2, [r4, #56]
	str	r3, [r4, #64]
	str	r7, [r4, #68]
	ldr	r4, [sp, #28]
	mov	ip, r7
	ands	r4, r0
	ldr	r7, [sp, #12]
	ldr	r0, [sp, #8]
	mvns	r3, r3
	ands	r0, r7
	mov	r10, r0
	mov	r7, r10
	ldr	r0, [sp]
	lsrs	r1, r1, #9
	ands	r4, r0
	ldr	r0, [sp, #4]
	ands	r0, r7
	mov	r10, r0
	mov	r7, r10
	ldr	r0, [sp, #36]
	ands	r4, r0
	ldr	r0, [sp, #16]
	ands	r0, r7
	mov	r10, r0
	mov	r7, r10
	ldr	r0, [sp, #40]
	ands	r4, r0
	ldr	r0, [sp, #20]
	ands	r0, r7
	mov	r10, r0
	ldr	r0, [sp, #44]
	ands	r0, r4
	mov	fp, r0
	mov	r4, r8
	mov	r0, r10
	ands	r4, r0
	mov	r0, fp
	ands	r6, r0
	ands	r2, r6
	ldr	r0, [sp, #24]
	mvns	r2, r2
	ands	r5, r4
	ldr	r4, .L33+4
	ands	r0, r5
	eors	r0, r4
	mov	r4, ip
	orrs	r2, r0
	rsbs	r0, r2, #0
	adcs	r2, r2, r0
	ldr	r0, .L33+8
	eors	r0, r4
	orrs	r3, r0
	rsbs	r0, r3, #0
	adcs	r3, r3, r0
	ands	r3, r2
	mov	r2, r9
	lsls	r2, r2, #23
	orrs	r1, r2
	mov	r2, r9
	lsrs	r2, r2, #9
	orrs	r1, r2
	subs	r2, r1, #1
	sbcs	r1, r1, r2
	movs	r4, r1
	movs	r2, #72
	movs	r1, #0
	add	r0, sp, #48
	orrs	r4, r3
	bl	memset
	add	r3, sp, #48
	movs	r0, #1
	eors	r0, r4
	add	sp, sp, #124
	@ sp needed
	pop	{r4, r5, r6, r7}
	mov	fp, r7
	mov	r10, r6
	mov	r9, r5
	mov	r8, r4
	pop	{r4, r5, r6, r7, pc}
.L34:
	.align	2
.L33:
	.word	33488896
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
	@ args = 0, pretend = 0, frame = 112
	@ frame_needed = 0, uses_anonymous_args = 0
	push	{r4, r5, r6, r7, lr}
	mov	lr, fp
	mov	r7, r10
	mov	r6, r9
	mov	r5, r8
	push	{r5, r6, r7, lr}
	ldr	r4, [r1]
	ldr	r6, [r1, #8]
	ldr	r2, [r1, #12]
	sub	sp, sp, #116
	ldr	r5, [r1, #16]
	mov	ip, r4
	lsls	r3, r6, #26
	str	r4, [sp, #40]
	lsrs	r6, r6, #6
	lsls	r4, r2, #26
	orrs	r6, r4
	lsrs	r2, r2, #6
	lsls	r4, r5, #20
	orrs	r2, r4
	ldr	r4, [r1, #24]
	ldr	r7, [r1, #4]
	mov	r9, r4
	orrs	r7, r3
	ldr	r3, [r1, #20]
	lsrs	r5, r5, #12
	lsls	r4, r3, #20
	orrs	r5, r4
	mov	r4, r9
	str	r2, [sp, #12]
	str	r2, [sp, #52]
	ldr	r2, [r1, #28]
	lsls	r4, r4, #14
	lsrs	r3, r3, #12
	orrs	r3, r4
	str	r5, [sp, #32]
	mov	r4, r9
	str	r5, [sp, #56]
	lsls	r5, r2, #14
	mov	r8, r5
	str	r3, [sp, #16]
	str	r3, [sp, #60]
	ldr	r3, [r1, #32]
	lsrs	r5, r4, #18
	mov	r10, r3
	movs	r4, r5
	mov	r5, r8
	orrs	r5, r4
	mov	r4, r10
	lsls	r4, r4, #8
	str	r5, [sp, #8]
	movs	r5, r4
	ldr	r4, [r1, #40]
	lsrs	r2, r2, #18
	mov	r8, r4
	orrs	r5, r2
	ldr	r4, [r1, #44]
	movs	r2, r5
	ldr	r5, [sp, #8]
	mov	r9, r4
	mov	r4, r10
	str	r5, [sp, #64]
	mov	r5, r8
	ldr	r3, [r1, #36]
	str	r2, [sp, #20]
	str	r2, [sp, #68]
	lsrs	r4, r4, #24
	lsls	r2, r3, #8
	orrs	r4, r2
	lsls	r2, r5, #2
	mov	r5, r9
	lsls	r5, r5, #2
	mov	r10, r5
	mov	r5, r8
	lsrs	r5, r5, #30
	mov	r8, r5
	lsrs	r3, r3, #24
	orrs	r3, r2
	str	r7, [sp, #44]
	str	r6, [sp, #48]
	str	r4, [sp, #72]
	str	r3, [sp, #24]
	str	r3, [sp, #76]
	ldr	r3, [r1, #48]
	ldr	r2, [r1, #52]
	mov	r5, r10
	str	r2, [sp, #4]
	mov	r2, r8
	orrs	r5, r2
	mov	r8, r5
	mov	r5, r9
	ldr	r2, [sp, #4]
	lsrs	r5, r5, #30
	mov	r9, r5
	lsrs	r5, r3, #4
	mov	fp, r5
	lsls	r5, r2, #28
	mov	r10, r5
	mov	r5, fp
	mov	r2, r10
	orrs	r5, r2
	mov	r10, r5
	mov	r5, r8
	lsls	r2, r3, #28
	orrs	r2, r5
	mov	r3, r10
	mov	r5, r9
	orrs	r5, r3
	ldr	r3, [r1, #56]
	str	r5, [sp, #28]
	mov	r10, r3
	ldr	r3, [r1, #60]
	str	r5, [sp, #84]
	mov	r5, r10
	mov	r9, r3
	lsrs	r5, r5, #10
	mov	r8, r5
	mov	r5, r9
	lsls	r5, r5, #22
	mov	fp, r5
	ldr	r3, [sp, #4]
	mov	r5, r8
	lsrs	r3, r3, #4
	str	r3, [sp, #4]
	mov	r3, fp
	orrs	r5, r3
	mov	r3, r10
	lsls	r3, r3, #22
	mov	fp, r5
	movs	r5, r3
	ldr	r3, [sp, #4]
	str	r2, [sp, #80]
	orrs	r5, r3
	mov	r3, fp
	str	r3, [sp, #92]
	ldr	r3, [r1, #64]
	ldr	r1, [r1, #68]
	mov	r10, r5
	str	r5, [sp, #88]
	movs	r5, r1
	mov	r1, r9
	lsrs	r1, r1, #10
	str	r1, [sp, #36]
	lsrs	r1, r3, #16
	mov	r9, r1
	lsls	r1, r5, #16
	mov	r8, r1
	str	r3, [sp, #4]
	mov	r1, r9
	mov	r3, r8
	orrs	r1, r3
	mov	r8, r1
	ldr	r3, [sp, #4]
	ldr	r1, [sp, #36]
	lsls	r3, r3, #16
	orrs	r1, r3
	str	r1, [sp, #4]
	mov	r3, r8
	str	r1, [sp, #96]
	movs	r1, #0
	str	r3, [sp, #100]
	str	r1, [sp, #108]
	lsrs	r3, r5, #16
	lsrs	r1, r5, #24
	strb	r1, [r0]
	strb	r3, [r0, #1]
	mov	r1, ip
	str	r3, [sp, #104]
	movs	r3, #65
	strb	r1, [r0, r3]
	lsrs	r1, r1, #8
	subs	r3, r3, #1
	strb	r1, [r0, r3]
	mov	r1, ip
	subs	r3, r3, #1
	lsrs	r1, r1, #16
	strb	r1, [r0, r3]
	mov	r1, ip
	lsrs	r3, r1, #24
	movs	r1, #62
	strb	r3, [r0, r1]
	movs	r3, #61
	lsrs	r1, r7, #8
	strb	r7, [r0, r3]
	subs	r3, r3, #1
	strb	r1, [r0, r3]
	lsrs	r1, r7, #16
	subs	r3, r3, #1
	strb	r1, [r0, r3]
	lsrs	r7, r7, #24
	subs	r3, r3, #1
	strb	r7, [r0, r3]
	subs	r3, r3, #1
	strb	r6, [r0, r3]
	lsrs	r7, r6, #8
	subs	r3, r3, #1
	strb	r7, [r0, r3]
	lsrs	r7, r6, #16
	subs	r3, r3, #1
	strb	r7, [r0, r3]
	lsrs	r6, r6, #24
	ldr	r7, [sp, #12]
	subs	r3, r3, #1
	strb	r6, [r0, r3]
	subs	r3, r3, #1
	strb	r7, [r0, r3]
	lsrs	r6, r7, #8
	subs	r3, r3, #1
	strb	r6, [r0, r3]
	lsrs	r6, r7, #16
	subs	r3, r3, #1
	strb	r6, [r0, r3]
	movs	r6, #50
	lsrs	r3, r7, #24
	strb	r3, [r0, r6]
	movs	r3, #49
	ldr	r5, [sp, #32]
	strb	r5, [r0, r3]
	lsrs	r6, r5, #8
	subs	r3, r3, #1
	strb	r6, [r0, r3]
	lsrs	r6, r5, #16
	subs	r3, r3, #1
	strb	r6, [r0, r3]
	lsrs	r5, r5, #24
	ldr	r6, [sp, #16]
	subs	r3, r3, #1
	strb	r5, [r0, r3]
	subs	r3, r3, #1
	strb	r6, [r0, r3]
	lsrs	r5, r6, #8
	subs	r3, r3, #1
	strb	r5, [r0, r3]
	lsrs	r5, r6, #16
	subs	r3, r3, #1
	strb	r5, [r0, r3]
	movs	r5, #42
	lsrs	r3, r6, #24
	strb	r3, [r0, r5]
	movs	r3, #41
	ldr	r6, [sp, #8]
	strb	r6, [r0, r3]
	lsrs	r5, r6, #8
	subs	r3, r3, #1
	strb	r5, [r0, r3]
	lsrs	r5, r6, #16
	subs	r3, r3, #1
	strb	r5, [r0, r3]
	movs	r5, #38
	lsrs	r3, r6, #24
	strb	r3, [r0, r5]
	movs	r3, #37
	ldr	r6, [sp, #20]
	strb	r6, [r0, r3]
	lsrs	r5, r6, #8
	subs	r3, r3, #1
	strb	r5, [r0, r3]
	lsrs	r5, r6, #16
	subs	r3, r3, #1
	strb	r5, [r0, r3]
	movs	r5, #34
	lsrs	r3, r6, #24
	strb	r3, [r0, r5]
	movs	r3, #33
	lsrs	r5, r4, #8
	strb	r4, [r0, r3]
	subs	r3, r3, #1
	strb	r5, [r0, r3]
	lsrs	r3, r4, #16
	lsrs	r4, r4, #24
	strb	r3, [r0, #31]
	strb	r4, [r0, #30]
	ldr	r4, [sp, #24]
	ldr	r5, [sp, #28]
	lsrs	r3, r4, #8
	strb	r3, [r0, #28]
	lsrs	r3, r4, #16
	strb	r3, [r0, #27]
	lsrs	r3, r4, #24
	strb	r3, [r0, #26]
	lsrs	r3, r2, #8
	strb	r3, [r0, #24]
	lsrs	r3, r2, #16
	strb	r3, [r0, #23]
	lsrs	r3, r5, #8
	strb	r3, [r0, #20]
	lsrs	r3, r5, #16
	strb	r3, [r0, #19]
	lsrs	r3, r5, #24
	strb	r3, [r0, #18]
	mov	r3, r10
	strb	r3, [r0, #17]
	lsrs	r3, r3, #8
	strb	r3, [r0, #16]
	mov	r3, r10
	lsrs	r3, r3, #16
	strb	r3, [r0, #15]
	mov	r3, r10
	lsrs	r3, r3, #24
	strb	r3, [r0, #14]
	mov	r3, fp
	strb	r3, [r0, #13]
	lsrs	r3, r3, #8
	strb	r3, [r0, #12]
	mov	r3, fp
	lsrs	r3, r3, #16
	strb	r3, [r0, #11]
	mov	r3, fp
	strb	r2, [r0, #25]
	lsrs	r2, r2, #24
	strb	r2, [r0, #22]
	ldr	r2, [sp, #4]
	lsrs	r3, r3, #24
	strb	r3, [r0, #10]
	lsrs	r3, r2, #8
	strb	r3, [r0, #8]
	lsrs	r3, r2, #16
	strb	r3, [r0, #7]
	mov	r3, r8
	strb	r3, [r0, #5]
	lsrs	r3, r3, #8
	strb	r3, [r0, #4]
	mov	r3, r8
	lsrs	r3, r3, #16
	strb	r3, [r0, #3]
	mov	r3, r8
	strb	r4, [r0, #29]
	lsrs	r1, r2, #24
	lsrs	r3, r3, #24
	add	r4, sp, #40
	strb	r5, [r0, #21]
	strb	r2, [r0, #9]
	strb	r1, [r0, #6]
	strb	r3, [r0, #2]
	movs	r2, #72
	movs	r1, #0
	movs	r0, r4
	bl	memset
	add	sp, sp, #116
	@ sp needed
	pop	{r4, r5, r6, r7}
	mov	fp, r7
	mov	r10, r6
	mov	r9, r5
	mov	r8, r4
	pop	{r4, r5, r6, r7, pc}
	.size	w1745_gb, .-w1745_gb
	.ident	"GCC: (Arm GNU Toolchain 13.2.rel1 (Build arm-13.7)) 13.2.1 20231009"
