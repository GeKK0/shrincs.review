	.file	"add.c"
.text
	.balign 2
	.global	w
	.type	w, @function
w:
; start of function
; framesize_regs:     14
; framesize_locals:   2
; framesize_outgoing: 0
; framesize:          16
; elim ap -> fp       16
; elim fp -> sp       2
; saved regs: R4 R5 R6 R7 R8 R9 R10
	; start of prologue
	PUSH	R10
	PUSH	R9
	PUSH	R8
	PUSH	R7
	PUSH	R6
	PUSH	R5
	PUSH	R4
	SUB.W	#2, R1
	; end of prologue
	MOV.W	R12, R14
	ADD.W	#72, R12
	MOV.W	R12, @R1
	MOV.B	#1, R7
	BR	#.L7
.L6:
	BIS.W	R5, R10
	ADD.W	R4, R6
	MOV.W	R8, -8(R14)
	MOV.W	R9, -6(R14)
	MOV.W	R12, -4(R14)
	ADD.W	R6, R10
	MOV.W	R10, -2(R14)
	CMP.W	@R1, R14 { JEQ	.L9
.L7:
	MOV.W	@R14, R12
	MOV.W	2(R14), R11
	MOV.W	4(R14), R5
	MOV.W	6(R14), R6
	ADD.W	#8, R14
	MOV.W	@R13, R8
	MOV.W	2(R13), R10
	MOV.W	4(R13), R15
	MOV.W	6(R13), R4
	ADD.W	#8, R13
	ADD.W	R12, R8
	MOV.W	R7, R9
	CMP.W	R12, R8 { JLO	.L2
	MOV.B	#0, R9
.L2:
	ADD.W	R11, R10
	MOV.B	#1, R12
	CMP.W	R11, R10 { JLO	.L3
	MOV.B	#0, R12
.L3:
	ADD.W	R10, R9
	MOV.W	R7, R11
	CMP.W	R10, R9 { JLO	.L4
	MOV.B	#0, R11
.L4:
	BIS.W	R11, R12
	ADD.W	R5, R15
	MOV.B	#1, R10
	CMP.W	R5, R15 { JLO	.L5
	MOV.B	#0, R10
.L5:
	ADD.W	R15, R12
	MOV.W	R7, R5
	CMP.W	R15, R12 { JLO	.L6
	MOV.B	#0, R5
	BR	#.L6
.L9:
	MOV.B	#0, R12
	; start of epilogue
	ADD.W	#2, R1
	BR	#__mspabi_func_epilog_7
	.size	w, .-w
	.ident	"GCC: (Mitto Systems Limited - msp430-gcc 9.3.1.11) 9.3.1"
	.mspabi_attribute 4, 1
	.mspabi_attribute 6, 1
	.mspabi_attribute 8, 1
	.gnu_attribute 4, 1
