	.file	"w1542_probe.c"
	.section	.text
	.align 4
	.global	wscmov
	.type	wscmov, @function
wscmov:
	l.addi	r1, r1, -36
	l.movhi	r19, hi(0)
	l.sw	0(r1), r5
	l.lwz	r25, 0(r1)
	l.sw	4(r1), r16
	l.sfne	r25, r19
	l.sw	8(r1), r18
	l.ori	r19, r0, 31
	l.sw	12(r1), r20
	l.sw	16(r1), r22
	l.sw	20(r1), r24
	l.sw	24(r1), r26
	l.sw	28(r1), r28
	l.sw	32(r1), r9
	l.movhi	r17, hi(0)
	l.bnf	.L4
	l.sra	r19, r25, r19
	l.movhi	r29, hi(0)
.L2:
	l.sfne	r17, r25
	l.bf	.L3
	l.ori	r27, r0, 1
	l.movhi	r27, hi(0)
.L3:
	l.sub	r21, r17, r19
	l.addi	r23, r25, -1
	l.sub	r19, r19, r29
	l.sub	r17, r17, r25
	l.sub	r21, r21, r27
	l.lwz	r28, 0(r4)
	l.lwz	r26, 4(r4)
	l.lwz	r24, 8(r4)
	l.lwz	r22, 12(r4)
	l.lwz	r20, 16(r4)
	l.lwz	r9, 20(r4)
	l.lwz	r18, 24(r4)
	l.lwz	r16, 28(r4)
	l.lwz	r5, 32(r4)
	l.lwz	r6, 36(r4)
	l.and	r28, r28, r21
	l.and	r26, r26, r17
	l.and	r24, r24, r21
	l.and	r22, r22, r17
	l.and	r20, r20, r21
	l.and	r9, r9, r17
	l.and	r18, r18, r21
	l.and	r16, r16, r17
	l.and	r5, r5, r21
	l.and	r6, r6, r17
	l.lwz	r7, 0(r3)
	l.lwz	r8, 4(r3)
	l.lwz	r11, 8(r3)
	l.lwz	r12, 12(r3)
	l.lwz	r15, 16(r3)
	l.lwz	r13, 20(r3)
	l.lwz	r31, 24(r3)
	l.lwz	r29, 28(r3)
	l.lwz	r27, 32(r3)
	l.lwz	r25, 36(r3)
	l.and	r7, r7, r19
	l.and	r8, r8, r23
	l.and	r11, r11, r19
	l.and	r12, r12, r23
	l.and	r15, r15, r19
	l.and	r13, r13, r23
	l.and	r31, r31, r19
	l.and	r29, r29, r23
	l.and	r27, r27, r19
	l.and	r25, r25, r23
	l.or	r7, r7, r28
	l.or	r8, r8, r26
	l.or	r11, r11, r24
	l.or	r12, r12, r22
	l.or	r15, r15, r20
	l.or	r13, r13, r9
	l.or	r31, r31, r18
	l.or	r29, r29, r16
	l.or	r27, r27, r5
	l.or	r25, r25, r6
	l.lwz	r18, 40(r4)
	l.sw	0(r3), r7
	l.and	r18, r18, r21
	l.sw	4(r3), r8
	l.sw	8(r3), r11
	l.sw	12(r3), r12
	l.sw	16(r3), r15
	l.sw	20(r3), r13
	l.sw	24(r3), r31
	l.sw	28(r3), r29
	l.sw	32(r3), r27
	l.sw	36(r3), r25
	l.lwz	r11, 40(r3)
	l.lwz	r16, 44(r4)
	l.and	r11, r11, r19
	l.lwz	r9, 48(r4)
	l.lwz	r20, 52(r4)
	l.lwz	r5, 56(r4)
	l.lwz	r6, 60(r4)
	l.lwz	r7, 64(r4)
	l.lwz	r8, 68(r4)
	l.lwz	r25, 68(r3)
	l.and	r16, r16, r17
	l.and	r9, r9, r21
	l.and	r4, r20, r17
	l.lwz	r12, 44(r3)
	l.lwz	r15, 48(r3)
	l.lwz	r13, 52(r3)
	l.lwz	r31, 56(r3)
	l.lwz	r29, 60(r3)
	l.lwz	r27, 64(r3)
	l.and	r12, r12, r23
	l.and	r15, r15, r19
	l.and	r13, r13, r23
	l.and	r31, r31, r19
	l.and	r5, r5, r21
	l.and	r6, r6, r17
	l.and	r27, r27, r19
	l.and	r29, r29, r23
	l.and	r19, r25, r23
	l.and	r21, r7, r21
	l.and	r17, r8, r17
	l.or	r11, r11, r18
	l.or	r12, r12, r16
	l.or	r15, r15, r9
	l.or	r13, r13, r4
	l.or	r25, r31, r5
	l.or	r23, r29, r6
	l.or	r21, r27, r21
	l.or	r17, r19, r17
	l.sw	40(r3), r11
	l.sw	44(r3), r12
	l.sw	48(r3), r15
	l.sw	52(r3), r13
	l.sw	56(r3), r25
	l.sw	60(r3), r23
	l.sw	64(r3), r21
	l.sw	68(r3), r17
	l.movhi	r11, hi(0)
	l.lwz	r16, 4(r1)
	l.lwz	r18, 8(r1)
	l.lwz	r20, 12(r1)
	l.lwz	r22, 16(r1)
	l.lwz	r24, 20(r1)
	l.lwz	r26, 24(r1)
	l.lwz	r28, 28(r1)
	l.lwz	r9, 32(r1)
	l.jr	r9
	l.addi	r1, r1, 36
