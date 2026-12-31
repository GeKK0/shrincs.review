	.file	"tu_scalar_mul.c"
	.text
	.globl	ext_scalar_mul                  # -- Begin function ext_scalar_mul
	.p2align	4
	.type	ext_scalar_mul,@function
ext_scalar_mul:                         # @ext_scalar_mul
.Lfunc_begin0:
# %bb.0:
	mflr 0
	stwu 1, -640(1)
	stw 0, 644(1)
	stw 30, 632(1)                          # 4-byte Folded Spill
	addi 30, 1, 416
	stw 20, 592(1)                          # 4-byte Folded Spill
	mr	20, 3
	stw 27, 620(1)                          # 4-byte Folded Spill
	mr	27, 4
	stw 28, 624(1)                          # 4-byte Folded Spill
	mr	28, 5
	li 4, 0
	li 5, 144
	mr	3, 30
	stw 14, 568(1)                          # 4-byte Folded Spill
	stw 15, 572(1)                          # 4-byte Folded Spill
	stw 16, 576(1)                          # 4-byte Folded Spill
	stw 17, 580(1)                          # 4-byte Folded Spill
	stw 18, 584(1)                          # 4-byte Folded Spill
	stw 19, 588(1)                          # 4-byte Folded Spill
	stw 21, 596(1)                          # 4-byte Folded Spill
	stw 22, 600(1)                          # 4-byte Folded Spill
	stw 23, 604(1)                          # 4-byte Folded Spill
	li 23, 0
	stw 24, 608(1)                          # 4-byte Folded Spill
	stw 25, 612(1)                          # 4-byte Folded Spill
	stw 26, 616(1)                          # 4-byte Folded Spill
	stw 29, 628(1)                          # 4-byte Folded Spill
	stw 31, 636(1)                          # 4-byte Folded Spill
	bl memset
	li 4, 18
	li 6, 9
	li 8, 9
	mr	3, 30
	mr	5, 27
	mr	7, 28
	stw 30, 108(1)                          # 4-byte Folded Spill
	bl p521_mul_acc
	addi 3, 1, 304
	li 4, 0
	li 5, 40
	bl memset
	addi 26, 1, 232
	li 5, 64
	mr	4, 30
	mr	3, 26
	bl memcpy
	lwz 9, 484(1)
	lwz 5, 480(1)
	lwz 8, 500(1)
	lwz 6, 492(1)
	lwz 10, 544(1)
	clrlwi	0, 9, 23
	rotlwi	9, 9, 23
	lwz 4, 496(1)
	rotlwi	28, 5, 23
	lwz 3, 488(1)
	rlwimi 9, 5, 23, 0, 8
	lwz 11, 508(1)
	srwi 27, 10, 9
	stw 0, 300(1)
	rotlwi	0, 6, 23
	lwz 5, 520(1)
	lwz 7, 504(1)
	rlwimi 28, 6, 23, 0, 8
	stw 9, 348(1)
	rotlwi	9, 8, 23
	rlwimi 0, 3, 23, 0, 8
	stw 27, 408(1)
	rotlwi	27, 3, 23
	lwz 12, 512(1)
	rlwimi 9, 4, 23, 0, 8
	rotlwi	4, 4, 23
	lwz 30, 516(1)
	rlwimi 27, 8, 23, 0, 8
	lwz 8, 532(1)
	rlwimi 4, 11, 23, 0, 8
	stw 0, 356(1)
	rotlwi	0, 11, 23
	lwz 6, 524(1)
	lwz 3, 528(1)
	stw 28, 344(1)
	rotlwi	28, 7, 23
	stw 4, 360(1)
	rotlwi	4, 5, 23
	rlwimi 0, 7, 23, 0, 8
	lwz 7, 540(1)
	stw 9, 364(1)
	rotlwi	9, 12, 23
	rlwimi 4, 8, 23, 0, 8
	rotlwi	8, 8, 23
	lwz 11, 536(1)
	rlwimi 28, 30, 23, 0, 8
	rotlwi	30, 30, 23
	rlwimi 9, 6, 23, 0, 8
	rotlwi	6, 6, 23
	stw 0, 372(1)
	rotlwi	0, 3, 23
	rlwimi 8, 3, 23, 0, 8
	rotlwi	3, 7, 23
	rlwimi 30, 12, 23, 0, 8
	lwz 12, 548(1)
	rlwimi 6, 5, 23, 0, 8
	rotlwi	5, 11, 23
	rlwimi 0, 7, 23, 0, 8
	rlwimi 3, 11, 23, 0, 8
	stw 4, 384(1)
	stw 8, 396(1)
	li 4, 14
	stw 6, 388(1)
	li 8, 5
	rotlwi	6, 12, 23
	rlwimi 5, 12, 23, 0, 8
	stw 3, 404(1)
	lis 3, p521_sc_nc@ha
	stw 27, 352(1)
	rlwimi 6, 10, 23, 0, 8
	stw 28, 368(1)
	la 24, p521_sc_nc@l(3)
	stw 5, 400(1)
	addi 5, 1, 344
	mr	3, 26
	stw 30, 380(1)
	stw 6, 412(1)
	li 6, 9
	mr	7, 24
	stw 9, 376(1)
	stw 23, 296(1)
	stw 0, 392(1)
	stw 5, 104(1)                           # 4-byte Folded Spill
	stw 26, 100(1)                          # 4-byte Folded Spill
	bl p521_mul_acc
	addi 27, 1, 112
	li 5, 64
	mr	4, 26
	stw 23, 188(1)
	stw 23, 184(1)
	mr	3, 27
	stw 27, 96(1)                           # 4-byte Folded Spill
	bl memcpy
	lwz 3, 296(1)
	lwz 4, 300(1)
	lwz 6, 308(1)
	lwz 5, 304(1)
	lwz 9, 328(1)
	rotlwi	30, 3, 23
	lwz 7, 312(1)
	rotlwi	12, 4, 23
	lwz 8, 316(1)
	lwz 10, 320(1)
	clrlwi	4, 4, 23
	rlwimi 30, 6, 23, 0, 8
	rotlwi	6, 6, 23
	lwz 11, 324(1)
	rlwimi 12, 3, 23, 0, 8
	lwz 0, 332(1)
	srwi 3, 9, 9
	rlwimi 6, 5, 23, 0, 8
	rotlwi	28, 5, 23
	stw 4, 180(1)
	rotlwi	4, 7, 23
	rotlwi	5, 10, 23
	stw 12, 196(1)
	rlwimi 28, 8, 23, 0, 8
	rotlwi	8, 8, 23
	stw 3, 224(1)
	rotlwi	3, 11, 23
	stw 6, 204(1)
	rotlwi	6, 0, 23
	rlwimi 8, 7, 23, 0, 8
	rlwimi 4, 11, 23, 0, 8
	rlwimi 3, 10, 23, 0, 8
	rlwimi 5, 0, 23, 0, 8
	rlwimi 6, 9, 23, 0, 8
	mr	7, 24
	stw 30, 192(1)
	stw 8, 212(1)
	li 8, 5
	stw 4, 208(1)
	li 4, 10
	stw 3, 220(1)
	mr	3, 27
	stw 5, 216(1)
	addi 5, 1, 192
	stw 6, 228(1)
	li 6, 5
	stw 28, 200(1)
	stw 23, 176(1)
	stw 5, 92(1)                            # 4-byte Folded Spill
	bl p521_mul_acc
	lis 3, -28360
	lwz 22, 116(1)
	lis 4, 17552
	lwz 5, 112(1)
	li 16, 1
	stw 5, 88(1)                            # 4-byte Folded Spill
	ori 3, 3, 25609
	lwz 6, 120(1)
	ori 4, 4, 18658
	lwz 29, 132(1)
	stw 6, 84(1)                            # 4-byte Folded Spill
	cmplw	22, 3
	lwz 18, 148(1)
	addc 0, 5, 4
	lwz 5, 124(1)
	lis 4, -15286
	stw 5, 48(1)                            # 4-byte Folded Spill
	lwz 17, 156(1)
	isellt	3, 16, 23
	stw 29, 20(1)                           # 4-byte Folded Spill
	addme 12, 23
	ori 4, 4, 13896
	stw 17, 12(1)                           # 4-byte Folded Spill
	subc	3, 0, 3
	subfe 3, 23, 12
	addc 26, 6, 4
	lis 4, -32717
	lwz 6, 136(1)
	srwi 3, 3, 31
	stw 6, 76(1)                            # 4-byte Folded Spill
	ori 4, 4, 65208
	addme 30, 23
	ori 3, 3, 18350
	oris 3, 3, 35228
	cmplw	5, 3
	lwz 5, 128(1)
	stw 5, 80(1)                            # 4-byte Folded Spill
	isellt	3, 16, 23
	subc	3, 26, 3
	subfe 3, 23, 30
	addc 24, 5, 4
	lwz 5, 140(1)
	lis 4, -20871
	stw 5, 52(1)                            # 4-byte Folded Spill
	srwi 3, 3, 31
	addme 27, 23
	ori 4, 4, 30845
	ori 3, 3, 42448
	oris 3, 3, 63241
	cmplw	29, 3
	isellt	3, 16, 23
	subc	3, 24, 3
	subfe 3, 23, 27
	addc 7, 6, 4
	srwi 3, 3, 31
	addme 25, 23
	addi 3, 3, -27029
	addis 3, 3, -16592
	cmplw	5, 3
	lwz 5, 164(1)
	stw 5, 32(1)                            # 4-byte Folded Spill
	isellt	3, 16, 23
	subc	3, 7, 3
	subfe 3, 23, 25
	srwi 3, 3, 31
	addic 3, 3, -1
	addze 4, 23
	addic 3, 3, -5
	cmplw 5, 18, 3
	lwz 3, 144(1)
	addme. 4, 4
	stw 3, 72(1)                            # 4-byte Folded Spill
	cmplwi 1, 4, 0
	addic 10, 3, 1
	crnor 21, 2, 6
	crand 20, 6, 20
	addme 9, 23
	crnor 20, 20, 21
	isel 3, 0, 16, 20
	subc	3, 10, 3
	subfe 3, 23, 9
	srwi 3, 3, 31
	addic 3, 3, -1
	cmplw 5, 17, 3
	lwz 3, 152(1)
	addze. 4, 23
	stw 3, 68(1)                            # 4-byte Folded Spill
	cmplwi 1, 4, 0
	addic 19, 3, 1
	crnor 21, 2, 6
	crand 20, 6, 20
	addme 6, 23
	crnor 20, 20, 21
	isel 3, 0, 16, 20
	subc	3, 19, 3
	subfe 3, 23, 6
	srwi 3, 3, 31
	addic 3, 3, -1
	cmplw 5, 5, 3
	lwz 3, 160(1)
	addze. 4, 23
	stw 3, 64(1)                            # 4-byte Folded Spill
	cmplwi 1, 4, 0
	addic 28, 3, 1
	lwz 3, 172(1)
	crnor 21, 2, 6
	crand 20, 6, 20
	addme 11, 23
	crnor 20, 20, 21
	isel 5, 0, 16, 20
	subc	5, 28, 5
	subfe 5, 23, 11
	srwi 5, 5, 31
	addic 5, 5, -1
	cmplw 5, 3, 5
	addze. 8, 23
	cmplwi 1, 8, 0
	mr	8, 3
	lwz 3, 168(1)
	stw 3, 60(1)                            # 4-byte Folded Spill
	crnor 21, 2, 6
	crand 20, 6, 20
	addic 4, 3, 1
	crnor 20, 20, 21
	addme 3, 23
	stw 4, 36(1)                            # 4-byte Folded Spill
	isel 21, 0, 16, 20
	subc	21, 4, 21
	stw 3, 40(1)                            # 4-byte Folded Spill
	subfe 21, 23, 3
	lwz 3, 180(1)
	stw 3, 44(1)                            # 4-byte Folded Spill
	srwi 21, 21, 31
	addi 21, 21, 511
	cmplw	3, 21
	lwz 3, 176(1)
	stw 3, 56(1)                            # 4-byte Folded Spill
	isellt	21, 16, 23
	subc	21, 3, 21
	lis 3, 28359
	ori 3, 3, 39927
	subfze 21, 23
	not	21, 21
	srwi 21, 21, 31
	stw 21, 564(1)
	lwz 21, 564(1)
	lwz 5, 48(1)                            # 4-byte Folded Reload
	srawi 14, 21, 31
	subfic 15, 21, 0
	subfze 16, 14
	addic 31, 21, -1
	mr	21, 22
	addme 14, 14
	addc 3, 22, 3
	stw 3, 24(1)                            # 4-byte Folded Spill
	addme 3, 23
	srawi 3, 3, 31
	addc 4, 3, 0
	adde 3, 3, 12
	lis 12, 30307
	stw 4, 28(1)                            # 4-byte Folded Spill
	lwz 4, 52(1)                            # 4-byte Folded Reload
	srawi 3, 3, 31
	ori 12, 12, 47186
	addc 0, 5, 3
	addze 3, 3
	addc 22, 0, 12
	lis 12, 2294
	ori 12, 12, 23088
	and 22, 22, 15
	addme 3, 3
	srawi 3, 3, 31
	addc 0, 3, 26
	and 0, 0, 16
	adde 3, 3, 30
	srawi 3, 3, 31
	addc 30, 29, 3
	addze 3, 3
	addc 23, 30, 12
	lis 30, 16592
	ori 30, 30, 27029
	and 23, 23, 15
	addme 3, 3
	srawi 3, 3, 31
	addc 12, 3, 24
	and 12, 12, 16
	adde 3, 3, 27
	srawi 3, 3, 31
	addc 27, 4, 3
	addze 3, 3
	addc 30, 27, 30
	and 30, 30, 15
	addme 3, 3
	srawi 3, 3, 31
	addc 26, 3, 7
	mr	7, 18
	adde 3, 3, 25
	and 25, 31, 21
	srawi 3, 3, 31
	addc 27, 18, 3
	addze 3, 3
	addic 27, 27, 1
	addme 3, 3
	addic 27, 27, 5
	and 27, 27, 15
	addze 3, 3
	srawi 3, 3, 31
	addc 10, 3, 10
	and 10, 10, 16
	adde 3, 3, 9
	srawi 3, 3, 31
	addc 9, 17, 3
	addze 3, 3
	addic 9, 9, 1
	and 9, 9, 15
	addme 3, 3
	srawi 3, 3, 31
	addc 29, 3, 19
	adde 3, 3, 6
	stw 29, 16(1)                           # 4-byte Folded Spill
	lwz 29, 32(1)                           # 4-byte Folded Reload
	srawi 3, 3, 31
	addc 6, 29, 3
	addze 3, 3
	addic 17, 6, 1
	addme 3, 3
	srawi 3, 3, 31
	addc 6, 3, 28
	lwz 28, 24(1)                           # 4-byte Folded Reload
	adde 3, 3, 11
	and 24, 28, 15
	and 28, 26, 16
	srawi 3, 3, 31
	addc 11, 8, 3
	addze 21, 3
	lwz 3, 88(1)                            # 4-byte Folded Reload
	addic 18, 11, 1
	or 11, 25, 24
	and 25, 14, 3
	lwz 3, 28(1)                            # 4-byte Folded Reload
	addme 21, 21
	stw 11, 4(20)
	srawi 11, 21, 31
	and 24, 3, 16
	and 3, 31, 5
	lwz 5, 84(1)                            # 4-byte Folded Reload
	or 25, 25, 24
	or 3, 3, 22
	and 19, 14, 5
	lwz 5, 20(1)                            # 4-byte Folded Reload
	stw 25, 0(20)
	stw 3, 12(20)
	or 0, 19, 0
	and 24, 31, 5
	lwz 5, 36(1)                            # 4-byte Folded Reload
	stw 0, 8(20)
	and 0, 31, 4
	or 3, 23, 24
	lwz 4, 72(1)                            # 4-byte Folded Reload
	lwz 24, 44(1)                           # 4-byte Folded Reload
	addc 22, 11, 5
	lwz 5, 80(1)                            # 4-byte Folded Reload
	or 0, 30, 0
	and 30, 31, 7
	stw 3, 20(20)
	lwz 3, 76(1)                            # 4-byte Folded Reload
	and 26, 14, 4
	lwz 4, 12(1)                            # 4-byte Folded Reload
	and 25, 14, 5
	lwz 5, 40(1)                            # 4-byte Folded Reload
	stw 0, 28(20)
	or 10, 10, 26
	and 3, 14, 3
	or 12, 12, 25
	and 0, 31, 4
	lwz 4, 68(1)                            # 4-byte Folded Reload
	adde 11, 11, 5
	stw 10, 32(20)
	or 3, 28, 3
	and 5, 6, 16
	stw 12, 16(20)
	or 12, 27, 30
	srawi 11, 11, 31
	and 6, 17, 15
	and 10, 14, 4
	lwz 4, 16(1)                            # 4-byte Folded Reload
	stw 3, 24(20)
	or 9, 9, 0
	addc 25, 24, 11
	stw 12, 36(20)
	and 12, 31, 29
	and 30, 31, 8
	lwz 8, 60(1)                            # 4-byte Folded Reload
	and 7, 4, 16
	lwz 4, 64(1)                            # 4-byte Folded Reload
	addze 11, 11
	or 6, 6, 12
	addic 3, 25, -511
	lwz 12, 56(1)                           # 4-byte Folded Reload
	stw 9, 44(20)
	or 7, 7, 10
	and 10, 14, 8
	and 8, 22, 16
	and 0, 14, 4
	and 4, 18, 15
	addme 11, 11
	and 3, 3, 15
	stw 7, 40(20)
	or 7, 8, 10
	or 5, 5, 0
	or 4, 4, 30
	srawi 11, 11, 31
	lwz 30, 108(1)                          # 4-byte Folded Reload
	stw 6, 52(20)
	stw 7, 56(20)
	add 9, 11, 12
	and 11, 31, 24
	and 12, 14, 12
	stw 5, 48(20)
	stw 4, 60(20)
	li 4, 0
	and 9, 9, 16
	or 3, 3, 11
	or 5, 9, 12
	stw 3, 68(20)
	mr	3, 30
	stw 5, 64(20)
	li 5, 144
	bl memset
	#APP
	#NO_APP
	li 4, 0
	li 5, 72
	lwz 30, 104(1)                          # 4-byte Folded Reload
	mr	3, 30
	bl memset
	#APP
	#NO_APP
	li 4, 0
	li 5, 112
	lwz 30, 100(1)                          # 4-byte Folded Reload
	mr	3, 30
	bl memset
	#APP
	#NO_APP
	li 4, 0
	li 5, 40
	lwz 30, 92(1)                           # 4-byte Folded Reload
	mr	3, 30
	bl memset
	#APP
	#NO_APP
	li 4, 0
	li 5, 80
	lwz 30, 96(1)                           # 4-byte Folded Reload
	mr	3, 30
	bl memset
	#APP
	#NO_APP
	lwz 31, 636(1)                          # 4-byte Folded Reload
	lwz 30, 632(1)                          # 4-byte Folded Reload
	lwz 29, 628(1)                          # 4-byte Folded Reload
	lwz 28, 624(1)                          # 4-byte Folded Reload
	lwz 27, 620(1)                          # 4-byte Folded Reload
	lwz 26, 616(1)                          # 4-byte Folded Reload
	lwz 25, 612(1)                          # 4-byte Folded Reload
	lwz 24, 608(1)                          # 4-byte Folded Reload
	lwz 23, 604(1)                          # 4-byte Folded Reload
	lwz 22, 600(1)                          # 4-byte Folded Reload
	lwz 21, 596(1)                          # 4-byte Folded Reload
	lwz 20, 592(1)                          # 4-byte Folded Reload
	lwz 19, 588(1)                          # 4-byte Folded Reload
	lwz 18, 584(1)                          # 4-byte Folded Reload
	lwz 17, 580(1)                          # 4-byte Folded Reload
	lwz 16, 576(1)                          # 4-byte Folded Reload
	lwz 15, 572(1)                          # 4-byte Folded Reload
	lwz 14, 568(1)                          # 4-byte Folded Reload
	lwz 0, 644(1)
	addi 1, 1, 640
	mtlr 0
	blr
