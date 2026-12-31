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
	sub	#162, r1
	.cfi_def_cfa_offset 178
	.cfi_offset r4, -4
	.cfi_offset r5, -6
	.cfi_offset r6, -8
	.cfi_offset r7, -10
	.cfi_offset r8, -12
	.cfi_offset r9, -14
	.cfi_offset r10, -16
	mov	r12, 62(r1)                     ; 2-byte Folded Spill
.Ltmp616:
	.loc	2 569 31 prologue_end           ; ./scalar_impl.h:569:31
	mov	6(r13), r14
	mov	4(r13), r12
	mov	r12, 78(r1)                     ; 2-byte Folded Spill
	mov	2(r13), r12
	mov	r12, 82(r1)                     ; 2-byte Folded Spill
	mov	0(r13), r12
	mov	r12, 68(r1)                     ; 2-byte Folded Spill
	.loc	2 569 25 is_stmt 0              ; ./scalar_impl.h:569:25
	and	#1, r12
	.loc	2 569 18                        ; ./scalar_impl.h:569:18
	mov	r12, 160(r1)
	.loc	2 570 32 is_stmt 1              ; ./scalar_impl.h:570:32
	mov	160(r1), r10
.Ltmp617:
	.loc	2 577 38                        ; ./scalar_impl.h:577:38
	mov	40(r13), r12
.Ltmp618:
	.loc	2 37 39                         ; ./scalar_impl.h:37:39
	mov	r12, r15
	sub	r10, r15
	mov	r15, 54(r1)                     ; 2-byte Folded Spill
	cmp	r12, r15
	mov	r2, r11
.Ltmp619:
	.loc	2 570 22                        ; ./scalar_impl.h:570:22
	mov	r10, r15
	swpb	r15
	.loc	2 570 21 is_stmt 0              ; ./scalar_impl.h:570:21
	mov	r15, r12
.Ltmp620:
	mov.b	r12, r12
	clrc
	rrc	r12
	tst	r10
	mov	r2, r9
	rra	r9
.Ltmp621:
	.loc	2 37 39 is_stmt 1               ; ./scalar_impl.h:37:39
	mov	#1, r6
.Ltmp622:
	bic	r11, r6
.Ltmp623:
	.loc	2 570 21                        ; ./scalar_impl.h:570:21
	mov	#1, r11
	bic	r9, r11
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
.Ltmp624:
	.loc	2 577 38                        ; ./scalar_impl.h:577:38
	mov	42(r13), r8
.Ltmp625:
	.loc	2 570 21                        ; ./scalar_impl.h:570:21
	mov	r12, r7
	sub	r11, r7
.Ltmp626:
	.loc	2 37 39                         ; ./scalar_impl.h:37:39
	mov	r8, r5
.Ltmp627:
	add	r7, r5
	add	r6, r5
	cmp	r8, r5
	mov	r2, r9
	mov	r5, 50(r1)                      ; 2-byte Folded Spill
	cmp	r8, r5
	jeq	.LBB1_2
.Ltmp628:
; %bb.1:
	.loc	2 0 39 is_stmt 0                ; ./scalar_impl.h:0:39
	mov	#1, r6
	bic	r9, r6
.Ltmp629:
.LBB1_2:
	mov	r6, 56(r1)                      ; 2-byte Folded Spill
	.loc	2 577 38 is_stmt 1              ; ./scalar_impl.h:577:38
	mov	56(r13), r9
.Ltmp630:
	.loc	2 37 39                         ; ./scalar_impl.h:37:39
	mov	r9, r8
.Ltmp631:
	sub	r10, r8
	mov	r8, 42(r1)                      ; 2-byte Folded Spill
	cmp	r9, r8
	mov	#1, r6
	bic	r2, r6
.Ltmp632:
	.loc	2 577 38                        ; ./scalar_impl.h:577:38
	mov	58(r13), r8
.Ltmp633:
	.loc	2 37 39                         ; ./scalar_impl.h:37:39
	mov	r8, r5
	add	r7, r5
	add	r6, r5
	cmp	r8, r5
	mov	r2, r9
.Ltmp634:
	.loc	2 0 39 is_stmt 0                ; ./scalar_impl.h:0:39
	mov	r5, 44(r1)                      ; 2-byte Folded Spill
	.loc	2 37 39                         ; ./scalar_impl.h:37:39
	cmp	r8, r5
	jeq	.LBB1_4
.Ltmp635:
; %bb.3:
	.loc	2 0 39                          ; ./scalar_impl.h:0:39
	mov	#1, r6
	bic	r9, r6
.Ltmp636:
.LBB1_4:
	mov	r6, 52(r1)                      ; 2-byte Folded Spill
	.loc	2 570 21 is_stmt 1              ; ./scalar_impl.h:570:21
	clr	r9
	sub	r10, r9
.Ltmp637:
	.loc	2 0 21 is_stmt 0                ; ./scalar_impl.h:0:21
	mov	r9, 84(r1)                      ; 2-byte Folded Spill
.Ltmp638:
	.loc	2 576 37 is_stmt 1              ; ./scalar_impl.h:576:37
	and	#511, r9
.Ltmp639:
	.loc	2 577 38                        ; ./scalar_impl.h:577:38
	mov	64(r13), r8
.Ltmp640:
	.loc	2 37 39                         ; ./scalar_impl.h:37:39
	add	r8, r9
.Ltmp641:
	cmp	r8, r9
	mov	#1, r4
	bic	r2, r4
.Ltmp642:
	.loc	2 577 38                        ; ./scalar_impl.h:577:38
	mov	66(r13), r5
.Ltmp643:
	.loc	2 37 39                         ; ./scalar_impl.h:37:39
	mov	r5, r6
.Ltmp644:
	add	r4, r6
	mov	r6, 46(r1)                      ; 2-byte Folded Spill
	cmp	r5, r6
	mov	r2, r6
	mov	r9, 48(r1)                      ; 2-byte Folded Spill
	cmp	r8, r9
	jhs	.LBB1_6
.Ltmp645:
; %bb.5:
	.loc	2 0 39 is_stmt 0                ; ./scalar_impl.h:0:39
	mov	#1, r4
	bic	r6, r4
.Ltmp646:
.LBB1_6:
	.loc	2 37 44                         ; ./scalar_impl.h:37:44
	mov	84(r1), r9                      ; 2-byte Folded Reload
	and	#25609, r9
	mov	68(r1), r8                      ; 2-byte Folded Reload
.Ltmp647:
	.loc	2 37 61                         ; ./scalar_impl.h:37:61
	add	r9, r8
.Ltmp648:
	.loc	2 0 61                          ; ./scalar_impl.h:0:61
	mov	r8, 68(r1)                      ; 2-byte Folded Spill
.Ltmp649:
	.loc	2 37 61                         ; ./scalar_impl.h:37:61
	cmp	r9, r8
	mov	#1, r9
	bic	r2, r9
	.loc	2 37 44                         ; ./scalar_impl.h:37:44
	mov	r7, r8
	and	#-28360, r8
	mov	82(r1), r6                      ; 2-byte Folded Reload
	.loc	2 37 61                         ; ./scalar_impl.h:37:61
	add	r8, r6
	mov	r9, 80(r1)                      ; 2-byte Folded Spill
	add	r9, r6
.Ltmp650:
	cmp	r8, r6
	mov	r2, r9
	mov	r6, 82(r1)                      ; 2-byte Folded Spill
.Ltmp651:
	cmp	r8, r6
	jeq	.LBB1_8
.Ltmp652:
; %bb.7:
	.loc	2 0 61                          ; ./scalar_impl.h:0:61
	mov	#1, r8
	bic	r9, r8
	mov	r8, 80(r1)                      ; 2-byte Folded Spill
.Ltmp653:
.LBB1_8:
	.loc	2 577 38 is_stmt 1              ; ./scalar_impl.h:577:38
	mov	48(r13), r9
.Ltmp654:
	.loc	2 37 39                         ; ./scalar_impl.h:37:39
	mov	r9, r8
	sub	r10, r8
	mov	r8, 36(r1)                      ; 2-byte Folded Spill
	cmp	r9, r8
	mov	#1, r8
	bic	r2, r8
.Ltmp655:
	.loc	2 577 38                        ; ./scalar_impl.h:577:38
	mov	50(r13), r9
