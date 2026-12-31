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
	sub	#220, r1
	mov	r13, r6
	mov	r12, 66(r1)                     ; 2-byte Folded Spill
	mov.b	0(r6), r8
	clrc
	mov	r8, 144(r1)                     ; 2-byte Folded Spill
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
	mov.b	62(r6), r14
	swpb	r14
	mov.b	63(r6), r15
	bis	r14, r15
	mov.b	64(r6), r14
	swpb	r14
	mov	r6, 146(r1)                     ; 2-byte Folded Spill
	mov.b	65(r6), r11
	bis	r14, r11
	add	r12, r11
	mov	r11, 100(r1)                    ; 2-byte Folded Spill
	cmp	r12, r11
	mov	#1, r4
	bic	r2, r4
	add	r13, r15
	add	r4, r15
	cmp	r13, r15
	mov	r2, r12
	mov	r15, 104(r1)                    ; 2-byte Folded Spill
	cmp	r13, r15
	jeq	.LBB0_2
; %bb.1:
	mov	#1, r4
	bic	r12, r4
.LBB0_2:
	clr	r11
	mov	#18657, r12
	mov	#17552, r13
	clr	r14
	clr	r15
	call	#__mspabi_mpyll
	add	r5, r12
	cmp	r5, r12
	mov	#1, r10
	bic	r2, r10
	add	r7, r13
	add	r10, r13
	cmp	r7, r13
	mov	r2, r11
	cmp	r7, r13
	jeq	.LBB0_4
; %bb.3:
	mov	#1, r10
	bic	r11, r10
.LBB0_4:
	mov	r10, 140(r1)                    ; 2-byte Folded Spill
	mov	146(r1), r7                     ; 2-byte Folded Reload
	mov.b	60(r7), r10
	swpb	r10
	mov.b	61(r7), r11
	bis	r10, r11
	add	r12, r11
	cmp	r12, r11
	mov	r2, r10
	mov.b	58(r7), r9
	swpb	r9
	mov.b	59(r7), r12
	bis	r9, r12
	mov	#1, r9
	bic	r10, r9
	add	r13, r12
	add	r9, r12
	cmp	r13, r12
	mov	r2, r10
	cmp	r13, r12
	jeq	.LBB0_6
; %bb.5:
	mov	#1, r9
	bic	r10, r9
.LBB0_6:
	mov	146(r1), r10                    ; 2-byte Folded Reload
	mov.b	54(r10), r13
	swpb	r13
	mov.b	55(r10), r6
	bis	r13, r6
	mov.b	56(r10), r13
	swpb	r13
	mov.b	57(r10), r5
	bis	r13, r5
	add	r14, r5
	cmp	r14, r5
	mov	#1, r14
	bic	r2, r14
	add	r15, r6
	add	r14, r6
	cmp	r15, r6
	mov	r2, r13
	cmp	r15, r6
	jeq	.LBB0_8
; %bb.7:
	mov	#1, r14
	bic	r13, r14
.LBB0_8:
	mov	r14, 110(r1)                    ; 2-byte Folded Spill
	mov	r9, 112(r1)                     ; 2-byte Folded Spill
	add	r11, r4
	cmp	r11, r4
	mov	#1, r14
	bic	r2, r14
	mov	r12, r13
	mov	r14, 142(r1)                    ; 2-byte Folded Spill
	add	r14, r13
	mov	r13, 102(r1)                    ; 2-byte Folded Spill
	cmp	r12, r13
	mov	r2, r12
	mov	r4, 134(r1)                     ; 2-byte Folded Spill
	cmp	r11, r4
	jhs	.LBB0_10
; %bb.9:
	mov	#1, r13
	bic	r12, r13
	mov	r13, 142(r1)                    ; 2-byte Folded Spill
.LBB0_10:
	clr	r9
	clr	r10
	clr	r11
	mov	#-18351, r12
	mov	#30307, r13
	clr	r14
	clr	r15
	call	#__mspabi_mpyll
	mov	r13, 132(r1)                    ; 2-byte Folded Spill
	mov	r14, 130(r1)                    ; 2-byte Folded Spill
	mov	r15, 138(r1)                    ; 2-byte Folded Spill
	mov	146(r1), r7                     ; 2-byte Folded Reload
	mov.b	46(r7), r13
	swpb	r13
	mov.b	47(r7), r4
	bis	r13, r4
	add	r5, r12
	mov	r12, 94(r1)                     ; 2-byte Folded Spill
	cmp	r5, r12
	mov	r2, 136(r1)                     ; 2-byte Folded Spill
	clr	r11
	mov	#13895, r12
	mov	#-15286, r13
	clr	r14
	clr	r15
	call	#__mspabi_mpyll
	mov.b	48(r7), r11
	swpb	r11
	mov.b	49(r7), r5
	bis	r11, r5
	add	r14, r5
	cmp	r14, r5
	mov	#1, r11
	bic	r2, r11
	add	r15, r4
	add	r11, r4
	cmp	r15, r4
	mov	r2, r14
	cmp	r15, r4
	jeq	.LBB0_12
; %bb.11:
	mov	#1, r11
	bic	r14, r11
.LBB0_12:
	mov	138(r1), r10                    ; 2-byte Folded Reload
	add	r10, r13
	mov	130(r1), r14                    ; 2-byte Folded Reload
	add	r14, r12
	cmp	r14, r12
	mov	#1, r14
	bic	r2, r14
	add	r14, r13
	cmp	r10, r13
	mov	r2, r15
	cmp	r10, r13
	jeq	.LBB0_14
; %bb.13:
	mov	#1, r14
	bic	r15, r14
.LBB0_14:
	mov	r12, 92(r1)                     ; 2-byte Folded Spill
	mov	r13, 98(r1)                     ; 2-byte Folded Spill
	mov	r14, 130(r1)                    ; 2-byte Folded Spill
	mov	r11, 114(r1)                    ; 2-byte Folded Spill
	mov	#1, r13
	mov	136(r1), r12                    ; 2-byte Folded Reload
	bic	r12, r13
	mov	132(r1), r14                    ; 2-byte Folded Reload
	add	r6, r14
	add	r13, r14
	cmp	r6, r14
	mov	r2, r12
	mov	r14, 132(r1)                    ; 2-byte Folded Spill
	cmp	r6, r14
	jeq	.LBB0_16
; %bb.15:
	mov	#1, r13
	bic	r12, r13
.LBB0_16:
	mov	r13, 96(r1)                     ; 2-byte Folded Spill
	clr	r10
	clr	r11
	mov	#23087, r12
	mov	#2294, r13
	clr	r14
	clr	r15
	call	#__mspabi_mpyll
	mov	r13, 124(r1)                    ; 2-byte Folded Spill
	mov	r14, r6
	mov	r15, r7
	add	r5, r12
	mov	r12, 80(r1)                     ; 2-byte Folded Spill
	cmp	r5, r12
	mov	r2, r5
	clr	r11
	mov	#-329, r12
	mov	#-32717, r13
	clr	r14
	clr	r15
	call	#__mspabi_mpyll
	add	r6, r12
	mov	r12, 78(r1)                     ; 2-byte Folded Spill
	cmp	r6, r12
	mov	#1, r11
	bic	r2, r11
	add	r7, r13
	add	r11, r13
	cmp	r7, r13
	mov	r2, r12
	mov	r13, 82(r1)                     ; 2-byte Folded Spill
	cmp	r7, r13
	jeq	.LBB0_18
; %bb.17:
	mov	#1, r11
	bic	r12, r11
.LBB0_18:
	mov	r11, 138(r1)                    ; 2-byte Folded Spill
	mov	#1, r13
	bic	r5, r13
	mov	124(r1), r11                    ; 2-byte Folded Reload
	add	r4, r11
	add	r13, r11
	cmp	r4, r11
	mov	r2, r12
	mov	r11, 124(r1)                    ; 2-byte Folded Spill
	cmp	r4, r11
	jeq	.LBB0_20
; %bb.19:
	mov	#1, r13
	bic	r12, r13
.LBB0_20:
	mov	r13, 106(r1)                    ; 2-byte Folded Spill
	mov	146(r1), r13                    ; 2-byte Folded Reload
	mov.b	38(r13), r12
	swpb	r12
	mov.b	39(r13), r5
	bis	r12, r5
	mov.b	40(r13), r12
	swpb	r12
	mov.b	41(r13), r4
	bis	r12, r4
	add	r14, r4
	cmp	r14, r4
	mov	#1, r13
	bic	r2, r13
	add	r15, r5
	add	r13, r5
	cmp	r15, r5
	mov	r2, r12
	cmp	r15, r5
	jeq	.LBB0_22
; %bb.21:
	mov	#1, r13
	bic	r12, r13
.LBB0_22:
	mov	r13, 108(r1)                    ; 2-byte Folded Spill
	clr	r11
	mov	#27028, r12
	mov	#16592, r13
	clr	r14
	clr	r15
	call	#__mspabi_mpyll
	mov	r13, 122(r1)                    ; 2-byte Folded Spill
	mov	r14, r6
	mov	r15, r7
	and	#-4, r12
	add	r4, r12
	mov	r12, 76(r1)                     ; 2-byte Folded Spill
	cmp	r4, r12
	mov	r2, r4
	clr	r11
	mov	#30844, r12
	mov	#-20871, r13
	clr	r14
	clr	r15
	call	#__mspabi_mpyll
	mov	r14, 128(r1)                    ; 2-byte Folded Spill
	mov	r15, 126(r1)                    ; 2-byte Folded Spill
	and	#-4, r12
	add	r6, r12
	cmp	r6, r12
	mov	#1, r15
	bic	r2, r15
	add	r7, r13
	add	r15, r13
	cmp	r7, r13
	mov	r2, r14
	cmp	r7, r13
	jeq	.LBB0_24
; %bb.23:
	mov	#1, r15
	bic	r14, r15
.LBB0_24:
	mov	r15, 136(r1)                    ; 2-byte Folded Spill
	mov	#1, r15
	bic	r4, r15
	mov	122(r1), r6                     ; 2-byte Folded Reload
	add	r5, r6
	add	r15, r6
	cmp	r5, r6
	mov	r2, r14
	cmp	r5, r6
	jeq	.LBB0_26
; %bb.25:
	mov	#1, r15
	bic	r14, r15
.LBB0_26:
	mov	r15, 88(r1)                     ; 2-byte Folded Spill
	mov	146(r1), r15                    ; 2-byte Folded Reload
	mov.b	36(r15), r14
	swpb	r14
	mov.b	37(r15), r11
	bis	r14, r11
	add	r12, r11
	mov	r11, 86(r1)                     ; 2-byte Folded Spill
	cmp	r12, r11
	mov	r2, r12
	mov.b	34(r15), r14
	swpb	r14
	mov.b	35(r15), r15
	bis	r14, r15
	mov	#1, r14
	bic	r12, r14
	add	r13, r15
	add	r14, r15
	cmp	r13, r15
	mov	r2, r12
	mov	r15, 84(r1)                     ; 2-byte Folded Spill
	cmp	r13, r15
	mov	134(r1), r4                     ; 2-byte Folded Reload
	jeq	.LBB0_28
; %bb.27:
	mov	#1, r14
	bic	r12, r14
