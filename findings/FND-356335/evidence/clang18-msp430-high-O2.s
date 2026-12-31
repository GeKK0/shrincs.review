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
	sub	#136, r1
	mov	r12, 54(r1)                     ; 2-byte Folded Spill
	clr	r12
	mov	r13, r6
	incd	r6
.LBB0_1:                                ; =>This Inner Loop Header: Depth=1
	mov	r12, r14
	xor	#56, r14
	add	r6, r14
	mov.b	2(r14), r15
	swpb	r15
	mov.b	3(r14), r11
	bis	r15, r11
	mov.b	0(r14), r15
	swpb	r15
	mov.b	1(r14), r10
	bis	r15, r10
	mov.b	7(r14), r15
	mov.b	6(r14), r9
	mov.b	5(r14), r8
	mov.b	4(r14), r14
	mov	r1, r7
	add	#62, r7
	add	r12, r7
	mov	r10, 6(r7)
	mov	r11, 4(r7)
	swpb	r14
	bis	r8, r14
	mov	r14, 2(r7)
	swpb	r9
	bis	r15, r9
	mov	r9, 0(r7)
	add	#8, r12
	cmp	#64, r12
	jne	.LBB0_1
; %bb.2:
	mov	r13, 32(r1)                     ; 2-byte Folded Spill
	mov.b	0(r13), r6
	clrc
	mov	r6, r8
	rrc	r8
	clr	r9
	clr	r10
	clr	r11
	mov	#-25609, r12
	mov	#28359, r13
	clr	r14
	clr	r15
	call	#__mspabi_mpyll
	mov	r14, r5
	mov	r15, r7
	mov	62(r1), r14
	add	r14, r12
	cmp	r14, r12
	mov	#1, r14
	bic	r2, r14
	mov	64(r1), r15
	add	r15, r13
	mov	r14, 60(r1)                     ; 2-byte Folded Spill
	add	r14, r13
	cmp	r15, r13
	mov	r2, r14
	cmp	r15, r13
	jeq	.LBB0_4
; %bb.3:
	mov	#1, r15
	bic	r14, r15
	mov	r15, 60(r1)                     ; 2-byte Folded Spill
.LBB0_4:
	cmp	#-28360, r13
	mov	r2, r11
	cmp	#25609, r12
	mov	r2, r14
	mov	#1, r15
	cmp	#-28360, r13
	jeq	.LBB0_6
; %bb.5:
	bic	r11, r15
	jmp	.LBB0_7
.LBB0_6:
	bic	r14, r15
.LBB0_7:
	mov	r13, 34(r1)                     ; 2-byte Folded Spill
	mov	r12, 36(r1)                     ; 2-byte Folded Spill
	tst	r15
	mov	#18657, r12
	jne	.LBB0_9
; %bb.8:
	mov	#18658, r12
.LBB0_9:
	mov	r12, 58(r1)                     ; 2-byte Folded Spill
	mov	r6, 38(r1)                      ; 2-byte Folded Spill
	clr	r11
	mov	#18657, r12
	mov	#17552, r13
	clr	r14
	clr	r15
	call	#__mspabi_mpyll
	mov	r14, 56(r1)                     ; 2-byte Folded Spill
	mov	r15, 52(r1)                     ; 2-byte Folded Spill
	add	r5, r12
	cmp	r5, r12
	mov	#1, r5
	bic	r2, r5
	add	r7, r13
	add	r5, r13
	cmp	r7, r13
	mov	r2, r14
	cmp	r7, r13
	jeq	.LBB0_11
; %bb.10:
	mov	#1, r5
	bic	r14, r5
.LBB0_11:
	mov	r12, r15
	add	66(r1), r15
	cmp	r12, r15
	mov	#1, r14
	bic	r2, r14
	mov	r13, r4
	add	68(r1), r4
	add	r14, r4
	cmp	r13, r4
	mov	r2, r12
	cmp	r13, r4
	mov	60(r1), r11                     ; 2-byte Folded Reload
	jeq	.LBB0_13
; %bb.12:
	mov	#1, r14
	bic	r12, r14
.LBB0_13:
	mov	r14, 40(r1)                     ; 2-byte Folded Spill
	mov	r15, 42(r1)                     ; 2-byte Folded Spill
	add	r15, r11
	mov	58(r1), r13                     ; 2-byte Folded Reload
	mov	r13, r12
	mov	r11, 60(r1)                     ; 2-byte Folded Spill
	add	r11, r12
	cmp	r13, r12
	mov	r2, 46(r1)                      ; 2-byte Folded Spill
	clr	r11
	mov	#-18351, r12
	mov	#30307, r13
	clr	r14
	clr	r15
	call	#__mspabi_mpyll
	mov	r14, r6
	mov	r15, r7
	mov	52(r1), r15                     ; 2-byte Folded Reload
	add	r13, r15
	mov	56(r1), r14                     ; 2-byte Folded Reload
	add	r12, r14
	mov	r14, 56(r1)                     ; 2-byte Folded Spill
	cmp	r12, r14
	mov	#1, r14
	bic	r2, r14
	add	r14, r15
	cmp	r13, r15
	mov	r2, r12
	mov	r15, 52(r1)                     ; 2-byte Folded Spill
	cmp	r13, r15
	jeq	.LBB0_15
; %bb.14:
	mov	#1, r14
	bic	r12, r14
.LBB0_15:
	mov	r14, 28(r1)                     ; 2-byte Folded Spill
	clr	r11
	mov	#13895, r12
	mov	#-15286, r13
	clr	r14
	clr	r15
	call	#__mspabi_mpyll
	mov	r14, 48(r1)                     ; 2-byte Folded Spill
	mov	r15, 50(r1)                     ; 2-byte Folded Spill
	add	r6, r12
	cmp	r6, r12
	mov	#1, r15
	bic	r2, r15
	add	r7, r13
	add	r15, r13
	cmp	r7, r13
	mov	r2, r14
	mov	r13, 58(r1)                     ; 2-byte Folded Spill
	cmp	r7, r13
	jeq	.LBB0_17
; %bb.16:
	mov	#1, r15
	bic	r14, r15
.LBB0_17:
	mov	42(r1), r14                     ; 2-byte Folded Reload
	mov	60(r1), r6                      ; 2-byte Folded Reload
	cmp	r14, r6
	mov	#1, r7
	bic	r2, r7
	mov	r4, r13
	add	r7, r13
	mov	r13, 44(r1)                     ; 2-byte Folded Spill
	cmp	r4, r13
	mov	r2, r13
	cmp	r14, r6
	jhs	.LBB0_19
; %bb.18:
	mov	#1, r7
	bic	r13, r7
.LBB0_19:
	mov	r15, 42(r1)                     ; 2-byte Folded Spill
	mov	56(r1), r15                     ; 2-byte Folded Reload
	add	r15, r5
	cmp	r15, r5
	mov	#1, r13
	bic	r2, r13
	mov	52(r1), r14                     ; 2-byte Folded Reload
	mov	r14, r10
	add	r13, r10
	cmp	r14, r10
	mov	r2, r14
	cmp	r15, r5
	jhs	.LBB0_21
; %bb.20:
	mov	#1, r13
	bic	r14, r13
.LBB0_21:
	mov	r5, r11
	add	70(r1), r11
	cmp	r5, r11
	mov	#1, r14
	bic	r2, r14
	mov	r10, r15
	add	72(r1), r15
	add	r14, r15
	cmp	r10, r15
	mov	r2, r9
	cmp	r10, r15
	jeq	.LBB0_23
; %bb.22:
	mov	#1, r14
	bic	r9, r14
.LBB0_23:
	mov	40(r1), r10                     ; 2-byte Folded Reload
	add	r10, r7
	cmp	r10, r7
	mov	r2, r10
	add	r11, r7
	cmp	r11, r7
	mov	#1, r5
	bic	r2, r5
	mov	#1, r4
	bic	r10, r4
	add	r15, r4
	add	r5, r4
	cmp	r15, r4
	mov	r2, r11
	cmp	r15, r4
	jeq	.LBB0_25
; %bb.24:
	mov	#1, r5
	bic	r11, r5
.LBB0_25:
	mov	#1, r15
	mov	46(r1), r11                     ; 2-byte Folded Reload
	bic	r11, r15
	mov	44(r1), r10                     ; 2-byte Folded Reload
	add	r15, r10
	add	#17552, r10
	cmp	#17552, r10
	mov	r2, r11
	cmp	#17552, r10
	jeq	.LBB0_27