.Ltmp656:
	.loc	2 37 39                         ; ./scalar_impl.h:37:39
	mov	r9, r6
	add	r7, r6
	add	r8, r6
	cmp	r9, r6
	mov	r2, r10
	mov	r6, 38(r1)                      ; 2-byte Folded Spill
	cmp	r9, r6
	jeq	.LBB1_10
.Ltmp657:
; %bb.9:
	.loc	2 0 39 is_stmt 0                ; ./scalar_impl.h:0:39
	mov	#1, r8
	bic	r10, r8
.Ltmp658:
.LBB1_10:
	mov	r4, 60(r1)                      ; 2-byte Folded Spill
	.loc	2 570 22 is_stmt 1              ; ./scalar_impl.h:570:22
	sxt	r15
	rra	r15
	rra	r15
	rra	r15
	rra	r15
	rra	r15
	rra	r15
	rra	r15
	.loc	2 570 21 is_stmt 0              ; ./scalar_impl.h:570:21
	tst	r15
	mov	r2, r9
	rra	r9
	mov	#1, r10
	bic	r9, r10
	tst	r15
	jeq	.LBB1_12
.Ltmp659:
; %bb.11:
	.loc	2 0 21                          ; ./scalar_impl.h:0:21
	mov	r10, r11
.Ltmp660:
.LBB1_12:
	.loc	2 570 21                        ; ./scalar_impl.h:570:21
	mov	r12, r5
	sub	r11, r5
.Ltmp661:
	.loc	2 38 34 is_stmt 1               ; ./scalar_impl.h:38:34
	mov	r5, r15
	and	#-18658, r15
	mov	78(r1), r9                      ; 2-byte Folded Reload
	.loc	2 38 29 is_stmt 0               ; ./scalar_impl.h:38:29
	add	r15, r9
	cmp	r15, r9
	mov	r2, r15
.Ltmp662:
	.loc	2 570 21 is_stmt 1              ; ./scalar_impl.h:570:21
	cmp	r11, r12
	mov	r2, r11
	sub	r10, r12
	mov	#1, r10
	bic	r11, r10
	sub	r10, r12
.Ltmp663:
	.loc	2 38 29                         ; ./scalar_impl.h:38:29
	mov	#1, r10
.Ltmp664:
	bic	r15, r10
	.loc	2 38 34 is_stmt 0               ; ./scalar_impl.h:38:34
	mov	r12, r11
	and	#-17553, r11
	.loc	2 38 29                         ; ./scalar_impl.h:38:29
	add	r11, r14
	add	r10, r14
	cmp	r11, r14
	mov	r2, r15
	cmp	r11, r14
	jeq	.LBB1_14
.Ltmp665:
; %bb.13:
	.loc	2 0 29                          ; ./scalar_impl.h:0:29
	mov	#1, r10
	bic	r15, r10
.Ltmp666:
.LBB1_14:
	mov	r10, 78(r1)                     ; 2-byte Folded Spill
	mov	r7, 86(r1)                      ; 2-byte Folded Spill
.Ltmp667:
	mov	80(r1), r10                     ; 2-byte Folded Reload
	.loc	2 38 41                         ; ./scalar_impl.h:38:41
	add	r9, r10
.Ltmp668:
	cmp	r9, r10
	mov	#1, r15
	bic	r2, r15
	mov	r14, r11
	add	r15, r11
.Ltmp669:
	.loc	2 0 41                          ; ./scalar_impl.h:0:41
	mov	r11, 76(r1)                     ; 2-byte Folded Spill
.Ltmp670:
	.loc	2 38 41                         ; ./scalar_impl.h:38:41
	cmp	r14, r11
	mov	r2, r14
	mov	r10, 80(r1)                     ; 2-byte Folded Spill
.Ltmp671:
	cmp	r9, r10
	jhs	.LBB1_16
.Ltmp672:
; %bb.15:
	.loc	2 0 41                          ; ./scalar_impl.h:0:41
	mov	#1, r15
	bic	r14, r15
.Ltmp673:
.LBB1_16:
	mov	r8, 40(r1)                      ; 2-byte Folded Spill
	.loc	2 577 38 is_stmt 1              ; ./scalar_impl.h:577:38
	mov	12(r13), r14
.Ltmp674:
	.loc	2 38 34                         ; ./scalar_impl.h:38:34
	mov	r5, r11
	and	#-13896, r11
	.loc	2 38 29 is_stmt 0               ; ./scalar_impl.h:38:29
	add	r14, r11
	mov	r11, 72(r1)                     ; 2-byte Folded Spill
	cmp	r14, r11
	mov	#1, r10
	bic	r2, r10
.Ltmp675:
	.loc	2 577 38 is_stmt 1              ; ./scalar_impl.h:577:38
	mov	14(r13), r11
.Ltmp676:
	.loc	2 38 34                         ; ./scalar_impl.h:38:34
	mov	r12, r7
	and	#15285, r7
	.loc	2 38 29 is_stmt 0               ; ./scalar_impl.h:38:29
	add	r11, r7
	add	r10, r7
	cmp	r11, r7
	mov	r2, r14
.Ltmp677:
	cmp	r11, r7
	jeq	.LBB1_18
.Ltmp678:
; %bb.17:
	.loc	2 0 29                          ; ./scalar_impl.h:0:29
	mov	#1, r10
	bic	r14, r10
.Ltmp679:
.LBB1_18:
	mov	r10, 70(r1)                     ; 2-byte Folded Spill
	.loc	2 577 38 is_stmt 1              ; ./scalar_impl.h:577:38
	mov	20(r13), r14
.Ltmp680:
	.loc	2 38 34                         ; ./scalar_impl.h:38:34
	mov	r5, r11
.Ltmp681:
	and	#328, r11
	.loc	2 38 29 is_stmt 0               ; ./scalar_impl.h:38:29
	add	r14, r11
	mov	r11, 66(r1)                     ; 2-byte Folded Spill
	cmp	r14, r11
	mov	#1, r10
	bic	r2, r10
.Ltmp682:
	.loc	2 577 38 is_stmt 1              ; ./scalar_impl.h:577:38
	mov	22(r13), r11
.Ltmp683:
	.loc	2 38 34                         ; ./scalar_impl.h:38:34
	mov	r12, r8
	and	#32716, r8
	.loc	2 38 29 is_stmt 0               ; ./scalar_impl.h:38:29
	add	r11, r8
	add	r10, r8
	cmp	r11, r8
	mov	r2, r14
.Ltmp684:
	cmp	r11, r8
	jeq	.LBB1_20
.Ltmp685:
; %bb.19:
	.loc	2 0 29                          ; ./scalar_impl.h:0:29
	mov	#1, r10
	bic	r14, r10
.Ltmp686:
.LBB1_20:
	mov	r10, 58(r1)                     ; 2-byte Folded Spill
	.loc	2 37 44 is_stmt 1               ; ./scalar_impl.h:37:44
	mov	84(r1), r11                     ; 2-byte Folded Reload
.Ltmp687:
	and	#-27029, r11
.Ltmp688:
	.loc	2 577 38                        ; ./scalar_impl.h:577:38
	mov	24(r13), r14
.Ltmp689:
	.loc	2 37 39                         ; ./scalar_impl.h:37:39
	add	r14, r11
	mov	r11, 26(r1)                     ; 2-byte Folded Spill
	cmp	r14, r11
	mov	#1, r9
	bic	r2, r9
.Ltmp690:
	.loc	2 577 38                        ; ./scalar_impl.h:577:38
	mov	26(r13), r10
.Ltmp691:
	.loc	2 37 44                         ; ./scalar_impl.h:37:44
	mov	86(r1), r11                     ; 2-byte Folded Reload
	and	#-16593, r11
	.loc	2 37 39 is_stmt 0               ; ./scalar_impl.h:37:39
	add	r10, r11
	add	r9, r11
	cmp	r10, r11
	mov	r2, r14
.Ltmp692:
	cmp	r10, r11
	jeq	.LBB1_22
.Ltmp693:
; %bb.21:
	.loc	2 0 39                          ; ./scalar_impl.h:0:39
	mov	#1, r9
	bic	r14, r9
.Ltmp694:
.LBB1_22:
	mov	r9, 30(r1)                      ; 2-byte Folded Spill
	.loc	2 577 38 is_stmt 1              ; ./scalar_impl.h:577:38
	mov	28(r13), r14
