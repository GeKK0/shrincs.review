# clang 21.1.8 --target=powerpc64-linux-gnu -mcpu=e5500 -O2 -S tu_update_de_62.c (compile only, nothing executed).
# clang has no e6500 CPU option; e5500 is used as the closest 64-bit QorIQ model. GCC was not checked.
# ude() inlines p521_modinv64_update_de_62. r5 = t: ld from 0/8/16/24(5) loads t->u, t->v, t->q, t->r.
	.text
	.globl	ude                             # -- Begin function ude
	.p2align	4
	.type	ude,@function
	.section	.opd,"aw",@progbits
ude:                                    # @ude
	.p2align	3, 0x0
	.quad	.Lfunc_begin0
	.quad	.TOC.@tocbase
	.quad	0
	.text
.Lfunc_begin0:
	.cfi_startproc
# %bb.0:
	ld 7, 0(5)
	ld 10, 0(3)
	ld 9, 8(5)
	ld 12, 0(4)
	std 30, -16(1)                          # 8-byte Folded Spill
	std 29, -24(1)                          # 8-byte Folded Spill
	mulld 11, 10, 7
	ld 8, 16(5)
	ld 5, 24(5)
	mulld 30, 12, 9
	ld 0, 64(3)
	ld 29, 64(4)
	std 27, -40(1)                          # 8-byte Folded Spill
	ld 27, 72(6)
	std 24, -64(1)                          # 8-byte Folded Spill
	mulld 24, 12, 5
	std 25, -56(1)                          # 8-byte Folded Spill
	sradi 0, 0, 63
	std 26, -48(1)                          # 8-byte Folded Spill
	mulhd 26, 10, 7
	std 28, -32(1)                          # 8-byte Folded Spill
	mulld 28, 10, 8
	sradi 29, 29, 63
	std 22, -80(1)                          # 8-byte Folded Spill
	mulhd 25, 12, 9
	addc 30, 30, 11
	std 23, -72(1)                          # 8-byte Folded Spill
	and 23, 0, 7
	and 22, 29, 9
	and 0, 0, 8
	mulld 11, 27, 30
	and 29, 29, 5
	std 19, -104(1)                         # 8-byte Folded Spill
	mulhd 12, 12, 5
	std 20, -96(1)                          # 8-byte Folded Spill
	adde 26, 25, 26
	add 25, 22, 23
	addc 28, 24, 28
	add 0, 29, 0
	ld 29, 0(6)
	ld 24, 8(4)
	mulld 27, 27, 28
	add 11, 11, 25
	std 21, -88(1)                          # 8-byte Folded Spill
	clrldi	11, 11, 2
	mulld 23, 24, 9
	sub	11, 25, 11
	mulhd 25, 10, 8
	add 27, 27, 0
	clrldi	10, 27, 2
	mulld 27, 11, 29
	adde 12, 12, 25
	sub	10, 0, 10
	mulhd 0, 11, 29
	mulld 25, 10, 29
	addc 30, 27, 30
	ld 27, 8(3)
	mulhd 29, 10, 29
	rldicl 30, 30, 2, 62
	adde 0, 0, 26
	mulld 26, 27, 7
	addc 28, 25, 28
	ld 25, 8(6)
	mulhd 22, 27, 7
	rldicl 28, 28, 2, 62
	adde 12, 29, 12
	mulhd 29, 24, 9
	mulld 21, 11, 25
	sradi 20, 0, 62
	sldi 0, 0, 2
	sradi 19, 12, 62
	sldi 12, 12, 2
	addc 26, 23, 26
	mulhd 23, 11, 25
	or 0, 0, 30
	mulld 30, 24, 5
	or 12, 12, 28
	adde 29, 29, 22
	mulld 22, 27, 8
	addc 26, 26, 21
	mulhd 27, 27, 8
	adde 29, 29, 23
	addc 0, 26, 0
	mulhd 26, 24, 5
	mulld 24, 10, 25
	mulhd 25, 10, 25
	adde 29, 29, 20
	addc 30, 30, 22
	adde 27, 26, 27
	addc 30, 30, 24
	adde 28, 27, 25
	addc 12, 30, 12
	clrldi	30, 0, 2
	rldicl 0, 0, 2, 62
	clrldi	27, 12, 2
	rldicl 12, 12, 2, 62
	std 30, 0(3)
	adde 28, 28, 19
	ld 30, 16(4)
	sradi 22, 29, 62
	sldi 29, 29, 2
	std 27, 0(4)
	sradi 20, 28, 62
	ld 27, 16(3)
	sldi 28, 28, 2
	ld 24, 16(6)
	or 0, 29, 0
	mulld 26, 30, 9
	or 12, 28, 12
	mulhd 23, 30, 9
	mulld 25, 27, 7
	mulhd 21, 27, 7
	mulld 19, 24, 11
	mulld 29, 30, 5
	addc 26, 26, 25
	mulhd 25, 24, 11
	mulhd 30, 30, 5
	adde 23, 23, 21
	mulld 21, 27, 8
	addc 26, 26, 19
	mulhd 27, 27, 8
	adde 25, 23, 25
	addc 0, 26, 0
	mulld 26, 24, 10
	mulhd 24, 24, 10
	adde 25, 25, 22
	addc 29, 29, 21
	adde 30, 30, 27
	addc 29, 29, 26
	adde 30, 30, 24
	addc 12, 29, 12
	clrldi	29, 0, 2
	rldicl 0, 0, 2, 62
	clrldi	28, 12, 2
	rldicl 12, 12, 2, 62
	std 29, 8(3)
	adde 30, 30, 20
	ld 29, 24(4)
	sradi 22, 25, 62
	sldi 25, 25, 2
	std 28, 8(4)
	sradi 20, 30, 62
	ld 28, 24(3)
	sldi 30, 30, 2
	ld 24, 24(6)
	or 0, 25, 0
	mulld 27, 29, 9
	or 12, 30, 12
	mulhd 23, 29, 9
	mulld 26, 28, 7
	mulhd 21, 28, 7
	mulld 19, 24, 11
	mulld 25, 29, 5
	addc 27, 27, 26
	mulhd 26, 24, 11
	mulhd 29, 29, 5
	adde 23, 23, 21
	mulld 21, 28, 8
	addc 27, 27, 19
	mulhd 28, 28, 8
	adde 26, 23, 26
	addc 0, 27, 0
	mulld 27, 24, 10
	mulhd 24, 24, 10
	adde 26, 26, 22
	addc 25, 25, 21
	adde 29, 29, 28
	addc 28, 25, 27
	adde 30, 29, 24
	clrldi	29, 0, 2
	addc 12, 28, 12
	rldicl 0, 0, 2, 62
	clrldi	28, 12, 2
	rldicl 12, 12, 2, 62
	std 29, 16(3)
	ld 29, 32(4)
	adde 30, 30, 20
	sradi 22, 26, 62
	sldi 26, 26, 2
	std 28, 16(4)
	sradi 20, 30, 62
	ld 28, 32(3)
	or 0, 26, 0
	mulld 27, 29, 9
	ld 24, 32(6)
	sldi 30, 30, 2
	mulhd 23, 29, 9
	mulld 26, 29, 5
	or 12, 30, 12
	mulld 25, 28, 7
	mulhd 21, 28, 7
	mulld 19, 24, 11
	mulhd 29, 29, 5
	addc 27, 27, 25
	mulhd 25, 24, 11
	adde 23, 23, 21
	mulld 21, 28, 8
	addc 27, 27, 19
	mulhd 28, 28, 8
	adde 25, 23, 25
	addc 0, 27, 0
	mulld 27, 24, 10
	mulhd 24, 24, 10
	adde 25, 25, 22
	addc 26, 26, 21
	adde 29, 29, 28
	addc 28, 26, 27
	adde 30, 29, 24
	clrldi	29, 0, 2
	addc 12, 28, 12
	rldicl 0, 0, 2, 62
	clrldi	28, 12, 2
	rldicl 12, 12, 2, 62
	std 29, 24(3)
	ld 29, 40(4)
	adde 30, 30, 20
	sradi 22, 25, 62
	sldi 25, 25, 2
	std 28, 24(4)
	sradi 20, 30, 62
	ld 28, 40(3)
	or 0, 25, 0
	mulld 27, 29, 9
	ld 24, 40(6)
	sldi 30, 30, 2
	mulhd 23, 29, 9
	mulld 25, 29, 5
	or 12, 30, 12
	mulld 26, 28, 7
	mulhd 21, 28, 7
	mulld 19, 24, 11
	mulhd 29, 29, 5
	addc 27, 27, 26
	mulhd 26, 24, 11
	adde 23, 23, 21
	mulld 21, 28, 8
	addc 27, 27, 19
	ld 19, -104(1)                          # 8-byte Folded Reload
	mulhd 28, 28, 8
	adde 26, 23, 26
	addc 0, 27, 0
	mulld 27, 24, 10
	mulhd 24, 24, 10
	adde 26, 26, 22
	addc 25, 25, 21
	adde 29, 29, 28
	addc 28, 25, 27
	adde 30, 29, 24
	clrldi	29, 0, 2
	addc 12, 28, 12
	rldicl 0, 0, 2, 62
	clrldi	28, 12, 2
	rldicl 12, 12, 2, 62
	std 29, 32(3)
	adde 30, 30, 20
	sradi 23, 26, 62
	sldi 26, 26, 2
	std 28, 32(4)
	sradi 24, 30, 62
	ld 29, 48(3)
	or 0, 26, 0
	ld 28, 48(4)
	sldi 30, 30, 2
	ld 20, 48(6)
	or 12, 30, 12
	mulld 27, 29, 7
	mulld 25, 28, 9
	mulhd 22, 29, 7
	mulhd 21, 28, 9
	mulld 26, 20, 11
	mulld 30, 20, 10
	addc 27, 25, 27
	adde 25, 21, 22
	mulld 22, 28, 5
	addc 0, 27, 0
	mulld 27, 29, 8
	mulhd 21, 20, 11
	mulhd 29, 29, 8
	adde 25, 25, 23
	mulhd 28, 28, 5
	addc 0, 0, 26
	adde 26, 25, 21
	ld 21, -88(1)                           # 8-byte Folded Reload
	addc 27, 22, 27
	ld 22, -80(1)                           # 8-byte Folded Reload
	adde 29, 28, 29
	addc 12, 27, 12
	sldi 27, 26, 2
	adde 29, 29, 24
	addc 12, 12, 30
	clrldi	30, 0, 2
	rldicl 0, 0, 2, 62
	clrldi	28, 12, 2
	rldicl 12, 12, 2, 62
	or 0, 27, 0
	std 30, 40(3)
	ld 24, 56(4)
	std 28, 40(4)
	mulhd 28, 20, 10
	ld 30, 56(3)
	ld 20, -96(1)                           # 8-byte Folded Reload
	mulld 23, 24, 9
	mulld 25, 30, 7
	adde 29, 29, 28
	sradi 26, 26, 62
	mulhd 27, 30, 7
	sradi 28, 29, 62
	sldi 29, 29, 2
	or 12, 29, 12
	addc 0, 0, 25
	mulhd 25, 24, 9
	adde 27, 26, 27
	mulld 26, 30, 8
	addc 0, 0, 23
	ld 23, -72(1)                           # 8-byte Folded Reload
	mulhd 30, 30, 8
	adde 29, 27, 25
	mulld 27, 24, 5
	addc 12, 12, 26
	ld 26, 56(6)
	mulhd 25, 24, 5
	adde 30, 28, 30
	mulld 28, 26, 11
	addc 12, 12, 27
	mulhd 27, 26, 11
	adde 30, 30, 25
	mulld 25, 26, 10
	addc 0, 0, 28
	clrldi	28, 0, 2
	rldicl 0, 0, 2, 62
	adde 29, 29, 27
	addc 12, 12, 25
	std 28, 48(3)
	clrldi	27, 12, 2
	ld 24, 64(4)
	rldicl 12, 12, 2, 62
	std 27, 48(4)
	mulhd 27, 26, 10
	ld 28, 64(3)
	sldi 26, 29, 2
	ld 6, 64(6)
	or 0, 26, 0
	mulld 26, 24, 9
	mulld 25, 28, 7
	adde 30, 30, 27
	sradi 29, 29, 62
	mulhd 7, 28, 7
	sradi 27, 30, 62
	mulhd 9, 24, 9
	sldi 30, 30, 2
	addc 0, 25, 0
	or 12, 30, 12
	mulld 30, 6, 11
	ld 25, -56(1)                           # 8-byte Folded Reload
	mulhd 11, 6, 11
	adde 7, 7, 29
	mulld 29, 28, 8
	addc 0, 0, 26
	ld 26, -48(1)                           # 8-byte Folded Reload
	mulhd 8, 28, 8
	ld 28, -32(1)                           # 8-byte Folded Reload
	adde 7, 7, 9
	mulld 9, 24, 5
	addc 12, 29, 12
	ld 29, -24(1)                           # 8-byte Folded Reload
	mulhd 5, 24, 5
	ld 24, -64(1)                           # 8-byte Folded Reload
	adde 8, 8, 27
	ld 27, -40(1)                           # 8-byte Folded Reload
	addc 9, 12, 9
	adde 5, 8, 5
	mulld 8, 6, 10
	addc 12, 0, 30
	ld 30, -16(1)                           # 8-byte Folded Reload
	mulhd 6, 6, 10
	adde 7, 7, 11
	addc 8, 9, 8
	rldicl 9, 12, 2, 62
	sldi 7, 7, 2
	rldicl 10, 8, 2, 62
	clrldi	8, 8, 2
	adde 5, 5, 6
	clrldi	6, 12, 2
	or 7, 7, 9
	sldi 5, 5, 2
	std 6, 56(3)
	or 5, 5, 10
	std 8, 56(4)
	std 7, 64(3)
	std 5, 64(4)
	blr
	.long	0
	.quad	0
.Lfunc_end0:
	.size	ude, .Lfunc_end0-.Lfunc_begin0
	.cfi_endproc
                                        # -- End function
