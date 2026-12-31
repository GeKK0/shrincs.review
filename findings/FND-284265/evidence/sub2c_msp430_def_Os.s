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
	MOV.W	R13, R15
	MOV.W	R14, R6
	MOV.W	R12, R7
	MOV.W	R13, R5
	ADD.W	#80, R5
.L2:
	MOV.W	@R15+, R8
	MOV.W	@R15+, R9
	ADD	#-6, R8 ; cy
	ADDC	#3071, R9
	MOV.W	R8, @R1
	MOV.W	R9, 2(R1)
	MOV.W	@R6+, R8
	MOV.W	@R6+, R9
	RLA.W	R8 { RLC.W	R9
	MOV.W	R8, 4(R1)
	MOV.W	R9, 6(R1)
	MOV.W	@R1, R8
	MOV.W	2(R1), R9
	SUB	4(R1), R8 { SUBC	6(R1), R9
	MOV.W	R8, @R7
	MOV.W	R9, 2(R7)
	ADD.W	#4, R7
	CMP.W	R5, R15 { JNE	.L2
	MOV.W	80(R13), R10
	ADD	#-6, R10 ; cy
	MOV.W	82(R13), R11
	ADDC	#191, R11
	MOV.W	82(R14), R15
	MOV.W	80(R14), R14
	RLA.W	R14 { RLC.W	R15
	MOV.W	R10, R8
	MOV.W	R11, R9
	SUB	R14, R8 { SUBC	R15, R9
	MOV.W	R8, 80(R12)
	MOV.W	R9, 82(R12)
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
