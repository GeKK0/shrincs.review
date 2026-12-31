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
	sub	#100, r1
	.cfi_def_cfa_offset 116
	.cfi_offset r4, -4
	.cfi_offset r5, -6
	.cfi_offset r6, -8
	.cfi_offset r7, -10
	.cfi_offset r8, -12
	.cfi_offset r9, -14
	.cfi_offset r10, -16
	mov	r14, 24(r1)                     ; 2-byte Folded Spill
.Ltmp0:
	mov	r13, 22(r1)                     ; 2-byte Folded Spill
.Ltmp1:
	mov	r12, 18(r1)                     ; 2-byte Folded Spill
.Ltmp2:
	clr	r15
	clr	r9
	clr	r6
	clr	r11
	jmp	.LBB0_2
.Ltmp3:
.LBB0_1:                                ;   in Loop: Header=BB0_2 Depth=1
	mov	r1, r12
	add	#26, r12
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
	clr	r11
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
	mov	22(r1), r5                      ; 2-byte Folded Reload
	add	r15, r5
	mov	0(r5), r12
.Ltmp11:
	.loc	2 37 39                         ; ./scalar_impl.h:37:39
	add	r12, r9
.Ltmp12:
	cmp	r12, r9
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
	mov	r2, r12
.Ltmp17:
	cmp	r10, r6
	jeq	.LBB0_4
.Ltmp18:
; %bb.3:                                ;   in Loop: Header=BB0_2 Depth=1
	.loc	2 0 39 is_stmt 0                ; ./scalar_impl.h:0:39
	mov	#1, r7
	bic	r12, r7
.Ltmp19:
.LBB0_4:                                ;   in Loop: Header=BB0_2 Depth=1
	.loc	2 259 47 is_stmt 1              ; ./scalar_impl.h:259:47
	mov	24(r1), r4                      ; 2-byte Folded Reload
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
	mov	r2, r12
.Ltmp27:
	.loc	2 259 47                        ; ./scalar_impl.h:259:47
	mov	6(r4), r14
.Ltmp28:
	.loc	2 38 29                         ; ./scalar_impl.h:38:29
	mov	r14, r4
	add	6(r5), r4
	mov	#1, r6
.Ltmp29:
	bic	r12, r6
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
	add	r11, r7
	cmp	r11, r7
	mov	r2, r12
	.loc	2 37 61 is_stmt 0               ; ./scalar_impl.h:37:61
	add	r7, r10
.Ltmp32:
	cmp	r7, r10
	mov	r2, r14
.Ltmp33:
	.loc	2 37 39                         ; ./scalar_impl.h:37:39
	mov	#1, r7
	bic	r12, r7
	add	r7, r11
.Ltmp34:
	.loc	2 37 61                         ; ./scalar_impl.h:37:61
	mov	#1, r7
	bic	r14, r7
	add	r11, r7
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
	mov	r2, r11
	cmp	r4, r7
	jeq	.LBB0_1
.Ltmp39:
; %bb.9:                                ;   in Loop: Header=BB0_2 Depth=1
	.loc	2 0 41 is_stmt 0                ; ./scalar_impl.h:0:41
	mov	#1, r9
	bic	r11, r9
	jmp	.LBB0_1
.Ltmp40:
.LBB0_10:
	.loc	2 66 47 is_stmt 1               ; ./scalar_impl.h:66:47
	cmp	#25609, 26(r1)
	mov	r2, r13
	mov	#1, r14
.Ltmp41:
	.loc	2 78 40                         ; ./scalar_impl.h:78:40
	mov	28(r1), r12
.Ltmp42:
	.loc	2 66 47                         ; ./scalar_impl.h:66:47
	cmp	#-28360, r12
	mov	r2, r15
	cmp	#-28360, r12
	jeq	.LBB0_12
.Ltmp43:
; %bb.11:
	.loc	2 0 47 is_stmt 0                ; ./scalar_impl.h:0:47
	mov	#1, r12
	bic	r15, r12
	jmp	.LBB0_13
.Ltmp44:
.LBB0_12:
	mov	#1, r12
	bic	r13, r12
.Ltmp45:
.LBB0_13:
	.loc	2 78 40 is_stmt 1               ; ./scalar_impl.h:78:40
	mov	30(r1), r13
.Ltmp46:
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	mov	r13, r15
	sub	r12, r15
	.loc	2 66 41 is_stmt 0               ; ./scalar_impl.h:66:41
	mov	r15, r11
	add	#18658, r11
.Ltmp47:
	cmp	r15, r11
	mov	r2, r15
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	cmp	r12, r13
	mov	r2, r11
.Ltmp48:
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	mov	#1, r13
.Ltmp49:
	bic	r15, r13
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	mov	#1, r12
	bic	r11, r12
.Ltmp50:
	.loc	2 78 40 is_stmt 1               ; ./scalar_impl.h:78:40
	mov	32(r1), r15
.Ltmp51:
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	mov	r15, r10
	sub	r12, r10
	.loc	2 66 41 is_stmt 0               ; ./scalar_impl.h:66:41
	mov	r10, r9
.Ltmp52:
	add	r13, r9
	add	#17552, r9
.Ltmp53:
	cmp	r10, r9
	mov	r2, r11
	cmp	r10, r9
	jeq	.LBB0_15
.Ltmp54:
; %bb.14:
	.loc	2 0 41                          ; ./scalar_impl.h:0:41
	mov	#1, r13
	bic	r11, r13
.Ltmp55:
.LBB0_15:
	clr	r5
.Ltmp56:
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	tst	r15
	jeq	.LBB0_17
.Ltmp57:
; %bb.16:
	.loc	2 0 29                          ; ./scalar_impl.h:0:29
	clr	r12
.Ltmp58:
.LBB0_17:
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	mov	r12, r15
.Ltmp59:
	inv	r15
	add	r15, r13
.Ltmp60:
	cmp	r15, r13
	mov	r2, r13
.Ltmp61:
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	clr	r15
	sub	r12, r15
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	tst	r15
	mov	r2, r15
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	tst	r12
	mov	r2, r12
	rra	r12
	mov	#1, r11
	bic	r12, r11
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	rra	r15
	and	#1, r15
	add	r11, r15
	mov	#1, r12
	bic	r13, r12
	sub	r15, r12