.LBB0_28:
	mov	r14, 90(r1)                     ; 2-byte Folded Spill
	clr	r11
	mov	#5, r12
	clr	r13
	clr	r14
	clr	r15
	call	#__mspabi_mpyll
	mov	r14, 120(r1)                    ; 2-byte Folded Spill
	mov	r15, 122(r1)                    ; 2-byte Folded Spill
	mov	146(r1), r10                    ; 2-byte Folded Reload
	mov.b	32(r10), r14
	swpb	r14
	mov.b	33(r10), r15
	bis	r14, r15
	add	r12, r15
	mov	128(r1), r14                    ; 2-byte Folded Reload
	add	r15, r14
	mov	r14, 128(r1)                    ; 2-byte Folded Spill
	cmp	r15, r14
	mov	r2, r14
	cmp	r12, r15
	mov	r2, r15
	mov.b	30(r10), r11
	swpb	r11
	mov.b	31(r10), r12
	bis	r11, r12
	mov	#1, r11
	bic	r15, r11
	add	r13, r12
	add	r11, r12
	mov	126(r1), r10                    ; 2-byte Folded Reload
	add	r12, r10
	mov	#1, r15
	bic	r14, r15
	add	r15, r10
	cmp	r12, r10
	mov	r2, r14
	mov	r10, 126(r1)                    ; 2-byte Folded Spill
	cmp	r12, r10
	jeq	.LBB0_30
; %bb.29:
	mov	#1, r15
	bic	r14, r15
.LBB0_30:
	cmp	r13, r12
	mov	r2, r14
	cmp	r13, r12
	mov	140(r1), r10                    ; 2-byte Folded Reload
	jeq	.LBB0_32
; %bb.31:
	mov	#1, r11
	bic	r14, r11
.LBB0_32:
	mov	r15, 116(r1)                    ; 2-byte Folded Spill
	mov	r11, 118(r1)                    ; 2-byte Folded Spill
	mov	94(r1), r14                     ; 2-byte Folded Reload
	add	r14, r10
	cmp	r14, r10
	mov	#1, r13
	bic	r2, r13
	mov	132(r1), r12                    ; 2-byte Folded Reload
	mov	r12, r15
	add	r13, r15
	mov	r15, 72(r1)                     ; 2-byte Folded Spill
	cmp	r12, r15
	mov	r2, r12
	mov	r10, 140(r1)                    ; 2-byte Folded Spill
	cmp	r14, r10
	jhs	.LBB0_34
; %bb.33:
	mov	#1, r13
	bic	r12, r13
.LBB0_34:
	mov	146(r1), r15                    ; 2-byte Folded Reload
	mov.b	52(r15), r12
	swpb	r12
	mov.b	53(r15), r10
	bis	r12, r10
	mov	92(r1), r12                     ; 2-byte Folded Reload
	add	r12, r10
	cmp	r12, r10
	mov	r2, r12
	mov.b	50(r15), r14
	swpb	r14
	mov.b	51(r15), r11
	bis	r14, r11
	mov	#1, r15
	bic	r12, r15
	mov	98(r1), r14                     ; 2-byte Folded Reload
	add	r14, r11
	add	r15, r11
	cmp	r14, r11
	mov	r2, r12
	cmp	r14, r11
	jeq	.LBB0_36
; %bb.35:
	mov	#1, r15
	bic	r12, r15
.LBB0_36:
	mov	r15, 94(r1)                     ; 2-byte Folded Spill
	mov	130(r1), r14                    ; 2-byte Folded Reload
	mov	80(r1), r15                     ; 2-byte Folded Reload
	add	r15, r14
	cmp	r15, r14
	mov	#1, r9
	bic	r2, r9
	mov	124(r1), r12                    ; 2-byte Folded Reload
	mov	r12, r8
	add	r9, r8
	mov	r8, 74(r1)                      ; 2-byte Folded Spill
	cmp	r12, r8
	mov	r2, r12
	mov	r14, 130(r1)                    ; 2-byte Folded Spill
	cmp	r15, r14
	jhs	.LBB0_38
; %bb.37:
	mov	#1, r9
	bic	r12, r9
.LBB0_38:
	mov	146(r1), r8                     ; 2-byte Folded Reload
	mov.b	44(r8), r12
	swpb	r12
	mov.b	45(r8), r14
	bis	r12, r14
	mov	78(r1), r12                     ; 2-byte Folded Reload
	add	r12, r14
	mov	r14, 80(r1)                     ; 2-byte Folded Spill
	cmp	r12, r14
	mov	r2, r14
	mov.b	42(r8), r15
	swpb	r15
	mov.b	43(r8), r12
	bis	r15, r12
	mov	#1, r8
	bic	r14, r8
	mov	82(r1), r14                     ; 2-byte Folded Reload
	add	r14, r12
	add	r8, r12
	cmp	r14, r12
	mov	r2, r15
	cmp	r14, r12
	jeq	.LBB0_40
; %bb.39:
	mov	#1, r8
	bic	r15, r8
.LBB0_40:
	mov	r8, 92(r1)                      ; 2-byte Folded Spill
	mov	138(r1), r14                    ; 2-byte Folded Reload
	mov	76(r1), r7                      ; 2-byte Folded Reload
	add	r7, r14
	cmp	r7, r14
	mov	#1, r15
	bic	r2, r15
	mov	r6, r8
	add	r15, r8
	mov	r8, 82(r1)                      ; 2-byte Folded Spill
	cmp	r6, r8
	mov	r2, r8
	mov	r14, 138(r1)                    ; 2-byte Folded Spill
	cmp	r7, r14
	jhs	.LBB0_42
; %bb.41:
	mov	#1, r15
	bic	r8, r15
.LBB0_42:
	mov	r15, 124(r1)                    ; 2-byte Folded Spill
	mov	100(r1), r14                    ; 2-byte Folded Reload
	mov	r14, r15
	add	#-25609, r15
	mov	r15, 54(r1)                     ; 2-byte Folded Spill
	cmp	r14, r15
	mov	#1, r8
	bic	r2, r8
	mov	104(r1), r14                    ; 2-byte Folded Reload
	mov	r14, r15
	add	r8, r15
	add	#28359, r15
	cmp	r14, r15
	mov	r2, r6
	mov	r15, 60(r1)                     ; 2-byte Folded Spill
	cmp	r14, r15
	jeq	.LBB0_44
; %bb.43:
	mov	#1, r8
	bic	r6, r8
.LBB0_44:
	tst	r8
	mov	r2, r5
	mov	104(r1), r15                    ; 2-byte Folded Reload
	cmp	#-28360, r15
	mov	r2, r6
	mov	100(r1), r14                    ; 2-byte Folded Reload
	cmp	#25609, r14
	mov	r2, r14
	mov	#1, r8
	cmp	#-28360, r15
	jeq	.LBB0_46
; %bb.45:
	bic	r6, r8
	jmp	.LBB0_47
.LBB0_46:
	bic	r14, r8
.LBB0_47:
	mov	r4, r14
	add	#18658, r14
	cmp	r8, r14
	mov	r2, r7
	rra	r5
	and	#1, r5
	mov	r14, r15
	sub	r5, r15
	mov	r15, 56(r1)                     ; 2-byte Folded Spill
	cmp	r14, r15
	mov	r2, r15
	cmp	r4, r14
	mov	#1, r8
	bic	r2, r8
	mov	102(r1), r6                     ; 2-byte Folded Reload
	add	r8, r6
	add	#17552, r6
	mov	#1, r4
	bic	r15, r4
	mov	r6, r15
	sub	r5, r15
	add	r4, r15
	cmp	r6, r15
	mov	r2, r14
	mov	r15, 58(r1)                     ; 2-byte Folded Spill
	cmp	r6, r15
	jeq	.LBB0_49
; %bb.48:
	mov	#1, r4
	bic	r14, r4
.LBB0_49:
	mov	102(r1), r15                    ; 2-byte Folded Reload
	cmp	r15, r6
	mov	r2, r14
	cmp	r15, r6
	jeq	.LBB0_51
; %bb.50:
	mov	#1, r8
	bic	r14, r8
.LBB0_51:
	tst	r6
	jeq	.LBB0_53
; %bb.52:
	clr	r6
	jmp	.LBB0_54
.LBB0_53:
	mov	#1, r6
	bic	r7, r6
.LBB0_54:
	mov	r8, r14
	add	#-1, r14
	mov	r14, r15
	sub	r5, r15
	add	r15, r4
	cmp	r15, r4
	mov	r2, 70(r1)                      ; 2-byte Folded Spill
	cmp	r14, r15
	mov	r2, 68(r1)                      ; 2-byte Folded Spill
	cmp	r6, r14
	mov	r2, 78(r1)                      ; 2-byte Folded Spill
	mov	136(r1), r6                     ; 2-byte Folded Reload
	mov	128(r1), r4                     ; 2-byte Folded Reload
	add	r4, r6
	cmp	r4, r6
	mov	#1, r15
	bic	r2, r15
	mov	126(r1), r7                     ; 2-byte Folded Reload
	mov	r7, r14
	add	r15, r14
	mov	r14, 76(r1)                     ; 2-byte Folded Spill
	cmp	r7, r14
	mov	r2, r14
	mov	r6, 136(r1)                     ; 2-byte Folded Spill
	cmp	r4, r6
	jhs	.LBB0_56
; %bb.55:
	mov	#1, r15
	bic	r14, r15
.LBB0_56:
	mov	r15, 128(r1)                    ; 2-byte Folded Spill
	mov	142(r1), r6                     ; 2-byte Folded Reload
	mov	112(r1), r14                    ; 2-byte Folded Reload
	add	r14, r6
	cmp	r14, r6
	mov	r2, r14
	mov	140(r1), r15                    ; 2-byte Folded Reload
	add	r15, r6
	mov	r6, 142(r1)                     ; 2-byte Folded Spill
	cmp	r15, r6
	mov	#1, r6
	bic	r2, r6
	mov	#1, r15
	bic	r14, r15
	mov	72(r1), r7                      ; 2-byte Folded Reload
	add	r7, r15
	add	r6, r15
	cmp	r7, r15
	mov	r2, r14
	mov	r15, 98(r1)                     ; 2-byte Folded Spill
	cmp	r7, r15
	jeq	.LBB0_58
; %bb.57:
	mov	#1, r6
	bic	r14, r6
.LBB0_58:
	mov	110(r1), r14                    ; 2-byte Folded Reload
	mov	96(r1), r15                     ; 2-byte Folded Reload
	add	r14, r15
	cmp	r14, r15
	mov	r2, r14
	add	r15, r13
	cmp	r15, r13
	mov	r2, r15
	add	r13, r6
	cmp	r13, r6
	mov	r2, r13
	mov	#1, r7
	bic	r15, r7
	mov	#1, r15
	bic	r14, r15
	add	r7, r15
	mov	#1, r14
	bic	r13, r14
	add	r15, r14
	add	r10, r6
	mov	r6, 132(r1)                     ; 2-byte Folded Spill
	cmp	r10, r6
	mov	#1, r15
	bic	r2, r15
	add	r11, r14
	add	r15, r14
	cmp	r11, r14
	mov	r2, r13
	mov	r14, 64(r1)                     ; 2-byte Folded Spill
	cmp	r11, r14
	jeq	.LBB0_60
; %bb.59:
	mov	#1, r15
	bic	r13, r15
.LBB0_60:
	mov	94(r1), r13                     ; 2-byte Folded Reload
	add	r13, r15
	cmp	r13, r15
	mov	r2, r13
	mov	130(r1), r14                    ; 2-byte Folded Reload
	add	r14, r15
	mov	r15, 94(r1)                     ; 2-byte Folded Spill
	cmp	r14, r15
	mov	#1, r6
	bic	r2, r6
	mov	#1, r14
	bic	r13, r14
	mov	74(r1), r15                     ; 2-byte Folded Reload
	add	r15, r14
	add	r6, r14
	cmp	r15, r14
	mov	r2, r13
	mov	r14, 140(r1)                    ; 2-byte Folded Spill
	cmp	r15, r14
	jeq	.LBB0_62
