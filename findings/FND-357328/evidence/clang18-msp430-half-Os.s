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
.Ltmp154:
	mov	#1, r12
.Ltmp155:
	.loc	2 569 25 prologue_end           ; ./scalar_impl.h:569:25
	mov	#1, r14
	mov	r13, 10(r1)                     ; 2-byte Folded Spill
.Ltmp156:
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
.Ltmp157:
; %bb.1:
	.loc	2 0 21                          ; ./scalar_impl.h:0:21
	mov	r15, r11
.Ltmp158:
.LBB1_2:
	.loc	2 570 21                        ; ./scalar_impl.h:570:21
	cmp	r11, r14
	bic	r2, r12
	mov	r14, r9
	sub	r15, r9
	sub	r11, r14
.Ltmp159:
	.loc	2 0 21                          ; ./scalar_impl.h:0:21
	mov	r14, 8(r1)                      ; 2-byte Folded Spill
.Ltmp160:
	.loc	2 570 21                        ; ./scalar_impl.h:570:21
	sub	r12, r9
.Ltmp161:
	.loc	2 0 21                          ; ./scalar_impl.h:0:21
	mov	r9, 6(r1)                       ; 2-byte Folded Spill
.Ltmp162:
	.loc	2 570 21                        ; ./scalar_impl.h:570:21
	add	r13, r8
	clr	r11
	clr	r12
	sub	r10, r12
.Ltmp163:
	.loc	2 0 21                          ; ./scalar_impl.h:0:21
	mov	r12, 4(r1)                      ; 2-byte Folded Spill
.Ltmp164:
	.loc	2 570 21                        ; ./scalar_impl.h:570:21
	clr	r12
	sub	r8, r12
.Ltmp165:
	.loc	2 0 21                          ; ./scalar_impl.h:0:21
	mov	r12, 2(r1)                      ; 2-byte Folded Spill
.Ltmp166:
	clr	r4
	clr	r12
	clr	r8
.Ltmp167:
.LBB1_3:                                ; =>This Inner Loop Header: Depth=1
	.loc	2 577 38 is_stmt 1              ; ./scalar_impl.h:577:38
	mov	10(r1), r13                     ; 2-byte Folded Reload
	add	r11, r13
	mov	0(r13), r15
.Ltmp168:
	.loc	2 37 39                         ; ./scalar_impl.h:37:39
	add	r15, r4
.Ltmp169:
	cmp	r15, r4
	mov	#1, r10
	bic	r2, r10
.Ltmp170:
	.loc	2 577 38                        ; ./scalar_impl.h:577:38
	mov	2(r13), r7
.Ltmp171:
	.loc	2 37 39                         ; ./scalar_impl.h:37:39
	add	r7, r12
.Ltmp172:
	add	r10, r12
.Ltmp173:
	cmp	r7, r12
	mov	r2, r15
.Ltmp174:
	cmp	r7, r12
	jeq	.LBB1_5
.Ltmp175:
; %bb.4:                                ;   in Loop: Header=BB1_3 Depth=1
	.loc	2 0 39 is_stmt 0                ; ./scalar_impl.h:0:39
	mov	#1, r10
	bic	r15, r10
.Ltmp176:
.LBB1_5:                                ;   in Loop: Header=BB1_3 Depth=1
	.loc	2 576 37 is_stmt 1              ; ./scalar_impl.h:576:37
	mov	4(r1), r7                       ; 2-byte Folded Reload
	and	p521_sc_n(r11), r7
.Ltmp177:
	.loc	2 37 61                         ; ./scalar_impl.h:37:61
	add	r4, r7
.Ltmp178:
	cmp	r4, r7
	mov	#1, r6
	bic	r2, r6
.Ltmp179:
	.loc	2 576 37                        ; ./scalar_impl.h:576:37
	mov	2(r1), r5                       ; 2-byte Folded Reload
	and	p521_sc_n+2(r11), r5
.Ltmp180:
	.loc	2 37 61                         ; ./scalar_impl.h:37:61
	add	r12, r5
.Ltmp181:
	add	r6, r5
.Ltmp182:
	cmp	r12, r5
	mov	r2, r15
	cmp	r12, r5
	jeq	.LBB1_7
