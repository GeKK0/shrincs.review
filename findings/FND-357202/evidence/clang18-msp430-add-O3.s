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
	sub	#224, r1
	.cfi_def_cfa_offset 240
	.cfi_offset r4, -4
	.cfi_offset r5, -6
	.cfi_offset r6, -8
	.cfi_offset r7, -10
	.cfi_offset r8, -12
	.cfi_offset r9, -14
	.cfi_offset r10, -16
	mov	r12, 74(r1)                     ; 2-byte Folded Spill
.Ltmp0:
	.loc	2 259 47 prologue_end           ; ./scalar_impl.h:259:47
	mov	0(r14), r12
.Ltmp1:
	.loc	2 37 61                         ; ./scalar_impl.h:37:61
	mov	r12, r8
	add	0(r13), r8
.Ltmp2:
	cmp	r12, r8
	mov	#1, r7
	bic	r2, r7
	mov	r14, 146(r1)                    ; 2-byte Folded Spill
.Ltmp3:
	.loc	2 259 47                        ; ./scalar_impl.h:259:47
	mov	2(r14), r14
.Ltmp4:
	.loc	2 37 61                         ; ./scalar_impl.h:37:61
	mov	r14, r6
	mov	r13, 148(r1)                    ; 2-byte Folded Spill
.Ltmp5:
	add	2(r13), r6
	add	r7, r6
.Ltmp6:
	cmp	r14, r6
	mov	r2, r12
.Ltmp7:
	cmp	r14, r6
	jeq	.LBB0_2
.Ltmp8:
; %bb.1:
	.loc	2 0 61 is_stmt 0                ; ./scalar_impl.h:0:61
	mov	#1, r7
	bic	r12, r7
.Ltmp9:
.LBB0_2:
	mov	146(r1), r14                    ; 2-byte Folded Reload
	.loc	2 259 47 is_stmt 1              ; ./scalar_impl.h:259:47
	mov	4(r14), r12
.Ltmp10:
	.loc	2 38 29                         ; ./scalar_impl.h:38:29
	mov	r12, r13
	mov	148(r1), r15                    ; 2-byte Folded Reload
	add	4(r15), r13
	cmp	r12, r13
	mov	#1, r12
.Ltmp11:
	bic	r2, r12
.Ltmp12:
	.loc	2 259 47                        ; ./scalar_impl.h:259:47
	mov	6(r14), r11
.Ltmp13:
	.loc	2 38 29                         ; ./scalar_impl.h:38:29
	mov	r11, r14
	add	6(r15), r14
	add	r12, r14
	cmp	r11, r14
	mov	r2, r15
	cmp	r11, r14
	jeq	.LBB0_4
.Ltmp14:
; %bb.3:
	.loc	2 0 29 is_stmt 0                ; ./scalar_impl.h:0:29
	mov	#1, r12
	bic	r15, r12
.Ltmp15:
.LBB0_4:
	.loc	2 38 41                         ; ./scalar_impl.h:38:41
	add	r13, r7
.Ltmp16:
	cmp	r13, r7
	mov	#1, r15
	bic	r2, r15
	mov	r14, r5
	mov	r15, r9
	add	r15, r5
.Ltmp17:
	cmp	r14, r5
	mov	r2, r14
	cmp	r13, r7
	jhs	.LBB0_6
.Ltmp18:
; %bb.5:
	.loc	2 0 41                          ; ./scalar_impl.h:0:41
	mov	#1, r9
	bic	r14, r9
.Ltmp19:
.LBB0_6:
	.loc	2 39 10 is_stmt 1               ; ./scalar_impl.h:39:10
	mov	r8, 150(r1)
	mov	r6, 152(r1)
	mov	r7, 154(r1)
	mov	r5, 156(r1)
.Ltmp20:
	.loc	2 0 10 is_stmt 0                ; ./scalar_impl.h:0:10
	mov	146(r1), r10                    ; 2-byte Folded Reload
.Ltmp21:
	.loc	2 259 47 is_stmt 1              ; ./scalar_impl.h:259:47
	mov	8(r10), r13
.Ltmp22:
	.loc	2 37 39                         ; ./scalar_impl.h:37:39
	mov	r13, r14
	mov	148(r1), r11                    ; 2-byte Folded Reload
.Ltmp23:
	add	8(r11), r14
	cmp	r13, r14
	mov	#1, r15
	bic	r2, r15
.Ltmp24:
	.loc	2 259 47                        ; ./scalar_impl.h:259:47
	mov	10(r10), r10
.Ltmp25:
	.loc	2 37 39                         ; ./scalar_impl.h:37:39
	mov	r10, r13
.Ltmp26:
	add	10(r11), r13
	add	r15, r13
	cmp	r10, r13
	mov	r2, r11
	cmp	r10, r13
	jeq	.LBB0_8
.Ltmp27:
; %bb.7:
	.loc	2 0 39 is_stmt 0                ; ./scalar_impl.h:0:39
	mov	#1, r15
	bic	r11, r15
.Ltmp28:
.LBB0_8:
	.loc	2 38 41 is_stmt 1               ; ./scalar_impl.h:38:41
	add	r12, r9
.Ltmp29:
	cmp	r12, r9
	mov	r2, r12
	.loc	2 37 61                         ; ./scalar_impl.h:37:61
	add	r14, r9
.Ltmp30:
	.loc	2 0 61 is_stmt 0                ; ./scalar_impl.h:0:61
	mov	r9, 122(r1)                     ; 2-byte Folded Spill
.Ltmp31:
	.loc	2 37 61                         ; ./scalar_impl.h:37:61
	cmp	r14, r9
	mov	#1, r4
	bic	r2, r4
	.loc	2 38 41 is_stmt 1               ; ./scalar_impl.h:38:41
	mov	#1, r14
	bic	r12, r14
.Ltmp32:
	.loc	2 37 61                         ; ./scalar_impl.h:37:61
	add	r13, r14
.Ltmp33:
	add	r4, r14
.Ltmp34:
	cmp	r13, r14
	mov	r2, r12
	mov	r14, 136(r1)                    ; 2-byte Folded Spill
.Ltmp35:
	cmp	r13, r14
	jeq	.LBB0_10
.Ltmp36:
; %bb.9:
	.loc	2 0 61 is_stmt 0                ; ./scalar_impl.h:0:61
	mov	#1, r4
	bic	r12, r4
.Ltmp37:
.LBB0_10:
	mov	146(r1), r14                    ; 2-byte Folded Reload
	.loc	2 259 47 is_stmt 1              ; ./scalar_impl.h:259:47
	mov	12(r14), r12
.Ltmp38:
	.loc	2 38 29                         ; ./scalar_impl.h:38:29
	mov	r12, r10
.Ltmp39:
	.loc	2 0 29 is_stmt 0                ; ./scalar_impl.h:0:29
	mov	148(r1), r13                    ; 2-byte Folded Reload
	.loc	2 38 29                         ; ./scalar_impl.h:38:29
	add	12(r13), r10
	cmp	r12, r10
	mov	#1, r12
.Ltmp40:
	bic	r2, r12
.Ltmp41:
	.loc	2 259 47 is_stmt 1              ; ./scalar_impl.h:259:47
	mov	14(r14), r14
.Ltmp42:
	.loc	2 38 29                         ; ./scalar_impl.h:38:29
	mov	r14, r11
	add	14(r13), r11
	add	r12, r11
	cmp	r14, r11
	mov	r2, r13
	cmp	r14, r11
	jeq	.LBB0_12
.Ltmp43:
; %bb.11:
	.loc	2 0 29 is_stmt 0                ; ./scalar_impl.h:0:29
	mov	#1, r12
	bic	r13, r12
.Ltmp44:
.LBB0_12:
	.loc	2 65 61 is_stmt 1               ; ./scalar_impl.h:65:61
	mov	r8, r13
	add	#-25609, r13
.Ltmp45:
	.loc	2 0 61 is_stmt 0                ; ./scalar_impl.h:0:61
	mov	r13, 40(r1)                     ; 2-byte Folded Spill
.Ltmp46:
	.loc	2 65 61                         ; ./scalar_impl.h:65:61
	cmp	r8, r13
	mov	#1, r13
	bic	r2, r13
	mov	r6, r9
	add	r13, r9
	add	#28359, r9
.Ltmp47:
	cmp	r6, r9
	mov	r2, r14
	mov	r9, 48(r1)                      ; 2-byte Folded Spill
.Ltmp48:
	cmp	r6, r9
	jeq	.LBB0_14
.Ltmp49:
; %bb.13:
	.loc	2 0 61                          ; ./scalar_impl.h:0:61
	mov	#1, r13
	bic	r14, r13
.Ltmp50:
.LBB0_14:
	.loc	2 65 61                         ; ./scalar_impl.h:65:61
	tst	r13
	mov	r2, r13
.Ltmp51:
	.loc	2 66 47 is_stmt 1               ; ./scalar_impl.h:66:47
	cmp	#-28360, r6
	mov	r2, r9
	mov	r8, 46(r1)                      ; 2-byte Folded Spill
	cmp	#25609, r8
	mov	r2, r8
	cmp	#-28360, r6
	mov	r6, 52(r1)                      ; 2-byte Folded Spill
	mov	#1, r14
	jeq	.LBB0_16
.Ltmp52:
; %bb.15:
	.loc	2 0 47 is_stmt 0                ; ./scalar_impl.h:0:47
	bic	r9, r14
	jmp	.LBB0_17
.Ltmp53:
.LBB0_16:
	bic	r8, r14
.Ltmp54:
.LBB0_17:
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	mov	r7, r9
	add	#18658, r9
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	cmp	r14, r9
	mov	r2, r8
	mov	r7, 54(r1)                      ; 2-byte Folded Spill
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	cmp	r7, r9
	mov	r2, r7
.Ltmp55:
	.loc	2 65 61 is_stmt 1               ; ./scalar_impl.h:65:61
	rra	r13
	and	#1, r13
.Ltmp56:
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	mov	r9, r14
	sub	r13, r14
.Ltmp57:
	.loc	2 0 41 is_stmt 0                ; ./scalar_impl.h:0:41
	mov	r14, 42(r1)                     ; 2-byte Folded Spill
.Ltmp58:
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	cmp	r9, r14
	mov	#1, r9
	bic	r2, r9
.Ltmp59:
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	mov	#1, r6
	bic	r7, r6
	mov	r5, r14
	mov	r6, 144(r1)                     ; 2-byte Folded Spill
	add	r6, r14
	add	#17552, r14
.Ltmp60:
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	mov	r14, r7
	sub	r13, r7
	add	r9, r7
.Ltmp61:
	cmp	r14, r7
	mov	r2, r6
	mov	r7, 44(r1)                      ; 2-byte Folded Spill
.Ltmp62:
	cmp	r14, r7
	jne	.LBB0_21
.Ltmp63:
; %bb.18:
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	cmp	r5, r14
	mov	r2, r6
	cmp	r5, r14
	jne	.LBB0_22
.Ltmp64:
.LBB0_19:
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	tst	r14
	jeq	.LBB0_23
.Ltmp65:
.LBB0_20:
	.loc	2 0 41                          ; ./scalar_impl.h:0:41
	clr	r7
	jmp	.LBB0_24
.Ltmp66:
.LBB0_21:
	mov	#1, r9
	bic	r6, r9
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	cmp	r5, r14
	mov	r2, r6
	cmp	r5, r14
	jeq	.LBB0_19
.Ltmp67:
.LBB0_22:
	.loc	2 0 29                          ; ./scalar_impl.h:0:29
	mov	#1, r7
	bic	r6, r7
	mov	r7, 144(r1)                     ; 2-byte Folded Spill
.Ltmp68:
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	tst	r14
	jne	.LBB0_20
.Ltmp69:
.LBB0_23:
	.loc	2 0 41                          ; ./scalar_impl.h:0:41
	mov	#1, r7
	bic	r8, r7
.Ltmp70:
.LBB0_24:
	mov	r5, 50(r1)                      ; 2-byte Folded Spill
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	mov	144(r1), r8                     ; 2-byte Folded Reload
	add	#-1, r8
.Ltmp71:
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	mov	r8, r6
	sub	r13, r6
	add	r6, r9
.Ltmp72:
	cmp	r6, r9
	mov	r2, 142(r1)                     ; 2-byte Folded Spill
	cmp	r8, r6
	mov	r2, 116(r1)                     ; 2-byte Folded Spill
.Ltmp73:
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	cmp	r7, r8
	mov	r2, 96(r1)                      ; 2-byte Folded Spill
.Ltmp74:
	.loc	2 37 61 is_stmt 1               ; ./scalar_impl.h:37:61
	add	r15, r4
.Ltmp75:
	cmp	r15, r4
	mov	r2, r15
	.loc	2 38 41                         ; ./scalar_impl.h:38:41
	add	r10, r4
.Ltmp76:
	cmp	r10, r4
	mov	#1, r8
	bic	r2, r8
	.loc	2 37 61                         ; ./scalar_impl.h:37:61
	mov	#1, r14
	bic	r15, r14
.Ltmp77:
	.loc	2 38 41                         ; ./scalar_impl.h:38:41
	add	r11, r14
.Ltmp78:
	add	r8, r14
.Ltmp79:
	cmp	r11, r14
	mov	r2, r15
	mov	r14, 102(r1)                    ; 2-byte Folded Spill
.Ltmp80:
	cmp	r11, r14
	jeq	.LBB0_26
.Ltmp81:
; %bb.25:
	.loc	2 0 41 is_stmt 0                ; ./scalar_impl.h:0:41
	mov	#1, r8
	bic	r15, r8
.Ltmp82:
.LBB0_26:
	.loc	2 39 10 is_stmt 1               ; ./scalar_impl.h:39:10
	mov	122(r1), r14                    ; 2-byte Folded Reload
	mov	r14, 158(r1)
	mov	136(r1), r15                    ; 2-byte Folded Reload
	mov	r15, 160(r1)
	mov	r4, 162(r1)
	mov	102(r1), r14                    ; 2-byte Folded Reload
	mov	r14, 164(r1)
.Ltmp83:
	.loc	2 0 10 is_stmt 0                ; ./scalar_impl.h:0:10
	mov	146(r1), r10                    ; 2-byte Folded Reload
.Ltmp84:
	.loc	2 259 47 is_stmt 1              ; ./scalar_impl.h:259:47
	mov	16(r10), r15
.Ltmp85:
	.loc	2 37 39                         ; ./scalar_impl.h:37:39
	mov	r15, r11
	mov	148(r1), r14                    ; 2-byte Folded Reload
	add	16(r14), r11
	cmp	r15, r11
	mov	#1, r5
	bic	r2, r5
.Ltmp86:
	.loc	2 259 47                        ; ./scalar_impl.h:259:47
	mov	18(r10), r9
.Ltmp87:
	.loc	2 37 39                         ; ./scalar_impl.h:37:39
	mov	r9, r15
.Ltmp88:
	add	18(r14), r15
	add	r5, r15
	cmp	r9, r15
	mov	r2, r10
	cmp	r9, r15
	jeq	.LBB0_28
.Ltmp89:
; %bb.27:
	.loc	2 0 39 is_stmt 0                ; ./scalar_impl.h:0:39
	mov	#1, r5
	bic	r10, r5
.Ltmp90:
.LBB0_28:
	.loc	2 38 41 is_stmt 1               ; ./scalar_impl.h:38:41
	add	r12, r8
.Ltmp91:
	cmp	r12, r8
	mov	r2, r12
	.loc	2 37 61                         ; ./scalar_impl.h:37:61
	add	r11, r8
.Ltmp92:
	cmp	r11, r8
	mov	#1, r14
	bic	r2, r14
	.loc	2 38 41                         ; ./scalar_impl.h:38:41
	mov	#1, r11
	bic	r12, r11
.Ltmp93:
	.loc	2 37 61                         ; ./scalar_impl.h:37:61
	add	r15, r11
.Ltmp94:
	add	r14, r11
.Ltmp95:
	cmp	r15, r11
	mov	r2, r12
	cmp	r15, r11
	jeq	.LBB0_30
.Ltmp96:
; %bb.29:
	.loc	2 0 61 is_stmt 0                ; ./scalar_impl.h:0:61
	mov	#1, r14
	bic	r12, r14
.Ltmp97:
.LBB0_30:
	mov	r8, 100(r1)                     ; 2-byte Folded Spill
.Ltmp98:
	mov	r11, 118(r1)                    ; 2-byte Folded Spill
.Ltmp99:
	mov	146(r1), r11                    ; 2-byte Folded Reload
	.loc	2 259 47 is_stmt 1              ; ./scalar_impl.h:259:47
	mov	20(r11), r12
.Ltmp100:
	.loc	2 38 29                         ; ./scalar_impl.h:38:29
	mov	r12, r10
	mov	148(r1), r15                    ; 2-byte Folded Reload
	add	20(r15), r10
	cmp	r12, r10
	mov	#1, r12
.Ltmp101:
	bic	r2, r12
.Ltmp102:
	.loc	2 259 47                        ; ./scalar_impl.h:259:47
	mov	22(r11), r9