; %bb.61:
	mov	#1, r6
	bic	r13, r6
.LBB0_62:
	tst	r8
	mov	r2, r11
	mov	#1, r14
	mov	68(r1), r13                     ; 2-byte Folded Reload
	bic	r13, r14
	rra	r11
	and	#1, r11
	add	r11, r5
	sub	r5, r14
	mov	#1, r13
	mov	70(r1), r15                     ; 2-byte Folded Reload
	bic	r15, r13
	add	r14, r13
	swpb	r13
	sxt	r13
	rra	r13
	rra	r13
	rra	r13
	rra	r13
	rra	r13
	rra	r13
	rra	r13
	mov	r13, r14
	mov	142(r1), r15                    ; 2-byte Folded Reload
	add	r15, r14
	cmp	r13, r14
	mov	r2, r15
	mov	r14, r10
	add	#-18350, r10
	mov	r10, 48(r1)                     ; 2-byte Folded Spill
	cmp	r14, r10
	mov	#1, r10
	bic	r2, r10
	mov	#1, r14
	bic	r15, r14
	mov	r13, r8
	mov	98(r1), r15                     ; 2-byte Folded Reload
	add	r15, r8
	add	r14, r8
	mov	r8, r15
	add	r10, r15
	add	#30307, r15
	cmp	r8, r15
	mov	r2, r7
	mov	r15, 50(r1)                     ; 2-byte Folded Spill
	cmp	r8, r15
	jeq	.LBB0_64
; %bb.63:
	mov	#1, r10
	bic	r7, r10
.LBB0_64:
	cmp	r13, r8
	mov	r2, r7
	cmp	r13, r8
	jeq	.LBB0_66
; %bb.65:
	mov	#1, r14
	bic	r7, r14
.LBB0_66:
	mov	114(r1), r15                    ; 2-byte Folded Reload
	mov	106(r1), r8                     ; 2-byte Folded Reload
	add	r15, r8
	cmp	r15, r8
	mov	r2, r15
	add	r8, r9
	cmp	r8, r9
	mov	#1, r8
	bic	r2, r8
	mov	#1, r7
	bic	r15, r7
	add	r8, r7
	add	r9, r6
	cmp	r9, r6
	mov	#1, r5
	bic	r2, r5
	add	r7, r5
	mov	80(r1), r15                     ; 2-byte Folded Reload
	add	r15, r6
	cmp	r15, r6
	mov	#1, r8
	bic	r2, r8
	add	r12, r5
	add	r8, r5
	cmp	r12, r5
	mov	r2, r9
	cmp	r12, r5
	jeq	.LBB0_68
; %bb.67:
	mov	#1, r8
	bic	r9, r8
.LBB0_68:
	add	r13, r14
	mov	r14, r12
	add	#-1, r12
	add	r12, r10
	cmp	r12, r10
	mov	r2, 130(r1)                     ; 2-byte Folded Spill
	mov	92(r1), r12                     ; 2-byte Folded Reload
	add	r12, r8
	cmp	r12, r8
	mov	r2, r15
	mov	138(r1), r12                    ; 2-byte Folded Reload
	add	r12, r8
	mov	r8, 92(r1)                      ; 2-byte Folded Spill
	cmp	r12, r8
	mov	#1, r7
	bic	r2, r7
	mov	#1, r9
	bic	r15, r9
	mov	82(r1), r12                     ; 2-byte Folded Reload
	add	r12, r9
	add	r7, r9
	cmp	r12, r9
	mov	r2, r10
	mov	r9, 138(r1)                     ; 2-byte Folded Spill
	cmp	r12, r9
	mov	132(r1), r8                     ; 2-byte Folded Reload
	jeq	.LBB0_70
; %bb.69:
	mov	#1, r7
	bic	r10, r7
.LBB0_70:
	mov	108(r1), r12                    ; 2-byte Folded Reload
	mov	88(r1), r10                     ; 2-byte Folded Reload
	add	r12, r10
	cmp	r12, r10
	mov	r2, r15
	mov	124(r1), r12                    ; 2-byte Folded Reload
	add	r10, r12
	cmp	r10, r12
	mov	#1, r10
	bic	r2, r10
	mov	#1, r9
	bic	r15, r9
	add	r10, r9
	add	r12, r7
	cmp	r12, r7
	mov	#1, r10
	bic	r2, r10
	add	r9, r10
	mov	86(r1), r12                     ; 2-byte Folded Reload
	add	r12, r7
	cmp	r12, r7
	mov	#1, r12
	bic	r2, r12
	mov	84(r1), r9                      ; 2-byte Folded Reload
	add	r9, r10
	add	r12, r10
	cmp	r9, r10
	mov	r2, r15
	mov	r10, 62(r1)                     ; 2-byte Folded Spill
	cmp	r9, r10
	jeq	.LBB0_72
; %bb.71:
	mov	#1, r12
	bic	r15, r12
.LBB0_72:
	mov	90(r1), r15                     ; 2-byte Folded Reload
	add	r15, r12
	cmp	r15, r12
	mov	r2, r10
	mov	136(r1), r15                    ; 2-byte Folded Reload
	add	r15, r12
	cmp	r15, r12
	mov	#1, r15
	bic	r2, r15
	mov	#1, r9
	bic	r10, r9
	mov	76(r1), r4                      ; 2-byte Folded Reload
	add	r4, r9
	add	r15, r9
	cmp	r4, r9
	mov	r2, r10
	mov	r9, 136(r1)                     ; 2-byte Folded Spill
	cmp	r4, r9
	jeq	.LBB0_74
; %bb.73:
	mov	#1, r15
	bic	r10, r15
.LBB0_74:
	mov	r15, 126(r1)                    ; 2-byte Folded Spill
	mov	#1, r10
	mov	78(r1), r15                     ; 2-byte Folded Reload
	bic	r15, r10
	add	r10, r11
	clr	r10
	sub	r11, r10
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
	bis	#18350, r10
	mov	142(r1), r15                    ; 2-byte Folded Reload
	cmp	r10, r15
	mov	r2, r11
	mov	98(r1), r10                     ; 2-byte Folded Reload
	cmp	#-30308, r10
	mov	r2, r9
	cmp	#-30308, r10
	mov	r12, 90(r1)                     ; 2-byte Folded Spill
	mov	#1, r10
	jeq	.LBB0_76
; %bb.75:
	bic	r9, r10
	jmp	.LBB0_77
.LBB0_76:
	bic	r11, r10
.LBB0_77:
	mov	r8, r11
	add	#13896, r11
	mov	r11, r12
	cmp	r8, r11
	mov	#1, r11
	bic	r2, r11
	mov	64(r1), r8                      ; 2-byte Folded Reload
	mov	r8, r15
	add	r11, r15
	add	#-15286, r15
	cmp	r8, r15
	mov	r2, r9
	cmp	r8, r15
	jeq	.LBB0_79
; %bb.78:
	mov	#1, r11
	bic	r9, r11
.LBB0_79:
	cmp	r10, r12
	mov	r2, r8
	cmp	r13, r14
	mov	#1, r9
	bic	r2, r9
	add	r13, r9
	tst	r14
	mov	r2, r13
	rra	r13
	and	#1, r13
	sub	r13, r9
	tst	r11
	mov	r2, r10
	add	#-1, r11
	tst	r15
	jeq	.LBB0_81
; %bb.80:
	clr	r13
	jmp	.LBB0_82
.LBB0_81:
	mov	#1, r13
	bic	r8, r13
.LBB0_82:
	cmp	r13, r11
	mov	r2, r13
	mov	#1, r14
	mov	130(r1), r8                     ; 2-byte Folded Reload
	bic	r8, r14
	add	r14, r9
	swpb	r9
	sxt	r9
	rra	r9
	rra	r9
	rra	r9
	rra	r9
	rra	r9
	rra	r9
	rra	r9
	add	r9, r12
	mov	r12, 44(r1)                     ; 2-byte Folded Spill
	cmp	r9, r12
	mov	#1, r12
	bic	r2, r12
	add	r9, r15
	add	r12, r15
	cmp	r9, r15
	mov	r2, r14
	cmp	r9, r15
	jeq	.LBB0_84
; %bb.83:
	mov	#1, r12
	bic	r14, r12
.LBB0_84:
	add	r9, r11
	add	r11, r12
	cmp	r11, r12
	mov	r2, r14
	cmp	r9, r11
	mov	r2, r12
	rra	r10
	and	#1, r10
	mov	#1, r11
	bic	r12, r11
	sub	r10, r9
	add	r11, r9
	mov	#1, r4
	bic	r14, r4
	add	r9, r4
	swpb	r4
	sxt	r4
	rra	r4
	rra	r4
	rra	r4
	rra	r4
	rra	r4
	rra	r4
	rra	r4
	mov	r4, r14
	mov	94(r1), r11                     ; 2-byte Folded Reload
	add	r11, r14
	cmp	r4, r14
	mov	r2, r9
	mov	r14, r12
	add	#23088, r12
	mov	r12, 40(r1)                     ; 2-byte Folded Spill
	cmp	r14, r12
	mov	#1, r11
	bic	r2, r11
	mov	#1, r14
	bic	r9, r14
	mov	r4, r12
	mov	140(r1), r8                     ; 2-byte Folded Reload
	add	r8, r12
	add	r14, r12
	mov	r12, r9
	add	r11, r9
	add	#2294, r9
	cmp	r12, r9
	mov	r2, r8
	mov	r9, 42(r1)                      ; 2-byte Folded Spill
	cmp	r12, r9
	jeq	.LBB0_86
; %bb.85:
	mov	#1, r11
	bic	r8, r11
.LBB0_86:
	cmp	r4, r12
	mov	r2, r8
	cmp	r4, r12
	jeq	.LBB0_88
; %bb.87:
	mov	#1, r14
	bic	r8, r14
.LBB0_88:
	add	r4, r14
	mov	r14, r9
	add	#-1, r9
	add	r9, r11
	cmp	r9, r11
	mov	r2, 114(r1)                     ; 2-byte Folded Spill
	mov	#1, r9
	bic	r13, r9
	add	r9, r10
	mov	r6, r11
	add	#-328, r11
	cmp	r6, r11
	mov	#1, r13
	bic	r2, r13
	mov	r5, r12
	add	r13, r12
	add	#-32717, r12
	cmp	r5, r12
	mov	r2, r9
	cmp	r5, r12
	jeq	.LBB0_90
; %bb.89:
	mov	#1, r13
	bic	r9, r13
.LBB0_90:
	clr	r9
	sub	r10, r9
	swpb	r9
	mov.b	r9, r9
	clrc
	rrc	r9
	rra	r9
	rra	r9
	rra	r9
	rra	r9
	rra	r9
	rra	r9
	bis	#-23088, r9
	mov	94(r1), r10                     ; 2-byte Folded Reload
	cmp	r9, r10
	mov	r2, r9
	mov	140(r1), r10                    ; 2-byte Folded Reload
	cmp	#-2295, r10
	mov	r2, r8
	cmp	#-2295, r10
	jeq	.LBB0_92
; %bb.91:
	mov	#1, r10
	bic	r8, r10
	jmp	.LBB0_93
.LBB0_92:
	mov	#1, r10
	bic	r9, r10
