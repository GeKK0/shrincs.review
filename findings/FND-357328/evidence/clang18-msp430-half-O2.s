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
	sub	#86, r1
	.cfi_def_cfa_offset 102
	.cfi_offset r4, -4
	.cfi_offset r5, -6
	.cfi_offset r6, -8
	.cfi_offset r7, -10
	.cfi_offset r8, -12
	.cfi_offset r9, -14
	.cfi_offset r10, -16
	mov	r12, 0(r1)                      ; 2-byte Folded Spill
.Ltmp329:
	mov	#1, r12
.Ltmp330:
	.loc	2 569 25 prologue_end           ; ./scalar_impl.h:569:25
	mov	#1, r14
	mov	r13, 10(r1)                     ; 2-byte Folded Spill
.Ltmp331:
	and	0(r13), r14
	.loc	2 569 18 is_stmt 0              ; ./scalar_impl.h:569:18
	mov	r14, 84(r1)
	.loc	2 570 32 is_stmt 1              ; ./scalar_impl.h:570:32
	mov	84(r1), r10
	.loc	2 570 22 is_stmt 0              ; ./scalar_impl.h:570:22
	mov	r10, r14
	swpb	r14
	mov	r14, r8
	sxt	r8
	rra	r8
	rra	r8
	rra	r8
	.loc	2 570 21                        ; ./scalar_impl.h:570:21
	mov.b	r14, r14
	clrc
	rrc	r14
	rra	r14
	tst	r10
	mov	r2, r15
	rra	r15
	mov	#1, r13
	bic	r15, r13
	rra	r14
	.loc	2 570 22                        ; ./scalar_impl.h:570:22
	rra	r8
	rra	r8
	rra	r8
	rra	r8
	.loc	2 570 21                        ; ./scalar_impl.h:570:21
	tst	r8
	mov	r2, r11
	rra	r11
	mov	#1, r15
	bic	r11, r15
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	tst	r8
	mov	r13, r11
	jeq	.LBB1_2
.Ltmp332:
; %bb.1:
	.loc	2 0 21                          ; ./scalar_impl.h:0:21
	mov	r15, r11
.Ltmp333:
.LBB1_2:
	.loc	2 570 21                        ; ./scalar_impl.h:570:21
	cmp	r11, r14
	bic	r2, r12
	mov	r14, r9
	sub	r15, r9
	sub	r11, r14
.Ltmp334:
	.loc	2 0 21                          ; ./scalar_impl.h:0:21
	mov	r14, 8(r1)                      ; 2-byte Folded Spill
.Ltmp335:
	.loc	2 570 21                        ; ./scalar_impl.h:570:21
	sub	r12, r9
.Ltmp336:
	.loc	2 0 21                          ; ./scalar_impl.h:0:21
	mov	r9, 6(r1)                       ; 2-byte Folded Spill
.Ltmp337:
	.loc	2 570 21                        ; ./scalar_impl.h:570:21
	add	r13, r8
	clr	r11
	clr	r12
	sub	r10, r12
.Ltmp338:
	.loc	2 0 21                          ; ./scalar_impl.h:0:21
	mov	r12, 4(r1)                      ; 2-byte Folded Spill
.Ltmp339:
	.loc	2 570 21                        ; ./scalar_impl.h:570:21
	clr	r12
	sub	r8, r12
.Ltmp340:
	.loc	2 0 21                          ; ./scalar_impl.h:0:21
	mov	r12, 2(r1)                      ; 2-byte Folded Spill
.Ltmp341:
	clr	r4
	clr	r12
	clr	r8
	jmp	.LBB1_4
.Ltmp342:
.LBB1_3:                                ;   in Loop: Header=BB1_4 Depth=1
	mov	r1, r14
	add	#12, r14
.Ltmp343:
	.loc	2 577 38 is_stmt 1              ; ./scalar_impl.h:577:38
	add	r11, r14
.Ltmp344:
	.loc	2 39 10                         ; ./scalar_impl.h:39:10
	mov	r7, 0(r14)
	mov	r5, 2(r14)
	mov	r6, 4(r14)
	mov	r13, 6(r14)
	.loc	2 38 41                         ; ./scalar_impl.h:38:41
	add	r12, r4
.Ltmp345:
	cmp	r12, r4
	mov	#1, r12
	bic	r2, r12
.Ltmp346:
	.loc	2 0 41 is_stmt 0                ; ./scalar_impl.h:0:41
	clr	r8
