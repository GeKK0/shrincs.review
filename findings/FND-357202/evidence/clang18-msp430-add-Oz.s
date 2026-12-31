	.text
	.file	"sc_clang.c"
	.file	0 "/home/marian/.hermes/cache/scratch/w1870" "sc_clang.c" md5 0xf1c829e14e64807ef6b313f20d7cd9fd
	.file	1 "shim" "stdint.h" md5 0x0c7ee100c894d2f89df42ac464a9212d
	.file	2 "." "scalar_impl.h" md5 0xcf64f709d9c35a033b414f3e6ab33ef2
	.globl	w_add                           ; -- Begin function w_add
w_add:                                  ; @w_add
.Lfunc_begin0:
	.loc	0 2 0                           ; sc_clang.c:2:0
	.cfi_sections .debug_frame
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
	sub	#138, r1
	.cfi_def_cfa_offset 154
	.cfi_offset r4, -4
	.cfi_offset r5, -6
	.cfi_offset r6, -8
	.cfi_offset r7, -10
	.cfi_offset r8, -12
	.cfi_offset r9, -14
	.cfi_offset r10, -16
	mov	r14, 34(r1)                     ; 2-byte Folded Spill
.Ltmp0:
	mov	r13, 32(r1)                     ; 2-byte Folded Spill
.Ltmp1:
	mov	r12, 36(r1)                     ; 2-byte Folded Spill
.Ltmp2:
	clr	r10
.Ltmp3:
	.loc	2 254 14 prologue_end           ; ./scalar_impl.h:254:14
	clr	46(r1)
	clr	44(r1)
	clr	42(r1)
	clr	40(r1)
.Ltmp4:
.LBB0_1:                                ; =>This Inner Loop Header: Depth=1
	.loc	2 258 5                         ; ./scalar_impl.h:258:5
	cmp	#72, r10
	jeq	.LBB0_3
.Ltmp5:
; %bb.2:                                ;   in Loop: Header=BB0_1 Depth=1
	.loc	2 259 47                        ; ./scalar_impl.h:259:47
	mov	34(r1), r13                     ; 2-byte Folded Reload
	add	r10, r13
	.loc	2 259 38 is_stmt 0              ; ./scalar_impl.h:259:38
	mov	32(r1), r14                     ; 2-byte Folded Reload
	add	r10, r14
	mov	0(r14), r12
	mov	r12, 38(r1)                     ; 2-byte Folded Spill
	mov	2(r14), r15
	mov	4(r14), r11
	mov	6(r14), r14
	.loc	2 259 47                        ; ./scalar_impl.h:259:47
	mov	0(r13), r7
	mov	2(r13), r6
	mov	4(r13), r5
	mov	6(r13), r13
	.loc	2 259 56                        ; ./scalar_impl.h:259:56
	mov	40(r1), r4
	mov	42(r1), r9
	mov	44(r1), r8
	mov	46(r1), r12
	.loc	2 259 9                         ; ./scalar_impl.h:259:9
	mov	r12, 22(r1)
	mov	r8, 20(r1)
	mov	r9, 18(r1)
	mov	r4, 16(r1)
	mov	r13, 14(r1)
	mov	r5, 12(r1)
	mov	r6, 10(r1)
	mov	r7, 8(r1)
	mov	r14, 6(r1)
	mov	r11, 4(r1)
	mov	r15, 2(r1)
	mov	38(r1), r12                     ; 2-byte Folded Reload
	mov	r12, 0(r1)
	mov	r1, r12
	add	#48, r12
	.loc	2 259 38                        ; ./scalar_impl.h:259:38
	add	r10, r12
	mov	r1, r13
	add	#40, r13
	.loc	2 259 9                         ; ./scalar_impl.h:259:9
	call	#p521_u64_addc
.Ltmp6:
	.loc	2 258 5 is_stmt 1               ; ./scalar_impl.h:258:5
	add	#8, r10
.Ltmp7:
	.loc	2 0 5 is_stmt 0                 ; ./scalar_impl.h:0:5
	jmp	.LBB0_1
.Ltmp8:
.LBB0_3:
	clr	r10
.Ltmp9:
	.loc	2 74 14 is_stmt 1               ; ./scalar_impl.h:74:14
	clr	134(r1)
	clr	132(r1)
	clr	130(r1)
	clr	128(r1)
.Ltmp10:
.LBB0_4:                                ; =>This Inner Loop Header: Depth=1
	.loc	2 76 5                          ; ./scalar_impl.h:76:5
	cmp	#72, r10
	jeq	.LBB0_6
.Ltmp11:
; %bb.5:                                ;   in Loop: Header=BB0_4 Depth=1
	.loc	2 0 5 is_stmt 0                 ; ./scalar_impl.h:0:5
	mov	r1, r12
	add	#48, r12
