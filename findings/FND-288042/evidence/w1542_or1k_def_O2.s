	.file	"w1542_probe.c"
	.section	.text
	.align 4
	.global	wscmov
	.type	wscmov, @function
wscmov:
	l.addi	r1, r1, -4
	l.sw	0(r1), r5
	l.movhi	r17, hi(0)
	l.lwz	r25, 0(r1)
	l.ori	r19, r0, 31
	l.sfne	r25, r17
	l.bnf	.L6
	l.sra	r27, r25, r19
	l.movhi	r19, hi(0)
.L4:
	l.sfne	r25, r17
	l.bf	.L5
	l.ori	r17, r0, 1
	l.movhi	r17, hi(0)
.L5:
	l.sub	r29, r0, r27
	l.addi	r13, r25, -1
	l.sub	r27, r27, r19
	l.sub	r25, r0, r25
	l.sub	r29, r29, r17
	l.addi	r31, r3, 72
.L2:
	l.lwz	r23, 0(r4)
	l.lwz	r21, 4(r4)
	l.lwz	r19, 0(r3)
	l.lwz	r17, 4(r3)
	l.and	r19, r19, r27
	l.and	r17, r17, r13
	l.and	r23, r23, r29
	l.and	r21, r21, r25
	l.or	r19, r19, r23
	l.or	r17, r17, r21
	l.sw	0(r3), r19
	l.sw	4(r3), r17
	l.addi	r3, r3, 8
	l.sfne	r3, r31
	l.bf	.L2
	l.addi	r4, r4, 8
	l.movhi	r11, hi(0)
	l.jr	r9
	l.addi	r1, r1, 4
.L6:
	l.j	.L4
	l.ori	r19, r0, 1
	.size	wscmov, .-wscmov
	.align 4
	.global	wfecmov
	.type	wfecmov, @function
wfecmov:
	l.addi	r1, r1, -4
	l.sw	0(r1), r5
	l.lwz	r21, 0(r1)
	l.addi	r23, r3, 84
	l.addi	r25, r21, -1
	l.sub	r21, r0, r21
.L10:
	l.lwz	r17, 0(r3)
	l.lwz	r19, 0(r4)
	l.and	r17, r25, r17
	l.and	r19, r21, r19
	l.or	r17, r17, r19
	l.sw	0(r3), r17
	l.addi	r3, r3, 4
	l.sfne	r3, r23
	l.bf	.L10
	l.addi	r4, r4, 4
	l.movhi	r11, hi(0)
	l.jr	r9
	l.addi	r1, r1, 4
	.size	wfecmov, .-wfecmov
	.align 4
	.global	wneg
	.type	wneg, @function
wneg:
	l.addi	r5, r5, 1
	l.ori	r17, r0, 26
	l.sll	r23, r5, r17
	l.add	r27, r5, r5
	l.sub	r23, r23, r27
	l.or	r17, r4, r4
	l.or	r21, r3, r3
	l.addi	r25, r4, 80
.L14:
	l.lwz	r19, 0(r17)
	l.addi	r17, r17, 4
	l.sub	r19, r23, r19
	l.sw	0(r21), r19
	l.sfne	r17, r25
	l.bf	.L14
	l.addi	r21, r21, 4
	l.ori	r17, r0, 21
	l.sll	r17, r27, r17
	l.sub	r17, r17, r27
	l.lwz	r19, 80(r4)
	l.sub	r17, r17, r19
	l.sw	80(r3), r17
	l.jr	r9
	l.movhi	r11, hi(0)
	.size	wneg, .-wneg
	.align 4
	.global	wsub2
	.type	wsub2, @function
wsub2:
	l.movhi	r25, hi(201261056)
	l.movhi	r17, hi(0)
	l.ori	r25, r25, 65530
	l.ori	r27, r0, 80
