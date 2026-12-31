	.file	"add.c"
.text
	.balign 2
	.global	w
	.type	w, @function
w:
; start of function
; framesize_regs:     28
; framesize_locals:   0
; framesize_outgoing: 0
; framesize:          28
; elim ap -> fp       32
; elim fp -> sp       0
; saved regs: R4 R5 R6 R7 R8 R9 R10
	; start of prologue
	PUSHM.A	#7, R10
	; end of prologue
	MOVA	R13, R4
	MOVA	R12, R5
	ADDA	#72, R5
.L7:
	MOV.W	@R12, R13
	MOV.W	2(R12), R7
	MOV.W	4(R12), R8
	MOV.W	6(R12), R9
	ADDA	#8, R12
	MOV.W	@R4, R10
	MOV.W	2(R4), R11
	MOV.W	4(R4), R15
	MOV.W	6(R4), R6
	ADDA	#8, R4
	ADD.W	R13, R10
	MOV.B	#1, R14
	CMP.W	R13, R10 { JLO	.L2
	MOV.B	#0, R14
.L2:
	ADD.W	R7, R11
	MOV.B	#1, R13
	CMP.W	R7, R11 { JLO	.L3
	MOV.B	#0, R13
.L3:
	ADD.W	R11, R14
	MOV.B	#1, R7
	CMP.W	R11, R14 { JLO	.L4
	MOV.B	#0, R7
.L4:
	BIS.W	R7, R13
	ADD.W	R8, R15
	MOV.B	#1, R7
	CMP.W	R8, R15 { JLO	.L5
	MOV.B	#0, R7
.L5:
	ADD.W	R15, R13
	MOV.B	#1, R8
	CMP.W	R15, R13 { JLO	.L6
	MOV.B	#0, R8
.L6:
	BIS.W	R8, R7
	ADD.W	R6, R9
	MOV.W	R10, -8(R12)
	MOV.W	R14, -6(R12)
	MOV.W	R13, -4(R12)
	ADD.W	R9, R7
	MOV.W	R7, -2(R12)
	CMPA	R5, R12 { JNE	.L7
	MOV.B	#0, R12
	; start of epilogue
	POPM.A	#7, r10
	RETA
	.size	w, .-w
	.ident	"GCC: (Mitto Systems Limited - msp430-gcc 9.3.1.11) 9.3.1"
	.mspabi_attribute 4, 2
	.mspabi_attribute 6, 2
	.mspabi_attribute 8, 2
	.gnu_attribute 4, 1
