// msp430-elf-gcc -mmcu=msp430g2553 -S -o - minimal.c -O1
// compiler: msp430-elf-gcc (Mitto Systems Limited - msp430-gcc 9.3.1.11) 9.3.1
// source: rbitcoin-org/libsecp521r1 @ 5576d1da62415864b2046e0e208ad63f89d95258, unmodified p521/src/scalar_impl.h via probe.c
	.file	"minimal.c"
.text
	.balign 2
	.global	min_subb
	.type	min_subb, @function
min_subb:
; start of function
; framesize_regs:     14
; framesize_locals:   20
; framesize_outgoing: 0
; framesize:          34
; elim ap -> fp       16
; elim fp -> sp       20
; saved regs: R4 R5 R6 R7 R8 R9 R10
	; start of prologue
	PUSH	R10
	PUSH	R9
	PUSH	R8
	PUSH	R7
	PUSH	R6
	PUSH	R5
	PUSH	R4
	SUB.W	#20, R1
	; end of prologue
	MOV.W	R12, 6(R1)
	MOV.W	R13, 8(R1)
	MOV.W	36(R1), R8
	MOV.W	38(R1), R9
	MOV.W	40(R1), R10
	MOV.W	42(R1), R11
	MOV.W	44(R1), 2(R1)
	MOV.W	46(R1), 4(R1)
	MOV.W	48(R1), 16(R1)
	MOV.W	50(R1), 18(R1)
	MOV.W	52(R1), R4
	MOV.W	54(R1), @R1
	MOV.W	56(R1), 10(R1)
	MOV.W	58(R1), 14(R1)
	MOV.W	R9, R13
	MOV.W	R8, R6 { SUB.W	2(R1), R6
	MOV.B	#1, R12
	CMP.W	R6, R8 { JLO	.L2
	MOV.B	#0, R12
.L2:
	MOV.W	R9, R14 { SUB.W	4(R1), R14
	MOV.B	#1, R15
	CMP.W	R14, R13 { JLO	.L3
	MOV.B	#0, R15
.L3:
	MOV.W	R14, R13 { SUB.W	R12, R13
	MOV.B	#1, R12
	CMP.W	R13, R14 { JLO	.L4
	MOV.B	#0, R12
.L4:
	BIS.W	R12, R15
	MOV.W	R13, R14
	MOV.B	#0, R7
	MOV.B	#0, R5
	MOV.W	#0, R12 { SUB.W	R15, R12
	MOV.B	#1, R15
	CMP.W	R12, R7 { JLO	.L6
	MOV.B	#0, R15
.L6:
	BIS.W	R15, R5
	MOV.W	R12, R7
	MOV.W	#0, R15 { SUB.W	R5, R15
	MOV.W	R6, R5
	SUB.W	R4, R5
	MOV.W	R5, 12(R1)
	MOV.B	#1, R5
	CMP.W	12(R1), R6 { JLO	.L7
	MOV.B	#0, R5
.L7:
	SUB.W	@R1, R13
	MOV.B	#1, R6
	CMP.W	R13, R14 { JLO	.L8
	MOV.B	#0, R6
.L8:
	MOV.W	R13, R14 { SUB.W	R5, R14
	MOV.B	#1, R5
	CMP.W	R14, R13 { JLO	.L9
	MOV.B	#0, R5
.L9:
	BIS.W	R5, R6
	SUB.W	10(R1), R12
	MOV.B	#1, R13
	CMP.W	R12, R7 { JLO	.L10
	MOV.B	#0, R13
.L10:
	MOV.W	R12, R7
	SUB.W	R6, R7
	MOV.W	R7, @R1
	MOV.B	#1, R7
	CMP.W	@R1, R12 { JLO	.L11
	MOV.B	#0, R7
.L11:
	BIS.W	R7, R13
	SUB.W	14(R1), R15
	SUB.W	R13, R15
	MOV.W	R15, 14(R1)
	MOV.W	R14, 10(R1)
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	R12, R7
	MOV.W	R13, R4
	MOV.W	R14, R6
	MOV.W	R15, R5
	MOV.W	2(R1), R8
	MOV.W	4(R1), R9
	MOV.W	16(R1), R10
	MOV.W	18(R1), R11
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	R7, R10
	SUB.W	R12, R10
	MOV.W	R10, 4(R1)
	MOV.B	#1, R12
	CMP.W	R10, R7 { JLO	.L12
	MOV.B	#0, R12
.L12:
	MOV.W	R4, R7 { SUB.W	R13, R7
	MOV.B	#1, R13
	CMP.W	R7, R4 { JLO	.L13
	MOV.B	#0, R13
.L13:
	MOV.W	R7, R10
	SUB.W	R12, R10
	MOV.W	R10, 2(R1)
	MOV.B	#1, R12
	CMP.W	R10, R7 { JLO	.L14
	MOV.B	#0, R12
.L14:
	BIS.W	R12, R13
	MOV.W	2(R1), R7
	MOV.W	R6, R4 { SUB.W	R14, R4
	MOV.B	#1, R12
	CMP.W	R4, R6 { JLO	.L15
	MOV.B	#0, R12
.L15:
	MOV.W	R4, R6 { SUB.W	R13, R6
	MOV.B	#1, R13
	CMP.W	R6, R4 { JLO	.L16
	MOV.B	#0, R13
.L16:
	BIS.W	R13, R12
	MOV.W	R6, R4
	SUB.W	R15, R5
	SUB.W	R12, R5
	MOV.W	12(R1), R8
	MOV.W	10(R1), R9
	MOV.W	@R1, R10
	MOV.W	14(R1), R11
	MOV.B	#63, R12
	CALL	#__mspabi_srall
	ADD.W	4(R1), R12
	MOV.W	R12, @R1
	MOV.B	#1, R12
	CMP.W	4(R1), @R1 { JLO	.L17
	MOV.B	#0, R12
.L17:
	ADD.W	2(R1), R13
	MOV.B	#1, R10
	CMP.W	R7, R13 { JLO	.L18
	MOV.B	#0, R10
.L18:
	MOV.W	R12, R7
	ADD.W	R13, R7
	MOV.B	#1, R12
	CMP.W	R13, R7 { JLO	.L19
	MOV.B	#0, R12
.L19:
	BIS.W	R12, R10
	ADD.W	R6, R14
	MOV.B	#1, R12
	CMP.W	R4, R14 { JLO	.L20
	MOV.B	#0, R12
.L20:
	MOV.W	R10, R4
	ADD.W	R14, R4
	MOV.B	#1, R13
	CMP.W	R14, R4 { JLO	.L21
	MOV.B	#0, R13
.L21:
	BIS.W	R13, R12
	ADD.W	R15, R5
	ADD.W	R12, R5
	MOV.W	@R1, R8
	MOV.W	R7, R9
	MOV.W	R4, R10
	MOV.W	R5, R11
	MOV.B	#32, R12
	CALL	#__mspabi_sllll
	BIS.W	12(R1), R12
	MOV.W	6(R1), R10
	MOV.W	R12, @R10
	BIS.W	10(R1), R13
	MOV.W	R13, 2(R10)
	MOV.W	R14, 4(R10)
	MOV.W	R15, 6(R10)
	MOV.W	R4, R10
	MOV.W	R5, R11
	MOV.B	#63, R12
	CALL	#__mspabi_srlll
	MOV.W	8(R1), R5
	MOV.W	R12, @R5
	MOV.W	R13, 2(R5)
	MOV.W	R14, 4(R5)
	MOV.W	R15, 6(R5)
	; start of epilogue
	ADD.W	#20, R1
	BR	#__mspabi_func_epilog_7
	.size	min_subb, .-min_subb
	.ident	"GCC: (Mitto Systems Limited - msp430-gcc 9.3.1.11) 9.3.1"
	.mspabi_attribute 4, 1
	.mspabi_attribute 6, 1
	.mspabi_attribute 8, 1
	.gnu_attribute 4, 1
