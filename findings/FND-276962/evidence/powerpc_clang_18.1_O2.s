// clang-18 --target=powerpc-linux-gnu -ffreestanding -nostdinc -isystem shim -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/include -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/src -I/home/marian/.hermes/cache/scratch/w1373/repo/src -S -o - scprobe.c -O2
// compiler: Ubuntu clang version 18.1.3 (1ubuntu1)
// source: rbitcoin-org/libsecp521r1 @ 5576d1da62415864b2046e0e208ad63f89d95258, unmodified p521/src/scalar_impl.h / field_impl.h via scprobe.c (or minimal mincmov.c)
	.text
	.section	.got2,"aw",@progbits
.Ltmp0:
.set .LTOC, .Ltmp0+32768
	.text
	.file	"scprobe.c"
	.globl	w1432_siszero                   # -- Begin function w1432_siszero
	.p2align	2
	.type	w1432_siszero,@function
w1432_siszero:                          # @w1432_siszero
.Lfunc_begin0:
# %bb.0:
	lwz 4, 4(3)
	lwz 5, 0(3)
	lwz 6, 12(3)
	lwz 7, 8(3)
	lwz 9, 20(3)
	or 4, 6, 4
	lwz 8, 16(3)
	or 5, 7, 5
	lwz 7, 28(3)
	or 4, 4, 9
	lwz 6, 24(3)
	or 5, 5, 8
	lwz 9, 32(3)
	or 4, 4, 7
	lwz 8, 36(3)
	or 5, 5, 6
	lwz 6, 44(3)
	or 5, 5, 9
	lwz 7, 40(3)
	or 4, 4, 8
	lwz 9, 52(3)
	or 4, 4, 6
	lwz 8, 48(3)
	or 5, 5, 7
	lwz 7, 60(3)
	or 4, 4, 9
	lwz 6, 56(3)
	or 5, 5, 8
	lwz 9, 68(3)
	or 4, 4, 7
	lwz 3, 64(3)
	or 5, 5, 6
	or 4, 4, 9
	or 3, 5, 3
	or 3, 3, 4
	cntlzw	3, 3
	srwi 3, 3, 5
	blr
.Lfunc_end0:
	.size	w1432_siszero, .Lfunc_end0-.Lfunc_begin0
                                        # -- End function
	.globl	w1432_feequal                   # -- Begin function w1432_feequal
	.p2align	2
	.type	w1432_feequal,@function
