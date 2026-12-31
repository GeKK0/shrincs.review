	.text
	.file	"mul_clang.c"
	.globl	w_run_mul                       ; -- Begin function w_run_mul
	.p2align	1
	.type	w_run_mul,@function
w_run_mul:                              ; @w_run_mul
; %bb.0:
	push	r4
	push	r5
	push	r6
	push	r7
	push	r8
	push	r9
	push	r10
	sub	#112, r1
	mov	r12, 0(r1)                      ; 2-byte Folded Spill
	clr	r4
	mov	r13, 4(r1)                      ; 2-byte Folded Spill
	add	#4, r13
	mov	r13, 12(r1)                     ; 2-byte Folded Spill
	mov	r14, 18(r1)                     ; 2-byte Folded Spill
	add	#80, r14
	mov	r14, 2(r1)                      ; 2-byte Folded Spill
	clr	r12
	mov	r12, 14(r1)                     ; 2-byte Folded Spill
	mov	r12, 26(r1)                     ; 2-byte Folded Spill
	mov	r12, 24(r1)                     ; 2-byte Folded Spill
	clr	r6
	clr	r5
	jmp	.LBB0_2
.LBB0_1:                                ;   in Loop: Header=BB0_2 Depth=1
	mov	r9, 24(r1)                      ; 2-byte Folded Spill
	mov	r10, 26(r1)                     ; 2-byte Folded Spill
	inc	r7
	mov	r7, 14(r1)                      ; 2-byte Folded Spill
	swpb	r5
	mov.b	r5, r5
	clrc
	rrc	r5
	clrc
	rrc	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	add	r5, r12
	cmp	r5, r12
	mov	r2, r13
	add	r12, r6
	cmp	r12, r6
	mov	r2, r12
	mov	#1, r14
	bic	r13, r14
	mov	#1, r5
	bic	r12, r5
	add	r14, r5
	mov	12(r1), r12                     ; 2-byte Folded Reload
	add	#4, r12
	mov	r12, 12(r1)                     ; 2-byte Folded Spill
	mov	6(r1), r4                       ; 2-byte Folded Reload
	add	#4, r4
.LBB0_2:                                ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB0_4 Depth 2
                                        ;     Child Loop BB0_9 Depth 2
	mov	4(r1), r7                       ; 2-byte Folded Reload
	mov	r4, 6(r1)                       ; 2-byte Folded Spill
	jmp	.LBB0_4
.LBB0_3:                                ;   in Loop: Header=BB0_4 Depth=2
	add	r14, r6
	cmp	r14, r6
	mov	r2, r12
	add	r15, r5
	add	r6, r10
	cmp	r6, r10
	mov	r2, r13
	mov	#1, r14
	bic	r12, r14
	mov	#1, r12
	bic	r13, r12
	add	r5, r14
	add	r12, r14
	add	#4, r7
	add	#-4, r4
	cmp	#-4, r4
	mov	r10, r6
	mov	r14, r5
	jeq	.LBB0_6
.LBB0_4:                                ;   Parent Loop BB0_2 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	mov	18(r1), r12                     ; 2-byte Folded Reload
	add	r4, r12
	mov	0(r12), r8
	mov	2(r12), r9
	mov	0(r7), r12
	mov	2(r7), r13
	clr	r10
	clr	r11
	clr	r14
	clr	r15
	call	#__mspabi_mpyll
	mov	26(r1), r11                     ; 2-byte Folded Reload
	add	r12, r11
	mov	r11, 26(r1)                     ; 2-byte Folded Spill
	cmp	r12, r11
	mov	#1, r10
	bic	r2, r10
	mov	24(r1), r11                     ; 2-byte Folded Reload
	add	r13, r11
	add	r10, r11
	cmp	r13, r11
	mov	r2, r12
	mov	r11, 24(r1)                     ; 2-byte Folded Spill
	cmp	r13, r11
	jeq	.LBB0_3
; %bb.5:                                ;   in Loop: Header=BB0_4 Depth=2
	mov	#1, r10
	bic	r12, r10
	jmp	.LBB0_3
.LBB0_6:                                ;   in Loop: Header=BB0_2 Depth=1
	mov	r10, 8(r1)                      ; 2-byte Folded Spill
	mov	r14, 10(r1)                     ; 2-byte Folded Spill
	mov	14(r1), r12                     ; 2-byte Folded Reload
	cmp	#20, r12
	jhs	.LBB0_11
