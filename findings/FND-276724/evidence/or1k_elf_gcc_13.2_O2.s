// or1k-elf-gcc -isystem ~/.local/share/cross-shims/or1k-elf/include -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/include -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/src -I/home/marian/.hermes/cache/scratch/w1373/repo/src -S -o - probe.c -O2
// compiler: or1k-elf-gcc (GCC 13.2.0-6ubuntu1 Debian 1.0.6) 13.2.0
// source: rbitcoin-org/libsecp521r1 @ 5576d1da62415864b2046e0e208ad63f89d95258, unmodified p521/src/scalar_impl.h via probe.c
	.file	"probe.c"
	.section	.text
	.align 4
	.type	p521_sc_gte_n, @function
p521_sc_gte_n:
	l.movhi	r21, ha(.LANCHOR0)
	l.addi	r21, r21, lo(.LANCHOR0)
	l.addi	r25, r21, 72
	l.movhi	r11, hi(0)
.L2:
	l.lwz	r17, 4(r3)
	l.sub	r11, r17, r11
	l.sfgtu	r11, r17
	l.lwz	r19, 4(r21)
	l.ori	r17, r0, 1
	l.bf	.L4
	l.sub	r19, r11, r19
	l.movhi	r17, hi(0)
.L4:
	l.sfgtu	r19, r11
	l.bf	.L5
	l.ori	r19, r0, 1
	l.movhi	r19, hi(0)
.L5:
	l.sub	r17, r0, r17
	l.lwz	r23, 0(r3)
	l.sub	r17, r17, r19
	l.ori	r27, r0, 31
	l.lwz	r19, 0(r21)
	l.sub	r19, r23, r19
	l.sfgtu	r19, r23
	l.sra	r17, r17, r27
	l.add	r19, r17, r19
	l.bf	.L6
	l.ori	r23, r0, 1
	l.movhi	r23, hi(0)
.L6:
	l.sfltu	r19, r17
	l.bf	.L7
	l.ori	r11, r0, 1
	l.movhi	r11, hi(0)
.L7:
	l.sub	r17, r17, r23
	l.addi	r21, r21, 8
	l.add	r11, r11, r17
	l.sfne	r25, r21
	l.srl	r11, r11, r27
	l.bf	.L2
	l.addi	r3, r3, 8
	l.jr	r9
	l.xori	r11, r11, 1
	.size	p521_sc_gte_n, .-p521_sc_gte_n
	.align 4
	.type	p521_sc_csub_n, @function
p521_sc_csub_n:
	l.addi	r1, r1, -4
	l.sw	0(r1), r5
	l.movhi	r17, hi(0)
	l.ori	r19, r0, 31
	l.lwz	r31, 0(r1)
	l.sfne	r31, r17
	l.sra	r13, r31, r19
	l.bf	.L20
	l.ori	r19, r0, 1
	l.movhi	r19, hi(0)
	l.sfne	r31, r17
.L20:
	l.sub	r15, r0, r13
	l.bnf	.L17
	l.ori	r17, r0, 1
	l.movhi	r17, hi(0)
.L17:
	l.movhi	r29, ha(.LANCHOR0)
	l.sub	r11, r0, r31
	l.sub	r15, r15, r19
	l.addi	r31, r31, -1
	l.sub	r13, r13, r17
	l.addi	r29, r29, lo(.LANCHOR0)
	l.addi	r12, r4, 72
	l.movhi	r19, hi(0)
.L10:
	l.lwz	r25, 4(r4)
	l.sub	r19, r25, r19
	l.sfgtu	r19, r25
	l.lwz	r21, 4(r29)
	l.ori	r17, r0, 1
	l.bf	.L12
	l.sub	r21, r19, r21
	l.movhi	r17, hi(0)
.L12:
	l.sfgtu	r21, r19
	l.bf	.L13
	l.ori	r19, r0, 1
	l.movhi	r19, hi(0)
.L13:
	l.sub	r17, r0, r17
	l.sub	r17, r17, r19
	l.lwz	r27, 0(r4)
	l.ori	r7, r0, 31
	l.lwz	r19, 0(r29)
	l.sub	r19, r27, r19
	l.sra	r17, r17, r7
	l.sfgtu	r19, r27
	l.add	r23, r19, r17
	l.bf	.L14
	l.ori	r8, r0, 1
	l.movhi	r8, hi(0)