.LBB0_93:
	mov	r15, 46(r1)                     ; 2-byte Folded Spill
	cmp	r10, r11
	mov	r2, r10
	tst	r13
	mov	r2, r9
	add	#-1, r13
	tst	r12
	mov	r7, 130(r1)                     ; 2-byte Folded Spill
	mov	r6, 96(r1)                      ; 2-byte Folded Spill
	mov	r5, 52(r1)                      ; 2-byte Folded Spill
	jeq	.LBB0_95
; %bb.94:
	clr	r8
	jmp	.LBB0_96
.LBB0_95:
	mov	#1, r8
	bic	r10, r8
.LBB0_96:
	cmp	r8, r13
	mov	r2, r10
	rra	r9
	mov	#1, r8
	bic	r10, r8
	and	#1, r9
	add	r9, r8
	clr	r10
	sub	r8, r10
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
	mov	r10, r8
	add	#-27029, r8
	cmp	r10, r8
	mov	r2, r10
	mov	92(r1), r7                      ; 2-byte Folded Reload
	cmp	r8, r7
	mov	r2, r6
	mov	#1, r8
	bic	r10, r8
	mov	r8, r7
	add	#-16593, r7
	mov	138(r1), r10                    ; 2-byte Folded Reload
	cmp	r7, r10
	mov	r2, r5
	mov	#1, r15
	cmp	r7, r10
	jeq	.LBB0_98
; %bb.97:
	bic	r5, r15
	tst	r7
	jne	.LBB0_99
	jmp	.LBB0_100
.LBB0_98:
	bic	r6, r15
	tst	r7
	jeq	.LBB0_100
.LBB0_99:
	clr	r8
.LBB0_100:
	mov	r11, 86(r1)                     ; 2-byte Folded Spill
	tst	r8
	mov	r2, r7
	tst	r8
	jeq	.LBB0_102
; %bb.101:
	rra	r7
	mov	#1, r15
	bic	r7, r15
.LBB0_102:
	mov	r15, 124(r1)                    ; 2-byte Folded Spill
	mov	r12, 88(r1)                     ; 2-byte Folded Spill
	mov	146(r1), r7                     ; 2-byte Folded Reload
	mov.b	26(r7), r8
	swpb	r8
	mov.b	27(r7), r12
	bis	r8, r12
	mov.b	28(r7), r8
	swpb	r8
	mov.b	29(r7), r11
	bis	r8, r11
	mov	120(r1), r10                    ; 2-byte Folded Reload
	mov	118(r1), r7                     ; 2-byte Folded Reload
	add	r10, r7
	mov	116(r1), r6                     ; 2-byte Folded Reload
	add	r7, r6
	cmp	r7, r6
	mov	r2, r8
	cmp	r10, r7
	mov	r2, r7
	mov	128(r1), r15                    ; 2-byte Folded Reload
	add	r6, r15
	cmp	r6, r15
	mov	r2, r6
	mov	#1, r5
	bic	r7, r5
	mov	122(r1), r10                    ; 2-byte Folded Reload
	add	r5, r10
	mov	#1, r7
	bic	r8, r7
	add	r10, r7
	mov	#1, r8
	bic	r6, r8
	add	r7, r8
	mov	126(r1), r10                    ; 2-byte Folded Reload
	add	r15, r10
	cmp	r15, r10
	mov	r2, r7
	add	r10, r11
	mov	r11, 126(r1)                    ; 2-byte Folded Spill
	cmp	r10, r11
	mov	r2, r6
	mov	#1, r5
	bic	r7, r5
	add	r8, r5
	mov	#1, r15
	bic	r6, r15
	add	r5, r12
	add	r15, r12
	cmp	r5, r12
	mov	r2, r8
	mov	r12, 128(r1)                    ; 2-byte Folded Spill
	cmp	r5, r12
	jeq	.LBB0_104
; %bb.103:
	mov	#1, r15
	bic	r8, r15
.LBB0_104:
	cmp	r4, r14
	mov	#1, r8
	bic	r2, r8
	add	r4, r8
	tst	r14
	mov	r2, r12
	rra	r12
	and	#1, r12
	sub	r12, r8
	mov	#1, r12
	mov	114(r1), r14                    ; 2-byte Folded Reload
	bic	r14, r12
	add	r8, r12
	swpb	r12
	sxt	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	mov	86(r1), r14                     ; 2-byte Folded Reload
	add	r12, r14
	mov	r14, 86(r1)                     ; 2-byte Folded Spill
	cmp	r12, r14
	mov	#1, r14
	bic	r2, r14
	mov	88(r1), r8                      ; 2-byte Folded Reload
	add	r12, r8
	add	r14, r8
	cmp	r12, r8
	mov	r2, r11
	mov	r8, 88(r1)                      ; 2-byte Folded Spill
	cmp	r12, r8
	mov	130(r1), r8                     ; 2-byte Folded Reload
	jeq	.LBB0_106
; %bb.105:
	mov	#1, r14
	bic	r11, r14
.LBB0_106:
	add	r12, r13
	add	r13, r14
	cmp	r13, r14
	mov	r2, r14
	cmp	r12, r13
	mov	r2, r13
	sub	r9, r12
	mov	#1, r11
	bic	r13, r11
	add	r12, r11
	mov	#1, r12
	bic	r14, r12
	add	r11, r12
	swpb	r12
	sxt	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	mov	r12, r13
	mov	92(r1), r14                     ; 2-byte Folded Reload
	add	r14, r13
	cmp	r12, r13
	mov	r2, r9
	mov	r13, r14
	add	#27029, r14
	mov	r14, 36(r1)                     ; 2-byte Folded Spill
	cmp	r13, r14
	mov	#1, r14
	bic	r2, r14
	mov	#1, r11
	bic	r9, r11
	mov	r12, r13
	mov	138(r1), r9                     ; 2-byte Folded Reload
	add	r9, r13
	add	r11, r13
	mov	r13, r7
	add	r14, r7
	add	#16592, r7
	cmp	r13, r7
	mov	r2, r9
	mov	r7, 38(r1)                      ; 2-byte Folded Spill
	cmp	r13, r7
	jeq	.LBB0_108
; %bb.107:
	mov	#1, r14
	bic	r9, r14
.LBB0_108:
	cmp	r12, r13
	mov	r2, r9
	cmp	r12, r13
	jeq	.LBB0_110
; %bb.109:
	mov	#1, r11
	bic	r9, r11
.LBB0_110:
	mov	146(r1), r13                    ; 2-byte Folded Reload
	mov.b	24(r13), r9
	swpb	r9
	mov.b	25(r13), r5
	mov	r8, r4
	add	#30845, r4
	cmp	r8, r4
	mov	#1, r13
	bic	r2, r13
	mov	62(r1), r7                      ; 2-byte Folded Reload
	mov	r7, r6
	add	r13, r6
	add	#-20871, r6
	cmp	r7, r6
	mov	r2, r8
	cmp	r7, r6
	jeq	.LBB0_112
; %bb.111:
	mov	#1, r13
	bic	r8, r13
.LBB0_112:
	mov	r11, 118(r1)                    ; 2-byte Folded Spill
	mov	146(r1), r8                     ; 2-byte Folded Reload
	mov.b	22(r8), r7
	bis	r9, r5
	mov	124(r1), r11                    ; 2-byte Folded Reload
	cmp	r11, r4
	mov	r2, r8
	tst	r13
	mov	r2, r10
	add	#-1, r13
	tst	r6
	mov	r6, 82(r1)                      ; 2-byte Folded Spill
	mov	r4, 80(r1)                      ; 2-byte Folded Spill
	jeq	.LBB0_114
; %bb.113:
	clr	r9
	jmp	.LBB0_115
.LBB0_114:
	mov	#1, r9
	bic	r8, r9
.LBB0_115:
	swpb	r7
	mov	146(r1), r8                     ; 2-byte Folded Reload
	mov.b	23(r8), r11
	mov	r11, 124(r1)                    ; 2-byte Folded Spill
	cmp	r9, r13
	mov	r2, r6
	mov	126(r1), r8                     ; 2-byte Folded Reload
	inc	r8
	tst	r8
	mov	r2, r4
	rra	r4
	and	#1, r4
	mov	128(r1), r9                     ; 2-byte Folded Reload
	add	r9, r4
	mov	r8, 122(r1)                     ; 2-byte Folded Spill
	mov	r8, r9
	mov	r4, 120(r1)                     ; 2-byte Folded Spill
	bis	r4, r9
	tst	r9
	mov	r2, r9
	mov	r2, r11
	add	r15, r5
	mov	r5, 84(r1)                      ; 2-byte Folded Spill
	cmp	r15, r5
	mov	r2, r15
	rra	r10
	and	#1, r10
	mov	#1, r5
	bic	r6, r5
	mov	r10, 112(r1)                    ; 2-byte Folded Spill
	add	r10, r5
	clr	r6
	sub	r5, r6
	swpb	r6
	mov.b	r6, r6
	clrc
	rrc	r6
	rra	r6
	rra	r6
	rra	r6
	rra	r6
	rra	r6
	rra	r6
	bis	#-6, r6
	mov	90(r1), r8                      ; 2-byte Folded Reload
	cmp	r6, r8
	mov	r2, r5
	mov	136(r1), r8                     ; 2-byte Folded Reload
	cmp	#-1, r8
	mov	r2, r4
	cmp	#-1, r8
	jeq	.LBB0_117
; %bb.116:
	rra	r4
	mov	#1, r6
	bic	r4, r6
	jmp	.LBB0_118
.LBB0_117:
	mov	#1, r6
	bic	r5, r6
.LBB0_118:
	mov	r7, r4
	mov	124(r1), r10                    ; 2-byte Folded Reload
	bis	r10, r4
	mov	122(r1), r10                    ; 2-byte Folded Reload
	cmp	r6, r10
	mov	r2, r7
	rra	r11
	and	#1, r11
	add	#-1, r11
	mov	120(r1), r10                    ; 2-byte Folded Reload
	tst	r10
	mov	84(r1), r10                     ; 2-byte Folded Reload
	jeq	.LBB0_120
; %bb.119:
	clr	r6
	jmp	.LBB0_121
.LBB0_120:
	mov	#1, r6
	bic	r7, r6
.LBB0_121:
	cmp	r6, r11
	mov	r2, r7
	rra	r9
	mov	#1, r8
	bic	r9, r8
	mov	#1, r9
	bic	r7, r9
	mov	r8, 22(r1)                      ; 2-byte Folded Spill
	add	r8, r9
	clr	r7
	sub	r9, r7
	swpb	r7
	mov.b	r7, r7
	clrc
	rrc	r7
	rra	r7
	rra	r7
	rra	r7
	rra	r7
	rra	r7
	rra	r7
	mov	r7, r9
	add	#-1, r9
	cmp	r9, r10
	mov	r2, r5
	mov	#1, r6
	bic	r15, r6
	add	r6, r4
	tst	r7
	mov	r2, r15
	rra	r15
	and	#1, r15
	clr	r9
	sub	r15, r9
	cmp	r9, r4
	mov	r2, r15
	cmp	r9, r4
	jeq	.LBB0_123
; %bb.122:
	mov	#1, r9
	bic	r15, r9
	jmp	.LBB0_124
.LBB0_123:
	mov	#1, r9
	bic	r5, r9
.LBB0_124:
	mov	r11, 68(r1)                     ; 2-byte Folded Spill
	tst	r7
	mov	r2, r15
	tst	r7
	jeq	.LBB0_126
; %bb.125:
	rra	r15
	mov	#1, r9
	bic	r15, r9