; %bb.7:                                ;   in Loop: Header=BB0_2 Depth=1
	clr	r13
	mov	r13, 20(r1)                     ; 2-byte Folded Spill
	mov	12(r1), r5                      ; 2-byte Folded Reload
	mov	r12, r13
	mov	2(r1), r6                       ; 2-byte Folded Reload
	clr	r12
	mov	r12, 22(r1)                     ; 2-byte Folded Spill
	clr	r4
	clr	r7
	jmp	.LBB0_9
.LBB0_8:                                ;   in Loop: Header=BB0_9 Depth=2
	add	r14, r4
	cmp	r14, r4
	mov	r2, r13
	add	r15, r7
	add	r4, r11
	cmp	r4, r11
	mov	r2, r14
	mov	#1, r12
	bic	r13, r12
	mov	#1, r13
	bic	r14, r13
	add	r7, r12
	add	r13, r12
	add	#4, r5
	add	#-4, r6
	mov	16(r1), r13                     ; 2-byte Folded Reload
	inc	r13
	cmp	#20, r13
	mov	r11, r4
	mov	r12, r7
	jhs	.LBB0_12
.LBB0_9:                                ;   Parent Loop BB0_2 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	mov	r13, 16(r1)                     ; 2-byte Folded Spill
	mov	0(r6), r8
	mov	2(r6), r9
	mov	0(r5), r12
	mov	2(r5), r13
	clr	r10
	clr	r11
	clr	r14
	clr	r15
	call	#__mspabi_mpyll
	mov	20(r1), r11                     ; 2-byte Folded Reload
	add	r12, r11
	mov	r11, 20(r1)                     ; 2-byte Folded Spill
	cmp	r12, r11
	mov	#1, r11
	bic	r2, r11
	mov	22(r1), r10                     ; 2-byte Folded Reload
	add	r13, r10
	add	r11, r10
	cmp	r13, r10
	mov	r2, r12
	mov	r10, 22(r1)                     ; 2-byte Folded Spill
	cmp	r13, r10
	jeq	.LBB0_8
; %bb.10:                               ;   in Loop: Header=BB0_9 Depth=2
	mov	#1, r11
	bic	r12, r11
	jmp	.LBB0_8
.LBB0_11:                               ;   in Loop: Header=BB0_2 Depth=1
	clr	r12
	mov	r12, 20(r1)                     ; 2-byte Folded Spill
	mov	r12, 22(r1)                     ; 2-byte Folded Spill
	clr	r11
.LBB0_12:                               ;   in Loop: Header=BB0_2 Depth=1
	mov	22(r1), r6                      ; 2-byte Folded Reload
	mov	r6, r13
	add	r13, r13
	add	r13, r13
	add	r13, r13
	add	r13, r13
	mov	20(r1), r15                     ; 2-byte Folded Reload
	mov	r15, r14
	swpb	r14
	mov.b	r14, r14
	clrc
	rrc	r14
	rra	r14
	rra	r14
	rra	r14
	bis	r13, r14
	add	r15, r15
	add	r15, r15
	add	r15, r15
	add	r15, r15
	mov	26(r1), r9                      ; 2-byte Folded Reload
	add	r15, r9
	cmp	r15, r9
	mov	#1, r13
	bic	r2, r13
	and	#8191, r14
	mov	24(r1), r8                      ; 2-byte Folded Reload
	add	r14, r8
	add	r13, r8
	cmp	r14, r8
	mov	r2, r15
	cmp	r14, r8
	jeq	.LBB0_14
; %bb.13:                               ;   in Loop: Header=BB0_2 Depth=1
	mov	#1, r13
	bic	r15, r13
.LBB0_14:                               ;   in Loop: Header=BB0_2 Depth=1
	mov	8(r1), r14                      ; 2-byte Folded Reload
	add	r14, r13
	cmp	r14, r13
	mov	#1, r14
	bic	r2, r14
	mov	10(r1), r5                      ; 2-byte Folded Reload
	add	r14, r5
	mov	14(r1), r7                      ; 2-byte Folded Reload
	cmp	#20, r7
	jeq	.LBB0_17