; %bb.26:
	mov	#1, r15
	bic	r11, r15
.LBB0_27:
	tst	r15
	mov	r2, r10
	mov	28(r1), r15                     ; 2-byte Folded Reload
	add	r15, r13
	cmp	r15, r13
	mov	r2, r15
	add	r13, r14
	cmp	r13, r14
	mov	r2, r11
	add	r14, r5
	cmp	r14, r5
	mov	r2, r13
	rra	r10
	and	#1, r10
	clr	r14
	sub	r10, r14
	swpb	r14
	mov.b	r14, r14
	clrc
	rrc	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	bis	#18350, r14
	cmp	r14, r7
	mov	r2, r10
	cmp	#-30308, r4
	mov	r2, r9
	cmp	#-30308, r4
	mov	r7, 30(r1)                      ; 2-byte Folded Spill
	mov	#1, r14
	jeq	.LBB0_29
; %bb.28:
	bic	r9, r14
	jmp	.LBB0_30
.LBB0_29:
	bic	r10, r14
.LBB0_30:
	mov	74(r1), r9
	add	r9, r12
	add	r12, r5
	mov	r5, r10
	sub	r14, r10
	mov	r10, r7
	add	#13896, r7
	cmp	r10, r7
	mov	r2, r10
	cmp	r9, r12
	mov	r2, r9
	mov	#1, r7
	bic	r11, r7
	mov	#1, r11
	bic	r15, r11
	add	r7, r11
	mov	#1, r15
	bic	r13, r15
	add	r11, r15
	cmp	r12, r5
	mov	r2, r13
	cmp	r14, r5
	mov	r2, r14
	mov	76(r1), r12
	mov	58(r1), r7                      ; 2-byte Folded Reload
	add	r12, r7
	mov	#1, r6
	bic	r9, r6
	add	r6, r7
	mov	#1, r11
	bic	r13, r11
	mov	r7, 58(r1)                      ; 2-byte Folded Spill
	add	r7, r15
	mov	r11, 52(r1)                     ; 2-byte Folded Spill
	add	r11, r15
	mov	#1, r9
	bic	r10, r9
	mov	#1, r11
	bic	r14, r11
	mov	r15, 56(r1)                     ; 2-byte Folded Spill
	mov	r15, r14
	sub	r11, r14
	mov	r14, r15
	add	r9, r15
	add	#-15286, r15
	cmp	r14, r15
	mov	r2, r13
	cmp	r14, r15
	jeq	.LBB0_32
; %bb.31:
	mov	#1, r9
	bic	r13, r9
.LBB0_32:
	mov	r9, 20(r1)                      ; 2-byte Folded Spill
	mov	r11, 24(r1)                     ; 2-byte Folded Spill
	mov	r4, 26(r1)                      ; 2-byte Folded Spill
	mov	r5, 28(r1)                      ; 2-byte Folded Spill
	mov	58(r1), r14                     ; 2-byte Folded Reload
	cmp	r12, r14
	mov	r2, r13
	cmp	r12, r14
	jeq	.LBB0_34
; %bb.33:
	mov	#1, r6
	bic	r13, r6
.LBB0_34:
	mov	r6, 18(r1)                      ; 2-byte Folded Spill
	clr	r9
	clr	r10
	clr	r11
	mov	#23087, r12
	mov	#2294, r13
	clr	r14
	clr	r15
	call	#__mspabi_mpyll
	mov	r14, r5
	mov	r15, r7
	mov	50(r1), r15                     ; 2-byte Folded Reload
	add	r13, r15
	mov	48(r1), r14                     ; 2-byte Folded Reload
	add	r12, r14
	mov	r14, r6
	cmp	r12, r14
	mov	#1, r4
	bic	r2, r4
	add	r4, r15
	cmp	r13, r15
	mov	r2, r12
	mov	r15, 50(r1)                     ; 2-byte Folded Spill
	cmp	r13, r15
	jeq	.LBB0_36
; %bb.35:
	mov	#1, r4
	bic	r12, r4
.LBB0_36:
	clr	r11
	mov	#-329, r12
	mov	#-32717, r13
	clr	r14
	clr	r15
	call	#__mspabi_mpyll
	mov	r14, 22(r1)                     ; 2-byte Folded Spill
	mov	r15, 40(r1)                     ; 2-byte Folded Spill
	add	r5, r12
	cmp	r5, r12
	mov	#1, r15
	bic	r2, r15
	add	r7, r13
	add	r15, r13
	cmp	r7, r13
	mov	r2, r14
	mov	r13, 48(r1)                     ; 2-byte Folded Spill
	cmp	r7, r13
	jeq	.LBB0_38
; %bb.37:
	mov	#1, r15
	bic	r14, r15
.LBB0_38:
	mov	r15, 46(r1)                     ; 2-byte Folded Spill
	mov	42(r1), r15                     ; 2-byte Folded Reload
	add	r6, r15
	cmp	r6, r15
	mov	#1, r14
	bic	r2, r14
	mov	50(r1), r13                     ; 2-byte Folded Reload
	mov	r13, r10
	add	r14, r10
	cmp	r13, r10
	mov	r2, r13
	cmp	r6, r15
	mov	52(r1), r5                      ; 2-byte Folded Reload
	mov	24(r1), r7                      ; 2-byte Folded Reload
	jhs	.LBB0_40
; %bb.39:
	mov	#1, r14
	bic	r13, r14
.LBB0_40:
	mov	r15, r11
	add	78(r1), r11
	cmp	r15, r11
	mov	#1, r13
	bic	r2, r13
	mov	r10, r15
	add	80(r1), r15
	add	r13, r15
	cmp	r10, r15
	mov	r2, r9
	cmp	r10, r15
	jeq	.LBB0_42
; %bb.41:
	mov	#1, r13
	bic	r9, r13
.LBB0_42:
	mov	56(r1), r9                      ; 2-byte Folded Reload
	mov	58(r1), r6                      ; 2-byte Folded Reload
	cmp	r6, r9
	mov	r2, r10
	cmp	r6, r9
	jeq	.LBB0_44
; %bb.43:
	mov	#1, r5
	bic	r10, r5
.LBB0_44:
	mov	18(r1), r10                     ; 2-byte Folded Reload
	add	r10, r5
	cmp	r10, r5
	mov	r2, r10
	add	r11, r5
	cmp	r11, r5
	mov	#1, r6
	bic	r2, r6
	mov	#1, r9
	bic	r10, r9
	add	r15, r9
	add	r6, r9
	cmp	r15, r9
	mov	r2, r11
	mov	r9, 42(r1)                      ; 2-byte Folded Spill
	cmp	r15, r9
	jeq	.LBB0_46
; %bb.45:
	mov	#1, r6
	bic	r11, r6
.LBB0_46:
	mov	56(r1), r15                     ; 2-byte Folded Reload
	tst	r15
	mov	20(r1), r11                     ; 2-byte Folded Reload
	jeq	.LBB0_48
; %bb.47:
	clr	r7
.LBB0_48:
	mov	r7, r15
	inv	r15
	add	r15, r11
	cmp	r15, r11
	mov	r2, r10
	add	r4, r14
	cmp	r4, r14
	mov	r2, r15
	add	r14, r13
	cmp	r14, r13
	mov	r2, r14
	clr	r11
	sub	r7, r11
	tst	r11
	mov	r2, r9
	tst	r7
	mov	r2, r11
	rra	r11
	mov	#1, r7
	bic	r11, r7
	rra	r9
	and	#1, r9
	add	r7, r9
	mov	#1, r11
	bic	r10, r11
	sub	r9, r11
	add	r13, r6
	cmp	r13, r6
	mov	r2, r13
	swpb	r11
	mov.b	r11, r11
	clrc
	rrc	r11
	rra	r11
	rra	r11
	rra	r11
	rra	r11
	rra	r11
	rra	r11
	bis	#-23088, r11
	cmp	r11, r5
	mov	r2, r10
	mov	42(r1), r11                     ; 2-byte Folded Reload
	cmp	#-2295, r11
	mov	r2, r9
	cmp	#-2295, r11
	jeq	.LBB0_50
; %bb.49:
	mov	#1, r11
	bic	r9, r11
	jmp	.LBB0_51
.LBB0_50:
	mov	#1, r11
	bic	r10, r11