.Ltmp62:
	.loc	2 68 16 is_stmt 1               ; ./scalar_impl.h:68:16
	swpb	r12
.Ltmp63:
	mov.b	r12, r12
	clrc
	rrc	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
.Ltmp64:
	.loc	2 65 61                         ; ./scalar_impl.h:65:61
	bis	#18350, r12
.Ltmp65:
	.loc	2 66 47                         ; ./scalar_impl.h:66:47
	cmp	r12, 34(r1)
	mov	r2, r13
.Ltmp66:
	.loc	2 78 40                         ; ./scalar_impl.h:78:40
	mov	36(r1), r12
.Ltmp67:
	.loc	2 66 47                         ; ./scalar_impl.h:66:47
	cmp	#-30308, r12
	mov	r2, r15
	cmp	#-30308, r12
	jeq	.LBB0_19
.Ltmp68:
; %bb.18:
	.loc	2 0 47 is_stmt 0                ; ./scalar_impl.h:0:47
	mov	#1, r12
	bic	r15, r12
	jmp	.LBB0_20
.Ltmp69:
.LBB0_19:
	mov	#1, r12
	bic	r13, r12
.Ltmp70:
.LBB0_20:
	.loc	2 78 40 is_stmt 1               ; ./scalar_impl.h:78:40
	mov	38(r1), r13
.Ltmp71:
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	mov	r13, r15
	sub	r12, r15
	.loc	2 66 41 is_stmt 0               ; ./scalar_impl.h:66:41
	mov	r15, r11
	add	#13896, r11
.Ltmp72:
	cmp	r15, r11
	mov	r2, r15
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	cmp	r12, r13
	mov	r2, r11
.Ltmp73:
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	mov	#1, r13
.Ltmp74:
	bic	r15, r13
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	mov	#1, r12
	bic	r11, r12
.Ltmp75:
	.loc	2 78 40 is_stmt 1               ; ./scalar_impl.h:78:40
	mov	40(r1), r15
.Ltmp76:
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	mov	r15, r10
	sub	r12, r10
	.loc	2 66 41 is_stmt 0               ; ./scalar_impl.h:66:41
	mov	r10, r9
	add	r13, r9
	add	#-15286, r9
.Ltmp77:
	cmp	r10, r9
	mov	r2, r11
	cmp	r10, r9
	jeq	.LBB0_22
.Ltmp78:
; %bb.21:
	.loc	2 0 41                          ; ./scalar_impl.h:0:41
	mov	#1, r13
	bic	r11, r13
.Ltmp79:
.LBB0_22:
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	tst	r15
	jeq	.LBB0_24
.Ltmp80:
; %bb.23:
	.loc	2 0 29                          ; ./scalar_impl.h:0:29
	clr	r12
.Ltmp81:
.LBB0_24:
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	mov	r12, r15
.Ltmp82:
	inv	r15
	add	r15, r13
.Ltmp83:
	cmp	r15, r13
	mov	r2, r13
.Ltmp84:
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	clr	r15
	sub	r12, r15
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	tst	r15
	mov	r2, r15
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	tst	r12
	mov	r2, r12
	rra	r12
	mov	#1, r11
	bic	r12, r11
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	rra	r15
	and	#1, r15
	add	r11, r15
	mov	#1, r12
	bic	r13, r12
	sub	r15, r12
.Ltmp85:
	.loc	2 68 16 is_stmt 1               ; ./scalar_impl.h:68:16
	swpb	r12
.Ltmp86:
	mov.b	r12, r12
	clrc
	rrc	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
.Ltmp87:
	.loc	2 65 61                         ; ./scalar_impl.h:65:61
	bis	#-23088, r12
.Ltmp88:
	.loc	2 66 47                         ; ./scalar_impl.h:66:47
	cmp	r12, 42(r1)
	mov	r2, r13
.Ltmp89:
	.loc	2 78 40                         ; ./scalar_impl.h:78:40
	mov	44(r1), r12
.Ltmp90:
	.loc	2 66 47                         ; ./scalar_impl.h:66:47
	cmp	#-2295, r12
	mov	r2, r15
	cmp	#-2295, r12
	jeq	.LBB0_26
.Ltmp91:
; %bb.25:
	.loc	2 0 47 is_stmt 0                ; ./scalar_impl.h:0:47
	mov	#1, r12
	bic	r15, r12
	jmp	.LBB0_27
.Ltmp92:
.LBB0_26:
	mov	#1, r12
	bic	r13, r12
.Ltmp93:
.LBB0_27:
	.loc	2 78 40 is_stmt 1               ; ./scalar_impl.h:78:40
	mov	46(r1), r13
.Ltmp94:
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	mov	r13, r15
	sub	r12, r15
	.loc	2 66 41 is_stmt 0               ; ./scalar_impl.h:66:41
	mov	r15, r11
	add	#-328, r11
.Ltmp95:
	cmp	r15, r11
	mov	r2, r15
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	cmp	r12, r13
	mov	r2, r11
.Ltmp96:
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	mov	#1, r13
.Ltmp97:
	bic	r15, r13
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	mov	#1, r12
	bic	r11, r12
.Ltmp98:
	.loc	2 78 40 is_stmt 1               ; ./scalar_impl.h:78:40
	mov	48(r1), r15
.Ltmp99:
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	mov	r15, r10
	sub	r12, r10
	.loc	2 66 41 is_stmt 0               ; ./scalar_impl.h:66:41
	mov	r10, r9
.Ltmp100:
	add	r13, r9
	add	#-32717, r9
.Ltmp101:
	cmp	r10, r9
	mov	r2, r11
	cmp	r10, r9
	jeq	.LBB0_29
.Ltmp102:
; %bb.28:
	.loc	2 0 41                          ; ./scalar_impl.h:0:41
	mov	#1, r13
	bic	r11, r13
.Ltmp103:
.LBB0_29:
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	tst	r15
	jeq	.LBB0_31
.Ltmp104:
; %bb.30:
	.loc	2 0 29                          ; ./scalar_impl.h:0:29
	clr	r12