.L4:
	l.j	.L2
	l.ori	r29, r0, 1
	.size	wscmov, .-wscmov
	.align 4
	.global	wfecmov
	.type	wfecmov, @function
wfecmov:
	l.addi	r1, r1, -36
	l.movhi	r19, hi(0)
	l.sw	0(r1), r5
	l.lwz	r25, 0(r1)
	l.sw	4(r1), r16
	l.sfne	r25, r19
	l.sw	8(r1), r18
	l.ori	r19, r0, 31
	l.sw	12(r1), r20
	l.sw	16(r1), r22
	l.sw	20(r1), r24
	l.sw	24(r1), r26
	l.sw	28(r1), r28
	l.sw	32(r1), r9
	l.movhi	r17, hi(0)
	l.bnf	.L10
	l.sra	r19, r25, r19
	l.movhi	r29, hi(0)
.L8:
	l.sfne	r17, r25
	l.bf	.L9
	l.ori	r27, r0, 1
	l.movhi	r27, hi(0)
.L9:
	l.sub	r21, r17, r19
	l.addi	r23, r25, -1
	l.sub	r19, r19, r29
	l.sub	r17, r17, r25
	l.sub	r21, r21, r27
	l.lwz	r28, 0(r4)
	l.lwz	r26, 4(r4)
	l.lwz	r24, 8(r4)
	l.lwz	r22, 12(r4)
	l.lwz	r20, 16(r4)
	l.lwz	r9, 20(r4)
	l.lwz	r18, 24(r4)
	l.lwz	r16, 28(r4)
	l.lwz	r5, 32(r4)
	l.lwz	r6, 36(r4)
	l.and	r28, r28, r21
	l.and	r26, r26, r17
	l.and	r24, r24, r21
	l.and	r22, r22, r17
	l.and	r20, r20, r21
	l.and	r9, r9, r17
	l.and	r18, r18, r21
	l.and	r16, r16, r17
	l.and	r5, r5, r21
	l.and	r6, r6, r17
	l.lwz	r7, 0(r3)
	l.lwz	r8, 4(r3)
	l.lwz	r11, 8(r3)
	l.lwz	r12, 12(r3)
	l.lwz	r15, 16(r3)
	l.lwz	r13, 20(r3)
	l.lwz	r31, 24(r3)
	l.lwz	r29, 28(r3)
	l.lwz	r27, 32(r3)
	l.lwz	r25, 36(r3)
	l.and	r7, r7, r19
	l.and	r8, r8, r23
	l.and	r11, r11, r19
	l.and	r12, r12, r23
	l.and	r15, r15, r19
	l.and	r13, r13, r23
	l.and	r31, r31, r19
	l.and	r29, r29, r23
	l.and	r27, r27, r19
	l.and	r25, r25, r23
	l.or	r7, r7, r28
	l.or	r8, r8, r26
	l.or	r11, r11, r24
	l.or	r12, r12, r22
	l.or	r15, r15, r20
	l.or	r13, r13, r9
	l.or	r31, r31, r18
	l.or	r29, r29, r16
	l.or	r27, r27, r5
	l.or	r25, r25, r6
	l.lwz	r18, 40(r4)
	l.sw	0(r3), r7
	l.and	r18, r18, r21
	l.sw	4(r3), r8
	l.sw	8(r3), r11
	l.sw	12(r3), r12
	l.sw	16(r3), r15
	l.sw	20(r3), r13
	l.sw	24(r3), r31
	l.sw	28(r3), r29
	l.sw	32(r3), r27
	l.sw	36(r3), r25
	l.lwz	r11, 40(r3)
	l.lwz	r16, 44(r4)
	l.and	r11, r11, r19
	l.lwz	r9, 48(r4)
	l.lwz	r20, 52(r4)
	l.lwz	r5, 56(r4)
	l.lwz	r6, 60(r4)
	l.lwz	r7, 64(r4)
	l.lwz	r8, 68(r4)
	l.lwz	r25, 68(r3)
	l.and	r16, r16, r17
	l.and	r9, r9, r21
	l.and	r4, r20, r17
	l.lwz	r12, 44(r3)
	l.lwz	r15, 48(r3)
	l.lwz	r13, 52(r3)
	l.lwz	r31, 56(r3)
	l.lwz	r29, 60(r3)
	l.lwz	r27, 64(r3)
	l.and	r12, r12, r23
	l.and	r15, r15, r19
	l.and	r13, r13, r23
	l.and	r31, r31, r19
	l.and	r5, r5, r21
	l.and	r6, r6, r17
	l.and	r27, r27, r19
	l.and	r29, r29, r23
	l.and	r19, r25, r23
	l.and	r21, r7, r21
	l.and	r17, r8, r17
	l.or	r11, r11, r18
	l.or	r12, r12, r16
	l.or	r15, r15, r9
	l.or	r13, r13, r4
	l.or	r25, r31, r5
	l.or	r23, r29, r6
	l.or	r21, r27, r21
	l.or	r17, r19, r17
	l.sw	40(r3), r11
	l.sw	44(r3), r12
	l.sw	48(r3), r15
	l.sw	52(r3), r13
	l.sw	56(r3), r25
	l.sw	60(r3), r23
	l.sw	64(r3), r21
	l.sw	68(r3), r17
	l.movhi	r11, hi(0)
	l.lwz	r16, 4(r1)
	l.lwz	r18, 8(r1)
	l.lwz	r20, 12(r1)
	l.lwz	r22, 16(r1)
	l.lwz	r24, 20(r1)
	l.lwz	r26, 24(r1)
	l.lwz	r28, 28(r1)
	l.lwz	r9, 32(r1)
	l.jr	r9
	l.addi	r1, r1, 36
