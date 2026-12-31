	.text
	.file	"sc_clang.c"
	.file	0 "/home/marian/.hermes/cache/scratch/w1870" "sc_clang.c" md5 0xf1c829e14e64807ef6b313f20d7cd9fd
	.file	1 "shim" "stdint.h" md5 0x0c7ee100c894d2f89df42ac464a9212d
	.file	2 "." "scalar_impl.h" md5 0xcf64f709d9c35a033b414f3e6ab33ef2
	.globl	w_add                           ; -- Begin function w_add
w_half:                                 ; @w_half
.Lfunc_begin1:
	.loc	0 3 0 is_stmt 1                 ; sc_clang.c:3:0
	.cfi_startproc
; %bb.0:
	push	r4
	.cfi_def_cfa_offset 4
	push	r5
	.cfi_def_cfa_offset 6
	push	r6
	.cfi_def_cfa_offset 8
	push	r7
	.cfi_def_cfa_offset 10
	push	r8
	.cfi_def_cfa_offset 12
	push	r9
	.cfi_def_cfa_offset 14
	push	r10
	.cfi_def_cfa_offset 16
	sub	#112, r1
	.cfi_def_cfa_offset 128
	.cfi_offset r4, -4
	.cfi_offset r5, -6
	.cfi_offset r6, -8
	.cfi_offset r7, -10
	.cfi_offset r8, -12
	.cfi_offset r9, -14
	.cfi_offset r10, -16
	mov	r12, 24(r1)                     ; 2-byte Folded Spill
.Ltmp47:
	mov	#1, r14
.Ltmp48:
	.loc	2 569 25 prologue_end           ; ./scalar_impl.h:569:25
	mov	#1, r12
	mov	r13, 28(r1)                     ; 2-byte Folded Spill
.Ltmp49:
	and	0(r13), r12
	.loc	2 569 18 is_stmt 0              ; ./scalar_impl.h:569:18
	mov	r12, 110(r1)
	.loc	2 570 32 is_stmt 1              ; ./scalar_impl.h:570:32
	mov	110(r1), r12
	.loc	2 570 22 is_stmt 0              ; ./scalar_impl.h:570:22
	mov	r12, r10
	swpb	r10
	mov	r10, r13
	sxt	r13
	rra	r13
	rra	r13
	rra	r13
	.loc	2 570 21                        ; ./scalar_impl.h:570:21
	mov.b	r10, r10
	clrc
	rrc	r10
	rra	r10
	tst	r12
	mov	r2, r11
	rra	r11
	mov	#1, r15
	bic	r11, r15
	rra	r10
	.loc	2 570 22                        ; ./scalar_impl.h:570:22
	rra	r13
	rra	r13
	rra	r13
	rra	r13
	.loc	2 570 21                        ; ./scalar_impl.h:570:21
	tst	r13
	mov	r2, r7
	rra	r7
	mov	#1, r11
	bic	r7, r11
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	tst	r13
	mov	r15, r6
	jeq	.LBB1_2
.Ltmp50:
; %bb.1:
	.loc	2 0 21                          ; ./scalar_impl.h:0:21
	mov	r11, r6
.Ltmp51:
.LBB1_2:
	.loc	2 570 21                        ; ./scalar_impl.h:570:21
	cmp	r6, r10
	bic	r2, r14
	mov	r10, r7
	sub	r11, r7
	sub	r6, r10
.Ltmp52:
	.loc	2 0 21                          ; ./scalar_impl.h:0:21
	mov	r10, 26(r1)                     ; 2-byte Folded Spill
.Ltmp53:
	.loc	2 570 21                        ; ./scalar_impl.h:570:21
	sub	r14, r7
.Ltmp54:
	add	r15, r13
	clr	r6
	clr	r5
	sub	r12, r5
.Ltmp55:
	clr	r4
	sub	r13, r4
.Ltmp56:
	.loc	2 572 14 is_stmt 1              ; ./scalar_impl.h:572:14
	clr	36(r1)
	clr	34(r1)
	clr	32(r1)
	clr	30(r1)
.Ltmp57:
.LBB1_3:                                ; =>This Inner Loop Header: Depth=1
	.loc	2 575 5                         ; ./scalar_impl.h:575:5
	cmp	#72, r6
	jeq	.LBB1_5