.Ltmp105:
.LBB0_31:
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	mov	r12, r15
.Ltmp106:
	inv	r15
	add	r15, r13
.Ltmp107:
	cmp	r15, r13
	mov	r2, r13
.Ltmp108:
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	clr	r15
	sub	r12, r15
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	tst	r15
	mov	r2, r15
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	tst	r12
	mov	r2, r12
	rra	r12
	mov	#1, r11
	bic	r12, r11
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	rra	r15
	and	#1, r15
	add	r11, r15
	mov	#1, r12
	bic	r13, r12
	sub	r15, r12
.Ltmp109:
	.loc	2 68 16 is_stmt 1               ; ./scalar_impl.h:68:16
	swpb	r12
.Ltmp110:
	mov.b	r12, r12
	clrc
	rrc	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
.Ltmp111:
	.loc	2 65 61                         ; ./scalar_impl.h:65:61
	mov	r12, r13
	add	#-27029, r13
	cmp	r12, r13
	mov	r2, r12
.Ltmp112:
	.loc	2 66 47                         ; ./scalar_impl.h:66:47
	cmp	r13, 50(r1)
	mov	r2, r11
	.loc	2 65 61                         ; ./scalar_impl.h:65:61
	mov	#1, r13
	bic	r12, r13
.Ltmp113:
	.loc	2 78 40                         ; ./scalar_impl.h:78:40
	mov	52(r1), r12
.Ltmp114:
	.loc	2 65 61                         ; ./scalar_impl.h:65:61
	mov	r13, r15
	add	#-16593, r15
	.loc	2 66 47                         ; ./scalar_impl.h:66:47
	cmp	r15, r12
	mov	r2, r10
	cmp	r15, r12
	jeq	.LBB0_33
.Ltmp115:
; %bb.32:
	.loc	2 0 47 is_stmt 0                ; ./scalar_impl.h:0:47
	mov	#1, r12
.Ltmp116:
	bic	r10, r12
	.loc	2 65 61 is_stmt 1               ; ./scalar_impl.h:65:61
	tst	r15
	jne	.LBB0_34
	jmp	.LBB0_35
.Ltmp117:
.LBB0_33:
	.loc	2 0 61 is_stmt 0                ; ./scalar_impl.h:0:61
	mov	#1, r12
.Ltmp118:
	bic	r11, r12
	.loc	2 65 61                         ; ./scalar_impl.h:65:61
	tst	r15
	jeq	.LBB0_35
.Ltmp119:
.LBB0_34:
	.loc	2 0 61                          ; ./scalar_impl.h:0:61
	clr	r13
.Ltmp120:
.LBB0_35:
	.loc	2 66 47 is_stmt 1               ; ./scalar_impl.h:66:47
	tst	r13
	mov	r2, r15
	tst	r13
	jeq	.LBB0_37
.Ltmp121:
; %bb.36:
	.loc	2 0 47 is_stmt 0                ; ./scalar_impl.h:0:47
	rra	r15
	mov	#1, r12
	bic	r15, r12
.Ltmp122:
.LBB0_37:
	.loc	2 78 40 is_stmt 1               ; ./scalar_impl.h:78:40
	mov	54(r1), r13
.Ltmp123:
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	mov	r13, r15
	sub	r12, r15
	.loc	2 66 41 is_stmt 0               ; ./scalar_impl.h:66:41
	mov	r15, r11
	add	#30845, r11
.Ltmp124:
	cmp	r15, r11
	mov	r2, r15
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	cmp	r12, r13
	mov	r2, r11
.Ltmp125:
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	mov	#1, r13
.Ltmp126:
	bic	r15, r13
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	mov	#1, r12
	bic	r11, r12
.Ltmp127:
	.loc	2 78 40 is_stmt 1               ; ./scalar_impl.h:78:40
	mov	56(r1), r15
.Ltmp128:
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	mov	r15, r10
	sub	r12, r10
	.loc	2 66 41 is_stmt 0               ; ./scalar_impl.h:66:41
	mov	r10, r9
.Ltmp129:
	add	r13, r9
	add	#-20871, r9
.Ltmp130:
	cmp	r10, r9
	mov	r2, r11
	cmp	r10, r9
	jeq	.LBB0_39
.Ltmp131:
; %bb.38:
	.loc	2 0 41                          ; ./scalar_impl.h:0:41
	mov	#1, r13
	bic	r11, r13
.Ltmp132:
.LBB0_39:
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	tst	r15
	jeq	.LBB0_41
.Ltmp133:
; %bb.40:
	.loc	2 0 29                          ; ./scalar_impl.h:0:29
	clr	r12
.Ltmp134:
.LBB0_41:
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	mov	r12, r15
.Ltmp135:
	inv	r15
	add	r15, r13
.Ltmp136:
	cmp	r15, r13
	mov	r2, r13
.Ltmp137:
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	clr	r15
	sub	r12, r15
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	tst	r15
	mov	r2, r15
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	tst	r12
	mov	r2, r12
	rra	r12
	mov	#1, r11
	bic	r12, r11
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	rra	r15
	and	#1, r15
	add	r11, r15
	mov	#1, r12
	bic	r13, r12
	sub	r15, r12
.Ltmp138:
	.loc	2 68 16 is_stmt 1               ; ./scalar_impl.h:68:16
	swpb	r12
.Ltmp139:
	mov.b	r12, r12
	clrc
	rrc	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
.Ltmp140:
	.loc	2 65 61                         ; ./scalar_impl.h:65:61
	bis	#-6, r12
.Ltmp141:
	.loc	2 66 47                         ; ./scalar_impl.h:66:47
	cmp	r12, 58(r1)
	mov	r2, r13
.Ltmp142:
	.loc	2 78 40                         ; ./scalar_impl.h:78:40
	mov	60(r1), r12
.Ltmp143:
	.loc	2 66 47                         ; ./scalar_impl.h:66:47
	cmp	#-1, r12
	mov	r2, r15
	cmp	#-1, r12
	jeq	.LBB0_43
.Ltmp144:
; %bb.42:
	.loc	2 0 47 is_stmt 0                ; ./scalar_impl.h:0:47
	rra	r15
	mov	#1, r12
	bic	r15, r12
	jmp	.LBB0_44