.LBB0_51:
	mov	48(r1), r4                      ; 2-byte Folded Reload
	mov	82(r1), r9
	add	r9, r12
	add	r12, r6
	mov	r6, r10
	sub	r11, r10
	mov	r10, r7
	add	#-328, r7
	cmp	r10, r7
	mov	r2, r10
	cmp	r9, r12
	mov	r2, r9
	mov	#1, r7
	bic	r14, r7
	mov	#1, r14
	bic	r15, r14
	add	r7, r14
	mov	#1, r15
	bic	r13, r15
	add	r14, r15
	cmp	r12, r6
	mov	r2, r13
	cmp	r11, r6
	mov	r2, r14
	mov	84(r1), r12
	add	r12, r4
	mov	#1, r7
	bic	r9, r7
	add	r7, r4
	mov	#1, r11
	bic	r13, r11
	add	r4, r15
	add	r11, r15
	mov	#1, r9
	bic	r10, r9
	mov	#1, r10
	bic	r14, r10
	mov	r15, 58(r1)                     ; 2-byte Folded Spill
	mov	r15, r14
	sub	r10, r14
	mov	r14, r15
	add	r9, r15
	add	#-32717, r15
	cmp	r14, r15
	mov	r2, r13
	cmp	r14, r15
	jeq	.LBB0_53
; %bb.52:
	mov	#1, r9
	bic	r13, r9
.LBB0_53:
	mov	r9, 12(r1)                      ; 2-byte Folded Spill
	mov	r10, 14(r1)                     ; 2-byte Folded Spill
	mov	r11, 50(r1)                     ; 2-byte Folded Spill
	cmp	r12, r4
	mov	r2, r13
	mov	r4, 48(r1)                      ; 2-byte Folded Spill
	cmp	r12, r4
	jeq	.LBB0_55
; %bb.54:
	mov	#1, r7
	bic	r13, r7
.LBB0_55:
	mov	r7, 10(r1)                      ; 2-byte Folded Spill
	clr	r9
	clr	r10
	clr	r11
	mov	#27028, r12
	mov	#16592, r13
	clr	r14
	clr	r15
	call	#__mspabi_mpyll
	mov	r14, 8(r1)                      ; 2-byte Folded Spill
	mov	r15, 20(r1)                     ; 2-byte Folded Spill
	and	#-4, r12
	mov	22(r1), r11                     ; 2-byte Folded Reload
	add	r12, r11
	cmp	r12, r11
	mov	r2, r12
	mov	40(r1), r15                     ; 2-byte Folded Reload
	add	r13, r15
	mov	46(r1), r14                     ; 2-byte Folded Reload
	add	r11, r14
	cmp	r11, r14
	mov	#1, r4
	bic	r2, r4
	mov	#1, r10
	bic	r12, r10
	add	r10, r15
	mov	r15, r7
	add	r4, r7
	cmp	r15, r7
	mov	r2, r12
	cmp	r11, r14
	jhs	.LBB0_57
; %bb.56:
	mov	#1, r4
	bic	r12, r4
.LBB0_57:
	mov	r14, 46(r1)                     ; 2-byte Folded Spill
	mov	r5, 52(r1)                      ; 2-byte Folded Spill
	cmp	r13, r15
	mov	r2, r12
	cmp	r13, r15
	jeq	.LBB0_59
; %bb.58:
	mov	#1, r10
	bic	r12, r10
.LBB0_59:
	mov	r10, 22(r1)                     ; 2-byte Folded Spill
	clr	r10
	clr	r11
	mov	#30844, r12
	mov	#-20871, r13
	clr	r14
	clr	r15
	call	#__mspabi_mpyll
	mov	r13, r5
	mov	r14, 16(r1)                     ; 2-byte Folded Spill
	mov	r15, 18(r1)                     ; 2-byte Folded Spill
	and	#-4, r12
	mov	8(r1), r13                      ; 2-byte Folded Reload
	add	r13, r12
	cmp	r13, r12
	mov	#1, r14
	bic	r2, r14
	mov	20(r1), r15                     ; 2-byte Folded Reload
	add	r15, r5
	add	r14, r5
	cmp	r15, r5
	mov	r2, r13
	cmp	r15, r5
	jeq	.LBB0_61
; %bb.60:
	mov	#1, r14
	bic	r13, r14
.LBB0_61:
	mov	r14, 20(r1)                     ; 2-byte Folded Spill
	mov	46(r1), r13                     ; 2-byte Folded Reload
	mov	r13, r15
	add	86(r1), r15
	cmp	r13, r15
	mov	#1, r13
	bic	r2, r13
	mov	r7, r14
	add	88(r1), r14
	add	r13, r14
	cmp	r7, r14
	mov	r2, r11
	cmp	r7, r14
	mov	50(r1), r9                      ; 2-byte Folded Reload
	jeq	.LBB0_63
; %bb.62:
	mov	#1, r13
	bic	r11, r13
.LBB0_63:
	mov	58(r1), r10                     ; 2-byte Folded Reload
	mov	48(r1), r7                      ; 2-byte Folded Reload
	cmp	r7, r10
	mov	r2, r11
	cmp	r7, r10
	jeq	.LBB0_65
; %bb.64:
	mov	#1, r9
	bic	r11, r9
.LBB0_65:
	mov	10(r1), r11                     ; 2-byte Folded Reload
	add	r11, r9
	cmp	r11, r9
	mov	r2, r11
	add	r15, r9
	cmp	r15, r9
	mov	#1, r7
	bic	r2, r7
	mov	#1, r10
	bic	r11, r10
	add	r14, r10
	add	r7, r10
	cmp	r14, r10
	mov	r2, r15
	mov	r10, 40(r1)                     ; 2-byte Folded Spill
	cmp	r14, r10
	jeq	.LBB0_67
; %bb.66:
	mov	#1, r7
	bic	r15, r7
.LBB0_67:
	mov	58(r1), r14                     ; 2-byte Folded Reload
	tst	r14
	mov	14(r1), r10                     ; 2-byte Folded Reload
	jeq	.LBB0_69
; %bb.68:
	clr	r10
.LBB0_69:
	mov	r6, 24(r1)                      ; 2-byte Folded Spill
	mov	r10, r14
	inv	r14
	mov	12(r1), r15                     ; 2-byte Folded Reload
	add	r14, r15
	cmp	r14, r15
	mov	r2, r15
	clr	r14
	sub	r10, r14
	tst	r14
	mov	r2, r11
	tst	r10
	mov	r2, r14
	rra	r14
	mov	#1, r10
	bic	r14, r10
	rra	r11
	and	#1, r11
	add	r10, r11
	mov	#1, r14
	bic	r15, r14
	sub	r11, r14
	swpb	r14
	mov.b	r14, r14
	clrc
	rrc	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	mov	r14, r15
	add	#-27029, r15
	cmp	r14, r15
	mov	r2, r14
	mov	r9, 50(r1)                      ; 2-byte Folded Spill
	cmp	r15, r9
	mov	r2, r10
	mov	#1, r15
	bic	r14, r15
	mov	r15, r11
	add	#-16593, r11
	mov	40(r1), r14                     ; 2-byte Folded Reload
	cmp	r11, r14
	mov	r2, r9
	mov	#1, r6
	cmp	r11, r14
	jeq	.LBB0_71
; %bb.70:
	bic	r9, r6
	jmp	.LBB0_72
.LBB0_71:
	bic	r10, r6
.LBB0_72:
	mov	22(r1), r14                     ; 2-byte Folded Reload
	tst	r11
	jeq	.LBB0_74
; %bb.73:
	clr	r15
.LBB0_74:
	tst	r15
	mov	r2, r11
	tst	r15
	jeq	.LBB0_76
; %bb.75:
	rra	r11
	mov	#1, r6
	bic	r11, r6
.LBB0_76:
	add	r14, r4
	cmp	r14, r4
	mov	r2, r15
	add	r4, r13
	cmp	r4, r13
	mov	r2, r11
	add	r13, r7
	cmp	r13, r7
	mov	r2, r10
	mov	90(r1), r9
	add	r9, r12
	add	r12, r7
	mov	r7, r13
	sub	r6, r13
	mov	r7, r4
	mov	r13, r7
	add	#30845, r7
	cmp	r13, r7
	mov	r2, r13
	cmp	r9, r12
	mov	r2, r9
	mov	#1, r7
	bic	r11, r7
	mov	#1, r11
	bic	r15, r11
	add	r7, r11
	mov	#1, r14
	bic	r10, r14
	add	r11, r14
	cmp	r12, r4
	mov	r2, r15
	mov	r4, 22(r1)                      ; 2-byte Folded Spill
	cmp	r6, r4
	mov	r2, r11
	mov	92(r1), r12
	add	r12, r5
	mov	#1, r7
	bic	r9, r7
	add	r7, r5
	mov	#1, r10
	bic	r15, r10
	add	r5, r14
	mov	r10, 46(r1)                     ; 2-byte Folded Spill
	add	r10, r14
	mov	#1, r4
	bic	r13, r4
	mov	#1, r13
	bic	r11, r13
	mov	r14, 48(r1)                     ; 2-byte Folded Spill
	mov	r13, 14(r1)                     ; 2-byte Folded Spill
	sub	r13, r14
	mov	r14, r15
	add	r4, r15
	add	#-20871, r15
	cmp	r14, r15
	mov	r2, r13
	cmp	r14, r15
	jeq	.LBB0_78