.L10:
	l.j	.L8
	l.ori	r29, r0, 1
	.size	wfecmov, .-wfecmov
	.align 4
	.global	wneg
	.type	wneg, @function
wneg:
	l.addi	r17, r5, 1
	l.add	r17, r17, r17
	l.ori	r23, r0, 29
	l.sll	r19, r17, r23
	l.addi	r1, r1, -56
	l.sub	r27, r19, r17
	l.sw	16(r1), r16
	l.sw	52(r1), r9
	l.sll	r21, r27, r23
	l.sw	12(r1), r14
	l.sw	20(r1), r18
	l.sw	24(r1), r20
	l.sw	28(r1), r22
	l.sw	32(r1), r24
	l.sw	36(r1), r26
	l.sw	40(r1), r28
	l.sw	44(r1), r30
	l.sw	48(r1), r2
	l.sfgtu	r27, r19
	l.add	r21, r27, r21
	l.ori	r16, r0, 1
	l.bf	.L13
	l.lwz	r9, 4(r4)
	l.movhi	r16, hi(0)
.L13:
	l.sfltu	r21, r27
	l.sub	r9, r21, r9
	l.ori	r19, r0, 1
	l.bf	.L14
	l.lwz	r5, 12(r4)
	l.movhi	r19, hi(0)
.L14:
	l.sfgtu	r9, r21
	l.sub	r5, r21, r5
	l.ori	r14, r0, 1
	l.bf	.L15
	l.lwz	r6, 20(r4)
	l.movhi	r14, hi(0)
.L15:
	l.sfgtu	r5, r21
	l.sub	r6, r21, r6
	l.ori	r30, r0, 1
	l.bf	.L16
	l.lwz	r7, 28(r4)
	l.movhi	r30, hi(0)
.L16:
	l.sfgtu	r6, r21
	l.sub	r7, r21, r7
	l.ori	r28, r0, 1
	l.bf	.L17
	l.lwz	r8, 36(r4)
	l.movhi	r28, hi(0)
.L17:
	l.sfgtu	r7, r21
	l.sub	r8, r21, r8
	l.ori	r26, r0, 1
	l.bf	.L18
	l.lwz	r11, 44(r4)
	l.movhi	r26, hi(0)
.L18:
	l.sfgtu	r8, r21
	l.sub	r11, r21, r11
	l.ori	r24, r0, 1
	l.bf	.L19
	l.lwz	r12, 52(r4)
	l.movhi	r24, hi(0)
.L19:
	l.ori	r25, r0, 31
	l.sfgtu	r11, r21
	l.sub	r12, r21, r12
	l.sra	r25, r17, r25
	l.ori	r20, r0, 1
	l.bf	.L20
	l.lwz	r15, 60(r4)
	l.movhi	r20, hi(0)
.L20:
	l.ori	r2, r0, 28
	l.sll	r29, r17, r2
	l.sw	0(r1), r20
	l.sfgtu	r12, r21
	l.sub	r15, r21, r15
	l.sub	r31, r29, r17
	l.bf	.L21
	l.ori	r13, r0, 1
	l.movhi	r13, hi(0)
.L21:
	l.sw	4(r1), r13
	l.sfgtu	r15, r21
	l.ori	r13, r0, 3
	l.or	r20, r23, r23
	l.sll	r21, r25, r23
	l.ori	r23, r0, 4
	l.srl	r18, r17, r23
	l.srl	r13, r17, r13
	l.sll	r23, r25, r2
	l.bf	.L22
	l.ori	r22, r0, 1
	l.movhi	r22, hi(0)
