	.text
	.file	"sc_clang.c"
	.globl	w_run_wide                      ; -- Begin function w_run_wide
	.p2align	1
	.type	w_run_wide,@function
w_run_wide:                             ; @w_run_wide
; %bb.0:
	push	r4
	push	r5
	push	r6
	push	r7
	push	r8
	push	r9
	push	r10
	sub	#102, r1
	mov	r12, 10(r1)                     ; 2-byte Folded Spill
	clr	r12
	mov	r13, r14
	incd	r14
.LBB0_1:                                ; =>This Inner Loop Header: Depth=1
	mov	r12, r15
	xor	#56, r15
	add	r14, r15
	mov.b	2(r15), r11
	swpb	r11
	mov.b	3(r15), r10
	bis	r11, r10
	mov.b	0(r15), r11
	swpb	r11
	mov.b	1(r15), r9
	bis	r11, r9
	mov.b	7(r15), r11
	mov.b	6(r15), r8
	mov.b	5(r15), r7
	mov.b	4(r15), r15
	mov	r1, r6
	add	#28, r6
	add	r12, r6
	mov	r9, 6(r6)
	mov	r10, 4(r6)
	swpb	r15
	bis	r7, r15
	mov	r15, 2(r6)
	swpb	r8
	bis	r11, r8
	mov	r8, 0(r6)
	add	#8, r12
	cmp	#64, r12
	jne	.LBB0_1
; %bb.2:
	mov.b	1(r13), r12
	mov.b	0(r13), r14
	mov	r14, r13
	swpb	r13
	and	#256, r13
	bis	r12, r13
	mov	r13, 92(r1)
	clr	r15
	clrc
	rrc	r14
	mov	r14, 24(r1)                     ; 2-byte Folded Spill
	clr	98(r1)
	clr	96(r1)
	clr	94(r1)
	clr	r5
	clr	r6
	clr	r7
	clr	r4
	jmp	.LBB0_4
.LBB0_3:                                ;   in Loop: Header=BB0_4 Depth=1
	add	r12, r7
	cmp	r12, r7
	mov	#1, r4
	bic	r2, r4
	mov	26(r1), r15                     ; 2-byte Folded Reload
	add	#8, r15
	cmp	#40, r15
	jeq	.LBB0_20
.LBB0_4:                                ; =>This Inner Loop Header: Depth=1
	mov	r1, r13
	add	#28, r13
	add	r15, r13
	mov	0(r13), r12
	add	r12, r5
	cmp	r12, r5
	mov	#1, r14
	bic	r2, r14
	mov	r13, 22(r1)                     ; 2-byte Folded Spill
	mov	2(r13), r13
	add	r13, r6
	add	r14, r6
	cmp	r13, r6
	mov	r2, r12
	cmp	r13, r6
	jeq	.LBB0_6
; %bb.5:                                ;   in Loop: Header=BB0_4 Depth=1
	mov	#1, r14
	bic	r12, r14
.LBB0_6:                                ;   in Loop: Header=BB0_4 Depth=1
	mov	r14, 20(r1)                     ; 2-byte Folded Spill
	mov	p521_sc_nc(r15), r8
	mov	r15, 26(r1)                     ; 2-byte Folded Spill
	mov	p521_sc_nc+2(r15), r9
	clr	r10
	clr	r11
	mov	24(r1), r12                     ; 2-byte Folded Reload
	clr	r13
	clr	r14
	clr	r15
	call	#__mspabi_mpyll
	mov	r14, 12(r1)                     ; 2-byte Folded Spill
	mov	r15, 14(r1)                     ; 2-byte Folded Spill
	add	r5, r12
	mov	r12, 18(r1)                     ; 2-byte Folded Spill
	cmp	r5, r12
	mov	#1, r5
	bic	r2, r5
	add	r6, r13
	add	r5, r13
	cmp	r6, r13
	mov	r2, r12
	mov	r13, 16(r1)                     ; 2-byte Folded Spill
	cmp	r6, r13
	jeq	.LBB0_8
; %bb.7:                                ;   in Loop: Header=BB0_4 Depth=1
	mov	#1, r5
	bic	r12, r5