; %bb.77:
	mov	#1, r4
	bic	r13, r4
.LBB0_78:
	cmp	r12, r5
	mov	r2, r13
	cmp	r12, r5
	jeq	.LBB0_80
; %bb.79:
	mov	#1, r7
	bic	r13, r7
.LBB0_80:
	clr	r9
	clr	r10
	clr	r11
	mov	#5, r12
	clr	r13
	clr	r14
	clr	r15
	call	#__mspabi_mpyll
	mov	16(r1), r11                     ; 2-byte Folded Reload
	add	r11, r12
	cmp	r11, r12
	mov	#1, r11
	bic	r2, r11
	mov	18(r1), r9                      ; 2-byte Folded Reload
	add	r9, r13
	add	r11, r13
	cmp	r9, r13
	mov	r2, r10
	cmp	r9, r13
	jeq	.LBB0_82
; %bb.81:
	mov	#1, r11
	bic	r10, r11
.LBB0_82:
	mov	20(r1), r9                      ; 2-byte Folded Reload
	add	r12, r9
	cmp	r12, r9
	mov	#1, r10
	bic	r2, r10
	mov	r13, r8
	add	r10, r8
	cmp	r13, r8
	mov	r2, r13
	cmp	r12, r9
	jhs	.LBB0_84
; %bb.83:
	mov	#1, r10
	bic	r13, r10
.LBB0_84:
	mov	r9, r12
	add	94(r1), r12
	cmp	r9, r12
	mov	#1, r13
	bic	r2, r13
	mov	r8, r9
	add	96(r1), r9
	add	r13, r9
	cmp	r8, r9
	mov	r2, r6
	cmp	r8, r9
	jeq	.LBB0_86
; %bb.85:
	mov	#1, r13
	bic	r6, r13
.LBB0_86:
	mov	48(r1), r6                      ; 2-byte Folded Reload
	cmp	r5, r6
	mov	r2, r8
	cmp	r5, r6
	mov	46(r1), r5                      ; 2-byte Folded Reload
	jeq	.LBB0_88
; %bb.87:
	mov	#1, r5
	bic	r8, r5
.LBB0_88:
	add	r7, r5
	cmp	r7, r5
	mov	r2, r8
	add	r12, r5
	cmp	r12, r5
	mov	#1, r12
	bic	r2, r12
	mov	#1, r7
	bic	r8, r7
	add	r9, r7
	add	r12, r7
	cmp	r9, r7
	mov	r2, r8
	cmp	r9, r7
	mov	32(r1), r6                      ; 2-byte Folded Reload
	jeq	.LBB0_90
; %bb.89:
	mov	#1, r12
	bic	r8, r12
.LBB0_90:
	add	r14, r11
	cmp	r14, r11
	mov	r2, r14
	add	r11, r10
	cmp	r11, r10
	mov	r2, r11
	mov	#1, r9
	bic	r14, r9
	add	r9, r15
	add	r10, r13
	cmp	r10, r13
	mov	r2, r14
	mov	#1, r10
	bic	r11, r10
	add	r15, r10
	mov	#1, r15
	bic	r14, r15
	add	r10, r15
	add	r13, r12
	cmp	r13, r12
	mov	r2, r13
	mov	r12, r10
	add	98(r1), r10
	cmp	r12, r10
	mov	r2, r12
	mov	#1, r14
	bic	r13, r14
	add	r15, r14
	mov	#1, r13
	bic	r12, r13
	mov	r14, r9
	add	100(r1), r9
	add	r13, r9
	cmp	r14, r9
	mov	r2, r12
	cmp	r14, r9
	jeq	.LBB0_92
; %bb.91:
	mov	#1, r13
	bic	r12, r13
.LBB0_92:
	mov	48(r1), r12                     ; 2-byte Folded Reload
	tst	r12
	mov	14(r1), r11                     ; 2-byte Folded Reload
	jeq	.LBB0_94
; %bb.93:
	clr	r11
.LBB0_94:
	mov	r11, r12
	inv	r12
	add	r12, r4
	cmp	r12, r4
	mov	r2, r14
	clr	r12
	sub	r11, r12
	tst	r12
	mov	r2, r15
	tst	r11
	mov	r2, r12
	rra	r12
	mov	#1, r11
	bic	r12, r11
	rra	r15
	and	#1, r15
	add	r11, r15
	mov	#1, r12
	bic	r14, r12
	sub	r15, r12
	swpb	r12
	mov.b	r12, r12
	clrc
	rrc	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	bis	#-6, r12
	cmp	r12, r5
	mov	r2, r14
	cmp	#-1, r7
	mov	r2, r15
	cmp	#-1, r7
	jeq	.LBB0_96
; %bb.95:
	rra	r15
	mov	#1, r12
	bic	r15, r12
	jmp	.LBB0_97
.LBB0_96:
	mov	#1, r12
	bic	r14, r12
.LBB0_97:
	cmp	r12, r10
	mov	r2, r14
	mov	r10, 18(r1)                     ; 2-byte Folded Spill
	mov	r10, r15
	sub	r12, r15
	inc	r15
	tst	r15
	mov	r2, r11
	rra	r11
	and	#1, r11
	mov	#1, r12
	bic	r14, r12
	mov	r9, r14
	sub	r12, r14
	add	r11, r14
	bis	r15, r14
	tst	r14
	mov	r2, r14
	rra	r14
	tst	r9
	jeq	.LBB0_99
; %bb.98:
	clr	r12
.LBB0_99:
	and	#1, r14
	mov	r12, r15
	inv	r15
	add	r15, r14
	cmp	r15, r14
	mov	r2, r15
	mov	r13, r10
	add	102(r1), r10
	cmp	r13, r10
	mov	r2, r14
	clr	r13
	sub	r12, r13
	tst	r13
	mov	r2, r13
	tst	r12
	mov	r2, r12
	rra	r12
	mov	#1, r11
	bic	r12, r11
	rra	r13
	and	#1, r13
	add	r11, r13
	mov	#1, r12
	bic	r15, r12
	sub	r13, r12
	swpb	r12
	mov.b	r12, r12
	clrc
	rrc	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	mov	r12, r13
	add	#-1, r13
	mov	r10, 14(r1)                     ; 2-byte Folded Spill
	cmp	r13, r10
	mov	r2, r15
	mov	#1, r13
	bic	r14, r13
	tst	r12
	mov	r2, r14
	rra	r14
	and	#1, r14
	clr	r10
	sub	r14, r10
	mov	r13, r8
	add	104(r1), r8
	cmp	r10, r8
	mov	r2, r11
	mov	#1, r14
	cmp	r10, r8
	jeq	.LBB0_101
; %bb.100:
	bic	r11, r14
	jmp	.LBB0_102
.LBB0_101:
	bic	r15, r14
.LBB0_102:
	tst	r12
	mov	r2, r15
	tst	r12
	jeq	.LBB0_104
; %bb.103:
	rra	r15
	mov	#1, r14
	bic	r15, r14
.LBB0_104:
	tst	r8
	jeq	.LBB0_106
; %bb.105:
	clr	r13
.LBB0_106:
	mov	r13, r15
	add	106(r1), r15
	cmp	r13, r15
	mov	#1, r12
	bic	r2, r12
	cmp	r14, r15
	mov	r2, r13
	mov	r15, 10(r1)                     ; 2-byte Folded Spill
	sub	r14, r15
	inc	r15
	tst	r15
	mov	r2, r11
	rra	r11
	and	#1, r11
	mov	#1, r14
	bic	r13, r14
	mov	r12, r10
	add	108(r1), r10
	mov	r10, r13
	sub	r14, r13
	add	r11, r13
	bis	r15, r13
	tst	r13
	mov	r2, r13
	rra	r13
	tst	r10
	jeq	.LBB0_108
; %bb.107:
	clr	r14