.Ltmp183:
; %bb.6:                                ;   in Loop: Header=BB1_3 Depth=1
	.loc	2 0 61 is_stmt 0                ; ./scalar_impl.h:0:61
	mov	#1, r6
	bic	r15, r6
.Ltmp184:
.LBB1_7:                                ;   in Loop: Header=BB1_3 Depth=1
	.loc	2 576 37 is_stmt 1              ; ./scalar_impl.h:576:37
	mov	8(r1), r12                      ; 2-byte Folded Reload
	and	p521_sc_n+4(r11), r12
.Ltmp185:
	.loc	2 38 29                         ; ./scalar_impl.h:38:29
	mov	r12, r4
	add	4(r13), r4
	cmp	r12, r4
	mov	r2, r9
.Ltmp186:
	.loc	2 576 37                        ; ./scalar_impl.h:576:37
	mov	6(r1), r15                      ; 2-byte Folded Reload
	and	p521_sc_n+6(r11), r15
.Ltmp187:
	.loc	2 38 29                         ; ./scalar_impl.h:38:29
	mov	r15, r14
	add	6(r13), r14
	mov	#1, r12
.Ltmp188:
	bic	r9, r12
	add	r12, r14
	cmp	r15, r14
	mov	r2, r13
	cmp	r15, r14
	jeq	.LBB1_9
.Ltmp189:
; %bb.8:                                ;   in Loop: Header=BB1_3 Depth=1
	.loc	2 0 29 is_stmt 0                ; ./scalar_impl.h:0:29
	mov	#1, r12
	bic	r13, r12
.Ltmp190:
.LBB1_9:                                ;   in Loop: Header=BB1_3 Depth=1
	.loc	2 37 39 is_stmt 1               ; ./scalar_impl.h:37:39
	add	r8, r10
	cmp	r8, r10
	mov	r2, r13
	.loc	2 37 61 is_stmt 0               ; ./scalar_impl.h:37:61
	add	r10, r6
.Ltmp191:
	cmp	r10, r6
	mov	r2, r15
.Ltmp192:
	.loc	2 37 39                         ; ./scalar_impl.h:37:39
	mov	#1, r10
	bic	r13, r10
	add	r10, r8
.Ltmp193:
	.loc	2 37 61                         ; ./scalar_impl.h:37:61
	mov	#1, r13
	bic	r15, r13
	add	r8, r13
.Ltmp194:
	.loc	2 38 41 is_stmt 1               ; ./scalar_impl.h:38:41
	add	r4, r6
.Ltmp195:
	cmp	r4, r6
	mov	#1, r4
	bic	r2, r4
	add	r14, r13
.Ltmp196:
	add	r4, r13
.Ltmp197:
	cmp	r14, r13
	mov	r2, r10
	cmp	r14, r13
	jeq	.LBB1_11
.Ltmp198:
; %bb.10:                               ;   in Loop: Header=BB1_3 Depth=1
	.loc	2 0 41 is_stmt 0                ; ./scalar_impl.h:0:41
	mov	#1, r4
	bic	r10, r4
.Ltmp199:
.LBB1_11:                               ;   in Loop: Header=BB1_3 Depth=1
	mov	r1, r14
	add	#12, r14
	.loc	2 577 38 is_stmt 1              ; ./scalar_impl.h:577:38
	add	r11, r14
.Ltmp200:
	.loc	2 39 10                         ; ./scalar_impl.h:39:10
	mov	r7, 0(r14)
	mov	r5, 2(r14)
	mov	r6, 4(r14)
	mov	r13, 6(r14)
	.loc	2 38 41                         ; ./scalar_impl.h:38:41
	add	r12, r4
.Ltmp201:
	cmp	r12, r4
	mov	#1, r12
	bic	r2, r12
.Ltmp202:
	.loc	2 0 41 is_stmt 0                ; ./scalar_impl.h:0:41
	clr	r8
.Ltmp203:
	.loc	2 575 19 is_stmt 1              ; ./scalar_impl.h:575:19
	add	#8, r11
.Ltmp204:
	.loc	2 575 5 is_stmt 0               ; ./scalar_impl.h:575:5
	cmp	#72, r11
	jne	.LBB1_3
