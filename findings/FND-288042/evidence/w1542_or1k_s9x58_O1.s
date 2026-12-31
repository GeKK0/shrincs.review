	.file	"w1542_probe.c"
	.section	.text
	.align 4
	.global	wscmov
	.type	wscmov, @function
wscmov:
	l.addi	r1, r1, -4
	l.sw	0(r1), r5
	l.lwz	r17, 0(r1)
	l.ori	r19, r0, 31
	l.sra	r19, r17, r19
	l.addi	r13, r17, -1
	l.movhi	r21, hi(0)
	l.sfne	r17, r21
	l.bnf	.L4
	l.ori	r29, r0, 1
	l.movhi	r29, hi(0)
.L4:
	l.sub	r29, r19, r29
	l.movhi	r27, hi(0)
	l.sub	r31, r27, r17
	l.sfne	r27, r17
	l.bnf	.L7
	l.ori	r17, r0, 1
.L5:
	l.sub	r27, r27, r19
	l.sub	r27, r27, r17
	l.or	r17, r3, r3
	l.addi	r3, r3, 72
.L2:
	l.lwz	r21, 0(r17)
	l.and	r21, r21, r29
	l.lwz	r19, 4(r17)
	l.and	r19, r19, r13
	l.lwz	r25, 0(r4)
	l.and	r25, r25, r27
	l.lwz	r23, 4(r4)
	l.and	r23, r23, r31
	l.or	r21, r21, r25
	l.sw	0(r17), r21
	l.or	r19, r19, r23
	l.sw	4(r17), r19
	l.addi	r17, r17, 8
	l.sfne	r17, r3
	l.bf	.L2
	l.addi	r4, r4, 8
	l.movhi	r11, hi(0)
	l.jr	r9
	l.addi	r1, r1, 4
.L7:
	l.j	.L5
	l.movhi	r17, hi(0)
	.size	wscmov, .-wscmov
	.align 4
	.global	wfecmov
	.type	wfecmov, @function
wfecmov:
	l.addi	r1, r1, -4
	l.sw	0(r1), r5
	l.lwz	r17, 0(r1)
	l.ori	r19, r0, 31
	l.sra	r19, r17, r19
	l.addi	r13, r17, -1
	l.movhi	r21, hi(0)
	l.sfne	r17, r21
	l.bnf	.L11
	l.ori	r29, r0, 1
	l.movhi	r29, hi(0)
.L11:
	l.sub	r29, r19, r29
	l.movhi	r27, hi(0)
	l.sub	r31, r27, r17
	l.sfne	r27, r17
	l.bnf	.L14
	l.ori	r17, r0, 1
.L12:
	l.sub	r27, r27, r19
	l.sub	r27, r27, r17
	l.or	r17, r3, r3
	l.addi	r3, r3, 72
.L9:
	l.lwz	r21, 0(r17)
	l.and	r21, r21, r29
	l.lwz	r19, 4(r17)
	l.and	r19, r19, r13
	l.lwz	r25, 0(r4)
	l.and	r25, r25, r27
	l.lwz	r23, 4(r4)
	l.and	r23, r23, r31
	l.or	r21, r21, r25
	l.sw	0(r17), r21
	l.or	r19, r19, r23
	l.sw	4(r17), r19
	l.addi	r17, r17, 8
	l.sfne	r17, r3
	l.bf	.L9
	l.addi	r4, r4, 8
	l.movhi	r11, hi(0)
	l.jr	r9
	l.addi	r1, r1, 4
.L14:
	l.j	.L12
	l.movhi	r17, hi(0)
	.size	wfecmov, .-wfecmov
	.align 4
	.global	wneg
	.type	wneg, @function
wneg:
	l.addi	r27, r5, 1
	l.add	r27, r27, r27
	l.ori	r17, r0, 31
	l.sra	r15, r27, r17
	l.ori	r23, r0, 3
	l.srl	r19, r27, r23
	l.ori	r25, r0, 29
	l.sll	r17, r15, r25
	l.or	r17, r19, r17
	l.sll	r21, r27, r25
	l.sub	r19, r21, r27
	l.sfgtu	r19, r21
	l.bf	.L24
	l.ori	r21, r0, 1
	l.movhi	r21, hi(0)