.LBB0_108:
	and	#1, r13
	mov	r14, r15
	inv	r15
	add	r15, r13
	cmp	r15, r13
	mov	r2, r15
	tst	r10
	jeq	.LBB0_110
; %bb.109:
	clr	r12
.LBB0_110:
	mov	r12, r4
	add	110(r1), r4
	cmp	r12, r4
	mov	r2, r13
	clr	r12
	sub	r14, r12
	tst	r12
	mov	r2, r11
	tst	r14
	mov	r2, r12
	rra	r12
	mov	#1, r14
	bic	r12, r14
	rra	r11
	and	#1, r11
	add	r14, r11
	mov	#1, r12
	bic	r15, r12
	sub	r11, r12
	swpb	r12
	mov.b	r12, r12
	clrc
	rrc	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	mov	r12, r14
	add	#-1, r14
	mov	r4, 6(r1)                       ; 2-byte Folded Spill
	cmp	r14, r4
	mov	r2, r11
	mov	#1, r14
	bic	r13, r14
	tst	r12
	mov	r2, r13
	rra	r13
	and	#1, r13
	clr	r15
	sub	r13, r15
	mov	r14, r4
	add	112(r1), r4
	cmp	r15, r4
	mov	r2, r13
	cmp	r15, r4
	jeq	.LBB0_112
; %bb.111:
	mov	#1, r15
	bic	r13, r15
	jmp	.LBB0_113
.LBB0_112:
	mov	#1, r15
	bic	r11, r15
.LBB0_113:
	tst	r12
	mov	r2, r13
	tst	r12
	jeq	.LBB0_115
; %bb.114:
	rra	r13
	mov	#1, r15
	bic	r13, r15
.LBB0_115:
	mov	r10, 8(r1)                      ; 2-byte Folded Spill
	tst	r4
	jeq	.LBB0_117
; %bb.116:
	clr	r14
.LBB0_117:
	mov	r9, 16(r1)                      ; 2-byte Folded Spill
	mov	r14, r11
	add	114(r1), r11
	cmp	r14, r11
	mov	#1, r12
	bic	r2, r12
	cmp	r15, r11
	mov	r2, r13
	mov	r11, 2(r1)                      ; 2-byte Folded Spill
	sub	r15, r11
	inc	r11
	tst	r11
	mov	r2, r10
	rra	r10
	and	#1, r10
	mov	#1, r14
	bic	r13, r14
	mov	r12, r15
	add	116(r1), r15
	mov	r15, r13
	sub	r14, r13
	add	r10, r13
	bis	r11, r13
	tst	r13
	mov	r2, r11
	rra	r11
	tst	r15
	jeq	.LBB0_119
; %bb.118:
	clr	r14
.LBB0_119:
	mov	r8, 12(r1)                      ; 2-byte Folded Spill
	and	#1, r11
	mov	r14, r13
	inv	r13
	add	r13, r11
	cmp	r13, r11
	mov	r2, r9
	tst	r15
	jeq	.LBB0_121
; %bb.120:
	clr	r12
.LBB0_121:
	mov	r12, r11
	add	118(r1), r11
	cmp	r12, r11
	mov	r2, r10
	clr	r12
	sub	r14, r12
	tst	r12
	mov	r2, r13
	tst	r14
	mov	r2, r12
	rra	r12
	mov	#1, r14
	bic	r12, r14
	rra	r13
	and	#1, r13
	add	r14, r13
	mov	#1, r12
	bic	r9, r12
	sub	r13, r12
	swpb	r12
	mov.b	r12, r12
	clrc
	rrc	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	mov	r12, r13
	add	#-1, r13
	mov	r11, 0(r1)                      ; 2-byte Folded Spill
	cmp	r13, r11
	mov	r2, r9
	mov	#1, r14
	bic	r10, r14
	tst	r12
	mov	r2, r13
	rra	r13
	and	#1, r13
	clr	r10
	sub	r13, r10
	mov	r14, r8
	add	120(r1), r8
	cmp	r10, r8
	mov	r2, r13
	cmp	r10, r8
	jeq	.LBB0_123
; %bb.122:
	mov	#1, r10
	bic	r13, r10
	jmp	.LBB0_124
.LBB0_123:
	mov	#1, r10
	bic	r9, r10
.LBB0_124:
	tst	r12
	mov	r2, r9
	tst	r12
	jeq	.LBB0_126
; %bb.125:
	rra	r9
	mov	#1, r10
	bic	r9, r10
.LBB0_126:
	mov	r4, 4(r1)                       ; 2-byte Folded Spill
	mov	r7, 20(r1)                      ; 2-byte Folded Spill
	tst	r8
	jeq	.LBB0_128
; %bb.127:
	clr	r14
.LBB0_128:
	mov	r14, r7
	add	122(r1), r7
	cmp	r14, r7
	mov	#1, r4
	bic	r2, r4
	cmp	r10, r7
	mov	r2, r13
	mov	r7, r9
	sub	r10, r9
	inc	r9
	tst	r9
	mov	r2, r10
	rra	r10
	and	#1, r10
	mov	#1, r12
	bic	r13, r12
	mov	r4, r14
	add	124(r1), r14
	mov	r14, r13
	sub	r12, r13
	add	r10, r13
	bis	r9, r13
	tst	r13
	mov	r2, r10
	rra	r10
	tst	r14
	jeq	.LBB0_130
; %bb.129:
	clr	r12
.LBB0_130:
	mov	r5, 46(r1)                      ; 2-byte Folded Spill
	and	#1, r10
	mov	r12, r13
	inv	r13
	add	r13, r10
	cmp	r13, r10
	mov	r2, r10
	mov.b	1(r6), r13
	mov	38(r1), r6                      ; 2-byte Folded Reload
	swpb	r6
	and	#256, r6
	bis	r13, r6
	clr	r13
	sub	r12, r13
	tst	r13
	mov	r2, r13
	tst	r12
	mov	r2, r12
	rra	r12
	mov	#1, r9
	bic	r12, r9
	rra	r13
	and	#1, r13
	add	r9, r13
	mov	#1, r12
	bic	r10, r12
	sub	r13, r12
	tst	r14
	jeq	.LBB0_132
; %bb.131:
	clr	r4
.LBB0_132:
	mov	r6, r13
	add	r4, r13
	cmp	r4, r13
	mov	#1, r10
	bic	r2, r10
	swpb	r12
	mov.b	r12, r12
	clrc
	rrc	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	mov	r12, r5
	add	#511, r5
	cmp	r12, r5
	mov	#1, r6
	bic	r2, r6
	cmp	r6, r10
	mov	r2, r9
	mov	r13, r11
	cmp	r5, r13
	mov	r2, r13
	cmp	r6, r10
	jeq	.LBB0_134
; %bb.133:
	and	#1, r9
	mov	r9, r13
	cmp	r12, r5
	jlo	.LBB0_135
	jmp	.LBB0_136
.LBB0_134:
	and	#1, r13
	cmp	r12, r5
	jhs	.LBB0_136
.LBB0_135:
	clr	r6
.LBB0_136:
	cmp	r4, r11
	mov	r11, r9
	mov	r10, r12
	jhs	.LBB0_138
; %bb.137:
	clr	r12
.LBB0_138:
	cmp	r6, r12
	mov	r2, r5
	xor	r12, r6
	tst	r6
	mov	36(r1), r11                     ; 2-byte Folded Reload
	mov	26(r1), r6                      ; 2-byte Folded Reload
	mov	4(r1), r4                       ; 2-byte Folded Reload
	jeq	.LBB0_140
; %bb.139:
	and	#1, r5
	mov	r5, r13