.Ltmp347:
	.loc	2 575 19 is_stmt 1              ; ./scalar_impl.h:575:19
	add	#8, r11
.Ltmp348:
	.loc	2 575 5 is_stmt 0               ; ./scalar_impl.h:575:5
	cmp	#72, r11
	jeq	.LBB1_12
.Ltmp349:
.LBB1_4:                                ; =>This Inner Loop Header: Depth=1
	.loc	2 577 38 is_stmt 1              ; ./scalar_impl.h:577:38
	mov	10(r1), r13                     ; 2-byte Folded Reload
	add	r11, r13
	mov	0(r13), r15
.Ltmp350:
	.loc	2 37 39                         ; ./scalar_impl.h:37:39
	add	r15, r4
.Ltmp351:
	cmp	r15, r4
	mov	#1, r10
	bic	r2, r10
.Ltmp352:
	.loc	2 577 38                        ; ./scalar_impl.h:577:38
	mov	2(r13), r7
.Ltmp353:
	.loc	2 37 39                         ; ./scalar_impl.h:37:39
	add	r7, r12
.Ltmp354:
	add	r10, r12
.Ltmp355:
	cmp	r7, r12
	mov	r2, r15
.Ltmp356:
	cmp	r7, r12
	jeq	.LBB1_6
.Ltmp357:
; %bb.5:                                ;   in Loop: Header=BB1_4 Depth=1
	.loc	2 0 39 is_stmt 0                ; ./scalar_impl.h:0:39
	mov	#1, r10
	bic	r15, r10
.Ltmp358:
.LBB1_6:                                ;   in Loop: Header=BB1_4 Depth=1
	.loc	2 576 37 is_stmt 1              ; ./scalar_impl.h:576:37
	mov	4(r1), r7                       ; 2-byte Folded Reload
	and	p521_sc_n(r11), r7
.Ltmp359:
	.loc	2 37 61                         ; ./scalar_impl.h:37:61
	add	r4, r7
.Ltmp360:
	cmp	r4, r7
	mov	#1, r6
	bic	r2, r6
.Ltmp361:
	.loc	2 576 37                        ; ./scalar_impl.h:576:37
	mov	2(r1), r5                       ; 2-byte Folded Reload
	and	p521_sc_n+2(r11), r5
.Ltmp362:
	.loc	2 37 61                         ; ./scalar_impl.h:37:61
	add	r12, r5
.Ltmp363:
	add	r6, r5
.Ltmp364:
	cmp	r12, r5
	mov	r2, r15
	cmp	r12, r5
	jeq	.LBB1_8
.Ltmp365:
; %bb.7:                                ;   in Loop: Header=BB1_4 Depth=1
	.loc	2 0 61 is_stmt 0                ; ./scalar_impl.h:0:61
	mov	#1, r6
	bic	r15, r6
.Ltmp366:
.LBB1_8:                                ;   in Loop: Header=BB1_4 Depth=1
	.loc	2 576 37 is_stmt 1              ; ./scalar_impl.h:576:37
	mov	8(r1), r12                      ; 2-byte Folded Reload
	and	p521_sc_n+4(r11), r12
.Ltmp367:
	.loc	2 38 29                         ; ./scalar_impl.h:38:29
	mov	r12, r4
	add	4(r13), r4
	cmp	r12, r4
	mov	r2, r9
.Ltmp368:
	.loc	2 576 37                        ; ./scalar_impl.h:576:37
	mov	6(r1), r15                      ; 2-byte Folded Reload
	and	p521_sc_n+6(r11), r15
.Ltmp369:
	.loc	2 38 29                         ; ./scalar_impl.h:38:29
	mov	r15, r14
	add	6(r13), r14
	mov	#1, r12
.Ltmp370:
	bic	r9, r12
	add	r12, r14
	cmp	r15, r14
	mov	r2, r13
	cmp	r15, r14
	jeq	.LBB1_10
.Ltmp371:
; %bb.9:                                ;   in Loop: Header=BB1_4 Depth=1
	.loc	2 0 29 is_stmt 0                ; ./scalar_impl.h:0:29
	mov	#1, r12
	bic	r13, r12
.Ltmp372:
.LBB1_10:                               ;   in Loop: Header=BB1_4 Depth=1
	.loc	2 37 39 is_stmt 1               ; ./scalar_impl.h:37:39
	add	r8, r10
	cmp	r8, r10
	mov	r2, r13
	.loc	2 37 61 is_stmt 0               ; ./scalar_impl.h:37:61
	add	r10, r6
