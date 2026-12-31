	.file	"addint.c"
.text
	.balign 2
	.global	w
	.type	w, @function
w:
; start of function
; framesize_regs:     4
; framesize_locals:   0
; framesize_outgoing: 0
; framesize:          4
; elim ap -> fp       6
; elim fp -> sp       0
; saved regs: R9 R10
	; start of prologue
	PUSH	R10
	PUSH	R9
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
	ADD.W	R15, R14
	MOV.B	#1, R13
	CMP.W	R15, R14 { JLO	.L4
	MOV.B	#0, R13
.L4:
	ADD.W	R11, R13
	MOV.B	#1, R15
	CMP.W	R11, R13 { JLO	.L6
	MOV.B	#0, R15
.L6:
	MOV.W	R9, @R12
	MOV.W	R14, 2(R12)
	MOV.W	R13, 4(R12)
	ADD.W	R10, R15
	MOV.W	R15, 6(R12)
	MOV.B	#0, R12
	; start of epilogue
	BR	#__mspabi_func_epilog_2
	.size	w, .-w
	.ident	"GCC: (Mitto Systems Limited - msp430-gcc 9.3.1.11) 9.3.1"
	.mspabi_attribute 4, 1
	.mspabi_attribute 6, 1
	.mspabi_attribute 8, 1
	.gnu_attribute 4, 1