.Ltmp103:
	.loc	2 38 29                         ; ./scalar_impl.h:38:29
	mov	r9, r11
	add	22(r15), r11
	add	r12, r11
	cmp	r9, r11
	mov	r2, r15
	cmp	r9, r11
	jeq	.LBB0_32
.Ltmp104:
; %bb.31:
	.loc	2 0 29 is_stmt 0                ; ./scalar_impl.h:0:29
	mov	#1, r12
	bic	r15, r12
.Ltmp105:
.LBB0_32:
	mov	r12, 98(r1)                     ; 2-byte Folded Spill
	mov	r4, 124(r1)                     ; 2-byte Folded Spill
.Ltmp106:
	mov	146(r1), r7                     ; 2-byte Folded Reload
	.loc	2 259 47 is_stmt 1              ; ./scalar_impl.h:259:47
	mov	24(r7), r15
.Ltmp107:
	.loc	2 37 39                         ; ./scalar_impl.h:37:39
	mov	r15, r12
	mov	148(r1), r9                     ; 2-byte Folded Reload
.Ltmp108:
	add	24(r9), r12
	mov	r12, 60(r1)                     ; 2-byte Folded Spill
	cmp	r15, r12
	mov	#1, r12
	bic	r2, r12
.Ltmp109:
	.loc	2 259 47                        ; ./scalar_impl.h:259:47
	mov	26(r7), r7
.Ltmp110:
	.loc	2 37 39                         ; ./scalar_impl.h:37:39
	mov	r7, r15
.Ltmp111:
	add	26(r9), r15
	add	r12, r15
	cmp	r7, r15
	mov	r2, r9
	cmp	r7, r15
	jeq	.LBB0_34
.Ltmp112:
; %bb.33:
	.loc	2 0 39 is_stmt 0                ; ./scalar_impl.h:0:39
	mov	#1, r12
	bic	r9, r12
.Ltmp113:
.LBB0_34:
	mov	r12, 70(r1)                     ; 2-byte Folded Spill
	mov	146(r1), r6                     ; 2-byte Folded Reload
	.loc	2 259 47 is_stmt 1              ; ./scalar_impl.h:259:47
	mov	28(r6), r9
.Ltmp114:
	.loc	2 38 29                         ; ./scalar_impl.h:38:29
	mov	r9, r12
	mov	148(r1), r7                     ; 2-byte Folded Reload
.Ltmp115:
	add	28(r7), r12
	mov	r12, 62(r1)                     ; 2-byte Folded Spill
	cmp	r9, r12
	mov	#1, r12
	bic	r2, r12
.Ltmp116:
	.loc	2 259 47                        ; ./scalar_impl.h:259:47
	mov	30(r6), r6
.Ltmp117:
	.loc	2 38 29                         ; ./scalar_impl.h:38:29
	mov	r6, r4
	add	30(r7), r4
	add	r12, r4
	cmp	r6, r4
	mov	r2, r9
.Ltmp118:
	cmp	r6, r4
	jeq	.LBB0_36
.Ltmp119:
; %bb.35:
	.loc	2 0 29 is_stmt 0                ; ./scalar_impl.h:0:29
	mov	#1, r12
	bic	r9, r12
.Ltmp120:
.LBB0_36:
	mov	r12, 140(r1)                    ; 2-byte Folded Spill
	mov	146(r1), r7                     ; 2-byte Folded Reload
	.loc	2 259 47 is_stmt 1              ; ./scalar_impl.h:259:47
	mov	32(r7), r9
.Ltmp121:
	.loc	2 37 39                         ; ./scalar_impl.h:37:39
	mov	r9, r12
	mov	148(r1), r6                     ; 2-byte Folded Reload
.Ltmp122:
	add	32(r6), r12
	mov	r12, 68(r1)                     ; 2-byte Folded Spill
	cmp	r9, r12
	mov	#1, r12
	bic	r2, r12
.Ltmp123:
	.loc	2 259 47                        ; ./scalar_impl.h:259:47
	mov	34(r7), r9
.Ltmp124:
	.loc	2 37 39                         ; ./scalar_impl.h:37:39
	mov	r9, r7
	add	34(r6), r7
	add	r12, r7
	cmp	r9, r7
	mov	r2, r6
	cmp	r9, r7
	jeq	.LBB0_38
.Ltmp125:
; %bb.37:
	.loc	2 0 39 is_stmt 0                ; ./scalar_impl.h:0:39
	mov	#1, r12
	bic	r6, r12
.Ltmp126:
.LBB0_38:
	mov	r12, 112(r1)                    ; 2-byte Folded Spill
	mov	146(r1), r8                     ; 2-byte Folded Reload
	.loc	2 259 47 is_stmt 1              ; ./scalar_impl.h:259:47
	mov	36(r8), r9
.Ltmp127:
	.loc	2 38 29                         ; ./scalar_impl.h:38:29
	mov	r9, r12
	mov	148(r1), r6                     ; 2-byte Folded Reload
	add	36(r6), r12
	mov	r12, 94(r1)                     ; 2-byte Folded Spill
	cmp	r9, r12
	mov	#1, r12
	bic	r2, r12
.Ltmp128:
	.loc	2 259 47                        ; ./scalar_impl.h:259:47
	mov	38(r8), r9
.Ltmp129:
	.loc	2 38 29                         ; ./scalar_impl.h:38:29
	mov	r9, r8
	add	38(r6), r8
	add	r12, r8
	cmp	r9, r8
	mov	r2, r6
	mov	r8, 106(r1)                     ; 2-byte Folded Spill
	cmp	r9, r8
	jeq	.LBB0_40
.Ltmp130:
; %bb.39:
	.loc	2 0 29 is_stmt 0                ; ./scalar_impl.h:0:29
	mov	#1, r12
	bic	r6, r12
.Ltmp131:
.LBB0_40:
	mov	r12, 134(r1)                    ; 2-byte Folded Spill
	mov	146(r1), r8                     ; 2-byte Folded Reload
	.loc	2 259 47 is_stmt 1              ; ./scalar_impl.h:259:47
	mov	40(r8), r9
.Ltmp132:
	.loc	2 37 39                         ; ./scalar_impl.h:37:39
	mov	r9, r12
	mov	148(r1), r6                     ; 2-byte Folded Reload
	add	40(r6), r12
	mov	r12, 64(r1)                     ; 2-byte Folded Spill
	cmp	r9, r12
	mov	#1, r12
	bic	r2, r12
.Ltmp133:
	.loc	2 259 47                        ; ./scalar_impl.h:259:47
	mov	42(r8), r9
.Ltmp134:
	.loc	2 37 39                         ; ./scalar_impl.h:37:39
	mov	r9, r8
	add	42(r6), r8
	add	r12, r8
	cmp	r9, r8
	mov	r2, r6
	mov	r8, 110(r1)                     ; 2-byte Folded Spill
	cmp	r9, r8
	jeq	.LBB0_42
.Ltmp135:
; %bb.41:
	.loc	2 0 39 is_stmt 0                ; ./scalar_impl.h:0:39
	mov	#1, r12
	bic	r6, r12
.Ltmp136:
.LBB0_42:
	mov	r12, 128(r1)                    ; 2-byte Folded Spill
	mov	146(r1), r8                     ; 2-byte Folded Reload
	.loc	2 259 47 is_stmt 1              ; ./scalar_impl.h:259:47
	mov	44(r8), r9
.Ltmp137:
	.loc	2 38 29                         ; ./scalar_impl.h:38:29
	mov	r9, r12
	mov	148(r1), r6                     ; 2-byte Folded Reload
	add	44(r6), r12
	mov	r12, 108(r1)                    ; 2-byte Folded Spill
	cmp	r9, r12
	mov	#1, r12
	bic	r2, r12
.Ltmp138:
	.loc	2 259 47                        ; ./scalar_impl.h:259:47
	mov	46(r8), r9
.Ltmp139:
	.loc	2 38 29                         ; ./scalar_impl.h:38:29
	mov	r9, r8
	add	46(r6), r8
	add	r12, r8
	cmp	r9, r8
	mov	r2, r6
	mov	r8, 76(r1)                      ; 2-byte Folded Spill
	cmp	r9, r8
	jeq	.LBB0_44
.Ltmp140:
; %bb.43:
	.loc	2 0 29 is_stmt 0                ; ./scalar_impl.h:0:29
	mov	#1, r12
	bic	r6, r12
.Ltmp141:
.LBB0_44:
	mov	r12, 132(r1)                    ; 2-byte Folded Spill
	mov	146(r1), r8                     ; 2-byte Folded Reload
	.loc	2 259 47 is_stmt 1              ; ./scalar_impl.h:259:47
	mov	48(r8), r9
.Ltmp142:
	.loc	2 37 39                         ; ./scalar_impl.h:37:39
	mov	r9, r12
	mov	148(r1), r6                     ; 2-byte Folded Reload
	add	48(r6), r12
	mov	r12, 66(r1)                     ; 2-byte Folded Spill
	cmp	r9, r12
	mov	#1, r12
	bic	r2, r12
.Ltmp143:
	.loc	2 259 47                        ; ./scalar_impl.h:259:47
	mov	50(r8), r9
.Ltmp144:
	.loc	2 37 39                         ; ./scalar_impl.h:37:39
	mov	r9, r8
	add	50(r6), r8
	add	r12, r8
	cmp	r9, r8
	mov	r2, r6
	mov	r8, 80(r1)                      ; 2-byte Folded Spill
	cmp	r9, r8
	jeq	.LBB0_46
.Ltmp145:
; %bb.45:
	.loc	2 0 39 is_stmt 0                ; ./scalar_impl.h:0:39
	mov	#1, r12
	bic	r6, r12
.Ltmp146:
.LBB0_46:
	mov	r12, 126(r1)                    ; 2-byte Folded Spill
	mov	146(r1), r8                     ; 2-byte Folded Reload
	.loc	2 259 47 is_stmt 1              ; ./scalar_impl.h:259:47
	mov	52(r8), r9
.Ltmp147:
	.loc	2 38 29                         ; ./scalar_impl.h:38:29
	mov	r9, r12
	mov	148(r1), r6                     ; 2-byte Folded Reload
	add	52(r6), r12
	mov	r12, 78(r1)                     ; 2-byte Folded Spill
	cmp	r9, r12
	mov	#1, r12
	bic	r2, r12
.Ltmp148:
	.loc	2 259 47                        ; ./scalar_impl.h:259:47
	mov	54(r8), r9
.Ltmp149:
	.loc	2 38 29                         ; ./scalar_impl.h:38:29
	mov	r9, r8
	add	54(r6), r8
	add	r12, r8
	cmp	r9, r8
	mov	r2, r6
	mov	r8, 88(r1)                      ; 2-byte Folded Spill
	cmp	r9, r8
	jeq	.LBB0_48
.Ltmp150:
; %bb.47:
	.loc	2 0 29 is_stmt 0                ; ./scalar_impl.h:0:29
	mov	#1, r12
	bic	r6, r12
.Ltmp151:
.LBB0_48:
	mov	r12, 130(r1)                    ; 2-byte Folded Spill
	mov	146(r1), r8                     ; 2-byte Folded Reload
	.loc	2 259 47 is_stmt 1              ; ./scalar_impl.h:259:47
	mov	56(r8), r9
.Ltmp152:
	.loc	2 37 39                         ; ./scalar_impl.h:37:39
	mov	r9, r12
	mov	148(r1), r6                     ; 2-byte Folded Reload
	add	56(r6), r12
	mov	r12, 82(r1)                     ; 2-byte Folded Spill
	cmp	r9, r12
	mov	#1, r12
	bic	r2, r12
.Ltmp153:
	.loc	2 259 47                        ; ./scalar_impl.h:259:47
	mov	58(r8), r9
.Ltmp154:
	.loc	2 37 39                         ; ./scalar_impl.h:37:39
	mov	r9, r8
	add	58(r6), r8
	add	r12, r8
	cmp	r9, r8
	mov	r2, r6
	mov	r8, 92(r1)                      ; 2-byte Folded Spill
	cmp	r9, r8
	jeq	.LBB0_50
.Ltmp155:
; %bb.49:
	.loc	2 0 39 is_stmt 0                ; ./scalar_impl.h:0:39
	mov	#1, r12
	bic	r6, r12
.Ltmp156:
.LBB0_50:
	mov	r12, 114(r1)                    ; 2-byte Folded Spill
	mov	146(r1), r8                     ; 2-byte Folded Reload
	.loc	2 259 47 is_stmt 1              ; ./scalar_impl.h:259:47
	mov	60(r8), r9
.Ltmp157:
	.loc	2 38 29                         ; ./scalar_impl.h:38:29
	mov	r9, r12
	mov	148(r1), r6                     ; 2-byte Folded Reload
	add	60(r6), r12
	mov	r12, 90(r1)                     ; 2-byte Folded Spill
	cmp	r9, r12
	mov	#1, r12
	bic	r2, r12
.Ltmp158:
	.loc	2 259 47                        ; ./scalar_impl.h:259:47
	mov	62(r8), r9
.Ltmp159:
	.loc	2 38 29                         ; ./scalar_impl.h:38:29
	mov	r9, r8
	add	62(r6), r8
	add	r12, r8
	cmp	r9, r8
	mov	r2, r6
	mov	r8, 104(r1)                     ; 2-byte Folded Spill
	cmp	r9, r8
	jeq	.LBB0_52
.Ltmp160:
; %bb.51:
	.loc	2 0 29 is_stmt 0                ; ./scalar_impl.h:0:29
	mov	#1, r12
	bic	r6, r12
.Ltmp161:
.LBB0_52:
	mov	r12, 138(r1)                    ; 2-byte Folded Spill
	mov	146(r1), r8                     ; 2-byte Folded Reload
	.loc	2 259 47 is_stmt 1              ; ./scalar_impl.h:259:47
	mov	64(r8), r9
.Ltmp162:
	.loc	2 37 39                         ; ./scalar_impl.h:37:39
	mov	r9, r12
	mov	148(r1), r6                     ; 2-byte Folded Reload
	add	64(r6), r12
	mov	r12, 84(r1)                     ; 2-byte Folded Spill
	cmp	r9, r12
	mov	#1, r12
	bic	r2, r12
.Ltmp163:
	.loc	2 259 47                        ; ./scalar_impl.h:259:47
	mov	66(r8), r9
.Ltmp164:
	.loc	2 37 39                         ; ./scalar_impl.h:37:39
	mov	r9, r8
	add	66(r6), r8
	mov	r12, 58(r1)                     ; 2-byte Folded Spill
	add	r12, r8
	cmp	r9, r8
	mov	r2, r6
	mov	r8, 86(r1)                      ; 2-byte Folded Spill
	cmp	r9, r8
	jeq	.LBB0_54
.Ltmp165:
; %bb.53:
	.loc	2 0 39 is_stmt 0                ; ./scalar_impl.h:0:39
	mov	#1, r12
	bic	r6, r12
	mov	r12, 58(r1)                     ; 2-byte Folded Spill
.Ltmp166:
.LBB0_54:
	.loc	2 37 61                         ; ./scalar_impl.h:37:61
	add	r5, r14
.Ltmp167:
	cmp	r5, r14
	mov	r2, r9
.Ltmp168:
	.loc	2 38 41 is_stmt 1               ; ./scalar_impl.h:38:41
	add	r10, r14
.Ltmp169:
	.loc	2 0 41 is_stmt 0                ; ./scalar_impl.h:0:41
	mov	r14, 120(r1)                    ; 2-byte Folded Spill
.Ltmp170:
	.loc	2 38 41                         ; ./scalar_impl.h:38:41
	cmp	r10, r14
	mov	#1, r8
	bic	r2, r8
	.loc	2 37 61 is_stmt 1               ; ./scalar_impl.h:37:61
	mov	#1, r14
	bic	r9, r14
.Ltmp171:
	.loc	2 38 41                         ; ./scalar_impl.h:38:41
	add	r11, r14
.Ltmp172:
	add	r8, r14
.Ltmp173:
	cmp	r11, r14
	mov	r2, r10
	mov	r14, 72(r1)                     ; 2-byte Folded Spill
.Ltmp174:
	cmp	r11, r14
	jeq	.LBB0_56
.Ltmp175:
; %bb.55:
	.loc	2 0 41 is_stmt 0                ; ./scalar_impl.h:0:41
	mov	#1, r8
	bic	r10, r8
.Ltmp176:
.LBB0_56:
	.loc	2 66 29 is_stmt 1               ; ./scalar_impl.h:66:29
	mov	144(r1), r12                    ; 2-byte Folded Reload
	tst	r12
	mov	r2, r11
.Ltmp177:
	.loc	2 66 41 is_stmt 0               ; ./scalar_impl.h:66:41
	mov	#1, r14
	mov	116(r1), r12                    ; 2-byte Folded Reload
	bic	r12, r14
.Ltmp178:
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	rra	r11
	and	#1, r11
.Ltmp179:
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	add	r11, r13
	sub	r13, r14
	mov	#1, r13
	mov	142(r1), r12                    ; 2-byte Folded Reload
	bic	r12, r13
	add	r14, r13
.Ltmp180:
	.loc	2 68 16 is_stmt 1               ; ./scalar_impl.h:68:16
	swpb	r13