.Ltmp145:
.LBB0_43:
	mov	#1, r12
	bic	r13, r12
.Ltmp146:
.LBB0_44:
	.loc	2 78 40 is_stmt 1               ; ./scalar_impl.h:78:40
	mov	62(r1), r13
.Ltmp147:
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	cmp	r12, r13
	mov	r2, r15
	sub	r12, r13
.Ltmp148:
	.loc	2 66 41 is_stmt 0               ; ./scalar_impl.h:66:41
	inc	r13
.Ltmp149:
	tst	r13
	mov	r2, r11
	rra	r11
	and	#1, r11
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	mov	#1, r12
	bic	r15, r12
.Ltmp150:
	.loc	2 78 40 is_stmt 1               ; ./scalar_impl.h:78:40
	mov	64(r1), r15
.Ltmp151:
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	mov	r15, r10
	sub	r12, r10
	.loc	2 66 41 is_stmt 0               ; ./scalar_impl.h:66:41
	add	r11, r10
.Ltmp152:
	bis	r13, r10
.Ltmp153:
	tst	r10
	mov	r2, r13
.Ltmp154:
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	tst	r15
	jeq	.LBB0_46
.Ltmp155:
; %bb.45:
	.loc	2 0 29                          ; ./scalar_impl.h:0:29
	clr	r12
.Ltmp156:
.LBB0_46:
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	rra	r13
	and	#1, r13
	mov	r12, r15
.Ltmp157:
	inv	r15
	add	r15, r13
.Ltmp158:
	cmp	r15, r13
	mov	r2, r13
.Ltmp159:
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	clr	r15
	sub	r12, r15
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	tst	r15
	mov	r2, r15
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	tst	r12
	mov	r2, r12
	rra	r12
	mov	#1, r11
	bic	r12, r11
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	rra	r15
	and	#1, r15
	add	r11, r15
	mov	#1, r12
	bic	r13, r12
	sub	r15, r12
.Ltmp160:
	.loc	2 68 16 is_stmt 1               ; ./scalar_impl.h:68:16
	swpb	r12
.Ltmp161:
	mov.b	r12, r12
	clrc
	rrc	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
.Ltmp162:
	.loc	2 65 61                         ; ./scalar_impl.h:65:61
	mov	r12, r13
	add	#-1, r13
	.loc	2 66 47                         ; ./scalar_impl.h:66:47
	cmp	r13, 66(r1)
	mov	r2, r15
	.loc	2 65 61                         ; ./scalar_impl.h:65:61
	tst	r12
	mov	r2, r13
	rra	r13
	and	#1, r13
	clr	r10
	sub	r13, r10
.Ltmp163:
	.loc	2 78 40                         ; ./scalar_impl.h:78:40
	mov	68(r1), r13
.Ltmp164:
	.loc	2 66 47                         ; ./scalar_impl.h:66:47
	cmp	r10, r13
	mov	r2, r11
	cmp	r10, r13
	jeq	.LBB0_48
.Ltmp165:
; %bb.47:
	.loc	2 0 47 is_stmt 0                ; ./scalar_impl.h:0:47
	mov	#1, r13
.Ltmp166:
	bic	r11, r13
	jmp	.LBB0_49
.Ltmp167:
.LBB0_48:
	mov	#1, r13
.Ltmp168:
	bic	r15, r13
.Ltmp169:
.LBB0_49:
	.loc	2 65 61 is_stmt 1               ; ./scalar_impl.h:65:61
	tst	r12
	mov	r2, r15
	.loc	2 66 47                         ; ./scalar_impl.h:66:47
	tst	r12
	jeq	.LBB0_51
.Ltmp170:
; %bb.50:
	.loc	2 0 47 is_stmt 0                ; ./scalar_impl.h:0:47
	rra	r15
	mov	#1, r13
	bic	r15, r13
.Ltmp171:
.LBB0_51:
	.loc	2 78 40 is_stmt 1               ; ./scalar_impl.h:78:40
	mov	70(r1), r15
.Ltmp172:
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	cmp	r13, r15
	mov	r2, r11
	sub	r13, r15
.Ltmp173:
	.loc	2 66 41 is_stmt 0               ; ./scalar_impl.h:66:41
	inc	r15
.Ltmp174:
	tst	r15
	mov	r2, r13
	rra	r13
	and	#1, r13
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	mov	#1, r12
.Ltmp175:
	bic	r11, r12
.Ltmp176:
	.loc	2 78 40 is_stmt 1               ; ./scalar_impl.h:78:40
	mov	72(r1), r11
.Ltmp177:
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	mov	r11, r10
	sub	r12, r10
	.loc	2 66 41 is_stmt 0               ; ./scalar_impl.h:66:41
	add	r13, r10
.Ltmp178:
	bis	r15, r10
.Ltmp179:
	tst	r10
	mov	r2, r13
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	tst	r11
	jeq	.LBB0_53
.Ltmp180:
; %bb.52:
	.loc	2 0 29                          ; ./scalar_impl.h:0:29
	clr	r12
.Ltmp181:
.LBB0_53:
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	rra	r13
	and	#1, r13
	mov	r12, r15
.Ltmp182:
	inv	r15
	add	r15, r13
.Ltmp183:
	cmp	r15, r13
	mov	r2, r13
.Ltmp184:
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	clr	r15
	sub	r12, r15
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	tst	r15
	mov	r2, r15
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	tst	r12
	mov	r2, r12
	rra	r12
	mov	#1, r11
.Ltmp185:
	bic	r12, r11
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	rra	r15
	and	#1, r15
	add	r11, r15
	mov	#1, r12
	bic	r13, r12
	sub	r15, r12
.Ltmp186:
	.loc	2 68 16 is_stmt 1               ; ./scalar_impl.h:68:16
	swpb	r12
.Ltmp187:
	mov.b	r12, r12
	clrc
	rrc	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
.Ltmp188:
	.loc	2 65 61                         ; ./scalar_impl.h:65:61
	mov	r12, r13
	add	#-1, r13
	.loc	2 66 47                         ; ./scalar_impl.h:66:47
	cmp	r13, 74(r1)
	mov	r2, r15
	.loc	2 65 61                         ; ./scalar_impl.h:65:61
	tst	r12
	mov	r2, r13
	rra	r13
	and	#1, r13
	clr	r10
	sub	r13, r10