.Ltmp695:
	.loc	2 38 34                         ; ./scalar_impl.h:38:34
	mov	r5, r10
.Ltmp696:
	and	#-30845, r10
	.loc	2 38 29 is_stmt 0               ; ./scalar_impl.h:38:29
	add	r14, r10
	mov	r10, 22(r1)                     ; 2-byte Folded Spill
	cmp	r14, r10
	mov	#1, r6
	bic	r2, r6
.Ltmp697:
	.loc	2 577 38 is_stmt 1              ; ./scalar_impl.h:577:38
	mov	30(r13), r9
.Ltmp698:
	.loc	2 38 34                         ; ./scalar_impl.h:38:34
	mov	r12, r14
.Ltmp699:
	and	#20870, r14
	.loc	2 38 29 is_stmt 0               ; ./scalar_impl.h:38:29
	add	r9, r14
	add	r6, r14
	cmp	r9, r14
	mov	r2, r10
	cmp	r9, r14
	jeq	.LBB1_24
.Ltmp700:
; %bb.23:
	.loc	2 0 29                          ; ./scalar_impl.h:0:29
	mov	#1, r6
	bic	r10, r6
.Ltmp701:
.LBB1_24:
	mov	r6, 0(r1)                       ; 2-byte Folded Spill
	.loc	2 577 38 is_stmt 1              ; ./scalar_impl.h:577:38
	mov	36(r13), r10
.Ltmp702:
	.loc	2 38 29                         ; ./scalar_impl.h:38:29
	mov	r10, r9
.Ltmp703:
	add	r5, r9
	mov	r9, 2(r1)                       ; 2-byte Folded Spill
	cmp	r10, r9
	mov	#1, r9
	bic	r2, r9
.Ltmp704:
	.loc	2 577 38                        ; ./scalar_impl.h:577:38
	mov	38(r13), r6
.Ltmp705:
	.loc	2 38 29                         ; ./scalar_impl.h:38:29
	mov	r6, r4
	add	r12, r4
	add	r9, r4
	cmp	r6, r4
	mov	r2, r10
.Ltmp706:
	.loc	2 0 29 is_stmt 0                ; ./scalar_impl.h:0:29
	mov	r4, 32(r1)                      ; 2-byte Folded Spill
	.loc	2 38 29                         ; ./scalar_impl.h:38:29
	cmp	r6, r4
	jeq	.LBB1_26
.Ltmp707:
; %bb.25:
	.loc	2 0 29                          ; ./scalar_impl.h:0:29
	mov	#1, r9
	bic	r10, r9
.Ltmp708:
.LBB1_26:
	mov	r9, 34(r1)                      ; 2-byte Folded Spill
	.loc	2 577 38 is_stmt 1              ; ./scalar_impl.h:577:38
	mov	44(r13), r10
.Ltmp709:
	.loc	2 38 29                         ; ./scalar_impl.h:38:29
	mov	r10, r9
	add	r5, r9
	mov	r9, 4(r1)                       ; 2-byte Folded Spill
	cmp	r10, r9
	mov	#1, r9
	bic	r2, r9
.Ltmp710:
	.loc	2 577 38                        ; ./scalar_impl.h:577:38
	mov	46(r13), r4
.Ltmp711:
	.loc	2 38 29                         ; ./scalar_impl.h:38:29
	mov	r4, r6
	add	r12, r6
	add	r9, r6
	cmp	r4, r6
	mov	r2, r10
.Ltmp712:
	.loc	2 0 29 is_stmt 0                ; ./scalar_impl.h:0:29
	mov	r6, 6(r1)                       ; 2-byte Folded Spill
	.loc	2 38 29                         ; ./scalar_impl.h:38:29
	cmp	r4, r6
	jeq	.LBB1_28
.Ltmp713:
; %bb.27:
	.loc	2 0 29                          ; ./scalar_impl.h:0:29
	mov	#1, r9
	bic	r10, r9
.Ltmp714:
.LBB1_28:
	mov	r9, 8(r1)                       ; 2-byte Folded Spill
	.loc	2 577 38 is_stmt 1              ; ./scalar_impl.h:577:38
	mov	52(r13), r10
.Ltmp715:
	.loc	2 38 29                         ; ./scalar_impl.h:38:29
	mov	r10, r9
	add	r5, r9
	mov	r9, 10(r1)                      ; 2-byte Folded Spill
	cmp	r10, r9
	mov	#1, r10
.Ltmp716:
	bic	r2, r10
.Ltmp717:
	.loc	2 577 38                        ; ./scalar_impl.h:577:38
	mov	54(r13), r9
.Ltmp718:
	.loc	2 38 29                         ; ./scalar_impl.h:38:29
	mov	r9, r6
	add	r12, r6
	mov	r10, 64(r1)                     ; 2-byte Folded Spill
	add	r10, r6
	cmp	r9, r6
	mov	r2, r10
	mov	r6, 12(r1)                      ; 2-byte Folded Spill
	cmp	r9, r6
	jeq	.LBB1_30
.Ltmp719:
; %bb.29:
	.loc	2 0 29 is_stmt 0                ; ./scalar_impl.h:0:29
	mov	#1, r6
	bic	r10, r6
	mov	r6, 64(r1)                      ; 2-byte Folded Spill
.Ltmp720:
.LBB1_30:
	.loc	2 577 38 is_stmt 1              ; ./scalar_impl.h:577:38
	mov	60(r13), r10
.Ltmp721:
	.loc	2 38 29                         ; ./scalar_impl.h:38:29
	add	r10, r5
.Ltmp722:
	.loc	2 0 29 is_stmt 0                ; ./scalar_impl.h:0:29
	mov	r5, 28(r1)                      ; 2-byte Folded Spill
	.loc	2 38 29                         ; ./scalar_impl.h:38:29
	cmp	r10, r5
	mov	#1, r5
	bic	r2, r5
.Ltmp723:
	.loc	2 577 38 is_stmt 1              ; ./scalar_impl.h:577:38
	mov	62(r13), r6
.Ltmp724:
	.loc	2 38 29                         ; ./scalar_impl.h:38:29
	add	r6, r12
.Ltmp725:
	add	r5, r12
	cmp	r6, r12
	mov	r2, r10
.Ltmp726:
	cmp	r6, r12
	mov	34(r1), r9                      ; 2-byte Folded Reload
	jeq	.LBB1_32
.Ltmp727:
; %bb.31:
	.loc	2 0 29 is_stmt 0                ; ./scalar_impl.h:0:29
	mov	#1, r5
	bic	r10, r5
.Ltmp728:
.LBB1_32:
	mov	r5, 14(r1)                      ; 2-byte Folded Spill
	mov	78(r1), r10                     ; 2-byte Folded Reload
	.loc	2 38 41                         ; ./scalar_impl.h:38:41
	add	r10, r15
.Ltmp729:
	cmp	r10, r15
	mov	r2, r6
.Ltmp730:
	.loc	2 37 39 is_stmt 1               ; ./scalar_impl.h:37:39
	mov	r15, r4
	add	8(r13), r4
	cmp	r15, r4
	mov	#1, r15
.Ltmp731:
	bic	r2, r15
	.loc	2 38 41                         ; ./scalar_impl.h:38:41
	mov	#1, r10
	bic	r6, r10
.Ltmp732:
	.loc	2 37 39                         ; ./scalar_impl.h:37:39
	mov	r10, r5
	mov	r13, 78(r1)                     ; 2-byte Folded Spill
.Ltmp733:
	add	10(r13), r5
	add	r15, r5
	cmp	r10, r5
	mov	r2, r6
	cmp	r10, r5
	jeq	.LBB1_34
.Ltmp734:
; %bb.33:
	.loc	2 0 39 is_stmt 0                ; ./scalar_impl.h:0:39
	mov	#1, r15
	bic	r6, r15
.Ltmp735:
.LBB1_34:
	.loc	2 37 44                         ; ./scalar_impl.h:37:44
	mov	84(r1), r13                     ; 2-byte Folded Reload
.Ltmp736:
	and	#18350, r13
	.loc	2 37 61                         ; ./scalar_impl.h:37:61
	add	r4, r13
	mov	r13, 18(r1)                     ; 2-byte Folded Spill
	cmp	r4, r13
	mov	#1, r10
