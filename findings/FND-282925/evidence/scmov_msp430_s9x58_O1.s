	.file	"scmov.c"
.text
	.balign 2
	.global	fsc
	.type	fsc, @function
fsc:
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
	; start of epilogue
	ADD.W	#16, R1
	BR	#__mspabi_func_epilog_7
	.size	fsc, .-fsc
	.balign 2
	.global	gsc
	.type	gsc, @function
gsc:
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
	MOV.W	R12, 12(R1)
	MOV.W	R13, 16(R1)
	MOV.W	R14, 18(R1)
	MOV.W	R14, 20(R1)
	MOV.W	20(R1), R10
	MOV.W	R10, R12
	CALL	#__mspabi_srai_15
	MOV.W	R12, R7
	MOV.W	R10, R8
	ADD.W	#-1, R8
	MOV.B	#1, R14
	CMP.W	#0, R10 { JNE	.L15
	MOV.B	#0, R14
.L15:
	MOV.W	R12, R15
	ADD.W	#-1, R15
	MOV.B	#1, R13
	CMP.W	#0, R12 { JNE	.L16
	MOV.B	#0, R13
.L16:
	ADD.W	R15, R14
	MOV.B	#1, R9
	CMP.W	R15, R14 { JLO	.L17
	MOV.B	#0, R9
.L17:
	BIS.W	R9, R13
	MOV.W	R12, R9
	ADD.W	#-1, R9
	MOV.B	#1, R15
	CMP.W	R7, R9 { JLO	.L18
	MOV.B	#0, R15
.L18:
	ADD.W	R9, R13
	MOV.B	#1, R7
	CMP.W	R9, R13 { JLO	.L19
	MOV.B	#0, R7
.L19:
	BIS.W	R7, R15
	MOV.W	R8, 4(R1)
	MOV.W	R14, 6(R1)
	MOV.W	R13, 2(R1)
	MOV.W	R12, R13
	ADD.W	#-1, R13
	ADD.W	R13, R15
	MOV.W	R15, 8(R1)
	MOV.B	#0, R13
	MOV.B	#0, R15
	MOV.W	R13, R11 { SUB.W	R10, R11
	MOV.B	#1, R9
	CMP.W	R10, R13 { JNE	.L20
	MOV.B	#0, R9
.L20:
	MOV.W	R13, R10 { SUB.W	R12, R10
	MOV.B	#1, R14
	CMP.W	R10, R13 { JLO	.L21
	MOV.B	#0, R14
.L21:
	MOV.W	R10, R4 { SUB.W	R9, R4
	MOV.B	#1, R13
	CMP.W	R4, R10 { JLO	.L22
	MOV.B	#0, R13
.L22:
	BIS.W	R13, R14
	MOV.W	R15, R10 { SUB.W	R12, R10
	MOV.B	#1, R13
	CMP.W	R10, R15 { JLO	.L23
	MOV.B	#0, R13
.L23:
	MOV.W	R10, R15 { SUB.W	R14, R15
	MOV.B	#1, R14
	CMP.W	R15, R10 { JLO	.L24
	MOV.B	#0, R14
.L24:
	BIS.W	R14, R13
	MOV.W	#0, R14 { SUB.W	R12, R14
	MOV.W	R15, 10(R1)
	SUB.W	R13, R14
	MOV.W	R14, 14(R1)
	MOV.W	16(R1), R13
	MOV.W	12(R1), R12
	ADD.W	#72, R12
	MOV.W	R12, @R1
	MOV.W	12(R1), R12
.L25:
	MOV.W	@R12, R5
	MOV.W	2(R12), R7
	MOV.W	4(R12), R9
	MOV.W	6(R12), R15
	ADD.W	#8, R12
	MOV.W	@R13, R6
	MOV.W	2(R13), R8
	MOV.W	4(R13), R10
	MOV.W	6(R13), R14
	ADD.W	#8, R13
	AND.W	4(R1), R5
	AND.W	6(R1), R7
	AND.W	2(R1), R9
	AND.W	8(R1), R15
	AND.W	R11, R6
	AND.W	R4, R8
	AND.W	10(R1), R10
	AND.W	14(R1), R14
	BIS.W	R6, R5
	MOV.W	R5, -8(R12)
	BIS.W	R8, R7
	MOV.W	R7, -6(R12)
	BIS.W	R10, R9
	MOV.W	R9, -4(R12)
	BIS.W	R14, R15
	MOV.W	R15, -2(R12)
	CMP.W	@R1, R12 { JNE	.L25
	MOV.W	18(R1), 22(R1)
	MOV.W	22(R1), R10
	MOV.W	R10, R12
	CALL	#__mspabi_srai_15
	MOV.W	R12, R8
	MOV.W	R10, R7
	ADD.W	#-1, R7
	MOV.B	#1, R14
	CMP.W	#0, R10 { JNE	.L26
	MOV.B	#0, R14
.L26:
	MOV.W	R12, R15
	ADD.W	#-1, R15
	MOV.B	#1, R13
	CMP.W	#0, R12 { JNE	.L27
	MOV.B	#0, R13
.L27:
	ADD.W	R15, R14
	MOV.B	#1, R9
	CMP.W	R15, R14 { JLO	.L28
	MOV.B	#0, R9
.L28:
	BIS.W	R9, R13
	MOV.W	R12, R9
	ADD.W	#-1, R9
	MOV.B	#1, R15
	CMP.W	R8, R9 { JLO	.L29
	MOV.B	#0, R15
.L29:
	ADD.W	R9, R13
	MOV.B	#1, R8
	CMP.W	R9, R13 { JLO	.L30
	MOV.B	#0, R8
.L30:
	BIS.W	R8, R15
	MOV.W	R7, @R1
	MOV.W	R14, 4(R1)
	MOV.W	R13, 6(R1)
	MOV.W	R12, R13
	ADD.W	#-1, R13
	ADD.W	R13, R15
	MOV.W	R15, 2(R1)
	MOV.B	#0, R13
	MOV.B	#0, R15
	MOV.W	R13, R4 { SUB.W	R10, R4
	MOV.B	#1, R9
	CMP.W	R10, R13 { JNE	.L31
	MOV.B	#0, R9
.L31:
	MOV.W	R13, R10 { SUB.W	R12, R10
	MOV.B	#1, R14
	CMP.W	R10, R13 { JLO	.L32
	MOV.B	#0, R14
.L32:
	MOV.W	R10, R5 { SUB.W	R9, R5
	MOV.B	#1, R13
	CMP.W	R5, R10 { JLO	.L33
	MOV.B	#0, R13
.L33:
	BIS.W	R13, R14
	MOV.W	R15, R10 { SUB.W	R12, R10
	MOV.B	#1, R13
	CMP.W	R10, R15 { JLO	.L34
	MOV.B	#0, R13
.L34:
	MOV.W	R10, R15 { SUB.W	R14, R15
	MOV.B	#1, R14
	CMP.W	R15, R10 { JLO	.L35
	MOV.B	#0, R14
.L35:
	BIS.W	R14, R13
	MOV.W	#0, R14 { SUB.W	R12, R14
	MOV.W	R15, 8(R1)
	SUB.W	R13, R14
	MOV.W	R14, 10(R1)
	MOV.W	12(R1), R12
	ADD.W	#72, R12
	MOV.W	16(R1), R13
	ADD.W	#72, R13
	MOV.W	12(R1), R14
	ADD.W	#144, R14
	MOV.W	R14, 12(R1)
.L36:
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
	AND.W	@R1, R11
	AND.W	4(R1), R7
	AND.W	6(R1), R9
	AND.W	2(R1), R15
	AND.W	R4, R6
	AND.W	R5, R8
	AND.W	8(R1), R10
	AND.W	10(R1), R14
	BIS.W	R6, R11
	MOV.W	R11, -8(R12)
	BIS.W	R8, R7
	MOV.W	R7, -6(R12)
	BIS.W	R10, R9
	MOV.W	R9, -4(R12)
	BIS.W	R14, R15
	MOV.W	R15, -2(R12)
	CMP.W	12(R1), R12 { JNE	.L36
	; start of epilogue
	ADD.W	#24, R1
	BR	#__mspabi_func_epilog_7
	.size	gsc, .-gsc
	.ident	"GCC: (Mitto Systems Limited - msp430-gcc 9.3.1.11) 9.3.1"
	.mspabi_attribute 4, 1
	.mspabi_attribute 6, 1
	.mspabi_attribute 8, 1
	.gnu_attribute 4, 1