.Ltmp189:
	.loc	2 78 40                         ; ./scalar_impl.h:78:40
	mov	76(r1), r13
.Ltmp190:
	.loc	2 66 47                         ; ./scalar_impl.h:66:47
	cmp	r10, r13
	mov	r2, r11
	cmp	r10, r13
	jeq	.LBB0_55
.Ltmp191:
; %bb.54:
	.loc	2 0 47 is_stmt 0                ; ./scalar_impl.h:0:47
	mov	#1, r13
.Ltmp192:
	bic	r11, r13
	jmp	.LBB0_56
.Ltmp193:
.LBB0_55:
	mov	#1, r13
.Ltmp194:
	bic	r15, r13
.Ltmp195:
.LBB0_56:
	.loc	2 65 61 is_stmt 1               ; ./scalar_impl.h:65:61
	tst	r12
	mov	r2, r15
	.loc	2 66 47                         ; ./scalar_impl.h:66:47
	tst	r12
	jeq	.LBB0_58
.Ltmp196:
; %bb.57:
	.loc	2 0 47 is_stmt 0                ; ./scalar_impl.h:0:47
	rra	r15
	mov	#1, r13
	bic	r15, r13
.Ltmp197:
.LBB0_58:
	.loc	2 78 40 is_stmt 1               ; ./scalar_impl.h:78:40
	mov	78(r1), r15
.Ltmp198:
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	cmp	r13, r15
	mov	r2, r11
	sub	r13, r15
.Ltmp199:
	.loc	2 66 41 is_stmt 0               ; ./scalar_impl.h:66:41
	inc	r15
.Ltmp200:
	tst	r15
	mov	r2, r13
	rra	r13
	and	#1, r13
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	mov	#1, r12
.Ltmp201:
	bic	r11, r12
.Ltmp202:
	.loc	2 78 40 is_stmt 1               ; ./scalar_impl.h:78:40
	mov	80(r1), r11
.Ltmp203:
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	mov	r11, r10
	sub	r12, r10
	.loc	2 66 41 is_stmt 0               ; ./scalar_impl.h:66:41
	add	r13, r10
.Ltmp204:
	bis	r15, r10
.Ltmp205:
	tst	r10
	mov	r2, r13
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	tst	r11
	jeq	.LBB0_60
.Ltmp206:
; %bb.59:
	.loc	2 0 29                          ; ./scalar_impl.h:0:29
	clr	r12
.Ltmp207:
.LBB0_60:
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	rra	r13
	and	#1, r13
	mov	r12, r15
.Ltmp208:
	inv	r15
	add	r15, r13
.Ltmp209:
	cmp	r15, r13
	mov	r2, r13
.Ltmp210:
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	clr	r15
	sub	r12, r15
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	tst	r15
	mov	r2, r15
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	tst	r12
	mov	r2, r12
	rra	r12
	mov	#1, r11
.Ltmp211:
	bic	r12, r11
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	rra	r15
	and	#1, r15
	add	r11, r15
	mov	#1, r12
	bic	r13, r12
	sub	r15, r12
.Ltmp212:
	.loc	2 68 16 is_stmt 1               ; ./scalar_impl.h:68:16
	swpb	r12
.Ltmp213:
	mov.b	r12, r12
	clrc
	rrc	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
.Ltmp214:
	.loc	2 65 61                         ; ./scalar_impl.h:65:61
	mov	r12, r13
	add	#-1, r13
	.loc	2 66 47                         ; ./scalar_impl.h:66:47
	cmp	r13, 82(r1)
	mov	r2, r15
	.loc	2 65 61                         ; ./scalar_impl.h:65:61
	tst	r12
	mov	r2, r13
	rra	r13
	and	#1, r13
	clr	r10
	sub	r13, r10
.Ltmp215:
	.loc	2 78 40                         ; ./scalar_impl.h:78:40
	mov	84(r1), r13
.Ltmp216:
	.loc	2 66 47                         ; ./scalar_impl.h:66:47
	cmp	r10, r13
	mov	r2, r11
	cmp	r10, r13
	jeq	.LBB0_62
.Ltmp217:
; %bb.61:
	.loc	2 0 47 is_stmt 0                ; ./scalar_impl.h:0:47
	mov	#1, r13
.Ltmp218:
	bic	r11, r13
	jmp	.LBB0_63
.Ltmp219:
.LBB0_62:
	mov	#1, r13
.Ltmp220:
	bic	r15, r13
.Ltmp221:
.LBB0_63:
	.loc	2 65 61 is_stmt 1               ; ./scalar_impl.h:65:61
	tst	r12
	mov	r2, r15
	.loc	2 66 47                         ; ./scalar_impl.h:66:47
	tst	r12
	jeq	.LBB0_65
.Ltmp222:
; %bb.64:
	.loc	2 0 47 is_stmt 0                ; ./scalar_impl.h:0:47
	rra	r15
	mov	#1, r13
	bic	r15, r13
.Ltmp223:
.LBB0_65:
	.loc	2 78 40 is_stmt 1               ; ./scalar_impl.h:78:40
	mov	86(r1), r15
.Ltmp224:
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	cmp	r13, r15
	mov	r2, r11
	sub	r13, r15
.Ltmp225:
	.loc	2 66 41 is_stmt 0               ; ./scalar_impl.h:66:41
	inc	r15
.Ltmp226:
	tst	r15
	mov	r2, r13
	rra	r13
	and	#1, r13
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	mov	#1, r12
.Ltmp227:
	bic	r11, r12
.Ltmp228:
	.loc	2 78 40 is_stmt 1               ; ./scalar_impl.h:78:40
	mov	88(r1), r11
.Ltmp229:
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	mov	r11, r10
	sub	r12, r10
	.loc	2 66 41 is_stmt 0               ; ./scalar_impl.h:66:41
	add	r13, r10
.Ltmp230:
	bis	r15, r10
.Ltmp231:
	tst	r10
	mov	r2, r13
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	tst	r11
	jeq	.LBB0_67
.Ltmp232:
; %bb.66:
	.loc	2 0 29                          ; ./scalar_impl.h:0:29
	clr	r12
