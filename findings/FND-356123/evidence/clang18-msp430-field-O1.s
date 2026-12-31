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
	clr	r5
	mov	r13, 4(r1)                      ; 2-byte Folded Spill
	add	#4, r13
	mov	r13, 10(r1)                     ; 2-byte Folded Spill
	mov	r14, 18(r1)                     ; 2-byte Folded Spill
	add	#80, r14
	mov	r14, 2(r1)                      ; 2-byte Folded Spill
	clr	r10
	clr	r8
	clr	r9
	clr	r4
	clr	r13
	jmp	.LBB0_3
.LBB0_1:                                ;   in Loop: Header=BB0_3 Depth=1
	mov	r8, 108(r1)
	mov	r9, r12
	and	#31, r12
	mov	r12, 110(r1)
	clrc
	rrc	r9
	rra	r9
	rra	r9
	rra	r9
	rra	r9
	mov	r13, r8
	mov.b	r8, r8
	swpb	r8
	add	r8, r8
	add	r8, r8
	add	r8, r8
	bis	r9, r8
	clrc
	rrc	r13
	rra	r13
	rra	r13
	rra	r13
	rra	r13
	mov	r4, r9
	mov.b	r9, r9
	swpb	r9
	add	r9, r9
	add	r9, r9
	add	r9, r9
	bis	r13, r9
	clr	r13
	clrc
	rrc	r4
	rra	r4
	rra	r4
	rra	r4
	rra	r4
.LBB0_2:                                ;   in Loop: Header=BB0_3 Depth=1
	inc	r10
	mov	10(r1), r12                     ; 2-byte Folded Reload
	add	#4, r12
	mov	r12, 10(r1)                     ; 2-byte Folded Spill
	add	#4, r5
	cmp	#21, r10
	jeq	.LBB0_19
.LBB0_3:                                ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB0_5 Depth 2
                                        ;     Child Loop BB0_10 Depth 2
	mov	r8, 24(r1)                      ; 2-byte Folded Spill
	mov	r9, 26(r1)                      ; 2-byte Folded Spill
	mov	r10, 12(r1)                     ; 2-byte Folded Spill
	mov	4(r1), r6                       ; 2-byte Folded Reload
	mov	r5, 8(r1)                       ; 2-byte Folded Spill
	jmp	.LBB0_5
.LBB0_4:                                ;   in Loop: Header=BB0_5 Depth=2
	add	r14, r4
	cmp	r14, r4
	mov	r2, r12
	mov	22(r1), r11                     ; 2-byte Folded Reload
	add	r15, r11
	add	r4, r7
	cmp	r4, r7
	mov	r2, r13
	mov	#1, r14
	bic	r12, r14
	mov	#1, r12
	bic	r13, r12
	add	r11, r14
	add	r12, r14
	add	#4, r6
	add	#-4, r5
	cmp	#-4, r5
	mov	r7, r4
	mov	r14, r13
	jeq	.LBB0_7
.LBB0_5:                                ;   Parent Loop BB0_3 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	mov	r13, 22(r1)                     ; 2-byte Folded Spill
	mov	18(r1), r12                     ; 2-byte Folded Reload
	add	r5, r12
	mov	0(r12), r8
	mov	2(r12), r9
	mov	0(r6), r12
	mov	2(r6), r13
	clr	r10
	clr	r11
	clr	r14
	clr	r15
	call	#__mspabi_mpyll
	mov	24(r1), r11                     ; 2-byte Folded Reload
	add	r12, r11
	mov	r11, 24(r1)                     ; 2-byte Folded Spill
	cmp	r12, r11
	mov	#1, r7
	bic	r2, r7
	mov	26(r1), r11                     ; 2-byte Folded Reload
	add	r13, r11
	add	r7, r11
	cmp	r13, r11
	mov	r2, r12
	mov	r11, 26(r1)                     ; 2-byte Folded Spill
	cmp	r13, r11
	jeq	.LBB0_4
; %bb.6:                                ;   in Loop: Header=BB0_5 Depth=2
	mov	#1, r7
	bic	r12, r7
	jmp	.LBB0_4
