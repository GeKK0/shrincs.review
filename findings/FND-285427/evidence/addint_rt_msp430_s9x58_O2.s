	.file	"addint_rt.c"
.text
	.balign 2
	.global	w
	.type	w, @function
w:
; start of function
; framesize_regs:     8
; framesize_locals:   2
; framesize_outgoing: 0
; framesize:          10
; elim ap -> fp       10
; elim fp -> sp       2
; saved regs: R7 R8 R9 R10
	; start of prologue
	PUSH	R10
	PUSH	R9
	PUSH	R8
	PUSH	R7
	SUB.W	#2, R1
	; end of prologue
	MOV.W	R13, @R1
	MOV.W	@R1, R14
	MOV.W	R14, R9
	RRA.W	R9
	RRA.W	R9
	RRA.W	R9
	RRA.W	R9
	RRA.W	R9
	RRA.W	R9
	RRA.W	R9
	RRA.W	R9
	RRA.W	R9
	RRA.W	R9
	RRA.W	R9
	RRA.W	R9
	RRA.W	R9
	RRA.W	R9
	RRA.W	R9
	MOV.W	@R12, R13
	MOV.W	2(R12), R11
	MOV.W	4(R12), R7
	MOV.W	6(R12), R10
	ADD.W	R13, R14
	MOV.B	#1, R15
	CMP.W	R13, R14 { JLO	.L2
	MOV.B	#0, R15
.L2:
	MOV.W	R11, R8
	ADD.W	R9, R8
	MOV.B	#1, R13
	CMP.W	R11, R8 { JLO	.L3
	MOV.B	#0, R13
.L3:
	ADD.W	R8, R15
	MOV.B	#1, R11
	CMP.W	R8, R15 { JLO	.L4
	MOV.B	#0, R11
.L4:
	BIS.W	R11, R13
	MOV.W	R7, R8
	ADD.W	R9, R8
	MOV.B	#1, R11
	CMP.W	R7, R8 { JLO	.L5
	MOV.B	#0, R11
.L5:
	ADD.W	R8, R13
	MOV.B	#1, R7
	CMP.W	R8, R13 { JLO	.L6
	MOV.B	#0, R7
.L6:
	BIS.W	R7, R11
	ADD.W	R9, R10
	MOV.W	R14, @R12
	MOV.W	R15, 2(R12)
	MOV.W	R13, 4(R12)
	ADD.W	R10, R11
	MOV.W	R11, 6(R12)
	MOV.B	#0, R12
	; start of epilogue
	ADD.W	#2, R1
	BR	#__mspabi_func_epilog_4
	.size	w, .-w
	.ident	"GCC: (Mitto Systems Limited - msp430-gcc 9.3.1.11) 9.3.1"
	.mspabi_attribute 4, 1
	.mspabi_attribute 6, 1
	.mspabi_attribute 8, 1
	.gnu_attribute 4, 1