.Lfunc_end0:
	.size	ext_scalar_mul, .Lfunc_end0-.Lfunc_begin0
                                        # -- End function
	.p2align	4                               # -- Begin function p521_mul_acc
	.type	p521_mul_acc,@function
p521_mul_acc:                           # @p521_mul_acc
.Lfunc_begin1:
# %bb.0:
	stwu 1, -80(1)
	slwi 11, 8, 3
	stw 29, 68(1)                           # 4-byte Folded Spill
	stw 30, 72(1)                           # 4-byte Folded Spill
	li 9, -1
	li 10, 0
	addi 7, 7, -8
	addi 11, 11, -8
	sub	12, 4, 8
	li 30, 0
	mr	29, 3
	stw 14, 8(1)                            # 4-byte Folded Spill
	stw 15, 12(1)                           # 4-byte Folded Spill
	stw 16, 16(1)                           # 4-byte Folded Spill
	stw 17, 20(1)                           # 4-byte Folded Spill
	stw 18, 24(1)                           # 4-byte Folded Spill
	stw 19, 28(1)                           # 4-byte Folded Spill
	stw 20, 32(1)                           # 4-byte Folded Spill
	stw 21, 36(1)                           # 4-byte Folded Spill
	stw 22, 40(1)                           # 4-byte Folded Spill
	stw 23, 44(1)                           # 4-byte Folded Spill
	stw 24, 48(1)                           # 4-byte Folded Spill
	stw 25, 52(1)                           # 4-byte Folded Spill
	stw 26, 56(1)                           # 4-byte Folded Spill
	stw 27, 60(1)                           # 4-byte Folded Spill
	stw 28, 64(1)                           # 4-byte Folded Spill
	b .LBB1_2
	.p2align	4