.LBB0_7:                                ;   in Loop: Header=BB0_3 Depth=1
	mov	12(r1), r12                     ; 2-byte Folded Reload
	cmp	#20, r12
	mov	r14, 6(r1)                      ; 2-byte Folded Spill
	jhs	.LBB0_12
; %bb.8:                                ;   in Loop: Header=BB0_3 Depth=1
	clr	r13
	mov	r13, 20(r1)                     ; 2-byte Folded Spill
	mov	10(r1), r13                     ; 2-byte Folded Reload
	mov	r12, r14
	mov	2(r1), r6                       ; 2-byte Folded Reload
	clr	r12
	mov	r12, 22(r1)                     ; 2-byte Folded Spill
	clr	r4
	clr	r5
	jmp	.LBB0_10
.LBB0_9:                                ;   in Loop: Header=BB0_10 Depth=2
	add	r14, r4
	cmp	r14, r4
	mov	r2, r13
	add	r15, r5
	add	r4, r11
	cmp	r4, r11
	mov	r2, r14
	mov	#1, r12
	bic	r13, r12
	mov	#1, r13
	bic	r14, r13
	add	r5, r12
	add	r13, r12
	mov	16(r1), r13                     ; 2-byte Folded Reload
	add	#4, r13
	add	#-4, r6
	mov	14(r1), r14                     ; 2-byte Folded Reload
	inc	r14
	cmp	#20, r14
	mov	r11, r4
	mov	r12, r5
	jhs	.LBB0_13
.LBB0_10:                               ;   Parent Loop BB0_3 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	mov	r14, 14(r1)                     ; 2-byte Folded Spill
	mov	0(r6), r8
	mov	2(r6), r9
	mov	0(r13), r12
	mov	r13, 16(r1)                     ; 2-byte Folded Spill
	mov	2(r13), r13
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
	jeq	.LBB0_9
; %bb.11:                               ;   in Loop: Header=BB0_10 Depth=2
	mov	#1, r11
	bic	r12, r11
	jmp	.LBB0_9
.LBB0_12:                               ;   in Loop: Header=BB0_3 Depth=1
	clr	r12
	mov	r12, 20(r1)                     ; 2-byte Folded Spill
	mov	r12, 22(r1)                     ; 2-byte Folded Spill
	clr	r11
.LBB0_13:                               ;   in Loop: Header=BB0_3 Depth=1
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
	mov	24(r1), r8                      ; 2-byte Folded Reload
	add	r15, r8
	cmp	r15, r8
	mov	#1, r13
	bic	r2, r13
	and	#8191, r14
	mov	26(r1), r9                      ; 2-byte Folded Reload
	add	r14, r9
	add	r13, r9
	cmp	r14, r9
	mov	r2, r15
	cmp	r14, r9
	jeq	.LBB0_15
; %bb.14:                               ;   in Loop: Header=BB0_3 Depth=1
	mov	#1, r13
	bic	r15, r13
.LBB0_15:                               ;   in Loop: Header=BB0_3 Depth=1
	add	r7, r13
	cmp	r7, r13
	mov	#1, r14
	bic	r2, r14
	mov	6(r1), r4                       ; 2-byte Folded Reload
	add	r14, r4
	mov	12(r1), r10                     ; 2-byte Folded Reload
	cmp	#20, r10
	mov	8(r1), r5                       ; 2-byte Folded Reload
	jeq	.LBB0_1
; %bb.16:                               ;   in Loop: Header=BB0_3 Depth=1
	mov	r10, r14
	add	r14, r14
	add	r14, r14
	mov	r1, r15
	add	#28, r15
	add	r14, r15
	mov	r9, r14
	and	#511, r14
	mov	r14, 2(r15)
	mov	r8, 0(r15)
	swpb	r9
	mov.b	r9, r9
	clrc
	rrc	r9
	mov	r13, r14
	add	r14, r14
	add	r14, r14
	add	r14, r14
	add	r14, r14
	add	r14, r14
	add	r14, r14
	add	r14, r14
	bis	r9, r14
	clrc
	rrc	r6
	rra	r6
	rra	r6
	rra	r6
	rra	r6
	mov	r11, r8
	mov.b	r8, r8
	swpb	r8
	add	r8, r8
	add	r8, r8
	add	r8, r8
	bis	r6, r8
	and	#-16, r8
	add	r14, r8
	cmp	r14, r8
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
	mov	r4, r11
	mov	r4, r15
	add	r15, r15
	add	r15, r15
	add	r15, r15
	add	r15, r15
	add	r15, r15
	add	r15, r15
	add	r15, r15
	bis	r13, r15
	add	r15, r9
	mov	#1, r4
	bic	r14, r4
	add	r4, r9
	cmp	r15, r9
	mov	r2, r13
	cmp	r15, r9
	jeq	.LBB0_18
