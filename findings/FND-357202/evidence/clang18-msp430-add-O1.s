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
	sub	#104, r1
	.cfi_def_cfa_offset 120
	.cfi_offset r4, -4
	.cfi_offset r5, -6
	.cfi_offset r6, -8
	.cfi_offset r7, -10
	.cfi_offset r8, -12
	.cfi_offset r9, -14
	.cfi_offset r10, -16
	mov	r14, 28(r1)                     ; 2-byte Folded Spill
.Ltmp0:
	mov	r13, 26(r1)                     ; 2-byte Folded Spill
.Ltmp1:
	mov	r12, 18(r1)                     ; 2-byte Folded Spill
.Ltmp2:
	clr	r15
	clr	r9
	clr	r6
	clr	r12
	jmp	.LBB0_2
.Ltmp3:
.LBB0_1:                                ;   in Loop: Header=BB0_2 Depth=1
	mov	r1, r12
	add	#30, r12
.Ltmp4:
	.loc	2 259 38 prologue_end           ; ./scalar_impl.h:259:38
	add	r15, r12
.Ltmp5:
	.loc	2 39 10                         ; ./scalar_impl.h:39:10
	mov	r13, 0(r12)
	mov	r8, 2(r12)
	mov	r10, 4(r12)
	mov	r7, 6(r12)
	.loc	2 38 41                         ; ./scalar_impl.h:38:41
	add	r6, r9
.Ltmp6:
	cmp	r6, r9
	mov	#1, r6
	bic	r2, r6
.Ltmp7:
	.loc	2 0 41 is_stmt 0                ; ./scalar_impl.h:0:41
	clr	r12
.Ltmp8:
	.loc	2 258 19 is_stmt 1              ; ./scalar_impl.h:258:19
	add	#8, r15
.Ltmp9:
	.loc	2 258 5 is_stmt 0               ; ./scalar_impl.h:258:5
	cmp	#72, r15
	jeq	.LBB0_10
.Ltmp10:
.LBB0_2:                                ; =>This Inner Loop Header: Depth=1
	.loc	2 259 38 is_stmt 1              ; ./scalar_impl.h:259:38
	mov	26(r1), r5                      ; 2-byte Folded Reload
	add	r15, r5
	mov	0(r5), r11
.Ltmp11:
	.loc	2 37 39                         ; ./scalar_impl.h:37:39
	add	r11, r9
.Ltmp12:
	cmp	r11, r9
	mov	#1, r7
	bic	r2, r7
.Ltmp13:
	.loc	2 259 38                        ; ./scalar_impl.h:259:38
	mov	2(r5), r10
.Ltmp14:
	.loc	2 37 39                         ; ./scalar_impl.h:37:39
	add	r10, r6
.Ltmp15:
	add	r7, r6
.Ltmp16:
	cmp	r10, r6
	mov	r2, r11
.Ltmp17:
	cmp	r10, r6
	jeq	.LBB0_4
.Ltmp18:
; %bb.3:                                ;   in Loop: Header=BB0_2 Depth=1
	.loc	2 0 39 is_stmt 0                ; ./scalar_impl.h:0:39
	mov	#1, r7
	bic	r11, r7
.Ltmp19:
.LBB0_4:                                ;   in Loop: Header=BB0_2 Depth=1
	.loc	2 259 47 is_stmt 1              ; ./scalar_impl.h:259:47
	mov	28(r1), r4                      ; 2-byte Folded Reload
	add	r15, r4
.Ltmp20:
	.loc	2 37 61                         ; ./scalar_impl.h:37:61
	mov	r9, r13
	add	0(r4), r13
.Ltmp21:
	cmp	r9, r13
	mov	#1, r10
.Ltmp22:
	bic	r2, r10
	mov	r6, r8
	add	2(r4), r8
	add	r10, r8
.Ltmp23:
	cmp	r6, r8
	mov	r2, r9
	cmp	r6, r8
	jeq	.LBB0_6
.Ltmp24:
; %bb.5:                                ;   in Loop: Header=BB0_2 Depth=1
	.loc	2 0 61 is_stmt 0                ; ./scalar_impl.h:0:61
	mov	#1, r10
	bic	r9, r10
.Ltmp25:
.LBB0_6:                                ;   in Loop: Header=BB0_2 Depth=1
	.loc	2 259 47 is_stmt 1              ; ./scalar_impl.h:259:47
	mov	4(r4), r6