.Ltmp181:
	sxt	r13
	rra	r13
	rra	r13
	rra	r13
	rra	r13
	rra	r13
	rra	r13
	rra	r13
.Ltmp182:
	.loc	2 0 16 is_stmt 0                ; ./scalar_impl.h:0:16
	mov	122(r1), r10                    ; 2-byte Folded Reload
	.loc	2 65 61 is_stmt 1               ; ./scalar_impl.h:65:61
	mov	r10, r14
	add	r13, r14
	mov	r14, r9
	add	#-18350, r9
.Ltmp183:
	.loc	2 0 61 is_stmt 0                ; ./scalar_impl.h:0:61
	mov	r9, 34(r1)                      ; 2-byte Folded Spill
.Ltmp184:
	.loc	2 65 61                         ; ./scalar_impl.h:65:61
	cmp	r14, r9
	mov	r2, r9
	cmp	r10, r14
	mov	r2, r6
	mov	#1, r10
	bic	r9, r10
	mov	#1, r14
	bic	r6, r14
	mov	136(r1), r5                     ; 2-byte Folded Reload
	add	r13, r5
	add	r14, r5
	mov	r5, r9
	add	r10, r9
	add	#30307, r9
.Ltmp185:
	cmp	r5, r9
	mov	r2, r6
	mov	r9, 38(r1)                      ; 2-byte Folded Spill
.Ltmp186:
	cmp	r5, r9
	jeq	.LBB0_58
.Ltmp187:
; %bb.57:
	.loc	2 0 61                          ; ./scalar_impl.h:0:61
	mov	#1, r10
	bic	r6, r10
.Ltmp188:
.LBB0_58:
	mov	136(r1), r9                     ; 2-byte Folded Reload
	.loc	2 65 61                         ; ./scalar_impl.h:65:61
	cmp	r9, r5
	mov	r2, r6
	cmp	r9, r5
	mov	98(r1), r12                     ; 2-byte Folded Reload
	jeq	.LBB0_60
.Ltmp189:
; %bb.59:
	.loc	2 0 61                          ; ./scalar_impl.h:0:61
	mov	#1, r14
	bic	r6, r14
.Ltmp190:
.LBB0_60:
	.loc	2 65 61                         ; ./scalar_impl.h:65:61
	add	r13, r14
	mov	r14, r9
	add	#-1, r9
	add	r9, r10
.Ltmp191:
	cmp	r9, r10
	mov	r2, r5
.Ltmp192:
	.loc	2 38 41 is_stmt 1               ; ./scalar_impl.h:38:41
	add	r12, r8
.Ltmp193:
	cmp	r12, r8
	mov	r2, r12
	mov	60(r1), r10                     ; 2-byte Folded Reload
.Ltmp194:
	.loc	2 37 61                         ; ./scalar_impl.h:37:61
	add	r10, r8
.Ltmp195:
	cmp	r10, r8
	mov	#1, r10
	bic	r2, r10
	.loc	2 38 41                         ; ./scalar_impl.h:38:41
	mov	#1, r9
	bic	r12, r9
.Ltmp196:
	.loc	2 37 61                         ; ./scalar_impl.h:37:61
	add	r15, r9
.Ltmp197:
	add	r10, r9
.Ltmp198:
	cmp	r15, r9
	mov	r2, r12
	mov	r9, 142(r1)                     ; 2-byte Folded Spill
.Ltmp199:
	cmp	r15, r9
	jeq	.LBB0_62
.Ltmp200:
; %bb.61:
	.loc	2 0 61 is_stmt 0                ; ./scalar_impl.h:0:61
	mov	#1, r10
	bic	r12, r10
.Ltmp201:
.LBB0_62:
	mov	r8, 98(r1)                      ; 2-byte Folded Spill
.Ltmp202:
	mov	70(r1), r12                     ; 2-byte Folded Reload
	.loc	2 37 61                         ; ./scalar_impl.h:37:61
	add	r12, r10
.Ltmp203:
	cmp	r12, r10
	mov	r2, r12
	mov	62(r1), r15                     ; 2-byte Folded Reload
	.loc	2 38 41 is_stmt 1               ; ./scalar_impl.h:38:41
	add	r15, r10
.Ltmp204:
	.loc	2 0 41 is_stmt 0                ; ./scalar_impl.h:0:41
	mov	r10, 116(r1)                    ; 2-byte Folded Spill
.Ltmp205:
	.loc	2 38 41                         ; ./scalar_impl.h:38:41
	cmp	r15, r10
	mov	#1, r10
	bic	r2, r10
	.loc	2 37 61 is_stmt 1               ; ./scalar_impl.h:37:61
	mov	#1, r15
	bic	r12, r15
.Ltmp206:
	.loc	2 38 41                         ; ./scalar_impl.h:38:41
	add	r4, r15
.Ltmp207:
	add	r10, r15
.Ltmp208:
	cmp	r4, r15
	mov	r2, r12
	mov	r15, 70(r1)                     ; 2-byte Folded Spill
.Ltmp209:
	cmp	r4, r15
	jeq	.LBB0_64
.Ltmp210:
; %bb.63:
	.loc	2 0 41 is_stmt 0                ; ./scalar_impl.h:0:41
	mov	#1, r10
	bic	r12, r10
.Ltmp211:
.LBB0_64:
	mov	140(r1), r12                    ; 2-byte Folded Reload
	.loc	2 38 41                         ; ./scalar_impl.h:38:41
	add	r12, r10
.Ltmp212:
	cmp	r12, r10
	mov	r2, r12
	mov	68(r1), r15                     ; 2-byte Folded Reload
	.loc	2 37 61 is_stmt 1               ; ./scalar_impl.h:37:61
	add	r15, r10
.Ltmp213:
	cmp	r15, r10
	mov	#1, r4
	bic	r2, r4
	.loc	2 38 41                         ; ./scalar_impl.h:38:41
	mov	#1, r15
	bic	r12, r15
.Ltmp214:
	.loc	2 37 61                         ; ./scalar_impl.h:37:61
	add	r7, r15
.Ltmp215:
	add	r4, r15
.Ltmp216:
	cmp	r7, r15
	mov	r2, r12
	mov	r15, 140(r1)                    ; 2-byte Folded Spill
.Ltmp217:
	cmp	r7, r15
	mov	124(r1), r9                     ; 2-byte Folded Reload
	mov	118(r1), r8                     ; 2-byte Folded Reload
	jeq	.LBB0_66
.Ltmp218:
; %bb.65:
	.loc	2 0 61 is_stmt 0                ; ./scalar_impl.h:0:61
	mov	#1, r4
	bic	r12, r4
.Ltmp219:
.LBB0_66:
	.loc	2 66 41 is_stmt 1               ; ./scalar_impl.h:66:41
	mov	#1, r12
	mov	96(r1), r15                     ; 2-byte Folded Reload
	bic	r15, r12
	add	r12, r11
	clr	r12
	sub	r11, r12
.Ltmp220:
	.loc	2 68 16                         ; ./scalar_impl.h:68:16
	swpb	r12
.Ltmp221:
	mov.b	r12, r12
	clrc
	rrc	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
.Ltmp222:
	.loc	2 65 61                         ; ./scalar_impl.h:65:61
	bis	#18350, r12
.Ltmp223:
	.loc	2 66 47                         ; ./scalar_impl.h:66:47
	mov	122(r1), r15                    ; 2-byte Folded Reload
	cmp	r12, r15
	mov	r2, r15
	mov	136(r1), r12                    ; 2-byte Folded Reload
	cmp	#-30308, r12
	mov	r2, r11
	cmp	#-30308, r12
	mov	100(r1), r7                     ; 2-byte Folded Reload
	mov	r10, 96(r1)                     ; 2-byte Folded Spill
	mov	#1, r12
	jeq	.LBB0_68
.Ltmp224:
; %bb.67:
	.loc	2 0 47 is_stmt 0                ; ./scalar_impl.h:0:47
	bic	r11, r12
	jmp	.LBB0_69
.Ltmp225:
.LBB0_68:
	bic	r15, r12
.Ltmp226:
.LBB0_69:
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	mov	r9, r15
	add	#13896, r15
	mov	r15, r10
	cmp	r9, r15
	mov	#1, r15
	bic	r2, r15
	mov	102(r1), r9                     ; 2-byte Folded Reload
	mov	r9, r6
	add	r15, r6
	add	#-15286, r6
	cmp	r9, r6
	mov	r2, r11
	cmp	r9, r6
	jeq	.LBB0_71
.Ltmp227:
; %bb.70:
	.loc	2 0 29                          ; ./scalar_impl.h:0:29
	mov	#1, r15
	bic	r11, r15
.Ltmp228:
.LBB0_71:
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	cmp	r12, r10
	mov	r2, r12
.Ltmp229:
	.loc	2 65 61 is_stmt 1               ; ./scalar_impl.h:65:61
	cmp	r13, r14
	mov	#1, r9
	bic	r2, r9
	add	r13, r9
	tst	r14
	mov	r2, r13
	rra	r13
	and	#1, r13
	sub	r13, r9
.Ltmp230:
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	tst	r15
	mov	r2, r11
	add	#-1, r15
	.loc	2 66 41 is_stmt 0               ; ./scalar_impl.h:66:41
	tst	r6
	jeq	.LBB0_73
.Ltmp231:
; %bb.72:
	.loc	2 0 41                          ; ./scalar_impl.h:0:41
	clr	r13
	jmp	.LBB0_74
.Ltmp232:
.LBB0_73:
	mov	#1, r13
	bic	r12, r13
.Ltmp233:
.LBB0_74:
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	cmp	r13, r15
	mov	r2, 144(r1)                     ; 2-byte Folded Spill
.Ltmp234:
	.loc	2 65 61 is_stmt 1               ; ./scalar_impl.h:65:61
	mov	#1, r13
	bic	r5, r13
	add	r13, r9
.Ltmp235:
	.loc	2 66 47                         ; ./scalar_impl.h:66:47
	swpb	r9
.Ltmp236:
	sxt	r9
	rra	r9
	rra	r9
	rra	r9
	rra	r9
	rra	r9
	rra	r9
	rra	r9
	.loc	2 66 41 is_stmt 0               ; ./scalar_impl.h:66:41
	add	r9, r10
.Ltmp237:
	.loc	2 0 41                          ; ./scalar_impl.h:0:41
	mov	r10, 32(r1)                     ; 2-byte Folded Spill
.Ltmp238:
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	cmp	r9, r10
	mov	#1, r13
	bic	r2, r13
	add	r9, r6
	add	r13, r6
.Ltmp239:
	cmp	r9, r6
	mov	r2, r14
	cmp	r9, r6
	jeq	.LBB0_76
.Ltmp240:
; %bb.75:
	.loc	2 0 41                          ; ./scalar_impl.h:0:41
	mov	#1, r13
	bic	r14, r13
.Ltmp241:
.LBB0_76:
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	add	r9, r15
	add	r15, r13
.Ltmp242:
	cmp	r15, r13
	mov	r2, r14
	cmp	r9, r15
	mov	r2, r13
.Ltmp243:
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	rra	r11
	and	#1, r11
.Ltmp244:
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	mov	#1, r15
	bic	r13, r15
	sub	r11, r9
	add	r15, r9
	mov	#1, r13
	bic	r14, r13
	add	r9, r13
.Ltmp245:
	.loc	2 68 16 is_stmt 1               ; ./scalar_impl.h:68:16
	swpb	r13
.Ltmp246:
	sxt	r13
	rra	r13
	rra	r13
	rra	r13
	rra	r13
	rra	r13
	rra	r13
	rra	r13
.Ltmp247:
	.loc	2 65 61                         ; ./scalar_impl.h:65:61
	mov	r7, r14
	add	r13, r14
	mov	r14, r12
	add	#23088, r12
.Ltmp248:
	.loc	2 0 61 is_stmt 0                ; ./scalar_impl.h:0:61
	mov	r12, 28(r1)                     ; 2-byte Folded Spill
.Ltmp249:
	.loc	2 65 61                         ; ./scalar_impl.h:65:61
	cmp	r14, r12
	mov	r2, r10
	cmp	r7, r14
	mov	r2, r9
	mov	#1, r15
	bic	r10, r15
	mov	#1, r14
	bic	r9, r14
	mov	r8, r12
	add	r13, r12
	add	r14, r12
	mov	r12, r10
	add	r15, r10
	add	#2294, r10
.Ltmp250:
	cmp	r12, r10
	mov	r2, r9
	mov	r10, 30(r1)                     ; 2-byte Folded Spill
.Ltmp251:
	cmp	r12, r10
	jeq	.LBB0_78
.Ltmp252:
; %bb.77:
	.loc	2 0 61                          ; ./scalar_impl.h:0:61
	mov	#1, r15
	bic	r9, r15
.Ltmp253:
.LBB0_78:
	.loc	2 65 61                         ; ./scalar_impl.h:65:61
	cmp	r8, r12
	mov	r2, r9
	cmp	r8, r12
	jeq	.LBB0_80
.Ltmp254:
; %bb.79:
	.loc	2 0 61                          ; ./scalar_impl.h:0:61
	mov	#1, r14
	bic	r9, r14
.Ltmp255:
.LBB0_80:
	mov	112(r1), r12                    ; 2-byte Folded Reload
.Ltmp256:
	.loc	2 37 61 is_stmt 1               ; ./scalar_impl.h:37:61
	add	r12, r4
.Ltmp257:
	cmp	r12, r4
	mov	r2, r10
	mov	94(r1), r12                     ; 2-byte Folded Reload
	.loc	2 38 41                         ; ./scalar_impl.h:38:41
	add	r12, r4
.Ltmp258:
	cmp	r12, r4
	mov	#1, r12
	bic	r2, r12
	.loc	2 37 61                         ; ./scalar_impl.h:37:61
	mov	#1, r9
	bic	r10, r9
.Ltmp259:
	.loc	2 0 61 is_stmt 0                ; ./scalar_impl.h:0:61
	mov	106(r1), r7                     ; 2-byte Folded Reload
	.loc	2 38 41 is_stmt 1               ; ./scalar_impl.h:38:41
	add	r7, r9
.Ltmp260:
	add	r12, r9
.Ltmp261:
	cmp	r7, r9
	mov	r2, r10
	mov	r9, 68(r1)                      ; 2-byte Folded Spill
.Ltmp262:
	cmp	r7, r9
	jeq	.LBB0_82
.Ltmp263:
; %bb.81:
	.loc	2 0 41 is_stmt 0                ; ./scalar_impl.h:0:41
	mov	#1, r12
	bic	r10, r12
.Ltmp264:
.LBB0_82:
	mov	r12, 106(r1)                    ; 2-byte Folded Spill
.Ltmp265:
	.loc	2 65 61 is_stmt 1               ; ./scalar_impl.h:65:61
	add	r13, r14
	mov	r14, r10
	add	#-1, r10
	add	r10, r15
.Ltmp266:
	cmp	r10, r15
	mov	r2, 26(r1)                      ; 2-byte Folded Spill
.Ltmp267:
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	mov	#1, r10
	mov	144(r1), r12                    ; 2-byte Folded Reload
	bic	r12, r10
	add	r10, r11
.Ltmp268:
	.loc	2 0 41 is_stmt 0                ; ./scalar_impl.h:0:41
	mov	120(r1), r12                    ; 2-byte Folded Reload
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	mov	r12, r15
.Ltmp269:
	add	#-328, r15
	mov	r15, r7
	cmp	r12, r15
	mov	#1, r12
	bic	r2, r12
	mov	72(r1), r5                      ; 2-byte Folded Reload
	mov	r5, r9
	add	r12, r9
	add	#-32717, r9
	cmp	r5, r9
	mov	r2, r10
	mov	r9, 112(r1)                     ; 2-byte Folded Spill
	cmp	r5, r9
	jeq	.LBB0_84
.Ltmp270:
; %bb.83:
	.loc	2 0 29                          ; ./scalar_impl.h:0:29
	mov	#1, r12
	bic	r10, r12
.Ltmp271:
.LBB0_84:
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	clr	r10
	sub	r11, r10
.Ltmp272:
	.loc	2 68 16 is_stmt 1               ; ./scalar_impl.h:68:16
	swpb	r10
.Ltmp273:
	mov.b	r10, r10
	clrc
	rrc	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
	rra	r10
.Ltmp274:
	.loc	2 65 61                         ; ./scalar_impl.h:65:61
	bis	#-23088, r10
.Ltmp275:
	.loc	2 66 47                         ; ./scalar_impl.h:66:47
	mov	100(r1), r15                    ; 2-byte Folded Reload
	cmp	r10, r15
	mov	r2, r10
	cmp	#-2295, r8
	mov	r2, r9
	mov	#1, r11
	cmp	#-2295, r8
	jeq	.LBB0_86
.Ltmp276:
; %bb.85:
	.loc	2 0 47 is_stmt 0                ; ./scalar_impl.h:0:47
	bic	r9, r11
	jmp	.LBB0_87
.Ltmp277:
.LBB0_86:
	bic	r10, r11