.Ltmp58:
; %bb.4:                                ;   in Loop: Header=BB1_3 Depth=1
	.loc	2 577 38                        ; ./scalar_impl.h:577:38
	mov	28(r1), r15                     ; 2-byte Folded Reload
	add	r6, r15
	mov	0(r15), r12
	mov	2(r15), r13
	mov	4(r15), r14
	mov	6(r15), r15
	.loc	2 577 52 is_stmt 0              ; ./scalar_impl.h:577:52
	mov	30(r1), r11
	mov	32(r1), r10
	mov	34(r1), r9
	mov	36(r1), r8
	.loc	2 577 9                         ; ./scalar_impl.h:577:9
	mov	r8, 22(r1)
	mov	r9, 20(r1)
	mov	r10, 18(r1)
	mov	r11, 16(r1)
	.loc	2 576 37 is_stmt 1              ; ./scalar_impl.h:576:37
	mov	r7, r11
	and	p521_sc_n+6(r6), r11
.Ltmp59:
	.loc	2 577 9                         ; ./scalar_impl.h:577:9
	mov	r11, 14(r1)
	.loc	2 576 37                        ; ./scalar_impl.h:576:37
	mov	26(r1), r11                     ; 2-byte Folded Reload
.Ltmp60:
	and	p521_sc_n+4(r6), r11
.Ltmp61:
	.loc	2 577 9                         ; ./scalar_impl.h:577:9
	mov	r11, 12(r1)
	.loc	2 576 37                        ; ./scalar_impl.h:576:37
	mov	r4, r11
.Ltmp62:
	and	p521_sc_n+2(r6), r11
.Ltmp63:
	.loc	2 577 9                         ; ./scalar_impl.h:577:9
	mov	r11, 10(r1)
	.loc	2 576 37                        ; ./scalar_impl.h:576:37
	mov	r5, r11
.Ltmp64:
	and	p521_sc_n(r6), r11
.Ltmp65:
	.loc	2 577 9                         ; ./scalar_impl.h:577:9
	mov	r11, 8(r1)
	mov	r15, 6(r1)
	mov	r14, 4(r1)
	mov	r13, 2(r1)
	mov	r12, 0(r1)
	mov	r1, r12
	add	#38, r12
	.loc	2 577 38 is_stmt 0              ; ./scalar_impl.h:577:38
	add	r6, r12
	mov	r1, r13
	add	#30, r13
	.loc	2 577 9                         ; ./scalar_impl.h:577:9
	call	#p521_u64_addc
.Ltmp66:
	.loc	2 575 5 is_stmt 1               ; ./scalar_impl.h:575:5
	add	#8, r6
.Ltmp67:
	.loc	2 0 5 is_stmt 0                 ; ./scalar_impl.h:0:5
	jmp	.LBB1_3
.Ltmp68:
.LBB1_5:
	clr	r12
	mov	24(r1), r7                      ; 2-byte Folded Reload
.Ltmp69:
.LBB1_6:                                ; =>This Inner Loop Header: Depth=1
	.loc	2 581 5 is_stmt 1               ; ./scalar_impl.h:581:5
	cmp	#64, r12
	jeq	.LBB1_8
.Ltmp70:
; %bb.7:                                ;   in Loop: Header=BB1_6 Depth=1
	.loc	2 0 5 is_stmt 0                 ; ./scalar_impl.h:0:5
	mov	r1, r11
	add	#38, r11
.Ltmp71:
	.loc	2 582 20 is_stmt 1              ; ./scalar_impl.h:582:20
	add	r12, r11
	mov	2(r11), r13
	.loc	2 582 31 is_stmt 0              ; ./scalar_impl.h:582:31
	mov	r13, r14
	mov.b	r14, r14
	swpb	r14
	.loc	2 582 20                        ; ./scalar_impl.h:582:20
	mov	0(r11), r15
	.loc	2 582 31                        ; ./scalar_impl.h:582:31
	clrc
	rrc	r15
	add	r14, r14
	add	r14, r14
	add	r14, r14
	add	r14, r14
	add	r14, r14
	add	r14, r14
	add	r14, r14
	bis	r15, r14
	.loc	2 582 20                        ; ./scalar_impl.h:582:20
	mov	6(r11), r9
	.loc	2 582 31                        ; ./scalar_impl.h:582:31
	mov	r9, r10
	mov.b	r10, r10
	swpb	r10
	add	r10, r10
	add	r10, r10
	add	r10, r10
	add	r10, r10
	add	r10, r10
	add	r10, r10
	add	r10, r10
	.loc	2 582 20                        ; ./scalar_impl.h:582:20
	mov	4(r11), r15
	.loc	2 582 31                        ; ./scalar_impl.h:582:31
	clrc
	mov	r15, r8
	rrc	r8
	bis	r10, r8
	.loc	2 582 34                        ; ./scalar_impl.h:582:34
	mov.b	8(r11), r10
	.loc	2 582 31                        ; ./scalar_impl.h:582:31
	swpb	r10
	clrc
	rrc	r9
	add	r10, r10
	add	r10, r10
	add	r10, r10
	add	r10, r10
	add	r10, r10
	add	r10, r10
	add	r10, r10
	bis	r9, r10
	.loc	2 582 17                        ; ./scalar_impl.h:582:17
	mov	r7, r11
	add	r12, r11
	mov	r10, 6(r11)
	mov	r8, 4(r11)
	mov	r14, 0(r11)
	.loc	2 582 31                        ; ./scalar_impl.h:582:31
	mov.b	r15, r15
	swpb	r15
	clrc
	rrc	r13
	add	r15, r15
	add	r15, r15
	add	r15, r15
	add	r15, r15
	add	r15, r15
	add	r15, r15
	add	r15, r15
	bis	r13, r15
	.loc	2 582 17                        ; ./scalar_impl.h:582:17
	mov	r15, 2(r11)