.Ltmp26:
	.loc	2 38 29                         ; ./scalar_impl.h:38:29
	mov	r6, r9
	add	4(r5), r9
	cmp	r6, r9
	mov	r2, r11
.Ltmp27:
	.loc	2 259 47                        ; ./scalar_impl.h:259:47
	mov	6(r4), r14
.Ltmp28:
	.loc	2 38 29                         ; ./scalar_impl.h:38:29
	mov	r14, r4
	add	6(r5), r4
	mov	#1, r6
.Ltmp29:
	bic	r11, r6
	add	r6, r4
	cmp	r14, r4
	mov	r2, r5
	cmp	r14, r4
	jeq	.LBB0_8
.Ltmp30:
; %bb.7:                                ;   in Loop: Header=BB0_2 Depth=1
	.loc	2 0 29 is_stmt 0                ; ./scalar_impl.h:0:29
	mov	#1, r6
	bic	r5, r6
.Ltmp31:
.LBB0_8:                                ;   in Loop: Header=BB0_2 Depth=1
	.loc	2 37 39 is_stmt 1               ; ./scalar_impl.h:37:39
	add	r12, r7
	cmp	r12, r7
	mov	r2, r14
.Ltmp32:
	.loc	2 37 61 is_stmt 0               ; ./scalar_impl.h:37:61
	add	r7, r10
.Ltmp33:
	cmp	r7, r10
	mov	r2, r11
	.loc	2 37 39                         ; ./scalar_impl.h:37:39
	mov	#1, r7
	bic	r14, r7
	add	r7, r12
.Ltmp34:
	.loc	2 37 61                         ; ./scalar_impl.h:37:61
	mov	#1, r7
	bic	r11, r7
	add	r12, r7
.Ltmp35:
	.loc	2 38 41 is_stmt 1               ; ./scalar_impl.h:38:41
	add	r9, r10
.Ltmp36:
	cmp	r9, r10
	mov	#1, r9
	bic	r2, r9
	add	r4, r7
.Ltmp37:
	add	r9, r7
.Ltmp38:
	cmp	r4, r7
	mov	r2, r12
	cmp	r4, r7
	jeq	.LBB0_1
.Ltmp39:
; %bb.9:                                ;   in Loop: Header=BB0_2 Depth=1
	.loc	2 0 41 is_stmt 0                ; ./scalar_impl.h:0:41
	mov	#1, r9
	bic	r12, r9
	jmp	.LBB0_1
.Ltmp40:
.LBB0_10:
	clr	r13
	clr	r10
	clr	r9
.Ltmp41:
	clr	r14
	jmp	.LBB0_13
.Ltmp42:
.LBB0_11:                               ;   in Loop: Header=BB0_13 Depth=1
	clr	r15
.Ltmp43:
.LBB0_12:                               ;   in Loop: Header=BB0_13 Depth=1
	.loc	2 66 29 is_stmt 1               ; ./scalar_impl.h:66:29
	clr	r11
	sub	r14, r11
	.loc	2 66 41 is_stmt 0               ; ./scalar_impl.h:66:41
	cmp	r15, r11
	mov	r2, r15
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	tst	r14
	mov	r2, r14
	rra	r14
	mov	#1, r11
	bic	r14, r11
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	mov	#1, r14
	bic	r15, r14
	add	r11, r14
	clr	r10
	sub	r14, r10
.Ltmp44:
	.loc	2 68 16 is_stmt 1               ; ./scalar_impl.h:68:16
	swpb	r10
.Ltmp45:
	mov.b	r10, r10
	clrc
	rrc	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
.Ltmp46:
	.loc	2 76 19                         ; ./scalar_impl.h:76:19
	add	#8, r13
.Ltmp47:
	.loc	2 76 5 is_stmt 0                ; ./scalar_impl.h:76:5
	cmp	#72, r13
	clr	r9
	clr	r14
	jeq	.LBB0_27
.Ltmp48:
.LBB0_13:                               ; =>This Inner Loop Header: Depth=1
	.loc	2 78 46 is_stmt 1               ; ./scalar_impl.h:78:46
	mov	p521_sc_n(r13), r15
.Ltmp49:
	.loc	2 65 61                         ; ./scalar_impl.h:65:61
	add	r15, r10