; %bb.15:                               ;   in Loop: Header=BB0_2 Depth=1
	mov	r7, r14
	add	r14, r14
	add	r14, r14
	mov	r1, r15
	add	#28, r15
	add	r14, r15
	mov	r8, r14
	and	#511, r14
	mov	r14, 2(r15)
	mov	r9, 0(r15)
	swpb	r8
	mov.b	r8, r8
	clrc
	rrc	r8
	mov	r13, r14
	add	r14, r14
	add	r14, r14
	add	r14, r14
	add	r14, r14
	add	r14, r14
	add	r14, r14
	add	r14, r14
	bis	r8, r14
	clrc
	rrc	r6
	rra	r6
	rra	r6
	rra	r6
	rra	r6
	mov	r11, r10
	mov.b	r10, r10
	swpb	r10
	add	r10, r10
	add	r10, r10
	add	r10, r10
	bis	r6, r10
	and	#-16, r10
	add	r14, r10
	cmp	r14, r10
	mov	r2, r14
	clrc
	rrc	r11
	rra	r11
	rra	r11
	rra	r11
	rra	r11
	mov	r12, r9
	mov.b	r9, r9
	swpb	r9
	add	r9, r9
	add	r9, r9
	add	r9, r9
	bis	r11, r9
	swpb	r13
	mov.b	r13, r13
	clrc
	rrc	r13
	mov	r5, r15
	add	r15, r15
	add	r15, r15
	add	r15, r15
	add	r15, r15
	add	r15, r15
	add	r15, r15
	add	r15, r15
	bis	r13, r15
	add	r15, r9
	mov	#1, r6
	bic	r14, r6
	add	r6, r9
	cmp	r15, r9
	mov	r2, r13
	cmp	r15, r9
	jeq	.LBB0_1
; %bb.16:                               ;   in Loop: Header=BB0_2 Depth=1
	mov	#1, r6
	bic	r13, r6
	jmp	.LBB0_1
.LBB0_17:
	clrc
	mov	r8, r12
	rrc	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	mov	r13, r14
	mov.b	r14, r14
	swpb	r14
	add	r14, r14
	add	r14, r14
	add	r14, r14
	bis	r12, r14
	mov	r14, r15
	add	28(r1), r15
	cmp	r14, r15
	mov	r2, r14
	clrc
	rrc	r13
	rra	r13
	rra	r13
	rra	r13
	rra	r13
	mov	r5, r7
	mov	r5, r10
	mov.b	r10, r10
	swpb	r10
	add	r10, r10
	add	r10, r10
	add	r10, r10
	bis	r13, r10
	mov	#1, r12
	mov	#1, r13
	bic	r14, r13
	mov	r10, r14
	add	30(r1), r14
	add	r13, r14
	cmp	r10, r14
	mov	r2, r11
	cmp	r10, r14
	jeq	.LBB0_19
; %bb.18:
	mov	#1, r13
	bic	r11, r13
.LBB0_19:
	mov	r9, 108(r1)
	and	#31, r8
	mov	r8, 110(r1)
	mov	r15, 28(r1)
	clrc
	rrc	r7
	rra	r7
	rra	r7
	rra	r7
	rra	r7
	add	r7, r13
	cmp	r7, r13
	mov	r2, r15
	mov	r14, r11
	and	#511, r11
	mov	r11, 30(r1)
	mov	r13, r11
	add	r11, r11
	add	r11, r11
	add	r11, r11
	swpb	r14
	add	r11, r11
	mov.b	r14, r14
	add	r11, r11
	clrc
	rrc	r14
	add	r11, r11
	add	r11, r11
	bis	r14, r11
	mov	32(r1), r14
	add	r14, r11
	cmp	r14, r11
	mov	r2, r10
	mov	r11, 32(r1)
	mov	#1, r14
	bic	r15, r14
	swpb	r13
	mov.b	r13, r13
	clrc
	rrc	r13
	add	r14, r14
	add	r14, r14
	add	r14, r14
	add	r14, r14
	add	r14, r14
	add	r14, r14
	add	r14, r14
	bis	r13, r14
	bic	r10, r12
	add	34(r1), r14
	add	r12, r14
	mov	r14, 34(r1)
	mov	r1, r13
	add	#28, r13
	mov	0(r1), r12                      ; 2-byte Folded Reload
	mov	#84, r14
	call	#memcpy
	add	#112, r1
	pop	r10
	pop	r9
	pop	r8
	pop	r7
	pop	r6
	pop	r5
	pop	r4
	ret
.Lfunc_end0:
	.size	w_run_mul, .Lfunc_end0-w_run_mul
                                        ; -- End function
	.globl	w_run_sqr                       ; -- Begin function w_run_sqr
	.p2align	1
	.type	w_run_sqr,@function
w_run_sqr:                              ; @w_run_sqr
; %bb.0:
	push	r4
	push	r5
	push	r6
	push	r7
	push	r8
	push	r9
	push	r10
	sub	#122, r1
	mov	r12, 0(r1)                      ; 2-byte Folded Spill
	clr	r12
	mov	r13, r14
	add	#80, r14
	mov	r14, 2(r1)                      ; 2-byte Folded Spill
	mov	r13, 16(r1)                     ; 2-byte Folded Spill
	mov	r13, 20(r1)                     ; 2-byte Folded Spill
	clr	r13
	clr	r6
	clr	r5
	clr	r14
	jmp	.LBB1_2
