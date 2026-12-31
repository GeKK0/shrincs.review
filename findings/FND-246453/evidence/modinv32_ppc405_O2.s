	.section	.got2,"aw",@progbits
.Ltmp0:
.LTOC = .Ltmp0+32768
	.text
	.file	"tu_modinv32_ppc405.c"
	.globl	ct_loop                         # -- Begin function ct_loop
	.p2align	2
	.type	ct_loop,@function
ct_loop:                                # @ct_loop
.Lfunc_begin0:
	.cfi_startproc
# %bb.0:
	mflr 0
	stwu 1, -416(1)
	stw 0, 420(1)
	.cfi_def_cfa_offset 416
	.cfi_offset lr, 4
	.cfi_offset r14, -72
	.cfi_offset r15, -68
	.cfi_offset r16, -64
	.cfi_offset r17, -60
	.cfi_offset r18, -56
	.cfi_offset r19, -52
	.cfi_offset r20, -48
	.cfi_offset r21, -44
	.cfi_offset r22, -40
	.cfi_offset r23, -36
	.cfi_offset r24, -32
	.cfi_offset r25, -28
	.cfi_offset r26, -24
	.cfi_offset r27, -20
	.cfi_offset r28, -16
	.cfi_offset r29, -12
	.cfi_offset r31, -4
	stw 28, 400(1)                          # 4-byte Folded Spill
	mr	28, 4
	stw 29, 404(1)                          # 4-byte Folded Spill
	mr	29, 3
	stw 5, 8(1)                             # 4-byte Folded Spill
	addi 3, 1, 264
	li 4, 0
	li 5, 72
	stw 14, 344(1)                          # 4-byte Folded Spill
	stw 15, 348(1)                          # 4-byte Folded Spill
	stw 16, 352(1)                          # 4-byte Folded Spill
	stw 17, 356(1)                          # 4-byte Folded Spill
	stw 18, 360(1)                          # 4-byte Folded Spill
	stw 19, 364(1)                          # 4-byte Folded Spill
	stw 20, 368(1)                          # 4-byte Folded Spill
	stw 21, 372(1)                          # 4-byte Folded Spill
	stw 22, 376(1)                          # 4-byte Folded Spill
	stw 23, 380(1)                          # 4-byte Folded Spill
	li 23, 0
	stw 24, 384(1)                          # 4-byte Folded Spill
	stw 25, 388(1)                          # 4-byte Folded Spill
	stw 26, 392(1)                          # 4-byte Folded Spill
	stw 27, 396(1)                          # 4-byte Folded Spill
	stw 31, 412(1)                          # 4-byte Folded Spill
	stw 3, 28(1)                            # 4-byte Folded Spill
	bl memset@PLT
	addi 3, 1, 196
	li 4, 0
	li 5, 68
	bl memset@PLT
	li 3, 1
	stw 3, 192(1)
	addi 3, 1, 120
	mr	4, 28
	li 5, 72
	stw 28, 32(1)                           # 4-byte Folded Spill
	stw 3, 24(1)                            # 4-byte Folded Spill
	bl memcpy@PLT
	addi 3, 1, 48
	mr	4, 29
	li 5, 72
	stw 29, 12(1)                           # 4-byte Folded Spill
	stw 3, 20(1)                            # 4-byte Folded Spill
	bl memcpy@PLT
	addi 3, 1, 192
	li 4, -1
	li 25, 17
	stw 3, 16(1)                            # 4-byte Folded Spill
	li 12, 0
	li 3, 0
.LBB0_1:                                # =>This Loop Header: Depth=1
                                        #     Child Loop BB0_2 Depth 2
                                        #     Child Loop BB0_4 Depth 2
                                        #     Child Loop BB0_6 Depth 2
	lwz 21, 120(1)
	li 8, 1
	lwz 20, 48(1)
	li 9, 0
	stw 3, 44(1)                            # 4-byte Folded Spill
	li 3, 30
	li 10, 0
	li 11, 1
	mtctr 3
	stw 20, 40(1)                           # 4-byte Folded Spill
	stw 21, 36(1)                           # 4-byte Folded Spill
