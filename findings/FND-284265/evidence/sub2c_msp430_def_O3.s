	.file	"sub2c.c"
.text
	.balign 2
	.global	w
	.type	w, @function
w:
; start of function
; framesize_regs:     12
; framesize_locals:   8
; framesize_outgoing: 0
; framesize:          20
; elim ap -> fp       14
; elim fp -> sp       8
; saved regs: R5 R6 R7 R8 R9 R10
	; start of prologue
	PUSH	R10
	PUSH	R9
	PUSH	R8
	PUSH	R7
	PUSH	R6
	PUSH	R5
	SUB.W	#8, R1
	; end of prologue
	MOV.W	R13, R11
	MOV.W	R14, R10
	MOV.W	R12, R15
	MOV.W	R13, R5
	ADD.W	#80, R5
	MOV.W	R12, 2(R1)
	MOV.W	R13, @R1
.L2:
	MOV.W	@R11+, R6
	MOV.W	@R11+, R7
	ADD	#-6, R6 ; cy
	ADDC	#3071, R7
	MOV.W	@R10+, R8
	MOV.W	@R10+, R9
	RLA.W	R8 { RLC.W	R9
	MOV.W	R6, R12
	MOV.W	R7, R13
	SUB	R8, R12 { SUBC	R9, R13
	MOV.W	R12, @R15
	MOV.W	R13, 2(R15)
	ADD.W	#4, R15
	CMP.W	R5, R11 { JNE	.L2
	MOV.W	2(R1), R12
	MOV.W	@R1, R13
	MOV.W	80(R13), R15
	ADD	#-6, R15 ; cy
	MOV.W	R15, 4(R1)
	MOV.W	82(R13), R13
	ADDC	#191, R13
	MOV.W	R13, 6(R1)
	MOV.W	82(R14), R15
	MOV.W	80(R14), R14
	RLA.W	R14 { RLC.W	R15
	MOV.W	4(R1), R10
	MOV.W	6(R1), R11
	SUB	R14, R10 { SUBC	R15, R11
	MOV.W	R10, 80(R12)
	MOV.W	R11, 82(R12)
	MOV.B	#0, R12
	; start of epilogue
	ADD.W	#8, R1
	BR	#__mspabi_func_epilog_6
	.size	w, .-w
	.ident	"GCC: (Mitto Systems Limited - msp430-gcc 9.3.1.11) 9.3.1"
	.mspabi_attribute 4, 1
	.mspabi_attribute 6, 1
	.mspabi_attribute 8, 1
	.gnu_attribute 4, 1