.LBB1_1:                                ;   in Loop: Header=BB1_2 Depth=1
	clrc
	rrc	r5
	rra	r5
	rra	r5
	rra	r5
	rra	r5
	swpb	r4
	mov.b	r4, r4
	clrc
	rrc	r4
	add	r4, r5
	cmp	r4, r5
	mov	r2, r14
	add	r5, r6
	cmp	r5, r6
	mov	r2, r15
	mov	#1, r11
	bic	r14, r11
	mov	#1, r5
	bic	r15, r5
	add	r11, r5
	mov	20(r1), r14                     ; 2-byte Folded Reload
	add	#4, r14
	mov	r14, 20(r1)                     ; 2-byte Folded Spill
	mov	6(r1), r14                      ; 2-byte Folded Reload
.LBB1_2:                                ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB1_10 Depth 2
                                        ;     Child Loop BB1_18 Depth 2
	clrc
	mov	r14, r15
	rrc	r15
	cmp	#2, r15
	mov	r15, 26(r1)                     ; 2-byte Folded Spill
	mov	r15, r11
	jhs	.LBB1_4
; %bb.3:                                ;   in Loop: Header=BB1_2 Depth=1
	mov	#1, r11
.LBB1_4:                                ;   in Loop: Header=BB1_2 Depth=1
	mov	r14, r15
	add	#21, r15
	clrc
	mov	r15, 4(r1)                      ; 2-byte Folded Spill
	rrc	r15
	mov	r15, 22(r1)                     ; 2-byte Folded Spill
	mov	r14, 18(r1)                     ; 2-byte Folded Spill
	cmp	#2, r14
	jhs	.LBB1_8
; %bb.5:                                ;   in Loop: Header=BB1_2 Depth=1
	mov	r12, 34(r1)                     ; 2-byte Folded Spill
	mov	r13, 36(r1)                     ; 2-byte Folded Spill
	mov	r6, r7
	mov	r5, r4
.LBB1_6:                                ;   in Loop: Header=BB1_2 Depth=1
	mov	26(r1), r13                     ; 2-byte Folded Reload
	add	r13, r13
	add	r13, r13
	mov	16(r1), r12                     ; 2-byte Folded Reload
	add	r12, r13
	mov	2(r13), r9
	mov	0(r13), r8
	mov	18(r1), r12                     ; 2-byte Folded Reload
	bit	#1, r12
	jne	.LBB1_12
; %bb.7:                                ;   in Loop: Header=BB1_2 Depth=1
	clr	r10
	clr	r11
	mov	r8, r12
	mov	r9, r13
	clr	r14
	clr	r15
	call	#__mspabi_mpyll
	mov	r15, 12(r1)                     ; 2-byte Folded Spill
	jmp	.LBB1_13
.LBB1_8:                                ;   in Loop: Header=BB1_2 Depth=1
	mov	16(r1), r14                     ; 2-byte Folded Reload
	mov	20(r1), r15                     ; 2-byte Folded Reload
	mov	r12, 34(r1)                     ; 2-byte Folded Spill
	mov	r13, 36(r1)                     ; 2-byte Folded Spill
	jmp	.LBB1_10
.LBB1_9:                                ;   in Loop: Header=BB1_10 Depth=2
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
	mov	r14, r12
	add	r12, r12
	bis	r13, r12
	add	r12, r6
	cmp	r12, r6
	mov	r2, r12
	swpb	r14
	mov.b	r14, r14
	add	r15, r15
	clrc
	rrc	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	bis	r15, r14
	add	r6, r7
	cmp	r6, r7
	mov	r2, r13
	add	r14, r5
	mov	#1, r14
	bic	r13, r14
	mov	#1, r4
	bic	r12, r4
	add	r5, r4
	add	r14, r4
	mov	30(r1), r14                     ; 2-byte Folded Reload
	add	#4, r14
	mov	28(r1), r15                     ; 2-byte Folded Reload
	add	#-4, r15
	mov	32(r1), r11                     ; 2-byte Folded Reload
	add	#-1, r11
	tst	r11
	mov	r7, r6
	mov	r4, r5
	jeq	.LBB1_6