w1432_feequal:                          # @w1432_feequal
.Lfunc_begin1:
# %bb.0:
	mflr 0
	stwu 1, -160(1)
	stw 0, 164(1)
	lis 5, 511
	stw 15, 92(1)                           # 4-byte Folded Spill
	stw 16, 96(1)                           # 4-byte Folded Spill
	lwz 8, 8(3)
	lwz 9, 12(3)
	lwz 16, 8(4)
	lwz 15, 12(4)
	lwz 11, 20(3)
	sub	8, 16, 8
	lwz 12, 24(3)
	sub	9, 15, 9
	lwz 16, 20(4)
	lwz 15, 24(4)
	stw 17, 100(1)                          # 4-byte Folded Spill
	sub	11, 16, 11
	stw 25, 132(1)                          # 4-byte Folded Spill
	sub	12, 15, 12
	stw 28, 144(1)                          # 4-byte Folded Spill
	lwz 7, 4(3)
	lwz 28, 32(3)
	lwz 25, 36(3)
	lwz 17, 4(4)
	lwz 16, 32(4)
	lwz 15, 36(4)
	sub	7, 17, 7
	stw 19, 108(1)                          # 4-byte Folded Spill
	sub	28, 16, 28
	stw 21, 116(1)                          # 4-byte Folded Spill
	sub	25, 15, 25
	lwz 10, 16(3)
	lwz 21, 44(3)
	lwz 19, 48(3)
	lwz 17, 16(4)
	lwz 16, 44(4)
	lwz 15, 48(4)
	sub	10, 17, 10
	stw 20, 112(1)                          # 4-byte Folded Spill
	sub	21, 16, 21
	stw 22, 120(1)                          # 4-byte Folded Spill
	sub	19, 15, 19
	stw 29, 148(1)                          # 4-byte Folded Spill
	lwz 29, 28(3)
	lwz 20, 56(3)
	lwz 22, 60(3)
	lwz 17, 28(4)
	lwz 16, 56(4)
	lwz 15, 60(4)
	sub	29, 17, 29
	stw 23, 124(1)                          # 4-byte Folded Spill
	sub	20, 16, 20
	stw 26, 136(1)                          # 4-byte Folded Spill
	sub	22, 15, 22
	stw 27, 140(1)                          # 4-byte Folded Spill
	addi 20, 20, -4
	lwz 23, 40(3)
	addi 22, 22, -4
	lwz 26, 68(3)
	lwz 27, 72(3)
	lwz 17, 40(4)
	lwz 16, 68(4)
	lwz 15, 72(4)
	sub	23, 17, 23
	stw 18, 104(1)                          # 4-byte Folded Spill
	sub	26, 16, 26
	stw 24, 128(1)                          # 4-byte Folded Spill
	sub	27, 15, 27
	lwz 6, 0(3)
	addi 26, 26, -4
	lwz 18, 52(3)
	addi 27, 27, -4
	lwz 24, 64(3)
	lwz 0, 76(3)
	lwz 17, 52(4)
	lwz 3, 80(3)
	lwz 16, 80(4)
	sub	18, 17, 18
	lwz 15, 0(4)
	lwz 17, 64(4)
	sub	16, 16, 3
	ori 3, 5, 65535
	sub	5, 15, 6
	addi 6, 7, -4
	addi 7, 8, -4
	addi 8, 9, -4
	addi 9, 10, -4
	addis 6, 6, 2048
	addis 7, 7, 2048
	addi 10, 11, -4
	addi 11, 12, -4
	stw 6, 12(1)
	addis 6, 8, 2048
	stw 7, 16(1)
	addis 7, 9, 2048
	addi 12, 29, -4
	addi 29, 28, -4
	stw 6, 20(1)
	addis 6, 10, 2048
	stw 7, 24(1)
	addis 7, 11, 2048
	sub	24, 17, 24
	lwz 17, 76(4)
	addi 28, 25, -4
	addi 25, 23, -4
	stw 6, 28(1)
	addis 6, 12, 2048
	stw 7, 32(1)
	addis 7, 29, 2048
	addi 23, 21, -4
	addi 21, 19, -4
	stw 6, 36(1)
	addis 6, 28, 2048
	stw 7, 40(1)
	addis 7, 25, 2048
	addi 19, 18, -4
	stw 6, 44(1)
	addis 6, 23, 2048
	stw 7, 48(1)
	addis 7, 21, 2048
	addi 24, 24, -4
	stw 6, 52(1)
	addis 6, 19, 2048
	stw 7, 56(1)
	addis 7, 20, 2048
	sub	17, 17, 0
	stw 6, 60(1)
	addis 6, 22, 2048
	stw 7, 64(1)
	addis 7, 24, 2048
	addi 18, 17, -4
	addi 17, 16, -4
	stw 6, 68(1)
	addis 6, 26, 2048
	stw 7, 72(1)
	addis 7, 27, 2048
	stw 6, 76(1)
	addis 6, 18, 2048
	stw 7, 80(1)
	addis 7, 17, 128
	stw 6, 84(1)
	srwi 6, 7, 21
	add 5, 5, 6
	clrlwi	7, 7, 11
	addi 5, 5, -4
	addi 4, 1, 8
	stw 7, 88(1)
	addis 7, 5, 2048
	li 0, 20
	stw 7, 8(1)
	li 5, 0
	mr	6, 3
	mr	8, 4
	mtctr 0
.LBB1_1:                                # =>This Inner Loop Header: Depth=1
	lwzu 9, 4(8)
	srwi 10, 7, 25
	clrlwi	7, 7, 7
	stw 7, 0(4)
	add 4, 9, 10
	or 5, 7, 5
	stw 4, 0(8)
	and 6, 6, 7
	mr	7, 4
	mr	4, 8
	bdnz .LBB1_1
# %bb.2:
	lwz 4, 88(1)
	xor 3, 6, 3
	addi 28, 1, 8
	or 5, 4, 5
	xori 4, 4, 65535
	xoris 4, 4, 31
	or 3, 3, 4
	cntlzw	5, 5
	cntlzw	3, 3
	or 3, 5, 3
	srwi 29, 3, 5
	li 4, 0
	mr	3, 28
	li 5, 84
	bl memset@PLT
	#APP
	#NO_APP
	mr	3, 29
	lwz 29, 148(1)                          # 4-byte Folded Reload
	lwz 28, 144(1)                          # 4-byte Folded Reload
	lwz 27, 140(1)                          # 4-byte Folded Reload
	lwz 26, 136(1)                          # 4-byte Folded Reload
	lwz 25, 132(1)                          # 4-byte Folded Reload
	lwz 24, 128(1)                          # 4-byte Folded Reload
	lwz 23, 124(1)                          # 4-byte Folded Reload
	lwz 22, 120(1)                          # 4-byte Folded Reload
	lwz 21, 116(1)                          # 4-byte Folded Reload
	lwz 20, 112(1)                          # 4-byte Folded Reload
	lwz 19, 108(1)                          # 4-byte Folded Reload
	lwz 18, 104(1)                          # 4-byte Folded Reload
	lwz 17, 100(1)                          # 4-byte Folded Reload
	lwz 16, 96(1)                           # 4-byte Folded Reload
	lwz 15, 92(1)                           # 4-byte Folded Reload
	lwz 0, 164(1)
	addi 1, 1, 160
	mtlr 0
	blr