.L22:
	l.sfgtu	r31, r29
	l.sw	8(r1), r22
	l.or	r21, r13, r21
	l.or	r23, r18, r23
	l.bf	.L23
	l.ori	r29, r0, 1
	l.movhi	r29, hi(0)
.L23:
	l.sub	r21, r21, r25
	l.sub	r23, r23, r25
	l.sub	r13, r21, r16
	l.sub	r23, r23, r29
	l.ori	r21, r0, 3
	l.sll	r29, r31, r2
	l.srl	r21, r27, r21
	l.add	r29, r31, r29
	l.ori	r27, r0, 4
	l.sll	r16, r13, r20
	l.srl	r18, r31, r27
	l.sfltu	r29, r31
	l.sll	r27, r23, r2
	l.or	r16, r21, r16
	l.or	r27, r18, r27
	l.add	r20, r29, r29
	l.bf	.L24
	l.ori	r21, r0, 1
	l.movhi	r21, hi(0)
.L24:
	l.add	r13, r13, r16
	l.add	r23, r23, r27
	l.sfltu	r20, r29
	l.add	r19, r19, r13
	l.add	r21, r21, r23
	l.add	r17, r20, r17
	l.ori	r23, r0, 1
	l.lwz	r13, 0(r4)
	l.lwz	r31, 8(r4)
	l.lwz	r29, 16(r4)
	l.lwz	r27, 24(r4)
	l.lwz	r2, 32(r4)
	l.lwz	r18, 40(r4)
	l.bf	.L25
	l.lwz	r16, 48(r4)
	l.movhi	r23, hi(0)
.L25:
	l.sub	r13, r19, r13
	l.sub	r31, r19, r31
	l.sub	r29, r19, r29
	l.sub	r27, r19, r27
	l.sub	r2, r19, r2
	l.sub	r18, r19, r18
	l.sub	r16, r19, r16
	l.add	r21, r21, r21
	l.lwz	r22, 56(r4)
	l.sfltu	r17, r20
	l.sub	r19, r19, r22
	l.lwz	r20, 0(r1)
	l.add	r23, r23, r21
	l.sub	r18, r18, r20
	l.lwz	r22, 8(r1)
	l.lwz	r20, 4(r1)
	l.sub	r13, r13, r14
	l.sub	r31, r31, r30
	l.sub	r29, r29, r28
	l.sub	r27, r27, r26
	l.sub	r2, r2, r24
	l.sub	r16, r16, r20
	l.sub	r19, r19, r22
	l.bf	.L26
	l.ori	r21, r0, 1
	l.movhi	r21, hi(0)
.L26:
	l.add	r23, r23, r25
	l.lwz	r25, 68(r4)
	l.sub	r25, r17, r25
	l.sw	24(r3), r27
	l.sw	56(r3), r19
	l.sw	0(r3), r13
	l.sw	4(r3), r9
	l.sw	8(r3), r31
	l.sw	12(r3), r5
	l.sw	16(r3), r29
	l.sw	20(r3), r6
	l.sw	28(r3), r7
	l.sw	32(r3), r2
	l.sw	36(r3), r8
	l.sw	40(r3), r18
	l.sw	44(r3), r11
	l.sw	48(r3), r16
	l.sw	52(r3), r12
	l.sw	60(r3), r15
	l.sfgtu	r25, r17
	l.add	r19, r21, r23
	l.lwz	r27, 64(r4)
	l.bf	.L27
	l.ori	r21, r0, 1
	l.movhi	r21, hi(0)
.L27:
	l.sub	r17, r19, r27
	l.sub	r17, r17, r21
	l.sw	64(r3), r17
	l.sw	68(r3), r25
	l.movhi	r11, hi(0)
	l.lwz	r14, 12(r1)
	l.lwz	r16, 16(r1)
	l.lwz	r18, 20(r1)
	l.lwz	r20, 24(r1)
	l.lwz	r22, 28(r1)
	l.lwz	r24, 32(r1)
	l.lwz	r26, 36(r1)
	l.lwz	r28, 40(r1)
	l.lwz	r30, 44(r1)
	l.lwz	r2, 48(r1)
	l.lwz	r9, 52(r1)
	l.jr	r9
	l.addi	r1, r1, 56
	.size	wneg, .-wneg
	.align 4
	.global	wsub2
	.type	wsub2, @function
wsub2:
	l.addi	r1, r1, -64
	l.lwz	r21, 4(r4)
	l.addi	r19, r21, -6
	l.sfltu	r19, r21
	l.sw	20(r1), r14
	l.sw	24(r1), r16
	l.sw	28(r1), r18
	l.sw	32(r1), r20
	l.sw	36(r1), r22
	l.sw	40(r1), r24
	l.sw	44(r1), r26
	l.sw	48(r1), r28
	l.sw	52(r1), r30
	l.sw	56(r1), r2
	l.sw	60(r1), r9
	l.lwz	r17, 4(r5)
	l.ori	r27, r0, 1
	l.bf	.L31
	l.add	r21, r17, r17
	l.movhi	r27, hi(0)