.Ltmp278:
.LBB0_87:
	mov	98(r1), r8                      ; 2-byte Folded Reload
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	cmp	r11, r7
	mov	r2, r11
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	tst	r12
	mov	r2, r10
	add	#-1, r12
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	mov	112(r1), r15                    ; 2-byte Folded Reload
	tst	r15
	mov	r6, 36(r1)                      ; 2-byte Folded Spill
	mov	r7, 94(r1)                      ; 2-byte Folded Spill
	jeq	.LBB0_89
.Ltmp279:
; %bb.88:
	.loc	2 0 41                          ; ./scalar_impl.h:0:41
	clr	r9
	jmp	.LBB0_90
.Ltmp280:
.LBB0_89:
	mov	#1, r9
	bic	r11, r9
.Ltmp281:
.LBB0_90:
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	cmp	r9, r12
	mov	r2, r11
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	rra	r10
	and	#1, r10
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	mov	#1, r9
	bic	r11, r9
	add	r10, r9
	clr	r11
	sub	r9, r11
.Ltmp282:
	.loc	2 68 16 is_stmt 1               ; ./scalar_impl.h:68:16
	swpb	r11
.Ltmp283:
	mov.b	r11, r11
	clrc
	rrc	r11
	rra	r11
	rra	r11
	rra	r11
	rra	r11
	rra	r11
	rra	r11
.Ltmp284:
	.loc	2 65 61                         ; ./scalar_impl.h:65:61
	mov	r11, r9
	add	#-27029, r9
	cmp	r11, r9
	mov	r2, r11
.Ltmp285:
	.loc	2 66 47                         ; ./scalar_impl.h:66:47
	cmp	r9, r8
	mov	r2, r7
	.loc	2 65 61                         ; ./scalar_impl.h:65:61
	mov	#1, r9
	bic	r11, r9
	mov	r9, r8
	add	#-16593, r8
	mov	142(r1), r11                    ; 2-byte Folded Reload
	.loc	2 66 47                         ; ./scalar_impl.h:66:47
	cmp	r8, r11
	mov	r2, r6
	mov	#1, r15
	cmp	r8, r11
	jeq	.LBB0_92
.Ltmp286:
; %bb.91:
	.loc	2 0 47 is_stmt 0                ; ./scalar_impl.h:0:47
	bic	r6, r15
	.loc	2 65 61 is_stmt 1               ; ./scalar_impl.h:65:61
	tst	r8
	jne	.LBB0_93
	jmp	.LBB0_94
.Ltmp287:
.LBB0_92:
	.loc	2 0 61 is_stmt 0                ; ./scalar_impl.h:0:61
	bic	r7, r15
	.loc	2 65 61                         ; ./scalar_impl.h:65:61
	tst	r8
	jeq	.LBB0_94
.Ltmp288:
.LBB0_93:
	.loc	2 0 61                          ; ./scalar_impl.h:0:61
	clr	r9
.Ltmp289:
.LBB0_94:
	.loc	2 66 47 is_stmt 1               ; ./scalar_impl.h:66:47
	tst	r9
	mov	r2, r8
	tst	r9
	jeq	.LBB0_96
.Ltmp290:
; %bb.95:
	.loc	2 0 47 is_stmt 0                ; ./scalar_impl.h:0:47
	rra	r8
	mov	#1, r15
	bic	r8, r15
.Ltmp291:
.LBB0_96:
	mov	r15, 56(r1)                     ; 2-byte Folded Spill
	mov	106(r1), r8                     ; 2-byte Folded Reload
	mov	134(r1), r15                    ; 2-byte Folded Reload
.Ltmp292:
	.loc	2 38 41 is_stmt 1               ; ./scalar_impl.h:38:41
	add	r15, r8
.Ltmp293:
	cmp	r15, r8
	mov	r2, r9
	mov	64(r1), r15                     ; 2-byte Folded Reload
	.loc	2 37 61                         ; ./scalar_impl.h:37:61
	add	r15, r8
.Ltmp294:
	.loc	2 0 61 is_stmt 0                ; ./scalar_impl.h:0:61
	mov	r8, 106(r1)                     ; 2-byte Folded Spill
.Ltmp295:
	.loc	2 37 61                         ; ./scalar_impl.h:37:61
	cmp	r15, r8
	mov	#1, r8
	bic	r2, r8
	.loc	2 38 41 is_stmt 1               ; ./scalar_impl.h:38:41
	mov	#1, r7
	bic	r9, r7
.Ltmp296:
	.loc	2 0 41 is_stmt 0                ; ./scalar_impl.h:0:41
	mov	110(r1), r15                    ; 2-byte Folded Reload
	.loc	2 37 61 is_stmt 1               ; ./scalar_impl.h:37:61
	add	r15, r7
.Ltmp297:
	add	r8, r7
.Ltmp298:
	cmp	r15, r7
	mov	r2, r9
	mov	r7, 134(r1)                     ; 2-byte Folded Spill
.Ltmp299:
	cmp	r15, r7
	jeq	.LBB0_98
.Ltmp300:
; %bb.97:
	.loc	2 0 61 is_stmt 0                ; ./scalar_impl.h:0:61
	mov	#1, r8
	bic	r9, r8
.Ltmp301:
.LBB0_98:
	mov	128(r1), r15                    ; 2-byte Folded Reload
	.loc	2 37 61                         ; ./scalar_impl.h:37:61
	add	r15, r8
.Ltmp302:
	cmp	r15, r8
	mov	r2, r9
	mov	108(r1), r15                    ; 2-byte Folded Reload
	.loc	2 38 41 is_stmt 1               ; ./scalar_impl.h:38:41
	add	r15, r8
.Ltmp303:
	.loc	2 0 41 is_stmt 0                ; ./scalar_impl.h:0:41
	mov	r8, 110(r1)                     ; 2-byte Folded Spill
.Ltmp304:
	.loc	2 38 41                         ; ./scalar_impl.h:38:41
	cmp	r15, r8
	mov	#1, r7
	bic	r2, r7
	.loc	2 37 61 is_stmt 1               ; ./scalar_impl.h:37:61
	mov	#1, r8
	bic	r9, r8
.Ltmp305:
	.loc	2 0 61 is_stmt 0                ; ./scalar_impl.h:0:61
	mov	76(r1), r15                     ; 2-byte Folded Reload
	.loc	2 38 41 is_stmt 1               ; ./scalar_impl.h:38:41
	add	r15, r8
.Ltmp306:
	add	r7, r8
.Ltmp307:
	cmp	r15, r8
	mov	r2, r9
	mov	r8, 108(r1)                     ; 2-byte Folded Spill
.Ltmp308:
	cmp	r15, r8
	jeq	.LBB0_100
.Ltmp309:
; %bb.99:
	.loc	2 0 41 is_stmt 0                ; ./scalar_impl.h:0:41
	mov	#1, r7
	bic	r9, r7
.Ltmp310:
.LBB0_100:
	mov	132(r1), r15                    ; 2-byte Folded Reload
	.loc	2 38 41                         ; ./scalar_impl.h:38:41
	add	r15, r7
.Ltmp311:
	cmp	r15, r7
	mov	r2, r9
	mov	66(r1), r15                     ; 2-byte Folded Reload
	.loc	2 37 61 is_stmt 1               ; ./scalar_impl.h:37:61
	add	r15, r7
.Ltmp312:
	cmp	r15, r7
	mov	#1, r6
	bic	r2, r6
	.loc	2 38 41                         ; ./scalar_impl.h:38:41
	mov	#1, r5
	bic	r9, r5
.Ltmp313:
	.loc	2 0 41 is_stmt 0                ; ./scalar_impl.h:0:41
	mov	80(r1), r15                     ; 2-byte Folded Reload
	.loc	2 37 61 is_stmt 1               ; ./scalar_impl.h:37:61
	add	r15, r5
.Ltmp314:
	add	r6, r5
.Ltmp315:
	cmp	r15, r5
	mov	r2, r9
	mov	r5, 128(r1)                     ; 2-byte Folded Spill
.Ltmp316:
	cmp	r15, r5
	jeq	.LBB0_102
.Ltmp317:
; %bb.101:
	.loc	2 0 61 is_stmt 0                ; ./scalar_impl.h:0:61
	mov	#1, r6
	bic	r9, r6
.Ltmp318:
.LBB0_102:
	mov	126(r1), r15                    ; 2-byte Folded Reload
	.loc	2 37 61                         ; ./scalar_impl.h:37:61
	add	r15, r6
.Ltmp319:
	cmp	r15, r6
	mov	r2, r9
	mov	78(r1), r15                     ; 2-byte Folded Reload
	.loc	2 38 41 is_stmt 1               ; ./scalar_impl.h:38:41
	add	r15, r6
.Ltmp320:
	cmp	r15, r6
	mov	#1, r5
	bic	r2, r5
	.loc	2 37 61                         ; ./scalar_impl.h:37:61
	mov	#1, r15
	bic	r9, r15
.Ltmp321:
	.loc	2 0 61 is_stmt 0                ; ./scalar_impl.h:0:61
	mov	88(r1), r11                     ; 2-byte Folded Reload
	.loc	2 38 41 is_stmt 1               ; ./scalar_impl.h:38:41
	add	r11, r15
.Ltmp322:
	add	r5, r15
.Ltmp323:
	cmp	r11, r15
	mov	r2, r9
	mov	r15, 62(r1)                     ; 2-byte Folded Spill
.Ltmp324:
	cmp	r11, r15
	jeq	.LBB0_104
.Ltmp325:
; %bb.103:
	.loc	2 0 41 is_stmt 0                ; ./scalar_impl.h:0:41
	mov	#1, r5
	bic	r9, r5
.Ltmp326:
.LBB0_104:
	mov	130(r1), r15                    ; 2-byte Folded Reload
	.loc	2 38 41                         ; ./scalar_impl.h:38:41
	add	r15, r5
.Ltmp327:
	cmp	r15, r5
	mov	r2, r9
	mov	82(r1), r15                     ; 2-byte Folded Reload
	.loc	2 37 61 is_stmt 1               ; ./scalar_impl.h:37:61
	add	r15, r5
.Ltmp328:
	.loc	2 0 61 is_stmt 0                ; ./scalar_impl.h:0:61
	mov	r5, 130(r1)                     ; 2-byte Folded Spill
.Ltmp329:
	.loc	2 37 61                         ; ./scalar_impl.h:37:61
	cmp	r15, r5
	mov	#1, r8
	bic	r2, r8
	.loc	2 38 41 is_stmt 1               ; ./scalar_impl.h:38:41
	mov	#1, r15
	bic	r9, r15
.Ltmp330:
	.loc	2 0 41 is_stmt 0                ; ./scalar_impl.h:0:41
	mov	92(r1), r11                     ; 2-byte Folded Reload
	.loc	2 37 61 is_stmt 1               ; ./scalar_impl.h:37:61
	add	r11, r15
.Ltmp331:
	add	r8, r15
.Ltmp332:
	cmp	r11, r15
	mov	r2, r9
	mov	r15, 126(r1)                    ; 2-byte Folded Spill
.Ltmp333:
	cmp	r11, r15
	jeq	.LBB0_106
.Ltmp334:
; %bb.105:
	.loc	2 0 61 is_stmt 0                ; ./scalar_impl.h:0:61
	mov	#1, r8
	bic	r9, r8
.Ltmp335:
.LBB0_106:
	mov	114(r1), r15                    ; 2-byte Folded Reload
	.loc	2 37 61                         ; ./scalar_impl.h:37:61
	add	r15, r8
.Ltmp336:
	cmp	r15, r8
	mov	r2, r9
	mov	90(r1), r15                     ; 2-byte Folded Reload
	.loc	2 38 41 is_stmt 1               ; ./scalar_impl.h:38:41
	add	r15, r8
.Ltmp337:
	.loc	2 0 41 is_stmt 0                ; ./scalar_impl.h:0:41
	mov	r8, 64(r1)                      ; 2-byte Folded Spill
.Ltmp338:
	.loc	2 38 41                         ; ./scalar_impl.h:38:41
	cmp	r15, r8
	mov	#1, r15
	bic	r2, r15
	.loc	2 37 61 is_stmt 1               ; ./scalar_impl.h:37:61
	mov	#1, r8
	bic	r9, r8
.Ltmp339:
	.loc	2 0 61 is_stmt 0                ; ./scalar_impl.h:0:61
	mov	104(r1), r11                    ; 2-byte Folded Reload
	.loc	2 38 41 is_stmt 1               ; ./scalar_impl.h:38:41
	add	r11, r8
.Ltmp340:
	.loc	2 0 41 is_stmt 0                ; ./scalar_impl.h:0:41
	mov	r15, 144(r1)                    ; 2-byte Folded Spill
	.loc	2 38 41                         ; ./scalar_impl.h:38:41
	add	r15, r8
.Ltmp341:
	cmp	r11, r8
	mov	r2, r9
	mov	r8, 60(r1)                      ; 2-byte Folded Spill
.Ltmp342:
	cmp	r11, r8
	jeq	.LBB0_108
.Ltmp343:
; %bb.107:
	.loc	2 0 41                          ; ./scalar_impl.h:0:41
	mov	#1, r15
	bic	r9, r15
	mov	r15, 144(r1)                    ; 2-byte Folded Spill
.Ltmp344:
.LBB0_108:
	mov	r4, 114(r1)                     ; 2-byte Folded Spill
.Ltmp345:
	.loc	2 65 61 is_stmt 1               ; ./scalar_impl.h:65:61
	cmp	r13, r14
	mov	#1, r9
	bic	r2, r9
	add	r13, r9
	tst	r14
	mov	r2, r13
	rra	r13
	and	#1, r13
	sub	r13, r9
	mov	#1, r13
	mov	26(r1), r14                     ; 2-byte Folded Reload
	bic	r14, r13
	add	r9, r13
.Ltmp346:
	.loc	2 66 47                         ; ./scalar_impl.h:66:47
	swpb	r13
.Ltmp347:
	sxt	r13
	rra	r13
	rra	r13
	rra	r13
	rra	r13
	rra	r13
	rra	r13
	rra	r13
	mov	94(r1), r14                     ; 2-byte Folded Reload
	.loc	2 66 41 is_stmt 0               ; ./scalar_impl.h:66:41
	add	r13, r14
.Ltmp348:
	.loc	2 0 41                          ; ./scalar_impl.h:0:41
	mov	r14, 94(r1)                     ; 2-byte Folded Spill
.Ltmp349:
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	cmp	r13, r14
	mov	#1, r14
	bic	r2, r14
	mov	112(r1), r9                     ; 2-byte Folded Reload
	add	r13, r9
	add	r14, r9
.Ltmp350:
	cmp	r13, r9
	mov	r2, r15
	mov	r9, 112(r1)                     ; 2-byte Folded Spill
.Ltmp351:
	cmp	r13, r9
.Ltmp352:
	jeq	.LBB0_110
.Ltmp353:
; %bb.109:
	.loc	2 0 41                          ; ./scalar_impl.h:0:41
	mov	#1, r14
	bic	r15, r14
.Ltmp354:
.LBB0_110:
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	add	r13, r12
	add	r12, r14
.Ltmp355:
	cmp	r12, r14
	mov	r2, r14
.Ltmp356:
	cmp	r13, r12
	mov	r2, r12
	sub	r10, r13
	mov	#1, r10
	bic	r12, r10
	add	r13, r10
	mov	#1, r15
	bic	r14, r15
	add	r10, r15
.Ltmp357:
	.loc	2 68 16 is_stmt 1               ; ./scalar_impl.h:68:16
	swpb	r15
.Ltmp358:
	sxt	r15
	rra	r15
	rra	r15
	rra	r15
	rra	r15
	rra	r15
	rra	r15
	rra	r15
.Ltmp359:
	.loc	2 0 16 is_stmt 0                ; ./scalar_impl.h:0:16
	mov	98(r1), r14                     ; 2-byte Folded Reload
	.loc	2 65 61 is_stmt 1               ; ./scalar_impl.h:65:61
	mov	r14, r12
	add	r15, r12
	mov	r12, r13
	add	#27029, r13
.Ltmp360:
	.loc	2 0 61 is_stmt 0                ; ./scalar_impl.h:0:61
	mov	r13, 24(r1)                     ; 2-byte Folded Spill
.Ltmp361:
	.loc	2 65 61                         ; ./scalar_impl.h:65:61
	cmp	r12, r13
	mov	r2, r13
	cmp	r14, r12
	mov	r2, r14
	mov	#1, r12
	bic	r13, r12
	mov	#1, r4
	bic	r14, r4
	mov	142(r1), r13                    ; 2-byte Folded Reload
	add	r15, r13
	add	r4, r13
	mov	r13, r10
	add	r12, r10
	add	#16592, r10
.Ltmp362:
	cmp	r13, r10
	mov	r2, r14
	mov	r10, 26(r1)                     ; 2-byte Folded Spill
.Ltmp363:
	cmp	r13, r10
	jeq	.LBB0_112
.Ltmp364:
; %bb.111:
	.loc	2 0 61                          ; ./scalar_impl.h:0:61
	mov	#1, r12
	bic	r14, r12