.Lfunc_end1:
	.size	w1432_feequal, .Lfunc_end1-.Lfunc_begin1
                                        # -- End function
	.globl	w1432_scmov                     # -- Begin function w1432_scmov
	.p2align	2
	.type	w1432_scmov,@function
w1432_scmov:                            # @w1432_scmov
.Lfunc_begin2:
# %bb.0:
	stwu 1, -32(1)
	stw 29, 20(1)                           # 4-byte Folded Spill
	stw 5, 16(1)
	lwz 7, 16(1)
	lwz 8, 4(3)
	lwz 10, 4(4)
	srawi 0, 7, 31
	addic 5, 7, -1
	lwz 9, 0(3)
	addme 6, 0
	lwz 11, 0(4)
	subfic 7, 7, 0
	and 8, 5, 8
	and 10, 10, 7
	or 10, 10, 8
	subfze 8, 0
	and 9, 6, 9
	and 11, 11, 8
	or 9, 11, 9
	stw 10, 4(3)
	stw 9, 0(3)
	lwz 29, 12(3)
	lwz 9, 12(4)
	lwz 12, 8(3)
	and 11, 29, 5
	lwz 0, 8(4)
	and 9, 9, 7
	or 9, 9, 11
	and 12, 12, 6
	and 0, 0, 8
	stw 9, 12(3)
	or 9, 0, 12
	stw 9, 8(3)
	lwz 11, 16(3)
	lwz 9, 16(4)
	lwz 10, 20(3)
	and 11, 11, 6
	lwz 0, 20(4)
	and 9, 9, 8
	or 9, 9, 11
	and 10, 10, 5
	and 0, 0, 7
	stw 9, 16(3)
	or 9, 0, 10
	stw 9, 20(3)
	lwz 11, 28(3)
	lwz 9, 28(4)
	lwz 12, 24(3)
	and 11, 11, 5
	lwz 0, 24(4)
	and 9, 9, 7
	or 9, 9, 11
	and 12, 12, 6
	and 0, 0, 8
	stw 9, 28(3)
	or 9, 0, 12
	stw 9, 24(3)
	lwz 11, 36(3)
	lwz 9, 36(4)
	lwz 10, 32(3)
	and 11, 11, 5
	lwz 0, 32(4)
	and 9, 9, 7
	or 9, 9, 11
	and 10, 10, 6
	and 0, 0, 8
	stw 9, 36(3)
	or 9, 0, 10
	stw 9, 32(3)
	lwz 11, 44(3)
	lwz 9, 44(4)
	lwz 12, 40(3)
	and 11, 11, 5
	lwz 0, 40(4)
	and 9, 9, 7
	or 9, 9, 11
	and 12, 12, 6
	and 0, 0, 8
	stw 9, 44(3)
	or 9, 0, 12
	stw 9, 40(3)
	lwz 11, 52(3)
	lwz 9, 52(4)
	lwz 10, 48(3)
	and 11, 11, 5
	lwz 0, 48(4)
	and 9, 9, 7
	or 9, 9, 11
	and 10, 10, 6
	and 0, 0, 8
	stw 9, 52(3)
	or 9, 0, 10
	stw 9, 48(3)
	lwz 11, 60(3)
	lwz 9, 60(4)
	lwz 12, 56(3)
	and 11, 11, 5
	lwz 0, 56(4)
	and 9, 9, 7
	or 9, 9, 11
	and 11, 12, 6
	and 12, 0, 8
	or 11, 12, 11
	stw 9, 60(3)
	stw 11, 56(3)
	lwz 10, 64(3)
	lwz 9, 68(3)
	lwz 11, 68(4)
	and 6, 10, 6
	lwz 4, 64(4)
	and 5, 9, 5
	and 7, 11, 7
	or 5, 7, 5
	and 4, 4, 8
	or 4, 4, 6
	stw 5, 68(3)
	stw 4, 64(3)
	lwz 29, 20(1)                           # 4-byte Folded Reload
	addi 1, 1, 32
	blr