.LBB1_10:                               ;   Parent Loop BB1_2 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	mov	r11, 32(r1)                     ; 2-byte Folded Spill
	mov	0(r14), r8
	mov	r14, 30(r1)                     ; 2-byte Folded Spill
	mov	2(r14), r9
	mov	0(r15), r12
	mov	r15, 28(r1)                     ; 2-byte Folded Spill
	mov	2(r15), r13
	clr	r10
	clr	r11
	clr	r14
	clr	r15
	call	#__mspabi_mpyll
	mov	r12, r11
	add	r11, r11
	mov	34(r1), r10                     ; 2-byte Folded Reload
	add	r11, r10
	mov	r10, 34(r1)                     ; 2-byte Folded Spill
	cmp	r11, r10
	mov	r2, r11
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
	mov	r13, r10
	add	r10, r10
	bis	r12, r10
	mov	#1, r7
	bic	r11, r7
	mov	36(r1), r11                     ; 2-byte Folded Reload
	add	r10, r11
	add	r7, r11
	cmp	r10, r11
	mov	r2, r12
	mov	r11, 36(r1)                     ; 2-byte Folded Spill
	cmp	r10, r11
	jeq	.LBB1_9
; %bb.11:                               ;   in Loop: Header=BB1_10 Depth=2
	mov	#1, r7
	bic	r12, r7
	jmp	.LBB1_9
.LBB1_12:                               ;   in Loop: Header=BB1_2 Depth=1
	mov	4(r13), r12
	mov	6(r13), r13
	clr	r10
	clr	r11
	clr	r14
	clr	r15
	call	#__mspabi_mpyll
	mov	r14, r11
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
	add	r15, r15
	bis	r11, r15
	mov	r15, 12(r1)                     ; 2-byte Folded Spill
	mov	r13, r15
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
	add	r14, r14
	bis	r15, r14
	mov	r12, r15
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
	add	r13, r13
	bis	r15, r13
	add	r12, r12
.LBB1_13:                               ;   in Loop: Header=BB1_2 Depth=1
	mov	34(r1), r11                     ; 2-byte Folded Reload
	add	r12, r11
	cmp	r12, r11
	mov	r2, r12
	mov	36(r1), r15                     ; 2-byte Folded Reload
	add	r13, r15
	mov	#1, r10
	bic	r12, r10
	add	r10, r15
	cmp	r13, r15
	mov	r2, r12
	cmp	r13, r15
	jeq	.LBB1_15
; %bb.14:                               ;   in Loop: Header=BB1_2 Depth=1
	mov	#1, r10
	bic	r12, r10
.LBB1_15:                               ;   in Loop: Header=BB1_2 Depth=1
	mov	r11, 34(r1)                     ; 2-byte Folded Spill
	mov	r15, 36(r1)                     ; 2-byte Folded Spill
	mov	18(r1), r12                     ; 2-byte Folded Reload
	inc	r12
	add	r14, r7
	cmp	r14, r7
	mov	r2, 10(r1)                      ; 2-byte Folded Spill
	add	r7, r10
	mov	r10, 14(r1)                     ; 2-byte Folded Spill
	cmp	r7, r10
	mov	r2, 8(r1)                       ; 2-byte Folded Spill
	mov	22(r1), r13                     ; 2-byte Folded Reload
	cmp	r13, r12
	mov	r12, 6(r1)                      ; 2-byte Folded Spill
	jhs	.LBB1_20
; %bb.16:                               ;   in Loop: Header=BB1_2 Depth=1
	clr	r13
	mov	r13, 30(r1)                     ; 2-byte Folded Spill
	mov	#4, r13
	mov	2(r1), r14                      ; 2-byte Folded Reload
	mov	r12, r15
	clr	r12
	mov	r12, 32(r1)                     ; 2-byte Folded Spill
	clr	r6
	clr	r7
	jmp	.LBB1_18
.LBB1_17:                               ;   in Loop: Header=BB1_18 Depth=2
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
	mov	r14, r12
	add	r12, r12
	bis	r13, r12
	add	r12, r6
	cmp	r12, r6
	mov	r2, r12
	swpb	r14
	mov.b	r14, r14
	add	r15, r15
	clrc
	rrc	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	bis	r15, r14
	add	r6, r9
	cmp	r6, r9
	mov	r2, r13
	add	r14, r7
	mov	#1, r14
	bic	r13, r14
	mov	#1, r5
	bic	r12, r5
	add	r7, r5
	add	r14, r5
	mov	28(r1), r13                     ; 2-byte Folded Reload
	add	#4, r13
	mov	26(r1), r14                     ; 2-byte Folded Reload
	add	#-4, r14
	mov	24(r1), r15                     ; 2-byte Folded Reload
	inc	r15
	mov	22(r1), r12                     ; 2-byte Folded Reload
	cmp	r12, r15
	mov	r9, r6
	mov	r5, r7
	jhs	.LBB1_21