.Ltmp205:
; %bb.12:
	.loc	2 582 20 is_stmt 1              ; ./scalar_impl.h:582:20
	mov	18(r1), r11
	mov	16(r1), r9
	mov	14(r1), r14
	mov	12(r1), r15
	clr	r13
	mov	0(r1), r5                       ; 2-byte Folded Reload
.Ltmp206:
.LBB1_13:                               ; =>This Inner Loop Header: Depth=1
	.loc	2 582 31 is_stmt 0              ; ./scalar_impl.h:582:31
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
	mov	r9, r10
	rrc	r10
	bis	r12, r10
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
	mov	r14, r12
	rrc	r12
	bis	r9, r12
	mov	r1, r7
	add	#12, r7
	.loc	2 582 34                        ; ./scalar_impl.h:582:34
	add	r13, r7
	mov	8(r7), r8
	.loc	2 582 31                        ; ./scalar_impl.h:582:31
	mov	r8, r6
	mov.b	r6, r6
	swpb	r6
	add	r6, r6
	add	r6, r6
	add	r6, r6
	add	r6, r6
	add	r6, r6
	add	r6, r6
	clrc
	rrc	r11
	add	r6, r6
	bis	r11, r6
	mov.b	r14, r14
	swpb	r14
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
	.loc	2 582 34                        ; ./scalar_impl.h:582:34
	mov	14(r7), r11
	mov	12(r7), r9
	mov	10(r7), r7
	.loc	2 582 17                        ; ./scalar_impl.h:582:17
	mov	r5, r15
	add	r13, r15
	mov	r14, 0(r15)
	mov	r6, 6(r15)
	mov	r12, 2(r15)
	mov	r10, 4(r15)
.Ltmp207:
	.loc	2 581 19 is_stmt 1              ; ./scalar_impl.h:581:19
	add	#8, r13
.Ltmp208:
	.loc	2 581 5 is_stmt 0               ; ./scalar_impl.h:581:5
	cmp	#64, r13
	mov	r8, r15
	mov	r7, r14
	jne	.LBB1_13
.Ltmp209:
; %bb.14:
	.loc	2 584 15 is_stmt 1              ; ./scalar_impl.h:584:15
	mov	82(r1), r14
	.loc	2 584 20 is_stmt 0              ; ./scalar_impl.h:584:20
	clrc
	mov	r14, r15
	rrc	r15
	.loc	2 584 15                        ; ./scalar_impl.h:584:15
	mov	80(r1), r13
	mov	76(r1), r11
	mov	78(r1), r12
	.loc	2 584 13                        ; ./scalar_impl.h:584:13
	mov	r15, 70(r5)
	.loc	2 584 20                        ; ./scalar_impl.h:584:20
	mov	r12, r15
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
	mov	r13, r11
	rrc	r11
	bis	r14, r11
	.loc	2 584 13                        ; ./scalar_impl.h:584:13
	mov	r11, 68(r5)
	mov	r15, 64(r5)
	.loc	2 584 20                        ; ./scalar_impl.h:584:20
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
	.loc	2 584 13                        ; ./scalar_impl.h:584:13
	mov	r13, 66(r5)
.Ltmp210:
	.loc	2 0 13                          ; ./scalar_impl.h:0:13
	mov	r1, r10
	add	#12, r10
.Ltmp211:
	.loc	3 254 5 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:254:5
	mov	r10, r12
	clr	r13
	mov	#72, r14
	call	#memset
.Ltmp212:
	.loc	3 255 5                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:255:5
	;APP
	;NO_APP
.Ltmp213:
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
.Ltmp214:
	.cfi_def_cfa_offset 2
	.cfi_restore r4
	.cfi_restore r5
	.cfi_restore r6
	.cfi_restore r7
	.cfi_restore r8
	.cfi_restore r9
	.cfi_restore r10
	ret
.Ltmp215:
.Lfunc_end1:
	.size	w_half, .Lfunc_end1-w_half
	.cfi_endproc
                                        ; -- End function
	.globl	w_negate                        ; -- Begin function w_negate
	.p2align	1
	.type	w_negate,@function