.L31:
	l.sfltu	r21, r17
	l.sub	r24, r19, r21
	l.ori	r7, r0, 1
	l.bf	.L32
	l.lwz	r23, 12(r4)
	l.movhi	r7, hi(0)
.L32:
	l.sfgtu	r24, r19
	l.addi	r17, r23, -6
	l.ori	r21, r0, 1
	l.bf	.L33
	l.lwz	r19, 12(r5)
	l.movhi	r21, hi(0)
.L33:
	l.sw	0(r1), r21
	l.sfltu	r17, r23
	l.add	r21, r19, r19
	l.bf	.L34
	l.ori	r25, r0, 1
	l.movhi	r25, hi(0)
.L34:
	l.sfltu	r21, r19
	l.sub	r22, r17, r21
	l.ori	r2, r0, 1
	l.bf	.L35
	l.lwz	r23, 20(r4)
	l.movhi	r2, hi(0)
.L35:
	l.sfgtu	r22, r17
	l.addi	r19, r23, -6
	l.ori	r31, r0, 1
	l.bf	.L36
	l.lwz	r17, 20(r5)
	l.movhi	r31, hi(0)
.L36:
	l.sw	4(r1), r31
	l.sfltu	r19, r23
	l.add	r21, r17, r17
	l.bf	.L37
	l.ori	r14, r0, 1
	l.movhi	r14, hi(0)
.L37:
	l.sfltu	r21, r17
	l.sub	r20, r19, r21
	l.ori	r30, r0, 1
	l.bf	.L38
	l.lwz	r23, 28(r4)
	l.movhi	r30, hi(0)
.L38:
	l.sfgtu	r20, r19
	l.addi	r17, r23, -6
	l.ori	r15, r0, 1
	l.bf	.L39
	l.lwz	r19, 28(r5)
	l.movhi	r15, hi(0)
.L39:
	l.sw	8(r1), r15
	l.sfltu	r17, r23
	l.add	r21, r19, r19
	l.bf	.L40
	l.ori	r28, r0, 1
	l.movhi	r28, hi(0)
.L40:
	l.sfltu	r21, r19
	l.sub	r18, r17, r21
	l.ori	r26, r0, 1
	l.bf	.L41
	l.lwz	r21, 36(r4)
	l.movhi	r26, hi(0)
.L41:
	l.sfgtu	r18, r17
	l.addi	r16, r21, -6
	l.ori	r17, r0, 1
	l.bf	.L42
	l.lwz	r19, 36(r5)
	l.movhi	r17, hi(0)
.L42:
	l.sw	12(r1), r17
	l.sfltu	r16, r21
	l.movhi	r17, hi(402587648)
	l.add	r15, r19, r19
	l.ori	r17, r17, 65535
	l.bf	.L43
	l.ori	r23, r0, 1
	l.movhi	r23, hi(0)
.L43:
	l.sw	16(r1), r23
	l.sfltu	r15, r19
	l.ori	r8, r0, 1
	l.lwz	r9, 0(r4)
	l.lwz	r11, 0(r5)
	l.lwz	r6, 8(r4)
	l.lwz	r13, 8(r5)
	l.lwz	r23, 16(r4)
	l.lwz	r31, 16(r5)
	l.lwz	r21, 24(r4)
	l.lwz	r29, 24(r5)
	l.lwz	r19, 32(r4)
	l.bf	.L44
	l.lwz	r12, 32(r5)
	l.movhi	r8, hi(0)
.L44:
	l.sub	r15, r16, r15
	l.add	r11, r11, r11
	l.add	r12, r12, r12
	l.add	r9, r9, r17
	l.add	r6, r6, r17
	l.add	r13, r13, r13
	l.add	r23, r23, r17
	l.add	r31, r31, r31
	l.add	r21, r21, r17
	l.add	r29, r29, r29
	l.add	r19, r19, r17
	l.sfgtu	r15, r16
	l.add	r7, r7, r11
	l.add	r8, r8, r12
	l.lwz	r11, 16(r1)
	l.add	r27, r27, r9
	l.add	r25, r25, r6
	l.add	r13, r2, r13
	l.add	r23, r14, r23
	l.add	r31, r30, r31
	l.add	r21, r28, r21
	l.add	r29, r26, r29
	l.add	r19, r11, r19
	l.bf	.L45
	l.ori	r12, r0, 1
	l.movhi	r12, hi(0)
