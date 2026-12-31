// clang-18 --target=riscv64-linux-gnu -ffreestanding -nostdinc -isystem shim -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/include -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/src -I/home/marian/.hermes/cache/scratch/w1373/repo/src -S -o - scprobe.c -O2
// compiler: Ubuntu clang version 18.1.3 (1ubuntu1)
// source: rbitcoin-org/libsecp521r1 @ 5576d1da62415864b2046e0e208ad63f89d95258, unmodified p521/src/scalar_impl.h / field_impl.h via scprobe.c (or minimal mincmov.c)
	.text
	.attribute	4, 16
	.attribute	5, "rv64i2p1_m2p0_a2p1_f2p2_d2p2_c2p0_zicsr2p0"
	.file	"scprobe.c"
	.globl	w1432_siszero                   # -- Begin function w1432_siszero
	.p2align	1
	.type	w1432_siszero,@function
w1432_siszero:                          # @w1432_siszero
# %bb.0:
	ld	a1, 0(a0)
	ld	a2, 8(a0)
	ld	a3, 16(a0)
	ld	a4, 24(a0)
	or	a1, a1, a2
	or	a3, a3, a4
	or	a1, a1, a3
	ld	a2, 32(a0)
	ld	a3, 40(a0)
	ld	a4, 48(a0)
	ld	a5, 56(a0)
	ld	a0, 64(a0)
	or	a2, a2, a3
	or	a2, a2, a4
	or	a1, a1, a2
	or	a0, a0, a5
	or	a0, a0, a1
	srli	a1, a0, 32
	slli	a0, a0, 32
	srli	a0, a0, 32
	or	a0, a0, a1
	seqz	a0, a0
	ret
.Lfunc_end0:
	.size	w1432_siszero, .Lfunc_end0-w1432_siszero
                                        # -- End function
	.globl	w1432_feequal                   # -- Begin function w1432_feequal
	.p2align	1
	.type	w1432_feequal,@function
w1432_feequal:                          # @w1432_feequal
# %bb.0:
	addi	sp, sp, -80
	sd	s0, 72(sp)                      # 8-byte Folded Spill
	sd	s1, 64(sp)                      # 8-byte Folded Spill
	sd	s2, 56(sp)                      # 8-byte Folded Spill
	sd	s3, 48(sp)                      # 8-byte Folded Spill
	sd	s4, 40(sp)                      # 8-byte Folded Spill
	sd	s5, 32(sp)                      # 8-byte Folded Spill
	sd	s6, 24(sp)                      # 8-byte Folded Spill
	sd	s7, 16(sp)                      # 8-byte Folded Spill
	sd	s8, 8(sp)                       # 8-byte Folded Spill
	ld	a3, 0(a0)
	ld	t4, 8(a0)
	ld	t3, 16(a0)
	ld	t2, 24(a0)
	ld	a7, 32(a0)
	ld	t0, 40(a0)
	ld	t1, 48(a0)
	ld	a6, 56(a0)
	ld	a0, 64(a0)
	ld	a2, 0(a1)
	ld	a5, 8(a1)
	ld	a4, 16(a1)
	ld	t5, 24(a1)
	ld	t6, 32(a1)
	ld	s0, 64(a1)
	ld	s6, 40(a1)
	ld	s2, 48(a1)
	ld	s3, 56(a1)
	sub	s0, s0, a0
	li	a0, -97
	srli	a0, a0, 5
	add	s0, s0, a0
	srli	a1, s0, 57
	li	s4, -1
	srli	s7, s4, 7
	and	s5, s0, s7
	sub	a2, a2, a3
	li	a3, -49
	srli	a3, a3, 4
	add	a2, a2, a3
	add	s8, a2, a1
	srli	a2, s8, 58
	sub	a5, a5, t4
	add	a5, a5, a3
	add	t4, a5, a2
	srli	a5, t4, 58
	sub	a4, a4, t3
	add	a4, a4, a3
	add	t3, a4, a5
	or	a1, t4, s8
	srli	a4, t3, 58
	sub	s1, t5, t2
	add	s1, s1, a3
	add	a4, a4, s1
	or	a1, a1, t3
	srli	s1, a4, 58
	sub	a0, t6, a7
	add	a0, a0, a3
	add	a0, a0, s1
	or	a1, a1, a4
	srli	s1, a0, 58
	sub	s0, s6, t0
	add	s0, s0, a3
	add	s0, s0, s1
	or	a1, a1, a0
	srli	s1, s0, 58
	sub	a2, s2, t1
	add	a2, a2, a3
	add	a2, a2, s1
	or	a7, a1, s0
	srli	s1, a2, 58
	sub	a1, s3, a6
	add	a1, a1, a3
	add	s1, s1, a1
	or	a3, a7, a2
	srli	a1, s1, 58
	add	a1, a1, s5
	or	a3, a3, s1
	srli	a5, s4, 6
	and	a6, a3, a5
	and	a3, s8, t4
	and	a3, a3, t3
	and	a3, a3, a4
	and	a0, a0, a3
	and	a0, a0, s0
	and	a0, a0, a2
	and	a0, a0, a5
	and	a0, a0, s1
	or	a2, a6, a1
	seqz	a2, a2
	xor	a0, a0, a5
	xor	a1, a1, s7
	or	a0, a0, a1
	seqz	a0, a0
	or	a0, a0, a2
	ld	s0, 72(sp)                      # 8-byte Folded Reload
	ld	s1, 64(sp)                      # 8-byte Folded Reload
	ld	s2, 56(sp)                      # 8-byte Folded Reload
	ld	s3, 48(sp)                      # 8-byte Folded Reload
	ld	s4, 40(sp)                      # 8-byte Folded Reload
	ld	s5, 32(sp)                      # 8-byte Folded Reload
	ld	s6, 24(sp)                      # 8-byte Folded Reload
	ld	s7, 16(sp)                      # 8-byte Folded Reload
	ld	s8, 8(sp)                       # 8-byte Folded Reload
	addi	sp, sp, 80
	ret