.LBB0_140:
	mov	r11, 62(r1)
	mov	34(r1), r11                     ; 2-byte Folded Reload
	mov	r11, 64(r1)
	mov	60(r1), r11                     ; 2-byte Folded Reload
	mov	r11, 66(r1)
	mov	44(r1), r11                     ; 2-byte Folded Reload
	mov	r11, 68(r1)
	mov	30(r1), r11                     ; 2-byte Folded Reload
	mov	r11, 70(r1)
	mov	r6, 72(r1)
	mov	28(r1), r11                     ; 2-byte Folded Reload
	mov	r11, 74(r1)
	mov	56(r1), r11                     ; 2-byte Folded Reload
	mov	r11, 76(r1)
	mov	52(r1), r11                     ; 2-byte Folded Reload
	mov	r11, 78(r1)
	mov	42(r1), r11                     ; 2-byte Folded Reload
	mov	r11, 80(r1)
	mov	24(r1), r11                     ; 2-byte Folded Reload
	mov	r11, 82(r1)
	mov	58(r1), r11                     ; 2-byte Folded Reload
	mov	r11, 84(r1)
	mov	50(r1), r11                     ; 2-byte Folded Reload
	mov	r11, 86(r1)
	mov	40(r1), r11                     ; 2-byte Folded Reload
	mov	r11, 88(r1)
	mov	22(r1), r11                     ; 2-byte Folded Reload
	mov	r11, 90(r1)
	mov	48(r1), r11                     ; 2-byte Folded Reload
	mov	r11, 92(r1)
	mov	46(r1), r11                     ; 2-byte Folded Reload
	mov	r11, 94(r1)
	mov	20(r1), r11                     ; 2-byte Folded Reload
	mov	r11, 96(r1)
	mov	18(r1), r11                     ; 2-byte Folded Reload
	mov	r11, 98(r1)
	mov	16(r1), r11                     ; 2-byte Folded Reload
	mov	r11, 100(r1)
	mov	14(r1), r11                     ; 2-byte Folded Reload
	mov	r11, 102(r1)
	mov	12(r1), r11                     ; 2-byte Folded Reload
	mov	r11, 104(r1)
	mov	10(r1), r11                     ; 2-byte Folded Reload
	mov	r11, 106(r1)
	mov	8(r1), r11                      ; 2-byte Folded Reload
	mov	r11, 108(r1)
	mov	6(r1), r11                      ; 2-byte Folded Reload
	mov	r11, 110(r1)
	mov	r4, 112(r1)
	mov	2(r1), r11                      ; 2-byte Folded Reload
	mov	r11, 114(r1)
	mov	r15, 116(r1)
	mov	0(r1), r15                      ; 2-byte Folded Reload
	mov	r15, 118(r1)
	mov	r8, 120(r1)
	mov	r7, 122(r1)
	mov	r14, 124(r1)
	mov	r9, 126(r1)
	mov	r10, 128(r1)
	mov	r12, 130(r1)
	clr	132(r1)
	mov	r13, 134(r1)
	mov	134(r1), r13
	mov	r13, r11
	swpb	r11
	mov	r11, r10
	sxt	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	mov	r13, r12
	bis	r10, r12
	tst	r12
	mov	r2, r12
	mov.b	r11, r11
	clrc
	rrc	r11
	rra	r11
	mov	r13, r9
	tst	r13
	mov	r2, r14
	rra	r14
	mov	#1, r13
	bic	r14, r13
	rra	r11
	tst	r10
	mov	r2, r15
	rra	r15
	mov	#1, r14
	bic	r15, r14
	rra	r11
	rra	r11
	rra	r11
	rra	r11
	mov	r10, r7
	tst	r10
	mov	r13, r15
	jeq	.LBB0_142
; %bb.141:
	mov	r14, r15
.LBB0_142:
	mov	r11, r8
	cmp	r15, r8
	mov	#1, r11
	bic	r2, r11
	rra	r12
	and	#1, r12
	cmp	r12, r7
	mov	#1, r10
	bic	r2, r10
	mov	r8, r6
	sub	r14, r6
	sub	r15, r8
	mov	r8, 50(r1)                      ; 2-byte Folded Spill
	sub	r11, r6
	mov	r6, 46(r1)                      ; 2-byte Folded Spill
	tst	r9
	mov	r2, r14
	rra	r14
	and	#1, r14
	mov	r7, r15
	sub	r14, r15
	mov	r15, 44(r1)                     ; 2-byte Folded Spill
	add	r7, r13
	mov	r7, r14
	sub	r12, r14
	mov	r14, 42(r1)                     ; 2-byte Folded Spill
	sub	r10, r7
	mov	r7, 48(r1)                      ; 2-byte Folded Spill
	clr	r12
	sub	r13, r12
	mov	r12, 40(r1)                     ; 2-byte Folded Spill
	clr	r12
	sub	r9, r12
	mov	r12, 38(r1)                     ; 2-byte Folded Spill
	add	#-1, r9
	mov	r9, 52(r1)                      ; 2-byte Folded Spill
	clr	r5
	clr	r15
	clr	r7
	clr	r8
	jmp	.LBB0_144
.LBB0_143:                              ;   in Loop: Header=BB0_144 Depth=1
	mov	42(r1), r10                     ; 2-byte Folded Reload
	and	r10, r8
	mov	48(r1), r10                     ; 2-byte Folded Reload
	and	r10, r9
	mov	46(r1), r10                     ; 2-byte Folded Reload
	and	r10, r15
	bis	r9, r15
	mov	50(r1), r10                     ; 2-byte Folded Reload
	and	r10, r11
	bis	r8, r11
	mov	r11, 4(r13)
	mov	r15, 6(r13)
	tst	r14
	mov	r2, r13
	mov	r7, r15
	sub	r14, r15
	add	r15, r12
	cmp	r15, r12
	mov	r2, r12
	cmp	r7, r15
	mov	r2, r14
	rra	r13
	mov	#1, r15
	bic	r13, r15
	sub	r15, r7
	mov	#1, r5
	bic	r14, r5
	mov	#1, r13
	bic	r12, r13
	add	r7, r5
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
	mov	60(r1), r8                      ; 2-byte Folded Reload
	add	#8, r8
	cmp	#72, r8
	mov	r5, r15
	mov	r5, r7
	jeq	.LBB0_152
.LBB0_144:                              ; =>This Inner Loop Header: Depth=1
	mov	r1, r13
	add	#62, r13
	add	r8, r13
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
	jeq	.LBB0_146
; %bb.145:                              ;   in Loop: Header=BB0_144 Depth=1
	mov	#1, r10
	bic	r14, r10
.LBB0_146:                              ;   in Loop: Header=BB0_144 Depth=1
	mov	p521_sc_n+2(r8), r9
	cmp	r9, r12
	mov	r2, 58(r1)                      ; 2-byte Folded Spill
	mov	r8, 60(r1)                      ; 2-byte Folded Spill
	mov	p521_sc_n(r8), r8
	cmp	r8, r5
	mov	#1, r6
	bic	r2, r6
	cmp	r9, r12
	mov	r6, r14
	jeq	.LBB0_148
; %bb.147:                              ;   in Loop: Header=BB0_144 Depth=1
	mov	#1, r14
	mov	r6, 56(r1)                      ; 2-byte Folded Spill
	mov	58(r1), r6                      ; 2-byte Folded Reload
	bic	r6, r14
	mov	56(r1), r6                      ; 2-byte Folded Reload
.LBB0_148:                              ;   in Loop: Header=BB0_144 Depth=1
	add	r15, r10
	cmp	r14, r10
	mov	r2, 58(r1)                      ; 2-byte Folded Spill
	cmp	r15, r10
	mov	r2, 56(r1)                      ; 2-byte Folded Spill
	mov	52(r1), r14                     ; 2-byte Folded Reload
	and	r14, r11
	sub	r8, r5
	mov	38(r1), r14                     ; 2-byte Folded Reload
	and	r14, r5
	sub	r9, r12
	bis	r11, r5
	mov	6(r13), r9
	mov	60(r1), r14                     ; 2-byte Folded Reload
	mov	p521_sc_n+6(r14), r11
	cmp	r11, r9
	mov	r2, r15
	mov	4(r13), r8
	mov	p521_sc_n+4(r14), r13
	cmp	r13, r8
	mov	#1, r10
	bic	r2, r10
	cmp	r11, r9
	mov	r10, r14
	jeq	.LBB0_150
; %bb.149:                              ;   in Loop: Header=BB0_144 Depth=1
	mov	#1, r14
	bic	r15, r14
.LBB0_150:                              ;   in Loop: Header=BB0_144 Depth=1
	mov	r9, r15
	sub	r11, r15
	sub	r10, r15
	mov	r8, r11
	sub	r13, r11
	mov	#1, r13
	mov	56(r1), r10                     ; 2-byte Folded Reload
	bic	r10, r13
	add	r13, r7
	mov	54(r1), r13                     ; 2-byte Folded Reload
	mov	60(r1), r10                     ; 2-byte Folded Reload
	add	r10, r13
	mov	r5, 0(r13)
	mov	#1, r10
	mov	58(r1), r5                      ; 2-byte Folded Reload
	bic	r5, r10
	sub	r10, r7
	sub	r6, r12
	mov	40(r1), r10                     ; 2-byte Folded Reload
	and	r10, r12
	mov	44(r1), r10                     ; 2-byte Folded Reload
	and	r10, r4
	bis	r12, r4
	mov	r4, 2(r13)
	swpb	r7
	sxt	r7
	rra	r7
	rra	r7
	rra	r7
	rra	r7
	rra	r7
	rra	r7
	rra	r7
	add	r7, r11
	cmp	r7, r11
	mov	#1, r12
	bic	r2, r12
	add	r7, r15
	add	r12, r15
	cmp	r7, r15
	mov	r2, r10
	cmp	r7, r15
	jeq	.LBB0_143