.Ltmp737:
	bic	r2, r10
	.loc	2 37 44                         ; ./scalar_impl.h:37:44
	mov	86(r1), r13                     ; 2-byte Folded Reload
	and	#-30308, r13
	.loc	2 37 61                         ; ./scalar_impl.h:37:61
	add	r5, r13
	add	r10, r13
	cmp	r5, r13
	mov	r2, r6
	mov	r13, 74(r1)                     ; 2-byte Folded Spill
	cmp	r5, r13
	jeq	.LBB1_36
.Ltmp738:
; %bb.35:
	.loc	2 0 61                          ; ./scalar_impl.h:0:61
	mov	#1, r10
	bic	r6, r10
.Ltmp739:
.LBB1_36:
	.loc	2 37 61                         ; ./scalar_impl.h:37:61
	add	r15, r10
	cmp	r15, r10
	mov	r2, r15
	mov	72(r1), r13                     ; 2-byte Folded Reload
	.loc	2 38 41 is_stmt 1               ; ./scalar_impl.h:38:41
	add	r13, r10
.Ltmp740:
	.loc	2 0 41 is_stmt 0                ; ./scalar_impl.h:0:41
	mov	r10, 20(r1)                     ; 2-byte Folded Spill
.Ltmp741:
	.loc	2 38 41                         ; ./scalar_impl.h:38:41
	cmp	r13, r10
	mov	#1, r13
	bic	r2, r13
	.loc	2 37 61 is_stmt 1               ; ./scalar_impl.h:37:61
	mov	#1, r10
	bic	r15, r10
	.loc	2 38 41                         ; ./scalar_impl.h:38:41
	add	r7, r10
	add	r13, r10
.Ltmp742:
	cmp	r7, r10
	mov	r2, r15
	mov	r10, 72(r1)                     ; 2-byte Folded Spill
.Ltmp743:
	cmp	r7, r10
	jeq	.LBB1_38
.Ltmp744:
; %bb.37:
	.loc	2 0 41 is_stmt 0                ; ./scalar_impl.h:0:41
	mov	#1, r13
	bic	r15, r13
.Ltmp745:
.LBB1_38:
	mov	70(r1), r15                     ; 2-byte Folded Reload
	.loc	2 38 41                         ; ./scalar_impl.h:38:41
	add	r15, r13
.Ltmp746:
	cmp	r15, r13
	mov	r2, r15
	.loc	2 37 39 is_stmt 1               ; ./scalar_impl.h:37:39
	mov	r13, r5
	mov	78(r1), r10                     ; 2-byte Folded Reload
	add	16(r10), r5
	cmp	r13, r5
	mov	#1, r13
.Ltmp747:
	bic	r2, r13
	.loc	2 38 41                         ; ./scalar_impl.h:38:41
	mov	#1, r7
	bic	r15, r7
.Ltmp748:
	.loc	2 37 39                         ; ./scalar_impl.h:37:39
	mov	r7, r15
	add	18(r10), r15
	add	r13, r15
	cmp	r7, r15
	mov	r2, r10
	cmp	r7, r15
	jeq	.LBB1_40
.Ltmp749:
; %bb.39:
	.loc	2 0 39 is_stmt 0                ; ./scalar_impl.h:0:39
	mov	#1, r13
	bic	r10, r13
.Ltmp750:
.LBB1_40:
	.loc	2 37 44                         ; ./scalar_impl.h:37:44
	mov	84(r1), r10                     ; 2-byte Folded Reload
	and	#-23088, r10
	.loc	2 37 61                         ; ./scalar_impl.h:37:61
	add	r5, r10
	mov	r10, 16(r1)                     ; 2-byte Folded Spill
	cmp	r5, r10
	mov	#1, r7
.Ltmp751:
	bic	r2, r7
	mov	86(r1), r6                      ; 2-byte Folded Reload
	.loc	2 37 44                         ; ./scalar_impl.h:37:44
	and	#-2295, r6
	.loc	2 37 61                         ; ./scalar_impl.h:37:61
	add	r15, r6
	add	r7, r6
	cmp	r15, r6
	mov	r2, r10
	mov	r6, 70(r1)                      ; 2-byte Folded Spill
	cmp	r15, r6
	jeq	.LBB1_42
.Ltmp752:
; %bb.41:
	.loc	2 0 61                          ; ./scalar_impl.h:0:61
	mov	#1, r7
	bic	r10, r7
.Ltmp753:
.LBB1_42:
	.loc	2 37 61                         ; ./scalar_impl.h:37:61
	add	r13, r7
	cmp	r13, r7
	mov	r2, r13
	mov	66(r1), r15                     ; 2-byte Folded Reload
	.loc	2 38 41 is_stmt 1               ; ./scalar_impl.h:38:41
	add	r15, r7
.Ltmp754:
	cmp	r15, r7
	mov	#1, r10
	bic	r2, r10
	.loc	2 37 61                         ; ./scalar_impl.h:37:61
	mov	#1, r15
	bic	r13, r15
	.loc	2 38 41                         ; ./scalar_impl.h:38:41
	add	r8, r15
	add	r10, r15
.Ltmp755:
	cmp	r8, r15
	mov	r2, r13
	mov	r15, 66(r1)                     ; 2-byte Folded Spill
.Ltmp756:
	cmp	r8, r15
	mov	0(r1), r6                       ; 2-byte Folded Reload
	jeq	.LBB1_44
.Ltmp757:
; %bb.43:
	.loc	2 0 41 is_stmt 0                ; ./scalar_impl.h:0:41
	mov	#1, r10
	bic	r13, r10
.Ltmp758:
.LBB1_44:
	mov	58(r1), r13                     ; 2-byte Folded Reload
	.loc	2 38 41                         ; ./scalar_impl.h:38:41
	add	r13, r10
.Ltmp759:
	cmp	r13, r10
	mov	r2, r13
	mov	26(r1), r15                     ; 2-byte Folded Reload
	.loc	2 37 61 is_stmt 1               ; ./scalar_impl.h:37:61
	add	r15, r10
.Ltmp760:
	.loc	2 0 61 is_stmt 0                ; ./scalar_impl.h:0:61
	mov	r10, 24(r1)                     ; 2-byte Folded Spill
.Ltmp761:
	.loc	2 37 61                         ; ./scalar_impl.h:37:61
	cmp	r15, r10
	mov	#1, r10
	bic	r2, r10
	.loc	2 38 41 is_stmt 1               ; ./scalar_impl.h:38:41
	mov	#1, r8
	bic	r13, r8
.Ltmp762:
	.loc	2 37 61                         ; ./scalar_impl.h:37:61
	add	r11, r8
.Ltmp763:
	add	r10, r8
.Ltmp764:
	cmp	r11, r8
	mov	r2, r13
	cmp	r11, r8
	jeq	.LBB1_46
.Ltmp765:
; %bb.45:
	.loc	2 0 61 is_stmt 0                ; ./scalar_impl.h:0:61
	mov	#1, r10
	bic	r13, r10
.Ltmp766:
.LBB1_46:
	mov	30(r1), r13                     ; 2-byte Folded Reload
	.loc	2 37 61                         ; ./scalar_impl.h:37:61
	add	r13, r10
.Ltmp767:
	cmp	r13, r10
	mov	r2, r15
	mov	22(r1), r13                     ; 2-byte Folded Reload
	.loc	2 38 41 is_stmt 1               ; ./scalar_impl.h:38:41
	add	r13, r10
.Ltmp768:
	.loc	2 0 41 is_stmt 0                ; ./scalar_impl.h:0:41
	mov	r10, 26(r1)                     ; 2-byte Folded Spill
.Ltmp769:
	.loc	2 38 41                         ; ./scalar_impl.h:38:41
	cmp	r13, r10
	mov	#1, r13
	bic	r2, r13
	.loc	2 37 61 is_stmt 1               ; ./scalar_impl.h:37:61
	mov	#1, r11
	bic	r15, r11
.Ltmp770:
	.loc	2 38 41                         ; ./scalar_impl.h:38:41
	add	r14, r11
.Ltmp771:
	add	r13, r11
.Ltmp772:
	cmp	r14, r11
	mov	r2, r15
	mov	r11, 58(r1)                     ; 2-byte Folded Spill
.Ltmp773:
	cmp	r14, r11
	jeq	.LBB1_48
.Ltmp774:
; %bb.47:
	.loc	2 0 41 is_stmt 0                ; ./scalar_impl.h:0:41
	mov	#1, r13
	bic	r15, r13