; %bb.17:                               ;   in Loop: Header=BB0_3 Depth=1
	mov	#1, r4
	bic	r13, r4
.LBB0_18:                               ;   in Loop: Header=BB0_3 Depth=1
	swpb	r11
	mov.b	r11, r11
	clrc
	rrc	r11
	clrc
	rrc	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	add	r11, r12
	cmp	r11, r12
	mov	r2, r13
	add	r12, r4
	cmp	r12, r4
	mov	r2, r12
	mov	#1, r14
	bic	r13, r14
	mov	#1, r13
	bic	r12, r13
	add	r14, r13
	jmp	.LBB0_2
.LBB0_19:
	mov	r13, r10
	mov	r8, r15
	add	28(r1), r15
	cmp	r8, r15
	mov	#1, r12
	mov	#1, r13
	bic	r2, r13
	mov	r9, r14
	add	30(r1), r14
	add	r13, r14
	cmp	r9, r14
	mov	r2, r11
	cmp	r9, r14
	jeq	.LBB0_21
; %bb.20:
	mov	#1, r13
	bic	r11, r13
.LBB0_21:
	mov	r15, 28(r1)
	add	r4, r13
	cmp	r4, r13
	mov	#1, r15
	bic	r2, r15
	mov	r10, r11
	add	r15, r11
	mov	r14, r15
	and	#511, r15
	mov	r15, 30(r1)
	mov	r13, r15
	add	r15, r15
	add	r15, r15
	add	r15, r15
	swpb	r14
	add	r15, r15
	mov.b	r14, r14
	add	r15, r15
	clrc
	rrc	r14
	add	r15, r15
	add	r15, r15
	bis	r14, r15
	mov	32(r1), r14
	add	r14, r15
	cmp	r14, r15
	mov	r2, r14
	mov	r15, 32(r1)
	swpb	r13
	mov.b	r13, r13
	clrc
	rrc	r13
	add	r11, r11
	add	r11, r11
	add	r11, r11
	add	r11, r11
	add	r11, r11
	add	r11, r11
	add	r11, r11
	bis	r13, r11
	bic	r14, r12
	add	34(r1), r11
	add	r12, r11
	mov	r11, 34(r1)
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
	clr	r10
	mov	r13, r12
	add	#80, r12
	mov	r12, 2(r1)                      ; 2-byte Folded Spill
	mov	r13, 6(r1)                      ; 2-byte Folded Spill
	mov	r13, 24(r1)                     ; 2-byte Folded Spill
	clr	r9
	clr	r6
	clr	r8
	clr	r12
	jmp	.LBB1_3
.LBB1_1:                                ;   in Loop: Header=BB1_3 Depth=1
	mov	r8, 118(r1)
	mov	r15, r12
	and	#31, r12
	mov	r12, 120(r1)
	clrc
	rrc	r15
	rra	r15
	rra	r15
	rra	r15
	rra	r15
	mov	r14, r10
	mov.b	r10, r10
	swpb	r10
	add	r10, r10
	add	r10, r10
	add	r10, r10
	bis	r15, r10
	clrc
	rrc	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	mov	r13, r9
	mov.b	r9, r9
	swpb	r9
	add	r9, r9
	add	r9, r9
	add	r9, r9
	bis	r14, r9
	clr	r8
	clrc
	rrc	r13
	rra	r13
	rra	r13
	rra	r13
	rra	r13
	mov	r13, r6
.LBB1_2:                                ;   in Loop: Header=BB1_3 Depth=1
	mov	24(r1), r12                     ; 2-byte Folded Reload
	add	#4, r12
	mov	r12, 24(r1)                     ; 2-byte Folded Spill
	mov	18(r1), r12                     ; 2-byte Folded Reload
	cmp	#21, r12
	jne	.LBB1_3
	br	#.LBB1_39