.Ltmp365:
.LBB0_112:
	mov	142(r1), r10                    ; 2-byte Folded Reload
	.loc	2 65 61                         ; ./scalar_impl.h:65:61
	cmp	r10, r13
	mov	r2, r14
	cmp	r10, r13
	jeq	.LBB0_114
.Ltmp366:
; %bb.113:
	.loc	2 0 61                          ; ./scalar_impl.h:0:61
	mov	#1, r4
	bic	r14, r4
.Ltmp367:
.LBB0_114:
	mov	r6, 66(r1)                      ; 2-byte Folded Spill
	mov	116(r1), r13                    ; 2-byte Folded Reload
.Ltmp368:
	.loc	2 66 29 is_stmt 1               ; ./scalar_impl.h:66:29
	mov	r13, r8
	add	#30845, r8
	cmp	r13, r8
	mov	#1, r9
	bic	r2, r9
	mov	70(r1), r14                     ; 2-byte Folded Reload
	mov	r14, r10
	add	r9, r10
	add	#-20871, r10
	cmp	r14, r10
	mov	r2, r13
	cmp	r14, r10
	jeq	.LBB0_116
.Ltmp369:
; %bb.115:
	.loc	2 0 29 is_stmt 0                ; ./scalar_impl.h:0:29
	mov	#1, r9
	bic	r13, r9
.Ltmp370:
.LBB0_116:
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	mov	56(r1), r13                     ; 2-byte Folded Reload
	cmp	r13, r8
	mov	r2, r13
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	tst	r9
	mov	r2, r5
	add	#-1, r9
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	tst	r10
	mov	r10, 92(r1)                     ; 2-byte Folded Spill
	mov	r8, 88(r1)                      ; 2-byte Folded Spill
	jeq	.LBB0_118
.Ltmp371:
; %bb.117:
	.loc	2 0 41                          ; ./scalar_impl.h:0:41
	clr	r14
	jmp	.LBB0_119
.Ltmp372:
.LBB0_118:
	mov	#1, r14
	bic	r13, r14
.Ltmp373:
.LBB0_119:
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	cmp	r14, r9
	mov	r2, r14
.Ltmp374:
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	mov	114(r1), r11                    ; 2-byte Folded Reload
	inc	r11
	tst	r11
	mov	r2, r6
	rra	r6
	and	#1, r6
	mov	68(r1), r13                     ; 2-byte Folded Reload
	add	r13, r6
	mov	r11, 104(r1)                    ; 2-byte Folded Spill
	mov	r11, r13
	bis	r6, r13
	tst	r13
	mov	r2, r13
	mov	r2, r10
	rra	r5
	and	#1, r5
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	mov	#1, r11
	bic	r14, r11
	mov	r5, 78(r1)                      ; 2-byte Folded Spill
	add	r5, r11
	clr	r14
	sub	r11, r14
.Ltmp375:
	.loc	2 68 16 is_stmt 1               ; ./scalar_impl.h:68:16
	swpb	r14
.Ltmp376:
	mov.b	r14, r14
	clrc
	rrc	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
.Ltmp377:
	.loc	2 65 61                         ; ./scalar_impl.h:65:61
	bis	#-6, r14
.Ltmp378:
	.loc	2 66 47                         ; ./scalar_impl.h:66:47
	mov	96(r1), r11                     ; 2-byte Folded Reload
.Ltmp379:
	cmp	r14, r11
.Ltmp380:
	mov	r2, r11
	mov	140(r1), r14                    ; 2-byte Folded Reload
	cmp	#-1, r14
	mov	r2, r8
	cmp	#-1, r14
	jeq	.LBB0_121
.Ltmp381:
; %bb.120:
	.loc	2 0 47 is_stmt 0                ; ./scalar_impl.h:0:47
	rra	r8
	mov	#1, r14
	bic	r8, r14
	jmp	.LBB0_122
.Ltmp382:
.LBB0_121:
	mov	#1, r14
	bic	r11, r14
.Ltmp383:
.LBB0_122:
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	mov	104(r1), r11                    ; 2-byte Folded Reload
	cmp	r14, r11
	mov	r2, r14
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	rra	r10
	and	#1, r10
	add	#-1, r10
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	tst	r6
	mov	r7, 132(r1)                     ; 2-byte Folded Spill
	jeq	.LBB0_124
.Ltmp384:
; %bb.123:
	.loc	2 0 41                          ; ./scalar_impl.h:0:41
	clr	r11
	jmp	.LBB0_125
.Ltmp385:
.LBB0_124:
	mov	#1, r11
	bic	r14, r11
.Ltmp386:
.LBB0_125:
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	cmp	r11, r10
	mov	r2, r14
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	rra	r13
	mov	#1, r8
	bic	r13, r8
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	mov	#1, r11
	bic	r14, r11
	mov	r8, 14(r1)                      ; 2-byte Folded Spill
	add	r8, r11
	clr	r13
	sub	r11, r13
.Ltmp387:
	.loc	2 68 16 is_stmt 1               ; ./scalar_impl.h:68:16
	swpb	r13
.Ltmp388:
	mov.b	r13, r13
	clrc
	rrc	r13
	rra	r13
	rra	r13
	rra	r13
	rra	r13
	rra	r13
	rra	r13
.Ltmp389:
	.loc	2 65 61                         ; ./scalar_impl.h:65:61
	mov	r13, r14
	add	#-1, r14
	.loc	2 66 47                         ; ./scalar_impl.h:66:47
	mov	106(r1), r11                    ; 2-byte Folded Reload
.Ltmp390:
	cmp	r14, r11
.Ltmp391:
	mov	r2, r11
	.loc	2 65 61                         ; ./scalar_impl.h:65:61
	tst	r13
	mov	r2, r14
	rra	r14
	and	#1, r14
	clr	r7
	sub	r14, r7
	mov	134(r1), r14                    ; 2-byte Folded Reload
	.loc	2 66 47                         ; ./scalar_impl.h:66:47
	cmp	r7, r14
	mov	r2, r8
	cmp	r7, r14
	jeq	.LBB0_127
.Ltmp392:
; %bb.126:
	.loc	2 0 47 is_stmt 0                ; ./scalar_impl.h:0:47
	mov	#1, r14
	bic	r8, r14
	jmp	.LBB0_128
.Ltmp393:
.LBB0_127:
	mov	#1, r14
	bic	r11, r14
.Ltmp394:
.LBB0_128:
	mov	110(r1), r8                     ; 2-byte Folded Reload
	mov	132(r1), r7                     ; 2-byte Folded Reload
	mov	r10, 16(r1)                     ; 2-byte Folded Spill
	.loc	2 65 61 is_stmt 1               ; ./scalar_impl.h:65:61
	tst	r13
	mov	r2, r11
	.loc	2 66 47                         ; ./scalar_impl.h:66:47
	tst	r13
	jeq	.LBB0_130
.Ltmp395:
; %bb.129:
	.loc	2 0 47 is_stmt 0                ; ./scalar_impl.h:0:47
	rra	r11
	mov	#1, r14
	bic	r11, r14
.Ltmp396:
.LBB0_130:
	.loc	2 65 61 is_stmt 1               ; ./scalar_impl.h:65:61
	add	r15, r4
	mov	r4, r13
	add	#-1, r13
	add	r13, r12
.Ltmp397:
	cmp	r13, r12
	mov	r2, r5
	mov	144(r1), r13                    ; 2-byte Folded Reload
	mov	138(r1), r12                    ; 2-byte Folded Reload
.Ltmp398:
	.loc	2 38 41                         ; ./scalar_impl.h:38:41
	add	r12, r13
.Ltmp399:
	cmp	r12, r13
	mov	r2, r12
	mov	84(r1), r11                     ; 2-byte Folded Reload
	.loc	2 37 61                         ; ./scalar_impl.h:37:61
	add	r11, r13
.Ltmp400:
	.loc	2 0 61 is_stmt 0                ; ./scalar_impl.h:0:61
	mov	r13, 144(r1)                    ; 2-byte Folded Spill
.Ltmp401:
	.loc	2 37 61                         ; ./scalar_impl.h:37:61
	cmp	r11, r13
	mov	#1, r10
	bic	r2, r10
	.loc	2 38 41 is_stmt 1               ; ./scalar_impl.h:38:41
	mov	#1, r13
	bic	r12, r13
.Ltmp402:
	.loc	2 0 41 is_stmt 0                ; ./scalar_impl.h:0:41
	mov	86(r1), r11                     ; 2-byte Folded Reload
	.loc	2 37 61 is_stmt 1               ; ./scalar_impl.h:37:61
	add	r11, r13
.Ltmp403:
	add	r10, r13
.Ltmp404:
	cmp	r11, r13
	mov	r2, r12
	mov	r13, 138(r1)                    ; 2-byte Folded Spill
.Ltmp405:
	cmp	r11, r13
	jeq	.LBB0_132
.Ltmp406:
; %bb.131:
	.loc	2 0 61 is_stmt 0                ; ./scalar_impl.h:0:61
	mov	#1, r10
	bic	r12, r10
.Ltmp407:
.LBB0_132:
	mov	r10, 22(r1)                     ; 2-byte Folded Spill
.Ltmp408:
	.loc	2 66 29 is_stmt 1               ; ./scalar_impl.h:66:29
	inc	r8
	tst	r8
	mov	r2, r10
	rra	r10
	and	#1, r10
	mov	108(r1), r12                    ; 2-byte Folded Reload
	add	r12, r10
	mov	r8, r12
	bis	r10, r12
	tst	r12
	mov	r2, r11
	mov	r2, r12
	mov	r8, 82(r1)                      ; 2-byte Folded Spill
	.loc	2 66 41 is_stmt 0               ; ./scalar_impl.h:66:41
	cmp	r14, r8
	mov	r2, r13
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	rra	r12
	and	#1, r12
	add	#-1, r12
	mov	r10, 80(r1)                     ; 2-byte Folded Spill
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	tst	r10
	jeq	.LBB0_134
.Ltmp409:
; %bb.133:
	.loc	2 0 41                          ; ./scalar_impl.h:0:41
	clr	r14
	jmp	.LBB0_135
.Ltmp410:
.LBB0_134:
	mov	#1, r14
	bic	r13, r14
.Ltmp411:
.LBB0_135:
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	cmp	r14, r12
	mov	r2, r13
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	rra	r11
	mov	#1, r14
	bic	r11, r14
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	mov	#1, r11
	bic	r13, r11
	mov	r14, 10(r1)                     ; 2-byte Folded Spill
	add	r14, r11
	clr	r14
	sub	r11, r14
.Ltmp412:
	.loc	2 68 16 is_stmt 1               ; ./scalar_impl.h:68:16
	swpb	r14
.Ltmp413:
	mov.b	r14, r14
	clrc
	rrc	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
.Ltmp414:
	.loc	2 65 61                         ; ./scalar_impl.h:65:61
	mov	r14, r13
	add	#-1, r13
	.loc	2 66 47                         ; ./scalar_impl.h:66:47
	cmp	r13, r7
	mov	r2, r11
	.loc	2 65 61                         ; ./scalar_impl.h:65:61
	tst	r14
	mov	r2, r13
	rra	r13
	and	#1, r13
	clr	r8
	sub	r13, r8
	mov	128(r1), r7                     ; 2-byte Folded Reload
	.loc	2 66 47                         ; ./scalar_impl.h:66:47
	cmp	r8, r7
	mov	r2, r13
	cmp	r8, r7
	jeq	.LBB0_137
.Ltmp415:
; %bb.136:
	.loc	2 0 47 is_stmt 0                ; ./scalar_impl.h:0:47
	mov	#1, r7
	bic	r13, r7
	.loc	2 65 61 is_stmt 1               ; ./scalar_impl.h:65:61
	tst	r14
	mov	r2, r13
	.loc	2 66 47                         ; ./scalar_impl.h:66:47
	tst	r14
	jne	.LBB0_138
	jmp	.LBB0_139
.Ltmp416:
.LBB0_137:
	.loc	2 0 47 is_stmt 0                ; ./scalar_impl.h:0:47
	mov	#1, r7
	bic	r11, r7
	.loc	2 65 61 is_stmt 1               ; ./scalar_impl.h:65:61
	tst	r14
	mov	r2, r13
	.loc	2 66 47                         ; ./scalar_impl.h:66:47
	tst	r14
	jeq	.LBB0_139
.Ltmp417:
.LBB0_138:
	.loc	2 0 47 is_stmt 0                ; ./scalar_impl.h:0:47
	rra	r13
	mov	#1, r7
	bic	r13, r7
.Ltmp418:
.LBB0_139:
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	mov	66(r1), r8                      ; 2-byte Folded Reload
	inc	r8
	tst	r8
	mov	r2, r10
	rra	r10
	and	#1, r10
	mov	62(r1), r13                     ; 2-byte Folded Reload
	add	r13, r10
	mov	r8, r13
	bis	r10, r13
	tst	r13
	mov	r2, r14
.Ltmp419:
	mov	r2, r11
	mov	r8, 86(r1)                      ; 2-byte Folded Spill
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	cmp	r7, r8
	mov	r2, r13
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	rra	r11
	and	#1, r11
	add	#-1, r11
	mov	r10, 84(r1)                     ; 2-byte Folded Spill
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	tst	r10
	mov	r6, 90(r1)                      ; 2-byte Folded Spill
	jeq	.LBB0_141
.Ltmp420:
; %bb.140:
	.loc	2 0 41                          ; ./scalar_impl.h:0:41
	clr	r8
	jmp	.LBB0_142
.Ltmp421:
.LBB0_141:
	mov	#1, r8
	bic	r13, r8
.Ltmp422:
.LBB0_142:
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	cmp	r8, r11
	mov	r2, r13
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	rra	r14
	mov	#1, r7
	bic	r14, r7
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	mov	#1, r8
	bic	r13, r8
	mov	r7, 12(r1)                      ; 2-byte Folded Spill
	add	r7, r8
	clr	r14
	sub	r8, r14
.Ltmp423:
	.loc	2 68 16 is_stmt 1               ; ./scalar_impl.h:68:16
	swpb	r14
.Ltmp424:
	mov.b	r14, r14
	clrc
	rrc	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
	rra	r14
.Ltmp425:
	.loc	2 65 61                         ; ./scalar_impl.h:65:61
	mov	r14, r13
	add	#-1, r13
	.loc	2 66 47                         ; ./scalar_impl.h:66:47
	mov	130(r1), r8                     ; 2-byte Folded Reload
.Ltmp426:
	cmp	r13, r8
.Ltmp427:
	mov	r2, r13
	.loc	2 65 61                         ; ./scalar_impl.h:65:61
	tst	r14
	mov	r2, r8
	rra	r8
	and	#1, r8
	clr	r7
	sub	r8, r7
	mov	126(r1), r6                     ; 2-byte Folded Reload
	.loc	2 66 47                         ; ./scalar_impl.h:66:47
	cmp	r7, r6
	mov	r2, r8
	cmp	r7, r6
	jeq	.LBB0_144
.Ltmp428:
; %bb.143:
	.loc	2 0 47 is_stmt 0                ; ./scalar_impl.h:0:47
	mov	#1, r7
	bic	r8, r7
	jmp	.LBB0_145
.Ltmp429:
.LBB0_144:
	mov	#1, r7
	bic	r13, r7
.Ltmp430:
.LBB0_145:
	.loc	2 65 61 is_stmt 1               ; ./scalar_impl.h:65:61
	cmp	r15, r4
	mov	#1, r13
	bic	r2, r13
	add	r15, r13
	tst	r4
	mov	r2, r15
	rra	r15
	and	#1, r15
	sub	r15, r13
	mov	#1, r15
	bic	r5, r15
	add	r13, r15
.Ltmp431:
	.loc	2 66 47                         ; ./scalar_impl.h:66:47
	swpb	r15
.Ltmp432:
	sxt	r15
	rra	r15
	rra	r15
	rra	r15
	rra	r15
	rra	r15
	rra	r15
	rra	r15
	mov	88(r1), r13                     ; 2-byte Folded Reload
	.loc	2 66 41 is_stmt 0               ; ./scalar_impl.h:66:41
	add	r15, r13
.Ltmp433:
	.loc	2 0 41                          ; ./scalar_impl.h:0:41
	mov	r13, 88(r1)                     ; 2-byte Folded Spill
.Ltmp434:
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	cmp	r15, r13
	mov	#1, r13
	bic	r2, r13
	mov	92(r1), r6                      ; 2-byte Folded Reload
	add	r15, r6
	add	r13, r6
.Ltmp435:
	cmp	r15, r6
	mov	r2, r8
	mov	r6, 92(r1)                      ; 2-byte Folded Spill
.Ltmp436:
	cmp	r15, r6
.Ltmp437:
	jeq	.LBB0_147
.Ltmp438:
; %bb.146:
	.loc	2 0 41                          ; ./scalar_impl.h:0:41
	mov	#1, r13
	bic	r8, r13
.Ltmp439:
.LBB0_147:
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	add	r15, r9
	add	r9, r13
.Ltmp440:
	cmp	r9, r13
	mov	r2, r8
	cmp	r15, r9
	mov	r2, r13