.LBB1_1:                                #   in Loop: Header=BB1_2 Depth=1
	addi 30, 30, 1
	addi 29, 29, 8
	cmplw	30, 6
	beq	0, .LBB1_7
.LBB1_2:                                # =>This Loop Header: Depth=1
                                        #     Child Loop BB1_3 Depth 2
                                        #     Child Loop BB1_6 Depth 2
	slwi 0, 30, 3
	sub	27, 12, 30
	mr	23, 7
	mtctr 8
	add 26, 0, 3
	add 25, 5, 0
	li 0, 0
	add 28, 26, 11
	addi 24, 26, -8
	li 26, 0
	.p2align	4
.LBB1_3:                                #   Parent Loop BB1_2 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	lwzu 21, 8(23)
	lwz 22, 4(25)
	and 26, 26, 9
	lwz 17, 0(25)
	lwz 20, 4(23)
	and 22, 22, 9
	mullw 14, 21, 17
	mullw 18, 21, 22
	and 20, 20, 9
	mulhwu 16, 20, 22
	and 18, 18, 9
	mulhwu 19, 21, 22
	addc 18, 16, 18
	mulhwu 21, 21, 17
	addze 16, 10
	addc 19, 19, 14
	mulhwu 15, 20, 17
	lwzu 14, 8(24)
	addze 21, 21
	mullw 17, 20, 17
	addc 19, 19, 15
	mullw 22, 20, 22
	and 17, 17, 9
	addze 21, 21
	addc 18, 18, 17
	lwz 17, 4(24)
	and 22, 22, 9
	and 20, 18, 9
	adde 19, 19, 16
	and 17, 17, 9
	addze 21, 21
	addc 26, 17, 26
	addze 17, 10
	addc 0, 14, 0
	addze 18, 10
	addc 0, 0, 20
	addze 20, 18
	addc 22, 26, 22
	and 22, 22, 9
	adde 18, 0, 17
	stw 22, 4(24)
	adde 26, 19, 20
	stw 18, 0(24)
	addze 0, 21
	bdnz .LBB1_3