.LBB0_8:                                ;   in Loop: Header=BB0_4 Depth=1
	mov	26(r1), r12                     ; 2-byte Folded Reload
	mov	p521_sc_nc+4(r12), r8
	mov	p521_sc_nc+6(r12), r9
	clr	r11
	mov	24(r1), r12                     ; 2-byte Folded Reload
	clr	r13
	clr	r14
	clr	r15
	call	#__mspabi_mpyll
	mov	12(r1), r11                     ; 2-byte Folded Reload
	add	r11, r12
	cmp	r11, r12
	mov	#1, r11
	bic	r2, r11
	mov	14(r1), r9                      ; 2-byte Folded Reload
	add	r9, r13
	add	r11, r13
	cmp	r9, r13
	mov	r2, r10
	cmp	r9, r13
	mov	22(r1), r6                      ; 2-byte Folded Reload
	jeq	.LBB0_10
; %bb.9:                                ;   in Loop: Header=BB0_4 Depth=1
	mov	#1, r11
	bic	r10, r11
.LBB0_10:                               ;   in Loop: Header=BB0_4 Depth=1
	mov	4(r6), r10
	add	r10, r7
	cmp	r10, r7
	mov	#1, r10
	bic	r2, r10
	mov	6(r6), r8
	add	r8, r4
	add	r10, r4
	cmp	r8, r4
	mov	r2, r9
	cmp	r8, r4
	jeq	.LBB0_12
; %bb.11:                               ;   in Loop: Header=BB0_4 Depth=1
	mov	#1, r10
	bic	r9, r10
.LBB0_12:                               ;   in Loop: Header=BB0_4 Depth=1
	add	r7, r12
	cmp	r7, r12
	mov	r2, r8
	add	r4, r13
	mov	#1, r9
	bic	r8, r9
	add	r9, r13
	cmp	r4, r13
	mov	r2, r8
	cmp	r4, r13
	jeq	.LBB0_14
; %bb.13:                               ;   in Loop: Header=BB0_4 Depth=1
	mov	#1, r9
	bic	r8, r9
.LBB0_14:                               ;   in Loop: Header=BB0_4 Depth=1
	mov	20(r1), r8                      ; 2-byte Folded Reload
	add	r8, r5
	cmp	r8, r5
	mov	r2, r8
	add	r12, r5
	mov	r5, r4
	cmp	r12, r5
	mov	r2, r7
	mov	#1, r12
	bic	r8, r12
	add	r13, r12
	mov	#1, r5
	bic	r7, r5
	add	r5, r12
	cmp	r13, r12
	mov	r2, r8
	cmp	r13, r12
	jeq	.LBB0_16
; %bb.15:                               ;   in Loop: Header=BB0_4 Depth=1
	mov	#1, r5
	bic	r8, r5
.LBB0_16:                               ;   in Loop: Header=BB0_4 Depth=1
	mov	18(r1), r13                     ; 2-byte Folded Reload
	mov	r13, 0(r6)
	mov	16(r1), r13                     ; 2-byte Folded Reload
	mov	r13, 2(r6)
	mov	r4, 4(r6)
	mov	r12, 6(r6)
	add	r11, r14
	cmp	r11, r14
	mov	r2, r11
	add	r10, r9
	cmp	r10, r9
	mov	r2, r13
	mov	#1, r12
	bic	r11, r12
	add	r12, r15
	tst	r15
	jeq	.LBB0_18
; %bb.17:                               ;   in Loop: Header=BB0_4 Depth=1
	clr	r12
.LBB0_18:                               ;   in Loop: Header=BB0_4 Depth=1
	add	r9, r5
	cmp	r9, r5
	mov	r2, r11
	add	r14, r5
	cmp	r14, r5
	mov	r2, r14
	mov	#1, r10
	bic	r13, r10
	mov	#1, r6
	bic	r11, r6
	add	r10, r6
	add	r15, r6
	mov	#1, r7
	bic	r14, r7
	add	r7, r6
	cmp	r15, r6
	mov	r2, r13
	cmp	r15, r6
	jeq	.LBB0_3
; %bb.19:                               ;   in Loop: Header=BB0_4 Depth=1
	mov	#1, r7
	bic	r13, r7
	jmp	.LBB0_3
.LBB0_20:
	clr	r15
	mov	#40, r12
	clr	r14
	jmp	.LBB0_22