.L14:
	l.sfltu	r23, r19
	l.bf	.L15
	l.ori	r19, r0, 1
	l.movhi	r19, hi(0)
.L15:
	l.and	r23, r23, r15
	l.and	r21, r21, r11
	l.and	r27, r27, r13
	l.and	r25, r25, r31
	l.sub	r17, r17, r8
	l.or	r23, r23, r27
	l.or	r21, r21, r25
	l.addi	r4, r4, 8
	l.add	r19, r19, r17
	l.sw	0(r3), r23
	l.sw	4(r3), r21
	l.sfne	r12, r4
	l.srl	r19, r19, r7
	l.addi	r29, r29, 8
	l.bf	.L10
	l.addi	r3, r3, 8
	l.jr	r9
	l.addi	r1, r1, 4
	.size	p521_sc_csub_n, .-p521_sc_csub_n
	.align 4
	.global	w1432_subb
	.type	w1432_subb, @function
w1432_subb:
	l.sub	r8, r6, r8
	l.sfgtu	r8, r6
	l.bf	.L22
	l.ori	r17, r0, 1
	l.movhi	r17, hi(0)
.L22:
	l.lwz	r21, 4(r1)
	l.sub	r21, r8, r21
	l.sfgtu	r21, r8
	l.sub	r17, r0, r17
	l.bf	.L23
	l.ori	r19, r0, 1
	l.movhi	r19, hi(0)
.L23:
	l.lwz	r23, 0(r1)
	l.sub	r17, r17, r23
	l.sub	r7, r5, r7
	l.sub	r17, r17, r19
	l.ori	r27, r0, 31
	l.sra	r17, r17, r27
	l.sfgtu	r7, r5
	l.add	r23, r7, r17
	l.bf	.L24
	l.ori	r25, r0, 1
	l.movhi	r25, hi(0)
.L24:
	l.sfltu	r23, r7
	l.bf	.L25
	l.ori	r19, r0, 1
	l.movhi	r19, hi(0)
.L25:
	l.sub	r17, r17, r25
	l.add	r19, r19, r17
	l.sw	0(r3), r23
	l.sw	4(r3), r21
	l.srl	r19, r19, r27
	l.sw	4(r4), r19
	l.jr	r9
	l.sw	0(r4), r0
	.size	w1432_subb, .-w1432_subb
	.align 4
	.global	w1432_gte
	.type	w1432_gte, @function
w1432_gte:
	l.j	p521_sc_gte_n
	 l.nop

	.size	w1432_gte, .-w1432_gte
	.align 4
	.global	w1432_csub
	.type	w1432_csub, @function
w1432_csub:
	l.j	p521_sc_csub_n
	 l.nop

	.size	w1432_csub, .-w1432_csub
	.align 4
	.global	w1432_sadd
	.type	w1432_sadd, @function
w1432_sadd:
	l.addi	r1, r1, -88
	l.sw	72(r1), r16
	l.or	r16, r1, r1
	l.sw	76(r1), r18
	l.sw	80(r1), r20
	l.sw	84(r1), r9
	l.or	r18, r3, r3
	l.or	r23, r16, r16
	l.addi	r29, r4, 72
	l.movhi	r21, hi(0)
.L29:
	l.lwz	r19, 4(r4)
	l.lwz	r17, 4(r5)
	l.add	r17, r19, r17
	l.sfltu	r17, r19
	l.add	r21, r17, r21
	l.bf	.L31
	l.ori	r27, r0, 1
	l.movhi	r27, hi(0)
.L31:
	l.sfltu	r21, r17
	l.bf	.L32
	l.ori	r17, r0, 1
	l.movhi	r17, hi(0)
.L32:
	l.lwz	r25, 0(r4)
	l.lwz	r19, 0(r5)
	l.add	r19, r25, r19
	l.add	r17, r17, r27
	l.sfltu	r19, r25
	l.add	r17, r19, r17
	l.bf	.L33
	l.ori	r25, r0, 1
	l.movhi	r25, hi(0)