.Ltmp12:
	.loc	2 78 40 is_stmt 1               ; ./scalar_impl.h:78:40
	add	r10, r12
	mov	0(r12), r13
	mov	2(r12), r14
	mov	4(r12), r15
	mov	6(r12), r12
	.loc	2 78 60 is_stmt 0               ; ./scalar_impl.h:78:60
	mov	128(r1), r11
	mov	130(r1), r9
	mov	132(r1), r8
	mov	134(r1), r7
	.loc	2 78 9                          ; ./scalar_impl.h:78:9
	mov	r7, 22(r1)
	mov	r8, 20(r1)
	mov	r9, 18(r1)
	mov	r11, 16(r1)
	mov	r12, 6(r1)
	mov	r15, 4(r1)
	mov	r14, 2(r1)
	mov	r13, 0(r1)
	mov	p521_sc_n+6(r10), 14(r1)
	mov	p521_sc_n+4(r10), 12(r1)
	mov	p521_sc_n+2(r10), 10(r1)
	mov	p521_sc_n(r10), 8(r1)
	mov	r1, r12
	add	#120, r12
	mov	r1, r13
	add	#128, r13
	call	#p521_u64_subb
.Ltmp13:
	.loc	2 76 5 is_stmt 1                ; ./scalar_impl.h:76:5
	add	#8, r10
.Ltmp14:
	.loc	2 0 5 is_stmt 0                 ; ./scalar_impl.h:0:5
	jmp	.LBB0_4
.Ltmp15:
.LBB0_6:
	mov	#1, r12
	.loc	2 80 12 is_stmt 1               ; ./scalar_impl.h:80:12
	mov	#1, r13
	sub	128(r1), r13
.Ltmp16:
	.loc	2 0 12 is_stmt 0                ; ./scalar_impl.h:0:12
	mov	r13, 24(r1)                     ; 2-byte Folded Spill
.Ltmp17:
	.loc	2 91 18 is_stmt 1               ; ./scalar_impl.h:91:18
	mov	r13, 136(r1)
	.loc	2 92 32                         ; ./scalar_impl.h:92:32
	mov	136(r1), r14
	.loc	2 92 22 is_stmt 0               ; ./scalar_impl.h:92:22
	mov	r14, r10
.Ltmp18:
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
.Ltmp19:
	.loc	2 0 22                          ; ./scalar_impl.h:0:22
	mov	r14, r13
	bis	r8, r13
	tst	r13
	mov	r2, r13
	.loc	2 92 21                         ; ./scalar_impl.h:92:21
	mov.b	r10, r10
	clrc
	rrc	r10
	rra	r10
	mov	r14, r9
	tst	r14
	mov	r2, r15
	rra	r15
	mov	#1, r14
	bic	r15, r14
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
	mov	r14, r11
	jeq	.LBB0_8
.Ltmp20:
; %bb.7:
	.loc	2 0 21                          ; ./scalar_impl.h:0:21
	mov	r15, r11
.Ltmp21:
.LBB0_8:
	mov	r10, r8
	.loc	2 92 21                         ; ./scalar_impl.h:92:21
	cmp	r11, r8
	mov	#1, r10
	bic	r2, r10
	rra	r13
	and	#1, r13
	cmp	r13, r7
	bic	r2, r12
	mov	r8, r6
	sub	r15, r6
	sub	r11, r8
.Ltmp22:
	.loc	2 0 21                          ; ./scalar_impl.h:0:21
	mov	r8, 34(r1)                      ; 2-byte Folded Spill
.Ltmp23:
	.loc	2 92 21                         ; ./scalar_impl.h:92:21
	sub	r10, r6
.Ltmp24:
	.loc	2 0 21                          ; ./scalar_impl.h:0:21
	mov	r6, 30(r1)                      ; 2-byte Folded Spill
.Ltmp25:
	mov	r9, r11
	tst	r11
	mov	r2, r15
	rra	r15
	and	#1, r15
	mov	r7, r10
	sub	r15, r10
	mov	r10, 28(r1)                     ; 2-byte Folded Spill
	.loc	2 92 21                         ; ./scalar_impl.h:92:21
	add	r7, r14
	mov	r7, r15
	sub	r13, r15
	mov	r15, 26(r1)                     ; 2-byte Folded Spill
	sub	r12, r7
	mov	r7, 32(r1)                      ; 2-byte Folded Spill
	clr	r10
	clr	r9
	sub	r14, r9
.Ltmp26:
	clr	r8
	sub	r11, r8
.Ltmp27:
	.loc	2 0 21                          ; ./scalar_impl.h:0:21
	add	#-1, r11
	mov	r11, 38(r1)                     ; 2-byte Folded Spill
	.loc	2 93 14 is_stmt 1               ; ./scalar_impl.h:93:14
	clr	134(r1)
	clr	132(r1)
	clr	130(r1)
	clr	128(r1)
.Ltmp28:
.LBB0_9:                                ; =>This Inner Loop Header: Depth=1
	.loc	2 96 5                          ; ./scalar_impl.h:96:5
	cmp	#72, r10
	jeq	.LBB0_11