.LBB1_18:                               ;   Parent Loop BB1_2 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	mov	r15, 24(r1)                     ; 2-byte Folded Spill
	mov	20(r1), r12                     ; 2-byte Folded Reload
	mov	r13, 28(r1)                     ; 2-byte Folded Spill
	add	r13, r12
	mov	0(r12), r8
	mov	2(r12), r9
	mov	0(r14), r12
	mov	r14, 26(r1)                     ; 2-byte Folded Spill
	mov	2(r14), r13
	clr	r10
	clr	r11
	clr	r14
	clr	r15
	call	#__mspabi_mpyll
	mov	r12, r11
	add	r11, r11
	mov	30(r1), r10                     ; 2-byte Folded Reload
	add	r11, r10
	mov	r10, 30(r1)                     ; 2-byte Folded Spill
	cmp	r11, r10
	mov	r2, r11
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
	mov	r13, r10
	add	r10, r10
	bis	r12, r10
	mov	#1, r9
	bic	r11, r9
	mov	32(r1), r11                     ; 2-byte Folded Reload
	add	r10, r11
	add	r9, r11
	cmp	r10, r11
	mov	r2, r12
	mov	r11, 32(r1)                     ; 2-byte Folded Spill
	cmp	r10, r11
	jeq	.LBB1_17
; %bb.19:                               ;   in Loop: Header=BB1_18 Depth=2
	mov	#1, r9
	bic	r12, r9
	jmp	.LBB1_17
.LBB1_20:                               ;   in Loop: Header=BB1_2 Depth=1
	clr	r12
	mov	r12, 30(r1)                     ; 2-byte Folded Spill
	mov	r12, 32(r1)                     ; 2-byte Folded Spill
	clr	r9
	clr	r5
.LBB1_21:                               ;   in Loop: Header=BB1_2 Depth=1
	mov	12(r1), r13                     ; 2-byte Folded Reload
	add	r4, r13
	mov	#1, r12
	mov	8(r1), r14                      ; 2-byte Folded Reload
	bic	r14, r12
	mov	#1, r4
	mov	10(r1), r14                     ; 2-byte Folded Reload
	bic	r14, r4
	add	r13, r4
	add	r12, r4
	mov	18(r1), r7                      ; 2-byte Folded Reload
	cmp	#20, r7
	jeq	.LBB1_36
; %bb.22:                               ;   in Loop: Header=BB1_2 Depth=1
	mov	4(r1), r12                      ; 2-byte Folded Reload
	bit	#1, r12
	mov	30(r1), r6                      ; 2-byte Folded Reload
	jne	.LBB1_26
; %bb.23:                               ;   in Loop: Header=BB1_2 Depth=1
	mov	r9, 28(r1)                      ; 2-byte Folded Spill
	mov	22(r1), r13                     ; 2-byte Folded Reload
	add	r13, r13
	add	r13, r13
	mov	16(r1), r12                     ; 2-byte Folded Reload
	add	r12, r13
	mov	0(r13), r8
	mov	2(r13), r9
	clr	r10
	clr	r11
	mov	r8, r12
	mov	r9, r13
	clr	r14
	clr	r15
	call	#__mspabi_mpyll
	add	r12, r6
	cmp	r12, r6
	mov	#1, r12
	bic	r2, r12
	mov	32(r1), r9                      ; 2-byte Folded Reload
	add	r13, r9
	add	r12, r9
	cmp	r13, r9
	mov	r2, r11
	cmp	r13, r9
	jeq	.LBB1_25
; %bb.24:                               ;   in Loop: Header=BB1_2 Depth=1
	mov	#1, r12
	bic	r11, r12
.LBB1_25:                               ;   in Loop: Header=BB1_2 Depth=1
	mov	28(r1), r11                     ; 2-byte Folded Reload
	add	r14, r11
	cmp	r14, r11
	mov	r2, r13
	add	r5, r15
	add	r11, r12
	cmp	r11, r12
	mov	r2, r14
	mov	#1, r5
	bic	r13, r5
	mov	#1, r13
	bic	r14, r13
	add	r15, r5
	add	r13, r5
	jmp	.LBB1_30
.LBB1_26:                               ;   in Loop: Header=BB1_2 Depth=1
	cmp	#19, r7
	jhs	.LBB1_31