.LBB0_2:                                #   Parent Loop BB0_1 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	srawi 19, 4, 31
	stw 19, 340(1)
	clrlwi	18, 20, 31
	lwz 19, 340(1)
	stw 18, 336(1)
	lwz 18, 336(1)
	xor 17, 19, 21
	xor 16, 19, 8
	xor 15, 19, 9
	neg 18, 18
	sub	17, 17, 19
	sub	16, 16, 19
	sub	15, 15, 19
	and 17, 17, 18
	and 16, 16, 18
	and 15, 15, 18
	and 19, 19, 18
	add 20, 17, 20
	add 10, 16, 10
	add 11, 15, 11
	xor 4, 19, 4
	and 18, 20, 19
	and 17, 10, 19
	and 19, 11, 19
	add 8, 17, 8
	add 9, 19, 9
	addi 4, 4, -1
	srwi 20, 20, 1
	add 21, 18, 21
	slwi 8, 8, 1
	slwi 9, 9, 1
	bdnz .LBB0_2
# %bb.3:                                #   in Loop: Header=BB0_1 Depth=1
	lwz 21, 264(1)
	srawi 12, 12, 31
	lwz 18, 192(1)
	srawi 23, 23, 31
	lwz 3, 32(1)                            # 4-byte Folded Reload
	mullw 19, 21, 8
	lwz 31, 72(3)
	mullw 16, 18, 9
	addc 19, 16, 19
	lwz 28, 0(3)
	mulhw 20, 21, 8
	mulhw 17, 18, 9
	adde 17, 17, 20
	and 20, 12, 8
	and 12, 12, 10
	mulhw 15, 21, 10
	mullw 21, 21, 10
	mulhw 14, 18, 11
	mullw 18, 18, 11
	addc 18, 18, 21
	and 21, 23, 9
	add 21, 21, 20
	and 23, 23, 11
	mullw 16, 31, 19
	add 20, 16, 21
	clrlwi	20, 20, 2
	add 12, 23, 12
	sub	21, 21, 20
	mullw 31, 31, 18
	add 23, 31, 12
	clrlwi	23, 23, 2
	adde 14, 14, 15
	sub	20, 12, 23
	mullw 29, 21, 28
	lwz 15, 28(1)                           # 4-byte Folded Reload
	addc 12, 29, 19
	lwz 19, 16(1)                           # 4-byte Folded Reload
	rotlwi	12, 12, 2
	mulhw 16, 21, 28
	adde 29, 16, 17
	rlwimi 12, 29, 2, 0, 29
	mr	17, 19
	mr	16, 15
	mulhw 23, 20, 28
	mtctr 25
	mullw 28, 20, 28
	addc 28, 28, 18
	adde 18, 23, 14
	rotlwi	23, 28, 2
	srawi 31, 29, 30
	rlwimi 23, 18, 2, 0, 29
	srawi 14, 18, 30
	mr	18, 3
.LBB0_4:                                #   Parent Loop BB0_1 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	lwzu 29, 4(16)
	lwzu 26, 4(17)
	mullw 3, 29, 8
	lwzu 6, 4(18)
	addc 3, 3, 12
	mulhw 28, 29, 8
	adde 12, 28, 31
	mullw 25, 26, 9
	addc 3, 3, 25
	mulhw 5, 26, 9
	adde 5, 12, 5
	mullw 27, 6, 21
	addc 3, 3, 27
	clrlwi	28, 3, 2
	rotlwi	12, 3, 2
	stw 28, 0(15)
	mulhw 24, 6, 21
	adde 5, 5, 24
	rlwimi 12, 5, 2, 0, 29
	mr	15, 16
	mulhw 7, 29, 10
	mullw 29, 29, 10
	addc 3, 29, 23
	adde 7, 7, 14
	mulhw 0, 26, 11
	mullw 26, 26, 11
	addc 3, 3, 26
	adde 7, 7, 0
	mulhw 22, 6, 20
	mullw 6, 6, 20
	addc 3, 3, 6
	adde 6, 7, 22
	clrlwi	7, 3, 2
	rotlwi	23, 3, 2
	stw 7, 0(19)
	rlwimi 23, 6, 2, 0, 29
	srawi 14, 6, 30
	srawi 31, 5, 30
	mr	19, 17
	bdnz .LBB0_4