.Ltmp775:
.LBB1_48:
	mov	r7, 22(r1)                      ; 2-byte Folded Spill
	.loc	2 38 41                         ; ./scalar_impl.h:38:41
	add	r6, r13
.Ltmp776:
	cmp	r6, r13
	mov	r2, r14
	.loc	2 37 39 is_stmt 1               ; ./scalar_impl.h:37:39
	mov	r13, r10
	mov	78(r1), r15                     ; 2-byte Folded Reload
	add	32(r15), r10
	cmp	r13, r10
	mov	#1, r13
.Ltmp777:
	bic	r2, r13
	.loc	2 38 41                         ; ./scalar_impl.h:38:41
	mov	#1, r11
	bic	r14, r11
.Ltmp778:
	.loc	2 37 39                         ; ./scalar_impl.h:37:39
	mov	r11, r14
	add	34(r15), r14
	add	r13, r14
	cmp	r11, r14
	mov	r2, r15
	cmp	r11, r14
	jeq	.LBB1_50
.Ltmp779:
; %bb.49:
	.loc	2 0 39 is_stmt 0                ; ./scalar_impl.h:0:39
	mov	#1, r13
	bic	r15, r13
.Ltmp780:
.LBB1_50:
	mov	84(r1), r15                     ; 2-byte Folded Reload
	.loc	2 37 44                         ; ./scalar_impl.h:37:44
	and	#-6, r15
	.loc	2 37 61                         ; ./scalar_impl.h:37:61
	add	r10, r15
	mov	r15, 84(r1)                     ; 2-byte Folded Spill
	cmp	r10, r15
	mov	#1, r11
.Ltmp781:
	bic	r2, r11
	mov	86(r1), r7                      ; 2-byte Folded Reload
	add	r14, r7
	add	r11, r7
	cmp	r14, r7
	mov	r2, r15
	mov	r7, 86(r1)                      ; 2-byte Folded Spill
.Ltmp782:
	cmp	r14, r7
	jeq	.LBB1_52
.Ltmp783:
; %bb.51:
	.loc	2 0 61                          ; ./scalar_impl.h:0:61
	mov	#1, r11
	bic	r15, r11
.Ltmp784:
.LBB1_52:
	.loc	2 37 61                         ; ./scalar_impl.h:37:61
	add	r13, r11
	cmp	r13, r11
	mov	r2, r13
	mov	2(r1), r14                      ; 2-byte Folded Reload
	.loc	2 38 41 is_stmt 1               ; ./scalar_impl.h:38:41
	add	r14, r11
.Ltmp785:
	.loc	2 0 41 is_stmt 0                ; ./scalar_impl.h:0:41
	mov	r11, 30(r1)                     ; 2-byte Folded Spill
.Ltmp786:
	.loc	2 38 41                         ; ./scalar_impl.h:38:41
	cmp	r14, r11
	mov	#1, r11
	bic	r2, r11
	.loc	2 37 61 is_stmt 1               ; ./scalar_impl.h:37:61
	mov	#1, r15
	bic	r13, r15
	mov	32(r1), r14                     ; 2-byte Folded Reload
	.loc	2 38 41                         ; ./scalar_impl.h:38:41
	add	r14, r15
	add	r11, r15
.Ltmp787:
	cmp	r14, r15
	mov	r2, r13
	cmp	r14, r15
	jeq	.LBB1_54
.Ltmp788:
; %bb.53:
	.loc	2 0 41 is_stmt 0                ; ./scalar_impl.h:0:41
	mov	#1, r11
	bic	r13, r11
.Ltmp789:
.LBB1_54:
	.loc	2 38 41                         ; ./scalar_impl.h:38:41
	add	r9, r11
.Ltmp790:
	cmp	r9, r11
	mov	r2, r13
	mov	54(r1), r14                     ; 2-byte Folded Reload
	.loc	2 37 61 is_stmt 1               ; ./scalar_impl.h:37:61
	add	r14, r11
.Ltmp791:
	.loc	2 0 61 is_stmt 0                ; ./scalar_impl.h:0:61
	mov	r11, 32(r1)                     ; 2-byte Folded Spill
.Ltmp792:
	.loc	2 37 61                         ; ./scalar_impl.h:37:61
	cmp	r14, r11
	mov	#1, r14
	bic	r2, r14
	.loc	2 38 41 is_stmt 1               ; ./scalar_impl.h:38:41
	mov	#1, r9
	bic	r13, r9
.Ltmp793:
	.loc	2 0 41 is_stmt 0                ; ./scalar_impl.h:0:41
	mov	50(r1), r11                     ; 2-byte Folded Reload
	.loc	2 37 61 is_stmt 1               ; ./scalar_impl.h:37:61
	add	r11, r9
.Ltmp794:
	add	r14, r9
.Ltmp795:
	cmp	r11, r9
	mov	r2, r13
	cmp	r11, r9
	jeq	.LBB1_56
.Ltmp796:
; %bb.55:
	.loc	2 0 61 is_stmt 0                ; ./scalar_impl.h:0:61
	mov	#1, r14
	bic	r13, r14
.Ltmp797:
.LBB1_56:
	mov	56(r1), r13                     ; 2-byte Folded Reload
	.loc	2 37 61                         ; ./scalar_impl.h:37:61
	add	r13, r14
.Ltmp798:
	cmp	r13, r14
	mov	r2, r13
	mov	4(r1), r11                      ; 2-byte Folded Reload
	.loc	2 38 41 is_stmt 1               ; ./scalar_impl.h:38:41
	add	r11, r14
.Ltmp799:
	.loc	2 0 41 is_stmt 0                ; ./scalar_impl.h:0:41
	mov	r14, 34(r1)                     ; 2-byte Folded Spill
.Ltmp800:
	.loc	2 38 41                         ; ./scalar_impl.h:38:41
	cmp	r11, r14
	mov	#1, r11
	bic	r2, r11
	.loc	2 37 61 is_stmt 1               ; ./scalar_impl.h:37:61
	mov	#1, r14
	bic	r13, r14
.Ltmp801:
	.loc	2 0 61 is_stmt 0                ; ./scalar_impl.h:0:61
	mov	6(r1), r7                       ; 2-byte Folded Reload
	.loc	2 38 41 is_stmt 1               ; ./scalar_impl.h:38:41
	add	r7, r14
.Ltmp802:
	add	r11, r14
.Ltmp803:
	cmp	r7, r14
	mov	r2, r13
	mov	r14, 56(r1)                     ; 2-byte Folded Spill
.Ltmp804:
	cmp	r7, r14
	jeq	.LBB1_58
.Ltmp805:
; %bb.57:
	.loc	2 0 41 is_stmt 0                ; ./scalar_impl.h:0:41
	mov	#1, r11
	bic	r13, r11
.Ltmp806:
.LBB1_58:
	mov	8(r1), r13                      ; 2-byte Folded Reload
	.loc	2 38 41                         ; ./scalar_impl.h:38:41
	add	r13, r11
.Ltmp807:
	cmp	r13, r11
	mov	r2, r13
	mov	36(r1), r14                     ; 2-byte Folded Reload
	.loc	2 37 61 is_stmt 1               ; ./scalar_impl.h:37:61
	add	r14, r11
.Ltmp808:
	cmp	r14, r11
	mov	#1, r7
	bic	r2, r7
	.loc	2 38 41                         ; ./scalar_impl.h:38:41
	mov	#1, r14
	bic	r13, r14
.Ltmp809:
	.loc	2 0 41 is_stmt 0                ; ./scalar_impl.h:0:41
	mov	38(r1), r6                      ; 2-byte Folded Reload
	.loc	2 37 61 is_stmt 1               ; ./scalar_impl.h:37:61
	add	r6, r14
.Ltmp810:
	add	r7, r14
.Ltmp811:
	cmp	r6, r14
	mov	r2, r13
	mov	r14, 54(r1)                     ; 2-byte Folded Spill
.Ltmp812:
	cmp	r6, r14
	jeq	.LBB1_60
.Ltmp813:
; %bb.59:
	.loc	2 0 61 is_stmt 0                ; ./scalar_impl.h:0:61
	mov	#1, r7
	bic	r13, r7
.Ltmp814:
.LBB1_60:
	mov	r11, 38(r1)                     ; 2-byte Folded Spill