; %bb.27:                               ;   in Loop: Header=BB1_2 Depth=1
	mov	r9, 28(r1)                      ; 2-byte Folded Spill
	mov	22(r1), r13                     ; 2-byte Folded Reload
	add	r13, r13
	add	r13, r13
	mov	16(r1), r12                     ; 2-byte Folded Reload
	add	r12, r13
	mov	0(r13), r8
	mov	2(r13), r9
	mov	4(r13), r12
	mov	6(r13), r13
	clr	r10
	clr	r11
	clr	r14
	clr	r15
	call	#__mspabi_mpyll
	mov	r12, r11
	add	r11, r11
	add	r11, r6
	cmp	r11, r6
	mov	r2, r11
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
	mov	r13, r10
	add	r10, r10
	bis	r12, r10
	mov	#1, r12
	bic	r11, r12
	mov	32(r1), r9                      ; 2-byte Folded Reload
	add	r10, r9
	add	r12, r9
	cmp	r10, r9
	mov	r2, r11
	cmp	r10, r9
	jeq	.LBB1_29
; %bb.28:                               ;   in Loop: Header=BB1_2 Depth=1
	mov	#1, r12
	bic	r11, r12
.LBB1_29:                               ;   in Loop: Header=BB1_2 Depth=1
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
	mov	r14, r11
	add	r11, r11
	bis	r13, r11
	mov	28(r1), r10                     ; 2-byte Folded Reload
	add	r11, r10
	cmp	r11, r10
	mov	r2, r13
	swpb	r14
	mov.b	r14, r14
	add	r15, r15
	clrc
	rrc	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	bis	r15, r14
	add	r10, r12
	cmp	r10, r12
	mov	r2, r15
	add	r5, r14
	mov	#1, r11
	bic	r15, r11
	mov	#1, r5
	bic	r13, r5
	add	r14, r5
	add	r11, r5
.LBB1_30:                               ;   in Loop: Header=BB1_2 Depth=1
	mov	36(r1), r10                     ; 2-byte Folded Reload
	mov	34(r1), r11                     ; 2-byte Folded Reload
	jmp	.LBB1_32
.LBB1_31:                               ;   in Loop: Header=BB1_2 Depth=1
	mov	r9, r12
	mov	36(r1), r10                     ; 2-byte Folded Reload
	mov	34(r1), r11                     ; 2-byte Folded Reload
	mov	32(r1), r9                      ; 2-byte Folded Reload
.LBB1_32:                               ;   in Loop: Header=BB1_2 Depth=1
	mov	r9, r14
	add	r14, r14
	add	r14, r14
	add	r14, r14
	add	r14, r14
	mov	r6, r13
	swpb	r13
	mov.b	r13, r13
	clrc
	rrc	r13
	rra	r13
	rra	r13
	rra	r13
	bis	r14, r13
	add	r6, r6
	add	r6, r6
	add	r6, r6
	add	r6, r6
	add	r6, r11
	cmp	r6, r11
	mov	#1, r14
	bic	r2, r14
	and	#8191, r13
	add	r13, r10
	add	r14, r10
	cmp	r13, r10
	mov	r2, r15
	cmp	r13, r10
	jeq	.LBB1_34
; %bb.33:                               ;   in Loop: Header=BB1_2 Depth=1
	mov	#1, r14
	bic	r15, r14
.LBB1_34:                               ;   in Loop: Header=BB1_2 Depth=1
	add	r7, r7
	add	r7, r7
	mov	r1, r13
	add	#38, r13
	add	r7, r13
	mov	r11, 0(r13)
	mov	r10, r15
	and	#511, r15
	mov	r15, 2(r13)
	clrc
	mov	r12, r15
	rrc	r15
	rra	r15
	rra	r15
	rra	r15
	rra	r15
	mov	r5, r13
	mov.b	r13, r13
	swpb	r13
	add	r13, r13
	add	r13, r13
	add	r13, r13
	bis	r15, r13
	clrc
	rrc	r9
	rra	r9
	rra	r9
	rra	r9
	rra	r9
	mov.b	r12, r12
	swpb	r12
	add	r12, r12
	add	r12, r12
	add	r12, r12
	bis	r9, r12
	mov	14(r1), r15                     ; 2-byte Folded Reload
	add	r15, r14
	cmp	r15, r14
	mov	#1, r15
	bic	r2, r15
	add	r15, r4
	mov	r14, r11
	swpb	r11
	mov.b	r11, r11
	clrc
	rrc	r11
	mov	r4, r15
	add	r15, r15
	add	r15, r15
	add	r15, r15
	add	r15, r15
	add	r15, r15
	add	r15, r15
	add	r15, r15
	bis	r11, r15
	add	r14, r14
	add	r14, r14
	add	r14, r14
	swpb	r10
	add	r14, r14
	mov.b	r10, r10
	add	r14, r14
	clrc
	rrc	r10
	add	r14, r14
	add	r14, r14
	bis	r10, r14
	and	#-16, r12
	add	r14, r12
	cmp	r14, r12
	mov	#1, r6
	bic	r2, r6
	add	r15, r13
	add	r6, r13
	cmp	r15, r13
	mov	r2, r14
	cmp	r15, r13
	jne	.LBB1_35
	br	#.LBB1_1
