	.file	"ops.c"
.text
	.balign 2
	.global	wadd
	.type	wadd, @function
wadd:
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
	MOV.W	R12, R11
	ADD.W	#84, R11
.L2:
	MOV.W	@R12+, R14
	MOV.W	@R12+, R15
	MOV.W	R14, R9
	MOV.W	R15, R10
	ADD	@R13+, R9 ; cy
	ADDC	@R13+, R10
	MOV.W	R9, -4(R12)
	MOV.W	R10, -2(R12)
	CMP.W	R11, R12 { JNE	.L2
	MOV.B	#0, R12
	; start of epilogue
	BR	#__mspabi_func_epilog_2
	.size	wadd, .-wadd
	.balign 2
	.global	wneg
	.type	wneg, @function
wneg:
; start of function
; framesize_regs:     14
; framesize_locals:   12
; framesize_outgoing: 0
; framesize:          26
; elim ap -> fp       16
; elim fp -> sp       12
; saved regs: R4 R5 R6 R7 R8 R9 R10
	; start of prologue
	PUSH	R10
	PUSH	R9
	PUSH	R8
	PUSH	R7
	PUSH	R6
	PUSH	R5
	PUSH	R4
	SUB.W	#12, R1
	; end of prologue
	ADD.W	#1, R14
	RLA.W	R14
	BIT.W	#0x8000, R14 { SUBC.W	R15, R15 { INV.W	R15, R15
	MOV.W	R14, R4
	ADD	R14, R4 ; cy
	MOV.W	R15, R5
	ADDC	R15, R5
	MOV.W	R4, R8
	MOV.W	R5, R9
	RLA.W	R8 { RLC.W	R9
	RLA.W	R8 { RLC.W	R9
	RLA.W	R8 { RLC.W	R9
	RLA.W	R8 { RLC.W	R9
	RLA.W	R8 { RLC.W	R9
	RLA.W	R8 { RLC.W	R9
	RLA.W	R8 { RLC.W	R9
	RLA.W	R8 { RLC.W	R9
	RLA.W	R8 { RLC.W	R9
	RLA.W	R8 { RLC.W	R9
	RLA.W	R8 { RLC.W	R9
	SUB	R14, R8 { SUBC	R15, R9
	MOV.W	R8, R6
	MOV.W	R9, R7
	RLA.W	R6 { RLC.W	R7
	RLA.W	R6 { RLC.W	R7
	RLA.W	R6 { RLC.W	R7
	RLA.W	R6 { RLC.W	R7
	RLA.W	R6 { RLC.W	R7
	RLA.W	R6 { RLC.W	R7
	RLA.W	R6 { RLC.W	R7
	RLA.W	R6 { RLC.W	R7
	RLA.W	R6 { RLC.W	R7
	RLA.W	R6 { RLC.W	R7
	RLA.W	R6 { RLC.W	R7
	RLA.W	R6 { RLC.W	R7
	ADD	R6, R8 ; cy
	ADDC	R7, R9
	ADD	R8, R8 ; cy
	ADDC	R9, R9
	MOV.W	R8, R10
	ADD	R14, R10 ; cy
	MOV.W	R9, R11
	ADDC	R15, R11
	MOV.W	R13, R8
	MOV.W	R12, R9
	MOV.W	R13, R7
	ADD.W	#80, R7
	MOV.W	R14, @R1
	MOV.W	R15, 2(R1)
.L6:
	MOV.W	R10, R14
	MOV.W	R11, R15
	SUB	@R8+, R14 { SUBC	@R8+, R15
	MOV.W	R14, @R9
	MOV.W	R15, 2(R9)
	ADD.W	#4, R9
	CMP.W	R7, R8 { JNE	.L6
	MOV.W	@R1, R14
	MOV.W	2(R1), R15
	RLA.W	R4 { RLC.W	R5
	RLA.W	R4 { RLC.W	R5
	RLA.W	R4 { RLC.W	R5
	RLA.W	R4 { RLC.W	R5
	RLA.W	R4 { RLC.W	R5
	RLA.W	R4 { RLC.W	R5
	MOV.W	R4, R9
	ADD	R14, R9 ; cy
	MOV.W	R9, 8(R1)
	MOV.W	R5, R10
	ADDC	R15, R10
	MOV.W	R10, 10(R1)
	MOV.W	8(R1), R10
	MOV.W	10(R1), R11
	RLA.W	R10 { RLC.W	R11
	RLA.W	R10 { RLC.W	R11
	RLA.W	R10 { RLC.W	R11
	RLA.W	R10 { RLC.W	R11
	RLA.W	R10 { RLC.W	R11
	RLA.W	R10 { RLC.W	R11
	RLA.W	R10 { RLC.W	R11
	MOV.W	R10, R9
	ADD	R14, R9 ; cy
	MOV.W	R9, 4(R1)
	MOV.W	R11, R9
	ADDC	R15, R9
	MOV.W	R9, 6(R1)
	MOV.W	4(R1), R14
	MOV.W	6(R1), R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	SUB	4(R1), R14 { SUBC	6(R1), R15
	MOV.W	R14, R10
	MOV.W	R15, R11
	SUB	80(R13), R10 { SUBC	82(R13), R11
	MOV.W	R10, 80(R12)
	MOV.W	R11, 82(R12)
	MOV.B	#0, R12
	; start of epilogue
	ADD.W	#12, R1
	BR	#__mspabi_func_epilog_7
	.size	wneg, .-wneg
	.balign 2
	.global	wsub
	.type	wsub, @function
wsub:
; start of function
; framesize_regs:     14
; framesize_locals:   18
; framesize_outgoing: 0
; framesize:          32
; elim ap -> fp       16
; elim fp -> sp       18
; saved regs: R4 R5 R6 R7 R8 R9 R10
	; start of prologue
	PUSH	R10
	PUSH	R9
	PUSH	R8
	PUSH	R7
	PUSH	R6
	PUSH	R5
	PUSH	R4
	SUB.W	#18, R1
	; end of prologue
	MOV.W	R14, 12(R1)
	MOV.W	R15, R14
	ADD.W	#1, R14
	RLA.W	R14
	BIT.W	#0x8000, R14 { SUBC.W	R15, R15 { INV.W	R15, R15
	MOV.W	R14, R9
	ADD	R14, R9 ; cy
	MOV.W	R9, 8(R1)
	MOV.W	R15, R9
	ADDC	R15, R9
	MOV.W	R9, 10(R1)
	MOV.W	8(R1), R8
	MOV.W	10(R1), R9
	RLA.W	R8 { RLC.W	R9
	RLA.W	R8 { RLC.W	R9
	RLA.W	R8 { RLC.W	R9
	RLA.W	R8 { RLC.W	R9
	RLA.W	R8 { RLC.W	R9
	RLA.W	R8 { RLC.W	R9
	RLA.W	R8 { RLC.W	R9
	RLA.W	R8 { RLC.W	R9
	RLA.W	R8 { RLC.W	R9
	RLA.W	R8 { RLC.W	R9
	RLA.W	R8 { RLC.W	R9
	SUB	R14, R8 { SUBC	R15, R9
	MOV.W	R8, R6
	MOV.W	R9, R7
	RLA.W	R6 { RLC.W	R7
	RLA.W	R6 { RLC.W	R7
	RLA.W	R6 { RLC.W	R7
	RLA.W	R6 { RLC.W	R7
	RLA.W	R6 { RLC.W	R7
	RLA.W	R6 { RLC.W	R7
	RLA.W	R6 { RLC.W	R7
	RLA.W	R6 { RLC.W	R7
	RLA.W	R6 { RLC.W	R7
	RLA.W	R6 { RLC.W	R7
	RLA.W	R6 { RLC.W	R7
	RLA.W	R6 { RLC.W	R7
	ADD	R6, R8 ; cy
	MOV.W	R9, R5
	ADDC	R7, R5
	ADD	R8, R8 ; cy
	ADDC	R5, R5
	MOV.W	R8, R7
	ADD	R14, R7 ; cy
	ADDC	R15, R5
	MOV.W	R13, R9
	MOV.W	12(R1), R6
	MOV.W	R12, R8
	MOV.W	R13, R4
	ADD.W	#80, R4
	MOV.W	R14, @R1
	MOV.W	R15, 2(R1)
.L9:
	MOV.W	R7, R10
	ADD	@R9+, R10 ; cy
	MOV.W	@R9+, R11
	ADDC	R5, R11
	MOV.W	R10, R14
	MOV.W	R11, R15
	SUB	@R6+, R14 { SUBC	@R6+, R15
	MOV.W	R14, @R8
	MOV.W	R15, 2(R8)
	ADD.W	#4, R8
	CMP.W	R4, R9 { JNE	.L9
	MOV.W	@R1, R14
	MOV.W	2(R1), R15
	MOV.W	80(R13), R10
	MOV.W	82(R13), R11
	MOV.W	12(R1), R9
	SUB	80(R9), R10 { SUBC	82(R9), R11
	MOV.W	8(R1), R8
	MOV.W	10(R1), R9
	RLA.W	R8 { RLC.W	R9
	RLA.W	R8 { RLC.W	R9
	RLA.W	R8 { RLC.W	R9
	RLA.W	R8 { RLC.W	R9
	RLA.W	R8 { RLC.W	R9
	RLA.W	R8 { RLC.W	R9
	MOV.W	R8, R13
	ADD	R14, R13 ; cy
	MOV.W	R13, 14(R1)
	MOV.W	R9, R13
	ADDC	R15, R13
	MOV.W	R13, 16(R1)
	MOV.W	14(R1), R8
	MOV.W	16(R1), R9
	RLA.W	R8 { RLC.W	R9
	RLA.W	R8 { RLC.W	R9
	RLA.W	R8 { RLC.W	R9
	RLA.W	R8 { RLC.W	R9
	RLA.W	R8 { RLC.W	R9
	RLA.W	R8 { RLC.W	R9
	RLA.W	R8 { RLC.W	R9
	MOV.W	R8, R13
	ADD	R14, R13 ; cy
	MOV.W	R13, 4(R1)
	MOV.W	R9, R13
	ADDC	R15, R13
	MOV.W	R13, 6(R1)
	MOV.W	4(R1), R14
	MOV.W	6(R1), R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	RLA.W	R14 { RLC.W	R15
	SUB	4(R1), R14 { SUBC	6(R1), R15
	MOV.W	R10, R9
	ADD	R14, R9 ; cy
	MOV.W	R9, 80(R12)
	MOV.W	R11, R13
	ADDC	R15, R13
	MOV.W	R13, 82(R12)
	MOV.B	#0, R12
	; start of epilogue
	ADD.W	#18, R1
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
.L12:
	MOV.W	@R10+, R14
	MOV.W	@R10+, R15
	MOV.W	R8, R12
	MOV.W	R9, R13
	CALL	#__mspabi_mpyl
	MOV.W	R12, -4(R10)
	MOV.W	R13, -2(R10)
	CMP.W	R7, R10 { JNE	.L12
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
; framesize_locals:   92
; framesize_outgoing: 0
; framesize:          106
; elim ap -> fp       16
; elim fp -> sp       92
; saved regs: R4 R5 R6 R7 R8 R9 R10
	; start of prologue
	PUSH	R10
	PUSH	R9
	PUSH	R8
	PUSH	R7
	PUSH	R6
	PUSH	R5
	PUSH	R4
	SUB.W	#92, R1
	; end of prologue
	MOV.W	R12, 2(R1)
	MOV.W	R12, R9
	MOV.W	@R9+, R14
	MOV.W	@R9+, R15
	MOV.W	R14, R12
	AND.B	#1, R12
	MOV.B	#0, R13
	MOV.B	#0, R10
	MOV.B	#0, R11
	SUB	R12, R10 { SUBC	R13, R11
	MOV.W	R10, R13
	MOV.W	R11, R8
	AND.W	#511, R8
	MOV.W	R1, R6
	ADD.W	#8, R6
	MOV.W	R6, @R1
	MOV.W	R1, R7
	ADD.W	#88, R7
	MOV.W	R6, R12
	BR	#.L16
.L19:
	MOV.W	@R9+, R14
	MOV.W	@R9+, R15
.L16:
	MOV.W	R13, R6
	ADD	R14, R6 ; cy
	MOV.W	R6, @R12
	MOV.W	R8, R6
	ADDC	R15, R6
	MOV.W	R6, 2(R12)
	ADD.W	#4, R12
	CMP.W	R7, R12 { JNE	.L19
	MOV.W	R10, R12
	MOV.W	R11, R13
	AND.B	#31, R13
	MOV.W	2(R1), R6
	ADD	80(R6), R12 ; cy
	MOV.W	R12, 4(R1)
	ADDC	82(R6), R13
	MOV.W	R13, 6(R1)
	MOV.W	4(R1), 88(R1)
	MOV.W	6(R1), 90(R1)
	MOV.W	8(R1), R6
	MOV.W	10(R1), R7
	MOV.W	R1, R5
	ADD.W	#12, R5
	MOV.W	2(R1), R10
	MOV.B	#92, R4
	ADD.W	R1, R4
.L17:
	MOV.W	R6, R8
	MOV.W	R7, R9
	CLRC { RRC.W	R9 { RRC.W	R8
	MOV.W	@R5+, R6
	MOV.W	@R5+, R7
	MOV.W	R6, R12
	MOV.W	R7, R13
	MOV.B	#24, R14
	CALL	#__mspabi_slll
	MOV.B	#0, R12
	AND.W	#256, R13
	ADD	R8, R12 ; cy
	MOV.W	R12, @R10
	ADDC	R9, R13
	MOV.W	R13, 2(R10)
	ADD.W	#4, R10
	CMP.W	R5, R4 { JNE	.L17
	MOV.W	4(R1), R12
	MOV.W	6(R1), R13
	CLRC { RRC.W	R13 { RRC.W	R12
	MOV.W	2(R1), R6
	MOV.W	R12, 80(R6)
	MOV.W	R13, 82(R6)
	MOV.B	#84, R14
	MOV.B	#0, R13
	MOV.W	R1, R12
	ADD.W	#8, R12
	CALL	#memset
	MOV.W	@R1, R6
	MOV.B	#0, R12
	; start of epilogue
	ADD.W	#92, R1
	BR	#__mspabi_func_epilog_7
	.size	whalf, .-whalf
	.ident	"GCC: (Mitto Systems Limited - msp430-gcc 9.3.1.11) 9.3.1"
	.mspabi_attribute 4, 1
	.mspabi_attribute 6, 1
	.mspabi_attribute 8, 1
	.gnu_attribute 4, 1
