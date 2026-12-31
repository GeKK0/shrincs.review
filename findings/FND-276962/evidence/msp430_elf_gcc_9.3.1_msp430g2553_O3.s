// msp430-elf-gcc -mmcu=msp430g2553 -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/include -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/src -I/home/marian/.hermes/cache/scratch/w1373/repo/src -S -o - scprobe.c -O3
// compiler: msp430-elf-gcc (Mitto Systems Limited - msp430-gcc 9.3.1.11) 9.3.1
// source: rbitcoin-org/libsecp521r1 @ 5576d1da62415864b2046e0e208ad63f89d95258, unmodified p521/src/scalar_impl.h / field_impl.h via scprobe.c (or minimal mincmov.c)
	.file	"scprobe.c"
.text
	.balign 2
	.global	w1432_siszero
	.type	w1432_siszero, @function
w1432_siszero:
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
	MOV.W	8(R12), R8
	BIS.W	16(R12), R8
	MOV.W	10(R12), R9
	BIS.W	18(R12), R9
	MOV.W	12(R12), R10
	BIS.W	20(R12), R10
	MOV.W	14(R12), R11
	BIS.W	22(R12), R11
	BIS.W	24(R12), R8
	BIS.W	26(R12), R9
	BIS.W	28(R12), R10
	BIS.W	30(R12), R11
	BIS.W	@R12, R8
	BIS.W	2(R12), R9
	BIS.W	4(R12), R10
	BIS.W	6(R12), R11
	BIS.W	32(R12), R8
	BIS.W	34(R12), R9
	BIS.W	36(R12), R10
	BIS.W	38(R12), R11
	BIS.W	40(R12), R8
	BIS.W	42(R12), R9
	BIS.W	44(R12), R10
	BIS.W	46(R12), R11
	BIS.W	48(R12), R8
	BIS.W	50(R12), R9
	BIS.W	52(R12), R10
	BIS.W	54(R12), R11
	BIS.W	56(R12), R8
	BIS.W	58(R12), R9
	BIS.W	60(R12), R10
	BIS.W	62(R12), R11
	BIS.W	64(R12), R8
	BIS.W	66(R12), R9
	BIS.W	68(R12), R10
	BIS.W	70(R12), R11
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	BIS.W	R12, R8
	BIS.W	R13, R9
	BIS.W	R8, R9
	MOV.W	R9, R12
	ADD.W	#-1, R12
	BIC.W	R9, R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	; start of epilogue
	BR	#__mspabi_func_epilog_3
	.size	w1432_siszero, .-w1432_siszero
	.balign 2
	.global	w1432_feequal
	.type	w1432_feequal, @function
w1432_feequal:
; start of function
; framesize_regs:     14
; framesize_locals:   244
; framesize_outgoing: 0
; framesize:          258
; elim ap -> fp       16
; elim fp -> sp       244
; saved regs: R4 R5 R6 R7 R8 R9 R10
	; start of prologue
	PUSH	R10
	PUSH	R9
	PUSH	R8
	PUSH	R7
	PUSH	R6
	PUSH	R5
	PUSH	R4
	SUB.W	#244, R1
	; end of prologue
	MOV.W	R12, R10
	MOV.W	R1, R14
	ADD.W	#76, R14
	MOV.W	R1, R9
	ADD.W	#156, R9
	MOV.W	R14, R15
