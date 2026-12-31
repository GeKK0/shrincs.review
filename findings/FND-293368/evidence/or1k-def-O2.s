	.file	"probe_tg.c"
	.section	.text
	.align 4
	.global	w1625_tg
	.type	w1625_tg, @function
w1625_tg:
	l.ori	r17, r0, 4
	l.srl	r17, r5, r17
	l.addi	r1, r1, -116
	l.xori	r17, r17, 1
	l.sw	0(r1), r17
	l.sw	100(r1), r16
	l.sw	104(r1), r18
	l.sw	108(r1), r20
	l.sw	112(r1), r9
	l.lwz	r18, 0(r1)
	l.sub	r18, r0, r18
	l.xor	r18, r18, r5
	l.sw	168(r3), r0
	l.ori	r5, r0, 84
	l.or	r16, r3, r3
	l.jal	memcpy
	l.or	r20, r4, r4
	l.addi	r25, r16, 84
	l.ori	r5, r0, 84
	l.or	r3, r25, r25
	l.jal	memcpy
	l.add	r4, r20, r5
	l.or	r25, r11, r11
	l.andi	r18, r18, 15
	l.addi	r13, r20, 256
	l.ori	r15, r0, 1
	l.addi	r12, r16, 168
	l.ori	r11, r0, 16
.L4:
	l.sfeq	r18, r15
	l.bf	.L12
	l.ori	r31, r0, 1
	l.movhi	r31, hi(0)
.L12:
	l.sw	8(r1), r31
	l.lwz	r27, 8(r1)
	l.addi	r23, r13, -84
	l.addi	r29, r27, -1
	l.or	r19, r16, r16
	l.sub	r27, r0, r27
.L2:
	l.lwz	r17, 0(r19)
	l.lwz	r21, 0(r23)
	l.and	r17, r29, r17
	l.and	r21, r27, r21
	l.or	r17, r17, r21
	l.sw	0(r19), r17
	l.addi	r19, r19, 4
	l.sfne	r19, r25
	l.bf	.L2
	l.addi	r23, r23, 4
	l.sw	4(r1), r31
	l.lwz	r27, 4(r1)
	l.or	r29, r25, r25
	l.addi	r31, r27, -1
	l.or	r23, r13, r13
	l.sub	r27, r0, r27
	l.or	r19, r25, r25
.L3:
	l.lwz	r17, 0(r19)
	l.lwz	r21, 0(r23)
	l.and	r17, r31, r17
	l.and	r21, r27, r21
	l.or	r17, r17, r21
	l.sw	0(r19), r17
	l.addi	r19, r19, 4
	l.sfne	r12, r19
	l.bf	.L3
	l.addi	r23, r23, 4
	l.addi	r15, r15, 1
	l.sfne	r15, r11
	l.bf	.L4
	l.addi	r13, r13, 172
	l.addi	r3, r1, 16
	l.movhi	r23, hi(134152192)
	l.or	r19, r3, r3
	l.addi	r27, r1, 96
	l.or	r17, r3, r3
	l.ori	r23, r23, 65532
.L5:
	l.lwz	r21, 0(r25)
	l.sub	r21, r23, r21
	l.sw	0(r17), r21
	l.addi	r17, r17, 4
	l.sfne	r17, r27
	l.bf	.L5
	l.addi	r25, r25, 4
	l.lwz	r17, 0(r1)
	l.sw	12(r1), r17
	l.movhi	r17, hi(8323072)
	l.ori	r17, r17, 65532
	l.lwz	r21, 164(r16)
	l.sub	r17, r17, r21
	l.lwz	r23, 12(r1)
	l.sw	96(r1), r17
	l.addi	r27, r23, -1
	l.addi	r25, r3, 84
	l.sub	r23, r0, r23
.L6:
	l.lwz	r17, 0(r29)
	l.lwz	r21, 0(r19)
	l.and	r17, r27, r17
	l.and	r21, r23, r21
	l.or	r17, r17, r21
	l.addi	r19, r19, 4
	l.sw	0(r29), r17
	l.sfne	r25, r19
	l.bf	.L6
	l.addi	r29, r29, 4
	l.ori	r5, r0, 84
	l.jal	memset
	l.movhi	r4, hi(0)
	l.lwz	r16, 100(r1)
	l.lwz	r18, 104(r1)
	l.lwz	r20, 108(r1)
	l.lwz	r9, 112(r1)
	l.jr	r9
	l.addi	r1, r1, 116
	.size	w1625_tg, .-w1625_tg
	.ident	"GCC: (GCC 13.2.0-6ubuntu1 Debian 1.0.6) 13.2.0"