.Ltmp50:
	cmp	r15, r10
	mov	r2, r15
.Ltmp51:
	.loc	2 78 46                         ; ./scalar_impl.h:78:46
	mov	p521_sc_n+2(r13), r8
.Ltmp52:
	.loc	2 65 61                         ; ./scalar_impl.h:65:61
	add	r8, r12
.Ltmp53:
	mov	#1, r11
	bic	r15, r11
	add	r11, r12
.Ltmp54:
	cmp	r8, r12
	mov	r2, r15
	cmp	r8, r12
	jeq	.LBB0_15
.Ltmp55:
; %bb.14:                               ;   in Loop: Header=BB0_13 Depth=1
	.loc	2 0 61 is_stmt 0                ; ./scalar_impl.h:0:61
	mov	#1, r11
	bic	r15, r11
.Ltmp56:
.LBB0_15:                               ;   in Loop: Header=BB0_13 Depth=1
	mov	r1, r15
	add	#30, r15
	.loc	2 78 40 is_stmt 1               ; ./scalar_impl.h:78:40
	add	r13, r15
.Ltmp57:
	.loc	2 66 47                         ; ./scalar_impl.h:66:47
	cmp	r10, 0(r15)
	mov	r2, r10
.Ltmp58:
	.loc	2 78 40                         ; ./scalar_impl.h:78:40
	mov	2(r15), r7
.Ltmp59:
	.loc	2 66 47                         ; ./scalar_impl.h:66:47
	cmp	r12, r7
	mov	r2, r8
.Ltmp60:
	cmp	r12, r7
	jeq	.LBB0_17
.Ltmp61:
; %bb.16:                               ;   in Loop: Header=BB0_13 Depth=1
	.loc	2 0 47 is_stmt 0                ; ./scalar_impl.h:0:47
	mov	#1, r12
	bic	r8, r12
	jmp	.LBB0_18
.Ltmp62:
.LBB0_17:                               ;   in Loop: Header=BB0_13 Depth=1
	mov	#1, r12
	bic	r10, r12
.Ltmp63:
.LBB0_18:                               ;   in Loop: Header=BB0_13 Depth=1
	.loc	2 65 61 is_stmt 1               ; ./scalar_impl.h:65:61
	add	r9, r11
	cmp	r9, r11
	mov	#1, r10
	bic	r2, r10
	add	r10, r14
.Ltmp64:
	.loc	2 66 47                         ; ./scalar_impl.h:66:47
	tst	r11
	mov	r2, r9
.Ltmp65:
	tst	r14
	mov	r2, r8
	tst	r14
	jeq	.LBB0_20
.Ltmp66:
; %bb.19:                               ;   in Loop: Header=BB0_13 Depth=1
	.loc	2 0 47 is_stmt 0                ; ./scalar_impl.h:0:47
	rra	r8
	mov	#1, r10
	bic	r8, r10
	jmp	.LBB0_21
.Ltmp67:
.LBB0_20:                               ;   in Loop: Header=BB0_13 Depth=1
	rra	r9
	mov	#1, r10
	bic	r9, r10
.Ltmp68:
.LBB0_21:                               ;   in Loop: Header=BB0_13 Depth=1
	.loc	2 66 47                         ; ./scalar_impl.h:66:47
	bis	r14, r11
	tst	r11
	jeq	.LBB0_23
.Ltmp69:
; %bb.22:                               ;   in Loop: Header=BB0_13 Depth=1
	.loc	2 0 47                          ; ./scalar_impl.h:0:47
	mov	r10, r12
.Ltmp70:
.LBB0_23:                               ;   in Loop: Header=BB0_13 Depth=1
	.loc	2 78 40 is_stmt 1               ; ./scalar_impl.h:78:40
	mov	4(r15), r14
	.loc	2 78 46 is_stmt 0               ; ./scalar_impl.h:78:46
	mov	p521_sc_n+4(r13), r11
.Ltmp71:
	.loc	2 66 29 is_stmt 1               ; ./scalar_impl.h:66:29
	cmp	r11, r14
	mov	r2, r8
	sub	r11, r14
.Ltmp72:
	.loc	2 66 41 is_stmt 0               ; ./scalar_impl.h:66:41
	cmp	r12, r14
	mov	r2, r11