.LBB0_21:                               ;   in Loop: Header=BB0_22 Depth=1
	mov	r5, 0(r13)
	mov	r6, 2(r13)
	mov	r15, 4(r13)
	mov	r10, 6(r13)
	clr	r6
	add	#8, r12
	cmp	#72, r12
	mov	r11, r5
	clr	r15
	clr	r14
	jeq	.LBB0_26
.LBB0_22:                               ; =>This Inner Loop Header: Depth=1
	mov	r1, r13
	add	#28, r13
	add	r12, r13
	mov	0(r13), r11
	add	r11, r5
	cmp	r11, r5
	mov	#1, r11
	bic	r2, r11
	mov	2(r13), r9
	add	r9, r6
	add	r11, r6
	cmp	r9, r6
	mov	r2, r10
	cmp	r9, r6
	jeq	.LBB0_24
; %bb.23:                               ;   in Loop: Header=BB0_22 Depth=1
	mov	#1, r11
	bic	r10, r11
.LBB0_24:                               ;   in Loop: Header=BB0_22 Depth=1
	add	r15, r11
	cmp	r15, r11
	mov	r2, r10
	mov	r11, r15
	add	4(r13), r15
	cmp	r11, r15
	mov	r2, r9
	mov	#1, r11
	bic	r10, r11
	add	r11, r14
	mov	#1, r11
	bic	r9, r11
	mov	r14, r10
	add	6(r13), r10
	add	r11, r10
	cmp	r14, r10
	mov	r2, r9
	cmp	r14, r10
	jeq	.LBB0_21
; %bb.25:                               ;   in Loop: Header=BB0_22 Depth=1
	mov	#1, r11
	bic	r9, r11
	jmp	.LBB0_21
.LBB0_26:
	clr	r12
	clr	r13
	clr	r9
	jmp	.LBB0_29
.LBB0_27:                               ;   in Loop: Header=BB0_29 Depth=1
	clr	r11
.LBB0_28:                               ;   in Loop: Header=BB0_29 Depth=1
	clr	r15
	sub	r14, r15
	cmp	r11, r15
	mov	r2, r15
	tst	r14
	mov	r2, r14
	rra	r14
	mov	#1, r11
	bic	r14, r11
	mov	#1, r14
	bic	r15, r14
	add	r11, r14
	clr	r15
	sub	r14, r15
	swpb	r15
	mov.b	r15, r15
	clrc
	rrc	r15
	rra	r15
	rra	r15
	rra	r15
	rra	r15
	rra	r15
	rra	r15
	add	#8, r12
	cmp	#72, r12
	clr	r9
	clr	r14
	jeq	.LBB0_43
.LBB0_29:                               ; =>This Inner Loop Header: Depth=1
	mov	p521_sc_n(r12), r11
	add	r11, r15
	cmp	r11, r15
	mov	r2, r11
	mov	p521_sc_n+2(r12), r8
	add	r8, r13
	mov	#1, r10
	bic	r11, r10
	add	r10, r13
	cmp	r8, r13
	mov	r2, r11
	cmp	r8, r13
	jeq	.LBB0_31
; %bb.30:                               ;   in Loop: Header=BB0_29 Depth=1
	mov	#1, r10
	bic	r11, r10
.LBB0_31:                               ;   in Loop: Header=BB0_29 Depth=1
	mov	r1, r11
	add	#28, r11
	add	r12, r11
	cmp	r15, 0(r11)
	mov	r2, r15
	mov	2(r11), r7
	cmp	r13, r7
	mov	r2, r8
	cmp	r13, r7
	jeq	.LBB0_33
; %bb.32:                               ;   in Loop: Header=BB0_29 Depth=1
	mov	#1, r13
	bic	r8, r13
	jmp	.LBB0_34
.LBB0_33:                               ;   in Loop: Header=BB0_29 Depth=1
	mov	#1, r13
	bic	r15, r13
.LBB0_34:                               ;   in Loop: Header=BB0_29 Depth=1
	add	r9, r10
	cmp	r9, r10
	mov	#1, r15
	bic	r2, r15
	add	r15, r14
	tst	r10
	mov	r2, r9
	tst	r14
	mov	r2, r8
	tst	r14
	jeq	.LBB0_36
; %bb.35:                               ;   in Loop: Header=BB0_29 Depth=1
	rra	r8
	mov	#1, r15
	bic	r8, r15
	jmp	.LBB0_37