.LBB1_3:                                ; =>This Loop Header: Depth=1
                                        ;     Child Loop BB1_11 Depth 2
                                        ;     Child Loop BB1_19 Depth 2
	clrc
	mov	r12, r13
	rrc	r13
	cmp	#2, r13
	mov	r13, 28(r1)                     ; 2-byte Folded Spill
	mov	r13, r14
	jhs	.LBB1_5
; %bb.4:                                ;   in Loop: Header=BB1_3 Depth=1
	mov	#1, r14
.LBB1_5:                                ;   in Loop: Header=BB1_3 Depth=1
	mov	r9, 34(r1)                      ; 2-byte Folded Spill
	mov	r10, 36(r1)                     ; 2-byte Folded Spill
	mov	r12, r13
	add	#21, r13
	clrc
	mov	r13, 4(r1)                      ; 2-byte Folded Spill
	rrc	r13
	mov	r13, 22(r1)                     ; 2-byte Folded Spill
	mov	r12, 20(r1)                     ; 2-byte Folded Spill
	cmp	#2, r12
	jhs	.LBB1_9
; %bb.6:                                ;   in Loop: Header=BB1_3 Depth=1
	mov	r6, r7
	mov	r8, r13
.LBB1_7:                                ;   in Loop: Header=BB1_3 Depth=1
	mov	r13, 16(r1)                     ; 2-byte Folded Spill
	mov	28(r1), r13                     ; 2-byte Folded Reload
	add	r13, r13
	add	r13, r13
	mov	6(r1), r12                      ; 2-byte Folded Reload
	add	r12, r13
	mov	2(r13), r9
	mov	0(r13), r8
	mov	20(r1), r6                      ; 2-byte Folded Reload
	bit	#1, r6
	jne	.LBB1_13
; %bb.8:                                ;   in Loop: Header=BB1_3 Depth=1
	clr	r10
	clr	r11
	mov	r8, r12
	mov	r9, r13
	clr	r14
	clr	r15
	call	#__mspabi_mpyll
	mov	r15, 14(r1)                     ; 2-byte Folded Spill
	jmp	.LBB1_14
.LBB1_9:                                ;   in Loop: Header=BB1_3 Depth=1
	mov	6(r1), r5                       ; 2-byte Folded Reload
	mov	24(r1), r4                      ; 2-byte Folded Reload
	jmp	.LBB1_11
.LBB1_10:                               ;   in Loop: Header=BB1_11 Depth=2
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
	mov	32(r1), r15                     ; 2-byte Folded Reload
	add	r14, r15
	mov	#1, r14
	bic	r13, r14
	mov	#1, r13
	bic	r12, r13
	add	r15, r13
	add	r14, r13
	add	#4, r5
	add	#-4, r4
	mov	30(r1), r14                     ; 2-byte Folded Reload
	add	#-1, r14
	tst	r14
	mov	r7, r6
	mov	r13, r8
	jeq	.LBB1_7
.LBB1_11:                               ;   Parent Loop BB1_3 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	mov	r14, 30(r1)                     ; 2-byte Folded Spill
	mov	r8, 32(r1)                      ; 2-byte Folded Spill
	mov	0(r5), r8
	mov	2(r5), r9
	mov	0(r4), r12
	mov	2(r4), r13
	clr	r10
	clr	r11
	clr	r14
	clr	r15
	call	#__mspabi_mpyll
	mov	r12, r11
	add	r11, r11
	mov	36(r1), r10                     ; 2-byte Folded Reload
	add	r11, r10
	mov	r10, 36(r1)                     ; 2-byte Folded Spill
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
	mov	34(r1), r11                     ; 2-byte Folded Reload
	add	r10, r11
	add	r7, r11
	cmp	r10, r11
	mov	r2, r12
	mov	r11, 34(r1)                     ; 2-byte Folded Spill
	cmp	r10, r11
	jeq	.LBB1_10
; %bb.12:                               ;   in Loop: Header=BB1_11 Depth=2
	mov	#1, r7
	bic	r12, r7
	jmp	.LBB1_10