.Ltmp233:
.LBB0_67:
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	rra	r13
	and	#1, r13
	mov	r12, r15
.Ltmp234:
	inv	r15
	add	r15, r13
.Ltmp235:
	cmp	r15, r13
	mov	r2, r13
.Ltmp236:
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	clr	r15
	sub	r12, r15
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	tst	r15
	mov	r2, r15
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	tst	r12
	mov	r2, r12
	rra	r12
	mov	#1, r11
.Ltmp237:
	bic	r12, r11
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	rra	r15
	and	#1, r15
	add	r11, r15
	mov	#1, r12
	bic	r13, r12
	sub	r15, r12
.Ltmp238:
	.loc	2 68 16 is_stmt 1               ; ./scalar_impl.h:68:16
	swpb	r12
.Ltmp239:
	mov.b	r12, r12
	clrc
	rrc	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
.Ltmp240:
	.loc	2 65 61                         ; ./scalar_impl.h:65:61
	mov	r12, r11
	add	#511, r11
	cmp	r12, r11
	mov	#1, r13
	bic	r2, r13
.Ltmp241:
	.loc	2 78 40                         ; ./scalar_impl.h:78:40
	mov	92(r1), r15
.Ltmp242:
	.loc	2 66 47                         ; ./scalar_impl.h:66:47
	cmp	r13, r15
	mov	r2, r10
	cmp	r11, 90(r1)
	mov	r2, r9
	cmp	r13, r15
	jeq	.LBB0_69
.Ltmp243:
; %bb.68:
	.loc	2 0 47 is_stmt 0                ; ./scalar_impl.h:0:47
	mov	#1, r15
.Ltmp244:
	bic	r10, r15
	.loc	2 65 61 is_stmt 1               ; ./scalar_impl.h:65:61
	cmp	r12, r11
	jlo	.LBB0_70
	jmp	.LBB0_71
.Ltmp245:
.LBB0_69:
	.loc	2 0 61 is_stmt 0                ; ./scalar_impl.h:0:61
	mov	#1, r15
.Ltmp246:
	bic	r9, r15
	.loc	2 65 61                         ; ./scalar_impl.h:65:61
	cmp	r12, r11
	jhs	.LBB0_71
.Ltmp247:
.LBB0_70:
	.loc	2 0 61                          ; ./scalar_impl.h:0:61
	clr	r13
.Ltmp248:
.LBB0_71:
	.loc	2 66 47 is_stmt 1               ; ./scalar_impl.h:66:47
	tst	r13
	mov	r2, r12
.Ltmp249:
	tst	r13
	jeq	.LBB0_73
.Ltmp250:
; %bb.72:
	.loc	2 0 47 is_stmt 0                ; ./scalar_impl.h:0:47
	rra	r12
	mov	#1, r15
	bic	r12, r15
.Ltmp251:
.LBB0_73:
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	cmp	r15, 94(r1)
	mov	r2, r13
	tst	96(r1)
	jeq	.LBB0_75
.Ltmp252:
; %bb.74:
	.loc	2 0 41                          ; ./scalar_impl.h:0:41
	clr	r12
	jmp	.LBB0_76
.Ltmp253:
.LBB0_75:
	mov	#1, r12
	bic	r13, r12
.Ltmp254:
.LBB0_76:
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	tst	r12
	mov	r2, r12
	rra	r12
	mov	#1, r13
	bic	r12, r13
.Ltmp255:
	.loc	2 80 12 is_stmt 1               ; ./scalar_impl.h:80:12
	add	#-1, r13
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
.Ltmp256:
	.loc	2 0 12 is_stmt 0                ; ./scalar_impl.h:0:12
	mov	r13, 0(r1)                      ; 2-byte Folded Spill
.Ltmp257:
	.loc	2 91 18 is_stmt 1               ; ./scalar_impl.h:91:18
	mov	r13, 98(r1)
	.loc	2 92 32                         ; ./scalar_impl.h:92:32
	mov	98(r1), r13
	.loc	2 92 22 is_stmt 0               ; ./scalar_impl.h:92:22
	mov	r13, r10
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
.Ltmp258:
	.loc	2 0 22                          ; ./scalar_impl.h:0:22
	mov	r13, r12
	bis	r8, r12
	tst	r12
	mov	r2, r12
	.loc	2 92 21                         ; ./scalar_impl.h:92:21
	mov.b	r10, r10
	clrc
	rrc	r10
	rra	r10
	mov	r13, r9
	tst	r13
	mov	r2, r13
	rra	r13
	mov	#1, r15
	bic	r13, r15
	rra	r10
	tst	r8
	mov	r2, r11
	rra	r11
	mov	#1, r13
	bic	r11, r13
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	mov	r8, r7
	tst	r8
	mov	r15, r11
	jeq	.LBB0_78
.Ltmp259:
; %bb.77:
	.loc	2 0 21                          ; ./scalar_impl.h:0:21
	mov	r13, r11
.Ltmp260:
.LBB0_78:
	mov	r10, r8
	.loc	2 92 21                         ; ./scalar_impl.h:92:21
	cmp	r11, r8
	mov	#1, r10
	bic	r2, r10
	rra	r12
	and	#1, r12
	cmp	r12, r7
	bic	r2, r14
	mov	r8, r6
.Ltmp261:
	sub	r13, r6
	sub	r11, r8
.Ltmp262:
	.loc	2 0 21                          ; ./scalar_impl.h:0:21
	mov	r8, 14(r1)                      ; 2-byte Folded Spill
.Ltmp263:
	.loc	2 92 21                         ; ./scalar_impl.h:92:21
	sub	r10, r6
.Ltmp264:
	.loc	2 0 21                          ; ./scalar_impl.h:0:21
	mov	r6, 10(r1)                      ; 2-byte Folded Spill
.Ltmp265:
	tst	r9
	mov	r2, r13
	rra	r13
	and	#1, r13
	mov	r7, r11
	sub	r13, r11
	mov	r11, 8(r1)                      ; 2-byte Folded Spill
	.loc	2 92 21                         ; ./scalar_impl.h:92:21
	add	r7, r15
	mov	r7, r13
	sub	r12, r13
	mov	r13, 6(r1)                      ; 2-byte Folded Spill
	sub	r14, r7
	mov	r7, 12(r1)                      ; 2-byte Folded Spill
	clr	r12
	sub	r15, r12