# %bb.4:                                #   in Loop: Header=BB1_2 Depth=1
	add 25, 30, 8
	cmplw	25, 4
	bge 0, .LBB1_1
# %bb.5:                                #   in Loop: Header=BB1_2 Depth=1
	mtctr 27
	.p2align	4
.LBB1_6:                                #   Parent Loop BB1_2 Depth=1
                                        # =>  This Inner Loop Header: Depth=2
	lwzu 27, 8(28)
	and 26, 26, 9
	lwz 25, 4(28)
	and 25, 25, 9
	addc 26, 25, 26
	and 25, 26, 9
	adde 27, 27, 0
	li 0, 0
	stw 25, 4(28)
	addze 26, 0
	stw 27, 0(28)
	bdnz .LBB1_6
	b .LBB1_1
.LBB1_7:
	lwz 30, 72(1)                           # 4-byte Folded Reload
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
	lwz 16, 16(1)                           # 4-byte Folded Reload
	lwz 15, 12(1)                           # 4-byte Folded Reload
	lwz 14, 8(1)                            # 4-byte Folded Reload
	addi 1, 1, 80
	blr
.Lfunc_end1:
	.size	p521_mul_acc, .Lfunc_end1-.Lfunc_begin1
                                        # -- End function
	.type	p521_sc_nc,@object              # @p521_sc_nc
	.section	.rodata,"a",@progbits
	.p2align	3, 0x0
p521_sc_nc:
	.long	1150306529                      # 0x449048e16ec79bf7
	.long	1858575351
	.long	3293197895                      # 0xc44a36477663b851
	.long	1986246737
	.long	2150891191                      # 0x8033feb708f65a2f
	.long	150362671
	.long	2927196284                      # 0xae79787c40d06994
	.long	1087400340
	.long	0                               # 0x5
	.long	5
	.size	p521_sc_nc, 40

	.ident	"Ubuntu clang version 21.1.8 (6ubuntu1)"
	.section	".note.GNU-stack","",@progbits
	.addrsig
	.addrsig_sym p521_sc_nc