.Lfunc_end1:
	.size	w1432_feequal, .Lfunc_end1-w1432_feequal
                                        # -- End function
	.globl	w1432_scmov                     # -- Begin function w1432_scmov
	.p2align	1
	.type	w1432_scmov,@function
w1432_scmov:                            # @w1432_scmov
# %bb.0:
	addi	sp, sp, -16
	sw	a2, 12(sp)
	lw	a3, 12(sp)
	ld	a4, 0(a0)
	ld	a5, 0(a1)
	addi	a2, a3, -1
	neg	a3, a3
	and	a4, a4, a2
	and	a5, a5, a3
	or	a4, a4, a5
	sd	a4, 0(a0)
	ld	a4, 8(a0)
	ld	a5, 8(a1)
	and	a4, a4, a2
	and	a5, a5, a3
	or	a4, a4, a5
	sd	a4, 8(a0)
	ld	a4, 16(a0)
	ld	a5, 16(a1)
	and	a4, a4, a2
	and	a5, a5, a3
	or	a4, a4, a5
	sd	a4, 16(a0)
	ld	a4, 24(a0)
	ld	a5, 24(a1)
	and	a4, a4, a2
	and	a5, a5, a3
	or	a4, a4, a5
	sd	a4, 24(a0)
	ld	a4, 32(a0)
	ld	a5, 32(a1)
	and	a4, a4, a2
	and	a5, a5, a3
	or	a4, a4, a5
	sd	a4, 32(a0)
	ld	a4, 40(a0)
	ld	a5, 40(a1)
	and	a4, a4, a2
	and	a5, a5, a3
	or	a4, a4, a5
	sd	a4, 40(a0)
	ld	a4, 48(a0)
	ld	a5, 48(a1)
	and	a4, a4, a2
	and	a5, a5, a3
	or	a4, a4, a5
	sd	a4, 48(a0)
	ld	a4, 56(a0)
	ld	a5, 56(a1)
	and	a4, a4, a2
	and	a5, a5, a3
	or	a4, a4, a5
	sd	a4, 56(a0)
	ld	a4, 64(a0)
	ld	a1, 64(a1)
	and	a2, a2, a4
	and	a1, a1, a3
	or	a1, a1, a2
	sd	a1, 64(a0)
	addi	sp, sp, 16
	ret
.Lfunc_end2:
	.size	w1432_scmov, .Lfunc_end2-w1432_scmov
                                        # -- End function
	.globl	w1432_memczero                  # -- Begin function w1432_memczero
	.p2align	1
	.type	w1432_memczero,@function
w1432_memczero:                         # @w1432_memczero
# %bb.0:
	addi	sp, sp, -16
	sw	a2, 12(sp)
	lw	a2, 12(sp)
	beqz	a1, .LBB3_3
# %bb.1:
	addi	a2, a2, -1
	add	a1, a1, a0
.LBB3_2:                                # =>This Inner Loop Header: Depth=1
	lbu	a3, 0(a0)
	and	a3, a3, a2
	sb	a3, 0(a0)
	addi	a0, a0, 1
	bne	a0, a1, .LBB3_2
.LBB3_3:
	addi	sp, sp, 16
	ret
.Lfunc_end3:
	.size	w1432_memczero, .Lfunc_end3-w1432_memczero
                                        # -- End function
	.globl	w1432_ok                        # -- Begin function w1432_ok
	.p2align	1
	.type	w1432_ok,@function
w1432_ok:                               # @w1432_ok
# %bb.0:
	ld	a3, 0(a2)
	ld	a4, 8(a2)
	or	a6, a1, a0
	ld	a1, 16(a2)
	ld	a5, 24(a2)
	or	a3, a3, a4
	ld	a4, 32(a2)
	ld	a0, 40(a2)
	or	a1, a1, a5
	or	a1, a1, a3
	ld	a3, 48(a2)
	or	a0, a0, a4
	ld	a4, 56(a2)
	ld	a2, 64(a2)
	or	a0, a0, a3
	seqz	a3, a6
	or	a0, a0, a1
	or	a2, a2, a4
	or	a0, a0, a2
	srli	a1, a0, 32
	slli	a0, a0, 32
	srli	a0, a0, 32
	or	a0, a0, a1
	snez	a0, a0
	and	a0, a0, a3
	ret
.Lfunc_end4:
	.size	w1432_ok, .Lfunc_end4-w1432_ok
                                        # -- End function
	.globl	w1432_r_eq                      # -- Begin function w1432_r_eq
	.p2align	1
	.type	w1432_r_eq,@function
w1432_r_eq:                             # @w1432_r_eq
# %bb.0:
	li	a2, 0
	addi	a3, a1, 66
.LBB5_1:                                # =>This Inner Loop Header: Depth=1
	lbu	a4, 0(a0)
	lbu	a5, 0(a1)
	xor	a4, a4, a5
	or	a2, a2, a4
	addi	a1, a1, 1
	addi	a0, a0, 1
	bne	a1, a3, .LBB5_1
# %bb.2:
	andi	a0, a2, 255
	seqz	a0, a0
	ret
.Lfunc_end5:
	.size	w1432_r_eq, .Lfunc_end5-w1432_r_eq
                                        # -- End function
	.ident	"Ubuntu clang version 18.1.3 (1ubuntu1)"
	.section	".note.GNU-stack","",@progbits
	.addrsig