.Ltmp72:
	.loc	2 581 5 is_stmt 1               ; ./scalar_impl.h:581:5
	add	#8, r12
.Ltmp73:
	.loc	2 0 5 is_stmt 0                 ; ./scalar_impl.h:0:5
	jmp	.LBB1_6
.Ltmp74:
.LBB1_8:
	.loc	2 584 15 is_stmt 1              ; ./scalar_impl.h:584:15
	mov	108(r1), r14
	.loc	2 584 20 is_stmt 0              ; ./scalar_impl.h:584:20
	clrc
	mov	r14, r15
	rrc	r15
	.loc	2 584 15                        ; ./scalar_impl.h:584:15
	mov	106(r1), r12
.Ltmp75:
	mov	102(r1), r11
	mov	104(r1), r13
	.loc	2 584 13                        ; ./scalar_impl.h:584:13
	mov	r15, 70(r7)
	.loc	2 584 20                        ; ./scalar_impl.h:584:20
	mov	r13, r15
	mov.b	r15, r15
	swpb	r15
	clrc
	rrc	r11
	add	r15, r15
	add	r15, r15
	add	r15, r15
	add	r15, r15
	add	r15, r15
	add	r15, r15
	add	r15, r15
	bis	r11, r15
	mov.b	r14, r14
	swpb	r14
	add	r14, r14
	add	r14, r14
	add	r14, r14
	add	r14, r14
	add	r14, r14
	add	r14, r14
	add	r14, r14
	clrc
	mov	r12, r11
	rrc	r11
	bis	r14, r11
	.loc	2 584 13                        ; ./scalar_impl.h:584:13
	mov	r11, 68(r7)
	mov	r15, 64(r7)
	.loc	2 584 20                        ; ./scalar_impl.h:584:20
	mov.b	r12, r12
	swpb	r12
	clrc
	rrc	r13
	add	r12, r12
	add	r12, r12
	add	r12, r12
	add	r12, r12
	add	r12, r12
	add	r12, r12
	add	r12, r12
	bis	r13, r12
	.loc	2 584 13                        ; ./scalar_impl.h:584:13
	mov	r12, 66(r7)
.Ltmp76:
	.loc	2 0 13                          ; ./scalar_impl.h:0:13
	mov	r1, r10
	add	#38, r10
.Ltmp77:
	.loc	3 254 5 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:254:5
	mov	r10, r12
	clr	r13
	mov	#72, r14
	call	#memset
.Ltmp78:
	.loc	3 255 5                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:255:5
	;APP
	;NO_APP
.Ltmp79:
	.loc	0 3 75 epilogue_begin           ; sc_clang.c:3:75
	add	#112, r1
	.cfi_def_cfa_offset 16
	pop	r10
	.cfi_def_cfa_offset 14
	pop	r9
	.cfi_def_cfa_offset 12
	pop	r8
	.cfi_def_cfa_offset 10
	pop	r7
	.cfi_def_cfa_offset 8
	pop	r6
	.cfi_def_cfa_offset 6
	pop	r5
.Ltmp80:
	.cfi_def_cfa_offset 4
	pop	r4
.Ltmp81:
	.cfi_def_cfa_offset 2
	.cfi_restore r4
	.cfi_restore r5
	.cfi_restore r6
	.cfi_restore r7
	.cfi_restore r8
	.cfi_restore r9
	.cfi_restore r10
	ret
.Ltmp82:
.Lfunc_end1:
	.size	w_half, .Lfunc_end1-w_half
	.cfi_endproc
                                        ; -- End function
	.globl	w_negate                        ; -- Begin function w_negate
	.p2align	1
	.type	w_negate,@function
