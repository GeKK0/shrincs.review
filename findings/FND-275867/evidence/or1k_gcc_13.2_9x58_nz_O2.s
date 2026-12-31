	.file	"probe.c"
	.section	.text
	.align 4
	.global	w1415_probe_norm
	.type	w1415_probe_norm, @function
w1415_probe_norm:
	l.addi	r1, r1, -36
	l.sw	24(r1), r28
	l.ori	r28, r0, 25
	l.sw	12(r1), r22
	l.lwz	r22, 64(r3)
	l.srl	r17, r22, r28
	l.lwz	r11, 4(r3)
	l.add	r11, r17, r11
	l.sw	0(r1), r16
	l.sw	4(r1), r18
	l.sw	8(r1), r20
	l.sw	16(r1), r24
	l.sw	20(r1), r26
	l.sw	28(r1), r30
	l.sw	32(r1), r9
	l.sfltu	r11, r17
	l.bf	.L2
	l.ori	r4, r0, 1
	l.movhi	r4, hi(0)
.L2:
	l.lwz	r17, 0(r3)
	l.ori	r26, r0, 26
	l.add	r4, r4, r17
	l.srl	r17, r4, r26
	l.lwz	r12, 12(r3)
	l.add	r12, r17, r12
	l.sfltu	r12, r17
	l.bf	.L3
	l.ori	r5, r0, 1
	l.movhi	r5, hi(0)
.L3:
	l.lwz	r17, 8(r3)
	l.add	r5, r5, r17
	l.srl	r17, r5, r26
	l.lwz	r15, 20(r3)
	l.add	r15, r17, r15
	l.sfltu	r15, r17
	l.bf	.L4
	l.ori	r6, r0, 1
	l.movhi	r6, hi(0)
.L4:
	l.lwz	r17, 16(r3)
	l.add	r6, r6, r17
	l.srl	r17, r6, r26
	l.lwz	r13, 28(r3)
	l.add	r13, r17, r13
	l.sfltu	r13, r17
	l.bf	.L5
	l.ori	r7, r0, 1
	l.movhi	r7, hi(0)
.L5:
	l.lwz	r17, 24(r3)
	l.add	r7, r7, r17
	l.srl	r17, r7, r26
	l.lwz	r31, 36(r3)
	l.add	r31, r17, r31
	l.sfltu	r31, r17
	l.bf	.L6
	l.ori	r9, r0, 1
	l.movhi	r9, hi(0)
.L6:
	l.lwz	r17, 32(r3)
	l.add	r9, r9, r17
	l.srl	r17, r9, r26
	l.lwz	r29, 44(r3)
	l.add	r29, r17, r29
	l.sfltu	r29, r17
	l.bf	.L7
	l.ori	r16, r0, 1
	l.movhi	r16, hi(0)
.L7:
	l.lwz	r17, 40(r3)
	l.add	r16, r16, r17
	l.srl	r17, r16, r26
	l.lwz	r27, 52(r3)
	l.add	r27, r17, r27
	l.sfltu	r27, r17
	l.bf	.L8
	l.ori	r18, r0, 1
	l.movhi	r18, hi(0)
.L8:
	l.lwz	r17, 48(r3)
	l.add	r18, r18, r17
	l.srl	r19, r18, r26
	l.movhi	r17, hi(67043328)
	l.ori	r17, r17, 65535
	l.lwz	r25, 60(r3)
	l.add	r25, r19, r25
	l.and	r4, r4, r17
	l.and	r5, r5, r17
	l.sfltu	r25, r19
	l.and	r6, r6, r17
	l.and	r19, r4, r5
	l.and	r21, r11, r12
	l.and	r7, r7, r17
	l.bf	.L9
	l.ori	r8, r0, 1
	l.movhi	r8, hi(0)
.L9:
	l.lwz	r23, 56(r3)
	l.and	r19, r19, r6
	l.add	r8, r8, r23
	l.and	r21, r21, r15
	l.srl	r24, r8, r26
	l.and	r9, r9, r17
	l.and	r19, r19, r7
	l.and	r21, r21, r13
	l.and	r16, r16, r17
	l.and	r19, r19, r9
	l.and	r21, r21, r31
	l.lwz	r23, 68(r3)
	l.add	r23, r24, r23
	l.and	r18, r18, r17
	l.and	r19, r19, r16
	l.and	r21, r21, r29
	l.movhi	r20, hi(33488896)
	l.sfltu	r23, r24
	l.ori	r20, r20, 65535
	l.and	r8, r8, r17
	l.and	r19, r19, r18
	l.and	r21, r21, r27
	l.bf	.L10
	l.ori	r24, r0, 1
	l.movhi	r24, hi(0)
.L10:
	l.and	r19, r19, r8
	l.and	r21, r21, r25
	l.xori	r21, r21, -1
	l.and	r22, r22, r20
	l.xor	r19, r19, r17
	l.or	r19, r19, r21
	l.add	r22, r24, r22
	l.movhi	r30, hi(0)
	l.xor	r21, r22, r20
	l.xori	r24, r23, -1
	l.sfeq	r19, r30
	l.or	r21, r21, r24
	l.bf	.L11
	l.ori	r19, r0, 1
	l.movhi	r19, hi(0)