.Ltmp815:
	mov	40(r1), r13                     ; 2-byte Folded Reload
	.loc	2 37 61                         ; ./scalar_impl.h:37:61
	add	r13, r7
.Ltmp816:
	cmp	r13, r7
	mov	r2, r13
	mov	10(r1), r14                     ; 2-byte Folded Reload
	.loc	2 38 41 is_stmt 1               ; ./scalar_impl.h:38:41
	add	r14, r7
.Ltmp817:
	.loc	2 0 41 is_stmt 0                ; ./scalar_impl.h:0:41
	mov	r7, 36(r1)                      ; 2-byte Folded Spill
.Ltmp818:
	.loc	2 38 41                         ; ./scalar_impl.h:38:41
	cmp	r14, r7
	mov	#1, r14
	bic	r2, r14
	.loc	2 37 61 is_stmt 1               ; ./scalar_impl.h:37:61
	mov	#1, r7
	bic	r13, r7
.Ltmp819:
	.loc	2 0 61 is_stmt 0                ; ./scalar_impl.h:0:61
	mov	12(r1), r11                     ; 2-byte Folded Reload
	.loc	2 38 41 is_stmt 1               ; ./scalar_impl.h:38:41
	add	r11, r7
.Ltmp820:
	add	r14, r7
.Ltmp821:
	cmp	r11, r7
	mov	r2, r13
	mov	r7, 40(r1)                      ; 2-byte Folded Spill
.Ltmp822:
	cmp	r11, r7
	jeq	.LBB1_62
.Ltmp823:
; %bb.61:
	.loc	2 0 41 is_stmt 0                ; ./scalar_impl.h:0:41
	mov	#1, r14
	bic	r13, r14
.Ltmp824:
.LBB1_62:
	mov	64(r1), r13                     ; 2-byte Folded Reload
	.loc	2 38 41                         ; ./scalar_impl.h:38:41
	add	r13, r14
.Ltmp825:
	cmp	r13, r14
	mov	r2, r13
	mov	42(r1), r7                      ; 2-byte Folded Reload
	.loc	2 37 61 is_stmt 1               ; ./scalar_impl.h:37:61
	add	r7, r14
.Ltmp826:
	.loc	2 0 61 is_stmt 0                ; ./scalar_impl.h:0:61
	mov	r14, 50(r1)                     ; 2-byte Folded Spill
.Ltmp827:
	.loc	2 37 61                         ; ./scalar_impl.h:37:61
	cmp	r7, r14
	mov	#1, r14
	bic	r2, r14
	.loc	2 38 41 is_stmt 1               ; ./scalar_impl.h:38:41
	mov	#1, r11
	bic	r13, r11
.Ltmp828:
	.loc	2 0 41 is_stmt 0                ; ./scalar_impl.h:0:41
	mov	44(r1), r7                      ; 2-byte Folded Reload
	.loc	2 37 61 is_stmt 1               ; ./scalar_impl.h:37:61
	add	r7, r11
.Ltmp829:
	add	r14, r11
.Ltmp830:
	cmp	r7, r11
	mov	r2, r13
	mov	r11, 42(r1)                     ; 2-byte Folded Spill
.Ltmp831:
	cmp	r7, r11
	jeq	.LBB1_64
.Ltmp832:
; %bb.63:
	.loc	2 0 61 is_stmt 0                ; ./scalar_impl.h:0:61
	mov	#1, r14
	bic	r13, r14
.Ltmp833:
.LBB1_64:
	mov	52(r1), r13                     ; 2-byte Folded Reload
	.loc	2 37 61                         ; ./scalar_impl.h:37:61
	add	r13, r14
.Ltmp834:
	cmp	r13, r14
	mov	r2, r13
	mov	28(r1), r11                     ; 2-byte Folded Reload
	.loc	2 38 41 is_stmt 1               ; ./scalar_impl.h:38:41
	add	r11, r14
.Ltmp835:
	.loc	2 0 41 is_stmt 0                ; ./scalar_impl.h:0:41
	mov	r14, 64(r1)                     ; 2-byte Folded Spill
.Ltmp836:
	.loc	2 38 41                         ; ./scalar_impl.h:38:41
	cmp	r11, r14
	mov	#1, r14
	bic	r2, r14
	.loc	2 37 61 is_stmt 1               ; ./scalar_impl.h:37:61
	mov	#1, r7
	bic	r13, r7
.Ltmp837:
	.loc	2 38 41                         ; ./scalar_impl.h:38:41
	add	r12, r7
.Ltmp838:
	add	r14, r7
.Ltmp839:
	cmp	r12, r7
	mov	r2, r13
	mov	r7, 44(r1)                      ; 2-byte Folded Spill
.Ltmp840:
	cmp	r12, r7
	jeq	.LBB1_66
.Ltmp841:
; %bb.65:
	.loc	2 0 41 is_stmt 0                ; ./scalar_impl.h:0:41
	mov	#1, r14
	bic	r13, r14
.Ltmp842:
.LBB1_66:
	mov	14(r1), r12                     ; 2-byte Folded Reload
	.loc	2 38 41                         ; ./scalar_impl.h:38:41
	add	r12, r14
.Ltmp843:
	cmp	r12, r14
	mov	r2, r13
	mov	48(r1), r12                     ; 2-byte Folded Reload
	.loc	2 37 61 is_stmt 1               ; ./scalar_impl.h:37:61
	add	r12, r14
.Ltmp844:
	.loc	2 0 61 is_stmt 0                ; ./scalar_impl.h:0:61
	mov	r14, 52(r1)                     ; 2-byte Folded Spill
.Ltmp845:
	.loc	2 37 61                         ; ./scalar_impl.h:37:61
	cmp	r12, r14
	mov	#1, r11
	bic	r2, r11
	.loc	2 38 41 is_stmt 1               ; ./scalar_impl.h:38:41
	mov	#1, r12
	bic	r13, r12
.Ltmp846:
	.loc	2 0 41 is_stmt 0                ; ./scalar_impl.h:0:41
	mov	46(r1), r14                     ; 2-byte Folded Reload
	.loc	2 37 61 is_stmt 1               ; ./scalar_impl.h:37:61
	add	r14, r12
.Ltmp847:
	add	r11, r12
.Ltmp848:
	cmp	r14, r12
	mov	r2, r13
	mov	r12, 48(r1)                     ; 2-byte Folded Spill
.Ltmp849:
	cmp	r14, r12
	mov	22(r1), r7                      ; 2-byte Folded Reload
	jeq	.LBB1_68
.Ltmp850:
; %bb.67:
	.loc	2 0 61 is_stmt 0                ; ./scalar_impl.h:0:61
	mov	#1, r11
	bic	r13, r11
.Ltmp851:
.LBB1_68:
	mov	r11, 28(r1)                     ; 2-byte Folded Spill
	mov	80(r1), r14                     ; 2-byte Folded Reload
.Ltmp852:
	.loc	2 582 31 is_stmt 1              ; ./scalar_impl.h:582:31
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
	mov	82(r1), r11                     ; 2-byte Folded Reload
	mov	r11, r12
	rrc	r12
	bis	r13, r12
	mov	r12, 46(r1)                     ; 2-byte Folded Spill
	clrc
	mov	68(r1), r12                     ; 2-byte Folded Reload
	rrc	r12
	mov.b	r11, r11
	swpb	r11
	add	r11, r11
	add	r11, r11
	add	r11, r11
	add	r11, r11
	add	r11, r11
	add	r11, r11
	add	r11, r11
	bis	r12, r11
	mov	r11, 82(r1)                     ; 2-byte Folded Spill
	mov.b	r4, r4
	swpb	r4
	add	r4, r4
	add	r4, r4
	add	r4, r4
	add	r4, r4
	add	r4, r4
	add	r4, r4
	add	r4, r4
	clrc
	mov	76(r1), r13                     ; 2-byte Folded Reload
	mov	r13, r12
	rrc	r12
	bis	r4, r12
	mov	r12, 68(r1)                     ; 2-byte Folded Spill
	mov.b	r13, r13
	swpb	r13
	clrc
	rrc	r14
	add	r13, r13
	add	r13, r13
	add	r13, r13
	add	r13, r13
	add	r13, r13
	add	r13, r13
	add	r13, r13
	bis	r14, r13
