// msp430-elf-gcc -mmcu=msp430g2553 -S -o - mincmov.c -Os
// compiler: msp430-elf-gcc (Mitto Systems Limited - msp430-gcc 9.3.1.11) 9.3.1
// source: rbitcoin-org/libsecp521r1 @ 5576d1da62415864b2046e0e208ad63f89d95258, unmodified p521/src/scalar_impl.h / field_impl.h via scprobe.c (or minimal mincmov.c)
	.file	"mincmov.c"
.text
	.balign 2
	.global	min_cmov
	.type	min_cmov, @function
min_cmov:
; start of function
; framesize_regs:     14
; framesize_locals:   16
; framesize_outgoing: 0
; framesize:          30
; elim ap -> fp       16
; elim fp -> sp       16
; saved regs: R4 R5 R6 R7 R8 R9 R10
	; start of prologue
	PUSH	R10
	PUSH	R9
	PUSH	R8
	PUSH	R7
	PUSH	R6
	PUSH	R5
	PUSH	R4
	SUB.W	#16, R1
	; end of prologue
	MOV.W	R12, R9
	MOV.W	R13, R10
	MOV.W	R14, 14(R1)
	MOV.W	14(R1), R8
	MOV.W	R8, R12
	MOV.B	#15, R13
	CALL	#__mspabi_srai
	MOV.W	R8, R6
	ADD.W	#-1, R6
	MOV.W	R6, 10(R1)
	MOV.B	#1, R15
	CMP.W	#0, R8 { JNE	.L2
	MOV.B	#0, R15
.L2:
	MOV.W	R12, R13
	ADD.W	#-1, R13
	MOV.B	#1, R14
	CMP.W	#0, R12 { JNE	.L3
	MOV.B	#0, R14
.L3:
	ADD.W	R13, R15
	MOV.B	#1, R7
	CMP.W	R13, R15 { JLO	.L4
	MOV.B	#0, R7
.L4:
	BIS.W	R7, R14
	MOV.B	#1, R7
	CMP.W	R12, R13 { JLO	.L5
	MOV.B	#0, R7
.L5:
	ADD.W	R13, R14
	MOV.B	#1, R6
	CMP.W	R13, R14 { JLO	.L6
	MOV.B	#0, R6
.L6:
	BIS.W	R6, R7
	ADD.W	R13, R7
	MOV.W	R7, 6(R1)
	MOV.B	#0, R13
	SUB.W	R8, R13
	MOV.W	R13, 12(R1)
	MOV.B	#1, R13
	CMP.W	#0, R8 { JNE	.L7
	MOV.B	#0, R13
.L7:
	MOV.W	#0, R7 { SUB.W	R12, R7
	MOV.B	#1, R8
	CMP.W	#0, R12 { JNE	.L8
	MOV.B	#0, R8
.L8:
	MOV.W	R7, R6
	SUB.W	R13, R6
	MOV.W	R6, @R1
	MOV.B	#1, R13
	CMP.W	R6, R7 { JLO	.L9
	MOV.B	#0, R13
.L9:
	BIS.W	R13, R8
	MOV.W	#0, R7 { SUB.W	R12, R7
	MOV.B	#1, R13
	CMP.W	#0, R12 { JNE	.L10
	MOV.B	#0, R13
.L10:
	MOV.W	R7, R6
	SUB.W	R8, R6
	MOV.W	R6, 2(R1)
	MOV.B	#1, R8
	CMP.W	R6, R7 { JLO	.L11
	MOV.B	#0, R8
.L11:
	BIS.W	R8, R13
	MOV.W	#0, R8 { SUB.W	R12, R8
	SUB.W	R13, R8
	MOV.W	R8, 8(R1)
	MOV.W	R9, R12
	MOV.W	R10, R13
	MOV.W	R9, R10
	ADD.W	#72, R10
	MOV.W	R10, 4(R1)
.L12:
	MOV.W	@R12, R4
	MOV.W	2(R12), R6
	MOV.W	4(R12), R8
	MOV.W	6(R12), R10
	ADD.W	#8, R12
	MOV.W	@R13, R5
	MOV.W	2(R13), R7
	MOV.W	4(R13), R9
	MOV.W	6(R13), R11
	ADD.W	#8, R13
	AND.W	10(R1), R4
	AND.W	R15, R6
	AND.W	R14, R8
	AND.W	6(R1), R10
	AND.W	12(R1), R5
	AND.W	@R1, R7
	AND.W	2(R1), R9
	AND.W	8(R1), R11
	BIS.W	R5, R4
	MOV.W	R4, -8(R12)
	BIS.W	R7, R6
	MOV.W	R6, -6(R12)
	BIS.W	R9, R8
	MOV.W	R8, -4(R12)
	BIS.W	R11, R10
	MOV.W	R10, -2(R12)
	CMP.W	4(R1), R12 { JNE	.L12
	; start of epilogue
	ADD.W	#16, R1
	BR	#__mspabi_func_epilog_7
	.size	min_cmov, .-min_cmov
	.ident	"GCC: (Mitto Systems Limited - msp430-gcc 9.3.1.11) 9.3.1"
	.mspabi_attribute 4, 1
	.mspabi_attribute 6, 1
	.mspabi_attribute 8, 1
	.gnu_attribute 4, 1
