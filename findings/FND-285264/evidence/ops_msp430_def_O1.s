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
	ADD.W	#84, R12
.L2:
	MOV.W	@R14+, R10
	MOV.W	@R14+, R11
	MOV.W	R10, R8
	MOV.W	R11, R9
	ADD	@R13+, R8 ; cy
	ADDC	@R13+, R9
	MOV.W	R8, -4(R14)
	MOV.W	R9, -2(R14)
	CMP.W	R12, R14 { JNE	.L2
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
; framesize_locals:   8
; framesize_outgoing: 0
; framesize:          22
; elim ap -> fp       16
; elim fp -> sp       8
; saved regs: R4 R5 R6 R7 R8 R9 R10
	; start of prologue
	PUSH	R10
	PUSH	R9
	PUSH	R8
	PUSH	R7
	PUSH	R6
	PUSH	R5
	PUSH	R4
	SUB.W	#8, R1
	; end of prologue
	MOV.W	R12, 6(R1)
	MOV.W	R13, @R1
	MOV.W	R14, R6
	ADD.W	#1, R6
	RLA.W	R6
	BIT.W	#0x8000, R6 { SUBC.W	R7, R7 { INV.W	R7, R7
	MOV.W	R6, R12
	MOV.W	R7, R13
	CALL	#__mspabi_slll_12
	MOV.W	R12, R10
	MOV.W	R13, R11
	SUB	R6, R10 { SUBC	R7, R11
	MOV.W	R10, 2(R1)
	MOV.W	R11, 4(R1)
	MOV.W	R10, R12
	MOV.W	R11, R13
	CALL	#__mspabi_slll_12
	ADD	R10, R12 ; cy
	ADDC	4(R1), R13
	ADD	R12, R12 ; cy
	ADDC	R13, R13
	MOV.W	R12, R8
	ADD	R6, R8 ; cy
	MOV.W	R13, R9
	ADDC	R7, R9
	MOV.W	@R1, R13
	MOV.W	6(R1), R12
	MOV.W	R13, R14
	ADD.W	#80, R14
.L5:
	MOV.W	R8, R10
	MOV.W	R9, R11
	SUB	@R13+, R10 { SUBC	@R13+, R11
	MOV.W	R10, @R12
	MOV.W	R11, 2(R12)
	ADD.W	#4, R12
	CMP.W	R14, R13 { JNE	.L5
	MOV.W	R6, R12
	MOV.W	R7, R13
	CALL	#__mspabi_slll_10
	MOV.W	R12, R8
	MOV.W	R13, R9
	SUB	R6, R8 { SUBC	R7, R9
	MOV.W	R8, R12
	MOV.W	R9, R13
	CALL	#__mspabi_slll_10
	ADD	R8, R12 ; cy
	ADDC	R9, R13
	ADD	R12, R12 ; cy
	ADDC	R13, R13
	MOV.W	R12, R4
	ADD	R6, R4 ; cy
	MOV.W	R13, R5
	ADDC	R7, R5
	MOV.W	R4, R11
	MOV.W	R5, R12
	MOV.W	@R1, R10
	SUB	80(R10), R11 { SUBC	82(R10), R12
	MOV.W	6(R1), R10
	MOV.W	R11, 80(R10)
	MOV.W	R12, 82(R10)
	MOV.B	#0, R12
	; start of epilogue
	ADD.W	#8, R1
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
	ADD.W	#1, R15
	RLA.W	R15
	MOV.W	R15, R11 { BIT.W	#0x8000, R11 { SUBC.W	R12, R12 { INV.W	R12, R12
	MOV.W	R11, 2(R1)
	MOV.W	R12, 4(R1)
	MOV.W	R12, R13
	MOV.W	R11, R12
	CALL	#__mspabi_slll_12
	MOV.W	R12, R8
	MOV.W	R13, R9
	SUB	2(R1), R8 { SUBC	4(R1), R9
	MOV.W	R8, R12
	MOV.W	R9, R13
	CALL	#__mspabi_slll_12
	ADD	R8, R12 ; cy
	ADDC	R9, R13
	ADD	R12, R12 ; cy
	ADDC	R13, R13
	MOV.W	R12, R14
	ADD	2(R1), R14 ; cy
	MOV.W	4(R1), R9
	ADDC	R13, R9
	MOV.W	R5, R12
	MOV.W	R4, R15
	MOV.W	R10, R13
	MOV.W	R5, R8
	ADD.W	#80, R8
	MOV.W	R10, @R1
.L8:
	MOV.W	R14, R6
	ADD	@R12+, R6 ; cy
	MOV.W	@R12+, R7
	ADDC	R9, R7
	MOV.W	R6, R10
	MOV.W	R7, R11
	SUB	@R15+, R10 { SUBC	@R15+, R11
	MOV.W	R10, @R13
	MOV.W	R11, 2(R13)
	ADD.W	#4, R13
	CMP.W	R8, R12 { JNE	.L8
	MOV.W	@R1, R10
	MOV.W	80(R5), R6
	MOV.W	82(R5), R7
	SUB	80(R4), R6 { SUBC	82(R4), R7
	MOV.W	2(R1), R12
	MOV.W	4(R1), R13
	CALL	#__mspabi_slll_10
	MOV.W	R12, R8
	MOV.W	R13, R9
	SUB	2(R1), R8 { SUBC	4(R1), R9
	MOV.W	R8, R12
	MOV.W	R9, R13
	CALL	#__mspabi_slll_10
	ADD	R8, R12 ; cy
	ADDC	R9, R13
	ADD	R12, R12 ; cy
	ADDC	R13, R13
	ADD	2(R1), R12 ; cy
	ADDC	4(R1), R13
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
	MOV.W	R12, R7
	MOV.W	R13, R8 { BIT.W	#0x8000, R8 { SUBC.W	R9, R9 { INV.W	R9, R9
	MOV.W	R12, R10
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
; framesize_regs:     12
; framesize_locals:   92
; framesize_outgoing: 0
; framesize:          104
; elim ap -> fp       14
; elim fp -> sp       92
; saved regs: R5 R6 R7 R8 R9 R10
	; start of prologue
	PUSH	R10
	PUSH	R9
	PUSH	R8
	PUSH	R7
	PUSH	R6
	PUSH	R5
	SUB.W	#92, R1
	; end of prologue
	MOV.W	R12, R5
	MOV.W	@R12, R12
	AND.B	#1, R12
	MOV.B	#0, R13
	MOV.B	#0, R14
	MOV.B	#0, R15
	SUB	R12, R14 { SUBC	R13, R15
	MOV.W	R14, R12
	MOV.W	R15, R13
	AND.W	#511, R13
	MOV.W	R5, R7
	MOV.W	R1, R10
	ADD.W	#8, R10
	MOV.W	R1, R6
	ADD.W	#88, R6
	MOV.W	R10, R9
	MOV.W	R5, R8
	MOV.W	R14, @R1
	MOV.W	R15, 2(R1)
.L14:
	MOV.W	R12, R14
	MOV.W	R13, R15
	ADD	@R8+, R14 ; cy
	ADDC	@R8+, R15
	MOV.W	R14, @R9
	MOV.W	R15, 2(R9)
	ADD.W	#4, R9
	CMP.W	R6, R9 { JNE	.L14
	MOV.W	@R1, R14
	MOV.W	2(R1), R15
	MOV.W	R14, R12
	MOV.W	R15, R13
	AND.B	#31, R13
	ADD	80(R5), R12 ; cy
	MOV.W	R12, 4(R1)
	ADDC	82(R5), R13
	MOV.W	R13, 6(R1)
	MOV.W	4(R1), 88(R1)
	MOV.W	6(R1), 90(R1)
.L15:
	MOV.W	@R10+, R8
	MOV.W	@R10+, R9
	MOV.W	@R10, R12
	MOV.W	2(R10), R13
	MOV.B	#24, R14
	CALL	#__mspabi_slll
	MOV.B	#0, R12
	AND.W	#256, R13
	CLRC { RRC.W	R9 { RRC.W	R8
	ADD	R8, R12 ; cy
	MOV.W	R12, @R7
	ADDC	R9, R13
	MOV.W	R13, 2(R7)
	ADD.W	#4, R7
	CMP.W	R6, R10 { JNE	.L15
	MOV.W	4(R1), R12
	MOV.W	6(R1), R13
	CLRC { RRC.W	R13 { RRC.W	R12
	MOV.W	R12, 80(R5)
	MOV.W	R13, 82(R5)
	MOV.W	R1, R10
	ADD.W	#8, R10
	MOV.B	#84, R14
	MOV.B	#0, R13
	MOV.W	R10, R12
	CALL	#memset
	MOV.B	#0, R12
	; start of epilogue
	ADD.W	#92, R1
	BR	#__mspabi_func_epilog_6
	.size	whalf, .-whalf
	.ident	"GCC: (Mitto Systems Limited - msp430-gcc 9.3.1.11) 9.3.1"
	.mspabi_attribute 4, 1
	.mspabi_attribute 6, 1
	.mspabi_attribute 8, 1
	.gnu_attribute 4, 1