.Ltmp373:
	cmp	r10, r6
	mov	r2, r15
.Ltmp374:
	.loc	2 37 39                         ; ./scalar_impl.h:37:39
	mov	#1, r10
	bic	r13, r10
	add	r10, r8
.Ltmp375:
	.loc	2 37 61                         ; ./scalar_impl.h:37:61
	mov	#1, r13
	bic	r15, r13
	add	r8, r13
.Ltmp376:
	.loc	2 38 41 is_stmt 1               ; ./scalar_impl.h:38:41
	add	r4, r6
.Ltmp377:
	cmp	r4, r6
	mov	#1, r4
	bic	r2, r4
	add	r14, r13
.Ltmp378:
	add	r4, r13
.Ltmp379:
	cmp	r14, r13
	mov	r2, r10
	cmp	r14, r13
	jeq	.LBB1_3
.Ltmp380:
; %bb.11:                               ;   in Loop: Header=BB1_4 Depth=1
	.loc	2 0 41 is_stmt 0                ; ./scalar_impl.h:0:41
	mov	#1, r4
	bic	r10, r4
	jmp	.LBB1_3
.Ltmp381:
.LBB1_12:
	.loc	2 582 20 is_stmt 1              ; ./scalar_impl.h:582:20
	mov	18(r1), r14
	.loc	2 582 31 is_stmt 0              ; ./scalar_impl.h:582:31
	mov	r14, r12
.Ltmp382:
	mov.b	r12, r12
	swpb	r12
	add	r12, r12
	add	r12, r12
	add	r12, r12
	add	r12, r12
	add	r12, r12
	add	r12, r12
	add	r12, r12
	.loc	2 582 20                        ; ./scalar_impl.h:582:20
	mov	16(r1), r13
	.loc	2 582 31                        ; ./scalar_impl.h:582:31
	clrc
	mov	r13, r15
	rrc	r15
	bis	r12, r15
	mov.b	r13, r13
	swpb	r13
	add	r13, r13
	add	r13, r13
	add	r13, r13
	add	r13, r13
	add	r13, r13
	add	r13, r13
	add	r13, r13
	.loc	2 582 20                        ; ./scalar_impl.h:582:20
	mov	14(r1), r12
	.loc	2 582 31                        ; ./scalar_impl.h:582:31
	clrc
	mov	r12, r11
	rrc	r11
	bis	r13, r11
	mov.b	r12, r12
	swpb	r12
	.loc	2 582 20                        ; ./scalar_impl.h:582:20
	mov	12(r1), r13
	.loc	2 582 31                        ; ./scalar_impl.h:582:31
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
	.loc	2 582 34                        ; ./scalar_impl.h:582:34
	mov	20(r1), r13
	.loc	2 582 31                        ; ./scalar_impl.h:582:31
	mov	r13, r8
	mov.b	r8, r8
	swpb	r8
	clrc
	rrc	r14
	add	r8, r8
	add	r8, r8
	add	r8, r8
	add	r8, r8
	add	r8, r8
	add	r8, r8
	add	r8, r8
	bis	r14, r8
	.loc	2 582 34                        ; ./scalar_impl.h:582:34
	mov	22(r1), r10
	mov	24(r1), r9
	mov	26(r1), r14
	mov	0(r1), r7                       ; 2-byte Folded Reload
	.loc	2 582 17                        ; ./scalar_impl.h:582:17
	mov	r8, 6(r7)
	mov	r12, 0(r7)
	mov	r11, 2(r7)
	mov	r15, 4(r7)
	.loc	2 582 31                        ; ./scalar_impl.h:582:31
	mov	r14, r15
	mov.b	r15, r15
	swpb	r15
	add	r15, r15
	add	r15, r15
	add	r15, r15
	add	r15, r15
	add	r15, r15
	add	r15, r15
	add	r15, r15
	clrc
	mov	r9, r12
	rrc	r12
	bis	r15, r12
	mov.b	r9, r9
	swpb	r9
	add	r9, r9
	add	r9, r9
	add	r9, r9
	add	r9, r9
	add	r9, r9
	add	r9, r9
	add	r9, r9
	clrc
	mov	r10, r8
	rrc	r8
	bis	r9, r8
	mov.b	r10, r10
	swpb	r10
	clrc
	rrc	r13
	add	r10, r10
	add	r10, r10
	add	r10, r10
	add	r10, r10
	add	r10, r10
	add	r10, r10
	add	r10, r10
	bis	r13, r10