.Ltmp441:
	mov	78(r1), r10                     ; 2-byte Folded Reload
	sub	r10, r15
	mov	#1, r9
	bic	r13, r9
	add	r15, r9
	mov	#1, r13
	bic	r8, r13
	add	r9, r13
.Ltmp442:
	.loc	2 68 16 is_stmt 1               ; ./scalar_impl.h:68:16
	swpb	r13
.Ltmp443:
	sxt	r13
	rra	r13
	rra	r13
	rra	r13
	rra	r13
	rra	r13
	rra	r13
	rra	r13
.Ltmp444:
	.loc	2 0 16 is_stmt 0                ; ./scalar_impl.h:0:16
	mov	96(r1), r15                     ; 2-byte Folded Reload
	.loc	2 65 61 is_stmt 1               ; ./scalar_impl.h:65:61
	mov	r15, r5
	add	r13, r5
	mov	r5, r4
	add	#6, r4
.Ltmp445:
	cmp	r5, r4
	mov	#1, r9
	bic	r2, r9
	cmp	r15, r5
	mov	#1, r15
	bic	r2, r15
	mov	140(r1), r6                     ; 2-byte Folded Reload
	add	r13, r6
	add	r15, r6
	mov	r6, r10
	add	r9, r10
.Ltmp446:
	.loc	2 0 61 is_stmt 0                ; ./scalar_impl.h:0:61
	mov	r10, 20(r1)                     ; 2-byte Folded Spill
.Ltmp447:
	.loc	2 65 61                         ; ./scalar_impl.h:65:61
	cmp	r6, r10
	mov	r2, r8
	mov	r4, 18(r1)                      ; 2-byte Folded Spill
.Ltmp448:
	cmp	r5, r4
	jhs	.LBB0_149
.Ltmp449:
; %bb.148:
	.loc	2 0 61                          ; ./scalar_impl.h:0:61
	mov	#1, r9
	bic	r8, r9
.Ltmp450:
.LBB0_149:
	mov	140(r1), r5                     ; 2-byte Folded Reload
	.loc	2 65 61                         ; ./scalar_impl.h:65:61
	cmp	r5, r6
	mov	r2, r8
	cmp	r5, r6
	mov	16(r1), r10                     ; 2-byte Folded Reload
	jeq	.LBB0_151
.Ltmp451:
; %bb.150:
	.loc	2 0 61                          ; ./scalar_impl.h:0:61
	mov	#1, r15
	bic	r8, r15
.Ltmp452:
.LBB0_151:
	.loc	2 65 61                         ; ./scalar_impl.h:65:61
	tst	r14
	mov	r2, r6
	.loc	2 66 47 is_stmt 1               ; ./scalar_impl.h:66:47
	tst	r14
	mov	64(r1), r8                      ; 2-byte Folded Reload
	jeq	.LBB0_153
.Ltmp453:
; %bb.152:
	.loc	2 0 47 is_stmt 0                ; ./scalar_impl.h:0:47
	rra	r6
	mov	#1, r7
	bic	r6, r7
.Ltmp454:
.LBB0_153:
	.loc	2 65 61 is_stmt 1               ; ./scalar_impl.h:65:61
	add	r13, r15
	mov	r15, r14
	add	#-1, r14
	add	r14, r9
.Ltmp455:
	cmp	r14, r9
	mov	r2, 6(r1)                       ; 2-byte Folded Spill
.Ltmp456:
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	inc	r8
	tst	r8
	mov	r2, r14
	rra	r14
	and	#1, r14
	mov	60(r1), r9                      ; 2-byte Folded Reload
.Ltmp457:
	add	r9, r14
	mov	r8, r9
	bis	r14, r9
	tst	r9
	mov	r2, r9
	mov	r2, r6
	mov	r8, 78(r1)                      ; 2-byte Folded Spill
	.loc	2 66 41 is_stmt 0               ; ./scalar_impl.h:66:41
	cmp	r7, r8
	mov	r2, r7
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	rra	r6
	and	#1, r6
	add	#-1, r6
	mov	r14, 76(r1)                     ; 2-byte Folded Spill
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	tst	r14
	jeq	.LBB0_155
.Ltmp458:
; %bb.154:
	.loc	2 0 41                          ; ./scalar_impl.h:0:41
	clr	r8
	jmp	.LBB0_156
.Ltmp459:
.LBB0_155:
	mov	#1, r8
	bic	r7, r8
.Ltmp460:
.LBB0_156:
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	cmp	r8, r6
	mov	r2, r8
	.loc	2 66 29                         ; ./scalar_impl.h:66:29
	rra	r9
	mov	#1, r14
	bic	r9, r14
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	mov	#1, r7
	bic	r8, r7
	mov	r14, 8(r1)                      ; 2-byte Folded Spill
	add	r14, r7
	clr	r9
	sub	r7, r9
.Ltmp461:
	.loc	2 68 16 is_stmt 1               ; ./scalar_impl.h:68:16
	swpb	r9
.Ltmp462:
	mov.b	r9, r9
	clrc
	rrc	r9
	rra	r9
	rra	r9
	rra	r9
	rra	r9
	rra	r9
	rra	r9
.Ltmp463:
	.loc	2 65 61                         ; ./scalar_impl.h:65:61
	mov	r9, r4
	add	#511, r4
	cmp	r9, r4
	mov	#1, r7
	bic	r2, r7
.Ltmp464:
	.loc	2 0 61 is_stmt 0                ; ./scalar_impl.h:0:61
	mov	138(r1), r14                    ; 2-byte Folded Reload
	.loc	2 66 47 is_stmt 1               ; ./scalar_impl.h:66:47
	cmp	r7, r14
	mov	r2, r8
	mov	144(r1), r5                     ; 2-byte Folded Reload
	cmp	r4, r5
	mov	r2, r5
	cmp	r7, r14
	jeq	.LBB0_158
.Ltmp465:
; %bb.157:
	.loc	2 0 47 is_stmt 0                ; ./scalar_impl.h:0:47
	mov	#1, r14
	bic	r8, r14
	mov	r14, 56(r1)                     ; 2-byte Folded Spill
	mov	106(r1), r5                     ; 2-byte Folded Reload
	.loc	2 65 61 is_stmt 1               ; ./scalar_impl.h:65:61
	cmp	r9, r4
	jlo	.LBB0_159
	jmp	.LBB0_160
.Ltmp466:
.LBB0_158:
	.loc	2 0 61 is_stmt 0                ; ./scalar_impl.h:0:61
	mov	#1, r14
	bic	r5, r14
	mov	r14, 56(r1)                     ; 2-byte Folded Spill
	mov	106(r1), r5                     ; 2-byte Folded Reload
	.loc	2 65 61                         ; ./scalar_impl.h:65:61
	cmp	r9, r4
	jhs	.LBB0_160
.Ltmp467:
.LBB0_159:
	.loc	2 0 61                          ; ./scalar_impl.h:0:61
	clr	r7
.Ltmp468:
.LBB0_160:
	.loc	2 66 47 is_stmt 1               ; ./scalar_impl.h:66:47
	tst	r7
	mov	r2, r9
.Ltmp469:
	tst	r7
	jeq	.LBB0_162
.Ltmp470:
; %bb.161:
	.loc	2 0 47 is_stmt 0                ; ./scalar_impl.h:0:47
	rra	r9
	mov	#1, r14
	bic	r9, r14
	mov	r14, 56(r1)                     ; 2-byte Folded Spill
.Ltmp471:
.LBB0_162:
	.loc	2 65 61 is_stmt 1               ; ./scalar_impl.h:65:61
	cmp	r13, r15
	mov	#1, r9
	bic	r2, r9
	add	r13, r9
	tst	r15
	mov	r2, r13
	rra	r13
	and	#1, r13
	sub	r13, r9
	mov	#1, r13
	mov	6(r1), r14                      ; 2-byte Folded Reload
	bic	r14, r13
	add	r9, r13
.Ltmp472:
	.loc	2 66 47                         ; ./scalar_impl.h:66:47
	swpb	r13
.Ltmp473:
	sxt	r13
	rra	r13
	rra	r13
	rra	r13
	rra	r13
	rra	r13
	rra	r13
	rra	r13
	mov	104(r1), r14                    ; 2-byte Folded Reload
	.loc	2 66 41 is_stmt 0               ; ./scalar_impl.h:66:41
	add	r13, r14
.Ltmp474:
	.loc	2 0 41                          ; ./scalar_impl.h:0:41
	mov	r14, 104(r1)                    ; 2-byte Folded Spill
.Ltmp475:
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	cmp	r13, r14
	mov	#1, r14
	bic	r2, r14
	mov	90(r1), r9                      ; 2-byte Folded Reload
	add	r13, r9
	add	r14, r9
.Ltmp476:
	cmp	r13, r9
	mov	r2, r15
	mov	r9, 90(r1)                      ; 2-byte Folded Spill
.Ltmp477:
	cmp	r13, r9
.Ltmp478:
	.loc	2 0 41                          ; ./scalar_impl.h:0:41
	mov	132(r1), r9                     ; 2-byte Folded Reload
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	jeq	.LBB0_164
.Ltmp479:
; %bb.163:
	.loc	2 0 41                          ; ./scalar_impl.h:0:41
	mov	#1, r14
	bic	r15, r14
.Ltmp480:
.LBB0_164:
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	add	r13, r10
	add	r10, r14
.Ltmp481:
	cmp	r10, r14
	mov	r2, r14
.Ltmp482:
	cmp	r13, r10
	mov	r2, r15
	mov	14(r1), r10                     ; 2-byte Folded Reload
	sub	r10, r13
	mov	#1, r10
	bic	r15, r10
	add	r13, r10
	mov	#1, r13
	bic	r14, r13
	add	r10, r13
.Ltmp483:
	.loc	2 68 16 is_stmt 1               ; ./scalar_impl.h:68:16
	swpb	r13
.Ltmp484:
	sxt	r13
	rra	r13
	rra	r13
	rra	r13
	rra	r13
	rra	r13
	rra	r13
	rra	r13
.Ltmp485:
	.loc	2 65 61                         ; ./scalar_impl.h:65:61
	mov	r5, r4
	add	r13, r4
	cmp	r5, r4
	mov	#1, r14
	bic	r2, r14
	mov	134(r1), r8                     ; 2-byte Folded Reload
	mov	r8, r10
	add	r13, r10
	add	r14, r10
	cmp	r8, r10
	mov	r2, r15
	cmp	r8, r10
	jeq	.LBB0_166
.Ltmp486:
; %bb.165:
	.loc	2 0 61 is_stmt 0                ; ./scalar_impl.h:0:61
	mov	#1, r14
	bic	r15, r14
.Ltmp487:
.LBB0_166:
	.loc	2 65 61                         ; ./scalar_impl.h:65:61
	inc	r4
.Ltmp488:
	tst	r4
	mov	r2, r15
	rra	r15
	and	#1, r15
	add	r15, r10
.Ltmp489:
	mov	r4, r15
	mov	r10, 106(r1)                    ; 2-byte Folded Spill
.Ltmp490:
	bis	r10, r15
	tst	r15
	mov	r2, r15
	add	r13, r14
	rra	r15
	and	#1, r15
	mov	r14, r10
	add	#-1, r10
	add	r10, r15
.Ltmp491:
	cmp	r10, r15
	mov	r2, r15
.Ltmp492:
	cmp	r13, r14
	mov	#1, r10
	bic	r2, r10
	add	r13, r10
	tst	r14
	mov	r2, r13
	rra	r13
	and	#1, r13
	sub	r13, r10
	mov	#1, r13
	bic	r15, r13
	add	r10, r13
.Ltmp493:
	.loc	2 66 47 is_stmt 1               ; ./scalar_impl.h:66:47
	swpb	r13
.Ltmp494:
	sxt	r13
	rra	r13
	rra	r13
	rra	r13
	rra	r13
	rra	r13
	rra	r13
	rra	r13
	mov	82(r1), r14                     ; 2-byte Folded Reload
	.loc	2 66 41 is_stmt 0               ; ./scalar_impl.h:66:41
	add	r13, r14
.Ltmp495:
	.loc	2 0 41                          ; ./scalar_impl.h:0:41
	mov	r14, 82(r1)                     ; 2-byte Folded Spill
.Ltmp496:
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	cmp	r13, r14
	mov	#1, r14
	bic	r2, r14
	mov	80(r1), r10                     ; 2-byte Folded Reload
	add	r13, r10
	add	r14, r10
.Ltmp497:
	cmp	r13, r10
	mov	r2, r15
	mov	r10, 80(r1)                     ; 2-byte Folded Spill
.Ltmp498:
	cmp	r13, r10
.Ltmp499:
	jeq	.LBB0_168
.Ltmp500:
; %bb.167:
	.loc	2 0 41                          ; ./scalar_impl.h:0:41
	mov	#1, r14
	bic	r15, r14
.Ltmp501:
.LBB0_168:
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	add	r13, r12
	add	r12, r14
.Ltmp502:
	cmp	r12, r14
	mov	r2, r14
.Ltmp503:
	cmp	r13, r12
	mov	r2, r12
	mov	10(r1), r15                     ; 2-byte Folded Reload
	sub	r15, r13
	mov	#1, r15
	bic	r12, r15
	add	r13, r15
	mov	#1, r12
	bic	r14, r12
	add	r15, r12
.Ltmp504:
	.loc	2 68 16 is_stmt 1               ; ./scalar_impl.h:68:16
	swpb	r12
.Ltmp505:
	sxt	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
.Ltmp506:
	.loc	2 65 61                         ; ./scalar_impl.h:65:61
	mov	r9, r8
	add	r12, r8
	cmp	r9, r8
	mov	#1, r13
	bic	r2, r13
	mov	128(r1), r15                    ; 2-byte Folded Reload
	mov	r15, r10
	add	r12, r10
	add	r13, r10
	cmp	r15, r10
	mov	r2, r14
	cmp	r15, r10
	mov	r10, r15
	mov	96(r1), r10                     ; 2-byte Folded Reload
	jeq	.LBB0_170
.Ltmp507:
; %bb.169:
	.loc	2 0 61 is_stmt 0                ; ./scalar_impl.h:0:61
	mov	#1, r13
	bic	r14, r13
.Ltmp508:
.LBB0_170:
	.loc	2 65 61                         ; ./scalar_impl.h:65:61
	inc	r8
.Ltmp509:
	tst	r8
	mov	r2, r14
	rra	r14
	and	#1, r14
	add	r14, r15
.Ltmp510:
	mov	r8, r14
	mov	r15, 14(r1)                     ; 2-byte Folded Spill
.Ltmp511:
	bis	r15, r14
	tst	r14
	mov	r2, r14
	add	r12, r13
	rra	r14
	and	#1, r14
	mov	r13, r15
	add	#-1, r15
	add	r15, r14
.Ltmp512:
	cmp	r15, r14
	mov	r2, r14
.Ltmp513:
	cmp	r12, r13
	mov	#1, r15
	bic	r2, r15
	add	r12, r15
	tst	r13
	mov	r2, r12
	rra	r12
	and	#1, r12
	sub	r12, r15
	mov	#1, r12
	bic	r14, r12
	add	r15, r12
.Ltmp514:
	.loc	2 66 47 is_stmt 1               ; ./scalar_impl.h:66:47
	swpb	r12
.Ltmp515:
	sxt	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	mov	86(r1), r13                     ; 2-byte Folded Reload
	.loc	2 66 41 is_stmt 0               ; ./scalar_impl.h:66:41
	add	r12, r13
.Ltmp516:
	.loc	2 0 41                          ; ./scalar_impl.h:0:41
	mov	r13, 86(r1)                     ; 2-byte Folded Spill
.Ltmp517:
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	cmp	r12, r13
	mov	#1, r13
	bic	r2, r13
	mov	84(r1), r15                     ; 2-byte Folded Reload
	add	r12, r15
	add	r13, r15
.Ltmp518:
	cmp	r12, r15
	mov	r2, r14
	mov	r15, 84(r1)                     ; 2-byte Folded Spill
.Ltmp519:
	cmp	r12, r15
.Ltmp520:
	jeq	.LBB0_172
.Ltmp521:
; %bb.171:
	.loc	2 0 41                          ; ./scalar_impl.h:0:41
	mov	#1, r13
	bic	r14, r13
.Ltmp522:
.LBB0_172:
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	add	r12, r11
	add	r11, r13
.Ltmp523:
	cmp	r11, r13
	mov	r2, r13
.Ltmp524:
	cmp	r12, r11
	mov	r2, r14
	mov	12(r1), r15                     ; 2-byte Folded Reload
	sub	r15, r12
	mov	#1, r15
	bic	r14, r15
	add	r12, r15
	mov	#1, r12
	bic	r13, r12
	add	r15, r12
.Ltmp525:
	.loc	2 68 16 is_stmt 1               ; ./scalar_impl.h:68:16
	swpb	r12
.Ltmp526:
	sxt	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