.L24:
	l.sub	r17, r17, r15
	l.sub	r17, r17, r21
	l.srl	r23, r19, r23
	l.sll	r21, r17, r25
	l.or	r21, r23, r21
	l.sll	r25, r19, r25
	l.add	r25, r19, r25
	l.sfltu	r25, r19
	l.bf	.L25
	l.ori	r31, r0, 1
	l.movhi	r31, hi(0)
.L25:
	l.add	r17, r17, r21
	l.add	r31, r31, r17
	l.or	r19, r4, r4
	l.or	r23, r3, r3
	l.j	.L16
	l.addi	r13, r4, 64
.L23:
	l.sub	r17, r31, r17
	l.sub	r17, r17, r29
	l.sw	0(r23), r17
	l.sw	4(r23), r21
	l.addi	r19, r19, 8
	l.sfne	r19, r13
	l.bnf	.L26
	l.addi	r23, r23, 8
.L16:
	l.lwz	r17, 0(r19)
	l.lwz	r21, 4(r19)
	l.sub	r21, r25, r21
	l.sfgtu	r21, r25
	l.bf	.L23
	l.ori	r29, r0, 1
	l.j	.L23
	l.movhi	r29, hi(0)
.L26:
	l.ori	r25, r0, 4
	l.srl	r19, r27, r25
	l.ori	r23, r0, 28
	l.sll	r17, r15, r23
	l.or	r17, r19, r17
	l.sll	r21, r27, r23
	l.sub	r19, r21, r27
	l.sfgtu	r19, r21
	l.bf	.L18
	l.ori	r21, r0, 1
	l.movhi	r21, hi(0)
.L18:
	l.sub	r17, r17, r15
	l.sub	r17, r17, r21
	l.srl	r21, r19, r25
	l.or	r25, r23, r23
	l.sll	r23, r17, r23
	l.or	r23, r21, r23
	l.sll	r21, r19, r25
	l.add	r21, r19, r21
	l.sfltu	r21, r19
	l.bf	.L19
	l.ori	r19, r0, 1
	l.movhi	r19, hi(0)
.L19:
	l.add	r17, r17, r23
	l.add	r17, r19, r17
	l.add	r23, r21, r21
	l.sfltu	r23, r21
	l.bf	.L20
	l.ori	r19, r0, 1
	l.movhi	r19, hi(0)
.L20:
	l.add	r17, r17, r17
	l.add	r19, r19, r17
	l.add	r27, r23, r27
	l.sfltu	r27, r23
	l.bf	.L21
	l.ori	r17, r0, 1
	l.movhi	r17, hi(0)
.L21:
	l.add	r19, r19, r15
	l.add	r17, r17, r19
	l.lwz	r23, 64(r4)
	l.lwz	r19, 68(r4)
	l.sub	r19, r27, r19
	l.sfgtu	r19, r27
	l.bf	.L22
	l.ori	r21, r0, 1
	l.movhi	r21, hi(0)
.L22:
	l.sub	r17, r17, r23
	l.sub	r17, r17, r21
	l.sw	64(r3), r17
	l.sw	68(r3), r19
	l.jr	r9
	l.movhi	r11, hi(0)
	.size	wneg, .-wneg
	.align 4
	.global	wsub2
	.type	wsub2, @function
wsub2:
	l.movhi	r19, hi(0)
	l.movhi	r31, hi(402587648)
	l.ori	r31, r31, 65535
	l.j	.L28
	l.ori	r13, r0, 64
.L35:
	l.sub	r17, r17, r23
	l.sub	r17, r17, r25
	l.sw	0(r29), r17
	l.addi	r19, r19, 8
	l.sfne	r19, r13
	l.bnf	.L36
	l.sw	4(r29), r21
.L28:
	l.add	r29, r3, r19
	l.add	r17, r4, r19
	l.lwz	r21, 0(r17)
	l.lwz	r17, 4(r17)
	l.addi	r27, r17, -6
	l.sfltu	r27, r17
	l.bf	.L33
	l.ori	r17, r0, 1
	l.movhi	r17, hi(0)
.L33:
	l.add	r21, r21, r31
	l.add	r17, r17, r21
	l.add	r21, r5, r19
	l.lwz	r23, 0(r21)
	l.lwz	r25, 4(r21)
	l.add	r21, r25, r25
	l.sfltu	r21, r25
	l.bf	.L34
	l.ori	r25, r0, 1
	l.movhi	r25, hi(0)
.L34:
	l.add	r23, r23, r23
	l.add	r23, r25, r23
	l.sub	r21, r27, r21
	l.sfgtu	r21, r27
	l.bf	.L35
	l.ori	r25, r0, 1
	l.j	.L35
	l.movhi	r25, hi(0)