.L45:
	l.sub	r25, r25, r13
	l.lwz	r13, 4(r1)
	l.sub	r23, r23, r31
	l.sub	r25, r25, r13
	l.sub	r21, r21, r29
	l.lwz	r13, 8(r1)
	l.lwz	r29, 0(r1)
	l.sub	r27, r27, r7
	l.sub	r19, r19, r8
	l.lwz	r31, 44(r4)
	l.sub	r27, r27, r29
	l.sub	r23, r23, r13
	l.sub	r19, r19, r12
	l.lwz	r13, 12(r1)
	l.addi	r29, r31, -6
	l.sub	r21, r21, r13
	l.lwz	r26, 40(r4)
	l.sfltu	r29, r31
	l.sw	8(r3), r25
	l.sw	24(r3), r21
	l.sw	32(r3), r19
	l.sw	0(r3), r27
	l.sw	4(r3), r24
	l.sw	12(r3), r22
	l.sw	16(r3), r23
	l.sw	20(r3), r20
	l.sw	28(r3), r18
	l.sw	36(r3), r15
	l.lwz	r19, 44(r5)
	l.ori	r25, r0, 1
	l.add	r21, r19, r19
	l.bf	.L46
	l.lwz	r13, 40(r5)
	l.movhi	r25, hi(0)
.L46:
	l.sfltu	r21, r19
	l.sub	r8, r29, r21
	l.ori	r24, r0, 1
	l.bf	.L47
	l.lwz	r23, 52(r4)
	l.movhi	r24, hi(0)
.L47:
	l.sfgtu	r8, r29
	l.addi	r21, r23, -6
	l.ori	r16, r0, 1
	l.bf	.L48
	l.lwz	r19, 52(r5)
	l.movhi	r16, hi(0)
.L48:
	l.sfltu	r21, r23
	l.add	r27, r19, r19
	l.bf	.L49
	l.ori	r23, r0, 1
	l.movhi	r23, hi(0)
.L49:
	l.sfltu	r27, r19
	l.sub	r11, r21, r27
	l.ori	r20, r0, 1
	l.bf	.L50
	l.lwz	r31, 60(r4)
	l.movhi	r20, hi(0)
.L50:
	l.sfgtu	r11, r21
	l.addi	r19, r31, -6
	l.ori	r6, r0, 1
	l.bf	.L51
	l.lwz	r27, 60(r5)
	l.movhi	r6, hi(0)
.L51:
	l.sfltu	r19, r31
	l.add	r29, r27, r27
	l.bf	.L52
	l.ori	r21, r0, 1
	l.movhi	r21, hi(0)
.L52:
	l.sfltu	r29, r27
	l.sub	r12, r19, r29
	l.ori	r18, r0, 1
	l.bf	.L53
	l.lwz	r31, 68(r4)
	l.movhi	r18, hi(0)
.L53:
	l.sfgtu	r12, r19
	l.addi	r22, r31, -6
	l.ori	r7, r0, 1
	l.bf	.L54
	l.lwz	r29, 68(r5)
	l.movhi	r7, hi(0)
.L54:
	l.sfltu	r22, r31
	l.add	r27, r29, r29
	l.bf	.L55
	l.ori	r19, r0, 1
	l.movhi	r19, hi(0)
.L55:
	l.sfltu	r27, r29
	l.lwz	r30, 48(r4)
	l.lwz	r28, 56(r4)
	l.ori	r15, r0, 1
	l.lwz	r31, 48(r5)
	l.lwz	r14, 56(r5)
	l.lwz	r4, 64(r4)
	l.bf	.L56
	l.lwz	r29, 64(r5)
	l.movhi	r15, hi(0)
.L56:
	l.movhi	r5, hi(201261056)
	l.add	r26, r26, r17
	l.add	r13, r13, r13
	l.add	r30, r30, r17
	l.add	r31, r31, r31
	l.add	r28, r28, r17
	l.ori	r5, r5, 65535
	l.add	r17, r14, r14
	l.sub	r27, r22, r27
	l.add	r4, r4, r5
	l.add	r29, r29, r29
	l.add	r5, r24, r13
	l.add	r25, r25, r26
	l.add	r13, r20, r31
	l.add	r23, r23, r30
	l.add	r31, r18, r17
	l.add	r21, r21, r28
	l.sfgtu	r27, r22
	l.add	r17, r19, r4
	l.add	r29, r15, r29
	l.sub	r19, r21, r31
	l.sub	r25, r25, r5
	l.sub	r23, r23, r13
	l.bf	.L57
	l.ori	r31, r0, 1
	l.movhi	r31, hi(0)
.L57:
	l.sub	r17, r17, r29
	l.sub	r25, r25, r16
	l.sub	r21, r23, r6
	l.sub	r19, r19, r7
	l.sub	r17, r17, r31
	l.sw	52(r3), r11
	l.sw	40(r3), r25
	l.sw	44(r3), r8
	l.sw	48(r3), r21
	l.sw	56(r3), r19
	l.sw	60(r3), r12
	l.sw	64(r3), r17
	l.sw	68(r3), r27
	l.movhi	r11, hi(0)
	l.lwz	r14, 20(r1)
	l.lwz	r16, 24(r1)
	l.lwz	r18, 28(r1)
	l.lwz	r20, 32(r1)
	l.lwz	r22, 36(r1)
	l.lwz	r24, 40(r1)
	l.lwz	r26, 44(r1)
	l.lwz	r28, 48(r1)
	l.lwz	r30, 52(r1)
	l.lwz	r2, 56(r1)
	l.lwz	r9, 60(r1)
	l.jr	r9
	l.addi	r1, r1, 64
	.size	wsub2, .-wsub2
	.align 4
	.global	wnormweak
	.type	wnormweak, @function