.Ltmp527:
	.loc	2 0 16 is_stmt 0                ; ./scalar_impl.h:0:16
	mov	130(r1), r13                    ; 2-byte Folded Reload
	.loc	2 65 61 is_stmt 1               ; ./scalar_impl.h:65:61
	mov	r13, r11
	add	r12, r11
	cmp	r13, r11
	mov	#1, r13
	bic	r2, r13
	mov	126(r1), r9                     ; 2-byte Folded Reload
	mov	r9, r15
	add	r12, r15
	add	r13, r15
	cmp	r9, r15
	mov	r2, r14
	cmp	r9, r15
	jeq	.LBB0_174
.Ltmp528:
; %bb.173:
	.loc	2 0 61 is_stmt 0                ; ./scalar_impl.h:0:61
	mov	#1, r13
	bic	r14, r13
.Ltmp529:
.LBB0_174:
	.loc	2 65 61                         ; ./scalar_impl.h:65:61
	inc	r11
.Ltmp530:
	tst	r11
	mov	r2, r14
	rra	r14
	and	#1, r14
	add	r14, r15
.Ltmp531:
	mov	r11, r14
	mov	r15, 10(r1)                     ; 2-byte Folded Spill
.Ltmp532:
	bis	r15, r14
	tst	r14
	mov	r2, r14
	add	r12, r13
	rra	r14
	and	#1, r14
	mov	r13, r15
	add	#-1, r15
	add	r15, r14
.Ltmp533:
	cmp	r15, r14
	mov	r2, r14
.Ltmp534:
	cmp	r12, r13
	mov	#1, r15
	bic	r2, r15
	add	r12, r15
	tst	r13
	mov	r2, r12
	rra	r12
	and	#1, r12
	sub	r12, r15
	mov	#1, r12
	bic	r14, r12
	add	r15, r12
.Ltmp535:
	.loc	2 66 47 is_stmt 1               ; ./scalar_impl.h:66:47
	swpb	r12
.Ltmp536:
	sxt	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	rra	r12
	mov	78(r1), r13                     ; 2-byte Folded Reload
	.loc	2 66 41 is_stmt 0               ; ./scalar_impl.h:66:41
	add	r12, r13
.Ltmp537:
	.loc	2 0 41                          ; ./scalar_impl.h:0:41
	mov	r13, 78(r1)                     ; 2-byte Folded Spill
.Ltmp538:
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	cmp	r12, r13
	mov	#1, r13
	bic	r2, r13
	mov	76(r1), r15                     ; 2-byte Folded Reload
	add	r12, r15
	add	r13, r15
.Ltmp539:
	cmp	r12, r15
	mov	r2, r14
	mov	r15, 76(r1)                     ; 2-byte Folded Spill
.Ltmp540:
	cmp	r12, r15
.Ltmp541:
	jeq	.LBB0_176
.Ltmp542:
; %bb.175:
	.loc	2 0 41                          ; ./scalar_impl.h:0:41
	mov	#1, r13
	bic	r14, r13
.Ltmp543:
.LBB0_176:
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	add	r12, r6
	add	r6, r13
.Ltmp544:
	cmp	r6, r13
	mov	r2, r13
.Ltmp545:
	cmp	r12, r6
	mov	r2, r14
	mov	8(r1), r15                      ; 2-byte Folded Reload
	sub	r15, r12
	mov	#1, r15
	bic	r14, r15
	add	r12, r15
	mov	#1, r9
	bic	r13, r9
	add	r15, r9
.Ltmp546:
	.loc	2 68 16 is_stmt 1               ; ./scalar_impl.h:68:16
	swpb	r9
.Ltmp547:
	sxt	r9
	rra	r9
	rra	r9
	rra	r9
	rra	r9
	rra	r9
	rra	r9
	rra	r9
.Ltmp548:
	.loc	2 0 16 is_stmt 0                ; ./scalar_impl.h:0:16
	mov	144(r1), r14                    ; 2-byte Folded Reload
	.loc	2 65 61 is_stmt 1               ; ./scalar_impl.h:65:61
	mov	r14, r12
	add	r9, r12
	mov	r12, r13
	add	#-511, r13
.Ltmp549:
	.loc	2 0 61 is_stmt 0                ; ./scalar_impl.h:0:61
	mov	r13, 4(r1)                      ; 2-byte Folded Spill
.Ltmp550:
	.loc	2 65 61                         ; ./scalar_impl.h:65:61
	cmp	r12, r13
	mov	r2, r13
	cmp	r14, r12
	mov	r2, r14
	mov	#1, r12
	bic	r13, r12
	mov	#1, r6
	bic	r14, r6
	mov	138(r1), r13                    ; 2-byte Folded Reload
	add	r9, r13
	add	r6, r13
	mov	r13, r15
	add	r12, r15
	add	#-1, r15
.Ltmp551:
	cmp	r13, r15
	mov	r2, r14
	mov	r15, 6(r1)                      ; 2-byte Folded Spill
.Ltmp552:
	cmp	r13, r15
	jeq	.LBB0_178
.Ltmp553:
; %bb.177:
	.loc	2 0 61                          ; ./scalar_impl.h:0:61
	mov	#1, r12
	bic	r14, r12
.Ltmp554:
.LBB0_178:
	mov	138(r1), r15                    ; 2-byte Folded Reload
	.loc	2 65 61                         ; ./scalar_impl.h:65:61
	cmp	r15, r13
	mov	r2, r14
	cmp	r15, r13
	jeq	.LBB0_180
.Ltmp555:
; %bb.179:
	.loc	2 0 61                          ; ./scalar_impl.h:0:61
	mov	#1, r6
	bic	r14, r6
.Ltmp556:
.LBB0_180:
	.loc	2 65 61                         ; ./scalar_impl.h:65:61
	add	r9, r6
	mov	r6, 2(r1)                       ; 2-byte Folded Spill
	mov	r6, r13
	add	#-1, r13
	add	r13, r12
.Ltmp557:
	cmp	r13, r12
	mov	r2, 0(r1)                       ; 2-byte Folded Spill
	mov	146(r1), r13                    ; 2-byte Folded Reload
.Ltmp558:
	.loc	2 259 47 is_stmt 1              ; ./scalar_impl.h:259:47
	mov	70(r13), r12
.Ltmp559:
	.loc	2 0 47 is_stmt 0                ; ./scalar_impl.h:0:47
	mov	148(r1), r14                    ; 2-byte Folded Reload
.Ltmp560:
	.loc	2 39 39 is_stmt 1               ; ./scalar_impl.h:39:39
	add	70(r14), r12
.Ltmp561:
	.loc	2 259 47                        ; ./scalar_impl.h:259:47
	mov	68(r13), r13
.Ltmp562:
	.loc	2 39 39                         ; ./scalar_impl.h:39:39
	mov	r13, r6
	add	68(r14), r6
	cmp	r13, r6
	mov	#1, r13
.Ltmp563:
	bic	r2, r13
	add	r12, r13
	mov	58(r1), r12                     ; 2-byte Folded Reload
	mov	22(r1), r14                     ; 2-byte Folded Reload
	.loc	2 37 61                         ; ./scalar_impl.h:37:61
	add	r12, r14
.Ltmp564:
	cmp	r12, r14
	mov	r2, r12
	.loc	2 39 39                         ; ./scalar_impl.h:39:39
	add	r14, r6
	cmp	r14, r6
	mov	r2, r14
.Ltmp565:
	.loc	2 37 61                         ; ./scalar_impl.h:37:61
	mov	#1, r15
	bic	r12, r15
.Ltmp566:
	.loc	2 39 39                         ; ./scalar_impl.h:39:39
	add	r13, r15
.Ltmp567:
	mov	#1, r7
	bic	r14, r7
	add	r15, r7
.Ltmp568:
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	mov	56(r1), r12                     ; 2-byte Folded Reload
	mov	r6, 148(r1)                     ; 2-byte Folded Spill
	cmp	r12, r6
	mov	r2, r13
	mov	r7, 146(r1)                     ; 2-byte Folded Spill
	tst	r7
	mov	r8, 16(r1)                      ; 2-byte Folded Spill
	mov	r11, 12(r1)                     ; 2-byte Folded Spill
.Ltmp569:
	mov	r9, 8(r1)                       ; 2-byte Folded Spill
	jeq	.LBB0_182
.Ltmp570:
; %bb.181:
	.loc	2 0 41 is_stmt 0                ; ./scalar_impl.h:0:41
	clr	r12
	jmp	.LBB0_183
.Ltmp571:
.LBB0_182:
	mov	#1, r12
	bic	r13, r12
.Ltmp572:
.LBB0_183:
	.loc	2 66 41                         ; ./scalar_impl.h:66:41
	tst	r12
	mov	r2, r12
	rra	r12
	mov	#1, r13
	bic	r12, r13
.Ltmp573:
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
.Ltmp574:
	.loc	2 0 12 is_stmt 0                ; ./scalar_impl.h:0:12
	mov	r13, 58(r1)                     ; 2-byte Folded Spill
.Ltmp575:
	.loc	2 91 18 is_stmt 1               ; ./scalar_impl.h:91:18
	mov	r13, 222(r1)
	.loc	2 92 32                         ; ./scalar_impl.h:92:32
	mov	222(r1), r12
	.loc	2 92 21 is_stmt 0               ; ./scalar_impl.h:92:21
	clr	r8
	sub	r12, r8
.Ltmp576:
	.loc	2 100 37 is_stmt 1              ; ./scalar_impl.h:100:37
	and	r8, r4
	mov	r12, r13
	add	#-1, r13
.Ltmp577:
	.loc	2 100 20 is_stmt 0              ; ./scalar_impl.h:100:20
	and	r13, r5
	.loc	2 100 29                        ; ./scalar_impl.h:100:29
	bis	r4, r5
	mov	18(r1), r14                     ; 2-byte Folded Reload
	.loc	2 100 37                        ; ./scalar_impl.h:100:37
	and	r8, r14
	.loc	2 100 20                        ; ./scalar_impl.h:100:20
	and	r13, r10
	.loc	2 100 29                        ; ./scalar_impl.h:100:29
	bis	r14, r10
	mov	24(r1), r14                     ; 2-byte Folded Reload
	.loc	2 100 37                        ; ./scalar_impl.h:100:37
	and	r8, r14
	mov	98(r1), r11                     ; 2-byte Folded Reload
	.loc	2 100 20                        ; ./scalar_impl.h:100:20
	and	r13, r11
	.loc	2 100 29                        ; ./scalar_impl.h:100:29
	bis	r14, r11
	mov	28(r1), r14                     ; 2-byte Folded Reload
	.loc	2 100 37                        ; ./scalar_impl.h:100:37
	and	r8, r14
	mov	100(r1), r9                     ; 2-byte Folded Reload
	.loc	2 100 20                        ; ./scalar_impl.h:100:20
	and	r13, r9
	.loc	2 100 29                        ; ./scalar_impl.h:100:29
	bis	r14, r9
	mov	34(r1), r15                     ; 2-byte Folded Reload
	.loc	2 100 37                        ; ./scalar_impl.h:100:37
	and	r8, r15
	mov	122(r1), r14                    ; 2-byte Folded Reload
	.loc	2 100 20                        ; ./scalar_impl.h:100:20
	and	r13, r14
	.loc	2 100 29                        ; ./scalar_impl.h:100:29
	bis	r15, r14
	mov	40(r1), r15                     ; 2-byte Folded Reload
	mov	r8, 122(r1)                     ; 2-byte Folded Spill
.Ltmp578:
	.loc	2 100 37                        ; ./scalar_impl.h:100:37
	and	r8, r15
	mov	46(r1), r8                      ; 2-byte Folded Reload
	.loc	2 100 20                        ; ./scalar_impl.h:100:20
	and	r13, r8
	.loc	2 100 29                        ; ./scalar_impl.h:100:29
	bis	r15, r8
	mov	132(r1), r15                    ; 2-byte Folded Reload
	.loc	2 100 20                        ; ./scalar_impl.h:100:20
	and	r13, r15
	mov	r15, 132(r1)                    ; 2-byte Folded Spill
	mov	130(r1), r15                    ; 2-byte Folded Reload
	and	r13, r15
.Ltmp579:
	mov	r15, 130(r1)                    ; 2-byte Folded Spill
	mov	144(r1), r15                    ; 2-byte Folded Reload
	and	r13, r15
	mov	r15, 144(r1)                    ; 2-byte Folded Spill
	mov	74(r1), r13                     ; 2-byte Folded Reload
	.loc	2 100 14                        ; ./scalar_impl.h:100:14
	mov	r5, 40(r13)
	mov	r10, 32(r13)
	mov	r11, 24(r13)
	mov	r9, 16(r13)
	mov	r14, 8(r13)
	mov	r8, 0(r13)
.Ltmp580:
	.loc	2 92 22 is_stmt 1               ; ./scalar_impl.h:92:22
	mov	r12, r11
	swpb	r11
	mov	r11, r5
	sxt	r5
	rra	r5
	rra	r5
	rra	r5
	rra	r5
	rra	r5
	.loc	2 92 21 is_stmt 0               ; ./scalar_impl.h:92:21
	tst	r12
	mov	r2, r14
	mov	r2, r13
	.loc	2 92 22                         ; ./scalar_impl.h:92:22
	rra	r5
	rra	r5
	bis	r5, r12
	tst	r12
	mov	r2, r15
	.loc	2 92 21                         ; ./scalar_impl.h:92:21
	mov.b	r11, r11
	clrc
	rrc	r11
	rra	r11
	rra	r14
	mov	#1, r12
	bic	r14, r12
	rra	r11
	tst	r5
	mov	r2, r14
	rra	r14
	mov	#1, r8
	bic	r14, r8
	rra	r11
	rra	r11
	rra	r11
	rra	r11
	tst	r5
	mov	r12, r4
	jeq	.LBB0_185
.Ltmp581:
; %bb.184:
	.loc	2 0 21                          ; ./scalar_impl.h:0:21
	mov	r8, r4
.Ltmp582:
.LBB0_185:
	.loc	2 92 21                         ; ./scalar_impl.h:92:21
	cmp	r4, r11
	mov	r2, r9
	mov	r11, r14
	sub	r8, r14
	mov	r11, r10
	sub	r12, r10
.Ltmp583:
	sub	r4, r11
.Ltmp584:
	mov	#1, r12
	bic	r9, r12
	sub	r12, r14
.Ltmp585:
	.loc	2 0 21                          ; ./scalar_impl.h:0:21
	rra	r13
	and	#1, r13
	rra	r15
	and	#1, r15
	cmp	r15, r5
	mov	r2, r9
	mov	r5, r4
	sub	r13, r4
	mov	r5, r12
	sub	r15, r12
	mov	r12, r15
	mov	#1, r13
	bic	r9, r13
	sub	r13, r5
	mov	80(r1), r12                     ; 2-byte Folded Reload
.Ltmp586:
	.loc	2 100 37 is_stmt 1              ; ./scalar_impl.h:100:37
	and	r14, r12
	mov	108(r1), r13                    ; 2-byte Folded Reload
	.loc	2 100 20 is_stmt 0              ; ./scalar_impl.h:100:20
	and	r5, r13
	.loc	2 100 29                        ; ./scalar_impl.h:100:29
	bis	r12, r13
	mov	r13, 108(r1)                    ; 2-byte Folded Spill
	mov	82(r1), r12                     ; 2-byte Folded Reload
	.loc	2 100 37                        ; ./scalar_impl.h:100:37
	and	r11, r12
	mov	110(r1), r13                    ; 2-byte Folded Reload
	.loc	2 100 20                        ; ./scalar_impl.h:100:20
	and	r15, r13
	.loc	2 100 29                        ; ./scalar_impl.h:100:29
	bis	r12, r13
	mov	r13, 110(r1)                    ; 2-byte Folded Spill
	mov	106(r1), r12                    ; 2-byte Folded Reload