.LBB0_36:                               ;   in Loop: Header=BB0_29 Depth=1
	rra	r9
	mov	#1, r15
	bic	r9, r15
.LBB0_37:                               ;   in Loop: Header=BB0_29 Depth=1
	bis	r14, r10
	tst	r10
	jeq	.LBB0_39
; %bb.38:                               ;   in Loop: Header=BB0_29 Depth=1
	mov	r15, r13
.LBB0_39:                               ;   in Loop: Header=BB0_29 Depth=1
	mov	4(r11), r14
	mov	p521_sc_n+4(r12), r15
	cmp	r15, r14
	mov	r2, r8
	sub	r15, r14
	cmp	r13, r14
	mov	r2, r15
	mov	6(r11), r11
	mov	p521_sc_n+6(r12), r13
	cmp	r13, r11
	mov	r2, r9
	mov	#1, r10
	bic	r8, r10
	cmp	r13, r11
	mov	r10, r14
	jeq	.LBB0_41
; %bb.40:                               ;   in Loop: Header=BB0_29 Depth=1
	mov	#1, r14
	bic	r9, r14
.LBB0_41:                               ;   in Loop: Header=BB0_29 Depth=1
	sub	r13, r11
	sub	r10, r11
	clr	r13
	tst	r11
	jne	.LBB0_27
; %bb.42:                               ;   in Loop: Header=BB0_29 Depth=1
	mov	#1, r11
	bic	r15, r11
	jmp	.LBB0_28
.LBB0_43:
	xor	#1, r15
	mov	r15, 100(r1)
	mov	100(r1), r13
	mov	r13, r10
	swpb	r10
	mov	r10, r8
	sxt	r8
	rra	r8
	rra	r8
	rra	r8
	rra	r8
	rra	r8
	rra	r8
	rra	r8
	mov	r13, r12
	bis	r8, r12
	tst	r12
	mov	r2, r12
	mov.b	r10, r10
	clrc
	rrc	r10
	rra	r10
	mov	r13, r9
	tst	r13
	mov	r2, r15
	rra	r15
	mov	#1, r14
	mov	#1, r13
	bic	r15, r13
	rra	r10
	tst	r8
	mov	r2, r11
	rra	r11
	mov	#1, r15
	bic	r11, r15
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	mov	r8, r7
	tst	r8
	mov	r13, r11
	jeq	.LBB0_45
; %bb.44:
	mov	r15, r11
.LBB0_45:
	mov	r10, r8
	cmp	r11, r8
	mov	#1, r10
	bic	r2, r10
	rra	r12
	and	#1, r12
	cmp	r12, r7
	bic	r2, r14
	mov	r8, r6
	sub	r15, r6
	sub	r11, r8
	mov	r8, 16(r1)                      ; 2-byte Folded Spill
	sub	r10, r6
	mov	r6, 12(r1)                      ; 2-byte Folded Spill
	tst	r9
	mov	r2, r15
	rra	r15
	and	#1, r15
	mov	r7, r11
	sub	r15, r11
	mov	r11, 8(r1)                      ; 2-byte Folded Spill
	add	r7, r13
	mov	r7, r15
	sub	r12, r15
	mov	r15, 6(r1)                      ; 2-byte Folded Spill
	sub	r14, r7
	mov	r7, 14(r1)                      ; 2-byte Folded Spill
	clr	r12
	clr	r14
	sub	r13, r14
	mov	r14, 4(r1)                      ; 2-byte Folded Spill
	clr	r13
	sub	r9, r13
	mov	r13, 2(r1)                      ; 2-byte Folded Spill
	add	#-1, r9
	mov	r9, 18(r1)                      ; 2-byte Folded Spill
	clr	r5
	clr	r15
	clr	r6
	jmp	.LBB0_47