.Ltmp73:
	.loc	2 78 40 is_stmt 1               ; ./scalar_impl.h:78:40
	mov	6(r15), r15
	.loc	2 78 46 is_stmt 0               ; ./scalar_impl.h:78:46
	mov	p521_sc_n+6(r13), r12
.Ltmp74:
	.loc	2 66 29 is_stmt 1               ; ./scalar_impl.h:66:29
	cmp	r12, r15
	mov	r2, r9
	mov	#1, r10
	bic	r8, r10
	cmp	r12, r15
	mov	r10, r14
	jeq	.LBB0_25
.Ltmp75:
; %bb.24:                               ;   in Loop: Header=BB0_13 Depth=1
	.loc	2 0 29 is_stmt 0                ; ./scalar_impl.h:0:29
	mov	#1, r14
	bic	r9, r14
.Ltmp76:
.LBB0_25:                               ;   in Loop: Header=BB0_13 Depth=1
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	sub	r12, r15
.Ltmp77:
	sub	r10, r15
	clr	r12
.Ltmp78:
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	tst	r15
	jne	.LBB0_11
.Ltmp79:
; %bb.26:                               ;   in Loop: Header=BB0_13 Depth=1
	.loc	2 0 41                          ; ./scalar_impl.h:0:41
	mov	#1, r15
	bic	r11, r15
	jmp	.LBB0_12
.Ltmp80:
.LBB0_27:
	.loc	2 80 12 is_stmt 1               ; ./scalar_impl.h:80:12
	xor	#1, r10
.Ltmp81:
	.loc	2 91 18                         ; ./scalar_impl.h:91:18
	mov	r10, 102(r1)
	.loc	2 92 32                         ; ./scalar_impl.h:92:32
	mov	102(r1), r13
	.loc	2 92 22 is_stmt 0               ; ./scalar_impl.h:92:22
	mov	r13, r9
	swpb	r9
	mov	r9, r7
	sxt	r7
	rra	r7
	rra	r7
	rra	r7
	rra	r7
	rra	r7
	rra	r7
	rra	r7
.Ltmp82:
	.loc	2 0 22                          ; ./scalar_impl.h:0:22
	mov	r13, r12
.Ltmp83:
	bis	r7, r12
	tst	r12
	mov	r2, r12
	.loc	2 92 21                         ; ./scalar_impl.h:92:21
	mov.b	r9, r9
	clrc
	rrc	r9
	rra	r9
	mov	r13, r8
	tst	r13
	mov	r2, r15
	rra	r15
	mov	#1, r14
	mov	#1, r13
	bic	r15, r13
	rra	r9
	tst	r7
	mov	r2, r11
	rra	r11
	mov	#1, r15
	bic	r11, r15
	rra	r9
	rra	r9
	rra	r9
	rra	r9
	mov	r7, r6
.Ltmp84:
	tst	r7
	mov	r13, r11
	jeq	.LBB0_29
.Ltmp85:
; %bb.28:
	.loc	2 0 21                          ; ./scalar_impl.h:0:21
	mov	r15, r11
.Ltmp86:
.LBB0_29:
	mov	r9, r7
	.loc	2 92 21                         ; ./scalar_impl.h:92:21
	cmp	r11, r7
	mov	#1, r9
	bic	r2, r9
	rra	r12
	and	#1, r12
	cmp	r12, r6
	bic	r2, r14
	mov	r7, r5
	sub	r15, r5
	sub	r11, r7
.Ltmp87:
	.loc	2 0 21                          ; ./scalar_impl.h:0:21
	mov	r7, 14(r1)                      ; 2-byte Folded Spill
.Ltmp88:
	.loc	2 92 21                         ; ./scalar_impl.h:92:21
	sub	r9, r5
.Ltmp89:
	.loc	2 0 21                          ; ./scalar_impl.h:0:21
	mov	r5, 10(r1)                      ; 2-byte Folded Spill
.Ltmp90:
	tst	r8
	mov	r2, r15
	rra	r15
	and	#1, r15
	mov	r6, r11
	sub	r15, r11
	mov	r11, 8(r1)                      ; 2-byte Folded Spill
	.loc	2 92 21                         ; ./scalar_impl.h:92:21
	add	r6, r13
	mov	r6, r15
	sub	r12, r15
	mov	r15, 6(r1)                      ; 2-byte Folded Spill
	sub	r14, r6
	mov	r6, 12(r1)                      ; 2-byte Folded Spill
	clr	r6
	clr	r12
	sub	r13, r12
