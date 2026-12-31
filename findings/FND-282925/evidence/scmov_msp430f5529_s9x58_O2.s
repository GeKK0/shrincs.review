	.file	"scmov.c"
.text
	.balign 2
	.global	fsc
	.type	fsc, @function
fsc:
; start of function
; framesize_regs:     28
; framesize_locals:   18
; framesize_outgoing: 0
; framesize:          46
; elim ap -> fp       32
; elim fp -> sp       18
; saved regs: R4 R5 R6 R7 R8 R9 R10
	; start of prologue
	PUSHM.A	#7, R10
	SUBA	#18, R1
	; end of prologue
	MOVA	R13, R10
	MOV.W	R14, 16(R1)
	MOV.W	16(R1), R14
	MOV.W	R14, R13
	RPT	#15 { RRAX.W	R13
	MOV.W	R14, R15
	ADD.W	#-1, R15
	MOV.W	R15, 12(R1)
	MOV.B	#1, R9
	CMP.W	#0, R14 { JNE	.L2
	MOV.B	#0, R9
.L2:
	MOV.W	R13, R15
	ADD.W	#-1, R15
	MOV.B	#1, R8
	CMP.W	#0, R13 { JNE	.L3
	MOV.B	#0, R8
.L3:
	ADD.W	R15, R9
	MOV.W	R9, @R1
	MOV.B	#1, R9
	CMP.W	R15, @R1 { JLO	.L4
	MOV.B	#0, R9
.L4:
	BIS.W	R9, R8
	MOV.B	#1, R9
	CMP.W	R13, R15 { JLO	.L5
	MOV.B	#0, R9
.L5:
	ADD.W	R15, R8
	MOV.W	R8, 2(R1)
	MOV.B	#1, R8
	CMP.W	R15, 2(R1) { JLO	.L6
	MOV.B	#0, R8
.L6:
	BIS.W	R8, R9
	ADD.W	R15, R9
	MOV.W	R9, 10(R1)
	MOV.B	#0, R15
	SUB.W	R14, R15
	MOV.W	R15, 14(R1)
	MOV.B	#1, R15
	CMP.W	#0, R14 { JNE	.L7
	MOV.B	#0, R15
.L7:
	MOV.W	#0, R5 { SUB.W	R13, R5
	MOV.B	#1, R14
	CMP.W	#0, R13 { JNE	.L8
	MOV.B	#0, R14
.L8:
	MOV.W	R5, R13
	SUB.W	R15, R13
	MOV.W	R13, 4(R1)
	MOV.B	#1, R13
	CMP.W	4(R1), R5 { JLO	.L9
	MOV.B	#0, R13
.L9:
	BIS.W	R13, R14
	MOV.B	#1, R13
	CMP.W	#0, R5 { JNE	.L10
	MOV.B	#0, R13
.L10:
	MOV.W	R5, R4 { SUB.W	R14, R4
	MOV.B	#1, R14
	CMP.W	R4, R5 { JLO	.L11
	MOV.B	#0, R14
.L11:
	BIS.W	R14, R13
	SUB.W	R13, R5
	MOVA	R10, R14
	MOVA	R12, R15
	ADDA	#72, R15
	MOVA	R15, 6(R1)
.L12:
	MOV.W	@R12, R11
	MOV.W	2(R12), R7
	MOV.W	4(R12), R9
	MOV.W	6(R12), R15
	ADDA	#8, R12
	MOV.W	@R14, R6
	MOV.W	2(R14), R8
	MOV.W	4(R14), R10
	MOV.W	6(R14), R13
	ADDA	#8, R14
	AND.W	12(R1), R11
	AND.W	@R1, R7
	AND.W	2(R1), R9
	AND.W	10(R1), R15
	AND.W	14(R1), R6
	AND.W	4(R1), R8
	AND.W	R4, R10
	AND.W	R5, R13
	BIS.W	R6, R11
	MOV.W	R11, -8(R12)
	BIS.W	R8, R7
	MOV.W	R7, -6(R12)
	BIS.W	R10, R9
	MOV.W	R9, -4(R12)
	BIS.W	R13, R15
	MOV.W	R15, -2(R12)
	CMPX.A	6(R1), R12 { JNE	.L12
	; start of epilogue
	ADDA	#18, R1
	POPM.A	#7, r10
	RETA
	.size	fsc, .-fsc
	.balign 2
	.global	gsc
	.type	gsc, @function
gsc:
; start of function
; framesize_regs:     28
; framesize_locals:   30
; framesize_outgoing: 0
; framesize:          58
; elim ap -> fp       32
; elim fp -> sp       30
; saved regs: R4 R5 R6 R7 R8 R9 R10
	; start of prologue
	PUSHM.A	#7, R10
	SUBA	#30, R1
	; end of prologue
	MOVA	R12, 12(R1)
	MOVA	R13, 20(R1)
	MOV.W	R14, 24(R1)
	MOV.W	R14, 26(R1)
	MOV.W	26(R1), R13
	MOV.W	R13, R14
	RPT	#15 { RRAX.W	R14
	MOV.W	R13, R12
	ADD.W	#-1, R12
	MOV.W	R12, 8(R1)
	MOV.B	#1, R15
	CMP.W	#0, R13 { JNE	.L16
	MOV.B	#0, R15
.L16:
	MOV.W	R14, R12
	ADD.W	#-1, R12
	MOV.B	#1, R10
	CMP.W	#0, R14 { JNE	.L17
	MOV.B	#0, R10
.L17:
	ADD.W	R12, R15
	MOV.W	R15, @R1
	MOV.B	#1, R15
	CMP.W	R12, @R1 { JLO	.L18
	MOV.B	#0, R15
.L18:
	BIS.W	R15, R10
	MOV.B	#1, R15
	CMP.W	R14, R12 { JLO	.L19
	MOV.B	#0, R15
.L19:
	ADD.W	R12, R10
	MOV.W	R10, 2(R1)
	MOV.B	#1, R10
	CMP.W	R12, 2(R1) { JLO	.L20
	MOV.B	#0, R10
.L20:
	BIS.W	R10, R15
	ADD.W	R12, R15
	MOV.W	R15, 6(R1)
	MOV.B	#0, R12
	SUB.W	R13, R12
	MOV.W	R12, 10(R1)
	MOV.B	#1, R12
	CMP.W	#0, R13 { JNE	.L21
	MOV.B	#0, R12
.L21:
	MOV.W	#0, R5 { SUB.W	R14, R5
	MOV.B	#1, R13
	CMP.W	#0, R14 { JNE	.L22
	MOV.B	#0, R13
.L22:
	MOV.W	R5, R14
	SUB.W	R12, R14
	MOV.W	R14, 4(R1)
	MOV.B	#1, R12
	CMP.W	R14, R5 { JLO	.L23
	MOV.B	#0, R12
.L23:
	BIS.W	R12, R13
	MOV.B	#1, R12
	CMP.W	#0, R5 { JNE	.L24
	MOV.B	#0, R12
.L24:
	MOV.W	R5, R4 { SUB.W	R13, R4
	MOV.B	#1, R13
	CMP.W	R4, R5 { JLO	.L25
	MOV.B	#0, R13
.L25:
	BIS.W	R13, R12
	SUB.W	R12, R5
	MOVA	20(R1), R14
	MOVA	12(R1), R12
	ADDA	#72, R12
	MOVA	R12, 16(R1)
	MOVA	12(R1), R12
.L26:
	MOV.W	@R12, R11
	MOV.W	2(R12), R7
	MOV.W	4(R12), R9
	MOV.W	6(R12), R15
	ADDA	#8, R12
	MOV.W	@R14, R6
	MOV.W	2(R14), R8
	MOV.W	4(R14), R10
	MOV.W	6(R14), R13
	ADDA	#8, R14
	AND.W	8(R1), R11
	AND.W	@R1, R7
	AND.W	2(R1), R9
	AND.W	6(R1), R15
	AND.W	10(R1), R6
	AND.W	4(R1), R8
	AND.W	R4, R10
	AND.W	R5, R13
	BIS.W	R6, R11
	MOV.W	R11, -8(R12)
	BIS.W	R8, R7
	MOV.W	R7, -6(R12)
	BIS.W	R10, R9
	MOV.W	R9, -4(R12)
	BIS.W	R13, R15
	MOV.W	R15, -2(R12)
	CMPX.A	16(R1), R12 { JNE	.L26
	MOV.W	24(R1), 28(R1)
	MOV.W	28(R1), R13
	MOV.W	R13, R12
	RPT	#15 { RRAX.W	R12
	MOV.W	R13, R14
	ADD.W	#-1, R14
	MOV.W	R14, 8(R1)
	MOV.B	#1, R15
	CMP.W	#0, R13 { JNE	.L27
	MOV.B	#0, R15
.L27:
	MOV.W	R12, R14
	ADD.W	#-1, R14
	MOV.B	#1, R10
	CMP.W	#0, R12 { JNE	.L28
	MOV.B	#0, R10
.L28:
	ADD.W	R14, R15
	MOV.W	R15, @R1
	MOV.B	#1, R15
	CMP.W	R14, @R1 { JLO	.L29
	MOV.B	#0, R15
.L29:
	BIS.W	R15, R10
	MOV.B	#1, R15
	CMP.W	R12, R14 { JLO	.L30
	MOV.B	#0, R15
.L30:
	ADD.W	R14, R10
	MOV.W	R10, 2(R1)
	MOV.B	#1, R10
	CMP.W	R14, 2(R1) { JLO	.L31
	MOV.B	#0, R10
.L31:
	BIS.W	R10, R15
	ADD.W	R14, R15
	MOV.W	R15, 6(R1)
	MOV.B	#0, R14
	SUB.W	R13, R14
	MOV.W	R14, 10(R1)
	MOV.B	#1, R14
	CMP.W	#0, R13 { JNE	.L32
	MOV.B	#0, R14
.L32:
	MOV.W	#0, R11 { SUB.W	R12, R11
	MOV.B	#1, R13
	CMP.W	#0, R12 { JNE	.L33
	MOV.B	#0, R13
.L33:
	MOV.W	R11, R12
	SUB.W	R14, R12
	MOV.W	R12, 4(R1)
	MOV.B	#1, R12
	CMP.W	4(R1), R11 { JLO	.L34
	MOV.B	#0, R12
.L34:
	BIS.W	R12, R13
	MOV.B	#1, R12
	CMP.W	#0, R11 { JNE	.L35
	MOV.B	#0, R12
.L35:
	MOV.W	R11, R4 { SUB.W	R13, R4
	MOV.B	#1, R13
	CMP.W	R4, R11 { JLO	.L36
	MOV.B	#0, R13
.L36:
	BIS.W	R13, R12
	SUB.W	R12, R11
	MOVA	16(R1), R12
	MOVA	20(R1), R14
	ADDA	#72, R14
	MOVA	12(R1), R13
	ADDA	#144, R13
	MOVA	R13, 12(R1)
.L37:
	MOV.W	@R12, R5
	MOV.W	2(R12), R7
	MOV.W	4(R12), R9
	MOV.W	6(R12), R15
	ADDA	#8, R12
	MOV.W	@R14, R6
	MOV.W	2(R14), R8
	MOV.W	4(R14), R10
	MOV.W	6(R14), R13
	ADDA	#8, R14
	AND.W	8(R1), R5
	AND.W	@R1, R7
	AND.W	2(R1), R9
	AND.W	6(R1), R15
	AND.W	10(R1), R6
	AND.W	4(R1), R8
	AND.W	R4, R10
	AND.W	R11, R13
	BIS.W	R6, R5
	MOV.W	R5, -8(R12)
	BIS.W	R8, R7
	MOV.W	R7, -6(R12)
	BIS.W	R10, R9
	MOV.W	R9, -4(R12)
	BIS.W	R13, R15
	MOV.W	R15, -2(R12)
	CMPX.A	12(R1), R12 { JNE	.L37
	; start of epilogue
	ADDA	#30, R1
	POPM.A	#7, r10
	RETA
	.size	gsc, .-gsc
	.ident	"GCC: (Mitto Systems Limited - msp430-gcc 9.3.1.11) 9.3.1"
	.mspabi_attribute 4, 2
	.mspabi_attribute 6, 2
	.mspabi_attribute 8, 2
	.gnu_attribute 4, 1
