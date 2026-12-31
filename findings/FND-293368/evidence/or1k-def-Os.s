	.file	"probe_tg.c"
	.section	.text
	.align 4
	.type	p521_fe_impl_cmov, @function
p521_fe_impl_cmov:
	l.addi	r1, r1, -4
	l.sw	0(r1), r5
	l.lwz	r17, 0(r1)
	l.ori	r27, r0, 84
	l.addi	r29, r17, -1
	l.sub	r21, r0, r17
	l.movhi	r17, hi(0)
.L2:
	l.add	r25, r3, r17
	l.add	r19, r4, r17
	l.lwz	r19, 0(r19)
	l.lwz	r23, 0(r25)
	l.and	r19, r21, r19
	l.and	r23, r29, r23
	l.or	r19, r19, r23
	l.addi	r17, r17, 4
	l.sfne	r17, r27
	l.bf	.L2
	l.sw	0(r25), r19
	l.jr	r9
	l.addi	r1, r1, 4
	.size	p521_fe_impl_cmov, .-p521_fe_impl_cmov
	.align 4
	.global	w1625_tg
	.type	w1625_tg, @function
w1625_tg:
	l.ori	r17, r0, 4
	l.srl	r17, r5, r17
	l.addi	r1, r1, -120
	l.xori	r17, r17, 1
	l.sw	0(r1), r17
	l.sw	88(r1), r16
	l.sw	92(r1), r18
	l.sw	96(r1), r20
	l.sw	100(r1), r22
	l.sw	104(r1), r24
	l.sw	112(r1), r28
	l.sw	116(r1), r9
	l.sw	108(r1), r26
	l.lwz	r20, 0(r1)
	l.sub	r20, r0, r20
	l.xor	r20, r20, r5
	l.sw	168(r3), r0
	l.ori	r5, r0, 84
	l.or	r18, r3, r3
	l.jal	memcpy
	l.or	r16, r4, r4
	l.ori	r5, r0, 84
	l.addi	r22, r18, 84
	l.add	r4, r16, r5
	l.or	r3, r22, r22
	l.jal	memcpy
	l.andi	r20, r20, 15
	l.addi	r16, r16, 172
	l.ori	r24, r0, 1
	l.ori	r28, r0, 16
.L6:
	l.sfeq	r20, r24
	l.bf	.L10
	l.ori	r26, r0, 1
	l.movhi	r26, hi(0)
.L10:
	l.or	r4, r16, r16
	l.or	r5, r26, r26
	l.jal	p521_fe_impl_cmov
	l.or	r3, r18, r18
	l.addi	r4, r16, 84
	l.or	r5, r26, r26
	l.jal	p521_fe_impl_cmov
	l.or	r3, r22, r22
	l.addi	r24, r24, 1
	l.sfne	r24, r28
	l.bf	.L6
	l.addi	r16, r16, 172
	l.movhi	r21, hi(134152192)
	l.movhi	r17, hi(0)
	l.addi	r16, r1, 4
	l.ori	r21, r21, 65532
	l.ori	r23, r0, 80
.L7:
	l.add	r19, r18, r17
	l.add	r25, r16, r17
	l.lwz	r19, 84(r19)
	l.addi	r17, r17, 4
	l.sub	r19, r21, r19
	l.sfne	r17, r23
	l.bf	.L7
	l.sw	0(r25), r19
	l.movhi	r17, hi(8323072)
	l.ori	r17, r17, 65532
	l.lwz	r19, 164(r18)
	l.or	r4, r16, r16
	l.sub	r17, r17, r19
	l.or	r3, r22, r22
	l.sw	84(r1), r17
	l.lwz	r5, 0(r1)
	l.jal	p521_fe_impl_cmov
	 l.nop

	l.ori	r5, r0, 84
	l.movhi	r4, hi(0)
	l.jal	memset
	l.or	r3, r16, r16
	l.lwz	r16, 88(r1)
	l.lwz	r18, 92(r1)
	l.lwz	r20, 96(r1)
	l.lwz	r22, 100(r1)
	l.lwz	r24, 104(r1)
	l.lwz	r26, 108(r1)
	l.lwz	r28, 112(r1)
	l.lwz	r9, 116(r1)
	l.jr	r9
	l.addi	r1, r1, 120
	.size	w1625_tg, .-w1625_tg
	.ident	"GCC: (GCC 13.2.0-6ubuntu1 Debian 1.0.6) 13.2.0"