.Ltmp91:
	.loc	2 0 21                          ; ./scalar_impl.h:0:21
	mov	r12, 4(r1)                      ; 2-byte Folded Spill
.Ltmp92:
	.loc	2 92 21                         ; ./scalar_impl.h:92:21
	clr	r12
	sub	r8, r12
.Ltmp93:
	.loc	2 0 21                          ; ./scalar_impl.h:0:21
	mov	r12, 2(r1)                      ; 2-byte Folded Spill
.Ltmp94:
	add	#-1, r8
	mov	r8, 16(r1)                      ; 2-byte Folded Spill
	clr	r4
	clr	r15
	clr	r13
	jmp	.LBB0_31
.Ltmp95:
.LBB0_30:                               ;   in Loop: Header=BB0_31 Depth=1
	.loc	2 100 0 is_stmt 1               ; ./scalar_impl.h:100:0
	mov	6(r1), r9                       ; 2-byte Folded Reload
	and	r9, r14
	mov	12(r1), r9                      ; 2-byte Folded Reload
	and	r9, r5
.Ltmp96:
	.loc	2 100 37 is_stmt 0              ; ./scalar_impl.h:100:37
	mov	10(r1), r9                      ; 2-byte Folded Reload
	and	r9, r8
.Ltmp97:
	.loc	2 100 29                        ; ./scalar_impl.h:100:29
	bis	r5, r8
	.loc	2 100 37                        ; ./scalar_impl.h:100:37
	mov	14(r1), r9                      ; 2-byte Folded Reload
	and	r9, r11
	.loc	2 100 29                        ; ./scalar_impl.h:100:29
	bis	r14, r11
	.loc	2 100 14                        ; ./scalar_impl.h:100:14
	mov	r11, 4(r15)
	mov	r8, 6(r15)
	mov	28(r1), r11                     ; 2-byte Folded Reload
.Ltmp98:
	.loc	2 66 29 is_stmt 1               ; ./scalar_impl.h:66:29
	tst	r11
	mov	r2, r14
	.loc	2 66 41 is_stmt 0               ; ./scalar_impl.h:66:41
	mov	r13, r15
	sub	r11, r15
	add	r15, r12
.Ltmp99:
	cmp	r15, r12
	mov	r2, r12
.Ltmp100:
	cmp	r13, r15
	mov	r2, r15
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	rra	r14
	mov	#1, r11
	bic	r14, r11
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	sub	r11, r13
	mov	#1, r4
	bic	r15, r4
	mov	#1, r14
	bic	r12, r14
	add	r13, r4
	add	r14, r4
.Ltmp101:
	.loc	2 68 16 is_stmt 1               ; ./scalar_impl.h:68:16
	swpb	r4
.Ltmp102:
	sxt	r4
	rra	r4
	rra	r4
	rra	r4
	rra	r4
	rra	r4
	rra	r4
	rra	r4
.Ltmp103:
	.loc	2 96 19                         ; ./scalar_impl.h:96:19
	add	#8, r6
.Ltmp104:
	.loc	2 96 5 is_stmt 0                ; ./scalar_impl.h:96:5
	cmp	#72, r6
	mov	r4, r15
	mov	r4, r13
	jeq	.LBB0_39
.Ltmp105:
.LBB0_31:                               ; =>This Inner Loop Header: Depth=1
	.loc	2 0 5                           ; ./scalar_impl.h:0:5
	mov	r1, r14
	add	#30, r14
.Ltmp106:
	.loc	2 97 23 is_stmt 1               ; ./scalar_impl.h:97:23
	add	r6, r14
	mov	0(r14), r11
.Ltmp107:
	.loc	2 65 61                         ; ./scalar_impl.h:65:61
	add	r11, r4
	cmp	r11, r4
	mov	#1, r8
	bic	r2, r8
.Ltmp108:
	.loc	2 97 23                         ; ./scalar_impl.h:97:23
	mov	2(r14), r12
.Ltmp109:
	.loc	2 65 61                         ; ./scalar_impl.h:65:61
	mov	r15, r9
.Ltmp110:
	add	r12, r9
	add	r8, r9
	cmp	r12, r9
	mov	r2, r7
	cmp	r12, r9
	jeq	.LBB0_33