.L11:
	l.sfeq	r21, r30
	l.bf	.L12
	l.ori	r21, r0, 1
	l.movhi	r21, hi(0)
.L12:
	l.and	r19, r19, r21
	l.srl	r21, r22, r28
	l.or	r19, r19, r21
	l.add	r11, r19, r11
	l.sfltu	r11, r19
	l.bf	.L13
	l.ori	r19, r0, 1
	l.movhi	r19, hi(0)
.L13:
	l.add	r4, r19, r4
	l.srl	r19, r4, r26
	l.add	r12, r19, r12
	l.sfltu	r12, r19
	l.or	r21, r26, r26
	l.bf	.L14
	l.ori	r24, r0, 1
	l.movhi	r24, hi(0)
.L14:
	l.add	r24, r24, r5
	l.srl	r19, r24, r21
	l.add	r15, r19, r15
	l.sfltu	r15, r19
	l.bf	.L15
	l.ori	r26, r0, 1
	l.movhi	r26, hi(0)
.L15:
	l.add	r26, r26, r6
	l.srl	r19, r26, r21
	l.add	r13, r19, r13
	l.sfltu	r13, r19
	l.bf	.L16
	l.ori	r28, r0, 1
	l.movhi	r28, hi(0)
.L16:
	l.add	r28, r28, r7
	l.srl	r19, r28, r21
	l.add	r31, r19, r31
	l.sfltu	r31, r19
	l.bf	.L17
	l.ori	r5, r0, 1
	l.movhi	r5, hi(0)
.L17:
	l.add	r5, r5, r9
	l.srl	r19, r5, r21
	l.add	r29, r19, r29
	l.sfltu	r29, r19
	l.bf	.L18
	l.ori	r6, r0, 1
	l.movhi	r6, hi(0)
.L18:
	l.add	r6, r6, r16
	l.srl	r19, r6, r21
	l.add	r27, r19, r27
	l.sfltu	r27, r19
	l.bf	.L19
	l.ori	r7, r0, 1
	l.movhi	r7, hi(0)
.L19:
	l.add	r7, r7, r18
	l.srl	r19, r7, r21
	l.add	r25, r19, r25
	l.sfltu	r25, r19
	l.bf	.L20
	l.ori	r19, r0, 1
	l.movhi	r19, hi(0)
.L20:
	l.add	r19, r19, r8
	l.srl	r21, r19, r21
	l.add	r23, r21, r23
	l.sfltu	r23, r21
	l.bf	.L21
	l.ori	r21, r0, 1
	l.movhi	r21, hi(0)
.L21:
	l.add	r21, r21, r22
	l.and	r24, r24, r17
	l.and	r26, r26, r17
	l.and	r28, r28, r17
	l.and	r4, r4, r17
	l.and	r5, r5, r17
	l.and	r6, r6, r17
	l.and	r7, r7, r17
	l.and	r19, r19, r17
	l.and	r17, r21, r20
	l.sw	8(r3), r24
	l.sw	16(r3), r26
	l.sw	24(r3), r28
	l.sw	0(r3), r4
	l.sw	4(r3), r11
	l.sw	12(r3), r12
	l.sw	20(r3), r15
	l.sw	28(r3), r13
	l.sw	32(r3), r5
	l.sw	36(r3), r31
	l.sw	40(r3), r6
	l.sw	44(r3), r29
	l.sw	48(r3), r7
	l.sw	52(r3), r27
	l.sw	56(r3), r19
	l.sw	60(r3), r25
	l.sw	64(r3), r17
	l.sw	68(r3), r23
	l.lwz	r16, 0(r1)
	l.lwz	r18, 4(r1)
	l.lwz	r20, 8(r1)
	l.lwz	r22, 12(r1)
	l.lwz	r24, 16(r1)
	l.lwz	r26, 20(r1)
	l.lwz	r28, 24(r1)
	l.lwz	r30, 28(r1)
	l.lwz	r9, 32(r1)
	l.jr	r9
	l.addi	r1, r1, 36
	.size	w1415_probe_norm, .-w1415_probe_norm
	.align 4
	.global	w1415_probe_nz
	.type	w1415_probe_nz, @function
w1415_probe_nz:
	l.addi	r1, r1, -12
	l.ori	r17, r0, 25
	l.lwz	r12, 64(r3)
	l.srl	r17, r12, r17
	l.lwz	r19, 4(r3)
	l.add	r19, r17, r19
	l.sfltu	r19, r17
	l.sw	0(r1), r16
	l.sw	4(r1), r18
	l.sw	8(r1), r9
	l.bf	.L26
	l.ori	r17, r0, 1
	l.movhi	r17, hi(0)
.L26:
	l.lwz	r21, 0(r3)
	l.ori	r18, r0, 26
	l.add	r17, r17, r21
	l.srl	r21, r17, r18
	l.lwz	r23, 12(r3)
	l.add	r23, r21, r23
	l.sfltu	r23, r21
	l.bf	.L27
	l.ori	r16, r0, 1
	l.movhi	r16, hi(0)