.L33:
	l.sfltu	r17, r19
	l.bf	.L34
	l.ori	r19, r0, 1
	l.movhi	r19, hi(0)
.L34:
	l.addi	r4, r4, 8
	l.sw	4(r23), r21
	l.sw	0(r23), r17
	l.sfne	r29, r4
	l.add	r21, r19, r25
	l.addi	r5, r5, 8
	l.bf	.L29
	l.addi	r23, r23, 8
	l.jal	p521_sc_gte_n
	l.or	r3, r16, r16
	l.or	r5, r11, r11
	l.or	r4, r16, r16
	l.or	r3, r18, r18
	l.jal	p521_sc_csub_n
	l.or	r20, r11, r11
	l.ori	r5, r0, 72
	l.movhi	r4, hi(0)
	l.jal	memset
	l.or	r3, r16, r16
	l.or	r11, r20, r20
	l.lwz	r16, 72(r1)
	l.lwz	r18, 76(r1)
	l.lwz	r20, 80(r1)
	l.lwz	r9, 84(r1)
	l.jr	r9
	l.addi	r1, r1, 88
	.size	w1432_sadd, .-w1432_sadd
	.align 4
	.global	w1432_ishigh
	.type	w1432_ishigh, @function
w1432_ishigh:
	l.movhi	r25, ha(.LANCHOR0)
	l.addi	r25, r25, lo(.LANCHOR0)
	l.addi	r21, r25, 72
	l.movhi	r11, hi(0)
	l.addi	r25, r25, 144
.L37:
	l.lwz	r17, 4(r21)
	l.lwz	r19, 4(r3)
	l.sub	r19, r17, r19
	l.sfgtu	r19, r17
	l.sub	r11, r19, r11
	l.bf	.L39
	l.ori	r17, r0, 1
	l.movhi	r17, hi(0)
.L39:
	l.sfgtu	r11, r19
	l.bf	.L40
	l.ori	r19, r0, 1
	l.movhi	r19, hi(0)
.L40:
	l.sub	r17, r0, r17
	l.lwz	r23, 0(r21)
	l.sub	r17, r17, r19
	l.ori	r27, r0, 31
	l.lwz	r19, 0(r3)
	l.sub	r19, r23, r19
	l.sfgtu	r19, r23
	l.sra	r17, r17, r27
	l.add	r19, r17, r19
	l.bf	.L41
	l.ori	r23, r0, 1
	l.movhi	r23, hi(0)
.L41:
	l.sfltu	r19, r17
	l.bf	.L42
	l.ori	r11, r0, 1
	l.movhi	r11, hi(0)
.L42:
	l.sub	r17, r17, r23
	l.addi	r21, r21, 8
	l.add	r11, r11, r17
	l.sfne	r25, r21
	l.srl	r11, r11, r27
	l.bf	.L37
	l.addi	r3, r3, 8
	l.jr	r9
	 l.nop

	.size	w1432_ishigh, .-w1432_ishigh
	.section	.rodata
	.align 4
	.set	.LANCHOR0,. + 0
	.type	p521_sc_n, @object
	.size	p521_sc_n, 72
p521_sc_n:
	.long	-1150306530
	.long	-1858575351
	.long	1001769400
	.long	-1986246738
	.long	2144076104
	.long	-150362672
	.long	1367771011
	.long	-1087400341
	.long	-1
	.long	-6
	.long	-1
	.long	-1
	.long	-1
	.long	-1
	.long	-1
	.long	-1
	.long	0
	.long	511
	.type	p521_sc_half_n, @object
	.size	p521_sc_half_n, 72
p521_sc_half_n:
	.long	1572330383
	.long	1218195972
	.long	500884700
	.long	1154360279
	.long	-1075445596
	.long	2072302312
	.long	683885505
	.long	-543700171
	.long	-1
	.long	-3
	.long	-1
	.long	-1
	.long	-1
	.long	-1
	.long	-1
	.long	-1
	.long	0
	.long	255
	.ident	"GCC: (GCC 13.2.0-6ubuntu1 Debian 1.0.6) 13.2.0"