.Ltmp111:
; %bb.32:                               ;   in Loop: Header=BB0_31 Depth=1
	.loc	2 0 61 is_stmt 0                ; ./scalar_impl.h:0:61
	mov	#1, r8
	bic	r7, r8
.Ltmp112:
.LBB0_33:                               ;   in Loop: Header=BB0_31 Depth=1
	.loc	2 99 43 is_stmt 1               ; ./scalar_impl.h:99:43
	mov	p521_sc_n+2(r6), r5
.Ltmp113:
	.loc	2 65 61                         ; ./scalar_impl.h:65:61
	cmp	r5, r9
	mov	r2, 28(r1)                      ; 2-byte Folded Spill
	mov	r6, 26(r1)                      ; 2-byte Folded Spill
.Ltmp114:
	.loc	2 99 43                         ; ./scalar_impl.h:99:43
	mov	p521_sc_n(r6), r7
.Ltmp115:
	.loc	2 65 61                         ; ./scalar_impl.h:65:61
	cmp	r7, r4
.Ltmp116:
	mov	#1, r6
	bic	r2, r6
	cmp	r5, r9
	mov	r6, 24(r1)                      ; 2-byte Folded Spill
	jeq	.LBB0_35
.Ltmp117:
; %bb.34:                               ;   in Loop: Header=BB0_31 Depth=1
	.loc	2 0 61 is_stmt 0                ; ./scalar_impl.h:0:61
	mov	#1, r6
	mov	r7, 22(r1)                      ; 2-byte Folded Spill
.Ltmp118:
	mov	28(r1), r7                      ; 2-byte Folded Reload
	bic	r7, r6
	mov	22(r1), r7                      ; 2-byte Folded Reload
.Ltmp119:
.LBB0_35:                               ;   in Loop: Header=BB0_31 Depth=1
	.loc	2 65 61                         ; ./scalar_impl.h:65:61
	add	r15, r8
	cmp	r6, r8
	mov	r2, 22(r1)                      ; 2-byte Folded Spill
	cmp	r15, r8
	mov	r2, 20(r1)                      ; 2-byte Folded Spill
.Ltmp120:
	.loc	2 100 20 is_stmt 1              ; ./scalar_impl.h:100:20
	mov	16(r1), r15                     ; 2-byte Folded Reload
	and	r15, r11
.Ltmp121:
	.loc	2 65 61                         ; ./scalar_impl.h:65:61
	sub	r7, r4
.Ltmp122:
	.loc	2 100 37                        ; ./scalar_impl.h:100:37
	mov	2(r1), r15                      ; 2-byte Folded Reload
	and	r15, r4
.Ltmp123:
	.loc	2 65 61                         ; ./scalar_impl.h:65:61
	sub	r5, r9
.Ltmp124:
	.loc	2 100 29                        ; ./scalar_impl.h:100:29
	bis	r11, r4
	.loc	2 97 23                         ; ./scalar_impl.h:97:23
	mov	6(r14), r5
.Ltmp125:
	.loc	2 0 23 is_stmt 0                ; ./scalar_impl.h:0:23
	mov	26(r1), r6                      ; 2-byte Folded Reload
	.loc	2 99 43 is_stmt 1               ; ./scalar_impl.h:99:43
	mov	p521_sc_n+6(r6), r11
.Ltmp126:
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	cmp	r11, r5
	mov	r2, r8
.Ltmp127:
	.loc	2 97 23                         ; ./scalar_impl.h:97:23
	mov	4(r14), r14
.Ltmp128:
	.loc	2 99 43                         ; ./scalar_impl.h:99:43
	mov	p521_sc_n+4(r6), r7
.Ltmp129:
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	cmp	r7, r14
.Ltmp130:
	mov	#1, r15
	bic	r2, r15
	cmp	r11, r5
	mov	r15, 28(r1)                     ; 2-byte Folded Spill
	jeq	.LBB0_37
.Ltmp131:
; %bb.36:                               ;   in Loop: Header=BB0_31 Depth=1
	.loc	2 0 29 is_stmt 0                ; ./scalar_impl.h:0:29
	mov	r8, 28(r1)                      ; 2-byte Folded Spill
	mov	#1, r8
	mov	r14, 0(r1)                      ; 2-byte Folded Spill