.LBB1_13:                               ;   in Loop: Header=BB1_3 Depth=1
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
	mov	r15, 14(r1)                     ; 2-byte Folded Spill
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
.LBB1_14:                               ;   in Loop: Header=BB1_3 Depth=1
	mov	36(r1), r15                     ; 2-byte Folded Reload
	add	r12, r15
	cmp	r12, r15
	mov	r2, r12
	mov	34(r1), r11                     ; 2-byte Folded Reload
	add	r13, r11
	mov	#1, r10
	bic	r12, r10
	add	r10, r11
	cmp	r13, r11
	mov	r2, r12
	cmp	r13, r11
	jeq	.LBB1_16
; %bb.15:                               ;   in Loop: Header=BB1_3 Depth=1
	mov	#1, r10
	bic	r12, r10
.LBB1_16:                               ;   in Loop: Header=BB1_3 Depth=1
	mov	r11, 34(r1)                     ; 2-byte Folded Spill
	mov	r15, 36(r1)                     ; 2-byte Folded Spill
	inc	r6
	add	r14, r7
	cmp	r14, r7
	mov	r2, 10(r1)                      ; 2-byte Folded Spill
	add	r7, r10
	mov	r10, 12(r1)                     ; 2-byte Folded Spill
	cmp	r7, r10
	mov	r2, 8(r1)                       ; 2-byte Folded Spill
	mov	22(r1), r12                     ; 2-byte Folded Reload
	cmp	r12, r6
	mov	r6, 18(r1)                      ; 2-byte Folded Spill
	clr	r12
	jhs	.LBB1_21
; %bb.17:                               ;   in Loop: Header=BB1_3 Depth=1
	mov	r12, 30(r1)                     ; 2-byte Folded Spill
	mov	#4, r13
	mov	2(r1), r5                       ; 2-byte Folded Reload
	mov	r6, r14
	mov	r12, 32(r1)                     ; 2-byte Folded Spill
	clr	r6
	clr	r4
	jmp	.LBB1_19
.LBB1_18:                               ;   in Loop: Header=BB1_19 Depth=2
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
	add	r14, r4
	mov	#1, r14
	bic	r13, r14
	mov	#1, r7
	bic	r12, r7
	add	r4, r7
	add	r14, r7
	mov	28(r1), r13                     ; 2-byte Folded Reload
	add	#4, r13
	add	#-4, r5
	mov	26(r1), r14                     ; 2-byte Folded Reload
	inc	r14
	mov	22(r1), r12                     ; 2-byte Folded Reload
	cmp	r12, r14
	mov	r9, r6
	mov	r7, r4
	jhs	.LBB1_22
.LBB1_19:                               ;   Parent Loop BB1_3 Depth=1
                                        ; =>  This Inner Loop Header: Depth=2
	mov	r14, 26(r1)                     ; 2-byte Folded Spill
	mov	24(r1), r12                     ; 2-byte Folded Reload
	mov	r13, 28(r1)                     ; 2-byte Folded Spill
	add	r13, r12
	mov	0(r12), r8
	mov	2(r12), r9
	mov	0(r5), r12
	mov	2(r5), r13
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
	jeq	.LBB1_18
; %bb.20:                               ;   in Loop: Header=BB1_19 Depth=2
	mov	#1, r9
	bic	r12, r9
	jmp	.LBB1_18
.LBB1_21:                               ;   in Loop: Header=BB1_3 Depth=1
	mov	r12, 30(r1)                     ; 2-byte Folded Spill
	mov	r12, 32(r1)                     ; 2-byte Folded Spill
	clr	r9
	clr	r7
.LBB1_22:                               ;   in Loop: Header=BB1_3 Depth=1
	mov	20(r1), r6                      ; 2-byte Folded Reload
	cmp	#20, r6
	jne	.LBB1_24
.LBB1_23:                               ;   in Loop: Header=BB1_3 Depth=1
	mov	r9, r12
	mov	36(r1), r14                     ; 2-byte Folded Reload
	mov	34(r1), r11                     ; 2-byte Folded Reload
	mov	32(r1), r9                      ; 2-byte Folded Reload
	mov	30(r1), r8                      ; 2-byte Folded Reload
	jmp	.LBB1_33