.LBB0_126:
	mov	118(r1), r15                    ; 2-byte Folded Reload
	add	r12, r15
	mov	r15, 118(r1)                    ; 2-byte Folded Spill
	add	#-1, r15
	add	r15, r14
	cmp	r15, r14
	mov	r2, 110(r1)                     ; 2-byte Folded Spill
	mov	146(r1), r8                     ; 2-byte Folded Reload
	mov.b	18(r8), r14
	swpb	r14
	mov.b	19(r8), r11
	bis	r14, r11
	mov.b	20(r8), r14
	swpb	r14
	mov.b	21(r8), r7
	bis	r14, r7
	mov.b	16(r8), r15
	swpb	r15
	mov.b	17(r8), r10
	mov.b	14(r8), r8
	tst	r4
	jeq	.LBB0_128
; %bb.127:
	clr	r6
.LBB0_128:
	swpb	r8
	mov	146(r1), r14                    ; 2-byte Folded Reload
	mov.b	15(r14), r14
	bis	r15, r10
	add	r6, r7
	cmp	r6, r7
	mov	#1, r5
	bic	r2, r5
	add	r5, r11
	mov	r7, r15
	inc	r15
	tst	r15
	mov	r2, r6
	rra	r6
	and	#1, r6
	add	r11, r6
	mov	r15, 116(r1)                    ; 2-byte Folded Spill
	mov	r6, 114(r1)                     ; 2-byte Folded Spill
	bis	r6, r15
	tst	r15
	mov	r2, r6
	mov	r2, r15
	mov	r11, 78(r1)                     ; 2-byte Folded Spill
	tst	r11
	jeq	.LBB0_130
; %bb.129:
	clr	r5
.LBB0_130:
	bis	r14, r8
	add	r5, r10
	cmp	r5, r10
	mov	r2, r14
	mov	116(r1), r11                    ; 2-byte Folded Reload
	cmp	r9, r11
	mov	r2, r9
	rra	r15
	and	#1, r15
	add	#-1, r15
	mov	114(r1), r11                    ; 2-byte Folded Reload
	tst	r11
	mov	r4, 124(r1)                     ; 2-byte Folded Spill
	mov	r7, 34(r1)                      ; 2-byte Folded Spill
	jeq	.LBB0_132
; %bb.131:
	clr	r5
	jmp	.LBB0_133
.LBB0_132:
	mov	#1, r5
	bic	r9, r5
.LBB0_133:
	cmp	r5, r15
	mov	r2, r9
	rra	r6
	mov	#1, r11
	bic	r6, r11
	mov	#1, r5
	bic	r9, r5
	mov	r11, 20(r1)                     ; 2-byte Folded Spill
	add	r11, r5
	clr	r6
	sub	r5, r6
	swpb	r6
	mov.b	r6, r6
	clrc
	rrc	r6
	rra	r6
	rra	r6
	rra	r6
	rra	r6
	rra	r6
	rra	r6
	mov	r6, r9
	add	#-1, r9
	cmp	r9, r10
	mov	r2, r5
	mov	#1, r9
	bic	r14, r9
	add	r9, r8
	tst	r6
	mov	r2, r14
	rra	r14
	and	#1, r14
	clr	r7
	sub	r14, r7
	cmp	r7, r8
	mov	r2, r4
	cmp	r7, r8
	jeq	.LBB0_135
; %bb.134:
	mov	#1, r7
	bic	r4, r7
	jmp	.LBB0_136
.LBB0_135:
	mov	#1, r7
	bic	r5, r7
.LBB0_136:
	mov	80(r1), r11                     ; 2-byte Folded Reload
	mov	118(r1), r14                    ; 2-byte Folded Reload
	tst	r6
	mov	r2, r5
	tst	r6
	jeq	.LBB0_138
; %bb.137:
	rra	r5
	mov	#1, r7
	bic	r5, r7
.LBB0_138:
	mov	r7, 106(r1)                     ; 2-byte Folded Spill
	mov	r10, 118(r1)                    ; 2-byte Folded Spill
	cmp	r12, r14
	mov	#1, r7
	bic	r2, r7
	add	r12, r7
	tst	r14
	mov	r2, r12
	rra	r12
	and	#1, r12
	sub	r12, r7
	mov	#1, r12
	mov	110(r1), r14                    ; 2-byte Folded Reload
	bic	r14, r12
	add	r7, r12
	swpb	r12
	sxt	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	add	r12, r11
	mov	r11, 80(r1)                     ; 2-byte Folded Spill
	cmp	r12, r11
	mov	#1, r11
	bic	r2, r11
	mov	82(r1), r6                      ; 2-byte Folded Reload
	add	r12, r6
	add	r11, r6
	cmp	r12, r6
	mov	r2, r7
	cmp	r12, r6
	jeq	.LBB0_140
; %bb.139:
	mov	#1, r11
	bic	r7, r11
.LBB0_140:
	mov	r15, 24(r1)                     ; 2-byte Folded Spill
	add	r12, r13
	add	r13, r11
	cmp	r13, r11
	mov	r2, r7
	cmp	r12, r13
	mov	r2, r13
	mov	112(r1), r14                    ; 2-byte Folded Reload
	sub	r14, r12
	mov	#1, r10
	bic	r13, r10
	add	r12, r10
	mov	#1, r11
	bic	r7, r11
	add	r10, r11
	swpb	r11
	sxt	r11
	rra	r11
	rra	r11
	rra	r11
	rra	r11
	rra	r11
	rra	r11
	rra	r11
	mov	r11, r10
	mov	90(r1), r12                     ; 2-byte Folded Reload
	add	r12, r10
	cmp	r11, r10
	mov	#1, r13
	bic	r2, r13
	mov	r11, r7
	mov	136(r1), r12                    ; 2-byte Folded Reload
	add	r12, r7
	add	r13, r7
	cmp	r11, r7
	mov	r2, r12
	cmp	r11, r7
	jeq	.LBB0_142
; %bb.141:
	mov	#1, r13
	bic	r12, r13
.LBB0_142:
	mov	r8, 76(r1)                      ; 2-byte Folded Spill
	mov	r10, r15
	add	#6, r15
	cmp	r10, r15
	mov	#1, r12
	bic	r2, r12
	mov	r7, r14
	add	r12, r14
	mov	r14, 30(r1)                     ; 2-byte Folded Spill
	cmp	r7, r14
	mov	r2, r7
	mov	r15, 26(r1)                     ; 2-byte Folded Spill
	cmp	r10, r15
	jhs	.LBB0_144
; %bb.143:
	mov	#1, r12
	bic	r7, r12
.LBB0_144:
	mov	146(r1), r8                     ; 2-byte Folded Reload
	mov.b	10(r8), r10
	swpb	r10
	mov.b	11(r8), r4
	bis	r10, r4
	mov.b	12(r8), r10
	swpb	r10
	mov.b	13(r8), r15
	bis	r10, r15
	mov.b	8(r8), r10
	swpb	r10
	mov.b	9(r8), r5
	mov.b	6(r8), r14
	mov	76(r1), r8                      ; 2-byte Folded Reload
	tst	r8
	jeq	.LBB0_146
; %bb.145:
	clr	r9
.LBB0_146:
	swpb	r14
	mov	146(r1), r8                     ; 2-byte Folded Reload
	mov.b	7(r8), r7
	mov	r5, r8
	bis	r10, r8
	add	r9, r15
	cmp	r9, r15
	mov	#1, r9
	bic	r2, r9
	add	r9, r4
	mov	r15, 32(r1)                     ; 2-byte Folded Spill
	mov	r15, r10
	inc	r10
	tst	r10
	mov	r2, r15
	rra	r15
	and	#1, r15
	add	r4, r15
	mov	r10, 110(r1)                    ; 2-byte Folded Spill
	mov	r15, 108(r1)                    ; 2-byte Folded Spill
	bis	r15, r10
	tst	r10
	mov	r2, r10
	mov	r2, r5
	mov	r4, 74(r1)                      ; 2-byte Folded Spill
	tst	r4
	jeq	.LBB0_148
; %bb.147:
	clr	r9
.LBB0_148:
	mov	r14, r15
	bis	r7, r15
	add	r9, r8
	cmp	r9, r8
	mov	r2, r9
	mov	110(r1), r14                    ; 2-byte Folded Reload
	mov	106(r1), r7                     ; 2-byte Folded Reload
	cmp	r7, r14
	mov	r2, r14
	rra	r5
	and	#1, r5
	add	#-1, r5
	mov	108(r1), r7                     ; 2-byte Folded Reload
	tst	r7
	mov	r6, 82(r1)                      ; 2-byte Folded Spill
	mov	r15, r4
	jeq	.LBB0_150
; %bb.149:
	clr	r7
	jmp	.LBB0_151
.LBB0_150:
	mov	#1, r7
	bic	r14, r7
.LBB0_151:
	cmp	r7, r5
	mov	r2, r14
	rra	r10
	mov	#1, r15
	bic	r10, r15
	mov	#1, r10
	bic	r14, r10
	mov	r15, 14(r1)                     ; 2-byte Folded Spill
	add	r15, r10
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
	mov	r14, r10
	add	#-1, r10
	cmp	r10, r8
	mov	r2, r7
	mov	#1, r10
	bic	r9, r10
	mov	r4, r15
	add	r10, r15
	tst	r14
	mov	r2, r9
	rra	r9
	and	#1, r9
	clr	r4
	sub	r9, r4
	cmp	r4, r15
	mov	r2, r6
	mov	#1, r9
	cmp	r4, r15
	jeq	.LBB0_153
; %bb.152:
	bic	r6, r9
	tst	r14
	mov	r2, r7
	tst	r14
	jne	.LBB0_154
	jmp	.LBB0_155
.LBB0_153:
	bic	r7, r9
	tst	r14
	mov	r2, r7
	tst	r14
	jeq	.LBB0_155
.LBB0_154:
	rra	r7
	mov	#1, r9
	bic	r7, r9
.LBB0_155:
	mov	r5, 18(r1)                      ; 2-byte Folded Spill
	add	r11, r13
	mov	r13, r14
	add	#-1, r14
	add	r14, r12
	cmp	r14, r12
	mov	r2, 10(r1)                      ; 2-byte Folded Spill
	mov	146(r1), r14                    ; 2-byte Folded Reload
	mov.b	2(r14), r12
	swpb	r12
	mov.b	3(r14), r6
	bis	r12, r6
	mov.b	4(r14), r12
	swpb	r12
	mov.b	5(r14), r14
	bis	r12, r14
	mov	144(r1), r12                    ; 2-byte Folded Reload
	swpb	r12
	mov	r12, 144(r1)                    ; 2-byte Folded Spill
	tst	r15
	jeq	.LBB0_157
; %bb.156:
	clr	r10
.LBB0_157:
	mov	146(r1), r12                    ; 2-byte Folded Reload
	mov.b	1(r12), r7
	mov	144(r1), r12                    ; 2-byte Folded Reload
	and	#256, r12
	mov	r12, 144(r1)                    ; 2-byte Folded Spill
	add	r10, r14
	cmp	r10, r14
	mov	#1, r10
	bic	r2, r10
	add	r10, r6
	mov	r14, r4
	inc	r4
	tst	r4
	mov	r2, r5
	rra	r5
	and	#1, r5
	mov	r6, 106(r1)                     ; 2-byte Folded Spill
	add	r6, r5
	mov	r4, r12
	bis	r5, r12
	tst	r12
	mov	r2, r12
	mov	r2, r6
	mov	r4, 72(r1)                      ; 2-byte Folded Spill
	cmp	r9, r4
	mov	r2, r9
	rra	r12
	and	#1, r12
	add	#-1, r12
	mov	r5, 70(r1)                      ; 2-byte Folded Spill
	tst	r5
	mov	r14, 28(r1)                     ; 2-byte Folded Spill
	jeq	.LBB0_159
