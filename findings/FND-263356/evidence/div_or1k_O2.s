	.file	"t_div.c"
	.section	.text
	.align 4
	.type	p521_modinv64_divsteps_59, @function
p521_modinv64_divsteps_59:
	l.addi	r1, r1, -60
	l.sw	24(r1), r18
	l.ori	r18, r0, 8
	l.sw	20(r1), r16
	l.sw	28(r1), r20
	l.sw	48(r1), r30
	l.sw	56(r1), r9
	l.or	r11, r3, r3
	l.or	r12, r4, r4
	l.sw	16(r1), r14
	l.sw	32(r1), r22
	l.sw	36(r1), r24
	l.sw	40(r1), r26
	l.sw	44(r1), r28
	l.sw	52(r1), r2
	l.ori	r20, r0, 59
	l.movhi	r13, hi(0)
	l.movhi	r15, hi(0)
	l.movhi	r30, hi(0)
	l.movhi	r3, hi(0)
	l.movhi	r9, hi(0)
	l.movhi	r4, hi(0)
	l.or	r16, r18, r18
	l.or	r31, r8, r8
.L2:
	l.ori	r17, r0, 31
	l.sra	r17, r11, r17
	l.sw	0(r1), r17
	l.sw	4(r1), r17
	l.movhi	r19, hi(0)
	l.lwz	r29, 0(r1)
	l.andi	r17, r31, 1
	l.lwz	r27, 4(r1)
	l.sw	8(r1), r19
	l.sw	12(r1), r17
	l.xor	r8, r27, r6
	l.sub	r22, r8, r27
	l.movhi	r23, hi(0)
	l.lwz	r19, 8(r1)
	l.lwz	r17, 12(r1)
	l.sub	r14, r0, r17
	l.sfne	r17, r23
	l.and	r25, r22, r14
	l.xor	r21, r27, r16
	l.add	r31, r25, r31
	l.bf	.L4
	l.ori	r17, r0, 1
	l.movhi	r17, hi(0)
.L4:
	l.sfgtu	r22, r8
	l.sub	r23, r21, r27
	l.bf	.L5
	l.ori	r24, r0, 1
	l.movhi	r24, hi(0)
.L5:
	l.sfltu	r31, r25
	l.and	r26, r23, r14
	l.xor	r2, r27, r9
	l.bf	.L6
	l.ori	r8, r0, 1
	l.movhi	r8, hi(0)
.L6:
	l.sfgtu	r23, r21
	l.add	r26, r30, r26
	l.bf	.L7
	l.ori	r28, r0, 1
	l.movhi	r28, hi(0)
.L7:
	l.sfltu	r26, r30
	l.sub	r25, r2, r27
	l.xor	r23, r29, r4
	l.bf	.L8
	l.ori	r22, r0, 1
	l.movhi	r22, hi(0)
.L8:
	l.sfgtu	r25, r2
	l.and	r27, r27, r14
	l.and	r25, r25, r14
	l.xor	r21, r29, r3
	l.bf	.L9
	l.ori	r14, r0, 1
	l.movhi	r14, hi(0)
.L9:
	l.add	r25, r18, r25
	l.sub	r19, r0, r19
	l.sub	r23, r23, r29
	l.sub	r21, r21, r29
	l.sfltu	r25, r18
	l.sub	r19, r19, r17
	l.or	r30, r26, r26
	l.sub	r21, r21, r14
	l.xor	r17, r29, r5
	l.sub	r23, r23, r28
	l.and	r26, r31, r27
	l.bf	.L10
	l.ori	r14, r0, 1
	l.movhi	r14, hi(0)
.L10:
	l.and	r28, r30, r27
	l.sfne	r12, r27
	l.or	r18, r25, r25
	l.add	r26, r6, r26
	l.add	r25, r28, r16
	l.sub	r17, r17, r29
	l.and	r23, r23, r19
	l.and	r21, r21, r19
	l.bnf	.L11
	l.ori	r16, r0, 1
	l.movhi	r16, hi(0)
.L11:
	l.and	r2, r18, r27
	l.sfltu	r26, r6
	l.sub	r17, r17, r24
	l.add	r23, r15, r23
	l.add	r21, r13, r21
	l.and	r29, r29, r19
	l.add	r6, r2, r9
	l.bf	.L12
	l.ori	r24, r0, 1
	l.movhi	r24, hi(0)
.L12:
	l.and	r17, r17, r19
	l.sfltu	r25, r28
	l.add	r17, r17, r7
	l.add	r15, r22, r23
	l.add	r13, r14, r21
	l.bf	.L13
	l.ori	r7, r0, 1
	l.movhi	r7, hi(0)
.L13:
	l.and	r19, r15, r29
	l.sfltu	r6, r2
	l.add	r21, r25, r25
	l.and	r22, r13, r29
	l.add	r17, r8, r17
	l.add	r19, r19, r4
	l.bf	.L14
	l.ori	r23, r0, 1
	l.movhi	r23, hi(0)
.L14:
	l.sfltu	r21, r25
	l.add	r8, r22, r3
	l.add	r9, r6, r6
	l.bf	.L15
	l.ori	r4, r0, 1
	l.movhi	r4, hi(0)
.L15:
	l.and	r25, r17, r29
	l.add	r19, r7, r19
	l.xor	r27, r12, r27
	l.ori	r7, r0, 1
	l.ori	r12, r0, 31
	l.sfltu	r9, r6
	l.add	r23, r23, r8
	l.xor	r29, r11, r29
	l.add	r25, r5, r25
	l.sll	r8, r17, r12
	l.srl	r31, r31, r7
	l.add	r19, r19, r19
	l.bf	.L16
	l.ori	r3, r0, 1
	l.movhi	r3, hi(0)
.L16:
	l.add	r23, r23, r23
	l.addi	r20, r20, -1
	l.add	r3, r3, r23
	l.movhi	r23, hi(0)
	l.sfne	r20, r23
	l.sub	r11, r29, r16
	l.addi	r12, r27, -1
	l.add	r5, r24, r25
	l.or	r6, r26, r26
	l.or	r31, r8, r31
	l.srl	r7, r17, r7
	l.add	r4, r4, r19
	l.bf	.L2
	l.or	r16, r21, r21
	l.lwz	r21, 60(r1)
	l.sw	4(r21), r16
	l.sw	12(r21), r9
	l.sw	20(r21), r30
	l.sw	28(r21), r18
	l.sw	0(r21), r4
	l.sw	8(r21), r3
	l.sw	16(r21), r15
	l.sw	24(r21), r13
	l.lwz	r14, 16(r1)
	l.lwz	r16, 20(r1)
	l.lwz	r18, 24(r1)
	l.lwz	r20, 28(r1)
	l.lwz	r22, 32(r1)
	l.lwz	r24, 36(r1)
	l.lwz	r26, 40(r1)
	l.lwz	r28, 44(r1)
	l.lwz	r30, 48(r1)
	l.lwz	r2, 52(r1)
	l.lwz	r9, 56(r1)
	l.jr	r9
	l.addi	r1, r1, 60
	.size	p521_modinv64_divsteps_59, .-p521_modinv64_divsteps_59
	.global	w1292_keep
	.section	.data
	.align 4
	.type	w1292_keep, @object
	.size	w1292_keep, 4
w1292_keep:
	.long	p521_modinv64_divsteps_59
	.ident	"GCC: (GCC 13.2.0-6ubuntu1 Debian 1.0.6) 13.2.0"