.Ltmp587:
	.loc	2 100 37                        ; ./scalar_impl.h:100:37
	and	r10, r12
	mov	134(r1), r13                    ; 2-byte Folded Reload
	.loc	2 100 20                        ; ./scalar_impl.h:100:20
	and	r4, r13
	.loc	2 100 29                        ; ./scalar_impl.h:100:29
	bis	r12, r13
	mov	r13, 134(r1)                    ; 2-byte Folded Spill
	mov	104(r1), r12                    ; 2-byte Folded Reload
	.loc	2 100 37                        ; ./scalar_impl.h:100:37
	and	r11, r12
	mov	114(r1), r13                    ; 2-byte Folded Reload
	.loc	2 100 20                        ; ./scalar_impl.h:100:20
	and	r15, r13
	.loc	2 100 29                        ; ./scalar_impl.h:100:29
	bis	r12, r13
	mov	r13, 114(r1)                    ; 2-byte Folded Spill
	mov	20(r1), r12                     ; 2-byte Folded Reload
	.loc	2 100 37                        ; ./scalar_impl.h:100:37
	and	r10, r12
	mov	140(r1), r13                    ; 2-byte Folded Reload
	.loc	2 100 20                        ; ./scalar_impl.h:100:20
	and	r4, r13
	.loc	2 100 29                        ; ./scalar_impl.h:100:29
	bis	r12, r13
	mov	r13, 140(r1)                    ; 2-byte Folded Spill
	mov	88(r1), r12                     ; 2-byte Folded Reload
	.loc	2 100 37                        ; ./scalar_impl.h:100:37
	and	r11, r12
	mov	116(r1), r13                    ; 2-byte Folded Reload
	.loc	2 100 20                        ; ./scalar_impl.h:100:20
	and	r15, r13
	.loc	2 100 29                        ; ./scalar_impl.h:100:29
	bis	r12, r13
	mov	r13, 116(r1)                    ; 2-byte Folded Spill
	mov	26(r1), r12                     ; 2-byte Folded Reload
	.loc	2 100 37                        ; ./scalar_impl.h:100:37
	and	r10, r12
	mov	142(r1), r13                    ; 2-byte Folded Reload
	.loc	2 100 20                        ; ./scalar_impl.h:100:20
	and	r4, r13
	.loc	2 100 29                        ; ./scalar_impl.h:100:29
	bis	r12, r13
	mov	r13, 142(r1)                    ; 2-byte Folded Spill
	mov	94(r1), r12                     ; 2-byte Folded Reload
	.loc	2 100 37                        ; ./scalar_impl.h:100:37
	and	r11, r12
	mov	120(r1), r13                    ; 2-byte Folded Reload
	.loc	2 100 20                        ; ./scalar_impl.h:100:20
	and	r15, r13
	.loc	2 100 29                        ; ./scalar_impl.h:100:29
	bis	r12, r13
	mov	r13, 120(r1)                    ; 2-byte Folded Spill
	mov	30(r1), r12                     ; 2-byte Folded Reload
	.loc	2 100 37                        ; ./scalar_impl.h:100:37
	and	r10, r12
	mov	118(r1), r13                    ; 2-byte Folded Reload
	.loc	2 100 20                        ; ./scalar_impl.h:100:20
	and	r4, r13
	.loc	2 100 29                        ; ./scalar_impl.h:100:29
	bis	r12, r13
	mov	r13, 118(r1)                    ; 2-byte Folded Spill
	mov	32(r1), r12                     ; 2-byte Folded Reload
	.loc	2 100 37                        ; ./scalar_impl.h:100:37
	and	r11, r12
	mov	124(r1), r9                     ; 2-byte Folded Reload
	.loc	2 100 20                        ; ./scalar_impl.h:100:20
	and	r15, r9
	mov	r15, r13
	.loc	2 100 29                        ; ./scalar_impl.h:100:29
	mov	r13, 100(r1)                    ; 2-byte Folded Spill
	bis	r12, r9
	mov	r9, 124(r1)                     ; 2-byte Folded Spill
	mov	38(r1), r12                     ; 2-byte Folded Reload
	.loc	2 100 37                        ; ./scalar_impl.h:100:37
	and	r10, r12
	mov	r10, 98(r1)                     ; 2-byte Folded Spill
	mov	136(r1), r8                     ; 2-byte Folded Reload
	.loc	2 100 20                        ; ./scalar_impl.h:100:20
	and	r4, r8
	.loc	2 100 29                        ; ./scalar_impl.h:100:29
	bis	r12, r8
	mov	42(r1), r15                     ; 2-byte Folded Reload
	.loc	2 100 37                        ; ./scalar_impl.h:100:37
	and	r11, r15
	mov	54(r1), r7                      ; 2-byte Folded Reload
	.loc	2 100 20                        ; ./scalar_impl.h:100:20
	and	r13, r7
	.loc	2 100 29                        ; ./scalar_impl.h:100:29
	bis	r15, r7
	mov	48(r1), r9                      ; 2-byte Folded Reload
	.loc	2 100 37                        ; ./scalar_impl.h:100:37
	and	r10, r9
.Ltmp588:
	.loc	2 0 37                          ; ./scalar_impl.h:0:37
	mov	52(r1), r15                     ; 2-byte Folded Reload
	.loc	2 100 20                        ; ./scalar_impl.h:100:20
	and	r4, r15
	.loc	2 100 29                        ; ./scalar_impl.h:100:29
	bis	r9, r15
	mov	128(r1), r12                    ; 2-byte Folded Reload
	.loc	2 100 20                        ; ./scalar_impl.h:100:20
	and	r4, r12
	mov	r12, 128(r1)                    ; 2-byte Folded Spill
	mov	126(r1), r12                    ; 2-byte Folded Reload
	and	r4, r12
	mov	r12, 126(r1)                    ; 2-byte Folded Spill
	mov	138(r1), r12                    ; 2-byte Folded Reload
	and	r4, r12
	mov	r12, 138(r1)                    ; 2-byte Folded Spill
	mov	90(r1), r12                     ; 2-byte Folded Reload
	mov	r14, r6
.Ltmp589:
	.loc	2 100 37                        ; ./scalar_impl.h:100:37
	mov	r6, 96(r1)                      ; 2-byte Folded Spill
	and	r6, r12
	mov	68(r1), r14                     ; 2-byte Folded Reload
	.loc	2 100 20                        ; ./scalar_impl.h:100:20
	and	r5, r14
	.loc	2 100 29                        ; ./scalar_impl.h:100:29
	bis	r12, r14
	mov	92(r1), r12                     ; 2-byte Folded Reload
	.loc	2 100 37                        ; ./scalar_impl.h:100:37
	and	r6, r12
	mov	70(r1), r13                     ; 2-byte Folded Reload
	.loc	2 100 20                        ; ./scalar_impl.h:100:20
	and	r5, r13
	.loc	2 100 29                        ; ./scalar_impl.h:100:29
	bis	r12, r13
	mov	112(r1), r10                    ; 2-byte Folded Reload
	.loc	2 100 37                        ; ./scalar_impl.h:100:37
	and	r6, r10
	mov	72(r1), r12                     ; 2-byte Folded Reload
	.loc	2 100 20                        ; ./scalar_impl.h:100:20
	and	r5, r12
	.loc	2 100 29                        ; ./scalar_impl.h:100:29
	bis	r10, r12
	mov	36(r1), r9                      ; 2-byte Folded Reload
	.loc	2 100 37                        ; ./scalar_impl.h:100:37
	and	r6, r9
	mov	102(r1), r10                    ; 2-byte Folded Reload
	.loc	2 100 20                        ; ./scalar_impl.h:100:20
	and	r5, r10
	.loc	2 100 29                        ; ./scalar_impl.h:100:29
	bis	r9, r10
	mov	44(r1), r9                      ; 2-byte Folded Reload
	.loc	2 100 37                        ; ./scalar_impl.h:100:37
	and	r6, r9
.Ltmp590:
	.loc	2 0 37                          ; ./scalar_impl.h:0:37
	mov	50(r1), r4                      ; 2-byte Folded Reload
	.loc	2 100 20                        ; ./scalar_impl.h:100:20
	and	r5, r4
	.loc	2 100 29                        ; ./scalar_impl.h:100:29
	bis	r9, r4
	mov	74(r1), r9                      ; 2-byte Folded Reload
	.loc	2 100 14                        ; ./scalar_impl.h:100:14
	mov	134(r1), r6                     ; 2-byte Folded Reload
	mov	r6, 42(r9)
	mov	140(r1), r6                     ; 2-byte Folded Reload
	mov	r6, 34(r9)
	mov	142(r1), r6                     ; 2-byte Folded Reload
	mov	r6, 26(r9)
	mov	118(r1), r6                     ; 2-byte Folded Reload
	mov	r6, 18(r9)
	mov	r8, 10(r9)
	mov	r15, 2(r9)
	mov	110(r1), r15                    ; 2-byte Folded Reload
	mov	r15, 44(r9)
	mov	114(r1), r15                    ; 2-byte Folded Reload
	mov	r15, 36(r9)
	mov	116(r1), r15                    ; 2-byte Folded Reload
	mov	r15, 28(r9)
	mov	120(r1), r15                    ; 2-byte Folded Reload
	mov	r15, 20(r9)
	mov	124(r1), r15                    ; 2-byte Folded Reload
	mov	r15, 12(r9)
	mov	r7, 4(r9)
	mov	108(r1), r15                    ; 2-byte Folded Reload
	mov	r15, 46(r9)
	mov	r14, 38(r9)
	mov	r13, 30(r9)
	mov	r12, 22(r9)
	mov	r10, 14(r9)
	mov	r4, 6(r9)
	mov	14(r1), r14                     ; 2-byte Folded Reload
	mov	98(r1), r7                      ; 2-byte Folded Reload
.Ltmp591:
	.loc	2 100 37                        ; ./scalar_impl.h:100:37
	and	r7, r14
	.loc	2 100 29                        ; ./scalar_impl.h:100:29
	mov	128(r1), r12                    ; 2-byte Folded Reload
	bis	r12, r14
	mov	16(r1), r13                     ; 2-byte Folded Reload
	mov	122(r1), r10                    ; 2-byte Folded Reload
	.loc	2 100 37                        ; ./scalar_impl.h:100:37
	and	r10, r13
	.loc	2 100 29                        ; ./scalar_impl.h:100:29
	mov	132(r1), r12                    ; 2-byte Folded Reload
	bis	r12, r13
	.loc	2 100 14                        ; ./scalar_impl.h:100:14
	mov	r13, 48(r9)
	mov	r14, 50(r9)
	mov	62(r1), r12                     ; 2-byte Folded Reload
	.loc	2 100 20                        ; ./scalar_impl.h:100:20
	and	r5, r12
	mov	84(r1), r14                     ; 2-byte Folded Reload
	mov	96(r1), r6                      ; 2-byte Folded Reload
.Ltmp592:
	.loc	2 100 37                        ; ./scalar_impl.h:100:37
	and	r6, r14
	.loc	2 100 29                        ; ./scalar_impl.h:100:29
	bis	r12, r14
	mov	66(r1), r12                     ; 2-byte Folded Reload
	mov	100(r1), r8                     ; 2-byte Folded Reload
	.loc	2 100 20                        ; ./scalar_impl.h:100:20
	and	r8, r12
	mov	86(r1), r13                     ; 2-byte Folded Reload
	.loc	2 100 37                        ; ./scalar_impl.h:100:37
	and	r11, r13
	.loc	2 100 29                        ; ./scalar_impl.h:100:29
	bis	r12, r13
	.loc	2 100 14                        ; ./scalar_impl.h:100:14
	mov	r13, 52(r9)
	mov	r14, 54(r9)
	mov	10(r1), r14                     ; 2-byte Folded Reload
	.loc	2 100 37                        ; ./scalar_impl.h:100:37
	and	r7, r14
.Ltmp593:
	.loc	2 100 29                        ; ./scalar_impl.h:100:29
	mov	126(r1), r12                    ; 2-byte Folded Reload
	bis	r12, r14
	mov	12(r1), r13                     ; 2-byte Folded Reload
	.loc	2 100 37                        ; ./scalar_impl.h:100:37
	and	r10, r13
	.loc	2 100 29                        ; ./scalar_impl.h:100:29
	mov	130(r1), r12                    ; 2-byte Folded Reload
	bis	r12, r13
	.loc	2 100 14                        ; ./scalar_impl.h:100:14
	mov	r13, 56(r9)
	mov	r14, 58(r9)
	mov	60(r1), r12                     ; 2-byte Folded Reload
	.loc	2 100 20                        ; ./scalar_impl.h:100:20
	and	r5, r12
	mov	76(r1), r14                     ; 2-byte Folded Reload
	.loc	2 100 37                        ; ./scalar_impl.h:100:37
	and	r6, r14
.Ltmp594:
	.loc	2 100 29                        ; ./scalar_impl.h:100:29
	bis	r12, r14
	mov	64(r1), r12                     ; 2-byte Folded Reload
	.loc	2 100 20                        ; ./scalar_impl.h:100:20
	and	r8, r12
	mov	78(r1), r13                     ; 2-byte Folded Reload
	.loc	2 100 37                        ; ./scalar_impl.h:100:37
	and	r11, r13
	.loc	2 100 29                        ; ./scalar_impl.h:100:29
	bis	r12, r13
	.loc	2 100 14                        ; ./scalar_impl.h:100:14
	mov	r13, 60(r9)
	mov	r14, 62(r9)
	mov	8(r1), r12                      ; 2-byte Folded Reload
	mov	2(r1), r13                      ; 2-byte Folded Reload
.Ltmp595:
	.loc	2 65 61 is_stmt 1               ; ./scalar_impl.h:65:61
	cmp	r12, r13
	mov	#1, r15
	bic	r2, r15
	add	r12, r15
	tst	r13
	mov	r2, r13
	mov	4(r1), r14                      ; 2-byte Folded Reload
.Ltmp596:
	.loc	2 100 37                        ; ./scalar_impl.h:100:37
	and	r10, r14
	.loc	2 100 29 is_stmt 0              ; ./scalar_impl.h:100:29
	mov	144(r1), r12                    ; 2-byte Folded Reload
	bis	r12, r14
	.loc	2 100 14                        ; ./scalar_impl.h:100:14
	mov	r14, 64(r9)
.Ltmp597:
	.loc	2 65 61 is_stmt 1               ; ./scalar_impl.h:65:61
	rra	r13
	and	#1, r13
	sub	r13, r15
	mov	#1, r13
	mov	0(r1), r12                      ; 2-byte Folded Reload
	bic	r12, r13
	add	r15, r13
.Ltmp598:
	.loc	2 0 61 is_stmt 0                ; ./scalar_impl.h:0:61
	mov	6(r1), r12                      ; 2-byte Folded Reload
.Ltmp599:
	.loc	2 100 37 is_stmt 1              ; ./scalar_impl.h:100:37
	and	r7, r12
	.loc	2 100 29 is_stmt 0              ; ./scalar_impl.h:100:29
	mov	138(r1), r14                    ; 2-byte Folded Reload
	bis	r14, r12
	.loc	2 100 14                        ; ./scalar_impl.h:100:14
	mov	r12, 66(r9)
	mov	148(r1), r12                    ; 2-byte Folded Reload
	.loc	2 100 20                        ; ./scalar_impl.h:100:20
	and	r12, r8
.Ltmp600:
	.loc	2 67 40 is_stmt 1               ; ./scalar_impl.h:67:40
	swpb	r13
.Ltmp601:
	sxt	r13
.Ltmp602:
	rra	r13
	rra	r13
	rra	r13
	rra	r13
	rra	r13
	rra	r13
	rra	r13
	add	r13, r12
	cmp	r13, r12
	mov	r2, r15
.Ltmp603:
	.loc	2 100 37                        ; ./scalar_impl.h:100:37
	and	r11, r12
	.loc	2 100 29 is_stmt 0              ; ./scalar_impl.h:100:29
	bis	r8, r12
	.loc	2 100 14                        ; ./scalar_impl.h:100:14
	mov	r12, 68(r9)
	mov	#1, r12
.Ltmp604:
	.loc	2 67 40 is_stmt 1               ; ./scalar_impl.h:67:40
	bic	r15, r12
	mov	146(r1), r14                    ; 2-byte Folded Reload
.Ltmp605:
	.loc	2 100 20                        ; ./scalar_impl.h:100:20
	and	r14, r5
.Ltmp606:
	.loc	2 67 40                         ; ./scalar_impl.h:67:40
	add	r14, r13
	add	r12, r13
.Ltmp607:
	.loc	2 100 37                        ; ./scalar_impl.h:100:37
	and	r6, r13
.Ltmp608:
	.loc	2 100 29 is_stmt 0              ; ./scalar_impl.h:100:29
	bis	r5, r13
	.loc	2 100 14                        ; ./scalar_impl.h:100:14
	mov	r13, 70(r9)
.Ltmp609:
	.loc	2 0 14                          ; ./scalar_impl.h:0:14
	mov	r1, r9
	add	#150, r9
.Ltmp610:
	.file	3 "/home/marian/.hermes/cache/scratch" "w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h" md5 0x758585dcf058aa8ac281948328308fb6
	.loc	3 254 5 is_stmt 1               ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:254:5
	mov	r9, r12
	clr	r13
	mov	#72, r14
	call	#memset
.Ltmp611:
	.loc	3 255 5                         ; w1806/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/src/util.h:255:5
	;APP
	;NO_APP
.Ltmp612:
	.loc	0 2 72                          ; sc_clang.c:2:72
	mov	58(r1), r12                     ; 2-byte Folded Reload
	.loc	0 2 72 epilogue_begin is_stmt 0 ; sc_clang.c:2:72
	add	#224, r1
	.cfi_def_cfa_offset 16
	pop	r10
	.cfi_def_cfa_offset 14
	pop	r9
	.cfi_def_cfa_offset 12
	pop	r8
	.cfi_def_cfa_offset 10
	pop	r7
.Ltmp613:
	.cfi_def_cfa_offset 8
	pop	r6
.Ltmp614:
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
.Ltmp615:
.Lfunc_end0:
	.size	w_add, .Lfunc_end0-w_add
	.cfi_endproc
	.file	4 "." "scalar.h" md5 0x93a053d04133359dbe489208be79ef5f
	.file	5 "/usr/lib/llvm-18/lib/clang/18/include" "__stddef_size_t.h" md5 0x2c44e821a2b1951cde2eb0fb2e656867
                                        ; -- End function
	.globl	w_half                          ; -- Begin function w_half
	.p2align	1
	.type	w_half,@function