.LBB0_46:                               ;   in Loop: Header=BB0_47 Depth=1
	mov	6(r1), r14                      ; 2-byte Folded Reload
	and	r14, r7
	mov	14(r1), r14                     ; 2-byte Folded Reload
	and	r14, r8
	mov	12(r1), r14                     ; 2-byte Folded Reload
	and	r14, r15
	bis	r8, r15
	mov	16(r1), r14                     ; 2-byte Folded Reload
	and	r14, r11
	bis	r7, r11
	mov	r11, 4(r13)
	mov	r15, 6(r13)
	mov	24(r1), r15                     ; 2-byte Folded Reload
	tst	r15
	mov	r2, r13
	mov	r6, r14
	sub	r15, r14
	add	r14, r12
	cmp	r14, r12
	mov	r2, r12
	cmp	r6, r14
	mov	r2, r14
	rra	r13
	mov	#1, r15
	bic	r13, r15
	sub	r15, r6
	mov	#1, r5
	bic	r14, r5
	mov	#1, r13
	bic	r12, r13
	add	r6, r5
	add	r13, r5
	swpb	r5
	sxt	r5
	rra	r5
	rra	r5
	rra	r5
	rra	r5
	rra	r5
	rra	r5
	rra	r5
	mov	26(r1), r12                     ; 2-byte Folded Reload
	add	#8, r12
	cmp	#72, r12
	mov	r5, r15
	mov	r5, r6
	jeq	.LBB0_55
.LBB0_47:                               ; =>This Inner Loop Header: Depth=1
	mov	r1, r13
	add	#28, r13
	mov	r12, 26(r1)                     ; 2-byte Folded Spill
	add	r12, r13
	mov	0(r13), r11
	add	r11, r5
	cmp	r11, r5
	mov	#1, r10
	bic	r2, r10
	mov	2(r13), r4
	mov	r15, r12
	add	r4, r12
	add	r10, r12
	cmp	r4, r12
	mov	r2, r14
	cmp	r4, r12
	jeq	.LBB0_49
; %bb.48:                               ;   in Loop: Header=BB0_47 Depth=1
	mov	#1, r10
	bic	r14, r10
.LBB0_49:                               ;   in Loop: Header=BB0_47 Depth=1
	mov	26(r1), r14                     ; 2-byte Folded Reload
	mov	p521_sc_n+2(r14), r8
	cmp	r8, r12
	mov	r2, 24(r1)                      ; 2-byte Folded Spill
	mov	p521_sc_n(r14), r7
	cmp	r7, r5
	mov	#1, r9
	bic	r2, r9
	cmp	r8, r12
	mov	r9, r14
	jeq	.LBB0_51
; %bb.50:                               ;   in Loop: Header=BB0_47 Depth=1
	mov	#1, r14
	mov	r9, 22(r1)                      ; 2-byte Folded Spill
	mov	24(r1), r9                      ; 2-byte Folded Reload
	bic	r9, r14
	mov	22(r1), r9                      ; 2-byte Folded Reload
.LBB0_51:                               ;   in Loop: Header=BB0_47 Depth=1
	add	r15, r10
	cmp	r14, r10
	mov	r2, 22(r1)                      ; 2-byte Folded Spill
	cmp	r15, r10
	mov	r2, 20(r1)                      ; 2-byte Folded Spill
	mov	18(r1), r14                     ; 2-byte Folded Reload
	and	r14, r11
	sub	r7, r5
	mov	2(r1), r14                      ; 2-byte Folded Reload
	and	r14, r5
	sub	r8, r12
	bis	r11, r5
	mov	6(r13), r8
	mov	26(r1), r14                     ; 2-byte Folded Reload
	mov	p521_sc_n+6(r14), r11
	cmp	r11, r8
	mov	r2, r15
	mov	4(r13), r7
	mov	p521_sc_n+4(r14), r13
	cmp	r13, r7
	mov	#1, r10
	bic	r2, r10
	cmp	r11, r8
	mov	r10, 24(r1)                     ; 2-byte Folded Spill
	jeq	.LBB0_53
; %bb.52:                               ;   in Loop: Header=BB0_47 Depth=1
	mov	r15, 24(r1)                     ; 2-byte Folded Spill
	mov	#1, r15
	mov	r7, 0(r1)                       ; 2-byte Folded Spill
	mov	24(r1), r7                      ; 2-byte Folded Reload
	bic	r7, r15
	mov	0(r1), r7                       ; 2-byte Folded Reload
	mov	r15, 24(r1)                     ; 2-byte Folded Spill
