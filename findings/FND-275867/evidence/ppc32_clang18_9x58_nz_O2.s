// ppc32_clang18_9x58_struct -O2 clang-18 -ffreestanding -nostdinc -isystem <clang-shim> --target=powerpc-linux-gnu -mcpu=7400 -I<repo>/p521/include -I<repo>/p521/src -I<repo>/p521/src -DSECP521R1_BUILD -DSECP256K1_BUILD -S -o - -DUSE_FORCE_WIDEMUL_INT128_STRUCT -O2 probe.c (blob field_9x58_impl 9add48b4, field_21x25_impl 0ba766e7)
// Ubuntu clang version 18.1.3 (1ubuntu1)
	.text
	.section	.got2,"aw",@progbits
.Ltmp0:
.set .LTOC, .Ltmp0+32768
	.text
	.file	"probe.c"
	.globl	w1415_probe_norm                # -- Begin function w1415_probe_norm
	.p2align	2
	.type	w1415_probe_norm,@function
w1415_probe_norm:                       # @w1415_probe_norm
.Lfunc_begin0:
# %bb.0:
	stwu 1, -80(1)
	stw 25, 52(1)                           # 4-byte Folded Spill
	lwz 25, 64(3)
	lwz 4, 4(3)
	lwz 5, 0(3)
	stw 24, 48(1)                           # 4-byte Folded Spill
	srwi 24, 25, 25
	lwz 6, 12(3)
	addc 24, 24, 4
	lwz 7, 8(3)
	addze 5, 5
	lwz 8, 20(3)
	srwi 4, 5, 26
	lwz 9, 16(3)
	addc 4, 4, 6
	addze 7, 7
	stw 18, 24(1)                           # 4-byte Folded Spill
	srwi 18, 7, 26
	lwz 10, 28(3)
	clrlwi	6, 7, 6
	stw 22, 40(1)                           # 4-byte Folded Spill
	clrlwi	22, 5, 6
	lwz 12, 24(3)
	and 7, 7, 5
	addc 5, 18, 8
	addze 9, 9
	stw 21, 36(1)                           # 4-byte Folded Spill
	srwi 18, 9, 26
	lwz 21, 36(3)
	clrlwi	8, 9, 6
	stw 20, 32(1)                           # 4-byte Folded Spill
	and 9, 7, 9
	lwz 20, 32(3)
	addc 7, 18, 10
	addze 12, 12
	stw 19, 28(1)                           # 4-byte Folded Spill
	and 19, 4, 24
	lwz 11, 44(3)
	srwi 18, 12, 26
	stw 17, 20(1)                           # 4-byte Folded Spill
	and 19, 19, 5
	stw 29, 68(1)                           # 4-byte Folded Spill
	and 17, 9, 12
	lwz 29, 40(3)
	addc 9, 18, 21
	and 19, 19, 7
	addze 21, 20
	lwz 0, 52(3)
	and 20, 19, 9
	srwi 19, 21, 26
	stw 27, 60(1)                           # 4-byte Folded Spill
	addc 11, 19, 11
	lwz 27, 48(3)
	addze 19, 29
	stw 28, 64(1)                           # 4-byte Folded Spill
	srwi 18, 19, 26
	lwz 28, 60(3)
	clrlwi	10, 12, 6
	stw 23, 44(1)                           # 4-byte Folded Spill
	clrlwi	12, 21, 6
	lwz 23, 56(3)
	and 21, 17, 21
	addc 0, 18, 0
	clrlwi	29, 19, 6
	and 21, 21, 19
	addze 19, 27
	stw 26, 56(1)                           # 4-byte Folded Spill
	srwi 18, 19, 26
	lwz 26, 68(3)
	addc 28, 18, 28
	addze 23, 23
	clrlwi	27, 19, 6
	and 21, 21, 19
	srwi 19, 23, 26
	clrlwi	25, 25, 7
	and 20, 20, 11
	clrlwi	23, 23, 6
	addc 26, 19, 26
	and 20, 20, 0
	and 21, 21, 23
	addze 25, 25
	and 20, 20, 28
	not	19, 26
	xori 21, 21, 65535
	xori 17, 25, 65535
	xoris 21, 21, 1023
	orc 20, 19, 20
	xoris 19, 17, 511
	or 21, 19, 21
	or 21, 20, 21
	cntlzw	21, 21
	srwi 18, 25, 25
	srwi 21, 21, 5
	or 21, 18, 21
	addc 24, 21, 24
	addze 22, 22
	stw 24, 4(3)
	srwi 24, 22, 26
	addc 4, 24, 4
	addze 6, 6
	stw 4, 12(3)
	srwi 4, 6, 26
	addc 4, 4, 5
	addze 5, 8
	stw 4, 20(3)
	srwi 4, 5, 26
	clrlwi	5, 5, 6
	addc 4, 4, 7
	stw 5, 16(3)
	addze 5, 10
	stw 4, 28(3)
	srwi 4, 5, 26
	clrlwi	5, 5, 6
	addc 4, 4, 9
	stw 5, 24(3)
	addze 5, 12
	stw 4, 36(3)
	srwi 4, 5, 26
	clrlwi	5, 5, 6
	addc 4, 4, 11
	stw 5, 32(3)
	addze 5, 29
	stw 4, 44(3)
	srwi 4, 5, 26
	clrlwi	5, 5, 6
	addc 4, 4, 0
	stw 5, 40(3)
	addze 5, 27
	stw 4, 52(3)
	srwi 4, 5, 26
	clrlwi	5, 5, 6
	addc 4, 4, 28
	stw 5, 48(3)
	addze 5, 23
	stw 4, 60(3)
	srwi 4, 5, 26
	clrlwi	5, 5, 6
	addc 4, 4, 26
	stw 5, 56(3)
	addze 5, 25
	clrlwi	22, 22, 6
	clrlwi	6, 6, 6
	stw 4, 68(3)
	clrlwi	4, 5, 7
	stw 22, 0(3)
	stw 6, 8(3)
	stw 4, 64(3)
	lwz 29, 68(1)                           # 4-byte Folded Reload
	lwz 28, 64(1)                           # 4-byte Folded Reload
	lwz 27, 60(1)                           # 4-byte Folded Reload
	lwz 26, 56(1)                           # 4-byte Folded Reload
	lwz 25, 52(1)                           # 4-byte Folded Reload
	lwz 24, 48(1)                           # 4-byte Folded Reload
	lwz 23, 44(1)                           # 4-byte Folded Reload
	lwz 22, 40(1)                           # 4-byte Folded Reload
	lwz 21, 36(1)                           # 4-byte Folded Reload
	lwz 20, 32(1)                           # 4-byte Folded Reload
	lwz 19, 28(1)                           # 4-byte Folded Reload
	lwz 18, 24(1)                           # 4-byte Folded Reload
	lwz 17, 20(1)                           # 4-byte Folded Reload
	addi 1, 1, 80
	blr
