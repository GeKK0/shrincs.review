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
	MOV.W	R14, 14(R1)
	MOV.W	14(R1), R10
	MOV.W	R10, R15
	RRA.W	R15
	RRA.W	R15
	RRA.W	R15
	RRA.W	R15
	RRA.W	R15
	RRA.W	R15
	RRA.W	R15
	RRA.W	R15
	RRA.W	R15
	RRA.W	R15
	RRA.W	R15
	RRA.W	R15
	RRA.W	R15
	RRA.W	R15
	RRA.W	R15
	MOV.W	R10, R14
	ADD.W	#-1, R14
	MOV.W	R14, 10(R1)
	MOV.B	#1, R9
	CMP.W	#0, R10 { JNE	.L2
	MOV.B	#0, R9
.L2:
	MOV.W	R15, R14
	ADD.W	#-1, R14
	MOV.B	#1, R8
	CMP.W	#0, R15 { JNE	.L3
	MOV.B	#0, R8
.L3:
	ADD.W	R14, R9
	MOV.W	R9, @R1
	MOV.B	#1, R9
	CMP.W	R14, @R1 { JLO	.L4
	MOV.B	#0, R9
.L4:
	BIS.W	R9, R8
	MOV.B	#1, R9
	CMP.W	R15, R14 { JLO	.L5
	MOV.B	#0, R9
.L5:
	ADD.W	R14, R8
	MOV.W	R8, 2(R1)
	MOV.B	#1, R8
	CMP.W	R14, 2(R1) { JLO	.L6
	MOV.B	#0, R8
.L6:
	BIS.W	R8, R9
	ADD.W	R14, R9
	MOV.W	R9, 6(R1)
	MOV.B	#0, R14
	SUB.W	R10, R14
	MOV.W	R14, 12(R1)
	MOV.B	#1, R9
	CMP.W	#0, R10 { JNE	.L7
	MOV.B	#0, R9
.L7:
	MOV.W	#0, R14 { SUB.W	R15, R14
	MOV.B	#1, R10
	CMP.W	#0, R15 { JNE	.L8
	MOV.B	#0, R10
.L8:
	MOV.W	R14, R5 { SUB.W	R9, R5
	MOV.B	#1, R15
	CMP.W	R5, R14 { JLO	.L9
	MOV.B	#0, R15
.L9:
	BIS.W	R15, R10
	MOV.B	#1, R15
	CMP.W	#0, R14 { JNE	.L10
	MOV.B	#0, R15
.L10:
	MOV.W	R14, R4 { SUB.W	R10, R4
	MOV.B	#1, R10
	CMP.W	R4, R14 { JLO	.L11
	MOV.B	#0, R10
.L11:
	BIS.W	R10, R15
	SUB.W	R15, R14
	MOV.W	R14, 8(R1)
	MOV.W	R12, R14
	ADD.W	#72, R14
	MOV.W	R14, 4(R1)
.L12:
	MOV.W	@R12, R11
	MOV.W	2(R12), R7
	MOV.W	4(R12), R9
	MOV.W	6(R12), R15
	ADD.W	#8, R12
	MOV.W	@R13, R6
	MOV.W	2(R13), R8
	MOV.W	4(R13), R10
	MOV.W	6(R13), R14
	ADD.W	#8, R13
	AND.W	10(R1), R11
	AND.W	@R1, R7
	AND.W	2(R1), R9
	AND.W	6(R1), R15
	AND.W	12(R1), R6
	AND.W	R5, R8
	AND.W	R4, R10
	AND.W	8(R1), R14
	BIS.W	R6, R11
	MOV.W	R11, -8(R12)
	BIS.W	R8, R7
	MOV.W	R7, -6(R12)
	BIS.W	R10, R9
	MOV.W	R9, -4(R12)
	BIS.W	R14, R15
	MOV.W	R15, -2(R12)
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
	MOV.W	#p521_sc_half_n+8, R7
	MOV.W	#12804, R8
	MOV.W	#18588, R9
	MOV.W	#-9329, 4(R1)
	MOV.W	#23991, 6(R1)
	MOV.B	#0, R10
	MOV.B	#0, R13
	MOV.B	#0, R14
	MOV.B	#0, R15
	MOV.B	#1, R4
	MOV.B	#0, R5
	MOV.W	R7, @R1
	MOV.W	R12, 2(R1)
	MOV.W	R8, R7
	MOV.W	R9, R6
	BR	#.L37
.L38:
	MOV.W	@R1, R12
	MOV.W	@R12, R7
	MOV.W	2(R12), R6
	MOV.W	4(R12), 4(R1)
	MOV.W	6(R12), 6(R1)
	ADD.W	#8, R12
	MOV.W	R12, @R1
.L37:
	MOV.W	2(R1), R9
	MOV.W	@R9, 8(R1)
	MOV.W	2(R9), 10(R1)
	MOV.W	4(R9), 18(R1)
	MOV.W	6(R9), 20(R1)
	ADD.W	#8, R9
	MOV.W	R9, 2(R1)
	MOV.W	R7, R9 { SUB.W	R10, R9
	MOV.W	R4, R8
	CMP.W	R9, R7 { JLO	.L16
	MOV.W	R5, R8
.L16:
	MOV.W	R6, R12 { SUB.W	R13, R12
	MOV.B	#1, R13
	CMP.W	R12, R6 { JLO	.L17
	MOV.B	#0, R13
.L17:
	MOV.W	R12, R10 { SUB.W	R8, R10
	MOV.W	R4, R8
	CMP.W	R10, R12 { JLO	.L18
	MOV.W	R5, R8
.L18:
	BIS.W	R8, R13
	MOV.W	#0, R8 { SUB.W	R14, R8
	MOV.B	#1, R12
	CMP.W	#0, R14 { JNE	.L19
	MOV.B	#0, R12
.L19:
	MOV.W	R8, R14 { SUB.W	R13, R14
	MOV.W	R4, R13
	CMP.W	R14, R8 { JLO	.L20
	MOV.W	R5, R13
.L20:
	BIS.W	R13, R12
	MOV.W	#0, R13 { SUB.W	R15, R13
	SUB.W	R12, R13
	MOV.W	R9, R8 { SUB.W	8(R1), R8
	MOV.W	R4, R15
	CMP.W	R8, R9 { JLO	.L21
	MOV.W	R5, R15
.L21:
	MOV.W	R10, R11 { SUB.W	10(R1), R11
	MOV.B	#1, R12
	CMP.W	R11, R10 { JLO	.L22
	MOV.B	#0, R12
.L22:
	MOV.W	R11, R9 { SUB.W	R15, R9
	MOV.W	R4, R15
	CMP.W	R9, R11 { JLO	.L23
	MOV.W	R5, R15
.L23:
	BIS.W	R15, R12
	MOV.B	#0, R11
	MOV.W	R14, R10 { SUB.W	R12, R10
	MOV.W	R4, R12
	CMP.W	R10, R14 { JLO	.L25
	MOV.W	R5, R12
.L25:
	BIS.W	R12, R11
	SUB.W	R11, R13
	MOV.W	R13, R11
	MOV.B	#63, R12
	CALL	#__mspabi_srall
	MOV.W	R12, 12(R1)
	MOV.W	R13, 14(R1)
	MOV.W	R14, 16(R1)
	MOV.W	R15, 22(R1)
	MOV.W	R7, R8
	MOV.W	R6, R9
	MOV.W	4(R1), R10
	MOV.W	6(R1), R11
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	R12, R6
	MOV.W	R13, R7
	MOV.W	R14, 4(R1)
	MOV.W	R15, 6(R1)
	MOV.W	8(R1), R8
	MOV.W	10(R1), R9
	MOV.W	18(R1), R10
	MOV.W	20(R1), R11
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	R6, R8 { SUB.W	R12, R8
	MOV.W	R4, R9
	CMP.W	R8, R6 { JLO	.L26
	MOV.W	R5, R9
.L26:
	MOV.W	R7, R12 { SUB.W	R13, R12
	MOV.B	#1, R10
	CMP.W	R12, R7 { JLO	.L27
	MOV.B	#0, R10
.L27:
	MOV.W	R12, R13 { SUB.W	R9, R13
	MOV.W	R4, R9
	CMP.W	R13, R12 { JLO	.L28
	MOV.W	R5, R9
.L28:
	BIS.W	R9, R10
	MOV.W	4(R1), R9
	SUB.W	R14, R9
	MOV.B	#1, R14
	CMP.W	R9, 4(R1) { JLO	.L29
	MOV.B	#0, R14
.L29:
	MOV.W	R9, R12 { SUB.W	R10, R12
	MOV.W	R4, R10
	CMP.W	R12, R9 { JLO	.L30
	MOV.W	R5, R10
.L30:
	BIS.W	R10, R14
	MOV.W	6(R1), R11
	SUB.W	R15, R11
	SUB.W	R14, R11
	ADD.W	12(R1), R8
	MOV.W	R4, R9
	CMP.W	12(R1), R8 { JLO	.L31
	MOV.W	R5, R9
.L31:
	ADD.W	14(R1), R13
	MOV.B	#1, R10
	CMP.W	14(R1), R13 { JLO	.L32
	MOV.B	#0, R10
.L32:
	ADD.W	R13, R9
	MOV.W	R4, R14
	CMP.W	R13, R9 { JLO	.L33
	MOV.W	R5, R14
.L33:
	BIS.W	R14, R10
	ADD.W	16(R1), R12
	MOV.B	#1, R13
	CMP.W	16(R1), R12 { JLO	.L34
	MOV.B	#0, R13
.L34:
	ADD.W	R12, R10
	MOV.W	R4, R14
	CMP.W	R12, R10 { JLO	.L35
	MOV.W	R5, R14
.L35:
	BIS.W	R14, R13
	ADD.W	22(R1), R11
	ADD.W	R13, R11
	MOV.B	#63, R12
	CALL	#__mspabi_srlll
	MOV.W	R12, R10
	MOV.W	#p521_sc_half_n+72, R9
	CMP.W	@R1, R9 { JNE	.L38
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
	MOV.W	R12, R6
	ADD.W	#72, R6
	MOV.B	#0, R8
	MOV.B	#0, R9
	MOV.B	#0, R10
	MOV.B	#0, R11
.L40:
	MOV.W	@R12, R7
	MOV.W	2(R12), R15
	MOV.W	4(R12), R14
	MOV.W	6(R12), R13
	ADD.W	#8, R12
	BIS.W	R7, R8
	BIS.W	R15, R9
	BIS.W	R14, R10
	BIS.W	R13, R11
	CMP.W	R12, R6 { JNE	.L40
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	BIS.W	R12, R8
	BIS.W	R13, R9
	BIS.W	R8, R9
	MOV.W	R9, R12
	ADD.W	#-1, R12
	BIC.W	R9, R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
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
	MOV.W	R13, 4(R1)
	MOV.W	R13, R5
	ADD.W	#72, R5
	MOV.W	R13, R12
	MOV.B	#0, R8
	MOV.B	#0, R9
	MOV.B	#0, R10
	MOV.B	#0, R11
.L43:
	MOV.W	@R12, R6
	MOV.W	2(R12), R15
	MOV.W	4(R12), R14
	MOV.W	6(R12), R13
	ADD.W	#8, R12
	BIS.W	R6, R8
	BIS.W	R15, R9
	BIS.W	R14, R10
	BIS.W	R13, R11
	CMP.W	R12, R5 { JNE	.L43
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	BIS.W	R12, R8
	BIS.W	R13, R9
	BIS.W	R8, R9
	MOV.W	#0, R8 { SUB.W	R9, R8
	BIS.W	R8, R9
	CLRC { RRC.W	R9
	CLRC { RRC.W	R9
	CLRC { RRC.W	R9
	CLRC { RRC.W	R9
	CLRC { RRC.W	R9
	CLRC { RRC.W	R9
	CLRC { RRC.W	R9
	CLRC { RRC.W	R9
	CLRC { RRC.W	R9
	CLRC { RRC.W	R9
	CLRC { RRC.W	R9
	CLRC { RRC.W	R9
	CLRC { RRC.W	R9
	CLRC { RRC.W	R9
	CLRC { RRC.W	R9
	MOV.W	R9, 32(R1)
	MOV.W	32(R1), R12
	MOV.W	R12, R13
	RRA.W	R13
	RRA.W	R13
	RRA.W	R13
	RRA.W	R13
	RRA.W	R13
	RRA.W	R13
	RRA.W	R13
	RRA.W	R13
	RRA.W	R13
	RRA.W	R13
	RRA.W	R13
	RRA.W	R13
	RRA.W	R13
	RRA.W	R13
	RRA.W	R13
	MOV.B	#0, R10
	SUB.W	R12, R10
	MOV.W	R10, 30(R1)
	MOV.B	#1, R15
	CMP.W	#0, R12 { JNE	.L44
	MOV.B	#0, R15
.L44:
	MOV.W	#0, R12 { SUB.W	R13, R12
	MOV.B	#1, R14
	CMP.W	#0, R13 { JNE	.L45
	MOV.B	#0, R14
.L45:
	MOV.W	R12, R13
	SUB.W	R15, R13
	MOV.W	R13, 24(R1)
	MOV.B	#1, R13
	CMP.W	24(R1), R12 { JLO	.L46
	MOV.B	#0, R13
.L46:
	BIS.W	R13, R14
	MOV.B	#1, R13
	CMP.W	#0, R12 { JNE	.L47
	MOV.B	#0, R13
.L47:
	MOV.W	R12, R15
	SUB.W	R14, R15
	MOV.W	R15, 26(R1)
	MOV.B	#1, R14
	CMP.W	R15, R12 { JLO	.L48
	MOV.B	#0, R14
.L48:
	BIS.W	R14, R13
	SUB.W	R13, R12
	MOV.W	R12, 28(R1)
	MOV.W	R7, 6(R1)
	MOV.W	#p521_sc_n+8, 2(R1)
	MOV.W	#25609, R8
	MOV.W	#-28360, R9
	MOV.W	#-18658, R10
	MOV.W	#-17553, R11
	MOV.B	#0, R5
	MOV.W	#0, 8(R1)
	MOV.B	#0, R6
	MOV.W	#0, 10(R1)
	MOV.B	#1, R4
	BR	#.L70
.L72:
	MOV.W	2(R1), R7
	MOV.W	@R7, R8
	MOV.W	2(R7), R9
	MOV.W	4(R7), R10
	MOV.W	6(R7), R11
	ADD.W	#8, R7
	MOV.W	R7, 2(R1)
.L70:
	MOV.W	4(R1), R7
	MOV.W	@R7, @R1
	MOV.W	2(R7), 16(R1)
	MOV.W	4(R7), 18(R1)
	MOV.W	6(R7), 20(R1)
	ADD.W	#8, R7
	MOV.W	R7, 4(R1)
	MOV.W	R8, R7 { SUB.W	R5, R7
	MOV.W	R4, R14
	CMP.W	R7, R8 { JLO	.L49
	MOV.B	#0, R14
.L49:
	MOV.W	R9, R12 { SUB.W	8(R1), R12
	MOV.B	#1, R13
	CMP.W	R12, R9 { JLO	.L50
	MOV.B	#0, R13
.L50:
	MOV.W	R12, R15 { SUB.W	R14, R15
	MOV.W	R4, R14
	CMP.W	R15, R12 { JLO	.L51
	MOV.B	#0, R14
.L51:
	BIS.W	R14, R13
	MOV.W	#0, R5 { SUB.W	R6, R5
	MOV.B	#1, R12
	CMP.W	#0, R6 { JNE	.L52
	MOV.B	#0, R12
.L52:
	MOV.W	R5, R14 { SUB.W	R13, R14
	MOV.W	R4, R13
	CMP.W	R14, R5 { JLO	.L53
	MOV.B	#0, R13
.L53:
	BIS.W	R13, R12
	MOV.B	#0, R13
	SUB.W	10(R1), R13
	SUB.W	R12, R13
	MOV.W	R7, R12
	SUB.W	@R1, R12
	MOV.W	R12, 14(R1)
	MOV.W	R4, R6
	CMP.W	R12, R7 { JLO	.L54
	MOV.B	#0, R6
.L54:
	MOV.W	R15, R7 { SUB.W	16(R1), R7
	MOV.B	#1, R12
	CMP.W	R7, R15 { JLO	.L55
	MOV.B	#0, R12
.L55:
	MOV.W	R7, R15
	SUB.W	R6, R15
	MOV.W	R15, 12(R1)
	MOV.W	R4, R15
	CMP.W	12(R1), R7 { JLO	.L56
	MOV.B	#0, R15
.L56:
	BIS.W	R15, R12
	MOV.B	#0, R15
	MOV.W	R14, R7
	SUB.W	R12, R7
	MOV.W	R7, 8(R1)
	MOV.W	R4, R12
	CMP.W	R7, R14 { JLO	.L58
	MOV.B	#0, R12
.L58:
	BIS.W	R12, R15
	SUB.W	R15, R13
	MOV.W	R13, 10(R1)
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	R12, R5
	MOV.W	R13, R6
	MOV.W	R14, R7
	MOV.W	R15, 22(R1)
	MOV.W	@R1, R8
	MOV.W	16(R1), R9
	MOV.W	18(R1), R10
	MOV.W	20(R1), R11
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	R5, R10
	SUB.W	R12, R10
	MOV.W	R10, @R1
	MOV.W	R4, R10
	CMP.W	@R1, R5 { JLO	.L59
	MOV.B	#0, R10
.L59:
	MOV.W	R6, R12 { SUB.W	R13, R12
	MOV.B	#1, R13
	CMP.W	R12, R6 { JLO	.L60
	MOV.B	#0, R13
.L60:
	MOV.W	R12, R6 { SUB.W	R10, R6
	MOV.W	R4, R10
	CMP.W	R6, R12 { JLO	.L61
	MOV.B	#0, R10
.L61:
	BIS.W	R10, R13
	MOV.W	R7, R10 { SUB.W	R14, R10
	MOV.B	#1, R12
	CMP.W	R10, R7 { JLO	.L62
	MOV.B	#0, R12
.L62:
	MOV.W	R10, R7 { SUB.W	R13, R7
	MOV.W	R4, R13
	CMP.W	R7, R10 { JLO	.L63
	MOV.B	#0, R13
.L63:
	BIS.W	R13, R12
	MOV.W	22(R1), R5
	SUB.W	R15, R5
	SUB.W	R12, R5
	MOV.W	14(R1), R8
	MOV.W	12(R1), R9
	MOV.W	8(R1), R10
	MOV.W	10(R1), R11
	MOV.B	#63, R12
	CALL	#__mspabi_srall
	MOV.W	@R1, R8
	ADD.W	R12, R8
	MOV.W	R4, R9
	CMP.W	@R1, R8 { JLO	.L64
	MOV.B	#0, R9
.L64:
	ADD.W	R6, R13
	MOV.B	#1, R10
	CMP.W	R6, R13 { JLO	.L65
	MOV.B	#0, R10
.L65:
	ADD.W	R13, R9
	MOV.W	R4, R12
	CMP.W	R13, R9 { JLO	.L66
	MOV.B	#0, R12
.L66:
	BIS.W	R12, R10
	ADD.W	R7, R14
	MOV.B	#1, R12
	CMP.W	R7, R14 { JLO	.L67
	MOV.B	#0, R12
.L67:
	ADD.W	R14, R10
	MOV.W	R4, R13
	CMP.W	R14, R10 { JLO	.L68
	MOV.B	#0, R13
.L68:
	BIS.W	R13, R12
	ADD.W	R15, R5
	MOV.W	R12, R7
	ADD.W	R5, R7
	MOV.W	R7, R11
	MOV.B	#63, R12
	CALL	#__mspabi_srlll
	MOV.W	R12, R5
	MOV.W	R13, 8(R1)
	MOV.W	R14, R6
	MOV.W	R15, 10(R1)
	MOV.W	R7, R11
	MOV.B	#32, R12
	CALL	#__mspabi_sllll
	BIS.W	14(R1), R12
	BIS.W	12(R1), R13
	AND.W	30(R1), R12
	MOV.W	6(R1), R7
	MOV.W	R12, @R7
	AND.W	24(R1), R13
	MOV.W	R13, 2(R7)
	AND.W	26(R1), R14
	MOV.W	R14, 4(R7)
	AND.W	28(R1), R15
	MOV.W	R15, 6(R7)
	ADD.W	#8, R7
	MOV.W	R7, 6(R1)
	MOV.W	#p521_sc_n+72, R10
	CMP.W	2(R1), R10 { JNE	.L72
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
