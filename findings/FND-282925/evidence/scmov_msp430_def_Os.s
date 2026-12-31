	.file	"scmov.c"
.text
	.balign 2
	.type	p521_fe_storage_cmov, @function
p521_fe_storage_cmov:
; start of function
; framesize_regs:     12
; framesize_locals:   2
; framesize_outgoing: 0
; framesize:          14
; elim ap -> fp       14
; elim fp -> sp       2
; saved regs: R5 R6 R7 R8 R9 R10
	; start of prologue
	PUSH	R10
	PUSH	R9
	PUSH	R8
	PUSH	R7
	PUSH	R6
	PUSH	R5
	SUB.W	#2, R1
	; end of prologue
	MOV.W	R14, @R1
	MOV.W	@R1, R14
	BIT.W	#0x8000, R14 { SUBC.W	R15, R15 { INV.W	R15, R15
	MOV.W	R14, R7
	ADD	#-1, R7 ; cy
	MOV.W	R15, R8
	ADDC	#-1, R8
	MOV.B	#0, R10
	MOV.B	#0, R11
	SUB	R14, R10 { SUBC	R15, R11
	MOV.W	R12, R5
	ADD.W	#68, R5
.L2:
	MOV.W	@R12, R6
	MOV.W	2(R12), R15
	ADD.W	#4, R12
	MOV.W	@R13, R9
	MOV.W	2(R13), R14
	ADD.W	#4, R13
	AND.W	R7, R6
	AND.W	R8, R15
	AND.W	R10, R9
	AND.W	R11, R14
	BIS.W	R9, R6
	MOV.W	R6, -4(R12)
	BIS.W	R14, R15
	MOV.W	R15, -2(R12)
	CMP.W	R5, R12 { JNE	.L2
	; start of epilogue
	ADD.W	#2, R1
	BR	#__mspabi_func_epilog_6
	.size	p521_fe_storage_cmov, .-p521_fe_storage_cmov
	.balign 2
	.global	fsc
	.type	fsc, @function
fsc:
; start of function
; framesize_regs:     0
; framesize_locals:   0
; framesize_outgoing: 0
; framesize:          0
; elim ap -> fp       2
; elim fp -> sp       0
; saved regs:(none)
	; start of prologue
	; end of prologue
	CALL	#p521_fe_storage_cmov
	; start of epilogue
	RET
	.size	fsc, .-fsc
	.balign 2
	.global	gsc
	.type	gsc, @function
gsc:
; start of function
; framesize_regs:     8
; framesize_locals:   0
; framesize_outgoing: 0
; framesize:          8
; elim ap -> fp       10
; elim fp -> sp       0
; saved regs: R7 R8 R9 R10
	; start of prologue
	PUSH	R10
	PUSH	R9
	PUSH	R8
	PUSH	R7
	; end of prologue
	MOV.W	R12, R10
	MOV.W	R13, R9
	MOV.W	R14, R8
	MOV.W	#p521_fe_storage_cmov, R7
	CALL	R7
	MOV.W	R8, R14
	MOV.W	R9, R13
	ADD.W	#68, R13
	MOV.W	R10, R12
	ADD.W	#68, R12
	CALL	R7
	; start of epilogue
	BR	#__mspabi_func_epilog_4
	.size	gsc, .-gsc
	.ident	"GCC: (Mitto Systems Limited - msp430-gcc 9.3.1.11) 9.3.1"
	.mspabi_attribute 4, 1
	.mspabi_attribute 6, 1
	.mspabi_attribute 8, 1
	.gnu_attribute 4, 1
