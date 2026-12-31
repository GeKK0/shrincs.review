	.file	"addint.c"
.text
	.balign 2
	.global	w
	.type	w, @function
w:
; start of function
; framesize_regs:     12
; framesize_locals:   0
; framesize_outgoing: 0
; framesize:          12
; elim ap -> fp       16
; elim fp -> sp       0
; saved regs: R8 R9 R10
	; start of prologue
	PUSHM.A	#3, R10
	; end of prologue
	MOV.W	@R12, R13
	MOV.W	2(R12), R15
	MOV.W	4(R12), R11
	MOV.W	6(R12), R10
	MOV.W	R13, R9
	ADD.W	#1, R9
	MOV.B	#1, R14
	CMP.W	#-1, R13 { JHS	.L2
	MOV.B	#0, R14
.L2:
	MOV.B	#0, R13
	ADD.W	R15, R14
	MOV.B	#1, R8
	CMP.W	R15, R14 { JLO	.L4
	MOV.B	#0, R8
.L4:
	BIS.W	R8, R13
	MOV.B	#0, R15
	ADD.W	R11, R13
	MOV.B	#1, R8
	CMP.W	R11, R13 { JLO	.L6
	MOV.B	#0, R8
.L6:
	BIS.W	R8, R15
	MOV.W	R9, @R12
	MOV.W	R14, 2(R12)
	MOV.W	R13, 4(R12)
	ADD.W	R10, R15
	MOV.W	R15, 6(R12)
	MOV.B	#0, R12
	; start of epilogue
	POPM.A	#3, r10
	RETA
	.size	w, .-w
	.ident	"GCC: (Mitto Systems Limited - msp430-gcc 9.3.1.11) 9.3.1"
	.mspabi_attribute 4, 2
	.mspabi_attribute 6, 2
	.mspabi_attribute 8, 2
	.gnu_attribute 4, 1