; %bb.151:                              ;   in Loop: Header=BB0_144 Depth=1
	mov	#1, r12
	bic	r10, r12
	jmp	.LBB0_143
.LBB0_152:
	mov	r1, r10
	add	#62, r10
	mov	r10, r12
	clr	r13
	mov	#72, r14
	call	#memset
	;APP
	;NO_APP
	add	#136, r1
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
	push	r5
	push	r6
	push	r7
	push	r8
	push	r9
	push	r10
	cmp	#12805, 0(r12)
	mov	r2, r15
	mov	2(r12), r14
	cmp	#18589, r14
	mov	r2, r13
	cmp	#18588, r14
	jeq	.LBB1_2
; %bb.1:
	and	#1, r13
	mov	r13, r15
	jmp	.LBB1_3
.LBB1_2:
	and	#1, r15
.LBB1_3:
	clr	r13
	mov	#-1, r14
	tst	r15
	mov	#-1, r11
	jne	.LBB1_5
; %bb.4:
	clr	r11
.LBB1_5:
	mov	4(r12), r15
	mov	r11, r10
	sub	r15, r10
	mov	r10, r9
	add	#-9329, r9
	cmp	r10, r9
	mov	r2, r7
	cmp	r15, r11
	mov	#1, r15
	mov	#1, r10
	bic	r2, r10
	mov	6(r12), r8
	mov	r11, r6
	sub	r8, r6
	sub	r10, r6
	mov	#1, r9
	bic	r7, r9
	mov	r6, r5
	add	r9, r5
	add	#23991, r5
	cmp	r6, r5
	mov	r2, r7
	cmp	r6, r5
	jeq	.LBB1_7
; %bb.6:
	mov	#1, r9
	bic	r7, r9
.LBB1_7:
	cmp	r8, r11
	mov	r2, r7
	cmp	r8, r11
	jeq	.LBB1_9
; %bb.8:
	mov	#1, r10
	bic	r7, r10
.LBB1_9:
	mov	r11, r8
	sub	r10, r8
	add	r8, r9
	cmp	r8, r9
	mov	r2, r9
	cmp	r10, r11
	mov	#1, r10
	bic	r2, r10
	sub	r10, r11
	mov	#1, r10
	bic	r9, r10
	add	r11, r10
	swpb	r10
	mov.b	r10, r10
	clrc
	rrc	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	mov	r10, r11
	add	8(r12), r11
	cmp	r10, r11
	mov	r2, r9
	cmp	#9176, r11
	mov	r2, r11
	mov	#1, r10
	bic	r9, r10
	mov	r10, r9
	add	10(r12), r9
	cmp	#17615, r9
	mov	r2, r8
	cmp	#17614, r9
	jeq	.LBB1_11
; %bb.10:
	and	#1, r8
	mov	r8, r11
	tst	r9
	jne	.LBB1_12
	jmp	.LBB1_13
.LBB1_11:
	and	#1, r11
	tst	r9
	jeq	.LBB1_13
.LBB1_12:
	clr	r10
.LBB1_13:
	tst	r10
	mov	r2, r9
	tst	r10
	jeq	.LBB1_15
; %bb.14:
	rra	r9
	mov	#1, r11
	bic	r9, r11
.LBB1_15:
	tst	r11
	mov	#-1, r11
	jne	.LBB1_17
; %bb.16:
	clr	r11
.LBB1_17:
	mov	12(r12), r10
	mov	r11, r9
	sub	r10, r9
	mov	r9, r8
	add	#-6948, r8
	cmp	r9, r8
	mov	r2, r7
	cmp	r10, r11
	mov	#1, r10
	bic	r2, r10
	mov	14(r12), r8
	mov	r11, r6
	sub	r8, r6
	sub	r10, r6
	mov	#1, r9
	bic	r7, r9
	mov	r6, r5
	add	r9, r5
	add	#7642, r5
	cmp	r6, r5
	mov	r2, r7
	cmp	r6, r5
	jeq	.LBB1_19
; %bb.18:
	mov	#1, r9
	bic	r7, r9
.LBB1_19:
	cmp	r8, r11
	mov	r2, r7
	cmp	r8, r11
	jeq	.LBB1_21
; %bb.20:
	mov	#1, r10
	bic	r7, r10
.LBB1_21:
	mov	r11, r8
	sub	r10, r8
	add	r8, r9
	cmp	r8, r9
	mov	r2, r9
	cmp	r10, r11
	mov	#1, r10
	bic	r2, r10
	sub	r10, r11
	mov	#1, r10
	bic	r9, r10
	add	r11, r10
	swpb	r10
	mov.b	r10, r10
	clrc
	rrc	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	mov	r10, r11
	add	16(r12), r11
	cmp	r10, r11
	mov	r2, r9
	cmp	#-11543, r11
	mov	r2, r11
	mov	#1, r10
	bic	r9, r10
	mov	r10, r9
	add	18(r12), r9
	cmp	#31621, r9
	mov	r2, r8
	cmp	#31620, r9
	jeq	.LBB1_23
; %bb.22:
	and	#1, r8
	mov	r8, r11
	tst	r9
	jne	.LBB1_24
	jmp	.LBB1_25
.LBB1_23:
	and	#1, r11
	tst	r9
	jeq	.LBB1_25
.LBB1_24:
	clr	r10
.LBB1_25:
	tst	r10
	mov	r2, r9
	tst	r10
	jeq	.LBB1_27
; %bb.26:
	rra	r9
	mov	#1, r11
	bic	r9, r11
.LBB1_27:
	tst	r11
	mov	#-1, r11
	jne	.LBB1_29
; %bb.28:
	clr	r11
.LBB1_29:
	mov	20(r12), r10
	mov	r11, r9
	sub	r10, r9
	mov	r9, r8
	add	#164, r8
	cmp	r9, r8
	mov	r2, r7
	cmp	r10, r11
	mov	#1, r10
	bic	r2, r10
	mov	22(r12), r8
	mov	r11, r6
	sub	r8, r6
	sub	r10, r6
	mov	#1, r9
	bic	r7, r9
	mov	r6, r5
	add	r9, r5
	add	#-16410, r5
	cmp	r6, r5
	mov	r2, r7
	cmp	r6, r5
	jeq	.LBB1_31
; %bb.30:
	mov	#1, r9
	bic	r7, r9
.LBB1_31:
	cmp	r8, r11
	mov	r2, r7
	cmp	r8, r11
	jeq	.LBB1_33
; %bb.32:
	mov	#1, r10
	bic	r7, r10
.LBB1_33:
	mov	r11, r8
	sub	r10, r8
	add	r8, r9
	cmp	r8, r9
	mov	r2, r9
	cmp	r10, r11
	mov	#1, r10
	bic	r2, r10
	sub	r10, r11
	mov	#1, r10
	bic	r9, r10
	add	r11, r10
	swpb	r10
	mov.b	r10, r10
	clrc
	rrc	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	mov	r10, r11
	add	24(r12), r11
	cmp	r10, r11
	mov	r2, r9
	cmp	#-13514, r11
	mov	r2, r11
	mov	#1, r10
	bic	r9, r10
	mov	r10, r9
	add	26(r12), r9
	cmp	#-8296, r9
	mov	r2, r8
	cmp	#-8297, r9
	jeq	.LBB1_35
; %bb.34:
	and	#1, r8
	mov	r8, r11
	tst	r9
	jne	.LBB1_36
	jmp	.LBB1_37
.LBB1_35:
	and	#1, r11
	tst	r9
	jeq	.LBB1_37
.LBB1_36:
	clr	r10
.LBB1_37:
	tst	r10
	mov	r2, r9
	tst	r10
	jeq	.LBB1_39
; %bb.38:
	rra	r9
	mov	#1, r11
	bic	r9, r11
.LBB1_39:
	tst	r11
	mov	#-1, r11
	jne	.LBB1_41
; %bb.40:
	clr	r11