.Ltmp383:
	.loc	2 582 34                        ; ./scalar_impl.h:582:34
	mov	30(r1), r15
	mov	32(r1), r9
	mov	34(r1), r13
	mov	28(r1), r11
	.loc	2 582 17                        ; ./scalar_impl.h:582:17
	mov	r10, 8(r7)
	mov	r8, 10(r7)
	mov	r12, 12(r7)
	.loc	2 582 31                        ; ./scalar_impl.h:582:31
	clrc
	rrc	r14
	mov	r11, r12
	mov.b	r12, r12
	swpb	r12
	add	r12, r12
	add	r12, r12
	add	r12, r12
	add	r12, r12
	add	r12, r12
	add	r12, r12
	add	r12, r12
	bis	r14, r12
	.loc	2 582 17                        ; ./scalar_impl.h:582:17
	mov	r12, 14(r7)
	.loc	2 582 31                        ; ./scalar_impl.h:582:31
	mov	r13, r14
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
	mov	r9, r12
	rrc	r12
	bis	r14, r12
	mov.b	r9, r9
	swpb	r9
	add	r9, r9
	add	r9, r9
	add	r9, r9
	add	r9, r9
	add	r9, r9
	add	r9, r9
	add	r9, r9
	clrc
	mov	r15, r8
	rrc	r8
	bis	r9, r8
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
.Ltmp384:
	.loc	2 582 34                        ; ./scalar_impl.h:582:34
	mov	38(r1), r11
	mov	40(r1), r9
	mov	42(r1), r14
	mov	36(r1), r10
	.loc	2 582 17                        ; ./scalar_impl.h:582:17
	mov	r15, 16(r7)
	mov	r8, 18(r7)
	mov	r12, 20(r7)
	.loc	2 582 31                        ; ./scalar_impl.h:582:31
	clrc
	rrc	r13
	mov	r10, r12
	mov.b	r12, r12
	swpb	r12
	add	r12, r12
	add	r12, r12
	add	r12, r12
	add	r12, r12
	add	r12, r12
	add	r12, r12
	add	r12, r12
	bis	r13, r12
	.loc	2 582 17                        ; ./scalar_impl.h:582:17
	mov	r12, 22(r7)
	.loc	2 582 31                        ; ./scalar_impl.h:582:31
	mov	r14, r13
	mov.b	r13, r13
	swpb	r13
	add	r13, r13
	add	r13, r13
	add	r13, r13
	add	r13, r13
	add	r13, r13
	add	r13, r13
	add	r13, r13
	clrc
	mov	r9, r12
	rrc	r12
	bis	r13, r12
	mov.b	r9, r9
	swpb	r9
	add	r9, r9
	add	r9, r9
	add	r9, r9
	add	r9, r9
	add	r9, r9
	add	r9, r9
	add	r9, r9
	clrc
	mov	r11, r8
	rrc	r8
	bis	r9, r8
	mov.b	r11, r11
	swpb	r11
	clrc
	rrc	r10
	add	r11, r11
	add	r11, r11
	add	r11, r11
	add	r11, r11
	add	r11, r11
	add	r11, r11
	add	r11, r11
	bis	r10, r11
.Ltmp385:
	.loc	2 582 34                        ; ./scalar_impl.h:582:34
	mov	46(r1), r15
	mov	48(r1), r9
	mov	50(r1), r13
	mov	44(r1), r10
	.loc	2 582 17                        ; ./scalar_impl.h:582:17
	mov	r11, 24(r7)
	mov	r8, 26(r7)
	mov	r12, 28(r7)
	.loc	2 582 31                        ; ./scalar_impl.h:582:31
	clrc
	rrc	r14
	mov	r10, r12
	mov.b	r12, r12
	swpb	r12
	add	r12, r12
	add	r12, r12
	add	r12, r12
	add	r12, r12
	add	r12, r12
	add	r12, r12
	add	r12, r12
	bis	r14, r12
	.loc	2 582 17                        ; ./scalar_impl.h:582:17
	mov	r12, 30(r7)
	.loc	2 582 31                        ; ./scalar_impl.h:582:31
	mov	r13, r14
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
	mov	r9, r12
	rrc	r12
	bis	r14, r12
	mov.b	r9, r9
	swpb	r9
	add	r9, r9
	add	r9, r9
	add	r9, r9
	add	r9, r9
	add	r9, r9
	add	r9, r9
	add	r9, r9
	clrc
	mov	r15, r8
	rrc	r8
	bis	r9, r8
	mov.b	r15, r15
	swpb	r15
	clrc
	rrc	r10
	add	r15, r15
	add	r15, r15
	add	r15, r15
	add	r15, r15
	add	r15, r15
	add	r15, r15
	add	r15, r15
	bis	r10, r15