.L27:
	l.lwz	r21, 8(r3)
	l.add	r16, r16, r21
	l.srl	r21, r16, r18
	l.lwz	r4, 20(r3)
	l.add	r4, r21, r4
	l.sfltu	r4, r21
	l.bf	.L28
	l.ori	r9, r0, 1
	l.movhi	r9, hi(0)
.L28:
	l.lwz	r21, 16(r3)
	l.add	r9, r9, r21
	l.srl	r21, r9, r18
	l.lwz	r6, 28(r3)
	l.add	r6, r21, r6
	l.sfltu	r6, r21
	l.bf	.L29
	l.ori	r5, r0, 1
	l.movhi	r5, hi(0)
.L29:
	l.lwz	r21, 24(r3)
	l.add	r5, r5, r21
	l.srl	r21, r5, r18
	l.lwz	r8, 36(r3)
	l.add	r8, r21, r8
	l.sfltu	r8, r21
	l.bf	.L30
	l.ori	r7, r0, 1
	l.movhi	r7, hi(0)
.L30:
	l.lwz	r21, 32(r3)
	l.add	r7, r7, r21
	l.srl	r21, r7, r18
	l.lwz	r15, 44(r3)
	l.add	r15, r21, r15
	l.sfltu	r15, r21
	l.bf	.L31
	l.ori	r11, r0, 1
	l.movhi	r11, hi(0)
.L31:
	l.lwz	r21, 40(r3)
	l.add	r11, r11, r21
	l.srl	r21, r11, r18
	l.lwz	r29, 52(r3)
	l.add	r29, r21, r29
	l.sfltu	r29, r21
	l.bf	.L32
	l.ori	r13, r0, 1
	l.movhi	r13, hi(0)
.L32:
	l.lwz	r21, 48(r3)
	l.add	r13, r13, r21
	l.srl	r21, r13, r18
	l.lwz	r25, 60(r3)
	l.add	r25, r21, r25
	l.sfltu	r25, r21
	l.bf	.L33
	l.ori	r27, r0, 1
	l.movhi	r27, hi(0)
.L33:
	l.lwz	r21, 56(r3)
	l.add	r27, r27, r21
	l.and	r21, r17, r27
	l.and	r31, r19, r25
	l.and	r21, r21, r16
	l.or	r17, r17, r16
	l.and	r31, r31, r23
	l.and	r21, r21, r9
	l.or	r17, r17, r9
	l.or	r23, r19, r23
	l.and	r31, r31, r4
	l.and	r19, r21, r5
	l.srl	r16, r27, r18
	l.or	r17, r17, r5
	l.or	r21, r23, r4
	l.and	r19, r19, r7
	l.and	r23, r31, r6
	l.or	r17, r17, r7
	l.lwz	r7, 68(r3)
	l.add	r7, r16, r7
	l.or	r21, r21, r6
	l.and	r19, r19, r11
	l.and	r23, r23, r8
	l.movhi	r6, hi(67043328)
	l.movhi	r31, hi(33488896)
	l.sfltu	r7, r16
	l.or	r17, r17, r11
	l.ori	r6, r6, 65535
	l.ori	r31, r31, 65535
	l.or	r21, r21, r8
	l.and	r23, r23, r15
	l.and	r19, r19, r13
	l.bf	.L34
	l.ori	r11, r0, 1
	l.movhi	r11, hi(0)
.L34:
	l.or	r21, r21, r15
	l.and	r23, r23, r29
	l.and	r19, r19, r6
	l.and	r12, r12, r31
	l.xori	r23, r23, -1
	l.or	r17, r17, r13
	l.or	r21, r21, r29
	l.xor	r19, r19, r6
	l.add	r12, r11, r12
	l.or	r21, r21, r25
	l.or	r19, r19, r23
	l.or	r17, r17, r27
	l.movhi	r25, hi(0)
	l.and	r17, r17, r6
	l.xor	r31, r12, r31
	l.xori	r23, r7, -1
	l.sfeq	r19, r25
	l.or	r12, r12, r17
	l.or	r31, r31, r23
	l.or	r7, r7, r21
	l.bf	.L35
	l.ori	r17, r0, 1
	l.movhi	r17, hi(0)
.L35:
	l.sfeq	r31, r25
	l.or	r12, r12, r7
	l.bf	.L36
	l.ori	r19, r0, 1
	l.movhi	r19, hi(0)
.L36:
	l.sfeq	r12, r25
	l.and	r17, r17, r19
	l.bf	.L37
	l.ori	r11, r0, 1
	l.movhi	r11, hi(0)
.L37:
	l.or	r11, r11, r17
	l.lwz	r16, 0(r1)
	l.lwz	r18, 4(r1)
	l.lwz	r9, 8(r1)
	l.jr	r9
	l.addi	r1, r1, 12
	.size	w1415_probe_nz, .-w1415_probe_nz
	.ident	"GCC: (GCC 13.2.0-6ubuntu1 Debian 1.0.6) 13.2.0"
