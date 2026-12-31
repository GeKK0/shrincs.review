	.file	"sub2c.c"
.text
	.balign 2
	.global	w
	.type	w, @function
w:
; start of function
; framesize_regs:     14
; framesize_locals:   6
; framesize_outgoing: 0
; framesize:          20
; elim ap -> fp       16
; elim fp -> sp       6
; saved regs: R4 R5 R6 R7 R8 R9 R10
	; start of prologue
	PUSH	R10
	PUSH	R9
	PUSH	R8
	PUSH	R7
	PUSH	R6
	PUSH	R5
	PUSH	R4
	SUB.W	#6, R1
	; end of prologue
	MOV.W	R12, @R1
	MOV.W	R13, R4
	MOV.W	R13, R11
	MOV.W	R14, R10
	MOV.W	R12, R15
	MOV.W	R13, R5
	ADD.W	#80, R5
.L2:
	MOV.W	@R10+, R12
	MOV.W	@R10+, R13
	MOV.W	@R11+, R6
	MOV.W	@R11+, R7
	ADD	#-6, R6 ; cy
	ADDC	#3071, R7
	MOV.W	R12, R8
	ADD	R12, R8 ; cy
	MOV.W	R13, R9
	ADDC	R13, R9
	MOV.W	R6, R12
	MOV.W	R7, R13
	SUB	R8, R12 { SUBC	R9, R13
	MOV.W	R12, @R15
	MOV.W	R13, 2(R15)
	ADD.W	#4, R15
	CMP.W	R5, R11 { JNE	.L2
	MOV.W	80(R4), R13
	ADD	#-6, R13 ; cy
	MOV.W	R13, 2(R1)
	MOV.W	82(R4), R15
	ADDC	#191, R15
	MOV.W	R15, 4(R1)
	MOV.W	80(R14), R12
	MOV.W	82(R14), R13
	RLA.W	R12 { RLC.W	R13
	MOV.W	2(R1), R14
	MOV.W	4(R1), R15
	SUB	R12, R14 { SUBC	R13, R15
	MOV.W	@R1, R10
	MOV.W	R14, 80(R10)
	MOV.W	R15, 82(R10)
	MOV.B	#0, R12
	; start of epilogue
	ADD.W	#6, R1
	BR	#__mspabi_func_epilog_7
	.size	w, .-w
	.ident	"GCC: (Mitto Systems Limited - msp430-gcc 9.3.1.11) 9.3.1"
	.mspabi_attribute 4, 1
	.mspabi_attribute 6, 1
	.mspabi_attribute 8, 1
	.gnu_attribute 4, 1