; %bb.158:
	clr	r4
	jmp	.LBB0_160
.LBB0_159:
	mov	#1, r4
	bic	r9, r4
.LBB0_160:
	mov	r15, 112(r1)                    ; 2-byte Folded Spill
	mov	r8, 146(r1)                     ; 2-byte Folded Spill
	mov	144(r1), r14                    ; 2-byte Folded Reload
	bis	r7, r14
	mov	r14, 144(r1)                    ; 2-byte Folded Spill
	mov	r12, 16(r1)                     ; 2-byte Folded Spill
	cmp	r4, r12
	mov	r2, r9
	mov	106(r1), r14                    ; 2-byte Folded Reload
	tst	r14
	jeq	.LBB0_162
; %bb.161:
	clr	r10
.LBB0_162:
	mov	144(r1), r14                    ; 2-byte Folded Reload
	add	r10, r14
	cmp	r10, r14
	mov	r2, r7
	rra	r6
	mov	#1, r15
	bic	r6, r15
	mov	#1, r12
	bic	r7, r12
	mov	#1, r7
	bic	r9, r7
	mov	r15, 12(r1)                     ; 2-byte Folded Spill
	add	r15, r7
	clr	r9
	sub	r7, r9
	swpb	r9
	mov.b	r9, r9
	clrc
	rrc	r9
	rra	r9
	rra	r9
	rra	r9
	rra	r9
	rra	r9
	rra	r9
	mov	r9, r6
	add	#511, r6
	cmp	r9, r6
	mov	#1, r7
	bic	r2, r7
	cmp	r7, r12
	mov	r2, r4
	mov	r14, r8
	cmp	r6, r14
	mov	r2, r5
	mov	r12, r15
	cmp	r7, r12
	jeq	.LBB0_164
; %bb.163:
	and	#1, r4
	mov	r4, r5
	jmp	.LBB0_165
.LBB0_164:
	and	#1, r5
.LBB0_165:
	mov	r5, 144(r1)                     ; 2-byte Folded Spill
	cmp	r9, r6
	mov	r15, r5
	mov	16(r1), r12                     ; 2-byte Folded Reload
	jhs	.LBB0_167
; %bb.166:
	clr	r7
.LBB0_167:
	mov	r8, r9
	cmp	r10, r9
	mov	r5, r4
	mov	142(r1), r6                     ; 2-byte Folded Reload
	jhs	.LBB0_169
; %bb.168:
	clr	r4
.LBB0_169:
	cmp	r7, r4
	mov	r2, r10
	xor	r4, r7
	tst	r7
	mov	76(r1), r8                      ; 2-byte Folded Reload
	jeq	.LBB0_171
; %bb.170:
	and	#1, r10
	mov	r10, 144(r1)                    ; 2-byte Folded Spill
.LBB0_171:
	cmp	r11, r13
	mov	#1, r10
	bic	r2, r10
	add	r11, r10
	tst	r13
	mov	r2, r13
	rra	r13
	and	#1, r13
	sub	r13, r10
	mov	#1, r13
	mov	10(r1), r14                     ; 2-byte Folded Reload
	bic	r14, r13
	add	r10, r13
	swpb	r13
	sxt	r13
	rra	r13
	rra	r13
	rra	r13
	rra	r13
	rra	r13
	rra	r13
	rra	r13
	mov	122(r1), r14                    ; 2-byte Folded Reload
	add	r13, r14
	mov	r14, 122(r1)                    ; 2-byte Folded Spill
	cmp	r13, r14
	mov	#1, r14
	bic	r2, r14
	mov	120(r1), r10                    ; 2-byte Folded Reload
	add	r13, r10
	add	r14, r10
	cmp	r13, r10
	mov	r2, r11
	mov	r10, 120(r1)                    ; 2-byte Folded Spill
	cmp	r13, r10
	jeq	.LBB0_173
; %bb.172:
	mov	#1, r14
	bic	r11, r14
.LBB0_173:
	mov	68(r1), r10                     ; 2-byte Folded Reload
	add	r13, r10
	add	r10, r14
	cmp	r10, r14
	mov	r2, r11
	cmp	r13, r10
	mov	r2, r14
	mov	22(r1), r10                     ; 2-byte Folded Reload
	sub	r10, r13
	mov	#1, r10
	bic	r14, r10
	add	r13, r10
	mov	#1, r14
	bic	r11, r14
	add	r10, r14
	swpb	r14
	sxt	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	mov	84(r1), r13                     ; 2-byte Folded Reload
	mov	r13, r15
	add	r14, r15
	cmp	r13, r15
	mov	#1, r11
	bic	r2, r11
	mov	124(r1), r10                    ; 2-byte Folded Reload
	mov	r10, r7
	add	r14, r7
	add	r11, r7
	cmp	r10, r7
	mov	r2, r13
	cmp	r10, r7
	jeq	.LBB0_175
; %bb.174:
	mov	#1, r11
	bic	r13, r11
.LBB0_175:
	inc	r15
	tst	r15
	mov	r2, r13
	rra	r13
	and	#1, r13
	add	r13, r7
	mov	r15, 10(r1)                     ; 2-byte Folded Spill
	mov	r15, r13
	bis	r7, r13
	tst	r13
	mov	r2, r13
	add	r14, r11
	rra	r13
	and	#1, r13
	mov	r11, r10
	add	#-1, r10
	add	r10, r13
	cmp	r10, r13
	mov	r2, r13
	cmp	r14, r11
	mov	#1, r10
	bic	r2, r10
	add	r14, r10
	tst	r11
	mov	r2, r14
	rra	r14
	and	#1, r14
	sub	r14, r10
	mov	#1, r14
	bic	r13, r14
	add	r10, r14
	swpb	r14
	sxt	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	mov	116(r1), r13                    ; 2-byte Folded Reload
	add	r14, r13
	mov	r13, 116(r1)                    ; 2-byte Folded Spill
	cmp	r14, r13
	mov	#1, r13
	bic	r2, r13
	mov	114(r1), r10                    ; 2-byte Folded Reload
	add	r14, r10
	add	r13, r10
	cmp	r14, r10
	mov	r2, r11
	mov	r10, 114(r1)                    ; 2-byte Folded Spill
	cmp	r14, r10
	jeq	.LBB0_177
; %bb.176:
	mov	#1, r13
	bic	r11, r13
.LBB0_177:
	mov	24(r1), r15                     ; 2-byte Folded Reload
	add	r14, r15
	add	r15, r13
	cmp	r15, r13
	mov	r2, r13
	cmp	r14, r15
	mov	r2, r15
	mov	20(r1), r11                     ; 2-byte Folded Reload
	sub	r11, r14
	mov	#1, r11
	bic	r15, r11
	add	r14, r11
	mov	#1, r14
	bic	r13, r14
	add	r11, r14
	swpb	r14
	sxt	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	mov	118(r1), r13                    ; 2-byte Folded Reload
	mov	r13, r11
	add	r14, r11
	cmp	r13, r11
	mov	#1, r15
	bic	r2, r15
	mov	r8, r10
	add	r14, r10
	add	r15, r10
	cmp	r8, r10
	mov	r2, r13
	cmp	r8, r10
	jeq	.LBB0_179
; %bb.178:
	mov	#1, r15
	bic	r13, r15
.LBB0_179:
	inc	r11
	tst	r11
	mov	r2, r13
	rra	r13
	and	#1, r13
	add	r13, r10
	mov	r11, 22(r1)                     ; 2-byte Folded Spill
	mov	r11, r13
	mov	r10, 20(r1)                     ; 2-byte Folded Spill
	bis	r10, r13
	tst	r13
	mov	r2, r13
	add	r14, r15
	rra	r13
	and	#1, r13
	mov	r15, r11
	add	#-1, r11
	add	r11, r13
	cmp	r11, r13
	mov	r2, r13
	cmp	r14, r15
	mov	#1, r11
	bic	r2, r11
	add	r14, r11
	tst	r15
	mov	r2, r14
	rra	r14
	and	#1, r14
	sub	r14, r11
	mov	#1, r14
	bic	r13, r14
	add	r11, r14
	swpb	r14
	sxt	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	mov	110(r1), r13                    ; 2-byte Folded Reload
	add	r14, r13
	mov	r13, 110(r1)                    ; 2-byte Folded Spill
	cmp	r14, r13
	mov	#1, r13
	bic	r2, r13
	mov	108(r1), r11                    ; 2-byte Folded Reload
	add	r14, r11
	add	r13, r11
	cmp	r14, r11
	mov	r2, r15
	mov	r11, 108(r1)                    ; 2-byte Folded Spill
	cmp	r14, r11
	mov	146(r1), r10                    ; 2-byte Folded Reload
	jeq	.LBB0_181
; %bb.180:
	mov	#1, r13
	bic	r15, r13
.LBB0_181:
	mov	18(r1), r15                     ; 2-byte Folded Reload
	add	r14, r15
	add	r15, r13
	cmp	r15, r13
	mov	r2, r13
	cmp	r14, r15
	mov	r2, r15
	mov	14(r1), r11                     ; 2-byte Folded Reload
	sub	r11, r14
	mov	#1, r11
	bic	r15, r11
	add	r14, r11
	mov	#1, r14
	bic	r13, r14
	add	r11, r14
	swpb	r14
	sxt	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	mov	r10, r8
	add	r14, r8
	cmp	r10, r8
	mov	#1, r15
	bic	r2, r15
	mov	112(r1), r11                    ; 2-byte Folded Reload
	mov	r11, r10
	add	r14, r10
	add	r15, r10
	cmp	r11, r10
	mov	r2, r13
	cmp	r11, r10
	jeq	.LBB0_183
; %bb.182:
	mov	#1, r15
	bic	r13, r15
.LBB0_183:
	inc	r8
	tst	r8
	mov	r2, r13
	rra	r13
	and	#1, r13
	add	r13, r10
	mov	r8, r13
	mov	r10, 14(r1)                     ; 2-byte Folded Spill
	bis	r10, r13
	tst	r13
	mov	r2, r13
	add	r14, r15
	rra	r13
	and	#1, r13
	mov	r15, r10
	add	#-1, r10
	add	r10, r13
	cmp	r10, r13
	mov	r2, r13
	cmp	r14, r15
	mov	#1, r10
	bic	r2, r10
	add	r14, r10
	tst	r15
	mov	r2, r14
	rra	r14
	and	#1, r14
	sub	r14, r10
	mov	#1, r14
	bic	r13, r14
	add	r10, r14
	swpb	r14
	sxt	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	mov	72(r1), r13                     ; 2-byte Folded Reload
	add	r14, r13
	mov	r13, 72(r1)                     ; 2-byte Folded Spill
	cmp	r14, r13
	mov	#1, r13
	bic	r2, r13
	mov	70(r1), r11                     ; 2-byte Folded Reload
	add	r14, r11
	add	r13, r11
	cmp	r14, r11
	mov	r2, r15
	mov	r11, 70(r1)                     ; 2-byte Folded Spill
	cmp	r14, r11
	jeq	.LBB0_185
; %bb.184:
	mov	#1, r13
	bic	r15, r13