.Ltmp132:
	mov	28(r1), r14                     ; 2-byte Folded Reload
.Ltmp133:
	bic	r14, r8
	mov	0(r1), r14                      ; 2-byte Folded Reload
	mov	r8, 28(r1)                      ; 2-byte Folded Spill
.Ltmp134:
.LBB0_37:                               ;   in Loop: Header=BB0_31 Depth=1
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	mov	r5, r8
	sub	r11, r8
	sub	r15, r8
	mov	r14, r11
.Ltmp135:
	sub	r7, r11
	.loc	2 65 61 is_stmt 1               ; ./scalar_impl.h:65:61
	mov	#1, r15
	mov	20(r1), r7                      ; 2-byte Folded Reload
.Ltmp136:
	bic	r7, r15
	add	r15, r13
.Ltmp137:
	.loc	2 100 14                        ; ./scalar_impl.h:100:14
	mov	18(r1), r15                     ; 2-byte Folded Reload
	add	r6, r15
	mov	r4, 0(r15)
.Ltmp138:
	.loc	2 65 61                         ; ./scalar_impl.h:65:61
	mov	#1, r7
	mov	22(r1), r4                      ; 2-byte Folded Reload
	bic	r4, r7
	sub	r7, r13
.Ltmp139:
	mov	24(r1), r7                      ; 2-byte Folded Reload
	sub	r7, r9
.Ltmp140:
	.loc	2 100 37                        ; ./scalar_impl.h:100:37
	mov	4(r1), r7                       ; 2-byte Folded Reload
	and	r7, r9
.Ltmp141:
	.loc	2 100 20 is_stmt 0              ; ./scalar_impl.h:100:20
	mov	8(r1), r7                       ; 2-byte Folded Reload
	and	r7, r12
.Ltmp142:
	.loc	2 100 29                        ; ./scalar_impl.h:100:29
	bis	r9, r12
	.loc	2 100 14                        ; ./scalar_impl.h:100:14
	mov	r12, 2(r15)
.Ltmp143:
	.loc	2 66 47 is_stmt 1               ; ./scalar_impl.h:66:47
	swpb	r13
.Ltmp144:
	sxt	r13
.Ltmp145:
	rra	r13
	rra	r13
	rra	r13
	rra	r13
	rra	r13
	rra	r13
	rra	r13
	.loc	2 66 41 is_stmt 0               ; ./scalar_impl.h:66:41
	add	r13, r11
.Ltmp146:
	cmp	r13, r11
	mov	#1, r12
	bic	r2, r12
	add	r13, r8
	add	r12, r8
.Ltmp147:
	cmp	r13, r8
	mov	r2, r9
	cmp	r13, r8
	jeq	.LBB0_30
.Ltmp148:
; %bb.38:                               ;   in Loop: Header=BB0_31 Depth=1
	.loc	2 0 41                          ; ./scalar_impl.h:0:41
	mov	#1, r12
	bic	r9, r12
	jmp	.LBB0_30
.Ltmp149:
.LBB0_39:
	mov	r1, r9
	add	#30, r9
.Ltmp150:
	.file	3 "/home/marian/.hermes/cache/scratch" "w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h" md5 0x758585dcf058aa8ac281948328308fb6
	.loc	3 254 5 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:254:5
	mov	r9, r12
	clr	r13
	mov	#72, r14
	call	#memset
.Ltmp151:
	.loc	3 255 5                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:255:5
	;APP
	;NO_APP
.Ltmp152:
	.loc	0 2 72                          ; sc_clang.c:2:72
	mov	r10, r12
	.loc	0 2 72 epilogue_begin is_stmt 0 ; sc_clang.c:2:72
	add	#104, r1
	.cfi_def_cfa_offset 16
	pop	r10
.Ltmp153:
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
.Ltmp154:
.Lfunc_end0:
	.size	w_add, .Lfunc_end0-w_add
	.cfi_endproc
	.file	4 "." "scalar.h" md5 0x93a053d04133359dbe489208be79ef5f
	.file	5 "/usr/lib/llvm-18/lib/clang/18/include" "__stddef_size_t.h" md5 0x2c44e821a2b1951cde2eb0fb2e656867
                                        ; -- End function
	.globl	w_half                          ; -- Begin function w_half
	.p2align	1
	.type	w_half,@function