.Ltmp386:
	.loc	2 582 34                        ; ./scalar_impl.h:582:34
	mov	54(r1), r11
	mov	56(r1), r9
	mov	58(r1), r14
	mov	52(r1), r10
	.loc	2 582 17                        ; ./scalar_impl.h:582:17
	mov	r15, 32(r7)
	mov	r8, 34(r7)
	mov	r12, 36(r7)
	.loc	2 582 31                        ; ./scalar_impl.h:582:31
	clrc
	rrc	r13
	mov	r10, r12
	mov.b	r12, r12
	swpb	r12
	add	r12, r12
	add	r12, r12
	add	r12, r12
	add	r12, r12
	add	r12, r12
	add	r12, r12
	add	r12, r12
	bis	r13, r12
	.loc	2 582 17                        ; ./scalar_impl.h:582:17
	mov	r12, 38(r7)
	.loc	2 582 31                        ; ./scalar_impl.h:582:31
	mov	r14, r13
	mov.b	r13, r13
	swpb	r13
	add	r13, r13
	add	r13, r13
	add	r13, r13
	add	r13, r13
	add	r13, r13
	add	r13, r13
	add	r13, r13
	clrc
	mov	r9, r12
	rrc	r12
	bis	r13, r12
	mov.b	r9, r9
	swpb	r9
	add	r9, r9
	add	r9, r9
	add	r9, r9
	add	r9, r9
	add	r9, r9
	add	r9, r9
	add	r9, r9
	clrc
	mov	r11, r8
	rrc	r8
	bis	r9, r8
	mov.b	r11, r11
	swpb	r11
	clrc
	rrc	r10
	add	r11, r11
	add	r11, r11
	add	r11, r11
	add	r11, r11
	add	r11, r11
	add	r11, r11
	add	r11, r11
	bis	r10, r11
.Ltmp387:
	.loc	2 582 34                        ; ./scalar_impl.h:582:34
	mov	62(r1), r10
	mov	64(r1), r9
	mov	66(r1), r15
	mov	60(r1), r13
	.loc	2 582 17                        ; ./scalar_impl.h:582:17
	mov	r11, 40(r7)
	mov	r8, 42(r7)
	mov	r12, 44(r7)
	.loc	2 582 31                        ; ./scalar_impl.h:582:31
	clrc
	rrc	r14
	mov	r13, r12
	mov.b	r12, r12
	swpb	r12
	add	r12, r12
	add	r12, r12
	add	r12, r12
	add	r12, r12
	add	r12, r12
	add	r12, r12
	add	r12, r12
	bis	r14, r12
	.loc	2 582 17                        ; ./scalar_impl.h:582:17
	mov	r12, 46(r7)
	.loc	2 582 31                        ; ./scalar_impl.h:582:31
	mov	r15, r14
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
	mov	r9, r12
	rrc	r12
	bis	r14, r12
	mov.b	r9, r9
	swpb	r9
	add	r9, r9
	add	r9, r9
	add	r9, r9
	add	r9, r9
	add	r9, r9
	add	r9, r9
	add	r9, r9
	clrc
	mov	r10, r8
	rrc	r8
	bis	r9, r8
	mov.b	r10, r10
	swpb	r10
	clrc
	rrc	r13
	add	r10, r10
	add	r10, r10
	add	r10, r10
	add	r10, r10
	add	r10, r10
	add	r10, r10
	add	r10, r10
	bis	r13, r10
