# clang 21.1.8 --target=riscv32-unknown-elf -march=rv32imc -mabi=ilp32 -O2 -S tu_scalar_mul.c
# Excerpt of the generated assembly (compile only, nothing executed). -Os and -O3 give the same inner loop.
# The whole file has exactly 4 MUL instructions, all in p521_mul_acc below.
# p521_mul_acc(acc=a0, acc_len=a1, a=a2, an=a3, b=a4, bn=a5); t3 = &a[i], t6 = &b[j].

## tweak_mul -> p521_scalar_mul, first call (pinned scalar_impl.h L296): a = key (s7 = arg0 = key)
tweak_mul:                              # @tweak_mul
# %bb.0:
	...
	mv	s1, a1
	mv	s7, a0
	addi	a0, sp, 376
	li	a2, 144
	li	a1, 0
	call	memset
	addi	a0, sp, 376
	li	a1, 18
	li	a3, 9
	li	a5, 9
	mv	a2, s7
	mv	a4, s1
	call	p521_mul_acc

## second call (L308): a = h0 on the stack, b = p521_sc_nc
	lui	s2, %hi(p521_sc_nc)
	addi	s2, s2, %lo(p521_sc_nc)
	addi	a0, sp, 192
	li	a1, 14
	addi	a2, sp, 304
	li	a3, 9
	li	a5, 5
	mv	a4, s2
	call	p521_mul_acc

## third call (L320): a = h1 on the stack, b = p521_sc_nc
	addi	a0, sp, 72
	li	a1, 10
	addi	a2, sp, 152
	li	a3, 5
	li	a5, 5
	mv	a4, s2
	call	p521_mul_acc

## p521_mul_acc inner loop (full -O2 output lines 660-673): rs2 of every MUL is s0 (low half of a[i]) or s3 (high half of a[i])
	.p2align	1                               # -- Begin function p521_mul_acc
	.type	p521_mul_acc,@function
p521_mul_acc:                           # @p521_mul_acc
	...
.LBB1_3:                                #   Parent Loop BB1_2 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	lw	s0, 0(t3)
	lw	s1, 0(t6)
	lw	s2, 4(t6)
	lw	s3, 4(t3)
	mul	s4, s1, s0
	mulhu	s5, s1, s0
	mulhu	s6, s2, s0
	mul	s9, s2, s0
	mulhu	s7, s1, s3
	mul	s8, s1, s3
	mulhu	s10, s2, s3
	mul	s2, s2, s3
	...