# %bb.5:                                #   in Loop: Header=BB0_1 Depth=1
	lwz 29, 36(1)                           # 4-byte Folded Reload
	li 25, 17
	lwz 27, 40(1)                           # 4-byte Folded Reload
	mullw 5, 8, 29
	lwz 19, 24(1)                           # 4-byte Folded Reload
	lwz 22, 20(1)                           # 4-byte Folded Reload
	mullw 7, 9, 27
	addc 5, 7, 5
	rotlwi	17, 5, 2
	stw 12, 332(1)
	mr	21, 22
	mulhw 3, 8, 29
	stw 23, 260(1)
	mr	20, 19
	mtctr 25
	mulhw 6, 9, 27
	adde 3, 6, 3
	rlwimi 17, 3, 2, 0, 29
	mulhw 0, 10, 29
	mullw 29, 10, 29
	mulhw 28, 11, 27
	mullw 27, 11, 27
	addc 5, 27, 29
	adde 6, 28, 0
	rotlwi	0, 5, 2
	srawi 16, 3, 30
	rlwimi 0, 6, 2, 0, 29
	srawi 18, 6, 30
.LBB0_6:                                #   Parent Loop BB0_1 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	lwzu 3, 4(20)
	lwzu 7, 4(21)
	mullw 6, 3, 8
	addc 6, 6, 17
	mulhw 5, 3, 8
	adde 5, 5, 16
	mullw 28, 7, 9
	addc 6, 6, 28
	rotlwi	17, 6, 2
	mulhw 29, 7, 9
	adde 5, 5, 29
	clrlwi	29, 6, 2
	stw 29, 0(19)
	rlwimi 17, 5, 2, 0, 29
	mulhw 27, 3, 10
	mr	19, 20
	mullw 3, 3, 10
	addc 3, 3, 0
	adde 6, 27, 18
	mulhw 26, 7, 11
	mullw 7, 7, 11
	addc 3, 3, 7
	adde 6, 6, 26
	clrlwi	7, 3, 2
	rotlwi	0, 3, 2
	stw 7, 0(22)
	rlwimi 0, 6, 2, 0, 29
	srawi 18, 6, 30
	srawi 16, 5, 30
	mr	22, 21
	bdnz .LBB0_6
# %bb.7:                                #   in Loop: Header=BB0_1 Depth=1
	lwz 3, 44(1)                            # 4-byte Folded Reload
	stw 17, 188(1)
	addi 3, 3, 1
	cmplwi	3, 43
	stw 0, 116(1)
	bne	0, .LBB0_1
# %bb.8:
	lwz 3, 8(1)                             # 4-byte Folded Reload
	addi 4, 1, 264
	li 5, 72
	bl memcpy@PLT
	lwz 3, 12(1)                            # 4-byte Folded Reload
	addi 4, 1, 120
	li 5, 72
	bl memcpy@PLT
	lwz 31, 412(1)                          # 4-byte Folded Reload
	lwz 29, 404(1)                          # 4-byte Folded Reload
	lwz 28, 400(1)                          # 4-byte Folded Reload
	lwz 27, 396(1)                          # 4-byte Folded Reload
	lwz 26, 392(1)                          # 4-byte Folded Reload
	lwz 25, 388(1)                          # 4-byte Folded Reload
	lwz 24, 384(1)                          # 4-byte Folded Reload
	lwz 23, 380(1)                          # 4-byte Folded Reload
	lwz 22, 376(1)                          # 4-byte Folded Reload
	lwz 21, 372(1)                          # 4-byte Folded Reload
	lwz 20, 368(1)                          # 4-byte Folded Reload
	lwz 19, 364(1)                          # 4-byte Folded Reload
	lwz 18, 360(1)                          # 4-byte Folded Reload
	lwz 17, 356(1)                          # 4-byte Folded Reload
	lwz 16, 352(1)                          # 4-byte Folded Reload
	lwz 15, 348(1)                          # 4-byte Folded Reload
	lwz 14, 344(1)                          # 4-byte Folded Reload
	lwz 0, 420(1)
	addi 1, 1, 416
	mtlr 0
	blr
.Lfunc_end0:
	.size	ct_loop, .Lfunc_end0-.Lfunc_begin0
	.cfi_endproc
                                        # -- End function
	.ident	"Ubuntu clang version 21.1.8 (6ubuntu1)"
	.section	".note.GNU-stack","",@progbits
	.addrsig