.Ltmp266:
	.loc	2 0 21                          ; ./scalar_impl.h:0:21
	mov	r12, 4(r1)                      ; 2-byte Folded Spill
.Ltmp267:
	.loc	2 92 21                         ; ./scalar_impl.h:92:21
	clr	r12
	sub	r9, r12
.Ltmp268:
	.loc	2 0 21                          ; ./scalar_impl.h:0:21
	mov	r12, 2(r1)                      ; 2-byte Folded Spill
.Ltmp269:
	add	#-1, r9
	mov	r9, 16(r1)                      ; 2-byte Folded Spill
	clr	r4
	clr	r14
	clr	r10
	jmp	.LBB0_80
.Ltmp270:
.LBB0_79:                               ;   in Loop: Header=BB0_80 Depth=1
	.loc	2 100 0 is_stmt 1               ; ./scalar_impl.h:100:0
	mov	6(r1), r13                      ; 2-byte Folded Reload
	and	r13, r5
.Ltmp271:
	mov	12(r1), r13                     ; 2-byte Folded Reload
	and	r13, r14
.Ltmp272:
	.loc	2 100 37 is_stmt 0              ; ./scalar_impl.h:100:37
	mov	10(r1), r13                     ; 2-byte Folded Reload
	and	r13, r8
.Ltmp273:
	.loc	2 100 29                        ; ./scalar_impl.h:100:29
	bis	r14, r8
	.loc	2 100 37                        ; ./scalar_impl.h:100:37
	mov	14(r1), r13                     ; 2-byte Folded Reload
	and	r13, r7
	.loc	2 100 29                        ; ./scalar_impl.h:100:29
	bis	r5, r7
	.loc	2 100 14                        ; ./scalar_impl.h:100:14
	mov	r7, 4(r11)
	mov	r8, 6(r11)
.Ltmp274:
	.loc	2 66 29 is_stmt 1               ; ./scalar_impl.h:66:29
	tst	r9
	mov	r2, r13
	.loc	2 66 41 is_stmt 0               ; ./scalar_impl.h:66:41
	mov	r10, r14
	sub	r9, r14
	add	r14, r12
.Ltmp275:
	cmp	r14, r12
	mov	r2, r12
.Ltmp276:
	cmp	r10, r14
	mov	r2, r14
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	rra	r13
	mov	#1, r15
	bic	r13, r15
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	sub	r15, r10
	mov	#1, r4
	bic	r14, r4
	mov	#1, r13
	bic	r12, r13
	add	r10, r4
	add	r13, r4
.Ltmp277:
	.loc	2 68 16 is_stmt 1               ; ./scalar_impl.h:68:16
	swpb	r4
.Ltmp278:
	sxt	r4
	rra	r4
	rra	r4
	rra	r4
	rra	r4
	rra	r4
	rra	r4
	rra	r4
.Ltmp279:
	.loc	2 0 16 is_stmt 0                ; ./scalar_impl.h:0:16
	mov	24(r1), r5                      ; 2-byte Folded Reload
.Ltmp280:
	.loc	2 96 19 is_stmt 1               ; ./scalar_impl.h:96:19
	add	#8, r5
.Ltmp281:
	.loc	2 96 5 is_stmt 0                ; ./scalar_impl.h:96:5
	cmp	#72, r5
	mov	r4, r14
	mov	r4, r10
	jeq	.LBB0_88
.Ltmp282:
.LBB0_80:                               ; =>This Inner Loop Header: Depth=1
	.loc	2 0 5                           ; ./scalar_impl.h:0:5
	mov	r1, r11
	add	#26, r11
.Ltmp283:
	.loc	2 97 23 is_stmt 1               ; ./scalar_impl.h:97:23
	add	r5, r11
	mov	0(r11), r8
.Ltmp284:
	.loc	2 65 61                         ; ./scalar_impl.h:65:61
	add	r8, r4
	cmp	r8, r4
	mov	#1, r7
	bic	r2, r7
.Ltmp285:
	.loc	2 97 23                         ; ./scalar_impl.h:97:23
	mov	2(r11), r15
.Ltmp286:
	.loc	2 65 61                         ; ./scalar_impl.h:65:61
	mov	r14, r12
.Ltmp287:
	add	r15, r12
	add	r7, r12
	cmp	r15, r12
	mov	r2, r13
	cmp	r15, r12
	jeq	.LBB0_82
.Ltmp288:
; %bb.81:                               ;   in Loop: Header=BB0_80 Depth=1
	.loc	2 0 61 is_stmt 0                ; ./scalar_impl.h:0:61
	mov	#1, r7
	bic	r13, r7
.Ltmp289:
.LBB0_82:                               ;   in Loop: Header=BB0_80 Depth=1
	.loc	2 99 43 is_stmt 1               ; ./scalar_impl.h:99:43
	mov	p521_sc_n+2(r5), r6
.Ltmp290:
	.loc	2 65 61                         ; ./scalar_impl.h:65:61
	cmp	r6, r12
	mov	r2, 22(r1)                      ; 2-byte Folded Spill
	mov	r5, 24(r1)                      ; 2-byte Folded Spill
.Ltmp291:
	.loc	2 99 43                         ; ./scalar_impl.h:99:43
	mov	p521_sc_n(r5), r5
.Ltmp292:
	.loc	2 65 61                         ; ./scalar_impl.h:65:61
	cmp	r5, r4
.Ltmp293:
	mov	#1, r13
	bic	r2, r13
	cmp	r6, r12
	mov	r13, r9
	jeq	.LBB0_84
.Ltmp294:
; %bb.83:                               ;   in Loop: Header=BB0_80 Depth=1
	.loc	2 0 61 is_stmt 0                ; ./scalar_impl.h:0:61
	mov	#1, r9
	mov	r13, 20(r1)                     ; 2-byte Folded Spill
	mov	22(r1), r13                     ; 2-byte Folded Reload
	bic	r13, r9
	mov	20(r1), r13                     ; 2-byte Folded Reload