.Ltmp853:
	.loc	2 0 31 is_stmt 0                ; ./scalar_impl.h:0:31
	mov	r13, 76(r1)                     ; 2-byte Folded Spill
	mov	20(r1), r11                     ; 2-byte Folded Reload
	.loc	2 582 31                        ; ./scalar_impl.h:582:31
	mov	r11, r13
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
	mov	74(r1), r12                     ; 2-byte Folded Reload
	mov	r12, r14
	rrc	r14
	bis	r13, r14
	mov	r14, 80(r1)                     ; 2-byte Folded Spill
	mov.b	r12, r12
	swpb	r12
	add	r12, r12
	clrc
	mov	18(r1), r13                     ; 2-byte Folded Reload
	rrc	r13
	add	r12, r12
	add	r12, r12
	add	r12, r12
	add	r12, r12
	add	r12, r12
	add	r12, r12
	bis	r13, r12
	mov	r12, 74(r1)                     ; 2-byte Folded Spill
	mov.b	r5, r5
	swpb	r5
	add	r5, r5
	add	r5, r5
	add	r5, r5
	add	r5, r5
	add	r5, r5
	add	r5, r5
	add	r5, r5
	clrc
	mov	72(r1), r13                     ; 2-byte Folded Reload
	mov	r13, r12
	rrc	r12
	bis	r5, r12
	mov	r12, 18(r1)                     ; 2-byte Folded Spill
	mov.b	r13, r13
	swpb	r13
	add	r13, r13
	add	r13, r13
	clrc
	rrc	r11
	add	r13, r13
	add	r13, r13
	add	r13, r13
	add	r13, r13
	add	r13, r13
	bis	r11, r13
.Ltmp854:
	.loc	2 0 31                          ; ./scalar_impl.h:0:31
	mov	r13, 72(r1)                     ; 2-byte Folded Spill
	.loc	2 582 31                        ; ./scalar_impl.h:582:31
	mov	r7, r13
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
	mov	70(r1), r14                     ; 2-byte Folded Reload
	mov	r14, r12
	rrc	r12
	bis	r13, r12
	mov	r12, 20(r1)                     ; 2-byte Folded Spill
	mov.b	r14, r14
	swpb	r14
	add	r14, r14
	clrc
	mov	16(r1), r12                     ; 2-byte Folded Reload
	rrc	r12
	add	r14, r14
	add	r14, r14
	add	r14, r14
	add	r14, r14
	add	r14, r14
	add	r14, r14
	bis	r12, r14
	mov	r14, 70(r1)                     ; 2-byte Folded Spill
	mov	24(r1), r14                     ; 2-byte Folded Reload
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
	mov	r7, r12
	mov	66(r1), r7                      ; 2-byte Folded Reload
	mov	r7, r11
	rrc	r11
	bis	r13, r11
	mov	r11, 16(r1)                     ; 2-byte Folded Spill
	mov.b	r7, r7
	swpb	r7
	add	r7, r7
	add	r7, r7
	clrc
	rrc	r12
	add	r7, r7
	add	r7, r7
	add	r7, r7
	add	r7, r7
	add	r7, r7
	bis	r12, r7
.Ltmp855:
	.loc	2 0 31                          ; ./scalar_impl.h:0:31
	mov	r7, 66(r1)                      ; 2-byte Folded Spill
	mov	26(r1), r12                     ; 2-byte Folded Reload
	.loc	2 582 31                        ; ./scalar_impl.h:582:31
	mov	r12, r13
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
	mov	r8, r11
	rrc	r11
	bis	r13, r11
	mov	r11, 22(r1)                     ; 2-byte Folded Spill
	mov.b	r8, r8
	swpb	r8
	add	r8, r8
	add	r8, r8
	clrc
	rrc	r14
	add	r8, r8
	add	r8, r8
	add	r8, r8
	add	r8, r8
	add	r8, r8
	bis	r14, r8
	mov	r8, 14(r1)                      ; 2-byte Folded Spill
	mov.b	r10, r10
	swpb	r10
	add	r10, r10
	add	r10, r10
	add	r10, r10
	add	r10, r10
	add	r10, r10
	add	r10, r10
	add	r10, r10
	clrc
	mov	58(r1), r5                      ; 2-byte Folded Reload
	mov	r5, r13
	rrc	r13
	bis	r10, r13
	mov	r13, 24(r1)                     ; 2-byte Folded Spill
	mov.b	r5, r5
	swpb	r5
	add	r5, r5
	add	r5, r5
	clrc
	rrc	r12
	add	r5, r5
	add	r5, r5
	add	r5, r5
	add	r5, r5
	add	r5, r5
	bis	r12, r5
.Ltmp856:
	.loc	2 0 31                          ; ./scalar_impl.h:0:31
	mov	30(r1), r14                     ; 2-byte Folded Reload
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
	mov	86(r1), r10                     ; 2-byte Folded Reload
	mov	r10, r12
	rrc	r12
	bis	r13, r12
	mov	r12, 58(r1)                     ; 2-byte Folded Spill
	mov.b	r10, r10
	swpb	r10
	add	r10, r10
	clrc
	mov	84(r1), r11                     ; 2-byte Folded Reload
	rrc	r11
	add	r10, r10
	add	r10, r10
	add	r10, r10
	add	r10, r10
	add	r10, r10
	add	r10, r10
	bis	r11, r10
	mov	r10, 86(r1)                     ; 2-byte Folded Spill
	mov	32(r1), r12                     ; 2-byte Folded Reload
	mov	r12, r13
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
	mov	r15, r11
	rrc	r11
	bis	r13, r11
	mov	r11, 84(r1)                     ; 2-byte Folded Spill
	mov.b	r15, r15
	swpb	r15
	add	r15, r15
	add	r15, r15
	clrc
	rrc	r14
	add	r15, r15
	add	r15, r15
	add	r15, r15
	add	r15, r15
	add	r15, r15
	bis	r14, r15
.Ltmp857:
	.loc	2 0 31                          ; ./scalar_impl.h:0:31
	mov	r15, 26(r1)                     ; 2-byte Folded Spill
	mov	34(r1), r14                     ; 2-byte Folded Reload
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
	mov	r9, r11
	rrc	r11
	bis	r13, r11
	mov	r11, 30(r1)                     ; 2-byte Folded Spill
	mov.b	r9, r9
	swpb	r9
	add	r9, r9
	add	r9, r9
	clrc
	rrc	r12
	add	r9, r9
	add	r9, r9
	add	r9, r9
	add	r9, r9
	add	r9, r9
	bis	r12, r9
	mov	r9, 12(r1)                      ; 2-byte Folded Spill
	mov	38(r1), r12                     ; 2-byte Folded Reload
	mov	r12, r13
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
	mov	56(r1), r6                      ; 2-byte Folded Reload
	mov	r6, r11
	rrc	r11
	bis	r13, r11
	mov	r11, 32(r1)                     ; 2-byte Folded Spill
	mov.b	r6, r6
	swpb	r6
	add	r6, r6
	add	r6, r6
	clrc
	rrc	r14
	add	r6, r6
	add	r6, r6
	add	r6, r6
	add	r6, r6
	add	r6, r6
	bis	r14, r6
.Ltmp858:
	.loc	2 0 31                          ; ./scalar_impl.h:0:31
	mov	36(r1), r14                     ; 2-byte Folded Reload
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
	mov	54(r1), r10                     ; 2-byte Folded Reload
	mov	r10, r11
	rrc	r11
	bis	r13, r11
	mov	r11, 56(r1)                     ; 2-byte Folded Spill
	mov.b	r10, r10
	swpb	r10
	add	r10, r10
	add	r10, r10
	clrc
	rrc	r12
	add	r10, r10
	add	r10, r10
	add	r10, r10
	add	r10, r10
	add	r10, r10
	bis	r12, r10
	mov	40(r1), r12                     ; 2-byte Folded Reload
	mov	r12, r8
	mov.b	r8, r8
	swpb	r8
	add	r8, r8
	add	r8, r8
	clrc
	rrc	r14
	add	r8, r8
	add	r8, r8
	add	r8, r8
	add	r8, r8
	add	r8, r8
	bis	r14, r8