.LBB0_53:                               ;   in Loop: Header=BB0_47 Depth=1
	mov	r8, r15
	sub	r11, r15
	sub	r10, r15
	mov	r7, r11
	sub	r13, r11
	mov	#1, r13
	mov	20(r1), r10                     ; 2-byte Folded Reload
	bic	r10, r13
	add	r13, r6
	mov	10(r1), r13                     ; 2-byte Folded Reload
	add	r14, r13
	mov	r5, 0(r13)
	mov	#1, r14
	mov	22(r1), r10                     ; 2-byte Folded Reload
	bic	r10, r14
	sub	r14, r6
	sub	r9, r12
	mov	4(r1), r14                      ; 2-byte Folded Reload
	and	r14, r12
	mov	8(r1), r14                      ; 2-byte Folded Reload
	and	r14, r4
	bis	r12, r4
	mov	r4, 2(r13)
	swpb	r6
	sxt	r6
	rra	r6
	rra	r6
	rra	r6
	rra	r6
	rra	r6
	rra	r6
	rra	r6
	add	r6, r11
	cmp	r6, r11
	mov	#1, r12
	bic	r2, r12
	add	r6, r15
	add	r12, r15
	cmp	r6, r15
	mov	r2, r14
	cmp	r6, r15
	jeq	.LBB0_46
; %bb.54:                               ;   in Loop: Header=BB0_47 Depth=1
	mov	#1, r12
	bic	r14, r12
	jmp	.LBB0_46
.LBB0_55:
	mov	r1, r10
	add	#28, r10
	mov	r10, r12
	clr	r13
	mov	#72, r14
	call	#memset
	;APP
	;NO_APP
	add	#102, r1
	pop	r10
	pop	r9
	pop	r8
	pop	r7
	pop	r6
	pop	r5
	pop	r4
	ret
.Lfunc_end0:
	.size	w_run_wide, .Lfunc_end0-w_run_wide
                                        ; -- End function
	.globl	w_run_high                      ; -- Begin function w_run_high
	.p2align	1
	.type	w_run_high,@function
w_run_high:                             ; @w_run_high
; %bb.0:
	push	r6
	push	r7
	push	r8
	push	r9
	push	r10
	clr	r14
	clr	r13
	clr	r15
	clr	r8
	clr	r10
	jmp	.LBB1_3
.LBB1_1:                                ;   in Loop: Header=BB1_3 Depth=1
	clr	r11
.LBB1_2:                                ;   in Loop: Header=BB1_3 Depth=1
	clr	r10
	sub	r13, r10
	cmp	r11, r10
	mov	r2, r11
	tst	r13
	mov	r2, r13
	rra	r13
	mov	#1, r10
	bic	r13, r10
	mov	#1, r9
	bic	r11, r9
	add	r10, r9
	clr	r13
	sub	r9, r13
	swpb	r13
	mov.b	r13, r13
	clrc
	rrc	r13
	rra	r13
	rra	r13
	rra	r13
	rra	r13
	rra	r13
	rra	r13
	add	#8, r14
	cmp	#72, r14
	clr	r8
	clr	r10
	jeq	.LBB1_17
.LBB1_3:                                ; =>This Inner Loop Header: Depth=1
	mov	r12, r11
	add	r14, r11
	mov	0(r11), r9
	add	r9, r13
	cmp	r9, r13
	mov	#1, r9
	bic	r2, r9
	mov	2(r11), r6
	add	r6, r15
	add	r9, r15
	cmp	r6, r15
	mov	r2, r7
	cmp	r6, r15
	jeq	.LBB1_5
; %bb.4:                                ;   in Loop: Header=BB1_3 Depth=1
	mov	#1, r9
	bic	r7, r9
.LBB1_5:                                ;   in Loop: Header=BB1_3 Depth=1
	cmp	r13, p521_sc_half_n(r14)
	mov	r2, r7
	mov	p521_sc_half_n+2(r14), r13
	cmp	r15, r13
	mov	r2, r6
	cmp	r15, r13
	jeq	.LBB1_7
; %bb.6:                                ;   in Loop: Header=BB1_3 Depth=1
	mov	#1, r13
	bic	r6, r13
	jmp	.LBB1_8
.LBB1_7:                                ;   in Loop: Header=BB1_3 Depth=1
	mov	#1, r13
	bic	r7, r13