.LBB1_41:
	mov	28(r12), r10
	mov	r11, r9
	sub	r10, r9
	mov	r9, r8
	add	#17345, r8
	cmp	r9, r8
	mov	r2, r7
	cmp	r10, r11
	mov	#1, r10
	bic	r2, r10
	mov	30(r12), r8
	mov	r11, r6
	sub	r8, r6
	sub	r10, r6
	mov	#1, r9
	bic	r7, r9
	mov	r6, r5
	add	r9, r5
	add	#10435, r5
	cmp	r6, r5
	mov	r2, r7
	cmp	r6, r5
	jeq	.LBB1_43
; %bb.42:
	mov	#1, r9
	bic	r7, r9
.LBB1_43:
	cmp	r8, r11
	mov	r2, r7
	cmp	r8, r11
	jeq	.LBB1_45
; %bb.44:
	mov	#1, r10
	bic	r7, r10
.LBB1_45:
	mov	r11, r8
	sub	r10, r8
	add	r8, r9
	cmp	r8, r9
	mov	r2, r9
	cmp	r10, r11
	mov	#1, r10
	bic	r2, r10
	sub	r10, r11
	mov	#1, r10
	bic	r9, r10
	add	r11, r10
	swpb	r10
	mov.b	r10, r10
	clrc
	rrc	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	mov	r10, r11
	add	32(r12), r11
	cmp	r10, r11
	mov	r2, r9
	cmp	#-2, r11
	mov	r2, r11
	mov	#1, r10
	bic	r9, r10
	mov	r10, r9
	add	34(r12), r9
	tst	r9
	jeq	.LBB1_47
; %bb.46:
	clr	r10
.LBB1_47:
	cmp	#-1, r9
	jeq	.LBB1_49
; %bb.48:
	clr	r11
	jmp	.LBB1_50
.LBB1_49:
	and	#1, r11
.LBB1_50:
	tst	r10
	mov	r2, r9
	tst	r10
	jeq	.LBB1_52
; %bb.51:
	rra	r9
	mov	#1, r11
	bic	r9, r11
.LBB1_52:
	mov	#-1, r10
	xor	36(r12), r10
	cmp	r11, r10
	mov	r2, r10
	cmp	#-1, 38(r12)
	jeq	.LBB1_54
; %bb.53:
	clr	r11
	jmp	.LBB1_55
.LBB1_54:
	mov	#1, r11
	bic	r10, r11
.LBB1_55:
	tst	r11
	mov	r2, r11
	rra	r11
	mov	#1, r10
	bic	r11, r10
	clr	r11
	sub	r10, r11
	swpb	r11
	mov.b	r11, r11
	clrc
	rrc	r11
	rra	r11
	rra	r11
	rra	r11
	rra	r11
	rra	r11
	rra	r11
	mov	r11, r10
	add	40(r12), r10
	cmp	r11, r10
	mov	#1, r11
	bic	r2, r11
	mov	r11, r10
	add	42(r12), r10
	tst	r10
	jeq	.LBB1_57
; %bb.56:
	clr	r11
.LBB1_57:
	tst	r11
	mov	r2, r10
	tst	r11
	clr	r11
	jeq	.LBB1_59
; %bb.58:
	rra	r10
	mov	#1, r11
	bic	r10, r11
.LBB1_59:
	mov	#-1, r10
	xor	44(r12), r10
	cmp	r11, r10
	mov	r2, r10
	cmp	#-1, 46(r12)
	jeq	.LBB1_61
; %bb.60:
	clr	r11
	jmp	.LBB1_62
.LBB1_61:
	mov	#1, r11
	bic	r10, r11
.LBB1_62:
	tst	r11
	mov	r2, r11
	rra	r11
	mov	#1, r10
	bic	r11, r10
	clr	r11
	sub	r10, r11
	swpb	r11
	mov.b	r11, r11
	clrc
	rrc	r11
	rra	r11
	rra	r11
	rra	r11
	rra	r11
	rra	r11
	rra	r11
	mov	r11, r10
	add	48(r12), r10
	cmp	r11, r10
	mov	#1, r11
	bic	r2, r11
	mov	r11, r10
	add	50(r12), r10
	tst	r10
	jeq	.LBB1_64
; %bb.63:
	clr	r11
.LBB1_64:
	tst	r11
	mov	r2, r10
	tst	r11
	clr	r11
	jeq	.LBB1_66
; %bb.65:
	rra	r10
	mov	#1, r11
	bic	r10, r11
.LBB1_66:
	mov	#-1, r10
	xor	52(r12), r10
	cmp	r11, r10
	mov	r2, r10
	cmp	#-1, 54(r12)
	jeq	.LBB1_68
; %bb.67:
	clr	r11
	jmp	.LBB1_69
.LBB1_68:
	mov	#1, r11
	bic	r10, r11
.LBB1_69:
	tst	r11
	mov	r2, r11
	rra	r11
	mov	#1, r10
	bic	r11, r10
	clr	r11
	sub	r10, r11
	swpb	r11
	mov.b	r11, r11
	clrc
	rrc	r11
	rra	r11
	rra	r11
	rra	r11
	rra	r11
	rra	r11
	rra	r11
	mov	r11, r10
	add	56(r12), r10
	cmp	r11, r10
	mov	#1, r11
	bic	r2, r11
	mov	r11, r10
	add	58(r12), r10
	tst	r10
	jeq	.LBB1_71
; %bb.70:
	clr	r11
.LBB1_71:
	tst	r11
	mov	r2, r10
	tst	r11
	clr	r11
	jeq	.LBB1_73
; %bb.72:
	rra	r10
	mov	#1, r11
	bic	r10, r11
.LBB1_73:
	mov	#-1, r10
	xor	60(r12), r10
	cmp	r11, r10
	mov	r2, r10
	cmp	#-1, 62(r12)
	jeq	.LBB1_75
; %bb.74:
	clr	r11
	jmp	.LBB1_76
.LBB1_75:
	mov	#1, r11
	bic	r10, r11
.LBB1_76:
	tst	r11
	mov	r2, r11
	rra	r11
	mov	#1, r10
	bic	r11, r10
	clr	r11
	sub	r10, r11
	swpb	r11
	mov.b	r11, r11
	clrc
	rrc	r11
	rra	r11
	rra	r11
	rra	r11
	rra	r11
	rra	r11
	rra	r11
	mov	r11, r10
	add	64(r12), r10
	cmp	r11, r10
	mov	r2, r9
	cmp	#256, r10
	mov	r2, r11
	mov	#1, r10
	bic	r9, r10
	mov	r10, r9
	add	66(r12), r9
	tst	r9
	mov	r2, r8
	tst	r9
	jeq	.LBB1_78
; %bb.77:
	rra	r8
	mov	#1, r11
	bic	r8, r11
	tst	r9
	jne	.LBB1_79
	jmp	.LBB1_80
.LBB1_78:
	and	#1, r11
	tst	r9
	jeq	.LBB1_80
.LBB1_79:
	clr	r10
.LBB1_80:
	tst	r10
	mov	r2, r9
	tst	r10
	jeq	.LBB1_82
; %bb.81:
	rra	r9
	mov	#1, r11
	bic	r9, r11
.LBB1_82:
	tst	r11
	jne	.LBB1_84
; %bb.83:
	clr	r14
.LBB1_84:
	cmp	68(r12), r14
	mov	r2, r11
	mov	70(r12), r12
	cmp	r12, r14
	mov	r2, r10
	cmp	r14, r12
	jeq	.LBB1_86
; %bb.85:
	mov	#1, r12
	bic	r10, r12
	tst	r14
	jge	.LBB1_87
	jmp	.LBB1_88
.LBB1_86:
	mov	#1, r12
	bic	r11, r12
	tst	r14
	jl	.LBB1_88
.LBB1_87:
	clr	r15
.LBB1_88:
	tst	r14
	jne	.LBB1_92
; %bb.89:
	tst	r14
	jeq	.LBB1_91
.LBB1_90:
	mov	r13, r12
.LBB1_91:
	pop	r10
	pop	r9
	pop	r8
	pop	r7
	pop	r6
	pop	r5
	ret
.LBB1_92:
	mov	r15, r13
	tst	r14
	jne	.LBB1_90
	jmp	.LBB1_91
.Lfunc_end1:
	.size	w_run_high, .Lfunc_end1-w_run_high
                                        ; -- End function
	.type	p521_sc_n,@object               ; @p521_sc_n
	.section	.rodata,"a",@progbits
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

	.ident	"Ubuntu clang version 18.1.3 (1ubuntu1)"
	.section	".note.GNU-stack","",@progbits