.LBB1_35:                               ;   in Loop: Header=BB1_2 Depth=1
	mov	#1, r6
	bic	r14, r6
	br	#.LBB1_1
.LBB1_36:
	mov	32(r1), r12                     ; 2-byte Folded Reload
	add	r12, r12
	add	r12, r12
	add	r12, r12
	add	r12, r12
	mov	30(r1), r13                     ; 2-byte Folded Reload
	mov	r13, r14
	swpb	r14
	mov.b	r14, r14
	clrc
	rrc	r14
	rra	r14
	rra	r14
	rra	r14
	bis	r12, r14
	add	r13, r13
	add	r13, r13
	add	r13, r13
	add	r13, r13
	and	#-32, r13
	mov	34(r1), r8                      ; 2-byte Folded Reload
	add	r13, r8
	cmp	r13, r8
	mov	#1, r12
	mov	#1, r13
	bic	r2, r13
	and	#8191, r14
	mov	36(r1), r9                      ; 2-byte Folded Reload
	add	r14, r9
	add	r13, r9
	cmp	r14, r9
	mov	r2, r15
	cmp	r14, r9
	mov	14(r1), r14                     ; 2-byte Folded Reload
	jeq	.LBB1_38
; %bb.37:
	mov	#1, r13
	bic	r15, r13
.LBB1_38:
	add	r14, r13
	cmp	r14, r13
	mov	#1, r14
	bic	r2, r14
	add	r14, r4
	clrc
	mov	r13, r14
	rrc	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	mov	r4, r15
	mov.b	r15, r15
	swpb	r15
	add	r15, r15
	add	r15, r15
	add	r15, r15
	bis	r14, r15
	mov.b	r13, r13
	swpb	r13
	add	r13, r13
	add	r13, r13
	clrc
	mov	r9, r14
	rrc	r14
	rra	r14
	add	r13, r13
	rra	r14
	rra	r14
	rra	r14
	bis	r13, r14
	mov	r14, r11
	add	38(r1), r11
	cmp	r14, r11
	mov	#1, r13
	bic	r2, r13
	mov	r15, r14
	add	40(r1), r14
	add	r13, r14
	cmp	r15, r14
	mov	r2, r10
	cmp	r15, r14
	jeq	.LBB1_40
; %bb.39:
	mov	#1, r13
	bic	r10, r13
.LBB1_40:
	mov	r8, 118(r1)
	and	#31, r9
	mov	r9, 120(r1)
	mov	r11, 38(r1)
	clrc
	rrc	r4
	rra	r4
	rra	r4
	rra	r4
	rra	r4
	add	r4, r13
	cmp	r4, r13
	mov	r2, r15
	mov	r14, r11
	and	#511, r11
	mov	r11, 40(r1)
	mov	r13, r11
	add	r11, r11
	add	r11, r11
	add	r11, r11
	swpb	r14
	add	r11, r11
	mov.b	r14, r14
	add	r11, r11
	clrc
	rrc	r14
	add	r11, r11
	add	r11, r11
	bis	r14, r11
	mov	42(r1), r14
	add	r14, r11
	cmp	r14, r11
	mov	r2, r10
	mov	r11, 42(r1)
	mov	#1, r14
	bic	r15, r14
	swpb	r13
	mov.b	r13, r13
	clrc
	rrc	r13
	add	r14, r14
	add	r14, r14
	add	r14, r14
	add	r14, r14
	add	r14, r14
	add	r14, r14
	add	r14, r14
	bis	r13, r14
	bic	r10, r12
	add	44(r1), r14
	add	r12, r14
	mov	r14, 44(r1)
	mov	r1, r13
	add	#38, r13
	mov	0(r1), r12                      ; 2-byte Folded Reload
	mov	#84, r14
	call	#memcpy
	add	#122, r1
	pop	r10
	pop	r9
	pop	r8
	pop	r7
	pop	r6
	pop	r5
	pop	r4
	ret
.Lfunc_end1:
	.size	w_run_sqr, .Lfunc_end1-w_run_sqr
                                        ; -- End function
	.type	w_out,@object                   ; @w_out
	.section	.bss,"aw",@nobits
	.globl	w_out
	.p2align	1, 0x0
w_out:
	.zero	84
	.size	w_out, 84

	.ident	"Ubuntu clang version 18.1.3 (1ubuntu1)"
	.section	".note.GNU-stack","",@progbits