.Ltmp859:
	.loc	2 0 31                          ; ./scalar_impl.h:0:31
	mov	42(r1), r14                     ; 2-byte Folded Reload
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
	mov	50(r1), r13                     ; 2-byte Folded Reload
	mov	r13, r11
	rrc	r11
	bis	r15, r11
	mov	r11, 54(r1)                     ; 2-byte Folded Spill
	mov.b	r13, r13
	swpb	r13
	clrc
	rrc	r12
	add	r13, r13
	add	r13, r13
	add	r13, r13
	add	r13, r13
	add	r13, r13
	add	r13, r13
	add	r13, r13
	bis	r12, r13
	mov	60(r1), r12                     ; 2-byte Folded Reload
	mov	28(r1), r15                     ; 2-byte Folded Reload
.Ltmp860:
	.loc	2 37 61 is_stmt 1               ; ./scalar_impl.h:37:61
	add	r12, r15
.Ltmp861:
	cmp	r12, r15
	mov	r15, r12
.Ltmp862:
	mov	r2, r7
	mov	64(r1), r9                      ; 2-byte Folded Reload
.Ltmp863:
	.loc	2 582 31                        ; ./scalar_impl.h:582:31
	mov.b	r9, r9
	swpb	r9
	clrc
	rrc	r14
	add	r9, r9
	add	r9, r9
	add	r9, r9
	add	r9, r9
	add	r9, r9
	add	r9, r9
	add	r9, r9
	bis	r14, r9
.Ltmp864:
	.loc	2 39 39                         ; ./scalar_impl.h:39:39
	mov	r12, r14
	mov	78(r1), r11                     ; 2-byte Folded Reload
	add	68(r11), r14
	mov	r14, 60(r1)                     ; 2-byte Folded Spill
	cmp	r12, r14
	mov	r2, r12
.Ltmp865:
	.loc	2 37 61                         ; ./scalar_impl.h:37:61
	mov	#1, r15
	bic	r7, r15
.Ltmp866:
	.loc	2 0 61 is_stmt 0                ; ./scalar_impl.h:0:61
	mov	#1, r7
	.loc	2 39 39 is_stmt 1               ; ./scalar_impl.h:39:39
	bic	r12, r7
	add	70(r11), r15
.Ltmp867:
	.loc	2 0 39 is_stmt 0                ; ./scalar_impl.h:0:39
	mov	52(r1), r4                      ; 2-byte Folded Reload
.Ltmp868:
	.loc	2 582 31 is_stmt 1              ; ./scalar_impl.h:582:31
	mov	r4, r12
	mov.b	r12, r12
	swpb	r12
	add	r12, r12
	add	r12, r12
	add	r12, r12
	add	r12, r12
	add	r12, r12
	add	r12, r12
	add	r12, r12
	clrc
	mov	44(r1), r11                     ; 2-byte Folded Reload
	mov	r11, r14
	rrc	r14
	bis	r12, r14
	mov.b	r11, r11
	swpb	r11
	add	r11, r11
	add	r11, r11
	clrc
	mov	64(r1), r12                     ; 2-byte Folded Reload
	rrc	r12
	add	r11, r11
	add	r11, r11
	add	r11, r11
	add	r11, r11
	add	r11, r11
	bis	r12, r11
.Ltmp869:
	.loc	2 39 39                         ; ./scalar_impl.h:39:39
	add	r7, r15
	mov	62(r1), r7                      ; 2-byte Folded Reload
.Ltmp870:
	.loc	2 582 17                        ; ./scalar_impl.h:582:17
	mov	r14, 62(r7)
	mov	r11, 60(r7)
	mov	r9, 58(r7)
	mov	54(r1), r12                     ; 2-byte Folded Reload
	mov	r12, 56(r7)
	mov	r13, 54(r7)
	mov	r8, 52(r7)
	mov	56(r1), r12                     ; 2-byte Folded Reload
	mov	r12, 50(r7)
	mov	r10, 48(r7)
	mov	32(r1), r12                     ; 2-byte Folded Reload
	mov	r12, 46(r7)
	mov	r6, 44(r7)
	mov	30(r1), r12                     ; 2-byte Folded Reload
	mov	r12, 42(r7)
	mov	12(r1), r12                     ; 2-byte Folded Reload
	mov	r12, 40(r7)
	mov	84(r1), r12                     ; 2-byte Folded Reload
	mov	r12, 38(r7)
	mov	26(r1), r12                     ; 2-byte Folded Reload
	mov	r12, 36(r7)
	mov	58(r1), r12                     ; 2-byte Folded Reload
	mov	r12, 34(r7)
	mov	86(r1), r12                     ; 2-byte Folded Reload
	mov	r12, 32(r7)
	mov	r5, 28(r7)
	mov	22(r1), r12                     ; 2-byte Folded Reload
	mov	r12, 26(r7)
	mov	14(r1), r12                     ; 2-byte Folded Reload
	mov	r12, 24(r7)
	mov	24(r1), r12                     ; 2-byte Folded Reload
	mov	r12, 30(r7)
	mov	66(r1), r12                     ; 2-byte Folded Reload
	mov	r12, 20(r7)
	mov	20(r1), r12                     ; 2-byte Folded Reload
	mov	r12, 18(r7)
	mov	70(r1), r12                     ; 2-byte Folded Reload
	mov	r12, 16(r7)
	mov	16(r1), r12                     ; 2-byte Folded Reload
	mov	r12, 22(r7)
	mov	72(r1), r12                     ; 2-byte Folded Reload
	mov	r12, 12(r7)
	mov	80(r1), r12                     ; 2-byte Folded Reload
	mov	r12, 10(r7)
	mov	74(r1), r12                     ; 2-byte Folded Reload
	mov	r12, 8(r7)
	mov	18(r1), r12                     ; 2-byte Folded Reload
	mov	r12, 14(r7)
	mov	76(r1), r12                     ; 2-byte Folded Reload
	mov	r12, 4(r7)
	mov	46(r1), r12                     ; 2-byte Folded Reload
	mov	r12, 2(r7)
	mov	82(r1), r12                     ; 2-byte Folded Reload
	mov	r12, 0(r7)
	mov	68(r1), r12                     ; 2-byte Folded Reload
	mov	r12, 6(r7)
.Ltmp871:
	.loc	2 0 17 is_stmt 0                ; ./scalar_impl.h:0:17
	mov	60(r1), r11                     ; 2-byte Folded Reload
.Ltmp872:
	.loc	2 584 20 is_stmt 1              ; ./scalar_impl.h:584:20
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
	clrc
	mov	48(r1), r14                     ; 2-byte Folded Reload
	mov	r14, r13
	rrc	r13
	bis	r12, r13
	mov.b	r14, r14
	swpb	r14
	add	r14, r14
	add	r14, r14
	clrc
	rrc	r4
	add	r14, r14
	add	r14, r14
	add	r14, r14
	add	r14, r14
	add	r14, r14
	bis	r4, r14
	clrc
	mov	r15, r12
	rrc	r12
	.loc	2 584 13 is_stmt 0              ; ./scalar_impl.h:584:13
	mov	r12, 70(r7)
	mov	r14, 64(r7)
	mov	r13, 66(r7)
	.loc	2 584 20                        ; ./scalar_impl.h:584:20
	mov.b	r15, r15
	swpb	r15
	add	r15, r15
	add	r15, r15
	clrc
	mov	r11, r12
	rrc	r12
	add	r15, r15
	add	r15, r15
	add	r15, r15
	add	r15, r15
	add	r15, r15
	bis	r12, r15
	.loc	2 584 13                        ; ./scalar_impl.h:584:13
	mov	r15, 68(r7)
.Ltmp873:
	.loc	2 0 13                          ; ./scalar_impl.h:0:13
	mov	r1, r10
	add	#88, r10
.Ltmp874:
	.loc	3 254 5 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:254:5
	mov	r10, r12
	clr	r13
	mov	#72, r14
	call	#memset
.Ltmp875:
	.loc	3 255 5                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:255:5
	;APP
	;NO_APP
.Ltmp876:
	.loc	0 3 75 epilogue_begin           ; sc_clang.c:3:75
	add	#162, r1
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
	.cfi_def_cfa_offset 2
	.cfi_restore r4
	.cfi_restore r5
	.cfi_restore r6
	.cfi_restore r7
	.cfi_restore r8
	.cfi_restore r9
	.cfi_restore r10
	ret
.Ltmp877:
.Lfunc_end1:
	.size	w_half, .Lfunc_end1-w_half
	.cfi_endproc
                                        ; -- End function
	.globl	w_negate                        ; -- Begin function w_negate
	.p2align	1
	.type	w_negate,@function
