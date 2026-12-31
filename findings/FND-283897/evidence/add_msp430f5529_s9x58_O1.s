	.file	"add.c"
.text
	.balign 2
	.global	w
	.type	w, @function
w:
; start of function
; framesize_regs:     28
; framesize_locals:   4
; framesize_outgoing: 0
; framesize:          32
; elim ap -> fp       32
; elim fp -> sp       4
; saved regs: R4 R5 R6 R7 R8 R9 R10
	; start of prologue
	PUSHM.A	#7, R10
	SUBA	#4, R1
	; end of prologue
	MOVA	R12, R14
	MOVA	R13, R4
	ADDA	#72, R12
	MOVA	R12, @R1
	MOV.B	#1, R8
	BRA	#.L7
.L6:
	BIS.W	R5, R13
	ADD.W	R6, R7
	MOV.W	R9, -8(R14)
	MOV.W	R10, -6(R14)
	MOV.W	R12, -4(R14)
	ADD.W	R7, R13
	MOV.W	R13, -2(R14)
	CMPX.A	@R1, R14 { JEQ	.L9
.L7:
	MOV.W	@R14, R12
	MOV.W	2(R14), R11
	MOV.W	4(R14), R5
	MOV.W	6(R14), R7
	ADDA	#8, R14
	MOV.W	@R4, R9
	MOV.W	2(R4), R13
	MOV.W	4(R4), R15
	MOV.W	6(R4), R6
	ADDA	#8, R4
	ADD.W	R12, R9
	MOV.W	R8, R10
	CMP.W	R12, R9 { JLO	.L2
	MOV.B	#0, R10
.L2:
	ADD.W	R11, R13
	MOV.B	#1, R12
	CMP.W	R11, R13 { JLO	.L3
	MOV.B	#0, R12
.L3:
	ADD.W	R13, R10
	MOV.W	R8, R11
	CMP.W	R13, R10 { JLO	.L4
	MOV.B	#0, R11
.L4:
	BIS.W	R11, R12
	ADD.W	R5, R15
	MOV.B	#1, R13
	CMP.W	R5, R15 { JLO	.L5
	MOV.B	#0, R13
.L5:
	ADD.W	R15, R12
	MOV.W	R8, R5
	CMP.W	R15, R12 { JLO	.L6
	MOV.B	#0, R5
	BRA	#.L6
.L9:
	MOV.B	#0, R12
	; start of epilogue
	ADDA	#4, R1
	POPM.A	#7, r10
	RETA
	.size	w, .-w
	.ident	"GCC: (Mitto Systems Limited - msp430-gcc 9.3.1.11) 9.3.1"
	.mspabi_attribute 4, 2
	.mspabi_attribute 6, 2
	.mspabi_attribute 8, 2
	.gnu_attribute 4, 1