wnormweak:
	l.addi	r1, r1, -12
	l.ori	r17, r0, 25
	l.lwz	r15, 64(r3)
	l.srl	r17, r15, r17
	l.sw	0(r1), r16
	l.lwz	r16, 4(r3)
	l.add	r16, r17, r16
	l.sw	4(r1), r18
	l.sw	8(r1), r9
	l.sfltu	r16, r17
	l.bf	.L61
	l.ori	r13, r0, 1
	l.movhi	r13, hi(0)
.L61:
	l.lwz	r17, 0(r3)
	l.ori	r12, r0, 26
	l.add	r13, r13, r17
	l.srl	r17, r13, r12
	l.lwz	r9, 12(r3)
	l.add	r9, r17, r9
	l.sfltu	r9, r17
	l.bf	.L62
	l.ori	r31, r0, 1
	l.movhi	r31, hi(0)
.L62:
	l.lwz	r17, 8(r3)
	l.add	r31, r31, r17
	l.srl	r17, r31, r12
	l.lwz	r4, 20(r3)
	l.add	r4, r17, r4
	l.sfltu	r4, r17
	l.bf	.L63
	l.ori	r29, r0, 1
	l.movhi	r29, hi(0)
.L63:
	l.lwz	r17, 16(r3)
	l.add	r29, r29, r17
	l.srl	r17, r29, r12
	l.lwz	r5, 28(r3)
	l.add	r5, r17, r5
	l.sfltu	r5, r17
	l.bf	.L64
	l.ori	r27, r0, 1
	l.movhi	r27, hi(0)
.L64:
	l.lwz	r17, 24(r3)
	l.add	r27, r27, r17
	l.srl	r17, r27, r12
	l.lwz	r6, 36(r3)
	l.add	r6, r17, r6
	l.sfltu	r6, r17
	l.bf	.L65
	l.ori	r25, r0, 1
	l.movhi	r25, hi(0)
.L65:
	l.lwz	r17, 32(r3)
	l.add	r25, r25, r17
	l.srl	r17, r25, r12
	l.lwz	r7, 44(r3)
	l.add	r7, r17, r7
	l.sfltu	r7, r17
	l.bf	.L66
	l.ori	r23, r0, 1
	l.movhi	r23, hi(0)
.L66:
	l.lwz	r17, 40(r3)
	l.add	r23, r23, r17
	l.srl	r17, r23, r12
	l.lwz	r11, 52(r3)
	l.add	r11, r17, r11
	l.sfltu	r11, r17
	l.bf	.L67
	l.ori	r21, r0, 1
	l.movhi	r21, hi(0)
.L67:
	l.lwz	r17, 48(r3)
	l.add	r21, r21, r17
	l.srl	r17, r21, r12
	l.lwz	r8, 60(r3)
	l.add	r8, r17, r8
	l.sfltu	r8, r17
	l.bf	.L68
	l.ori	r19, r0, 1
	l.movhi	r19, hi(0)
.L68:
	l.lwz	r17, 56(r3)
	l.add	r19, r19, r17
	l.srl	r18, r19, r12
	l.lwz	r12, 68(r3)
	l.add	r12, r18, r12
	l.movhi	r17, hi(67043328)
	l.sfltu	r12, r18
	l.movhi	r18, hi(33488896)
	l.ori	r17, r17, 65535
	l.ori	r18, r18, 65535
	l.and	r15, r15, r18
	l.and	r13, r13, r17
	l.and	r31, r31, r17
	l.and	r29, r29, r17
	l.and	r27, r27, r17
	l.and	r25, r25, r17
	l.and	r23, r23, r17
	l.and	r21, r21, r17
	l.bf	.L69
	l.ori	r18, r0, 1
	l.movhi	r18, hi(0)
.L69:
	l.and	r19, r19, r17
	l.add	r17, r18, r15
	l.sw	4(r3), r16
	l.sw	12(r3), r9
	l.sw	52(r3), r11
	l.sw	0(r3), r13
	l.sw	8(r3), r31
	l.sw	16(r3), r29
	l.sw	20(r3), r4
	l.sw	24(r3), r27
	l.sw	28(r3), r5
	l.sw	32(r3), r25
	l.sw	36(r3), r6
	l.sw	40(r3), r23
	l.sw	44(r3), r7
	l.sw	48(r3), r21
	l.sw	56(r3), r19
	l.sw	60(r3), r8
	l.sw	64(r3), r17
	l.sw	68(r3), r12
	l.movhi	r11, hi(0)
	l.lwz	r16, 0(r1)
	l.lwz	r18, 4(r1)
	l.lwz	r9, 8(r1)
	l.jr	r9
	l.addi	r1, r1, 12
	.size	wnormweak, .-wnormweak
	.global	__muldi3
	.align 4
	.global	wmulint
	.type	wmulint, @function