.L4:
	MOV.W	#-4, R7
	MOV.W	#2047, R8
	SUB	@R10+, R7 { SUBC	@R10+, R8
	MOV.W	R7, @R15
	MOV.W	R8, 2(R15)
	ADD.W	#4, R15
	CMP.W	R9, R15 { JNE	.L4
	MOV.W	#-4, R8
	MOV.B	#127, R9
	SUB	80(R12), R8 { SUBC	82(R12), R9
	MOV.W	R8, 156(R1)
	MOV.W	R9, 158(R1)
	MOV.B	#160, R12
	ADD.W	R1, R12
.L5:
	MOV.W	@R14+, R10
	MOV.W	@R14+, R11
	MOV.W	R10, R7
	MOV.W	R11, R8
	ADD	@R13+, R7 ; cy
	ADDC	@R13+, R8
	MOV.W	R7, -4(R14)
	MOV.W	R8, -2(R14)
	CMP.W	R12, R14 { JNE	.L5
	MOV.W	R1, R4
	ADD.W	#160, R4
	MOV.B	#84, R14
	MOV.W	R1, R13
	ADD.W	#76, R13
	MOV.W	R4, R12
	CALL	#memcpy
	MOV.W	240(R1), R12
	MOV.W	242(R1), R13
	MOV.B	#21, R14
	CALL	#__mspabi_srll
	ADD	160(R1), R12 ; cy
	MOV.W	R12, 2(R1)
	ADDC	162(R1), R13
	MOV.W	R13, 4(R1)
	MOV.B	#25, R14
	CALL	#__mspabi_srll
	ADD	164(R1), R12 ; cy
	MOV.W	R12, 14(R1)
	ADDC	166(R1), R13
	MOV.W	R13, 16(R1)
	MOV.B	#25, R14
	CALL	#__mspabi_srll
	ADD	168(R1), R12 ; cy
	MOV.W	R12, 18(R1)
	ADDC	170(R1), R13
	MOV.W	R13, 20(R1)
	MOV.B	#25, R14
	CALL	#__mspabi_srll
	ADD	172(R1), R12 ; cy
	MOV.W	R12, 22(R1)
	ADDC	174(R1), R13
	MOV.W	R13, 24(R1)
	MOV.B	#25, R14
	CALL	#__mspabi_srll
	ADD	176(R1), R12 ; cy
	MOV.W	R12, 26(R1)
	ADDC	178(R1), R13
	MOV.W	R13, 28(R1)
	MOV.B	#25, R14
	CALL	#__mspabi_srll
	ADD	180(R1), R12 ; cy
	MOV.W	R12, 30(R1)
	ADDC	182(R1), R13
	MOV.W	R13, 32(R1)
	MOV.B	#25, R14
	CALL	#__mspabi_srll
	ADD	184(R1), R12 ; cy
	MOV.W	R12, 34(R1)
	ADDC	186(R1), R13
	MOV.W	R13, 36(R1)
	MOV.B	#25, R14
	CALL	#__mspabi_srll
	ADD	188(R1), R12 ; cy
	MOV.W	R12, 38(R1)
	ADDC	190(R1), R13
	MOV.W	R13, 40(R1)
	MOV.B	#25, R14
	CALL	#__mspabi_srll
	ADD	192(R1), R12 ; cy
	MOV.W	R12, 42(R1)
	ADDC	194(R1), R13
	MOV.W	R13, 44(R1)
	MOV.B	#25, R14
	CALL	#__mspabi_srll
	ADD	196(R1), R12 ; cy
	MOV.W	R12, 46(R1)
	ADDC	198(R1), R13
	MOV.W	R13, 48(R1)
	MOV.B	#25, R14
	CALL	#__mspabi_srll
	ADD	200(R1), R12 ; cy
	MOV.W	R12, 50(R1)
	ADDC	202(R1), R13
	MOV.W	R13, 52(R1)
	MOV.B	#25, R14
	CALL	#__mspabi_srll
	ADD	204(R1), R12 ; cy
	MOV.W	R12, 54(R1)
	ADDC	206(R1), R13
	MOV.W	R13, 56(R1)
	MOV.B	#25, R14
	CALL	#__mspabi_srll
	ADD	208(R1), R12 ; cy
	MOV.W	R12, 58(R1)
	ADDC	210(R1), R13
	MOV.W	R13, 60(R1)
	MOV.B	#25, R14
	CALL	#__mspabi_srll
	ADD	212(R1), R12 ; cy
	MOV.W	R12, 62(R1)
	ADDC	214(R1), R13
	MOV.W	R13, 64(R1)
	MOV.B	#25, R14
	CALL	#__mspabi_srll
	ADD	216(R1), R12 ; cy
	MOV.W	R12, 66(R1)
	ADDC	218(R1), R13
	MOV.W	R13, 68(R1)
	MOV.B	#25, R14
	CALL	#__mspabi_srll
	ADD	220(R1), R12 ; cy
	MOV.W	R12, 70(R1)
	ADDC	222(R1), R13
	MOV.W	R13, 72(R1)
	MOV.B	#25, R14
	CALL	#__mspabi_srll
	MOV.W	R12, R8
	ADD	224(R1), R8 ; cy
	MOV.W	226(R1), R6
	ADDC	R13, R6
	MOV.W	R8, R12
	MOV.W	R6, R13
	MOV.B	#25, R14
	CALL	#__mspabi_srll
	ADD	228(R1), R12 ; cy
	MOV.W	R12, 6(R1)
	ADDC	230(R1), R13
	MOV.W	R13, 8(R1)
	MOV.B	#25, R14
	CALL	#__mspabi_srll
	MOV.W	R12, R7
	ADD	232(R1), R7 ; cy
	MOV.W	234(R1), R5
	ADDC	R13, R5
	MOV.W	R7, R12
	MOV.W	R5, R13
	MOV.B	#25, R14
	CALL	#__mspabi_srll
	ADD	236(R1), R12 ; cy
	MOV.W	R12, 10(R1)
	ADDC	238(R1), R13
	MOV.W	R13, 12(R1)
	MOV.W	2(R1), R9
	MOV.W	4(R1), R10
	AND.W	#511, R10
	AND.W	14(R1), R9
	AND.W	16(R1), R10
	MOV.W	18(R1), R12
	AND.W	R12, R9
	AND.W	20(R1), R10
	MOV.W	22(R1), R12
	AND.W	R12, R9
	AND.W	24(R1), R10
	MOV.W	26(R1), R12
	AND.W	R12, R9
	AND.W	28(R1), R10
	AND.W	R7, R9
	AND.W	R5, R10
	MOV.W	30(R1), R12
	AND.W	R12, R9
	AND.W	32(R1), R10
	MOV.W	34(R1), R12
	AND.W	R12, R9
	AND.W	36(R1), R10
	MOV.W	38(R1), R12
	AND.W	R12, R9
	AND.W	40(R1), R10
	MOV.W	42(R1), R12
	AND.W	R12, R9
	AND.W	44(R1), R10
	MOV.W	46(R1), R12
	AND.W	R12, R9
	AND.W	48(R1), R10
	MOV.W	50(R1), R12
	AND.W	R12, R9
	AND.W	52(R1), R10
	MOV.W	54(R1), R12
	AND.W	R12, R9
	AND.W	56(R1), R10
	MOV.W	58(R1), R12
	AND.W	R12, R9
	AND.W	60(R1), R10
	MOV.W	62(R1), R12
	AND.W	R12, R9
	AND.W	64(R1), R10
	MOV.W	66(R1), R12
	AND.W	R12, R9
	AND.W	68(R1), R10
	MOV.W	70(R1), R12
	AND.W	R12, R9
	AND.W	72(R1), R10
	AND.W	R8, R9
	AND.W	R6, R10
	MOV.W	6(R1), R12
	AND.W	R12, R9
	AND.W	8(R1), R10
	MOV.W	R10, 74(R1)
	MOV.W	240(R1), R10
	MOV.W	242(R1), R11
	AND.B	#31, R11
	MOV.W	10(R1), R12
	MOV.B	#25, R14
	MOV.W	R11, @R1
	CALL	#__mspabi_srll
	ADD	R12, R10 ; cy
	MOV.W	R10, 240(R1)
	MOV.W	@R1, R11
	ADDC	R13, R11
	MOV.W	R11, 242(R1)
	MOV.W	2(R1), R12
	BIS.W	14(R1), R12
	MOV.W	4(R1), R13
	BIS.W	16(R1), R13
	BIS.W	18(R1), R12
	BIS.W	20(R1), R13
	BIS.W	22(R1), R12
	BIS.W	24(R1), R13
	BIS.W	26(R1), R12
	BIS.W	28(R1), R13
	BIS.W	R7, R12
	BIS.W	R5, R13
	BIS.W	30(R1), R12
	BIS.W	32(R1), R13
	BIS.W	34(R1), R12
	BIS.W	36(R1), R13
	BIS.W	38(R1), R12
	BIS.W	40(R1), R13
	BIS.W	42(R1), R12
	BIS.W	44(R1), R13
	BIS.W	46(R1), R12
	BIS.W	48(R1), R13
	BIS.W	50(R1), R12
	BIS.W	52(R1), R13
	BIS.W	54(R1), R12
	BIS.W	56(R1), R13
	BIS.W	58(R1), R12
	BIS.W	60(R1), R13
	BIS.W	62(R1), R12
	BIS.W	64(R1), R13
	BIS.W	66(R1), R12
	BIS.W	68(R1), R13
	BIS.W	70(R1), R12
	BIS.W	72(R1), R13
	BIS.W	R12, R8
	BIS.W	R13, R6
	BIS.W	6(R1), R8
	BIS.W	8(R1), R6
	BIS.W	10(R1), R8
	BIS.W	12(R1), R6
	AND.W	#511, R6
	MOV.W	R10, R7
	MOV.W	R11, R5
	MOV.B	#84, R14
	MOV.B	#0, R13
	MOV.W	R4, R12
	CALL	#memset
	MOV.W	10(R1), R12
	AND.W	R12, R9
	MOV.W	74(R1), R10
	AND.W	12(R1), R10
	INV.W	R9
	XOR.W	#511, R10
	BIS.W	R9, R10
	MOV.W	R10, R12
	ADD.W	#-1, R12
	BIC.W	R10, R12
	MOV.W	R12, R13
	CLRC { RRC.W	R13
	CLRC { RRC.W	R13
	CLRC { RRC.W	R13
	CLRC { RRC.W	R13
	CLRC { RRC.W	R13
	CLRC { RRC.W	R13
	CLRC { RRC.W	R13
	CLRC { RRC.W	R13
	CLRC { RRC.W	R13
	CLRC { RRC.W	R13
	CLRC { RRC.W	R13
	CLRC { RRC.W	R13
	CLRC { RRC.W	R13
	CLRC { RRC.W	R13
	CLRC { RRC.W	R13
	MOV.W	R7, R14
	INV.W	R14
	MOV.W	R5, R12
	XOR.W	#31, R12
	BIS.W	R12, R14
	MOV.W	R14, R12
	ADD.W	#-1, R12
	BIC.W	R14, R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	AND.B	R13, R12
	BIS.W	R8, R7
	BIS.W	R5, R6
	BIS.W	R6, R7
	MOV.W	R7, R13
	ADD.W	#-1, R13
	BIC.W	R7, R13
	CLRC { RRC.W	R13
	CLRC { RRC.W	R13
	CLRC { RRC.W	R13
	CLRC { RRC.W	R13
	CLRC { RRC.W	R13
	CLRC { RRC.W	R13
	CLRC { RRC.W	R13
	CLRC { RRC.W	R13
	CLRC { RRC.W	R13
	CLRC { RRC.W	R13
	CLRC { RRC.W	R13
	CLRC { RRC.W	R13
	CLRC { RRC.W	R13
	CLRC { RRC.W	R13
	CLRC { RRC.W	R13
	BIS.B	R13, R12
	AND.B	#1, R12
	; start of epilogue
	ADD.W	#244, R1
	BR	#__mspabi_func_epilog_7
	.size	w1432_feequal, .-w1432_feequal
	.balign 2
	.global	w1432_scmov
	.type	w1432_scmov, @function
w1432_scmov:
; start of function
; framesize_regs:     14
; framesize_locals:   14
; framesize_outgoing: 0
; framesize:          28
; elim ap -> fp       16
; elim fp -> sp       14
; saved regs: R4 R5 R6 R7 R8 R9 R10
	; start of prologue
	PUSH	R10
	PUSH	R9
	PUSH	R8
	PUSH	R7
	PUSH	R6
	PUSH	R5
	PUSH	R4
	SUB.W	#14, R1
	; end of prologue
	MOV.W	R14, 12(R1)
	MOV.W	12(R1), R8
	MOV.W	R8, R9
	RRA.W	R9
	RRA.W	R9
	RRA.W	R9
	RRA.W	R9
	RRA.W	R9
	RRA.W	R9
	RRA.W	R9
	RRA.W	R9
	RRA.W	R9
	RRA.W	R9
	RRA.W	R9
	RRA.W	R9
	RRA.W	R9
	RRA.W	R9
	RRA.W	R9
	MOV.W	R8, R7
	ADD.W	#-1, R7
	MOV.W	R7, 8(R1)
	MOV.B	#1, R15
	CMP.W	#0, R8 { JNE	.L9
	MOV.B	#0, R15
.L9:
	MOV.W	R9, R10
	ADD.W	#-1, R10
	MOV.B	#1, R14
	CMP.W	#0, R9 { JNE	.L10
	MOV.B	#0, R14
.L10:
	ADD.W	R10, R15
	MOV.B	#1, R7
	CMP.W	R10, R15 { JLO	.L11
	MOV.B	#0, R7
.L11:
	BIS.W	R7, R14
	MOV.B	#1, R7
	CMP.W	R9, R10 { JLO	.L12
	MOV.B	#0, R7
.L12:
	ADD.W	R10, R14
	MOV.B	#1, R6
	CMP.W	R10, R14 { JLO	.L13
	MOV.B	#0, R6
.L13:
	BIS.W	R6, R7
	ADD.W	R10, R7
	MOV.W	R7, 4(R1)
	MOV.B	#0, R10
	SUB.W	R8, R10
	MOV.W	R10, 10(R1)
	MOV.B	#1, R7
	CMP.W	#0, R8 { JNE	.L14
	MOV.B	#0, R7
.L14:
	MOV.W	#0, R10 { SUB.W	R9, R10
	MOV.B	#1, R8
	CMP.W	#0, R9 { JNE	.L15
	MOV.B	#0, R8
.L15:
	MOV.W	R10, R9
	SUB.W	R7, R9
	MOV.W	R9, @R1
	MOV.B	#1, R9
	CMP.W	@R1, R10 { JLO	.L16
	MOV.B	#0, R9
.L16:
	BIS.W	R9, R8
	MOV.B	#1, R9
	CMP.W	#0, R10 { JNE	.L17
	MOV.B	#0, R9
.L17:
	MOV.W	R10, R7
	SUB.W	R8, R7
	MOV.W	R7, 2(R1)
	MOV.B	#1, R8
	CMP.W	R7, R10 { JLO	.L18
	MOV.B	#0, R8
.L18:
	BIS.W	R8, R9
	SUB.W	R9, R10
	MOV.W	R10, 6(R1)
	MOV.W	8(R1), R11
	AND.W	@R12, R11
	MOV.W	2(R12), R5
	AND.W	R15, R5
	MOV.W	4(R12), R7
	AND.W	R14, R7
	MOV.W	4(R1), R9
	AND.W	6(R12), R9
	MOV.W	10(R1), R4
	AND.W	@R13, R4
	MOV.W	@R1, R6
	AND.W	2(R13), R6
	MOV.W	2(R1), R8
	AND.W	4(R13), R8
	AND.W	6(R13), R10
	BIS.W	R4, R11
	MOV.W	R11, @R12
	BIS.W	R6, R5
	MOV.W	R5, 2(R12)
	BIS.W	R8, R7
	MOV.W	R7, 4(R12)
	BIS.W	R10, R9
	MOV.W	R9, 6(R12)
	MOV.W	8(R1), R11
	AND.W	8(R12), R11
	MOV.W	10(R12), R5
	AND.W	R15, R5
	MOV.W	12(R12), R7
	AND.W	R14, R7
	MOV.W	4(R1), R9
	AND.W	14(R12), R9
	MOV.W	10(R1), R4
	AND.W	8(R13), R4
	MOV.W	@R1, R6
	AND.W	10(R13), R6
	MOV.W	2(R1), R8
	AND.W	12(R13), R8
	MOV.W	6(R1), R10
	AND.W	14(R13), R10
	BIS.W	R4, R11
	MOV.W	R11, 8(R12)
	BIS.W	R6, R5
	MOV.W	R5, 10(R12)
	BIS.W	R8, R7
	MOV.W	R7, 12(R12)
	BIS.W	R10, R9
	MOV.W	R9, 14(R12)
	MOV.W	8(R1), R11
	AND.W	16(R12), R11
	MOV.W	18(R12), R5
	AND.W	R15, R5
	MOV.W	20(R12), R7
	AND.W	R14, R7
	MOV.W	4(R1), R9
	AND.W	22(R12), R9
	MOV.W	10(R1), R4
	AND.W	16(R13), R4
	MOV.W	@R1, R6
	AND.W	18(R13), R6
	MOV.W	2(R1), R8
	AND.W	20(R13), R8
	MOV.W	6(R1), R10
	AND.W	22(R13), R10
	BIS.W	R4, R11
	MOV.W	R11, 16(R12)
	BIS.W	R6, R5
	MOV.W	R5, 18(R12)
	BIS.W	R8, R7
	MOV.W	R7, 20(R12)
	BIS.W	R10, R9
	MOV.W	R9, 22(R12)
	MOV.W	8(R1), R11
	AND.W	24(R12), R11
	MOV.W	26(R12), R5
	AND.W	R15, R5
	MOV.W	28(R12), R7
	AND.W	R14, R7
	MOV.W	4(R1), R9
	AND.W	30(R12), R9
	MOV.W	10(R1), R4
	AND.W	24(R13), R4
	MOV.W	@R1, R6
	AND.W	26(R13), R6
	MOV.W	2(R1), R8
	AND.W	28(R13), R8
	MOV.W	6(R1), R10
	AND.W	30(R13), R10
	BIS.W	R4, R11
	MOV.W	R11, 24(R12)
	BIS.W	R6, R5
	MOV.W	R5, 26(R12)
	BIS.W	R8, R7
	MOV.W	R7, 28(R12)
	BIS.W	R10, R9
	MOV.W	R9, 30(R12)
	MOV.W	8(R1), R11
	AND.W	32(R12), R11
	MOV.W	34(R12), R5
	AND.W	R15, R5
	MOV.W	36(R12), R7
	AND.W	R14, R7
	MOV.W	4(R1), R9
	AND.W	38(R12), R9
	MOV.W	10(R1), R4
	AND.W	32(R13), R4
	MOV.W	@R1, R6
	AND.W	34(R13), R6
	MOV.W	2(R1), R8
	AND.W	36(R13), R8
	MOV.W	6(R1), R10
	AND.W	38(R13), R10
	BIS.W	R4, R11
	MOV.W	R11, 32(R12)
	BIS.W	R6, R5
	MOV.W	R5, 34(R12)
	BIS.W	R8, R7
	MOV.W	R7, 36(R12)
	BIS.W	R10, R9
	MOV.W	R9, 38(R12)
	MOV.W	8(R1), R11
	AND.W	40(R12), R11
	MOV.W	42(R12), R5
	AND.W	R15, R5
	MOV.W	44(R12), R7
	AND.W	R14, R7
	MOV.W	4(R1), R9
	AND.W	46(R12), R9
	MOV.W	10(R1), R4
	AND.W	40(R13), R4
	MOV.W	@R1, R6
	AND.W	42(R13), R6
	MOV.W	2(R1), R8
	AND.W	44(R13), R8
	MOV.W	6(R1), R10
	AND.W	46(R13), R10
	BIS.W	R4, R11
	MOV.W	R11, 40(R12)
	BIS.W	R6, R5
	MOV.W	R5, 42(R12)
	BIS.W	R8, R7
	MOV.W	R7, 44(R12)
	BIS.W	R10, R9
	MOV.W	R9, 46(R12)
	MOV.W	8(R1), R11
	AND.W	48(R12), R11
	MOV.W	50(R12), R5
	AND.W	R15, R5
	MOV.W	52(R12), R7
	AND.W	R14, R7
	MOV.W	4(R1), R9
	AND.W	54(R12), R9
	MOV.W	10(R1), R4
	AND.W	48(R13), R4
	MOV.W	@R1, R6
	AND.W	50(R13), R6
	MOV.W	2(R1), R8
	AND.W	52(R13), R8
	MOV.W	6(R1), R10
	AND.W	54(R13), R10
	BIS.W	R4, R11
	MOV.W	R11, 48(R12)
	BIS.W	R6, R5
	MOV.W	R5, 50(R12)
	BIS.W	R8, R7
	MOV.W	R7, 52(R12)
	BIS.W	R10, R9
	MOV.W	R9, 54(R12)
	MOV.W	8(R1), R4
	AND.W	56(R12), R4
	MOV.W	58(R12), R6
	AND.W	R15, R6
	MOV.W	60(R12), R8
	AND.W	R14, R8
	MOV.W	4(R1), R10
	AND.W	62(R12), R10
	MOV.W	10(R1), R5
	AND.W	56(R13), R5
	MOV.W	@R1, R7
	AND.W	58(R13), R7
	MOV.W	2(R1), R9
	AND.W	60(R13), R9
	MOV.W	6(R1), R11
	AND.W	62(R13), R11
	BIS.W	R5, R4
	MOV.W	R4, 56(R12)
	BIS.W	R7, R6
	MOV.W	R6, 58(R12)
	BIS.W	R9, R8
	MOV.W	R8, 60(R12)
	BIS.W	R11, R10
	MOV.W	R10, 62(R12)
	MOV.W	8(R1), R8
	AND.W	64(R12), R8
	AND.W	66(R12), R15
	AND.W	68(R12), R14
	MOV.W	4(R1), R7
	AND.W	70(R12), R7
	MOV.W	10(R1), R6
	AND.W	64(R13), R6
	MOV.W	@R1, R9
	AND.W	66(R13), R9
	MOV.W	2(R1), R10
	AND.W	68(R13), R10
	MOV.W	70(R13), R13
	AND.W	6(R1), R13
	BIS.W	R6, R8
	MOV.W	R8, 64(R12)
	BIS.W	R9, R15
	MOV.W	R15, 66(R12)
	BIS.W	R10, R14
	MOV.W	R14, 68(R12)
	BIS.W	R13, R7
	MOV.W	R7, 70(R12)
	; start of epilogue
	ADD.W	#14, R1
	BR	#__mspabi_func_epilog_7
	.size	w1432_scmov, .-w1432_scmov
	.balign 2
	.global	w1432_memczero
	.type	w1432_memczero, @function
w1432_memczero:
; start of function
; framesize_regs:     8
; framesize_locals:   2
; framesize_outgoing: 0
; framesize:          10
; elim ap -> fp       10
; elim fp -> sp       2
; saved regs: R7 R8 R9 R10
	; start of prologue
	PUSH	R10
	PUSH	R9
	PUSH	R8
	PUSH	R7
	SUB.W	#2, R1
	; end of prologue
	MOV.W	R14, @R1
	MOV.W	@R1, R15
	AND	#0xff, R15
	CMP.W	#0, R13 { JEQ	.L19
	ADD.B	#-1, R15
	MOV.W	R12, R14
	AND.B	#1, R14
	MOV.W	R13, R9
	ADD.W	#-1, R9
	MOV.B	#1, R7
	CMP.W	R9, R7 { JHS	.L21
	CMP.W	#0, R14 { JEQ	.L27
	AND.B	R15, @R12
	MOV.W	R12, R8
	ADD.W	#1, R8
.L22:
	MOV.W	R13, R10 { SUB.W	R14, R10
	ADD.W	R14, R12
	MOV.B	R15, R11
	MOV.W	R15, R13
	RLA.W	R13
	RLA.W	R13
	RLA.W	R13
	RLA.W	R13
	RLA.W	R13
	RLA.W	R13
	RLA.W	R13
	RLA.W	R13
	BIS.W	R13, R11
	MOV.W	R12, R13
	MOV.W	R10, R14
	BIC.W	#1, R14
	ADD.W	R12, R14
.L23:
	MOV.W	@R13+, R7
	AND.W	R11, R7
	MOV.W	R7, @R12
	ADD.W	#2, R12
	CMP.W	R12, R14 { JNE	.L23
	MOV.W	R10, R14
	BIC.W	#1, R14
	MOV.W	R8, R12
	ADD.W	R14, R12
	MOV.W	R9, R13 { SUB.W	R14, R13
	CMP.W	R14, R10 { JEQ	.L19
.L21:
	AND.B	R15, @R12
	CMP.W	#1, R13 { JEQ	.L19
	AND.B	R15, 1(R12)
.L19:
	; start of epilogue
	ADD.W	#2, R1
	BR	#__mspabi_func_epilog_4
.L27:
	MOV.W	R13, R9
	MOV.W	R12, R8
	BR	#.L22
	.size	w1432_memczero, .-w1432_memczero
	.balign 2
	.global	w1432_ok
	.type	w1432_ok, @function
w1432_ok:
; start of function
; framesize_regs:     10
; framesize_locals:   0
; framesize_outgoing: 0
; framesize:          10
; elim ap -> fp       12
; elim fp -> sp       0
; saved regs: R6 R7 R8 R9 R10
	; start of prologue
	PUSH	R10
	PUSH	R9
	PUSH	R8
	PUSH	R7
	PUSH	R6
	; end of prologue
	MOV.W	R12, R7
	MOV.W	R13, R6
	MOV.W	8(R14), R8
	BIS.W	16(R14), R8
	MOV.W	10(R14), R9
	BIS.W	18(R14), R9
	MOV.W	12(R14), R10
	BIS.W	20(R14), R10
	MOV.W	14(R14), R11
	BIS.W	22(R14), R11
	BIS.W	24(R14), R8
	BIS.W	26(R14), R9
	BIS.W	28(R14), R10
	BIS.W	30(R14), R11
	BIS.W	@R14, R8
	BIS.W	2(R14), R9
	BIS.W	4(R14), R10
	BIS.W	6(R14), R11
	BIS.W	32(R14), R8
	BIS.W	34(R14), R9
	BIS.W	36(R14), R10
	BIS.W	38(R14), R11
	BIS.W	40(R14), R8
	BIS.W	42(R14), R9
	BIS.W	44(R14), R10
	BIS.W	46(R14), R11
	BIS.W	48(R14), R8
	BIS.W	50(R14), R9
	BIS.W	52(R14), R10
	BIS.W	54(R14), R11
	BIS.W	56(R14), R8
	BIS.W	58(R14), R9
	BIS.W	60(R14), R10
	BIS.W	62(R14), R11
	BIS.W	64(R14), R8
	BIS.W	66(R14), R9
	BIS.W	68(R14), R10
	BIS.W	70(R14), R11
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	BIS.W	R12, R8
	BIS.W	R13, R9
	BIS.W	R8, R9
	MOV.W	#0, R12 { SUB.W	R9, R12
	BIS.W	R12, R9
	BIS.W	R6, R7
	MOV.W	R7, R12
	ADD.W	#-1, R12
	BIC.W	R7, R12
	AND.W	R9, R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	; start of epilogue
	BR	#__mspabi_func_epilog_5
	.size	w1432_ok, .-w1432_ok
	.balign 2
	.global	w1432_r_eq
	.type	w1432_r_eq, @function
w1432_r_eq:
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
	MOV.W	R12, R14
	MOV.W	R13, R12
	BIS.W	R14, R12
	BIT.W	#1, R12 { JNE	.L34
	MOV.W	R13, R11
	ADD.W	#66, R11
	MOV.B	#0, R12
.L35:
	MOV.W	@R14+, R15
	XOR.W	@R13+, R15
	BIS.W	R15, R12
	CMP.W	R11, R13 { JNE	.L35
	MOV.W	R12, R13
	CLRC { RRC.W	R13
	CLRC { RRC.W	R13
	CLRC { RRC.W	R13
	CLRC { RRC.W	R13
	CLRC { RRC.W	R13
	CLRC { RRC.W	R13
	CLRC { RRC.W	R13
	CLRC { RRC.W	R13
	BIS.B	R13, R12
	AND	#0xff, R12
.L38:
	ADD.W	#-1, R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	CLRC { RRC.W	R12
	; start of epilogue
	RET
.L34:
	MOV.W	R14, R11
	ADD.W	#66, R11
	MOV.B	#0, R12
.L37:
	MOV.B	@R14+, R15
	XOR.B	@R13+, R15
	BIS.B	R15, R12
	AND	#0xff, R12
	CMP.W	R14, R11 { JNE	.L37
	BR	#.L38
	.size	w1432_r_eq, .-w1432_r_eq
	.ident	"GCC: (Mitto Systems Limited - msp430-gcc 9.3.1.11) 9.3.1"
	.mspabi_attribute 4, 1
	.mspabi_attribute 6, 1
	.mspabi_attribute 8, 1
	.gnu_attribute 4, 1