.LBB0_185:
	add	r14, r12
	add	r12, r13
	cmp	r12, r13
	mov	r2, r13
	cmp	r14, r12
	mov	r2, r12
	mov	12(r1), r15                     ; 2-byte Folded Reload
	sub	r15, r14
	mov	#1, r15
	bic	r12, r15
	add	r14, r15
	mov	#1, r12
	bic	r13, r12
	add	r15, r12
	swpb	r12
	sxt	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	mov	r9, r13
	add	r12, r13
	mov	r13, r14
	add	#-511, r14
	mov	r14, 6(r1)                      ; 2-byte Folded Spill
	cmp	r13, r14
	mov	r2, r14
	cmp	r9, r13
	mov	r2, r13
	mov	#1, r15
	bic	r14, r15
	mov	#1, r10
	bic	r13, r10
	mov	r5, r13
	add	r12, r13
	add	r10, r13
	mov	r13, r11
	add	r15, r11
	add	#-1, r11
	cmp	r13, r11
	mov	r2, r14
	mov	r11, 8(r1)                      ; 2-byte Folded Spill
	cmp	r13, r11
	jeq	.LBB0_187
; %bb.186:
	mov	#1, r15
	bic	r14, r15
.LBB0_187:
	mov	r8, 16(r1)                      ; 2-byte Folded Spill
	mov	r7, 18(r1)                      ; 2-byte Folded Spill
	cmp	r5, r13
	mov	r2, r14
	mov	r5, 68(r1)                      ; 2-byte Folded Spill
	cmp	r5, r13
	jeq	.LBB0_189
; %bb.188:
	mov	#1, r10
	bic	r14, r10
.LBB0_189:
	mov	r4, 24(r1)                      ; 2-byte Folded Spill
	mov	r12, 12(r1)                     ; 2-byte Folded Spill
	add	r12, r4
	mov	r4, 0(r1)                       ; 2-byte Folded Spill
	add	r4, r10
	mov	r10, 4(r1)                      ; 2-byte Folded Spill
	mov	r10, r13
	add	#-1, r13
	add	r13, r15
	cmp	r13, r15
	mov	r2, 2(r1)                       ; 2-byte Folded Spill
	mov	144(r1), r12                    ; 2-byte Folded Reload
	mov	r12, 148(r1)
	mov	148(r1), r8
	clr	r4
	sub	r8, r4
	mov	36(r1), r12                     ; 2-byte Folded Reload
	and	r4, r12
	mov	r8, r15
	add	#-1, r15
	mov	92(r1), r11                     ; 2-byte Folded Reload
	and	r15, r11
	bis	r12, r11
	mov	48(r1), r12                     ; 2-byte Folded Reload
	and	r4, r12
	and	r15, r6
	bis	r12, r6
	mov	54(r1), r12                     ; 2-byte Folded Reload
	and	r4, r12
	mov	100(r1), r13                    ; 2-byte Folded Reload
	and	r15, r13
	bis	r12, r13
	mov	26(r1), r12                     ; 2-byte Folded Reload
	and	r4, r12
	mov	90(r1), r5                      ; 2-byte Folded Reload
	and	r15, r5
	bis	r12, r5
	mov	40(r1), r14                     ; 2-byte Folded Reload
	and	r4, r14
	mov	94(r1), r12                     ; 2-byte Folded Reload
	and	r15, r12
	bis	r14, r12
	mov	66(r1), r14                     ; 2-byte Folded Reload
	mov	r11, 24(r14)
	mov	r6, 8(r14)
	mov	r13, 0(r14)
	mov	r8, r10
	swpb	r10
	mov	r10, r6
	sxt	r6
	rra	r6
	rra	r6
	rra	r6
	rra	r6
	rra	r6
	tst	r8
	mov	r2, r13
	mov	r2, r7
	rra	r6
	rra	r6
	bis	r6, r8
	tst	r8
	mov	r2, r8
	mov	10(r1), r11                     ; 2-byte Folded Reload
	mov	r4, 142(r1)                     ; 2-byte Folded Spill
	and	r4, r11
	mov	84(r1), r4                      ; 2-byte Folded Reload
	and	r15, r4
	bis	r11, r4
	mov	118(r1), r11                    ; 2-byte Folded Reload
	and	r15, r11
	mov	r11, 118(r1)                    ; 2-byte Folded Spill
	mov	146(r1), r11                    ; 2-byte Folded Reload
	and	r15, r11
	mov	r11, 146(r1)                    ; 2-byte Folded Spill
	and	r15, r9
	mov	r9, 144(r1)                     ; 2-byte Folded Spill
	mov	r5, 32(r14)
	mov	r12, 16(r14)
	mov.b	r10, r10
	clrc
	rrc	r10
	rra	r10
	rra	r13
	mov	#1, r5
	bic	r13, r5
	rra	r10
	tst	r6
	mov	r2, r13
	rra	r13
	mov	#1, r15
	bic	r13, r15
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	tst	r6
	mov	r5, r14
	jeq	.LBB0_191
; %bb.190:
	mov	r15, r14
.LBB0_191:
	cmp	r14, r10
	mov	#1, r9
	bic	r2, r9
	mov	r10, r13
	sub	r15, r13
	sub	r9, r13
	rra	r7
	and	#1, r7
	rra	r8
	and	#1, r8
	cmp	r8, r6
	mov	r2, r9
	mov	r6, r12
	sub	r8, r12
	mov	r12, r15
	mov	r6, r8
	sub	r7, r8
	mov	#1, r7
	bic	r9, r7
	sub	r7, r6
	mov	r10, r12
	sub	r14, r12
	mov	r12, r14
	sub	r5, r10
	mov	18(r1), r12                     ; 2-byte Folded Reload
	and	r10, r12
	mov	124(r1), r11                    ; 2-byte Folded Reload
	and	r8, r11
	bis	r12, r11
	mov	r11, 124(r1)                    ; 2-byte Folded Spill
	mov	120(r1), r12                    ; 2-byte Folded Reload
	and	r13, r12
	mov	128(r1), r11                    ; 2-byte Folded Reload
	and	r6, r11
	bis	r12, r11
	mov	r11, 128(r1)                    ; 2-byte Folded Spill
	mov	122(r1), r12                    ; 2-byte Folded Reload
	and	r14, r12
	mov	126(r1), r11                    ; 2-byte Folded Reload
	and	r15, r11
	bis	r12, r11
	mov	r11, 126(r1)                    ; 2-byte Folded Spill
	mov	30(r1), r12                     ; 2-byte Folded Reload
	and	r10, r12
	mov	136(r1), r11                    ; 2-byte Folded Reload
	and	r8, r11
	bis	r12, r11
	mov	r11, 136(r1)                    ; 2-byte Folded Spill
	mov	80(r1), r12                     ; 2-byte Folded Reload
	and	r14, r12
	mov	130(r1), r11                    ; 2-byte Folded Reload
	and	r15, r11
	mov	r15, 94(r1)                     ; 2-byte Folded Spill
	bis	r12, r11
	mov	r11, 130(r1)                    ; 2-byte Folded Spill
	mov	38(r1), r12                     ; 2-byte Folded Reload
	and	r10, r12
	mov	138(r1), r11                    ; 2-byte Folded Reload
	and	r8, r11
	bis	r12, r11
	mov	r11, 138(r1)                    ; 2-byte Folded Spill
	mov	86(r1), r12                     ; 2-byte Folded Reload
	and	r14, r12
	mov	96(r1), r11                     ; 2-byte Folded Reload
	and	r15, r11
	bis	r12, r11
	mov	r11, 96(r1)                     ; 2-byte Folded Spill
	mov	42(r1), r12                     ; 2-byte Folded Reload
	and	r10, r12
	mov	140(r1), r11                    ; 2-byte Folded Reload
	and	r8, r11
	bis	r12, r11
	mov	r11, 140(r1)                    ; 2-byte Folded Spill
	mov	44(r1), r12                     ; 2-byte Folded Reload
	and	r14, r12
	mov	r14, r11
	mov	r11, 100(r1)                    ; 2-byte Folded Spill
	mov	132(r1), r14                    ; 2-byte Folded Reload
	and	r15, r14
	bis	r12, r14
	mov	r14, 132(r1)                    ; 2-byte Folded Spill
	mov	50(r1), r12                     ; 2-byte Folded Reload
	and	r10, r12
	mov	98(r1), r7                      ; 2-byte Folded Reload
	and	r8, r7
	bis	r12, r7
	mov	56(r1), r14                     ; 2-byte Folded Reload
	and	r11, r14
	mov	134(r1), r12                    ; 2-byte Folded Reload
	and	r15, r12
	bis	r14, r12
	mov	r12, 134(r1)                    ; 2-byte Folded Spill
	mov	60(r1), r11                     ; 2-byte Folded Reload
	and	r10, r11
	mov	104(r1), r14                    ; 2-byte Folded Reload
	and	r8, r14
	bis	r11, r14
	mov	66(r1), r5                      ; 2-byte Folded Reload
	mov	r4, 40(r5)
	mov	82(r1), r12                     ; 2-byte Folded Reload
	and	r13, r12
	mov	62(r1), r9                      ; 2-byte Folded Reload
	and	r6, r9
	bis	r12, r9
	mov	88(r1), r12                     ; 2-byte Folded Reload
	and	r13, r12
	mov	52(r1), r15                     ; 2-byte Folded Reload
	and	r6, r15
	bis	r12, r15
	mov	46(r1), r11                     ; 2-byte Folded Reload
	and	r13, r11
	mov	r13, 92(r1)                     ; 2-byte Folded Spill
	mov	64(r1), r12                     ; 2-byte Folded Reload
	and	r6, r12
	bis	r11, r12
	mov	58(r1), r4                      ; 2-byte Folded Reload
	and	r13, r4
	mov	102(r1), r11                    ; 2-byte Folded Reload
	and	r6, r11
	bis	r4, r11
	mov	78(r1), r13                     ; 2-byte Folded Reload
	and	r6, r13
	mov	r13, 78(r1)                     ; 2-byte Folded Spill
	mov	74(r1), r4                      ; 2-byte Folded Reload
	and	r6, r4
	mov	r4, 74(r1)                      ; 2-byte Folded Spill
	mov	106(r1), r4                     ; 2-byte Folded Reload
	and	r6, r4
	mov	r4, 106(r1)                     ; 2-byte Folded Spill
	mov	76(r1), r4                      ; 2-byte Folded Reload
	and	r8, r4
	mov	112(r1), r6                     ; 2-byte Folded Reload
	and	r8, r6
	mov	r6, 112(r1)                     ; 2-byte Folded Spill
	mov	68(r1), r6                      ; 2-byte Folded Reload
	and	r8, r6
	mov	r6, 68(r1)                      ; 2-byte Folded Spill
	mov	124(r1), r8                     ; 2-byte Folded Reload
	mov	r8, 42(r5)
	mov	136(r1), r8                     ; 2-byte Folded Reload
	mov	r8, 34(r5)
	mov	138(r1), r8                     ; 2-byte Folded Reload
	mov	r8, 26(r5)
	mov	140(r1), r8                     ; 2-byte Folded Reload
	mov	r8, 18(r5)
	mov	r7, 10(r5)
	mov	r14, 2(r5)
	mov	126(r1), r14                    ; 2-byte Folded Reload
	mov	r14, 36(r5)
	mov	130(r1), r14                    ; 2-byte Folded Reload
	mov	r14, 28(r5)
	mov	96(r1), r14                     ; 2-byte Folded Reload
	mov	r14, 20(r5)
	mov	132(r1), r14                    ; 2-byte Folded Reload
	mov	r14, 12(r5)
	mov	134(r1), r13                    ; 2-byte Folded Reload
	mov	r13, 4(r5)
	mov	128(r1), r14                    ; 2-byte Folded Reload
	mov	r14, 38(r5)
	mov	r9, 30(r5)
	mov	r15, 22(r5)
	mov	r12, 14(r5)
	mov	r11, 6(r5)
	mov	114(r1), r14                    ; 2-byte Folded Reload
	mov	92(r1), r11                     ; 2-byte Folded Reload
	and	r11, r14
	mov	78(r1), r12                     ; 2-byte Folded Reload
	bis	r12, r14
	mov	34(r1), r12                     ; 2-byte Folded Reload
	mov	94(r1), r7                      ; 2-byte Folded Reload
	and	r7, r12
	mov	116(r1), r13                    ; 2-byte Folded Reload
	mov	100(r1), r15                    ; 2-byte Folded Reload
	and	r15, r13
	bis	r12, r13
	mov	r13, 44(r5)
	mov	r14, 46(r5)
	mov	20(r1), r14                     ; 2-byte Folded Reload
	and	r10, r14
	bis	r4, r14
	mov	22(r1), r13                     ; 2-byte Folded Reload
	mov	142(r1), r8                     ; 2-byte Folded Reload
	and	r8, r13
	mov	118(r1), r12                    ; 2-byte Folded Reload
	bis	r12, r13
	mov	r13, 48(r5)
	mov	r14, 50(r5)
	mov	108(r1), r14                    ; 2-byte Folded Reload
	and	r11, r14
	mov	r11, r4
	mov	74(r1), r12                     ; 2-byte Folded Reload
	bis	r12, r14
	mov	32(r1), r12                     ; 2-byte Folded Reload
	and	r7, r12
	mov	110(r1), r13                    ; 2-byte Folded Reload
	and	r15, r13
	mov	r15, r6
	bis	r12, r13
	mov	r13, 52(r5)
	mov	r14, 54(r5)
	mov	14(r1), r14                     ; 2-byte Folded Reload
	and	r10, r14
	mov	112(r1), r12                    ; 2-byte Folded Reload
	bis	r12, r14
	mov	16(r1), r13                     ; 2-byte Folded Reload
	and	r8, r13
	mov	146(r1), r12                    ; 2-byte Folded Reload
	bis	r12, r13
	mov	r13, 56(r5)
	mov	r14, 58(r5)
	mov	70(r1), r14                     ; 2-byte Folded Reload
	and	r4, r14
	mov	106(r1), r12                    ; 2-byte Folded Reload
	bis	r12, r14
	mov	28(r1), r12                     ; 2-byte Folded Reload
	and	r7, r12
	mov	72(r1), r13                     ; 2-byte Folded Reload
	and	r6, r13
	bis	r12, r13
	mov	r13, 60(r5)
	mov	r14, 62(r5)
	mov	24(r1), r12                     ; 2-byte Folded Reload
	and	r12, r7
	mov	0(r1), r13                      ; 2-byte Folded Reload
	cmp	r12, r13
	mov	r2, r14
	mov	4(r1), r15                      ; 2-byte Folded Reload
	cmp	r13, r15
	mov	r2, r11
	mov	#1, r9
	bic	r14, r9
	mov	12(r1), r12                     ; 2-byte Folded Reload
	add	r9, r12
	mov	6(r1), r13                      ; 2-byte Folded Reload
	and	r8, r13
	mov	144(r1), r14                    ; 2-byte Folded Reload
	bis	r14, r13
	mov	r13, 64(r5)
	mov	#1, r14
	mov	2(r1), r13                      ; 2-byte Folded Reload
	bic	r13, r14
	mov	#1, r9
	bic	r11, r9
	add	r12, r9
	tst	r15
	mov	r2, r12
	rra	r12
	and	#1, r12
	sub	r12, r9
	add	r14, r9
	mov	8(r1), r12                      ; 2-byte Folded Reload
	and	r10, r12
	mov	68(r1), r13                     ; 2-byte Folded Reload
	bis	r13, r12
	mov	r12, 66(r5)
	swpb	r9
	sxt	r9
	rra	r9
	rra	r9
	rra	r9
	rra	r9
	rra	r9
	rra	r9
	rra	r9
	mov	r4, r12
	and	r9, r12
	mov	r12, 70(r5)
	and	r6, r9
	bis	r7, r9
	mov	r9, 68(r5)
	mov	r1, r10
	add	#148, r10
	mov	r10, r12
	clr	r13
	mov	#72, r14
	call	#memset
	;APP
	;NO_APP
	add	#220, r1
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
	jne	.LBB1_22
