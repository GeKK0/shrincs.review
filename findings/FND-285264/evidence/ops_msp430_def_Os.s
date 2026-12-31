	.file	"ops.c"
.text
	.balign 2
	.global	wadd
	.type	wadd, @function
wadd:
; start of function
; framesize_regs:     6
; framesize_locals:   0
; framesize_outgoing: 0
; framesize:          6
; elim ap -> fp       8
; elim fp -> sp       0
; saved regs: R8 R9 R10
	; start of prologue
	PUSH	R10
	PUSH	R9
	PUSH	R8
	; end of prologue
	MOV.W	R12, R14
	ADD.W	#84, R14
.L2:
	MOV.W	@R12+, R10
	MOV.W	@R12+, R11
	MOV.W	R10, R8
	MOV.W	R11, R9
	ADD	@R13+, R8 ; cy
	ADDC	@R13+, R9
	MOV.W	R8, -4(R12)
	MOV.W	R9, -2(R12)
	CMP.W	R14, R12 { JNE	.L2
	MOV.B	#0, R12
	; start of epilogue
	BR	#__mspabi_func_epilog_3
	.size	wadd, .-wadd
	.balign 2
	.global	wneg
	.type	wneg, @function
wneg:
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
	MOV.W	R12, 4(R1)
	MOV.W	R13, R10
	MOV.W	R14, R8
	ADD.W	#1, R8
	RLA.W	R8
	BIT.W	#0x8000, R8 { SUBC.W	R9, R9 { INV.W	R9, R9
	MOV.W	R8, R12
	MOV.W	R9, R13
	MOV.B	#12, R14
	CALL	#__mspabi_slll
	MOV.W	R12, R6
	MOV.W	R13, R7
	SUB	R8, R6 { SUBC	R9, R7
	MOV.W	R6, R12
	MOV.W	R7, R13
	MOV.B	#12, R14
	CALL	#__mspabi_slll
	ADD	R6, R12 ; cy
	ADDC	R7, R13
	ADD	R12, R12 ; cy
	ADDC	R13, R13
	ADD	R8, R12 ; cy
	MOV.W	R12, @R1
	ADDC	R9, R13
	MOV.W	R13, 2(R1)
	MOV.W	R10, R12
	MOV.W	4(R1), R13
	MOV.W	R10, R14
	ADD.W	#80, R14
.L5:
	MOV.W	@R1, R6
	MOV.W	2(R1), R7
	SUB	@R12+, R6 { SUBC	@R12+, R7
	MOV.W	R6, @R13
	MOV.W	R7, 2(R13)
	ADD.W	#4, R13
	CMP.W	R14, R12 { JNE	.L5
	MOV.W	R8, R12
	MOV.W	R9, R13
	MOV.B	#10, R14
	CALL	#__mspabi_slll
	MOV.W	R12, R6
	MOV.W	R13, R7
	SUB	R8, R6 { SUBC	R9, R7
	MOV.W	R6, R12
	MOV.W	R7, R13
	MOV.B	#10, R14
	CALL	#__mspabi_slll
	ADD	R6, R12 ; cy
	ADDC	R7, R13
	ADD	R12, R12 ; cy
	ADDC	R13, R13
	MOV.W	R12, R4
	ADD	R8, R4 ; cy
	MOV.W	R13, R5
	ADDC	R9, R5
	MOV.W	R4, R12
	MOV.W	R5, R13
	SUB	80(R10), R12 { SUBC	82(R10), R13
	MOV.W	4(R1), R6
	MOV.W	R12, 80(R6)
	MOV.W	R13, 82(R6)
	MOV.B	#0, R12
	; start of epilogue
	ADD.W	#6, R1
	BR	#__mspabi_func_epilog_7
	.size	wneg, .-wneg
	.balign 2
	.global	wsub
	.type	wsub, @function
wsub:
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
	MOV.W	R12, R10
	MOV.W	R13, R5
	MOV.W	R14, R4
	MOV.W	R15, R8
	ADD.W	#1, R8
	RLA.W	R8
	BIT.W	#0x8000, R8 { SUBC.W	R9, R9 { INV.W	R9, R9
	MOV.W	R8, R12
	MOV.W	R9, R13
	MOV.B	#12, R14
	CALL	#__mspabi_slll
	MOV.W	R12, R6
	MOV.W	R13, R7
	SUB	R8, R6 { SUBC	R9, R7
	MOV.W	R6, R12
	MOV.W	R7, R13
	MOV.B	#12, R14
	CALL	#__mspabi_slll
	ADD	R6, R12 ; cy
	ADDC	R7, R13
	ADD	R12, R12 ; cy
	ADDC	R13, R13
	ADD	R8, R12 ; cy
	MOV.W	R12, @R1
	ADDC	R9, R13
	MOV.W	R5, R14
	MOV.W	R4, R7
	MOV.W	R10, R15
	MOV.W	R5, R6
	ADD.W	#80, R6
.L8:
	MOV.W	@R1, R11
	ADD	@R14+, R11 ; cy
	MOV.W	R11, 2(R1)
	MOV.W	R13, R12
	ADDC	@R14+, R12
	MOV.W	R12, 4(R1)
	MOV.W	2(R1), R11
	MOV.W	4(R1), R12
	SUB	@R7+, R11 { SUBC	@R7+, R12
	MOV.W	R11, @R15
	MOV.W	R12, 2(R15)
	ADD.W	#4, R15
	CMP.W	R6, R14 { JNE	.L8
	MOV.W	80(R5), R6
	MOV.W	82(R5), R7
	SUB	80(R4), R6 { SUBC	82(R4), R7
	MOV.W	R8, R12
	MOV.W	R9, R13
	MOV.B	#10, R14
	CALL	#__mspabi_slll
	MOV.W	R12, R4
	MOV.W	R13, R5
	SUB	R8, R4 { SUBC	R9, R5
	MOV.W	R4, R12
	MOV.W	R5, R13
	MOV.B	#10, R14
	CALL	#__mspabi_slll
	ADD	R4, R12 ; cy
	ADDC	R5, R13
	ADD	R12, R12 ; cy
	ADDC	R13, R13
	ADD	R8, R12 ; cy
	ADDC	R9, R13
	ADD	R6, R12 ; cy
	MOV.W	R12, 80(R10)
	ADDC	R7, R13
	MOV.W	R13, 82(R10)
	MOV.B	#0, R12
	; start of epilogue
	ADD.W	#6, R1
	BR	#__mspabi_func_epilog_7
	.size	wsub, .-wsub
	.global	__mspabi_mpyl
	.balign 2
	.global	wmul
	.type	wmul, @function
wmul:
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
	MOV.W	R13, R8 { BIT.W	#0x8000, R8 { SUBC.W	R9, R9 { INV.W	R9, R9
	MOV.W	R12, R10
	MOV.W	R12, R7
	ADD.W	#84, R7
.L11:
	MOV.W	@R10+, R14
	MOV.W	@R10+, R15
	MOV.W	R8, R12
	MOV.W	R9, R13
	CALL	#__mspabi_mpyl
	MOV.W	R12, -4(R10)
	MOV.W	R13, -2(R10)
	CMP.W	R7, R10 { JNE	.L11
	MOV.B	#0, R12
	; start of epilogue
	BR	#__mspabi_func_epilog_4
	.size	wmul, .-wmul
	.balign 2
	.global	whalf
	.type	whalf, @function
whalf:
; start of function
; framesize_regs:     14
; framesize_locals:   88
; framesize_outgoing: 0
; framesize:          102
; elim ap -> fp       16
; elim fp -> sp       88
; saved regs: R4 R5 R6 R7 R8 R9 R10
	; start of prologue
	PUSH	R10
	PUSH	R9
	PUSH	R8
	PUSH	R7
	PUSH	R6
	PUSH	R5
	PUSH	R4
	SUB.W	#88, R1
	; end of prologue
	MOV.W	R12, R10
	MOV.W	@R12, R12
	AND.B	#1, R12
	MOV.B	#0, R13
	MOV.B	#0, R14
	MOV.B	#0, R15
	SUB	R12, R14 { SUBC	R13, R15
	MOV.W	R14, @R1
	MOV.W	R15, 2(R1)
	MOV.W	R14, R12
	MOV.W	R15, R13
	AND.W	#511, R13
	MOV.W	R10, R9
	MOV.W	R1, R8
	ADD.W	#4, R8
	MOV.W	R10, R5
	ADD.W	#80, R5
	MOV.W	R8, R4
	MOV.W	R10, R11
.L14:
	MOV.W	R12, R14
	MOV.W	R13, R15
	ADD	@R11+, R14 ; cy
	ADDC	@R11+, R15
	MOV.W	R14, @R4
	MOV.W	R15, 2(R4)
	ADD.W	#4, R4
	CMP.W	R5, R11 { JNE	.L14
	MOV.W	@R1, R12
	MOV.W	2(R1), R13
	AND.B	#31, R13
	MOV.W	R12, R6
	ADD	80(R10), R6 ; cy
	MOV.W	82(R10), R7
	ADDC	R13, R7
	MOV.W	R6, 84(R1)
	MOV.W	R7, 86(R1)
.L15:
	MOV.W	@R8+, @R1
	MOV.W	@R8+, 2(R1)
	MOV.W	@R8, R12
	MOV.W	2(R8), R13
	MOV.B	#24, R14
	CALL	#__mspabi_slll
	MOV.B	#0, R15
	MOV.W	R13, R14
	AND.W	#256, R14
	MOV.W	@R1, R12
	MOV.W	2(R1), R13
	CLRC { RRC.W	R13 { RRC.W	R12
	ADD	R12, R15 ; cy
	MOV.W	R15, @R9
	ADDC	R13, R14
	MOV.W	R14, 2(R9)
	ADD.W	#4, R9
	CMP.W	R5, R9 { JNE	.L15
	MOV.W	R6, R12
	MOV.W	R7, R13
	CLRC { RRC.W	R13 { RRC.W	R12
	MOV.W	R12, 80(R10)
	MOV.W	R13, 82(R10)
	MOV.W	R1, R15
	ADD.W	#4, R15
	MOV.B	#84, R14
	MOV.B	#0, R13
	MOV.W	R15, R12
	CALL	#memset
	MOV.B	#0, R12
	; start of epilogue
	ADD.W	#88, R1
	BR	#__mspabi_func_epilog_7
	.size	whalf, .-whalf
	.ident	"GCC: (Mitto Systems Limited - msp430-gcc 9.3.1.11) 9.3.1"
	.mspabi_attribute 4, 1
	.mspabi_attribute 6, 1
	.mspabi_attribute 8, 1
	.gnu_attribute 4, 1