.Ltmp388:
	.loc	2 582 34                        ; ./scalar_impl.h:582:34
	mov	74(r1), r13
	mov	70(r1), r11
	mov	72(r1), r14
	mov	68(r1), r9
	.loc	2 582 17                        ; ./scalar_impl.h:582:17
	mov	r10, 48(r7)
	mov	r8, 50(r7)
	mov	r12, 52(r7)
	.loc	2 582 31                        ; ./scalar_impl.h:582:31
	clrc
	rrc	r15
	mov	r9, r12
	mov.b	r12, r12
	swpb	r12
	add	r12, r12
	add	r12, r12
	add	r12, r12
	add	r12, r12
	add	r12, r12
	add	r12, r12
	add	r12, r12
	bis	r15, r12
	.loc	2 582 17                        ; ./scalar_impl.h:582:17
	mov	r12, 54(r7)
	.loc	2 582 31                        ; ./scalar_impl.h:582:31
	mov	r14, r15
	mov.b	r15, r15
	swpb	r15
	add	r15, r15
	add	r15, r15
	add	r15, r15
	add	r15, r15
	add	r15, r15
	add	r15, r15
	add	r15, r15
	clrc
	mov	r11, r12
	rrc	r12
	bis	r15, r12
	mov.b	r11, r11
	swpb	r11
	clrc
	rrc	r9
	add	r11, r11
	add	r11, r11
	add	r11, r11
	add	r11, r11
	add	r11, r11
	add	r11, r11
	add	r11, r11
	bis	r9, r11
	mov	r13, r8
	mov.b	r8, r8
	swpb	r8
	clrc
	rrc	r14
	add	r8, r8
	add	r8, r8
	add	r8, r8
	add	r8, r8
	add	r8, r8
	add	r8, r8
	add	r8, r8
	bis	r14, r8
.Ltmp389:
	.loc	2 582 34                        ; ./scalar_impl.h:582:34
	mov	76(r1), r14
	mov	78(r1), r9
	mov	80(r1), r10
	mov	82(r1), r15
	.loc	2 582 17                        ; ./scalar_impl.h:582:17
	mov	r8, 60(r7)
	mov	r11, 56(r7)
	mov	r12, 58(r7)
.Ltmp390:
	.loc	2 584 20 is_stmt 1              ; ./scalar_impl.h:584:20
	clrc
	mov	r15, r12
	rrc	r12
	.loc	2 584 13 is_stmt 0              ; ./scalar_impl.h:584:13
	mov	r12, 70(r7)
	.loc	2 584 20                        ; ./scalar_impl.h:584:20
	mov	r10, r11
	mov.b	r11, r11
	swpb	r11
	add	r11, r11
	add	r11, r11
	add	r11, r11
	add	r11, r11
	add	r11, r11
	add	r11, r11
	add	r11, r11
	clrc
	mov	r9, r12
	rrc	r12
	bis	r11, r12
	mov.b	r9, r9
	swpb	r9
	add	r9, r9
	add	r9, r9
	add	r9, r9
	add	r9, r9
	add	r9, r9
	add	r9, r9
	add	r9, r9
	clrc
	mov	r14, r11
	rrc	r11
	bis	r9, r11
	mov.b	r15, r15
	swpb	r15
	clrc
	rrc	r10
	add	r15, r15
	add	r15, r15
	add	r15, r15
	add	r15, r15
	add	r15, r15
	add	r15, r15
	add	r15, r15
	bis	r10, r15
	.loc	2 584 13                        ; ./scalar_impl.h:584:13
	mov	r15, 68(r7)
	mov	r11, 64(r7)
	mov	r12, 66(r7)
.Ltmp391:
	.loc	2 582 31 is_stmt 1              ; ./scalar_impl.h:582:31
	clrc
	rrc	r13
	mov.b	r14, r14
	swpb	r14
	add	r14, r14
	add	r14, r14
	add	r14, r14
	add	r14, r14
	add	r14, r14
	add	r14, r14
	add	r14, r14
	bis	r13, r14
	.loc	2 582 17 is_stmt 0              ; ./scalar_impl.h:582:17
	mov	r14, 62(r7)
.Ltmp392:
	.loc	2 0 17                          ; ./scalar_impl.h:0:17
	mov	r1, r10
	add	#12, r10
.Ltmp393:
	.loc	3 254 5 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:254:5
	mov	r10, r12
	clr	r13
	mov	#72, r14
	call	#memset
.Ltmp394:
	.loc	3 255 5                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:255:5
	;APP
	;NO_APP
.Ltmp395:
	.loc	0 3 75 epilogue_begin           ; sc_clang.c:3:75
	add	#86, r1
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
	.cfi_def_cfa_offset 4
	pop	r4
.Ltmp396:
	.cfi_def_cfa_offset 2
	.cfi_restore r4
	.cfi_restore r5
	.cfi_restore r6
	.cfi_restore r7
	.cfi_restore r8
	.cfi_restore r9
	.cfi_restore r10
	ret
.Ltmp397:
.Lfunc_end1:
	.size	w_half, .Lfunc_end1-w_half
	.cfi_endproc
                                        ; -- End function
	.globl	w_negate                        ; -- Begin function w_negate
	.p2align	1
	.type	w_negate,@function