wmulint:
	l.addi	r1, r1, -16
	l.ori	r17, r0, 31
	l.sw	8(r1), r20
	l.sra	r20, r4, r17
	l.sw	0(r1), r16
	l.or	r5, r20, r20
	l.or	r16, r3, r3
	l.or	r6, r4, r4
	l.lwz	r3, 0(r3)
	l.sw	12(r1), r9
	l.sw	4(r1), r18
	l.or	r18, r4, r4
	l.jal	__muldi3
	l.lwz	r4, 4(r16)
	l.or	r5, r20, r20
	l.or	r6, r18, r18
	l.sw	0(r16), r11
	l.sw	4(r16), r12
	l.lwz	r3, 8(r16)
	l.jal	__muldi3
	l.lwz	r4, 12(r16)
	l.or	r5, r20, r20
	l.or	r6, r18, r18
	l.sw	8(r16), r11
	l.sw	12(r16), r12
	l.lwz	r3, 16(r16)
	l.jal	__muldi3
	l.lwz	r4, 20(r16)
	l.or	r5, r20, r20
	l.or	r6, r18, r18
	l.sw	16(r16), r11
	l.sw	20(r16), r12
	l.lwz	r3, 24(r16)
	l.jal	__muldi3
	l.lwz	r4, 28(r16)
	l.or	r5, r20, r20
	l.or	r6, r18, r18
	l.sw	24(r16), r11
	l.sw	28(r16), r12
	l.lwz	r3, 32(r16)
	l.jal	__muldi3
	l.lwz	r4, 36(r16)
	l.or	r5, r20, r20
	l.or	r6, r18, r18
	l.sw	32(r16), r11
	l.sw	36(r16), r12
	l.lwz	r3, 40(r16)
	l.jal	__muldi3
	l.lwz	r4, 44(r16)
	l.or	r5, r20, r20
	l.or	r6, r18, r18
	l.sw	40(r16), r11
	l.sw	44(r16), r12
	l.lwz	r3, 48(r16)
	l.jal	__muldi3
	l.lwz	r4, 52(r16)
	l.or	r5, r20, r20
	l.or	r6, r18, r18
	l.sw	48(r16), r11
	l.sw	52(r16), r12
	l.lwz	r3, 56(r16)
	l.jal	__muldi3
	l.lwz	r4, 60(r16)
	l.sw	56(r16), r11
	l.sw	60(r16), r12
	l.or	r5, r20, r20
	l.or	r6, r18, r18
	l.lwz	r3, 64(r16)
	l.jal	__muldi3
	l.lwz	r4, 68(r16)
	l.sw	64(r16), r11
	l.sw	68(r16), r12
	l.lwz	r18, 4(r1)
	l.lwz	r16, 0(r1)
	l.lwz	r20, 8(r1)
	l.movhi	r11, hi(0)
	l.lwz	r9, 12(r1)
	l.jr	r9
	l.addi	r1, r1, 16
	.size	wmulint, .-wmulint
	.align 4
	.global	wiszero
	.type	wiszero, @function
wiszero:
	l.lwz	r17, 8(r3)
	l.lwz	r23, 0(r3)
	l.lwz	r21, 4(r3)
	l.or	r23, r23, r17
	l.lwz	r17, 12(r3)
	l.or	r21, r21, r17
	l.lwz	r19, 16(r3)
	l.lwz	r17, 20(r3)
	l.or	r19, r19, r23
	l.or	r17, r17, r21
	l.lwz	r23, 24(r3)
	l.lwz	r21, 28(r3)
	l.or	r23, r23, r19
	l.or	r21, r21, r17
	l.lwz	r19, 32(r3)
	l.lwz	r17, 36(r3)
	l.or	r19, r19, r23
	l.or	r17, r17, r21
	l.lwz	r23, 40(r3)
	l.lwz	r21, 44(r3)
	l.or	r23, r23, r19
	l.or	r21, r21, r17
	l.lwz	r19, 48(r3)
	l.lwz	r17, 52(r3)
	l.or	r19, r19, r23
	l.or	r17, r17, r21
	l.lwz	r23, 56(r3)
	l.lwz	r21, 60(r3)
	l.or	r23, r23, r19
	l.or	r21, r21, r17
	l.lwz	r19, 68(r3)
	l.lwz	r17, 64(r3)
	l.or	r19, r19, r21
	l.or	r17, r17, r23
	l.or	r17, r17, r19
	l.movhi	r19, hi(0)
	l.sfeq	r17, r19
	l.bf	.L75
	l.ori	r11, r0, 1
	l.movhi	r11, hi(0)
.L75:
	l.jr	r9
	 l.nop

	.size	wiszero, .-wiszero
	.ident	"GCC: (GCC 13.2.0-6ubuntu1 Debian 1.0.6) 13.2.0"