.Ltmp29:
; %bb.10:                               ;   in Loop: Header=BB0_9 Depth=1
	.loc	2 0 5 is_stmt 0                 ; ./scalar_impl.h:0:5
	mov	r1, r12
	add	#48, r12
.Ltmp30:
	.loc	2 97 23 is_stmt 1               ; ./scalar_impl.h:97:23
	add	r10, r12
	mov	0(r12), r7
.Ltmp31:
	mov	2(r12), r5
.Ltmp32:
	mov	4(r12), r4
.Ltmp33:
	mov	6(r12), r6
.Ltmp34:
	.loc	2 99 57                         ; ./scalar_impl.h:99:57
	mov	128(r1), r12
	mov	130(r1), r13
	mov	132(r1), r14
	mov	134(r1), r15
	.loc	2 99 9 is_stmt 0                ; ./scalar_impl.h:99:9
	mov	r15, 22(r1)
	mov	r14, 20(r1)
	mov	r13, 18(r1)
	mov	r12, 16(r1)
	mov	p521_sc_n+6(r10), 14(r1)
	mov	p521_sc_n+4(r10), 12(r1)
	mov	p521_sc_n+2(r10), 10(r1)
	mov	p521_sc_n(r10), 8(r1)
	mov	r6, 6(r1)
	mov	r4, 4(r1)
	mov	r5, 2(r1)
	mov	r7, 0(r1)
	mov	r1, r12
	add	#120, r12
	mov	r1, r13
	add	#128, r13
	call	#p521_u64_subb
.Ltmp35:
	.loc	2 100 20 is_stmt 1              ; ./scalar_impl.h:100:20
	mov	26(r1), r12                     ; 2-byte Folded Reload
	and	r12, r4
.Ltmp36:
	mov	32(r1), r12                     ; 2-byte Folded Reload
	and	r12, r6
.Ltmp37:
	mov	28(r1), r12                     ; 2-byte Folded Reload
	and	r12, r5
.Ltmp38:
	mov	38(r1), r12                     ; 2-byte Folded Reload
	and	r12, r7
.Ltmp39:
	.loc	2 100 37 is_stmt 0              ; ./scalar_impl.h:100:37
	mov	30(r1), r12                     ; 2-byte Folded Reload
	and	126(r1), r12
	.loc	2 100 29                        ; ./scalar_impl.h:100:29
	bis	r6, r12
	.loc	2 100 37                        ; ./scalar_impl.h:100:37
	mov	34(r1), r13                     ; 2-byte Folded Reload
	and	124(r1), r13
	.loc	2 100 29                        ; ./scalar_impl.h:100:29
	bis	r4, r13
	.loc	2 100 14                        ; ./scalar_impl.h:100:14
	mov	36(r1), r14                     ; 2-byte Folded Reload
	add	r10, r14
	.loc	2 100 37                        ; ./scalar_impl.h:100:37
	mov	r9, r15
	and	122(r1), r15
	mov	r8, r11
	and	120(r1), r11
	.loc	2 100 14                        ; ./scalar_impl.h:100:14
	mov	r13, 4(r14)
	mov	r12, 6(r14)
	.loc	2 100 29                        ; ./scalar_impl.h:100:29
	bis	r7, r11
	.loc	2 100 14                        ; ./scalar_impl.h:100:14
	mov	r11, 0(r14)
	.loc	2 100 29                        ; ./scalar_impl.h:100:29
	bis	r5, r15
	.loc	2 100 14                        ; ./scalar_impl.h:100:14
	mov	r15, 2(r14)
.Ltmp40:
	.loc	2 96 5 is_stmt 1                ; ./scalar_impl.h:96:5
	add	#8, r10
.Ltmp41:
	.loc	2 0 5 is_stmt 0                 ; ./scalar_impl.h:0:5
	jmp	.LBB0_9
.Ltmp42:
.LBB0_11:
	mov	r1, r10
	add	#48, r10
.Ltmp43:
	.file	3 "/home/marian/.hermes/cache/scratch" "w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h" md5 0x758585dcf058aa8ac281948328308fb6
	.loc	3 254 5 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:254:5
	mov	r10, r12
	clr	r13
	mov	#72, r14
	call	#memset
.Ltmp44:
	.loc	3 255 5                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:255:5
	;APP
	;NO_APP
.Ltmp45:
	.loc	0 2 72                          ; sc_clang.c:2:72
	mov	24(r1), r12                     ; 2-byte Folded Reload
	.loc	0 2 72 epilogue_begin is_stmt 0 ; sc_clang.c:2:72
	add	#138, r1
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
.Ltmp46:
.Lfunc_end0:
	.size	w_add, .Lfunc_end0-w_add
	.cfi_endproc
	.file	4 "." "scalar.h" md5 0x93a053d04133359dbe489208be79ef5f
	.file	5 "/usr/lib/llvm-18/lib/clang/18/include" "__stddef_size_t.h" md5 0x2c44e821a2b1951cde2eb0fb2e656867
                                        ; -- End function
	.globl	w_half                          ; -- Begin function w_half
	.p2align	1
	.type	w_half,@function