.L36:
	l.lwz	r19, 64(r4)
	l.lwz	r17, 68(r4)
	l.addi	r25, r17, -6
	l.sfltu	r25, r17
	l.bf	.L30
	l.ori	r17, r0, 1
	l.movhi	r17, hi(0)
.L30:
	l.movhi	r21, hi(201261056)
	l.ori	r21, r21, 65535
	l.add	r19, r19, r21
	l.add	r17, r17, r19
	l.lwz	r21, 64(r5)
	l.lwz	r23, 68(r5)
	l.add	r19, r23, r23
	l.sfltu	r19, r23
	l.bf	.L31
	l.ori	r23, r0, 1
	l.movhi	r23, hi(0)
.L31:
	l.add	r21, r21, r21
	l.add	r21, r23, r21
	l.sub	r19, r25, r19
	l.sfgtu	r19, r25
	l.bf	.L32
	l.ori	r23, r0, 1
	l.movhi	r23, hi(0)
.L32:
	l.sub	r17, r17, r21
	l.sub	r17, r17, r23
	l.sw	64(r3), r17
	l.sw	68(r3), r19
	l.jr	r9
	l.movhi	r11, hi(0)
	.size	wsub2, .-wsub2
	.align 4
	.global	wnormweak
	.type	wnormweak, @function
wnormweak:
	l.addi	r1, r1, -12
	l.sw	0(r1), r16
	l.sw	4(r1), r18
	l.sw	8(r1), r9
	l.lwz	r23, 0(r3)
	l.lwz	r16, 4(r3)
	l.lwz	r13, 8(r3)
	l.lwz	r9, 12(r3)
	l.lwz	r31, 16(r3)
	l.lwz	r4, 20(r3)
	l.lwz	r29, 24(r3)
	l.lwz	r5, 28(r3)
	l.lwz	r27, 32(r3)
	l.lwz	r6, 36(r3)
	l.lwz	r21, 40(r3)
	l.lwz	r7, 44(r3)
	l.lwz	r8, 52(r3)
	l.lwz	r19, 56(r3)
	l.lwz	r11, 60(r3)
	l.lwz	r17, 64(r3)
	l.lwz	r12, 68(r3)
	l.movhi	r15, hi(33488896)
	l.ori	r15, r15, 65535
	l.and	r15, r17, r15
	l.ori	r25, r0, 25
	l.srl	r17, r17, r25
	l.add	r16, r17, r16
	l.sfltu	r16, r17
	l.bf	.L38
	l.ori	r25, r0, 1
	l.movhi	r25, hi(0)
.L38:
	l.add	r25, r25, r23
	l.ori	r18, r0, 26
	l.srl	r17, r25, r18
	l.add	r9, r17, r9
	l.sfltu	r9, r17
	l.bf	.L39
	l.ori	r23, r0, 1
	l.movhi	r23, hi(0)
.L39:
	l.add	r23, r23, r13
	l.srl	r17, r23, r18
	l.add	r4, r17, r4
	l.sfltu	r4, r17
	l.bf	.L40
	l.ori	r13, r0, 1
	l.movhi	r13, hi(0)
.L40:
	l.add	r13, r13, r31
	l.srl	r17, r13, r18
	l.add	r5, r17, r5
	l.sfltu	r5, r17
	l.bf	.L41
	l.ori	r31, r0, 1
	l.movhi	r31, hi(0)
.L41:
	l.add	r31, r31, r29
	l.srl	r17, r31, r18
	l.add	r6, r17, r6
	l.sfltu	r6, r17
	l.bf	.L42
	l.ori	r29, r0, 1
	l.movhi	r29, hi(0)
.L42:
	l.add	r29, r29, r27
	l.srl	r17, r29, r18
	l.add	r7, r17, r7
	l.sfltu	r7, r17
	l.bf	.L43
	l.ori	r27, r0, 1
	l.movhi	r27, hi(0)
.L43:
	l.add	r27, r27, r21
	l.srl	r17, r27, r18
	l.add	r8, r17, r8
	l.sfltu	r8, r17
	l.bf	.L44
	l.ori	r21, r0, 1
	l.movhi	r21, hi(0)
.L44:
	l.lwz	r17, 48(r3)
	l.add	r21, r21, r17
	l.srl	r17, r21, r18
	l.add	r11, r17, r11
	l.sfltu	r11, r17
	l.bf	.L45
	l.ori	r17, r0, 1
	l.movhi	r17, hi(0)
