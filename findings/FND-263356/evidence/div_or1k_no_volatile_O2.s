	.file	"t_div_ctl.c"
	.section	.text
	.align 4
	.type	p521_modinv64_divsteps_59, @function
p521_modinv64_divsteps_59:
	l.addi	r1, r1, -44
	l.sw	4(r1), r16
	l.ori	r16, r0, 8
	l.sw	8(r1), r18
	l.sw	12(r1), r20
	l.sw	16(r1), r22
	l.or	r12, r4, r4
	l.sw	0(r1), r14
	l.sw	20(r1), r24
	l.sw	24(r1), r26
	l.sw	28(r1), r28
	l.sw	32(r1), r30
	l.sw	36(r1), r2
	l.sw	40(r1), r9
	l.or	r11, r3, r3
	l.ori	r20, r0, 59
	l.movhi	r21, hi(0)
	l.movhi	r25, hi(0)
	l.movhi	r18, hi(0)
	l.movhi	r15, hi(0)
	l.movhi	r4, hi(0)
	l.movhi	r31, hi(0)
	l.or	r22, r16, r16
	l.or	r29, r8, r8
.L2:
	l.ori	r17, r0, 31
	l.sra	r17, r11, r17
	l.xor	r8, r17, r6
	l.andi	r27, r29, 1
	l.sub	r3, r8, r17
	l.sub	r23, r0, r27
	l.xor	r13, r17, r22
	l.and	r19, r3, r23
	l.sfgtu	r3, r8
	l.add	r29, r19, r29
	l.sub	r8, r13, r17
	l.bf	.L4
	l.ori	r26, r0, 1
	l.movhi	r26, hi(0)
.L4:
	l.sfltu	r29, r19
	l.and	r3, r8, r23
	l.xor	r19, r17, r4
	l.bf	.L5
	l.ori	r14, r0, 1
	l.movhi	r14, hi(0)
.L5:
	l.sfgtu	r8, r13
	l.add	r3, r18, r3
	l.bf	.L6
	l.ori	r30, r0, 1
	l.movhi	r30, hi(0)
.L6:
	l.sfltu	r3, r18
	l.sub	r24, r19, r17
	l.xor	r8, r17, r31
	l.bf	.L7
	l.ori	r9, r0, 1
	l.movhi	r9, hi(0)
.L7:
	l.sfgtu	r24, r19
	l.xor	r13, r17, r15
	l.and	r24, r24, r23
	l.ori	r28, r0, 1
	l.bf	.L8
	l.and	r23, r17, r23
	l.movhi	r28, hi(0)
.L8:
	l.add	r24, r16, r24
	l.sub	r8, r8, r17
	l.sub	r13, r13, r17
	l.sfltu	r24, r16
	l.or	r18, r3, r3
	l.sub	r27, r0, r27
	l.xor	r19, r17, r5
	l.sub	r8, r8, r30
	l.sub	r13, r13, r28
	l.and	r3, r29, r23
	l.bf	.L9
	l.ori	r2, r0, 1
	l.movhi	r2, hi(0)
.L9:
	l.and	r28, r18, r23
	l.sfne	r12, r23
	l.add	r3, r6, r3
	l.sub	r19, r19, r17
	l.and	r8, r8, r27
	l.and	r13, r13, r27
	l.or	r16, r24, r24
	l.add	r22, r28, r22
	l.bnf	.L10
	l.ori	r30, r0, 1
	l.movhi	r30, hi(0)
.L10:
	l.and	r24, r16, r23
	l.sfltu	r3, r6
	l.add	r21, r21, r13
	l.sub	r19, r19, r26
	l.add	r25, r25, r8
	l.or	r17, r23, r23
	l.add	r13, r24, r4
	l.bf	.L11
	l.ori	r6, r0, 1
	l.movhi	r6, hi(0)
.L11:
	l.and	r19, r19, r27
	l.sfltu	r22, r28
	l.add	r19, r19, r7
	l.add	r25, r9, r25
	l.add	r21, r2, r21
	l.bf	.L12
	l.ori	r7, r0, 1
	l.movhi	r7, hi(0)
.L12:
	l.sfltu	r13, r24
	l.and	r27, r25, r17
	l.add	r26, r22, r22
	l.and	r8, r21, r17
	l.add	r19, r14, r19
	l.add	r27, r27, r31
	l.bf	.L13
	l.ori	r24, r0, 1
	l.movhi	r24, hi(0)
.L13:
	l.sfltu	r26, r22
	l.add	r15, r8, r15
	l.add	r4, r13, r13
	l.bf	.L14
	l.ori	r31, r0, 1
	l.movhi	r31, hi(0)
.L14:
	l.and	r8, r19, r17
	l.add	r27, r7, r27
	l.sfltu	r4, r13
	l.add	r7, r24, r15
	l.ori	r13, r0, 31
	l.ori	r24, r0, 1
	l.xor	r17, r11, r17
	l.xor	r23, r12, r23
	l.add	r8, r5, r8
	l.sll	r22, r19, r13
	l.srl	r29, r29, r24
	l.add	r27, r27, r27
	l.bf	.L15
	l.ori	r15, r0, 1
	l.movhi	r15, hi(0)
.L15:
	l.addi	r20, r20, -1
	l.sub	r11, r17, r30
	l.movhi	r17, hi(0)
	l.add	r13, r7, r7
	l.sfne	r20, r17
	l.add	r5, r6, r8
	l.or	r29, r22, r29
	l.addi	r12, r23, -1
	l.or	r6, r3, r3
	l.srl	r7, r19, r24
	l.add	r31, r31, r27
	l.or	r22, r26, r26
	l.bf	.L2
	l.add	r15, r15, r13
	l.lwz	r22, 44(r1)
	l.sw	4(r22), r26
	l.sw	20(r22), r18
	l.sw	28(r22), r16
	l.sw	0(r22), r31
	l.sw	8(r22), r15
	l.sw	12(r22), r4
	l.sw	16(r22), r25
	l.sw	24(r22), r21
	l.lwz	r14, 0(r1)
	l.lwz	r16, 4(r1)
	l.lwz	r18, 8(r1)
	l.lwz	r20, 12(r1)
	l.lwz	r22, 16(r1)
	l.lwz	r24, 20(r1)
	l.lwz	r26, 24(r1)
	l.lwz	r28, 28(r1)
	l.lwz	r30, 32(r1)
	l.lwz	r2, 36(r1)
	l.lwz	r9, 40(r1)
	l.jr	r9
	l.addi	r1, r1, 44
	.size	p521_modinv64_divsteps_59, .-p521_modinv64_divsteps_59
	.global	w1292_keep
	.section	.data
	.align 4
	.type	w1292_keep, @object
	.size	w1292_keep, 4
w1292_keep:
	.long	p521_modinv64_divsteps_59
	.ident	"GCC: (GCC 13.2.0-6ubuntu1 Debian 1.0.6) 13.2.0"
