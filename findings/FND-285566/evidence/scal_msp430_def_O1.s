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
	MOV.W	R12, R10
	MOV.W	R13, R9
	MOV.W	R14, 14(R1)
	MOV.W	14(R1), R8
	MOV.W	R8, R12
	CALL	#__mspabi_srai_15
	MOV.W	R12, R6
	MOV.W	R8, R5
	ADD.W	#-1, R5
	MOV.B	#1, R14
	CMP.W	#0, R8 { JNE	.L2
	MOV.B	#0, R14
.L2:
	MOV.W	R12, R15
	ADD.W	#-1, R15
	MOV.B	#1, R13
	CMP.W	#0, R12 { JNE	.L3
	MOV.B	#0, R13
.L3:
	ADD.W	R15, R14
	MOV.B	#1, R7
	CMP.W	R15, R14 { JLO	.L4
	MOV.B	#0, R7
.L4:
	BIS.W	R7, R13
	MOV.W	R12, R7
	ADD.W	#-1, R7
	MOV.B	#1, R15
	CMP.W	R6, R7 { JLO	.L5
	MOV.B	#0, R15
.L5:
	ADD.W	R7, R13
	MOV.B	#1, R6
	CMP.W	R7, R13 { JLO	.L6
	MOV.B	#0, R6
.L6:
	BIS.W	R6, R15
	MOV.W	R5, 2(R1)
	MOV.W	R14, 4(R1)
	MOV.W	R13, 6(R1)
	MOV.W	R12, R13
	ADD.W	#-1, R13
	ADD.W	R13, R15
	MOV.W	R15, 8(R1)
	MOV.B	#0, R13
	MOV.B	#0, R15
	MOV.W	R13, R4 { SUB.W	R8, R4
	MOV.B	#1, R7
	CMP.W	R8, R13 { JNE	.L7
	MOV.B	#0, R7
.L7:
	MOV.W	R13, R8 { SUB.W	R12, R8
	MOV.B	#1, R14
	CMP.W	R8, R13 { JLO	.L8
	MOV.B	#0, R14
.L8:
	MOV.W	R8, R5 { SUB.W	R7, R5
	MOV.B	#1, R13
	CMP.W	R5, R8 { JLO	.L9
	MOV.B	#0, R13
.L9:
	BIS.W	R13, R14
	MOV.W	R15, R8 { SUB.W	R12, R8
	MOV.B	#1, R13
	CMP.W	R8, R15 { JLO	.L10
	MOV.B	#0, R13
.L10:
	MOV.W	R8, R15 { SUB.W	R14, R15
	MOV.B	#1, R14
	CMP.W	R15, R8 { JLO	.L11
	MOV.B	#0, R14
.L11:
	BIS.W	R14, R13
	MOV.W	#0, R14 { SUB.W	R12, R14
	MOV.W	R15, 10(R1)
	SUB.W	R13, R14
	MOV.W	R14, 12(R1)
	MOV.W	R10, R14
	MOV.W	R9, R13
	ADD.W	#72, R10
	MOV.W	R10, @R1
.L12:
	MOV.W	@R14, R11
	MOV.W	2(R14), R7
	MOV.W	4(R14), R9
	MOV.W	6(R14), R15
	ADD.W	#8, R14
	MOV.W	@R13, R6
	MOV.W	2(R13), R8
	MOV.W	4(R13), R10
	MOV.W	6(R13), R12
	ADD.W	#8, R13
	AND.W	2(R1), R11
	AND.W	4(R1), R7
	AND.W	6(R1), R9
	AND.W	8(R1), R15
	AND.W	R4, R6
	AND.W	R5, R8
	AND.W	10(R1), R10
	AND.W	12(R1), R12
	BIS.W	R6, R11
	MOV.W	R11, -8(R14)
	BIS.W	R8, R7
	MOV.W	R7, -6(R14)
	BIS.W	R10, R9
	MOV.W	R9, -4(R14)
	BIS.W	R12, R15
	MOV.W	R15, -2(R14)
	CMP.W	@R1, R14 { JNE	.L12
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
; framesize_locals:   24
; framesize_outgoing: 0
; framesize:          38
; elim ap -> fp       16
; elim fp -> sp       24
; saved regs: R4 R5 R6 R7 R8 R9 R10
	; start of prologue
	PUSH	R10
	PUSH	R9
	PUSH	R8
	PUSH	R7
	PUSH	R6
	PUSH	R5
	PUSH	R4
	SUB.W	#24, R1
	; end of prologue
	MOV.W	#p521_sc_half_n, R7
	MOV.W	R12, R4
	MOV.B	#0, R12
	MOV.B	#0, R13
	MOV.B	#0, R10
	MOV.B	#1, R5
	MOV.W	R4, R6
	MOV.W	R10, R14
	BR	#.L35
.L34:
	BIS.W	R14, R13
	ADD.W	22(R1), R11
	ADD.W	R13, R11
	MOV.B	#63, R12
	CALL	#__mspabi_srlll
	MOV.W	R15, R10
	CMP.W	#p521_sc_half_n+72, R7 { JEQ	.L37
.L35:
	MOV.W	@R7, @R1
	MOV.W	2(R7), 2(R1)
	MOV.W	4(R7), 4(R1)
	MOV.W	6(R7), 16(R1)
	ADD.W	#8, R7
	MOV.W	@R6, 6(R1)
	MOV.W	2(R6), 8(R1)
	MOV.W	4(R6), 18(R1)
	MOV.W	6(R6), 20(R1)
	ADD.W	#8, R6
	MOV.W	2(R1), R15
	MOV.W	@R1, R4
	SUB.W	R12, R4
	MOV.W	R5, R12
	CMP.W	R4, @R1 { JLO	.L15
	MOV.B	#0, R12
.L15:
	MOV.W	2(R1), R9
	SUB.W	R13, R9
	MOV.B	#1, R8
	CMP.W	R9, R15 { JLO	.L16
	MOV.B	#0, R8
.L16:
	MOV.W	R9, R13 { SUB.W	R12, R13
	MOV.W	R5, R12
	CMP.W	R13, R9 { JLO	.L17
	MOV.B	#0, R12
.L17:
	BIS.W	R12, R8
	MOV.W	R13, R9
	MOV.W	#0, R15 { SUB.W	R14, R15
	MOV.B	#1, R14
	MOV.B	#0, R12
	CMP.W	R15, R12 { JLO	.L18
	MOV.B	#0, R14
.L18:
	MOV.W	R15, R12 { SUB.W	R8, R12
	MOV.W	R5, R8
	CMP.W	R12, R15 { JLO	.L19
	MOV.B	#0, R8
.L19:
	BIS.W	R8, R14
	MOV.W	R12, R15
	MOV.W	#0, R11 { SUB.W	R10, R11
	SUB.W	R14, R11
	MOV.W	R4, R8 { SUB.W	6(R1), R8
	MOV.W	R5, R10
	CMP.W	R8, R4 { JLO	.L20
	MOV.B	#0, R10
.L20:
	SUB.W	8(R1), R13
	MOV.B	#1, R14
	CMP.W	R13, R9 { JLO	.L21
	MOV.B	#0, R14
.L21:
	MOV.W	R13, R9 { SUB.W	R10, R9
	MOV.W	R5, R10
	CMP.W	R9, R13 { JLO	.L22
	MOV.B	#0, R10
.L22:
	BIS.W	R10, R14
	MOV.B	#1, R13
	CMP.W	R12, R15 { JLO	.L23
	MOV.B	#0, R13
.L23:
	MOV.W	R12, R10 { SUB.W	R14, R10
	MOV.W	R5, R14
	CMP.W	R10, R12 { JLO	.L24
	MOV.B	#0, R14
.L24:
	BIS.W	R14, R13
	SUB.W	R13, R11
	MOV.B	#63, R12
	CALL	#__mspabi_srall
	MOV.W	R12, 10(R1)
	MOV.W	R13, 12(R1)
	MOV.W	R14, 14(R1)
	MOV.W	R15, 22(R1)
	MOV.W	@R1, R8
	MOV.W	2(R1), R9
	MOV.W	4(R1), R10
	MOV.W	16(R1), R11
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	R12, R4
	MOV.W	R13, @R1
	MOV.W	R14, 2(R1)
	MOV.W	R15, 4(R1)
	MOV.W	6(R1), R8
	MOV.W	8(R1), R9
	MOV.W	18(R1), R10
	MOV.W	20(R1), R11
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	R4, R8 { SUB.W	R12, R8
	MOV.W	R5, R9
	CMP.W	R8, R4 { JLO	.L25
	MOV.B	#0, R9
.L25:
	MOV.W	@R1, R12
	SUB.W	R13, R12
	MOV.B	#1, R10
	CMP.W	R12, @R1 { JLO	.L26
	MOV.B	#0, R10
.L26:
	MOV.W	R12, R13 { SUB.W	R9, R13
	MOV.W	R5, R9
	CMP.W	R13, R12 { JLO	.L27
	MOV.B	#0, R9
.L27:
	BIS.W	R9, R10
	MOV.W	2(R1), R9
	SUB.W	R14, R9
	MOV.B	#1, R14
	CMP.W	R9, 2(R1) { JLO	.L28
	MOV.B	#0, R14
.L28:
	MOV.W	R9, R12 { SUB.W	R10, R12
	MOV.W	R5, R10
	CMP.W	R12, R9 { JLO	.L29
	MOV.B	#0, R10
.L29:
	BIS.W	R10, R14
	MOV.W	4(R1), R11
	SUB.W	R15, R11
	SUB.W	R14, R11
	ADD.W	10(R1), R8
	MOV.W	R5, R9
	CMP.W	10(R1), R8 { JLO	.L30
	MOV.B	#0, R9
.L30:
	ADD.W	12(R1), R13
	MOV.B	#1, R10
	CMP.W	12(R1), R13 { JLO	.L31
	MOV.B	#0, R10
.L31:
	ADD.W	R13, R9
	MOV.W	R5, R14
	CMP.W	R13, R9 { JLO	.L32
	MOV.B	#0, R14
.L32:
	BIS.W	R14, R10
	ADD.W	14(R1), R12
	MOV.B	#1, R13
	CMP.W	14(R1), R12 { JLO	.L33
	MOV.B	#0, R13
.L33:
	ADD.W	R12, R10
	MOV.W	R5, R14
	CMP.W	R12, R10 { JLO	.L34
	MOV.B	#0, R14
	BR	#.L34
.L37:
	; start of epilogue
	ADD.W	#24, R1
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
	MOV.W	R12, R8
	ADD.W	#72, R8
	MOV.B	#0, R6
	MOV.B	#0, R7
	MOV.B	#0, R10
	MOV.B	#0, R11
.L39:
	MOV.W	@R12, R9
	MOV.W	2(R12), R15
	MOV.W	4(R12), R14
	MOV.W	6(R12), R13
	ADD.W	#8, R12
	BIS.W	R9, R6
	BIS.W	R15, R7
	BIS.W	R14, R10
	BIS.W	R13, R11
	CMP.W	R8, R12 { JNE	.L39
	MOV.W	R6, R8
	MOV.W	R7, R9
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	BIS.W	R6, R12
	BIS.W	R13, R7
	BIS.W	R7, R12
	MOV.W	#0, R6 { SUB.W	R12, R6
	BIS.W	R6, R12
	INV.W	R12
	CALL	#__mspabi_srli_15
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
	MOV.W	R13, 6(R1)
	MOV.W	R13, R8
	ADD.W	#72, R8
	MOV.W	R13, R12
	MOV.B	#0, R5
	MOV.B	#0, R6
	MOV.B	#0, R10
	MOV.B	#0, R11
.L42:
	MOV.W	@R12, R9
	MOV.W	2(R12), R15
	MOV.W	4(R12), R14
	MOV.W	6(R12), R13
	ADD.W	#8, R12
	BIS.W	R9, R5
	BIS.W	R15, R6
	BIS.W	R14, R10
	BIS.W	R13, R11
	CMP.W	R8, R12 { JNE	.L42
	MOV.W	R5, R8
	MOV.W	R6, R9
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	BIS.W	R5, R12
	BIS.W	R13, R6
	BIS.W	R12, R6
	MOV.W	#0, R12 { SUB.W	R6, R12
	BIS.W	R6, R12
	CALL	#__mspabi_srli_15
	MOV.W	R12, 32(R1)
	MOV.W	32(R1), R10
	MOV.W	R10, R12
	CALL	#__mspabi_srai_15
	MOV.B	#0, R13
	MOV.B	#0, R6
	MOV.W	R13, R8 { SUB.W	R10, R8
	MOV.B	#1, R5
	CMP.W	R10, R13 { JNE	.L43
	MOV.B	#0, R5
.L43:
	MOV.W	R13, R15 { SUB.W	R12, R15
	MOV.B	#1, R14
	CMP.W	R15, R13 { JLO	.L44
	MOV.B	#0, R14
.L44:
	MOV.W	R15, R9 { SUB.W	R5, R9
	MOV.B	#1, R13
	CMP.W	R9, R15 { JLO	.L45
	MOV.B	#0, R13
.L45:
	BIS.W	R13, R14
	MOV.W	R6, R15 { SUB.W	R12, R15
	MOV.B	#1, R13
	CMP.W	R15, R6 { JLO	.L46
	MOV.B	#0, R13
.L46:
	MOV.W	R15, R10 { SUB.W	R14, R10
	MOV.B	#1, R14
	CMP.W	R10, R15 { JLO	.L47
	MOV.B	#0, R14
.L47:
	BIS.W	R14, R13
	MOV.W	#0, R14 { SUB.W	R12, R14
	MOV.W	R8, 24(R1)
	MOV.W	R9, 26(R1)
	MOV.W	R10, 28(R1)
	SUB.W	R13, R14
	MOV.W	R14, 30(R1)
	MOV.W	#p521_sc_n, @R1
	MOV.W	R7, 8(R1)
	MOV.B	#0, R6
	MOV.W	#0, 10(R1)
	MOV.W	#0, 12(R1)
	MOV.W	#0, 14(R1)
	BR	#.L68
.L67:
	BIS.W	R13, R12
	ADD.W	R15, R7
	ADD.W	R12, R7
	MOV.W	4(R1), R8
	MOV.W	R4, R9
	MOV.W	R5, R10
	MOV.W	R7, R11
	MOV.B	#63, R12
	CALL	#__mspabi_srlll
	MOV.W	R12, R6
	MOV.W	R13, 10(R1)
	MOV.W	R14, 12(R1)
	MOV.W	R15, 14(R1)
	MOV.W	R7, R11
	MOV.B	#32, R12
	CALL	#__mspabi_sllll
	BIS.W	16(R1), R12
	BIS.W	18(R1), R13
	AND.W	24(R1), R12
	MOV.W	8(R1), R5
	MOV.W	R12, @R5
	AND.W	26(R1), R13
	MOV.W	R13, 2(R5)
	AND.W	28(R1), R14
	MOV.W	R14, 4(R5)
	AND.W	30(R1), R15
	MOV.W	R15, 6(R5)
	ADD.W	#8, R5
	MOV.W	R5, 8(R1)
	CMP.W	#p521_sc_n+72, @R1 { JEQ	.L71
.L68:
	MOV.W	@R1, R5
	MOV.W	@R5, R8
	MOV.W	2(R5), R9
	MOV.W	4(R5), R10
	MOV.W	6(R5), R11
	ADD.W	#8, R5
	MOV.W	R5, @R1
	MOV.W	6(R1), R5
	MOV.W	@R5, R4
	MOV.W	2(R5), 2(R1)
	MOV.W	4(R5), 20(R1)
	MOV.W	6(R5), 22(R1)
	ADD.W	#8, R5
	MOV.W	R5, 6(R1)
	MOV.W	R9, R14
	MOV.W	R8, R15 { SUB.W	R6, R15
	MOV.B	#1, R12
	CMP.W	R15, R8 { JLO	.L48
	MOV.B	#0, R12
.L48:
	MOV.W	R9, R13 { SUB.W	10(R1), R13
	MOV.B	#1, R7
	CMP.W	R13, R14 { JLO	.L49
	MOV.B	#0, R7
.L49:
	MOV.W	R13, R14 { SUB.W	R12, R14
	MOV.B	#1, R12
	CMP.W	R14, R13 { JLO	.L50
	MOV.B	#0, R12
.L50:
	BIS.W	R12, R7
	MOV.W	R14, R13
	MOV.B	#0, R6
	SUB.W	12(R1), R6
	MOV.B	#1, R5
	MOV.B	#0, R12
	CMP.W	R6, R12 { JLO	.L51
	MOV.B	#0, R5
.L51:
	MOV.W	R6, R12 { SUB.W	R7, R12
	MOV.B	#1, R7
	CMP.W	R12, R6 { JLO	.L52
	MOV.B	#0, R7
.L52:
	BIS.W	R7, R5
	MOV.W	R12, R6
	MOV.B	#0, R7
	SUB.W	14(R1), R7
	SUB.W	R5, R7
	MOV.W	R15, R5
	SUB.W	R4, R5
	MOV.W	R5, 16(R1)
	MOV.B	#1, R5
	CMP.W	16(R1), R15 { JLO	.L53
	MOV.B	#0, R5
.L53:
	SUB.W	2(R1), R14
	MOV.B	#1, R15
	CMP.W	R14, R13 { JLO	.L54
	MOV.B	#0, R15
.L54:
	MOV.W	R14, R13 { SUB.W	R5, R13
	MOV.B	#1, R5
	CMP.W	R13, R14 { JLO	.L55
	MOV.B	#0, R5
.L55:
	BIS.W	R5, R15
	MOV.B	#1, R14
	CMP.W	R12, R6 { JLO	.L56
	MOV.B	#0, R14
.L56:
	MOV.W	R12, R6
	SUB.W	R15, R6
	MOV.W	R6, 4(R1)
	MOV.B	#1, R15
	CMP.W	R6, R12 { JLO	.L57
	MOV.B	#0, R15
.L57:
	BIS.W	R15, R14
	SUB.W	R14, R7
	MOV.W	R7, 12(R1)
	MOV.W	R13, 18(R1)
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	R12, R5
	MOV.W	R13, R6
	MOV.W	R14, R7
	MOV.W	R15, 14(R1)
	MOV.W	R4, R8
	MOV.W	2(R1), R9
	MOV.W	20(R1), R10
	MOV.W	22(R1), R11
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	R5, R10
	SUB.W	R12, R10
	MOV.W	R10, 10(R1)
	MOV.B	#1, R12
	CMP.W	R10, R5 { JLO	.L58
	MOV.B	#0, R12
.L58:
	MOV.W	R6, R4 { SUB.W	R13, R4
	MOV.B	#1, R13
	CMP.W	R4, R6 { JLO	.L59
	MOV.B	#0, R13
.L59:
	MOV.W	R4, R5
	SUB.W	R12, R5
	MOV.W	R5, 2(R1)
	MOV.B	#1, R12
	CMP.W	R5, R4 { JLO	.L60
	MOV.B	#0, R12
.L60:
	BIS.W	R12, R13
	MOV.W	2(R1), R4
	MOV.W	R7, R5 { SUB.W	R14, R5
	MOV.B	#1, R12
	CMP.W	R5, R7 { JLO	.L61
	MOV.B	#0, R12
.L61:
	MOV.W	R5, R6 { SUB.W	R13, R6
	MOV.B	#1, R13
	CMP.W	R6, R5 { JLO	.L62
	MOV.B	#0, R13
.L62:
	BIS.W	R13, R12
	MOV.W	R6, R5
	MOV.W	14(R1), R7
	SUB.W	R15, R7
	SUB.W	R12, R7
	MOV.W	16(R1), R8
	MOV.W	18(R1), R9
	MOV.W	4(R1), R10
	MOV.W	12(R1), R11
	MOV.B	#63, R12
	CALL	#__mspabi_srall
	ADD.W	10(R1), R12
	MOV.W	R12, 4(R1)
	MOV.B	#1, R12
	CMP.W	10(R1), 4(R1) { JLO	.L63
	MOV.B	#0, R12
.L63:
	ADD.W	2(R1), R13
	MOV.B	#1, R10
	CMP.W	R4, R13 { JLO	.L64
	MOV.B	#0, R10
.L64:
	MOV.W	R12, R4
	ADD.W	R13, R4
	MOV.B	#1, R12
	CMP.W	R13, R4 { JLO	.L65
	MOV.B	#0, R12
.L65:
	BIS.W	R12, R10
	ADD.W	R6, R14
	MOV.B	#1, R12
	CMP.W	R5, R14 { JLO	.L66
	MOV.B	#0, R12
.L66:
	MOV.W	R10, R5
	ADD.W	R14, R5
	MOV.B	#1, R13
	CMP.W	R14, R5 { JLO	.L67
	MOV.B	#0, R13
	BR	#.L67
.L71:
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