.L45:
	l.add	r19, r17, r19
	l.movhi	r17, hi(67043328)
	l.ori	r17, r17, 65535
	l.and	r25, r25, r17
	l.sw	0(r3), r25
	l.sw	4(r3), r16
	l.and	r23, r23, r17
	l.sw	8(r3), r23
	l.sw	12(r3), r9
	l.and	r13, r13, r17
	l.sw	16(r3), r13
	l.sw	20(r3), r4
	l.and	r31, r31, r17
	l.sw	24(r3), r31
	l.sw	28(r3), r5
	l.and	r29, r29, r17
	l.sw	32(r3), r29
	l.sw	36(r3), r6
	l.and	r27, r27, r17
	l.sw	40(r3), r27
	l.sw	44(r3), r7
	l.and	r21, r21, r17
	l.sw	48(r3), r21
	l.sw	52(r3), r8
	l.and	r17, r19, r17
	l.sw	56(r3), r17
	l.sw	60(r3), r11
	l.srl	r17, r19, r18
	l.add	r19, r17, r12
	l.sfltu	r19, r17
	l.bf	.L46
	l.ori	r17, r0, 1
	l.movhi	r17, hi(0)
.L46:
	l.add	r17, r17, r15
	l.sw	64(r3), r17
	l.sw	68(r3), r19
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
	l.addi	r1, r1, -20
	l.sw	0(r1), r16
	l.sw	4(r1), r18
	l.sw	8(r1), r20
	l.sw	12(r1), r22
	l.sw	16(r1), r9
	l.or	r20, r4, r4
	l.ori	r17, r0, 31
	l.sra	r22, r4, r17
	l.or	r16, r3, r3
	l.addi	r18, r3, 72
	l.or	r5, r22, r22
.L52:
	l.or	r6, r20, r20
	l.lwz	r3, 0(r16)
	l.jal	__muldi3
	l.lwz	r4, 4(r16)
	l.sw	0(r16), r11
	l.sw	4(r16), r12
	l.addi	r16, r16, 8
	l.sfne	r16, r18
	l.bf	.L52
	l.or	r5, r22, r22
	l.movhi	r11, hi(0)
	l.lwz	r16, 0(r1)
	l.lwz	r18, 4(r1)
	l.lwz	r20, 8(r1)
	l.lwz	r22, 12(r1)
	l.lwz	r9, 16(r1)
	l.jr	r9
	l.addi	r1, r1, 20
	.size	wmulint, .-wmulint
	.align 4
	.global	wiszero
	.type	wiszero, @function
wiszero:
	l.lwz	r19, 0(r3)
	l.lwz	r17, 8(r3)
	l.or	r19, r19, r17
	l.lwz	r21, 4(r3)
	l.lwz	r17, 12(r3)
	l.or	r21, r21, r17
	l.lwz	r17, 16(r3)
	l.or	r17, r17, r19
	l.lwz	r19, 20(r3)
	l.or	r19, r19, r21
	l.lwz	r21, 24(r3)
	l.or	r21, r21, r17
	l.lwz	r17, 28(r3)
	l.or	r17, r17, r19
	l.lwz	r19, 32(r3)
	l.or	r19, r19, r21
	l.lwz	r21, 36(r3)
	l.or	r21, r21, r17
	l.lwz	r17, 40(r3)
	l.or	r17, r17, r19
	l.lwz	r19, 44(r3)
	l.or	r19, r19, r21
	l.lwz	r21, 48(r3)
	l.or	r21, r21, r17
	l.lwz	r17, 52(r3)
	l.or	r17, r17, r19
	l.lwz	r19, 56(r3)
	l.or	r19, r19, r21
	l.lwz	r21, 60(r3)
	l.or	r21, r21, r17
	l.lwz	r17, 64(r3)
	l.or	r17, r17, r19
	l.lwz	r19, 68(r3)
	l.or	r19, r19, r21
	l.or	r17, r17, r19
	l.movhi	r19, hi(0)
	l.sfeq	r17, r19
	l.bf	.L54
	l.ori	r11, r0, 1
	l.movhi	r11, hi(0)
.L54:
	l.jr	r9
	 l.nop

	.size	wiszero, .-wiszero
	.ident	"GCC: (GCC 13.2.0-6ubuntu1 Debian 1.0.6) 13.2.0"