.LBB1_8:                                ;   in Loop: Header=BB1_3 Depth=1
	add	r8, r9
	cmp	r8, r9
	mov	#1, r15
	bic	r2, r15
	add	r15, r10
	tst	r9
	mov	r2, r8
	tst	r10
	mov	r2, r7
	tst	r10
	jeq	.LBB1_10
; %bb.9:                                ;   in Loop: Header=BB1_3 Depth=1
	rra	r7
	mov	#1, r15
	bic	r7, r15
	jmp	.LBB1_11
.LBB1_10:                               ;   in Loop: Header=BB1_3 Depth=1
	rra	r8
	mov	#1, r15
	bic	r8, r15
.LBB1_11:                               ;   in Loop: Header=BB1_3 Depth=1
	bis	r10, r9
	tst	r9
	jeq	.LBB1_13
; %bb.12:                               ;   in Loop: Header=BB1_3 Depth=1
	mov	r15, r13
.LBB1_13:                               ;   in Loop: Header=BB1_3 Depth=1
	mov	4(r11), r15
	mov	p521_sc_half_n+4(r14), r10
	cmp	r15, r10
	mov	r2, r7
	sub	r15, r10
	cmp	r13, r10
	mov	r2, r10
	mov	6(r11), r15
	mov	p521_sc_half_n+6(r14), r11
	cmp	r15, r11
	mov	r2, r8
	mov	#1, r9
	bic	r7, r9
	cmp	r15, r11
	mov	r9, r13
	jeq	.LBB1_15
; %bb.14:                               ;   in Loop: Header=BB1_3 Depth=1
	mov	#1, r13
	bic	r8, r13
.LBB1_15:                               ;   in Loop: Header=BB1_3 Depth=1
	sub	r15, r11
	sub	r9, r11
	clr	r15
	tst	r11
	jne	.LBB1_1
; %bb.16:                               ;   in Loop: Header=BB1_3 Depth=1
	mov	#1, r11
	bic	r10, r11
	jmp	.LBB1_2
.LBB1_17:
	mov	r13, r12
	pop	r10
	pop	r9
	pop	r8
	pop	r7
	pop	r6
	ret
.Lfunc_end1:
	.size	w_run_high, .Lfunc_end1-w_run_high
                                        ; -- End function
	.type	p521_sc_nc,@object              ; @p521_sc_nc
	.section	.rodata,"a",@progbits
	.p2align	1, 0x0
p521_sc_nc:
	.quad	4940528924288850935             ; 0x449048e16ec79bf7
	.quad	-4302566813442262959            ; 0xc44a36477663b851
	.quad	-9208736750959699409            ; 0x8033feb708f65a2f
	.quad	-5874531763869423212            ; 0xae79787c40d06994
	.quad	5                               ; 0x5
	.size	p521_sc_nc, 40

	.type	p521_sc_n,@object               ; @p521_sc_n
	.p2align	1, 0x0
p521_sc_n:
	.quad	-4940528924288850935            ; 0xbb6fb71e91386409
	.quad	4302566813442262958             ; 0x3bb5c9b8899c47ae
	.quad	9208736750959699408             ; 0x7fcc0148f709a5d0
	.quad	5874531763869423211             ; 0x51868783bf2f966b
	.quad	-6                              ; 0xfffffffffffffffa
	.quad	-1                              ; 0xffffffffffffffff
	.quad	-1                              ; 0xffffffffffffffff
	.quad	-1                              ; 0xffffffffffffffff
	.quad	511                             ; 0x1ff
	.size	p521_sc_n, 72

	.type	p521_sc_half_n,@object          ; @p521_sc_half_n
	.p2align	1, 0x0
p521_sc_half_n:
	.quad	6753107574710350340             ; 0x5db7db8f489c3204
	.quad	2151283406721131479             ; 0x1ddae4dc44ce23d7
	.quad	-4619003661374926104            ; 0xbfe600a47b84d2e8
	.quad	2937265881934711605             ; 0x28c343c1df97cb35
	.quad	-3                              ; 0xfffffffffffffffd
	.quad	-1                              ; 0xffffffffffffffff
	.quad	-1                              ; 0xffffffffffffffff
	.quad	-1                              ; 0xffffffffffffffff
	.quad	255                             ; 0xff
	.size	p521_sc_half_n, 72

	.ident	"Ubuntu clang version 18.1.3 (1ubuntu1)"
	.section	".note.GNU-stack","",@progbits
