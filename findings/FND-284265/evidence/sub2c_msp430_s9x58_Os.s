	.file	"sub2c.c"
.text
	.balign 2
	.global	w
	.type	w, @function
w:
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
	MOV.W	R12, @R1
	MOV.W	R13, R12
	MOV.W	R14, R10
	MOV.W	@R1, R11
	MOV.W	R13, R7
	ADD.W	#64, R7
	MOV.W	R7, 12(R1)
.L17:
	MOV.W	@R12, R15
	MOV.W	2(R12), R5
	MOV.W	4(R12), R8
	MOV.W	6(R12), 2(R1)
	ADD.W	#8, R12
	MOV.W	@R10, R9
	MOV.W	2(R10), 8(R1)
	MOV.W	4(R10), R4
	MOV.W	6(R10), 14(R1)
	ADD.W	#8, R10
	MOV.W	R15, R7
	ADD.W	#-6, R7
	MOV.W	R7, 10(R1)
	MOV.B	#1, R6
	MOV.B	#5, R7
	CMP.W	R15, R7 { JLO	.L2
	MOV.B	#0, R6
.L2:
	MOV.W	R5, R7
	ADD.W	#-1, R7
	MOV.B	#1, R15
	CMP.W	#0, R5 { JNE	.L3
	MOV.B	#0, R15
.L3:
	ADD.W	R7, R6
	MOV.W	R6, 4(R1)
	MOV.B	#1, R6
	CMP.W	R7, 4(R1) { JLO	.L4
	MOV.B	#0, R6
.L4:
	BIS.W	R6, R15
	MOV.W	R8, R6
	ADD.W	#-1, R6
	MOV.B	#1, R7
	CMP.W	#0, R8 { JNE	.L5
	MOV.B	#0, R7
.L5:
	ADD.W	R6, R15
	MOV.W	R15, 6(R1)
	MOV.B	#1, R15
	CMP.W	R6, 6(R1) { JLO	.L6
	MOV.B	#0, R15
.L6:
	BIS.W	R15, R7
	MOV.W	2(R1), R8
	ADD.W	#6143, R8
	ADD.W	R7, R8
	MOV.W	R8, 2(R1)
	MOV.W	R9, R7
	RLA.W	R7
	MOV.B	#1, R6
	CMP.W	R9, R7 { JLO	.L7
	MOV.B	#0, R6
.L7:
	MOV.W	8(R1), R8
	RLA.W	R8
	MOV.B	#1, R15
	CMP.W	8(R1), R8 { JLO	.L8
	MOV.B	#0, R15
.L8:
	MOV.W	R6, R9
	ADD.W	R8, R9
	MOV.B	#1, R6
	CMP.W	R8, R9 { JLO	.L9
	MOV.B	#0, R6
.L9:
	BIS.W	R6, R15
	MOV.W	R4, R8
	RLA.W	R8
	MOV.B	#1, R6
	CMP.W	R4, R8 { JLO	.L10
	MOV.B	#0, R6
.L10:
	ADD.W	R8, R15
	MOV.B	#1, R5
	CMP.W	R8, R15 { JLO	.L11
	MOV.B	#0, R5
.L11:
	BIS.W	R5, R6
	MOV.W	14(R1), R8
	RLA.W	R8
	ADD.W	R6, R8
	MOV.W	10(R1), R5
	SUB.W	R7, R5
	MOV.B	#1, R4
	CMP.W	R5, 10(R1) { JLO	.L12
	MOV.B	#0, R4
.L12:
	MOV.W	4(R1), R7
	SUB.W	R9, R7
	MOV.B	#1, R9
	CMP.W	R7, 4(R1) { JLO	.L13
	MOV.B	#0, R9
.L13:
	MOV.W	R7, R6 { SUB.W	R4, R6
	MOV.B	#1, R4
	CMP.W	R6, R7 { JLO	.L14
	MOV.B	#0, R4
.L14:
	BIS.W	R4, R9
	MOV.W	6(R1), R7
	SUB.W	R15, R7
	MOV.B	#1, R15
	CMP.W	R7, 6(R1) { JLO	.L15
	MOV.B	#0, R15
.L15:
	MOV.W	R7, R4 { SUB.W	R9, R4
	MOV.B	#1, R9
	CMP.W	R4, R7 { JLO	.L16
	MOV.B	#0, R9
.L16:
	BIS.W	R9, R15
	MOV.W	2(R1), R9
	SUB.W	R8, R9
	MOV.W	R5, @R11
	MOV.W	R6, 2(R11)
	MOV.W	R4, 4(R11)
	SUB.W	R15, R9
	MOV.W	R9, 6(R11)
	ADD.W	#8, R11
	CMP.W	12(R1), R12 { JNE	.L17
	MOV.W	64(R13), R12
	MOV.W	66(R13), R10
	MOV.W	68(R13), R9
	MOV.W	70(R13), R13
	MOV.W	R12, R6
	ADD.W	#-6, R6
	MOV.B	#1, R15
	MOV.B	#5, R7
	CMP.W	R12, R7 { JLO	.L18
	MOV.B	#0, R15
.L18:
	MOV.W	R10, R8
	ADD.W	#-1, R8
	MOV.B	#1, R12
	CMP.W	#0, R10 { JNE	.L19
	MOV.B	#0, R12
.L19:
	ADD.W	R8, R15
	MOV.B	#1, R10
	CMP.W	R8, R15 { JLO	.L20
	MOV.B	#0, R10
.L20:
	BIS.W	R10, R12
	MOV.W	R9, R8
	ADD.W	#-1, R8
	MOV.B	#1, R10
	CMP.W	#0, R9 { JNE	.L21
	MOV.B	#0, R10
.L21:
	ADD.W	R8, R12
	MOV.B	#1, R9
	CMP.W	R8, R12 { JLO	.L22
	MOV.B	#0, R9
.L22:
	BIS.W	R9, R10
	ADD.W	#3071, R13
	ADD.W	R10, R13
	MOV.W	64(R14), R8
	MOV.W	66(R14), R7
	MOV.W	68(R14), R4
	MOV.W	70(R14), R10
	MOV.W	R8, R5
	RLA.W	R5
	MOV.B	#1, R9
	CMP.W	R8, R5 { JLO	.L23
	MOV.B	#0, R9
.L23:
	MOV.W	R7, R8
	RLA.W	R8
	MOV.B	#1, R14
	CMP.W	R7, R8 { JLO	.L24
	MOV.B	#0, R14
.L24:
	ADD.W	R8, R9
	MOV.B	#1, R7
	CMP.W	R8, R9 { JLO	.L25
	MOV.B	#0, R7
.L25:
	BIS.W	R7, R14
	MOV.W	R4, R7
	RLA.W	R7
	MOV.B	#1, R8
	CMP.W	R4, R7 { JLO	.L26
	MOV.B	#0, R8
.L26:
	ADD.W	R7, R14
	MOV.B	#1, R4
	CMP.W	R7, R14 { JLO	.L27
	MOV.B	#0, R4
.L27:
	BIS.W	R4, R8
	RLA.W	R10
	ADD.W	R8, R10
	MOV.W	R6, R8 { SUB.W	R5, R8
	MOV.B	#1, R5
	CMP.W	R8, R6 { JLO	.L28
	MOV.B	#0, R5
.L28:
	MOV.W	R15, R6 { SUB.W	R9, R6
	MOV.B	#1, R9
	CMP.W	R6, R15 { JLO	.L29
	MOV.B	#0, R9
.L29:
	MOV.W	R6, R7 { SUB.W	R5, R7
	MOV.B	#1, R15
	CMP.W	R7, R6 { JLO	.L30
	MOV.B	#0, R15
.L30:
	BIS.W	R15, R9
	MOV.W	R12, R15 { SUB.W	R14, R15
	MOV.B	#1, R14
	CMP.W	R15, R12 { JLO	.L31
	MOV.B	#0, R14
.L31:
	MOV.W	R15, R12 { SUB.W	R9, R12
	MOV.B	#1, R9
	CMP.W	R12, R15 { JLO	.L32
	MOV.B	#0, R9
.L32:
	BIS.W	R9, R14
	SUB.W	R10, R13
	MOV.W	@R1, R15
	MOV.W	R8, 64(R15)
	MOV.W	R7, 66(R15)
	MOV.W	R12, 68(R15)
	SUB.W	R14, R13
	MOV.W	R13, 70(R15)
	MOV.B	#0, R12
	; start of epilogue
	ADD.W	#16, R1
	BR	#__mspabi_func_epilog_7
	.size	w, .-w
	.ident	"GCC: (Mitto Systems Limited - msp430-gcc 9.3.1.11) 9.3.1"
	.mspabi_attribute 4, 1
	.mspabi_attribute 6, 1
	.mspabi_attribute 8, 1
	.gnu_attribute 4, 1