.LBB1_24:                               ;   in Loop: Header=BB1_3 Depth=1
	mov	4(r1), r12                      ; 2-byte Folded Reload
	bit	#1, r12
	jne	.LBB1_28
; %bb.25:                               ;   in Loop: Header=BB1_3 Depth=1
	mov	r9, r5
	mov	22(r1), r13                     ; 2-byte Folded Reload
	add	r13, r13
	add	r13, r13
	mov	6(r1), r12                      ; 2-byte Folded Reload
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
	mov	30(r1), r8                      ; 2-byte Folded Reload
	add	r12, r8
	cmp	r12, r8
	mov	#1, r12
	bic	r2, r12
	mov	32(r1), r9                      ; 2-byte Folded Reload
	add	r13, r9
	add	r12, r9
	cmp	r13, r9
	mov	r2, r11
	cmp	r13, r9
	jeq	.LBB1_27
; %bb.26:                               ;   in Loop: Header=BB1_3 Depth=1
	mov	#1, r12
	bic	r11, r12
.LBB1_27:                               ;   in Loop: Header=BB1_3 Depth=1
	add	r14, r5
	cmp	r14, r5
	mov	r2, r13
	add	r7, r15
	add	r5, r12
	cmp	r5, r12
	mov	r2, r14
	mov	#1, r7
	bic	r13, r7
	mov	#1, r13
	bic	r14, r13
	add	r15, r7
	add	r13, r7
	jmp	.LBB1_32
.LBB1_28:                               ;   in Loop: Header=BB1_3 Depth=1
	cmp	#19, r6
	jhs	.LBB1_23
; %bb.29:                               ;   in Loop: Header=BB1_3 Depth=1
	mov	r9, r5
	mov	22(r1), r13                     ; 2-byte Folded Reload
	add	r13, r13
	add	r13, r13
	mov	6(r1), r12                      ; 2-byte Folded Reload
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
	mov	30(r1), r8                      ; 2-byte Folded Reload
	add	r11, r8
	cmp	r11, r8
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
	jeq	.LBB1_31
; %bb.30:                               ;   in Loop: Header=BB1_3 Depth=1
	mov	#1, r12
	bic	r11, r12
.LBB1_31:                               ;   in Loop: Header=BB1_3 Depth=1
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
	add	r11, r5
	cmp	r11, r5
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
	add	r5, r12
	cmp	r5, r12
	mov	r2, r15
	add	r7, r14
	mov	#1, r11
	bic	r15, r11
	mov	#1, r7
	bic	r13, r7
	add	r14, r7
	add	r11, r7
.LBB1_32:                               ;   in Loop: Header=BB1_3 Depth=1
	mov	36(r1), r14                     ; 2-byte Folded Reload
	mov	34(r1), r11                     ; 2-byte Folded Reload
.LBB1_33:                               ;   in Loop: Header=BB1_3 Depth=1
	mov	r9, r13
	add	r13, r13
	add	r13, r13
	add	r13, r13
	add	r13, r13
	mov	r8, r15
	swpb	r15
	mov.b	r15, r15
	clrc
	rrc	r15
	rra	r15
	rra	r15
	rra	r15
	bis	r13, r15
	add	r8, r8
	add	r8, r8
	add	r8, r8
	add	r8, r8
	add	r14, r8
	cmp	r14, r8
	mov	#1, r14
	bic	r2, r14
	and	#8191, r15
	add	r11, r15
	add	r14, r15
	cmp	r11, r15
	mov	r2, r13
	cmp	r11, r15
	jeq	.LBB1_35
; %bb.34:                               ;   in Loop: Header=BB1_3 Depth=1
	mov	#1, r14
	bic	r13, r14
.LBB1_35:                               ;   in Loop: Header=BB1_3 Depth=1
	mov	16(r1), r13                     ; 2-byte Folded Reload
	mov	14(r1), r10                     ; 2-byte Folded Reload
	add	r13, r10
	mov	#1, r11
	mov	10(r1), r13                     ; 2-byte Folded Reload
	bic	r13, r11
	mov	#1, r13
	mov	8(r1), r5                       ; 2-byte Folded Reload
	bic	r5, r13
	add	r10, r11
	add	r13, r11
	mov	12(r1), r13                     ; 2-byte Folded Reload
	add	r13, r14
	cmp	r13, r14
	mov	#1, r13
	bic	r2, r13
	add	r11, r13
	cmp	#20, r6
	jne	.LBB1_36
	br	#.LBB1_1
