	.file	"scal.c"
.text
	.balign 2
	.global	wcmov
	.type	wcmov, @function
wcmov:
; start of function
; framesize_regs:     14
; framesize_locals:   16
; framesize_outgoing: 0
; framesize:          30
; elim ap -> fp       16
; elim fp -> sp       16
; saved regs: R4 R5 R6 R7 R8 R9 R10
	; start of prologue
	PUSH	R10
	PUSH	R9
	PUSH	R8
	PUSH	R7
	PUSH	R6
	PUSH	R5
	PUSH	R4
	SUB.W	#16, R1
	; end of prologue
	MOV.W	R12, R9
	MOV.W	R13, R10
	MOV.W	R14, 14(R1)
	MOV.W	14(R1), R8
	MOV.W	R8, R12
	MOV.B	#15, R13
	CALL	#__mspabi_srai
	MOV.W	R8, R6
	ADD.W	#-1, R6
	MOV.W	R6, 10(R1)
	MOV.B	#1, R15
	CMP.W	#0, R8 { JNE	.L2
	MOV.B	#0, R15
.L2:
	MOV.W	R12, R13
	ADD.W	#-1, R13
	MOV.B	#1, R14
	CMP.W	#0, R12 { JNE	.L3
	MOV.B	#0, R14
.L3:
	ADD.W	R13, R15
	MOV.B	#1, R7
	CMP.W	R13, R15 { JLO	.L4
	MOV.B	#0, R7
.L4:
	BIS.W	R7, R14
	MOV.B	#1, R7
	CMP.W	R12, R13 { JLO	.L5
	MOV.B	#0, R7
.L5:
	ADD.W	R13, R14
	MOV.B	#1, R6
	CMP.W	R13, R14 { JLO	.L6
	MOV.B	#0, R6
.L6:
	BIS.W	R6, R7
	ADD.W	R13, R7
	MOV.W	R7, 6(R1)
	MOV.B	#0, R13
	SUB.W	R8, R13
	MOV.W	R13, 12(R1)
	MOV.B	#1, R13
	CMP.W	#0, R8 { JNE	.L7
	MOV.B	#0, R13
.L7:
	MOV.W	#0, R7 { SUB.W	R12, R7
	MOV.B	#1, R8
	CMP.W	#0, R12 { JNE	.L8
	MOV.B	#0, R8
.L8:
	MOV.W	R7, R6
	SUB.W	R13, R6
	MOV.W	R6, @R1
	MOV.B	#1, R13
	CMP.W	R6, R7 { JLO	.L9
	MOV.B	#0, R13
.L9:
	BIS.W	R13, R8
	MOV.W	#0, R7 { SUB.W	R12, R7
	MOV.B	#1, R13
	CMP.W	#0, R12 { JNE	.L10
	MOV.B	#0, R13
.L10:
	MOV.W	R7, R6
	SUB.W	R8, R6
	MOV.W	R6, 2(R1)
	MOV.B	#1, R8
	CMP.W	R6, R7 { JLO	.L11
	MOV.B	#0, R8
.L11:
	BIS.W	R8, R13
	MOV.W	#0, R8 { SUB.W	R12, R8
	SUB.W	R13, R8
	MOV.W	R8, 8(R1)
	MOV.W	R9, R12
	MOV.W	R10, R13
	MOV.W	R9, R10
	ADD.W	#72, R10
	MOV.W	R10, 4(R1)
.L12:
	MOV.W	@R12, R4
	MOV.W	2(R12), R6
	MOV.W	4(R12), R8
	MOV.W	6(R12), R10
	ADD.W	#8, R12
	MOV.W	@R13, R5
	MOV.W	2(R13), R7
	MOV.W	4(R13), R9
	MOV.W	6(R13), R11
	ADD.W	#8, R13
	AND.W	10(R1), R4
	AND.W	R15, R6
	AND.W	R14, R8
	AND.W	6(R1), R10
	AND.W	12(R1), R5
	AND.W	@R1, R7
	AND.W	2(R1), R9
	AND.W	8(R1), R11
	BIS.W	R5, R4
	MOV.W	R4, -8(R12)
	BIS.W	R7, R6
	MOV.W	R6, -6(R12)
	BIS.W	R9, R8
	MOV.W	R8, -4(R12)
	BIS.W	R11, R10
	MOV.W	R10, -2(R12)
	CMP.W	4(R1), R12 { JNE	.L12
	MOV.B	#0, R12
	; start of epilogue
	ADD.W	#16, R1
	BR	#__mspabi_func_epilog_7
	.size	wcmov, .-wcmov
	.balign 2
	.global	whigh
	.type	whigh, @function
whigh:
; start of function
; framesize_regs:     14
; framesize_locals:   22
; framesize_outgoing: 0
; framesize:          36
; elim ap -> fp       16
; elim fp -> sp       22
; saved regs: R4 R5 R6 R7 R8 R9 R10
	; start of prologue
	PUSH	R10
	PUSH	R9
	PUSH	R8
	PUSH	R7
	PUSH	R6
	PUSH	R5
	PUSH	R4
	SUB.W	#22, R1
	; end of prologue
	MOV.W	#p521_sc_half_n, R4
	MOV.W	R12, R7
	ADD.W	#72, R12
	MOV.W	R12, 14(R1)
	MOV.B	#0, R11
	MOV.B	#0, R13
	MOV.B	#0, R14
	MOV.B	#0, R15
.L35:
	MOV.W	@R4, R5
	MOV.W	2(R4), R6
	MOV.W	4(R4), @R1
	MOV.W	6(R4), 2(R1)
	ADD.W	#8, R4
	MOV.W	@R7, 4(R1)
	MOV.W	2(R7), 6(R1)
	MOV.W	4(R7), 16(R1)
	MOV.W	6(R7), 18(R1)
	ADD.W	#8, R7
	MOV.W	R5, R10 { SUB.W	R11, R10
	MOV.B	#1, R8
	CMP.W	R10, R5 { JLO	.L15
	MOV.B	#0, R8
.L15:
	MOV.W	R6, R12 { SUB.W	R13, R12
	MOV.B	#1, R13
	CMP.W	R12, R6 { JLO	.L16
	MOV.B	#0, R13
.L16:
	MOV.W	R12, R9 { SUB.W	R8, R9
	MOV.B	#1, R8
	CMP.W	R9, R12 { JLO	.L17
	MOV.B	#0, R8
.L17:
	BIS.W	R8, R13
	MOV.W	#0, R8 { SUB.W	R14, R8
	MOV.B	#1, R12
	CMP.W	#0, R14 { JNE	.L18
	MOV.B	#0, R12
.L18:
	MOV.W	R8, R14 { SUB.W	R13, R14
	MOV.B	#1, R13
	CMP.W	R14, R8 { JLO	.L19
	MOV.B	#0, R13
.L19:
	BIS.W	R13, R12
	MOV.W	#0, R13 { SUB.W	R15, R13
	SUB.W	R12, R13
	MOV.W	R10, R8 { SUB.W	4(R1), R8
	MOV.B	#1, R15
	CMP.W	R8, R10 { JLO	.L20
	MOV.B	#0, R15
.L20:
	MOV.W	R9, R10 { SUB.W	6(R1), R10
	MOV.B	#1, R12
	CMP.W	R10, R9 { JLO	.L21
	MOV.B	#0, R12
.L21:
	MOV.W	R10, R9 { SUB.W	R15, R9
	MOV.B	#1, R15
	CMP.W	R9, R10 { JLO	.L22
	MOV.B	#0, R15
.L22:
	BIS.W	R15, R12
	MOV.W	R14, R10 { SUB.W	R12, R10
	MOV.B	#1, R11
	CMP.W	R10, R14 { JLO	.L24
	MOV.B	#0, R11
.L24:
	SUB.W	R11, R13
	MOV.W	R13, R11
	MOV.B	#63, R12
	CALL	#__mspabi_srall
	MOV.W	R12, 8(R1)
	MOV.W	R13, 10(R1)
	MOV.W	R14, 12(R1)
	MOV.W	R15, 20(R1)
	MOV.W	R5, R8
	MOV.W	R6, R9
	MOV.W	@R1, R10
	MOV.W	2(R1), R11
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	R12, @R1
	MOV.W	R13, R5
	MOV.W	R14, R6
	MOV.W	R15, 2(R1)
	MOV.W	4(R1), R8
	MOV.W	6(R1), R9
	MOV.W	16(R1), R10
	MOV.W	18(R1), R11
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	@R1, R8
	SUB.W	R12, R8
	MOV.B	#1, R9
	CMP.W	R8, @R1 { JLO	.L25
	MOV.B	#0, R9
.L25:
	MOV.W	R5, R12 { SUB.W	R13, R12
	MOV.B	#1, R10
	CMP.W	R12, R5 { JLO	.L26
	MOV.B	#0, R10
.L26:
	MOV.W	R12, R13 { SUB.W	R9, R13
	MOV.B	#1, R9
	CMP.W	R13, R12 { JLO	.L27
	MOV.B	#0, R9
.L27:
	BIS.W	R9, R10
	MOV.W	R6, R9 { SUB.W	R14, R9
	MOV.B	#1, R14
	CMP.W	R9, R6 { JLO	.L28
	MOV.B	#0, R14
.L28:
	MOV.W	R9, R12 { SUB.W	R10, R12
	MOV.B	#1, R10
	CMP.W	R12, R9 { JLO	.L29
	MOV.B	#0, R10
.L29:
	BIS.W	R10, R14
	MOV.W	2(R1), R11
	SUB.W	R15, R11
	SUB.W	R14, R11
	ADD.W	8(R1), R8
	MOV.B	#1, R9
	CMP.W	8(R1), R8 { JLO	.L30
	MOV.B	#0, R9
.L30:
	ADD.W	10(R1), R13
	MOV.B	#1, R10
	CMP.W	10(R1), R13 { JLO	.L31
	MOV.B	#0, R10
.L31:
	ADD.W	R13, R9
	MOV.B	#1, R14
	CMP.W	R13, R9 { JLO	.L32
	MOV.B	#0, R14
.L32:
	BIS.W	R14, R10
	ADD.W	12(R1), R12
	MOV.B	#1, R13
	CMP.W	12(R1), R12 { JLO	.L33
	MOV.B	#0, R13
.L33:
	ADD.W	R12, R10
	MOV.B	#1, R14
	CMP.W	R12, R10 { JLO	.L34
	MOV.B	#0, R14
.L34:
	BIS.W	R14, R13
	ADD.W	20(R1), R11
	ADD.W	R13, R11
	MOV.B	#63, R12
	CALL	#__mspabi_srlll
	MOV.W	R12, R11
	CMP.W	R7, 14(R1) { JNE	.L35
	; start of epilogue
	ADD.W	#22, R1
	BR	#__mspabi_func_epilog_7
	.size	whigh, .-whigh
	.balign 2
	.global	wzero
	.type	wzero, @function
wzero:
; start of function
; framesize_regs:     10
; framesize_locals:   0
; framesize_outgoing: 0
; framesize:          10
; elim ap -> fp       12
; elim fp -> sp       0
; saved regs: R6 R7 R8 R9 R10
	; start of prologue
	PUSH	R10
	PUSH	R9
	PUSH	R8
	PUSH	R7
	PUSH	R6
	; end of prologue
	MOV.W	R12, R13
	ADD.W	#72, R13
	MOV.B	#0, R8
	MOV.B	#0, R9
	MOV.B	#0, R10
	MOV.B	#0, R11
.L38:
	MOV.W	@R12, R6
	MOV.W	2(R12), R7
	MOV.W	4(R12), R15
	MOV.W	6(R12), R14
	ADD.W	#8, R12
	BIS.W	R6, R8
	BIS.W	R7, R9
	BIS.W	R15, R10
	BIS.W	R14, R11
	CMP.W	R12, R13 { JNE	.L38
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	BIS.W	R12, R8
	BIS.W	R13, R9
	BIS.W	R8, R9
	MOV.W	R9, R12
	ADD.W	#-1, R12
	BIC.W	R9, R12
	MOV.B	#15, R13
	CALL	#__mspabi_srli
	; start of epilogue
	BR	#__mspabi_func_epilog_5
	.size	wzero, .-wzero
	.balign 2
	.global	wneg
	.type	wneg, @function
wneg:
; start of function
; framesize_regs:     14
; framesize_locals:   34
; framesize_outgoing: 0
; framesize:          48
; elim ap -> fp       16
; elim fp -> sp       34
; saved regs: R4 R5 R6 R7 R8 R9 R10
	; start of prologue
	PUSH	R10
	PUSH	R9
	PUSH	R8
	PUSH	R7
	PUSH	R6
	PUSH	R5
	PUSH	R4
	SUB.W	#34, R1
	; end of prologue
	MOV.W	R12, R7
	MOV.W	R13, @R1
	ADD.W	#72, R13
	MOV.W	R13, 14(R1)
	MOV.W	@R1, R12
	MOV.B	#0, R8
	MOV.B	#0, R9
	MOV.B	#0, R10
	MOV.B	#0, R11
.L41:
	MOV.W	@R12, R6
	MOV.W	2(R12), R15
	MOV.W	4(R12), R14
	MOV.W	6(R12), R13
	ADD.W	#8, R12
	BIS.W	R6, R8
	BIS.W	R15, R9
	BIS.W	R14, R10
	BIS.W	R13, R11
	CMP.W	R12, 14(R1) { JNE	.L41
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	BIS.W	R8, R12
	BIS.W	R13, R9
	BIS.W	R12, R9
	MOV.W	#0, R12 { SUB.W	R9, R12
	BIS.W	R9, R12
	MOV.B	#15, R13
	CALL	#__mspabi_srli
	MOV.W	R12, 32(R1)
	MOV.W	32(R1), R10
	MOV.W	R10, R12
	MOV.B	#15, R13
	CALL	#__mspabi_srai
	MOV.B	#0, R13
	SUB.W	R10, R13
	MOV.W	R13, 28(R1)
	MOV.B	#1, R13
	CMP.W	#0, R10 { JNE	.L42
	MOV.B	#0, R13
.L42:
	MOV.W	#0, R15 { SUB.W	R12, R15
	MOV.B	#1, R14
	CMP.W	#0, R12 { JNE	.L43
	MOV.B	#0, R14
.L43:
	MOV.W	R15, R10
	SUB.W	R13, R10
	MOV.W	R10, 16(R1)
	MOV.B	#1, R13
	CMP.W	R10, R15 { JLO	.L44
	MOV.B	#0, R13
.L44:
	BIS.W	R13, R14
	MOV.W	#0, R15 { SUB.W	R12, R15
	MOV.B	#1, R13
	CMP.W	#0, R12 { JNE	.L45
	MOV.B	#0, R13
.L45:
	MOV.W	R15, R10
	SUB.W	R14, R10
	MOV.W	R10, 18(R1)
	MOV.B	#1, R14
	CMP.W	R10, R15 { JLO	.L46
	MOV.B	#0, R14
.L46:
	BIS.W	R14, R13
	MOV.W	#0, R14 { SUB.W	R12, R14
	SUB.W	R13, R14
	MOV.W	R14, 22(R1)
	MOV.W	#p521_sc_n, 4(R1)
	MOV.W	R7, 2(R1)
	MOV.W	#0, 8(R1)
	MOV.B	#0, R5
	MOV.B	#0, R6
	MOV.B	#0, R4
.L67:
	MOV.W	4(R1), R7
	MOV.W	@R7, R8
	MOV.W	2(R7), R9
	MOV.W	4(R7), R10
	MOV.W	6(R7), R11
	ADD.W	#8, R7
	MOV.W	R7, 4(R1)
	MOV.W	@R1, R7
	MOV.W	@R7, 6(R1)
	MOV.W	2(R7), 20(R1)
	MOV.W	4(R7), 24(R1)
	MOV.W	6(R7), 26(R1)
	ADD.W	#8, R7
	MOV.W	R7, @R1
	MOV.W	R8, R15 { SUB.W	8(R1), R15
	MOV.B	#1, R14
	CMP.W	R15, R8 { JLO	.L47
	MOV.B	#0, R14
.L47:
	MOV.W	R9, R12 { SUB.W	R5, R12
	MOV.B	#1, R13
	CMP.W	R12, R9 { JLO	.L48
	MOV.B	#0, R13
.L48:
	MOV.W	R12, R7 { SUB.W	R14, R7
	MOV.B	#1, R14
	CMP.W	R7, R12 { JLO	.L49
	MOV.B	#0, R14
.L49:
	BIS.W	R14, R13
	MOV.W	#0, R5 { SUB.W	R6, R5
	MOV.B	#1, R12
	CMP.W	#0, R6 { JNE	.L50
	MOV.B	#0, R12
.L50:
	MOV.W	R5, R14 { SUB.W	R13, R14
	MOV.B	#1, R13
	CMP.W	R14, R5 { JLO	.L51
	MOV.B	#0, R13
.L51:
	BIS.W	R13, R12
	MOV.W	#0, R13 { SUB.W	R4, R13
	SUB.W	R12, R13
	MOV.W	R15, R12
	SUB.W	6(R1), R12
	MOV.W	R12, 12(R1)
	MOV.B	#1, R6
	CMP.W	R12, R15 { JLO	.L52
	MOV.B	#0, R6
.L52:
	MOV.W	R7, R15 { SUB.W	20(R1), R15
	MOV.B	#1, R12
	CMP.W	R15, R7 { JLO	.L53
	MOV.B	#0, R12
.L53:
	MOV.W	R15, R7
	SUB.W	R6, R7
	MOV.W	R7, 10(R1)
	MOV.B	#1, R7
	CMP.W	10(R1), R15 { JLO	.L54
	MOV.B	#0, R7
.L54:
	BIS.W	R7, R12
	MOV.W	R14, R7 { SUB.W	R12, R7
	MOV.B	#1, R12
	CMP.W	R7, R14 { JLO	.L56
	MOV.B	#0, R12
.L56:
	SUB.W	R12, R13
	MOV.W	R13, 8(R1)
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	R12, R4
	MOV.W	R13, R5
	MOV.W	R14, R6
	MOV.W	R15, 30(R1)
	MOV.W	6(R1), R8
	MOV.W	20(R1), R9
	MOV.W	24(R1), R10
	MOV.W	26(R1), R11
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	R4, R10
	SUB.W	R12, R10
	MOV.W	R10, 6(R1)
	MOV.B	#1, R10
	CMP.W	6(R1), R4 { JLO	.L57
	MOV.B	#0, R10
.L57:
	MOV.W	R5, R12 { SUB.W	R13, R12
	MOV.B	#1, R13
	CMP.W	R12, R5 { JLO	.L58
	MOV.B	#0, R13
.L58:
	MOV.W	R12, R5 { SUB.W	R10, R5
	MOV.B	#1, R10
	CMP.W	R5, R12 { JLO	.L59
	MOV.B	#0, R10
.L59:
	BIS.W	R10, R13
	MOV.W	R6, R10 { SUB.W	R14, R10
	MOV.B	#1, R12
	CMP.W	R10, R6 { JLO	.L60
	MOV.B	#0, R12
.L60:
	MOV.W	R10, R6 { SUB.W	R13, R6
	MOV.B	#1, R13
	CMP.W	R6, R10 { JLO	.L61
	MOV.B	#0, R13
.L61:
	BIS.W	R13, R12
	MOV.W	30(R1), R4
	SUB.W	R15, R4
	SUB.W	R12, R4
	MOV.W	12(R1), R8
	MOV.W	10(R1), R9
	MOV.W	R7, R10
	MOV.W	8(R1), R11
	MOV.B	#63, R12
	CALL	#__mspabi_srall
	MOV.W	6(R1), R8
	ADD.W	R12, R8
	MOV.B	#1, R9
	CMP.W	6(R1), R8 { JLO	.L62
	MOV.B	#0, R9
.L62:
	ADD.W	R5, R13
	MOV.B	#1, R10
	CMP.W	R5, R13 { JLO	.L63
	MOV.B	#0, R10
.L63:
	ADD.W	R13, R9
	MOV.B	#1, R12
	CMP.W	R13, R9 { JLO	.L64
	MOV.B	#0, R12
.L64:
	BIS.W	R12, R10
	ADD.W	R6, R14
	MOV.B	#1, R7
	CMP.W	R6, R14 { JLO	.L65
	MOV.B	#0, R7
.L65:
	ADD.W	R14, R10
	MOV.B	#1, R12
	CMP.W	R14, R10 { JLO	.L66
	MOV.B	#0, R12
.L66:
	BIS.W	R12, R7
	ADD.W	R15, R4
	ADD.W	R4, R7
	MOV.W	R7, R11
	MOV.B	#63, R12
	CALL	#__mspabi_srlll
	MOV.W	R12, 8(R1)
	MOV.W	R13, R5
	MOV.W	R14, R6
	MOV.W	R15, R4
	MOV.W	R7, R11
	MOV.B	#32, R12
	CALL	#__mspabi_sllll
	BIS.W	12(R1), R12
	BIS.W	10(R1), R13
	AND.W	28(R1), R12
	MOV.W	2(R1), R7
	MOV.W	R12, @R7
	AND.W	16(R1), R13
	MOV.W	R13, 2(R7)
	AND.W	18(R1), R14
	MOV.W	R14, 4(R7)
	AND.W	22(R1), R15
	MOV.W	R15, 6(R7)
	ADD.W	#8, R7
	MOV.W	R7, 2(R1)
	CMP.W	@R1, 14(R1) { JNE	.L67
	MOV.B	#0, R12
	; start of epilogue
	ADD.W	#34, R1
	BR	#__mspabi_func_epilog_7
	.size	wneg, .-wneg
	.section	.rodata
	.balign 2
	.type	p521_sc_half_n, @object
	.size	p521_sc_half_n, 72
p521_sc_half_n:
	.short	12804
	.short	18588
	.short	-9329
	.short	23991
	.short	9175
	.short	17614
	.short	-6948
	.short	7642
	.short	-11544
	.short	31620
	.short	164
	.short	-16410
	.short	-13515
	.short	-8297
	.short	17345
	.short	10435
	.short	-3
	.short	-1
	.short	-1
	.short	-1
	.short	-1
	.short	-1
	.short	-1
	.short	-1
	.short	-1
	.short	-1
	.short	-1
	.short	-1
	.short	-1
	.short	-1
	.short	-1
	.short	-1
	.short	255
	.short	0
	.short	0
	.short	0
	.balign 2
	.type	p521_sc_n, @object
	.size	p521_sc_n, 72
p521_sc_n:
	.short	25609
	.short	-28360
	.short	-18658
	.short	-17553
	.short	18350
	.short	-30308
	.short	-13896
	.short	15285
	.short	-23088
	.short	-2295
	.short	328
	.short	32716
	.short	-27029
	.short	-16593
	.short	-30845
	.short	20870
	.short	-6
	.short	-1
	.short	-1
	.short	-1
	.short	-1
	.short	-1
	.short	-1
	.short	-1
	.short	-1
	.short	-1
	.short	-1
	.short	-1
	.short	-1
	.short	-1
	.short	-1
	.short	-1
	.short	511
	.short	0
	.short	0
	.short	0
	.ident	"GCC: (Mitto Systems Limited - msp430-gcc 9.3.1.11) 9.3.1"
	.mspabi_attribute 4, 1
	.mspabi_attribute 6, 1
	.mspabi_attribute 8, 1
	.gnu_attribute 4, 1