; %bb.14:
	tst	r11
	mov	#-1, r11
	jne	.LBB1_16
.LBB1_15:
	clr	r11
.LBB1_16:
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
	jeq	.LBB1_18
; %bb.17:
	mov	#1, r9
	bic	r7, r9
.LBB1_18:
	cmp	r8, r11
	mov	r2, r7
	cmp	r8, r11
	jeq	.LBB1_20
; %bb.19:
	mov	#1, r10
	bic	r7, r10
.LBB1_20:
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
; %bb.21:
	and	#1, r8
	mov	r8, r11
	tst	r9
	jne	.LBB1_24
	jmp	.LBB1_25
.LBB1_22:
	rra	r9
	mov	#1, r11
	bic	r9, r11
	tst	r11
	mov	#-1, r11
	jeq	.LBB1_15
	jmp	.LBB1_16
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
	jne	.LBB1_34
; %bb.26:
	tst	r11
	mov	#-1, r11
	jne	.LBB1_28
.LBB1_27:
	clr	r11
.LBB1_28:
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
	jeq	.LBB1_30
; %bb.29:
	mov	#1, r9
	bic	r7, r9
.LBB1_30:
	cmp	r8, r11
	mov	r2, r7
	cmp	r8, r11
	jeq	.LBB1_32
; %bb.31:
	mov	#1, r10
	bic	r7, r10
.LBB1_32:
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
; %bb.33:
	and	#1, r8
	mov	r8, r11
	tst	r9
	jne	.LBB1_36
	jmp	.LBB1_37
.LBB1_34:
	rra	r9
	mov	#1, r11
	bic	r9, r11
	tst	r11
	mov	#-1, r11
	jeq	.LBB1_27
	jmp	.LBB1_28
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
	jne	.LBB1_48
; %bb.38:
	tst	r11
	mov	#-1, r11
	jne	.LBB1_40
.LBB1_39:
	clr	r11
.LBB1_40:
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
	jeq	.LBB1_42
; %bb.41:
	mov	#1, r9
	bic	r7, r9
.LBB1_42:
	cmp	r8, r11
	mov	r2, r7
	cmp	r8, r11
	jeq	.LBB1_44
; %bb.43:
	mov	#1, r10
	bic	r7, r10
.LBB1_44:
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
	jeq	.LBB1_46
; %bb.45:
	clr	r10
.LBB1_46:
	cmp	#-1, r9
	jeq	.LBB1_49
; %bb.47:
	clr	r11
	tst	r10
	mov	r2, r9
	tst	r10
	jne	.LBB1_50
	jmp	.LBB1_51
.LBB1_48:
	rra	r9
	mov	#1, r11
	bic	r9, r11
	tst	r11
	mov	#-1, r11
	jeq	.LBB1_39
	jmp	.LBB1_40
.LBB1_49:
	and	#1, r11
	tst	r10
	mov	r2, r9
	tst	r10
	jeq	.LBB1_51
.LBB1_50:
	rra	r9
	mov	#1, r11
	bic	r9, r11
.LBB1_51:
	mov	#-1, r10
	xor	36(r12), r10
	cmp	r11, r10
	mov	r2, r10
	cmp	#-1, 38(r12)
	jeq	.LBB1_53
; %bb.52:
	clr	r11
	jmp	.LBB1_54
.LBB1_53:
	mov	#1, r11
	bic	r10, r11
.LBB1_54:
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
	jeq	.LBB1_56
; %bb.55:
	clr	r11
.LBB1_56:
	tst	r11
	mov	r2, r10
	tst	r11
	clr	r11
	jeq	.LBB1_58
; %bb.57:
	rra	r10
	mov	#1, r11
	bic	r10, r11
.LBB1_58:
	mov	#-1, r10
	xor	44(r12), r10
	cmp	r11, r10
	mov	r2, r10
	cmp	#-1, 46(r12)
	jeq	.LBB1_60
; %bb.59:
	clr	r11
	jmp	.LBB1_61
.LBB1_60:
	mov	#1, r11
	bic	r10, r11
.LBB1_61:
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
	jeq	.LBB1_63
; %bb.62:
	clr	r11
.LBB1_63:
	tst	r11
	mov	r2, r10
	tst	r11
	clr	r11
	jeq	.LBB1_65
; %bb.64:
	rra	r10
	mov	#1, r11
	bic	r10, r11
.LBB1_65:
	mov	#-1, r10
	xor	52(r12), r10
	cmp	r11, r10
	mov	r2, r10
	cmp	#-1, 54(r12)
	jeq	.LBB1_67
; %bb.66:
	clr	r11
	jmp	.LBB1_68
.LBB1_67:
	mov	#1, r11
	bic	r10, r11
.LBB1_68:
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
	jeq	.LBB1_70
; %bb.69:
	clr	r11
.LBB1_70:
	tst	r11
	mov	r2, r10
	tst	r11
	clr	r11
	jeq	.LBB1_72
; %bb.71:
	rra	r10
	mov	#1, r11
	bic	r10, r11
.LBB1_72:
	mov	#-1, r10
	xor	60(r12), r10
	cmp	r11, r10
	mov	r2, r10
	cmp	#-1, 62(r12)
	jeq	.LBB1_74
; %bb.73:
	clr	r11
	jmp	.LBB1_75
.LBB1_74:
	mov	#1, r11
	bic	r10, r11
.LBB1_75:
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
	jeq	.LBB1_77
; %bb.76:
	rra	r8
	mov	#1, r11
	bic	r8, r11
	tst	r9
	jne	.LBB1_78
	jmp	.LBB1_79
.LBB1_77:
	and	#1, r11
	tst	r9
	jeq	.LBB1_79
.LBB1_78:
	clr	r10
.LBB1_79:
	tst	r10
	mov	r2, r9
	tst	r10
	jne	.LBB1_84
; %bb.80:
	tst	r11
	jne	.LBB1_82
.LBB1_81:
	clr	r14
.LBB1_82:
	cmp	68(r12), r14
	mov	r2, r11
	mov	70(r12), r12
	cmp	r12, r14
	mov	r2, r10
	cmp	r14, r12
	jeq	.LBB1_85
; %bb.83:
	mov	#1, r12
	bic	r10, r12
	tst	r14
	jge	.LBB1_86
	jmp	.LBB1_87
.LBB1_84:
	rra	r9
	mov	#1, r11
	bic	r9, r11
	tst	r11
	jeq	.LBB1_81
	jmp	.LBB1_82
.LBB1_85:
	mov	#1, r12
	bic	r11, r12
	tst	r14
	jl	.LBB1_87
.LBB1_86:
	clr	r15
.LBB1_87:
	tst	r14
	jne	.LBB1_91
; %bb.88:
	tst	r14
	jeq	.LBB1_90
.LBB1_89:
	mov	r13, r12
.LBB1_90:
	pop	r10
	pop	r9
	pop	r8
	pop	r7
	pop	r6
	pop	r5
	ret
.LBB1_91:
	mov	r15, r13
	tst	r14
	jne	.LBB1_89
	jmp	.LBB1_90
.Lfunc_end1:
	.size	w_run_high, .Lfunc_end1-w_run_high
                                        ; -- End function
	.ident	"Ubuntu clang version 18.1.3 (1ubuntu1)"
	.section	".note.GNU-stack","",@progbits