.LBB1_36:                               ;   in Loop: Header=BB1_3 Depth=1
	add	r6, r6
	add	r6, r6
	mov	r1, r11
	add	#38, r11
	add	r6, r11
	mov	r15, r10
	and	#511, r10
	mov	r10, 2(r11)
	mov	r8, 0(r11)
	swpb	r15
	mov.b	r15, r15
	clrc
	rrc	r15
	mov	r14, r11
	add	r11, r11
	add	r11, r11
	add	r11, r11
	add	r11, r11
	add	r11, r11
	add	r11, r11
	add	r11, r11
	bis	r15, r11
	clrc
	rrc	r9
	rra	r9
	rra	r9
	rra	r9
	rra	r9
	mov	r12, r10
	mov.b	r10, r10
	swpb	r10
	add	r10, r10
	add	r10, r10
	add	r10, r10
	bis	r9, r10
	and	#-16, r10
	add	r11, r10
	cmp	r11, r10
	mov	r2, r15
	clrc
	rrc	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	mov	r7, r9
	mov.b	r9, r9
	swpb	r9
	add	r9, r9
	add	r9, r9
	add	r9, r9
	bis	r12, r9
	swpb	r14
	mov.b	r14, r14
	clrc
	rrc	r14
	mov	r13, r11
	add	r11, r11
	add	r11, r11
	add	r11, r11
	add	r11, r11
	add	r11, r11
	add	r11, r11
	add	r11, r11
	bis	r14, r11
	add	r11, r9
	mov	#1, r6
	bic	r15, r6
	add	r6, r9
	cmp	r11, r9
	mov	r2, r12
	cmp	r11, r9
	jeq	.LBB1_38
; %bb.37:                               ;   in Loop: Header=BB1_3 Depth=1
	mov	#1, r6
	bic	r12, r6
.LBB1_38:                               ;   in Loop: Header=BB1_3 Depth=1
	swpb	r13
	mov.b	r13, r13
	clrc
	rrc	r13
	clrc
	rrc	r7
	rra	r7
	rra	r7
	rra	r7
	rra	r7
	add	r13, r7
	cmp	r13, r7
	mov	r2, r12
	add	r7, r6
	cmp	r7, r6
	mov	r2, r13
	mov	#1, r14
	bic	r12, r14
	mov	#1, r8
	bic	r13, r8
	add	r14, r8
	br	#.LBB1_2
.LBB1_39:
	mov	r10, r15
	add	38(r1), r15
	cmp	r10, r15
	mov	#1, r12
	mov	#1, r13
	bic	r2, r13
	mov	r9, r14
	add	40(r1), r14
	add	r13, r14
	cmp	r9, r14
	mov	r2, r11
	cmp	r9, r14
	jeq	.LBB1_41
; %bb.40:
	mov	#1, r13
	bic	r11, r13
.LBB1_41:
	mov	r15, 38(r1)
	add	r6, r13
	cmp	r6, r13
	mov	#1, r15
	bic	r2, r15
	add	r15, r8
	mov	r14, r15
	and	#511, r15
	mov	r15, 40(r1)
	mov	r13, r15
	add	r15, r15
	add	r15, r15
	add	r15, r15
	swpb	r14
	add	r15, r15
	mov.b	r14, r14
	add	r15, r15
	clrc
	rrc	r14
	add	r15, r15
	add	r15, r15
	bis	r14, r15
	mov	42(r1), r14
	add	r14, r15
	cmp	r14, r15
	mov	r2, r14
	mov	r15, 42(r1)
	swpb	r13
	mov.b	r13, r13
	clrc
	rrc	r13
	add	r8, r8
	add	r8, r8
	add	r8, r8
	add	r8, r8
	add	r8, r8
	add	r8, r8
	add	r8, r8
	bis	r13, r8
	bic	r14, r12
	add	44(r1), r8
	add	r12, r8
	mov	r8, 44(r1)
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