.Ltmp295:
.LBB0_84:                               ;   in Loop: Header=BB0_80 Depth=1
	.loc	2 65 61                         ; ./scalar_impl.h:65:61
	add	r14, r7
	cmp	r9, r7
	mov	r2, 22(r1)                      ; 2-byte Folded Spill
	cmp	r14, r7
	mov	r2, 20(r1)                      ; 2-byte Folded Spill
.Ltmp296:
	.loc	2 100 20 is_stmt 1              ; ./scalar_impl.h:100:20
	mov	16(r1), r14                     ; 2-byte Folded Reload
	and	r14, r8
.Ltmp297:
	.loc	2 65 61                         ; ./scalar_impl.h:65:61
	sub	r5, r4
.Ltmp298:
	.loc	2 100 37                        ; ./scalar_impl.h:100:37
	mov	2(r1), r14                      ; 2-byte Folded Reload
	and	r14, r4
.Ltmp299:
	.loc	2 65 61                         ; ./scalar_impl.h:65:61
	sub	r6, r12
.Ltmp300:
	.loc	2 100 29                        ; ./scalar_impl.h:100:29
	bis	r8, r4
	.loc	2 97 23                         ; ./scalar_impl.h:97:23
	mov	6(r11), r14
.Ltmp301:
	.loc	2 0 23 is_stmt 0                ; ./scalar_impl.h:0:23
	mov	24(r1), r9                      ; 2-byte Folded Reload
	.loc	2 99 43 is_stmt 1               ; ./scalar_impl.h:99:43
	mov	p521_sc_n+6(r9), r7
.Ltmp302:
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	cmp	r7, r14
	mov	r2, r8
.Ltmp303:
	.loc	2 97 23                         ; ./scalar_impl.h:97:23
	mov	4(r11), r5
.Ltmp304:
	.loc	2 99 43                         ; ./scalar_impl.h:99:43
	mov	p521_sc_n+4(r9), r11
.Ltmp305:
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	cmp	r11, r5
.Ltmp306:
	mov	#1, r6
.Ltmp307:
	bic	r2, r6
	cmp	r7, r14
	mov	r6, r9
	jeq	.LBB0_86
.Ltmp308:
; %bb.85:                               ;   in Loop: Header=BB0_80 Depth=1
	.loc	2 0 29 is_stmt 0                ; ./scalar_impl.h:0:29
	mov	#1, r9
	bic	r8, r9
.Ltmp309:
.LBB0_86:                               ;   in Loop: Header=BB0_80 Depth=1
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	mov	r14, r8
	sub	r7, r8
	sub	r6, r8
	mov	r5, r7
.Ltmp310:
	sub	r11, r7
	.loc	2 65 61 is_stmt 1               ; ./scalar_impl.h:65:61
	mov	#1, r11
.Ltmp311:
	mov	20(r1), r6                      ; 2-byte Folded Reload
	bic	r6, r11
	add	r11, r10
.Ltmp312:
	.loc	2 100 14                        ; ./scalar_impl.h:100:14
	mov	18(r1), r11                     ; 2-byte Folded Reload
	mov	24(r1), r6                      ; 2-byte Folded Reload
	add	r6, r11
	mov	r4, 0(r11)
.Ltmp313:
	.loc	2 65 61                         ; ./scalar_impl.h:65:61
	mov	#1, r6
	mov	22(r1), r4                      ; 2-byte Folded Reload
	bic	r4, r6
	sub	r6, r10
.Ltmp314:
	sub	r13, r12
.Ltmp315:
	.loc	2 100 37                        ; ./scalar_impl.h:100:37
	mov	4(r1), r13                      ; 2-byte Folded Reload
	and	r13, r12
.Ltmp316:
	.loc	2 100 20 is_stmt 0              ; ./scalar_impl.h:100:20
	mov	8(r1), r13                      ; 2-byte Folded Reload
	and	r13, r15
.Ltmp317:
	.loc	2 100 29                        ; ./scalar_impl.h:100:29
	bis	r12, r15
	.loc	2 100 14                        ; ./scalar_impl.h:100:14
	mov	r15, 2(r11)
.Ltmp318:
	.loc	2 66 47 is_stmt 1               ; ./scalar_impl.h:66:47
	swpb	r10
.Ltmp319:
	sxt	r10
.Ltmp320:
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	.loc	2 66 41 is_stmt 0               ; ./scalar_impl.h:66:41
	add	r10, r7
.Ltmp321:
	cmp	r10, r7
	mov	#1, r12
	bic	r2, r12
	add	r10, r8
	add	r12, r8
.Ltmp322:
	cmp	r10, r8
	mov	r2, r13
	cmp	r10, r8
	jeq	.LBB0_79
.Ltmp323:
; %bb.87:                               ;   in Loop: Header=BB0_80 Depth=1
	.loc	2 0 41                          ; ./scalar_impl.h:0:41
	mov	#1, r12
	bic	r13, r12
	jmp	.LBB0_79
.Ltmp324:
.LBB0_88:
	mov	r1, r9
	add	#26, r9
.Ltmp325:
	.file	3 "/home/marian/.hermes/cache/scratch" "w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h" md5 0x758585dcf058aa8ac281948328308fb6
	.loc	3 254 5 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:254:5
	mov	r9, r12
	clr	r13
	mov	#72, r14
	call	#memset
.Ltmp326:
	.loc	3 255 5                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:255:5
	;APP
	;NO_APP
.Ltmp327:
	.loc	0 2 72                          ; sc_clang.c:2:72
	mov	0(r1), r12                      ; 2-byte Folded Reload
	.loc	0 2 72 epilogue_begin is_stmt 0 ; sc_clang.c:2:72
	add	#100, r1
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
.Ltmp328:
.Lfunc_end0:
	.size	w_add, .Lfunc_end0-w_add
	.cfi_endproc
	.file	4 "." "scalar.h" md5 0x93a053d04133359dbe489208be79ef5f
	.file	5 "/usr/lib/llvm-18/lib/clang/18/include" "__stddef_size_t.h" md5 0x2c44e821a2b1951cde2eb0fb2e656867
                                        ; -- End function
	.globl	w_half                          ; -- Begin function w_half
	.p2align	1
	.type	w_half,@function
