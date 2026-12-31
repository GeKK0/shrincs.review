	.file	"probe_tg.c"
	.section	.text
	.align 4
	.global	w1625_tg
	.type	w1625_tg, @function
w1625_tg:
	l.ori	r17, r0, 4
	l.srl	r17, r5, r17
	l.addi	r1, r1, -104
	l.xori	r17, r17, 1
	l.sw	0(r1), r17
	l.sw	88(r1), r16
	l.sw	92(r1), r18
	l.sw	96(r1), r20
	l.sw	100(r1), r9
	l.lwz	r18, 0(r1)
	l.sub	r18, r0, r18
	l.xor	r18, r18, r5
	l.sw	144(r3), r0
	l.ori	r5, r0, 72
	l.or	r16, r3, r3
	l.jal	memcpy
	l.or	r20, r4, r4
	l.addi	r19, r16, 72
	l.ori	r5, r0, 72
	l.or	r3, r19, r19
	l.jal	memcpy
	l.add	r4, r20, r5
	l.or	r19, r11, r11
	l.andi	r18, r18, 15
	l.addi	r25, r20, 220
	l.ori	r29, r0, 1
	l.addi	r8, r16, 144
	l.ori	r11, r0, 16
.L4:
	l.sfeq	r29, r18
	l.bf	.L18
	l.ori	r31, r0, 1
	l.movhi	r31, hi(0)
.L18:
	l.sw	8(r1), r31
	l.movhi	r23, hi(0)
	l.lwz	r17, 8(r1)
	l.ori	r21, r0, 31
	l.sfne	r17, r23
	l.sra	r21, r17, r21
	l.bnf	.L23
	l.ori	r13, r0, 1
	l.movhi	r13, hi(0)
	l.sfne	r17, r23
.L23:
	l.bf	.L20
	l.ori	r27, r0, 1
	l.movhi	r27, hi(0)
.L20:
	l.sub	r23, r0, r21
	l.addi	r5, r17, -1
	l.sub	r21, r21, r13
	l.sub	r27, r23, r27
	l.sub	r17, r0, r17
	l.addi	r13, r25, -72
	l.or	r23, r16, r16
.L2:
	l.lwz	r6, 0(r13)
	l.lwz	r7, 4(r13)
	l.lwz	r12, 0(r23)
	l.lwz	r15, 4(r23)
	l.and	r12, r12, r21
	l.and	r15, r15, r5
	l.and	r6, r6, r27
	l.and	r7, r7, r17
	l.or	r12, r12, r6
	l.or	r15, r15, r7
	l.sw	0(r23), r12
	l.sw	4(r23), r15
	l.addi	r23, r23, 8
	l.sfne	r23, r19
	l.bf	.L2
	l.addi	r13, r13, 8
	l.sw	4(r1), r31
	l.movhi	r27, hi(0)
	l.lwz	r17, 4(r1)
	l.ori	r21, r0, 31
	l.sfne	r17, r27
	l.sra	r21, r17, r21
	l.bnf	.L24
	l.ori	r23, r0, 1
	l.movhi	r23, hi(0)
	l.sfne	r17, r27
.L24:
	l.bf	.L17
	l.ori	r31, r0, 1
	l.movhi	r31, hi(0)
.L17:
	l.sub	r27, r0, r21
	l.addi	r5, r17, -1
	l.sub	r23, r21, r23
	l.sub	r31, r27, r31
	l.sub	r17, r0, r17
	l.or	r21, r19, r19
	l.or	r13, r25, r25
	l.or	r27, r19, r19
.L3:
	l.lwz	r6, 0(r13)
	l.lwz	r7, 4(r13)
	l.lwz	r12, 0(r27)
	l.lwz	r15, 4(r27)
	l.and	r12, r12, r23
	l.and	r15, r15, r5
	l.and	r6, r6, r31
	l.and	r7, r7, r17
	l.or	r12, r12, r6
	l.or	r15, r15, r7
	l.sw	0(r27), r12
	l.sw	4(r27), r15
	l.addi	r27, r27, 8
	l.sfne	r8, r27
	l.bf	.L3
	l.addi	r13, r13, 8
	l.addi	r29, r29, 1
	l.sfne	r29, r11
	l.bf	.L4
	l.addi	r25, r25, 148
	l.addi	r3, r1, 16
	l.movhi	r13, hi(268369920)
	l.or	r23, r3, r3
	l.addi	r15, r1, 80
	l.or	r25, r3, r3
	l.ori	r13, r13, 65535
	l.xori	r29, r0, -4
.L5:
	l.lwz	r27, 4(r19)
	l.sub	r27, r29, r27
	l.sfgtu	r27, r29
	l.ori	r31, r0, 1
	l.bf	.L15
	l.lwz	r17, 0(r19)
	l.movhi	r31, hi(0)
.L15:
	l.sub	r17, r13, r17
	l.sub	r17, r17, r31
	l.sw	0(r25), r17
	l.sw	4(r25), r27
	l.addi	r25, r25, 8
	l.sfne	r25, r15
	l.bf	.L5
	l.addi	r19, r19, 8
	l.lwz	r17, 0(r1)
	l.lwz	r19, 140(r16)
	l.sw	12(r1), r17
	l.sub	r19, r29, r19
	l.sfgtu	r19, r29
	l.lwz	r29, 12(r1)
	l.bf	.L12
	l.ori	r25, r0, 1
	l.movhi	r25, hi(0)
.L12:
	l.movhi	r17, hi(0)
	l.ori	r27, r0, 31
	l.sfne	r29, r17
	l.sra	r31, r29, r27
	l.bnf	.L25
	l.ori	r27, r0, 1
	l.movhi	r27, hi(0)
	l.sfne	r29, r17
.L25:
	l.movhi	r17, hi(134152192)
	l.ori	r17, r17, 65535
	l.lwz	r13, 136(r16)
	l.sub	r17, r17, r13
	l.sub	r17, r17, r25
	l.bf	.L14
	l.ori	r25, r0, 1
	l.movhi	r25, hi(0)
.L14:
	l.sub	r13, r0, r31
	l.addi	r12, r29, -1
	l.sw	80(r1), r17
	l.sw	84(r1), r19
	l.sub	r31, r31, r27
	l.sub	r29, r0, r29
	l.sub	r13, r13, r25
	l.addi	r15, r3, 72
.L6:
	l.lwz	r19, 0(r21)
	l.lwz	r17, 4(r21)
	l.lwz	r27, 0(r23)
	l.lwz	r25, 4(r23)
	l.and	r19, r19, r31
	l.and	r17, r17, r12
	l.and	r27, r27, r13
	l.and	r25, r25, r29
	l.or	r19, r19, r27
	l.or	r17, r17, r25
	l.addi	r23, r23, 8
	l.sw	0(r21), r19
	l.sw	4(r21), r17
	l.sfne	r15, r23
	l.bf	.L6
	l.addi	r21, r21, 8
	l.ori	r5, r0, 72
	l.jal	memset
	l.movhi	r4, hi(0)
	l.lwz	r16, 88(r1)
	l.lwz	r18, 92(r1)
	l.lwz	r20, 96(r1)
	l.lwz	r9, 100(r1)
	l.jr	r9
	l.addi	r1, r1, 104
	.size	w1625_tg, .-w1625_tg
	.ident	"GCC: (GCC 13.2.0-6ubuntu1 Debian 1.0.6) 13.2.0"