.Lfunc_end0:
	.size	w1415_probe_norm, .Lfunc_end0-.Lfunc_begin0
                                        # -- End function
	.globl	w1415_probe_nz                  # -- Begin function w1415_probe_nz
	.p2align	2
	.type	w1415_probe_nz,@function
w1415_probe_nz:                         # @w1415_probe_nz
.Lfunc_begin1:
# %bb.0:
	stwu 1, -64(1)
	stw 22, 24(1)                           # 4-byte Folded Spill
	lwz 22, 64(3)
	stw 26, 40(1)                           # 4-byte Folded Spill
	lwz 26, 4(3)
	stw 25, 36(1)                           # 4-byte Folded Spill
	lwz 25, 0(3)
	stw 21, 20(1)                           # 4-byte Folded Spill
	srwi 21, 22, 25
	stw 24, 32(1)                           # 4-byte Folded Spill
	addc 26, 21, 26
	lwz 24, 12(3)
	addze 25, 25
	stw 23, 28(1)                           # 4-byte Folded Spill
	lwz 23, 8(3)
	stw 27, 44(1)                           # 4-byte Folded Spill
	stw 28, 48(1)                           # 4-byte Folded Spill
	stw 29, 52(1)                           # 4-byte Folded Spill
	lwz 28, 20(3)
	lwz 27, 16(3)
	lwz 0, 28(3)
	lwz 29, 24(3)
	lwz 11, 36(3)
	lwz 12, 32(3)
	lwz 9, 44(3)
	lwz 10, 40(3)
	lwz 7, 52(3)
	lwz 8, 48(3)
	lwz 5, 60(3)
	lwz 6, 56(3)
	lwz 4, 68(3)
	clrlwi	3, 22, 7
	srwi 22, 25, 26
	addc 24, 22, 24
	addze 23, 23
	or 22, 24, 26
	and 26, 26, 24
	srwi 24, 23, 26
	addc 28, 24, 28
	addze 27, 27
	or 24, 22, 28
	and 28, 26, 28
	srwi 26, 27, 26
	addc 0, 26, 0
	addze 29, 29
	or 26, 24, 0
	and 0, 28, 0
	srwi 28, 29, 26
	addc 11, 28, 11
	addze 12, 12
	or 28, 26, 11
	and 11, 0, 11
	srwi 0, 12, 26
	addc 9, 0, 9
	addze 10, 10
	or 0, 28, 9
	and 9, 11, 9
	srwi 11, 10, 26
	or 21, 23, 25
	addc 7, 11, 7
	and 25, 25, 23
	or 23, 21, 27
	addze 8, 8
	and 27, 25, 27
	or 25, 23, 29
	or 11, 0, 7
	and 7, 9, 7
	srwi 9, 8, 26
	and 29, 27, 29
	or 27, 25, 12
	addc 5, 9, 5
	and 12, 29, 12
	or 29, 27, 10
	addze 6, 6
	and 10, 12, 10
	or 12, 29, 8
	or 9, 11, 5
	nand 5, 7, 5
	srwi 7, 6, 26
	and 8, 10, 8
	or 10, 12, 6
	addc 4, 7, 4
	clrlwi	7, 10, 6
	addze 3, 3
	nand 6, 8, 6
	or 8, 9, 4
	orc 4, 5, 4
	or 5, 7, 3
	xori 3, 3, 65535
	clrlwi	6, 6, 6
	xoris 3, 3, 511
	or 3, 6, 3
	or 5, 8, 5
	or 3, 4, 3
	cntlzw	5, 5
	cntlzw	3, 3
	or 3, 5, 3
	srwi 3, 3, 5
	lwz 29, 52(1)                           # 4-byte Folded Reload
	lwz 28, 48(1)                           # 4-byte Folded Reload
	lwz 27, 44(1)                           # 4-byte Folded Reload
	lwz 26, 40(1)                           # 4-byte Folded Reload
	lwz 25, 36(1)                           # 4-byte Folded Reload
	lwz 24, 32(1)                           # 4-byte Folded Reload
	lwz 23, 28(1)                           # 4-byte Folded Reload
	lwz 22, 24(1)                           # 4-byte Folded Reload
	lwz 21, 20(1)                           # 4-byte Folded Reload
	addi 1, 1, 64
	blr
.Lfunc_end1:
	.size	w1415_probe_nz, .Lfunc_end1-.Lfunc_begin1
                                        # -- End function
	.ident	"Ubuntu clang version 18.1.3 (1ubuntu1)"
	.section	".note.GNU-stack","",@progbits
	.addrsig