.Lfunc_end2:
	.size	w1432_scmov, .Lfunc_end2-.Lfunc_begin2
                                        # -- End function
	.globl	w1432_memczero                  # -- Begin function w1432_memczero
	.p2align	2
	.type	w1432_memczero,@function
w1432_memczero:                         # @w1432_memczero
.Lfunc_begin3:
# %bb.0:
	stwu 1, -16(1)
	stw 5, 12(1)
	cmplwi	4, 0
	lwz 5, 12(1)
	beq	0, .LBB3_8
# %bb.1:
	cmplwi	4, 1
	addi 5, 5, -1
	bne	0, .LBB3_3
# %bb.2:
	mr	6, 4
	b .LBB3_6
.LBB3_3:
	rlwinm 7, 4, 0, 0, 30
	addi 9, 7, -2
	srwi 9, 9, 1
	clrlwi	6, 4, 31
	addi 8, 3, -2
	add 3, 3, 7
	addi 9, 9, 1
	mtctr 9
.LBB3_4:                                # =>This Inner Loop Header: Depth=1
	lbzu 9, 2(8)
	lbz 10, 1(8)
	and 9, 9, 5
	stb 9, 0(8)
	and 9, 10, 5
	stb 9, 1(8)
	bdnz .LBB3_4
# %bb.5:
	cmplw	7, 4
	beq	0, .LBB3_8
.LBB3_6:
	addi 3, 3, -1
	mtctr 6
.LBB3_7:                                # =>This Inner Loop Header: Depth=1
	lbzu 4, 1(3)
	and 4, 4, 5
	stb 4, 0(3)
	bdnz .LBB3_7
.LBB3_8:
	addi 1, 1, 16
	blr
.Lfunc_end3:
	.size	w1432_memczero, .Lfunc_end3-.Lfunc_begin3
                                        # -- End function
	.globl	w1432_ok                        # -- Begin function w1432_ok
	.p2align	2
	.type	w1432_ok,@function
w1432_ok:                               # @w1432_ok
.Lfunc_begin4:
# %bb.0:
	lwz 7, 0(5)
	or 3, 4, 3
	lwz 8, 8(5)
	cntlzw	3, 3
	lwz 6, 4(5)
	srwi 3, 3, 5
	lwz 9, 12(5)
	or 7, 8, 7
	lwz 4, 20(5)
	lwz 8, 16(5)
	or 6, 9, 6
	lwz 9, 24(5)
	or 4, 6, 4
	lwz 6, 28(5)
	or 7, 7, 8
	lwz 8, 36(5)
	or 7, 7, 9
	lwz 9, 32(5)
	or 4, 4, 6
	lwz 6, 40(5)
	or 4, 4, 8
	lwz 8, 44(5)
	or 7, 7, 9
	lwz 9, 52(5)
	or 6, 7, 6
	lwz 7, 48(5)
	or 4, 4, 8
	lwz 8, 56(5)
	or 4, 4, 9
	lwz 9, 60(5)
	or 6, 6, 7
	lwz 7, 64(5)
	or 6, 6, 8
	lwz 5, 68(5)
	or 4, 4, 9
	or 4, 4, 5
	or 5, 6, 7
	or 4, 5, 4
	addic 5, 4, -1
	subfe 4, 5, 4
	and 3, 3, 4
	blr
.Lfunc_end4:
	.size	w1432_ok, .Lfunc_end4-.Lfunc_begin4
                                        # -- End function
	.globl	w1432_r_eq                      # -- Begin function w1432_r_eq
	.p2align	2
	.type	w1432_r_eq,@function
w1432_r_eq:                             # @w1432_r_eq
.Lfunc_begin5:
# %bb.0:
	li 5, 66
	addi 3, 3, -1
	addi 4, 4, -1
	mtctr 5
	li 5, 0
.LBB5_1:                                # =>This Inner Loop Header: Depth=1
	lbzu 6, 1(4)
	lbzu 7, 1(3)
	xor 6, 6, 7
	or 5, 6, 5
	bdnz .LBB5_1
# %bb.2:
	clrlwi	3, 5, 24
	cntlzw	3, 3
	srwi 3, 3, 5
	blr
.Lfunc_end5:
	.size	w1432_r_eq, .Lfunc_end5-.Lfunc_begin5
                                        # -- End function
	.ident	"Ubuntu clang version 18.1.3 (1ubuntu1)"
	.section	".note.GNU-stack","",@progbits
	.addrsig