.L17:
	l.add	r19, r4, r17
	l.add	r21, r5, r17
	l.lwz	r19, 0(r19)
	l.lwz	r21, 0(r21)
	l.add	r19, r19, r25
	l.add	r21, r21, r21
	l.add	r23, r3, r17
	l.sub	r19, r19, r21
	l.addi	r17, r17, 4
	l.sfne	r17, r27
	l.bf	.L17
	l.sw	0(r23), r19
	l.movhi	r21, hi(12517376)
	l.ori	r21, r21, 65530
	l.lwz	r17, 80(r4)
	l.lwz	r19, 80(r5)
	l.add	r17, r17, r21
	l.add	r19, r19, r19
	l.sub	r17, r17, r19
	l.sw	80(r3), r17
	l.jr	r9
	l.movhi	r11, hi(0)
	.size	wsub2, .-wsub2
	.align 4
	.global	wnormweak
	.type	wnormweak, @function
wnormweak:
	l.addi	r1, r1, -96
	l.sw	84(r1), r16
	l.or	r16, r1, r1
	l.sw	88(r1), r18
	l.or	r4, r3, r3
	l.or	r18, r3, r3
	l.ori	r5, r0, 84
	l.sw	92(r1), r9
	l.jal	memcpy
	l.or	r3, r16, r16
	l.ori	r17, r0, 21
	l.movhi	r21, hi(2031616)
	l.lwz	r19, 80(r1)
	l.ori	r21, r21, 65535
	l.srl	r17, r19, r17
	l.movhi	r27, hi(33488896)
	l.and	r19, r19, r21
	l.lwz	r21, 0(r1)
	l.add	r17, r17, r21
	l.sw	80(r1), r19
	l.sw	0(r1), r17
	l.addi	r19, r1, 4
	l.addi	r29, r1, 84
	l.ori	r27, r27, 65535
	l.ori	r21, r0, 25
.L23:
	l.srl	r25, r17, r21
	l.lwz	r23, 0(r19)
	l.and	r21, r17, r27
	l.add	r17, r25, r23
	l.sw	0(r19), r17
	l.sw	-4(r19), r21
	l.addi	r19, r19, 4
	l.sfne	r29, r19
	l.bf	.L23
	l.ori	r21, r0, 25
	l.or	r4, r16, r16
	l.or	r3, r18, r18
	l.jal	memcpy
	l.ori	r5, r0, 84
	l.ori	r5, r0, 84
	l.movhi	r4, hi(0)
	l.jal	memset
	l.or	r3, r16, r16
	l.movhi	r11, hi(0)
	l.lwz	r16, 84(r1)
	l.lwz	r18, 88(r1)
	l.lwz	r9, 92(r1)
	l.jr	r9
	l.addi	r1, r1, 96
	.size	wnormweak, .-wnormweak
	.align 4
	.global	wmulint
	.type	wmulint, @function
wmulint:
	l.addi	r19, r3, 84
.L25:
	l.lwz	r17, 0(r3)
	l.mul	r17, r17, r4
	l.sw	0(r3), r17
	l.addi	r3, r3, 4
	l.sfne	r3, r19
	l.bf	.L25
	 l.nop

	l.jr	r9
	l.movhi	r11, hi(0)
	.size	wmulint, .-wmulint
	.align 4
	.global	wiszero
	.type	wiszero, @function
wiszero:
	l.addi	r21, r3, 84
	l.movhi	r17, hi(0)
.L28:
	l.lwz	r19, 0(r3)
	l.addi	r3, r3, 4
	l.sfne	r3, r21
	l.bf	.L28
	l.or	r17, r17, r19
	l.movhi	r19, hi(0)
	l.sfeq	r17, r19
	l.bf	.L30
	l.ori	r11, r0, 1
	l.movhi	r11, hi(0)
.L30:
	l.jr	r9
	 l.nop

	.size	wiszero, .-wiszero
	.ident	"GCC: (GCC 13.2.0-6ubuntu1 Debian 1.0.6) 13.2.0"
