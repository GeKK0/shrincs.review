// msp430-elf-gcc -mmcu=msp430g2553 -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/include -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/src -I/home/marian/.hermes/cache/scratch/w1373/repo/src -S -o - probe.c -O2
// compiler: msp430-elf-gcc (Mitto Systems Limited - msp430-gcc 9.3.1.11) 9.3.1
// source: rbitcoin-org/libsecp521r1 @ 5576d1da62415864b2046e0e208ad63f89d95258, unmodified p521/src/scalar_impl.h via probe.c
	.file	"probe.c"
.text
	.balign 2
	.type	p521_sc_gte_n, @function
p521_sc_gte_n:
; start of function
; framesize_regs:     14
; framesize_locals:   22
; framesize_outgoing: 0
; framesize:          36
; elim ap -> fp       16
; elim fp -> sp       22
; saved regs: R4 R5 R6 R7 R8 R9 R10
	; start of prologue
	PUSH	R10
	PUSH	R9
	PUSH	R8
	PUSH	R7
	PUSH	R6
	PUSH	R5
	PUSH	R4
	SUB.W	#22, R1
	; end of prologue
	MOV.W	R12, @R1
	MOV.W	#p521_sc_n+8, R5
	MOV.W	#25609, 4(R1)
	MOV.W	#-28360, 6(R1)
	MOV.W	#-18658, 16(R1)
	MOV.W	#-17553, 18(R1)
	MOV.B	#0, R12
	MOV.B	#0, R13
	MOV.B	#0, R14
	MOV.B	#0, R15
	MOV.B	#1, R4
	BR	#.L23
.L25:
	MOV.W	@R5, 4(R1)
	MOV.W	2(R5), 6(R1)
	MOV.W	4(R5), 16(R1)
	MOV.W	6(R5), 18(R1)
	ADD.W	#8, R5
.L23:
	MOV.W	@R1, R10
	MOV.W	@R10, R6
	MOV.W	2(R10), R7
	MOV.W	4(R10), 2(R1)
	MOV.W	6(R10), 8(R1)
	ADD.W	#8, R10
	MOV.W	R10, @R1
	ADD.W	4(R1), R12
	MOV.W	R4, R11
	CMP.W	4(R1), R12 { JLO	.L2
	MOV.B	#0, R11
.L2:
	MOV.W	6(R1), R9
	ADD.W	R13, R9
	MOV.B	#1, R13
	CMP.W	6(R1), R9 { JLO	.L3
	MOV.B	#0, R13
.L3:
	ADD.W	R9, R11
	MOV.W	R4, R10
	CMP.W	R9, R11 { JLO	.L4
	MOV.B	#0, R10
.L4:
	BIS.W	R10, R13
	MOV.B	#0, R10
	ADD.W	R14, R13
	MOV.W	R4, R9
	CMP.W	R14, R13 { JLO	.L6
	MOV.B	#0, R9
.L6:
	BIS.W	R9, R10
	ADD.W	R10, R15
	MOV.W	R6, R8 { SUB.W	R12, R8
	MOV.W	R4, R10
	CMP.W	R8, R6 { JLO	.L7
	MOV.B	#0, R10
.L7:
	MOV.W	R7, R12 { SUB.W	R11, R12
	MOV.B	#1, R14
	CMP.W	R12, R7 { JLO	.L8
	MOV.B	#0, R14
.L8:
	MOV.W	R12, R9 { SUB.W	R10, R9
	MOV.W	R4, R10
	CMP.W	R9, R12 { JLO	.L9
	MOV.B	#0, R10
.L9:
	BIS.W	R10, R14
	MOV.W	#0, R11 { SUB.W	R13, R11
	MOV.B	#1, R12
	CMP.W	#0, R13 { JNE	.L10
	MOV.B	#0, R12
.L10:
	MOV.W	R11, R10 { SUB.W	R14, R10
	MOV.W	R4, R13
	CMP.W	R10, R11 { JLO	.L11
	MOV.B	#0, R13
.L11:
	BIS.W	R13, R12
	MOV.W	#0, R11 { SUB.W	R15, R11
	SUB.W	R12, R11
	MOV.B	#63, R12
	CALL	#__mspabi_srall
	MOV.W	R12, 10(R1)
	MOV.W	R13, 12(R1)
	MOV.W	R14, 14(R1)
	MOV.W	R15, 20(R1)
	MOV.W	R6, R8
	MOV.W	R7, R9
	MOV.W	2(R1), R10
	MOV.W	8(R1), R11
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	R12, 2(R1)
	MOV.W	R13, R6
	MOV.W	R14, R7
	MOV.W	R15, 8(R1)
	MOV.W	4(R1), R8
	MOV.W	6(R1), R9
	MOV.W	16(R1), R10
	MOV.W	18(R1), R11
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	R15, R9
	MOV.W	2(R1), R8
	SUB.W	R12, R8
	MOV.W	R4, R15
	CMP.W	R8, 2(R1) { JLO	.L12
	MOV.B	#0, R15
.L12:
	MOV.W	R6, R12 { SUB.W	R13, R12
	MOV.B	#1, R10
	CMP.W	R12, R6 { JLO	.L13
	MOV.B	#0, R10
.L13:
	MOV.W	R12, R13 { SUB.W	R15, R13
	MOV.W	R4, R15
	CMP.W	R13, R12 { JLO	.L14
	MOV.B	#0, R15
.L14:
	BIS.W	R15, R10
	MOV.W	R7, R15 { SUB.W	R14, R15
	MOV.B	#1, R14
	CMP.W	R15, R7 { JLO	.L15
	MOV.B	#0, R14
.L15:
	MOV.W	R15, R12 { SUB.W	R10, R12
	MOV.W	R4, R10
	CMP.W	R12, R15 { JLO	.L16
	MOV.B	#0, R10
.L16:
	BIS.W	R10, R14
	MOV.W	8(R1), R15
	SUB.W	R9, R15
	SUB.W	R14, R15
	ADD.W	10(R1), R8
	MOV.W	R4, R9
	CMP.W	10(R1), R8 { JLO	.L17
	MOV.B	#0, R9
.L17:
	ADD.W	12(R1), R13
	MOV.B	#1, R10
	CMP.W	12(R1), R13 { JLO	.L18
	MOV.B	#0, R10
.L18:
	ADD.W	R13, R9
	MOV.W	R4, R14
	CMP.W	R13, R9 { JLO	.L19
	MOV.B	#0, R14
.L19:
	BIS.W	R14, R10
	ADD.W	14(R1), R12
	MOV.B	#1, R11
	CMP.W	14(R1), R12 { JLO	.L20
	MOV.B	#0, R11
.L20:
	ADD.W	R12, R10
	MOV.W	R4, R13
	CMP.W	R12, R10 { JLO	.L21
	MOV.B	#0, R13
.L21:
	BIS.W	R13, R11
	ADD.W	20(R1), R15
	ADD.W	R15, R11
	MOV.B	#63, R12
	CALL	#__mspabi_srlll
	MOV.W	#p521_sc_n+72, R10
	CMP.W	R5, R10 { JNE	.L25
	MOV.B	#1, R13
	SUB.W	R12, R13
	MOV.W	R13, R12
	; start of epilogue
	ADD.W	#22, R1
	BR	#__mspabi_func_epilog_7
	.size	p521_sc_gte_n, .-p521_sc_gte_n
	.balign 2
	.type	p521_sc_csub_n, @function
p521_sc_csub_n:
; start of function
; framesize_regs:     14
; framesize_locals:   50
; framesize_outgoing: 0
; framesize:          64
; elim ap -> fp       16
; elim fp -> sp       50
; saved regs: R4 R5 R6 R7 R8 R9 R10
	; start of prologue
	PUSH	R10
	PUSH	R9
	PUSH	R8
	PUSH	R7
	PUSH	R6
	PUSH	R5
	PUSH	R4
	SUB.W	#50, R1
	; end of prologue
	MOV.W	R14, 48(R1)
	MOV.W	48(R1), R10
	MOV.W	R10, R15
	RRA.W	R15
	RRA.W	R15
	RRA.W	R15
	RRA.W	R15
	RRA.W	R15
	RRA.W	R15
	RRA.W	R15
	RRA.W	R15
	RRA.W	R15
	RRA.W	R15
	RRA.W	R15
	RRA.W	R15
	RRA.W	R15
	RRA.W	R15
	RRA.W	R15
	MOV.B	#0, R7
	SUB.W	R10, R7
	MOV.W	R7, 44(R1)
	MOV.B	#1, R9
	CMP.W	#0, R10 { JNE	.L27
	MOV.B	#0, R9
.L27:
	MOV.W	#0, R14 { SUB.W	R15, R14
	MOV.B	#1, R8
	CMP.W	#0, R15 { JNE	.L28
	MOV.B	#0, R8
.L28:
	MOV.W	R14, R7
	SUB.W	R9, R7
	MOV.W	R7, 32(R1)
	MOV.B	#1, R9
	CMP.W	R7, R14 { JLO	.L29
	MOV.B	#0, R9
.L29:
	BIS.W	R9, R8
	MOV.B	#1, R9
	CMP.W	#0, R14 { JNE	.L30
	MOV.B	#0, R9
.L30:
	MOV.W	R14, R7
	SUB.W	R8, R7
	MOV.W	R7, 34(R1)
	MOV.B	#1, R8
	CMP.W	R7, R14 { JLO	.L31
	MOV.B	#0, R8
.L31:
	BIS.W	R8, R9
	SUB.W	R9, R14
	MOV.W	R14, 40(R1)
	MOV.W	R10, R7
	ADD.W	#-1, R7
	MOV.W	R7, 46(R1)
	MOV.B	#1, R8
	CMP.W	#0, R10 { JNE	.L32
	MOV.B	#0, R8
.L32:
	MOV.W	R15, R14
	ADD.W	#-1, R14
	MOV.B	#1, R9
	CMP.W	#0, R15 { JNE	.L33
	MOV.B	#0, R9
.L33:
	ADD.W	R14, R8
	MOV.W	R8, 36(R1)
	MOV.B	#1, R10
	CMP.W	R14, R8 { JLO	.L34
	MOV.B	#0, R10
.L34:
	BIS.W	R10, R9
	MOV.B	#1, R10
	CMP.W	R15, R14 { JLO	.L35
	MOV.B	#0, R10
.L35:
	ADD.W	R14, R9
	MOV.W	R9, 38(R1)
	MOV.B	#1, R15
	CMP.W	R14, R9 { JLO	.L36
	MOV.B	#0, R15
.L36:
	BIS.W	R15, R10
	ADD.W	R14, R10
	MOV.W	R10, 42(R1)
	MOV.W	R13, 6(R1)
	MOV.W	R12, 4(R1)
	MOV.W	#p521_sc_n+8, 2(R1)
	MOV.W	#25609, R10
	MOV.W	#-28360, @R1
	MOV.W	#-18658, 26(R1)
	MOV.W	#-17553, 28(R1)
	MOV.B	#0, R6
	MOV.W	#0, 8(R1)
	MOV.B	#0, R7
	MOV.W	#0, 10(R1)
	MOV.B	#1, R5
	MOV.W	R10, R4
	BR	#.L58
.L59:
	MOV.W	2(R1), R14
	MOV.W	@R14, R4
	MOV.W	2(R14), @R1
	MOV.W	4(R14), 26(R1)
	MOV.W	6(R14), 28(R1)
	ADD.W	#8, R14
	MOV.W	R14, 2(R1)
.L58:
	MOV.W	6(R1), R8
	MOV.W	@R8, 12(R1)
	MOV.W	2(R8), 14(R1)
	MOV.W	4(R8), 20(R1)
	MOV.W	6(R8), 22(R1)
	ADD.W	#8, R8
	MOV.W	R8, 6(R1)
	ADD.W	R4, R6
	MOV.W	R5, R14
	CMP.W	R4, R6 { JLO	.L37
	MOV.B	#0, R14
.L37:
	MOV.W	@R1, R13
	ADD.W	8(R1), R13
	MOV.B	#1, R10
	CMP.W	@R1, R13 { JLO	.L38
	MOV.B	#0, R10
.L38:
	ADD.W	R13, R14
	MOV.W	R5, R12
	CMP.W	R13, R14 { JLO	.L39
	MOV.B	#0, R12
.L39:
	BIS.W	R12, R10
	MOV.B	#0, R15
	ADD.W	R7, R10
	MOV.W	R5, R12
	CMP.W	R7, R10 { JLO	.L41
	MOV.B	#0, R12
.L41:
	BIS.W	R12, R15
	ADD.W	10(R1), R15
	MOV.W	12(R1), R7
	SUB.W	R6, R7
	MOV.W	R7, 18(R1)
	MOV.W	R5, R9
	CMP.W	R7, 12(R1) { JLO	.L42
	MOV.B	#0, R9
.L42:
	MOV.W	14(R1), R12
	SUB.W	R14, R12
	MOV.B	#1, R13
	CMP.W	R12, 14(R1) { JLO	.L43
	MOV.B	#0, R13
.L43:
	MOV.W	R12, R7
	SUB.W	R9, R7
	MOV.W	R7, 16(R1)
	MOV.W	R5, R14
	CMP.W	R7, R12 { JLO	.L44
	MOV.B	#0, R14
.L44:
	BIS.W	R14, R13
	MOV.W	#0, R14 { SUB.W	R10, R14
	MOV.B	#1, R12
	CMP.W	#0, R10 { JNE	.L45
	MOV.B	#0, R12
.L45:
	MOV.W	R14, R7
	SUB.W	R13, R7
	MOV.W	R7, 8(R1)
	MOV.W	R5, R13
	CMP.W	R7, R14 { JLO	.L46
	MOV.B	#0, R13
.L46:
	BIS.W	R13, R12
	MOV.W	#0, R13 { SUB.W	R15, R13
	SUB.W	R12, R13
	MOV.W	R13, 24(R1)
	MOV.W	12(R1), R8
	MOV.W	14(R1), R9
	MOV.W	20(R1), R10
	MOV.W	22(R1), R11
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	R12, 10(R1)
	MOV.W	R13, R6
	MOV.W	R14, R7
	MOV.W	R15, 30(R1)
	MOV.W	R4, R8
	MOV.W	@R1, R9
	MOV.W	26(R1), R10
	MOV.W	28(R1), R11
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	10(R1), R8
	SUB.W	R12, R8
	MOV.W	R8, @R1
	MOV.W	R5, R10
	CMP.W	R8, 10(R1) { JLO	.L47
	MOV.B	#0, R10
.L47:
	MOV.W	R6, R12 { SUB.W	R13, R12
	MOV.B	#1, R13
	CMP.W	R12, R6 { JLO	.L48
	MOV.B	#0, R13
.L48:
	MOV.W	R12, R6 { SUB.W	R10, R6
	MOV.W	R5, R10
	CMP.W	R6, R12 { JLO	.L49
	MOV.B	#0, R10
.L49:
	BIS.W	R10, R13
	MOV.W	R7, R10 { SUB.W	R14, R10
	MOV.B	#1, R12
	CMP.W	R10, R7 { JLO	.L50
	MOV.B	#0, R12
.L50:
	MOV.W	R10, R7 { SUB.W	R13, R7
	MOV.W	R5, R13
	CMP.W	R7, R10 { JLO	.L51
	MOV.B	#0, R13
.L51:
	BIS.W	R13, R12
	MOV.W	30(R1), R4
	SUB.W	R15, R4
	SUB.W	R12, R4
	MOV.W	18(R1), R8
	MOV.W	16(R1), R9
	MOV.W	8(R1), R10
	MOV.W	24(R1), R11
	MOV.B	#63, R12
	CALL	#__mspabi_srall
	MOV.W	@R1, R8
	ADD.W	R12, R8
	MOV.W	R5, R9
	CMP.W	@R1, R8 { JLO	.L52
	MOV.B	#0, R9
.L52:
	ADD.W	R6, R13
	MOV.B	#1, R10
	CMP.W	R6, R13 { JLO	.L53
	MOV.B	#0, R10
.L53:
	ADD.W	R13, R9
	MOV.W	R5, R12
	CMP.W	R13, R9 { JLO	.L54
	MOV.B	#0, R12
.L54:
	BIS.W	R12, R10
	ADD.W	R7, R14
	MOV.B	#1, R12
	CMP.W	R7, R14 { JLO	.L55
	MOV.B	#0, R12
.L55:
	ADD.W	R14, R10
	MOV.W	R5, R13
	CMP.W	R14, R10 { JLO	.L56
	MOV.B	#0, R13
.L56:
	BIS.W	R13, R12
	ADD.W	R15, R4
	ADD.W	R12, R4
	MOV.W	R4, R11
	MOV.B	#63, R12
	CALL	#__mspabi_srlll
	MOV.W	R12, R6
	MOV.W	R13, 8(R1)
	MOV.W	R14, R7
	MOV.W	R15, 10(R1)
	MOV.W	R4, R11
	MOV.B	#32, R12
	CALL	#__mspabi_sllll
	BIS.W	18(R1), R12
	BIS.W	16(R1), R13
	AND.W	44(R1), R12
	AND.W	32(R1), R13
	AND.W	34(R1), R14
	AND.W	40(R1), R15
	MOV.W	12(R1), R9
	AND.W	46(R1), R9
	MOV.W	14(R1), R10
	AND.W	36(R1), R10
	MOV.W	20(R1), R11
	AND.W	38(R1), R11
	MOV.W	R11, R4
	MOV.W	22(R1), R8
	AND.W	42(R1), R8
	BIS.W	R9, R12
	MOV.W	4(R1), R11
	MOV.W	R12, @R11
	BIS.W	R10, R13
	MOV.W	R13, 2(R11)
	BIS.W	R4, R14
	MOV.W	R14, 4(R11)
	BIS.W	R8, R15
	MOV.W	R15, 6(R11)
	ADD.W	#8, R11
	MOV.W	R11, 4(R1)
	MOV.W	#p521_sc_n+72, R12
	CMP.W	2(R1), R12 { JNE	.L59
	; start of epilogue
	ADD.W	#50, R1
	BR	#__mspabi_func_epilog_7
	.size	p521_sc_csub_n, .-p521_sc_csub_n
	.balign 2
	.global	w1432_subb
	.type	w1432_subb, @function
w1432_subb:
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
	MOV.W	R12, 2(R1)
	MOV.W	R13, 4(R1)
	MOV.W	36(R1), R8
	MOV.W	38(R1), R9
	MOV.W	40(R1), R10
	MOV.W	42(R1), R11
	MOV.W	44(R1), R4
	MOV.W	46(R1), 12(R1)
	MOV.W	48(R1), 14(R1)
	MOV.W	50(R1), 16(R1)
	MOV.W	52(R1), R6
	MOV.W	54(R1), @R1
	MOV.W	56(R1), 6(R1)
	MOV.W	58(R1), 10(R1)
	MOV.W	R8, R14 { SUB.W	R4, R14
	MOV.B	#1, R7
	CMP.W	R14, R8 { JLO	.L61
	MOV.B	#0, R7
.L61:
	MOV.W	R9, R15 { SUB.W	12(R1), R15
	MOV.B	#1, R12
	CMP.W	R15, R9 { JLO	.L62
	MOV.B	#0, R12
.L62:
	MOV.W	R15, R13 { SUB.W	R7, R13
	MOV.B	#1, R7
	CMP.W	R13, R15 { JLO	.L63
	MOV.B	#0, R7
.L63:
	BIS.W	R7, R12
	MOV.B	#0, R15
	MOV.W	#0, R7 { SUB.W	R12, R7
	MOV.B	#1, R5
	CMP.W	#0, R12 { JNE	.L65
	MOV.B	#0, R5
.L65:
	BIS.W	R5, R15
	MOV.W	#0, R12 { SUB.W	R15, R12
	MOV.W	R14, R15
	SUB.W	R6, R15
	MOV.W	R15, 8(R1)
	MOV.B	#1, R15
	CMP.W	8(R1), R14 { JLO	.L66
	MOV.B	#0, R15
.L66:
	MOV.W	R13, R6 { SUB.W	@R1, R6
	MOV.B	#1, R14
	CMP.W	R6, R13 { JLO	.L67
	MOV.B	#0, R14
.L67:
	MOV.W	R6, R13
	SUB.W	R15, R13
	MOV.W	R13, @R1
	MOV.B	#1, R13
	CMP.W	@R1, R6 { JLO	.L68
	MOV.B	#0, R13
.L68:
	BIS.W	R13, R14
	MOV.W	R7, R15 { SUB.W	6(R1), R15
	MOV.B	#1, R13
	CMP.W	R15, R7 { JLO	.L69
	MOV.B	#0, R13
.L69:
	MOV.W	R15, R6
	SUB.W	R14, R6
	MOV.W	R6, 6(R1)
	MOV.B	#1, R14
	CMP.W	R6, R15 { JLO	.L70
	MOV.B	#0, R14
.L70:
	BIS.W	R14, R13
	SUB.W	10(R1), R12
	SUB.W	R13, R12
	MOV.W	R12, 10(R1)
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	R12, R7
	MOV.W	R13, R5
	MOV.W	R14, R6
	MOV.W	R15, 18(R1)
	MOV.W	R4, R8
	MOV.W	12(R1), R9
	MOV.W	14(R1), R10
	MOV.W	16(R1), R11
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	R7, R4 { SUB.W	R12, R4
	MOV.B	#1, R10
	CMP.W	R4, R7 { JLO	.L71
	MOV.B	#0, R10
.L71:
	MOV.W	R5, R12 { SUB.W	R13, R12
	MOV.B	#1, R13
	CMP.W	R12, R5 { JLO	.L72
	MOV.B	#0, R13
.L72:
	MOV.W	R12, R5 { SUB.W	R10, R5
	MOV.B	#1, R10
	CMP.W	R5, R12 { JLO	.L73
	MOV.B	#0, R10
.L73:
	BIS.W	R10, R13
	MOV.W	R6, R10 { SUB.W	R14, R10
	MOV.B	#1, R12
	CMP.W	R10, R6 { JLO	.L74
	MOV.B	#0, R12
.L74:
	MOV.W	R10, R6 { SUB.W	R13, R6
	MOV.B	#1, R13
	CMP.W	R6, R10 { JLO	.L75
	MOV.B	#0, R13
.L75:
	BIS.W	R13, R12
	MOV.W	18(R1), R7
	SUB.W	R15, R7
	SUB.W	R12, R7
	MOV.W	8(R1), R8
	MOV.W	@R1, R9
	MOV.W	6(R1), R10
	MOV.W	10(R1), R11
	MOV.B	#63, R12
	CALL	#__mspabi_srall
	MOV.W	R4, R8
	ADD.W	R12, R8
	MOV.B	#1, R9
	CMP.W	R4, R8 { JLO	.L76
	MOV.B	#0, R9
.L76:
	ADD.W	R5, R13
	MOV.B	#1, R10
	CMP.W	R5, R13 { JLO	.L77
	MOV.B	#0, R10
.L77:
	ADD.W	R13, R9
	MOV.B	#1, R12
	CMP.W	R13, R9 { JLO	.L78
	MOV.B	#0, R12
.L78:
	BIS.W	R12, R10
	ADD.W	R6, R14
	MOV.B	#1, R12
	CMP.W	R6, R14 { JLO	.L79
	MOV.B	#0, R12
.L79:
	ADD.W	R14, R10
	MOV.B	#1, R13
	CMP.W	R14, R10 { JLO	.L80
	MOV.B	#0, R13
.L80:
	BIS.W	R13, R12
	ADD.W	R15, R7
	ADD.W	R12, R7
	MOV.W	R7, R11
	MOV.B	#32, R12
	CALL	#__mspabi_sllll
	BIS.W	8(R1), R12
	MOV.W	2(R1), R6
	MOV.W	R12, @R6
	BIS.W	@R1, R13
	MOV.W	R13, 2(R6)
	MOV.W	R14, 4(R6)
	MOV.W	R15, 6(R6)
	MOV.W	R7, R11
	MOV.B	#63, R12
	CALL	#__mspabi_srlll
	MOV.W	4(R1), R7
	MOV.W	R12, @R7
	MOV.W	R13, 2(R7)
	MOV.W	R14, 4(R7)
	MOV.W	R15, 6(R7)
	; start of epilogue
	ADD.W	#20, R1
	BR	#__mspabi_func_epilog_7
	.size	w1432_subb, .-w1432_subb
	.balign 2
	.global	w1432_gte
	.type	w1432_gte, @function
w1432_gte:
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
	CALL	#p521_sc_gte_n
	; start of epilogue
	RET
	.size	w1432_gte, .-w1432_gte
	.balign 2
	.global	w1432_csub
	.type	w1432_csub, @function
w1432_csub:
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
	CALL	#p521_sc_csub_n
	; start of epilogue
	RET
	.size	w1432_csub, .-w1432_csub
	.balign 2
	.global	w1432_sadd
	.type	w1432_sadd, @function
w1432_sadd:
; start of function
; framesize_regs:     14
; framesize_locals:   102
; framesize_outgoing: 0
; framesize:          116
; elim ap -> fp       16
; elim fp -> sp       102
; saved regs: R4 R5 R6 R7 R8 R9 R10
	; start of prologue
	PUSH	R10
	PUSH	R9
	PUSH	R8
	PUSH	R7
	PUSH	R6
	PUSH	R5
	PUSH	R4
	SUB.W	#102, R1
	; end of prologue
	MOV.W	R12, 28(R1)
	MOV.W	R13, 8(R1)
	MOV.W	R14, 6(R1)
	MOV.W	R1, R7
	ADD.W	#30, R7
	MOV.W	R7, @R1
	MOV.W	R7, 2(R1)
	ADD.W	#72, R7
	MOV.W	R7, 26(R1)
	MOV.B	#0, R6
	MOV.B	#0, R5
	MOV.W	#0, 10(R1)
	MOV.W	#0, 12(R1)
	MOV.B	#1, R4
	MOV.W	R6, R12
.L104:
	MOV.W	8(R1), R7
	MOV.W	@R7, R8
	MOV.W	2(R7), R9
	MOV.W	4(R7), R10
	MOV.W	6(R7), R11
	ADD.W	#8, R7
	MOV.W	R7, 8(R1)
	MOV.W	6(R1), R7
	MOV.W	@R7, 4(R1)
	MOV.W	2(R7), 18(R1)
	MOV.W	4(R7), 20(R1)
	MOV.W	6(R7), 22(R1)
	ADD.W	#8, R7
	MOV.W	R7, 6(R1)
	MOV.W	4(R1), R13
	ADD.W	R8, R13
	MOV.W	R4, R14
	CMP.W	R8, R13 { JLO	.L84
	MOV.B	#0, R14
.L84:
	MOV.W	18(R1), R15
	ADD.W	R9, R15
	MOV.B	#1, R7
	CMP.W	R9, R15 { JLO	.L85
	MOV.B	#0, R7
.L85:
	ADD.W	R15, R14
	MOV.W	R4, R6
	CMP.W	R15, R14 { JLO	.L86
	MOV.B	#0, R6
.L86:
	BIS.W	R6, R7
	ADD.W	R13, R12
	MOV.W	R12, 16(R1)
	MOV.W	R4, R15
	CMP.W	R13, R12 { JLO	.L89
	MOV.B	#0, R15
.L89:
	MOV.W	R14, R13
	ADD.W	R5, R13
	MOV.B	#1, R12
	CMP.W	R14, R13 { JLO	.L90
	MOV.B	#0, R12
.L90:
	ADD.W	R13, R15
	MOV.W	R15, 14(R1)
	MOV.W	R4, R14
	CMP.W	R13, R15 { JLO	.L91
	MOV.B	#0, R14
.L91:
	BIS.W	R14, R12
	MOV.W	10(R1), R14
	ADD.W	R7, R14
	MOV.B	#1, R15
	CMP.W	R7, R14 { JLO	.L92
	MOV.B	#0, R15
.L92:
	ADD.W	R14, R12
	MOV.W	R12, 10(R1)
	MOV.W	R4, R12
	CMP.W	R14, 10(R1) { JLO	.L93
	MOV.B	#0, R12
.L93:
	BIS.W	R12, R15
	ADD.W	12(R1), R15
	MOV.W	R15, 12(R1)
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	R12, R5
	MOV.W	R13, R6
	MOV.W	R14, R7
	MOV.W	R15, 24(R1)
	MOV.W	4(R1), R8
	MOV.W	18(R1), R9
	MOV.W	20(R1), R10
	MOV.W	22(R1), R11
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	ADD.W	R5, R12
	MOV.W	R12, 4(R1)
	MOV.W	R4, R12
	CMP.W	R5, 4(R1) { JLO	.L94
	MOV.B	#0, R12
.L94:
	ADD.W	R6, R13
	MOV.B	#1, R10
	CMP.W	R6, R13 { JLO	.L95
	MOV.B	#0, R10
.L95:
	MOV.W	R12, R6
	ADD.W	R13, R6
	MOV.W	R4, R12
	CMP.W	R13, R6 { JLO	.L96
	MOV.B	#0, R12
.L96:
	BIS.W	R12, R10
	ADD.W	R7, R14
	MOV.B	#1, R12
	CMP.W	R7, R14 { JLO	.L97
	MOV.B	#0, R12
.L97:
	MOV.W	R10, R7
	ADD.W	R14, R7
	MOV.W	R4, R13
	CMP.W	R14, R7 { JLO	.L98
	MOV.B	#0, R13
.L98:
	BIS.W	R13, R12
	MOV.W	24(R1), R5
	ADD.W	R15, R5
	ADD.W	R12, R5
	MOV.W	16(R1), R8
	MOV.W	14(R1), R9
	MOV.W	10(R1), R10
	MOV.W	12(R1), R11
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	4(R1), R8
	ADD.W	R12, R8
	MOV.W	R4, R9
	CMP.W	4(R1), R8 { JLO	.L99
	MOV.B	#0, R9
.L99:
	ADD.W	R6, R13
	MOV.B	#1, R10
	CMP.W	R6, R13 { JLO	.L100
	MOV.B	#0, R10
.L100:
	ADD.W	R13, R9
	MOV.W	R4, R12
	CMP.W	R13, R9 { JLO	.L101
	MOV.B	#0, R12
.L101:
	BIS.W	R12, R10
	ADD.W	R7, R14
	MOV.B	#1, R12
	CMP.W	R7, R14 { JLO	.L102
	MOV.B	#0, R12
.L102:
	ADD.W	R14, R10
	MOV.W	R4, R13
	CMP.W	R14, R10 { JLO	.L103
	MOV.B	#0, R13
.L103:
	BIS.W	R13, R12
	ADD.W	R15, R5
	ADD.W	R12, R5
	MOV.W	R5, R11
	MOV.B	#32, R12
	CALL	#__mspabi_sllll
	BIS.W	16(R1), R12
	MOV.W	2(R1), R7
	MOV.W	R12, @R7
	BIS.W	14(R1), R13
	MOV.W	R13, 2(R7)
	MOV.W	R14, 4(R7)
	MOV.W	R15, 6(R7)
	ADD.W	#8, R7
	MOV.W	R7, 2(R1)
	MOV.W	R5, R11
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	R13, R5
	MOV.W	R14, 10(R1)
	MOV.W	R15, 12(R1)
	CMP.W	R7, 26(R1) { JNE	.L104
	MOV.W	R1, R12
	ADD.W	#30, R12
	CALL	#p521_sc_gte_n
	MOV.W	R12, R10
	MOV.W	R12, R14
	MOV.W	R1, R13
	ADD.W	#30, R13
	MOV.W	28(R1), R12
	CALL	#p521_sc_csub_n
	MOV.B	#72, R14
	MOV.B	#0, R13
	MOV.W	R1, R12
	ADD.W	#30, R12
	CALL	#memset
	MOV.W	@R1, R7
	MOV.W	R10, R12
	; start of epilogue
	ADD.W	#102, R1
	BR	#__mspabi_func_epilog_7
	.size	w1432_sadd, .-w1432_sadd
	.balign 2
	.global	w1432_ishigh
	.type	w1432_ishigh, @function
w1432_ishigh:
; start of function
; framesize_regs:     14
; framesize_locals:   24
; framesize_outgoing: 0
; framesize:          38
; elim ap -> fp       16
; elim fp -> sp       24
; saved regs: R4 R5 R6 R7 R8 R9 R10
	; start of prologue
	PUSH	R10
	PUSH	R9
	PUSH	R8
	PUSH	R7
	PUSH	R6
	PUSH	R5
	PUSH	R4
	SUB.W	#24, R1
	; end of prologue
	MOV.W	#p521_sc_half_n+8, R7
	MOV.W	#12804, R8
	MOV.W	#18588, R9
	MOV.W	#-9329, 4(R1)
	MOV.W	#23991, 6(R1)
	MOV.B	#0, R10
	MOV.B	#0, R13
	MOV.B	#0, R14
	MOV.B	#0, R15
	MOV.B	#1, R4
	MOV.B	#0, R5
	MOV.W	R7, @R1
	MOV.W	R12, 2(R1)
	MOV.W	R8, R7
	MOV.W	R9, R6
	BR	#.L128
.L129:
	MOV.W	@R1, R12
	MOV.W	@R12, R7
	MOV.W	2(R12), R6
	MOV.W	4(R12), 4(R1)
	MOV.W	6(R12), 6(R1)
	ADD.W	#8, R12
	MOV.W	R12, @R1
.L128:
	MOV.W	2(R1), R9
	MOV.W	@R9, 8(R1)
	MOV.W	2(R9), 10(R1)
	MOV.W	4(R9), 18(R1)
	MOV.W	6(R9), 20(R1)
	ADD.W	#8, R9
	MOV.W	R9, 2(R1)
	MOV.W	R7, R9 { SUB.W	R10, R9
	MOV.W	R4, R8
	CMP.W	R9, R7 { JLO	.L107
	MOV.W	R5, R8
.L107:
	MOV.W	R6, R12 { SUB.W	R13, R12
	MOV.B	#1, R13
	CMP.W	R12, R6 { JLO	.L108
	MOV.B	#0, R13
.L108:
	MOV.W	R12, R10 { SUB.W	R8, R10
	MOV.W	R4, R8
	CMP.W	R10, R12 { JLO	.L109
	MOV.W	R5, R8
.L109:
	BIS.W	R8, R13
	MOV.W	#0, R8 { SUB.W	R14, R8
	MOV.B	#1, R12
	CMP.W	#0, R14 { JNE	.L110
	MOV.B	#0, R12
.L110:
	MOV.W	R8, R14 { SUB.W	R13, R14
	MOV.W	R4, R13
	CMP.W	R14, R8 { JLO	.L111
	MOV.W	R5, R13
.L111:
	BIS.W	R13, R12
	MOV.W	#0, R13 { SUB.W	R15, R13
	SUB.W	R12, R13
	MOV.W	R9, R8 { SUB.W	8(R1), R8
	MOV.W	R4, R15
	CMP.W	R8, R9 { JLO	.L112
	MOV.W	R5, R15
.L112:
	MOV.W	R10, R11 { SUB.W	10(R1), R11
	MOV.B	#1, R12
	CMP.W	R11, R10 { JLO	.L113
	MOV.B	#0, R12
.L113:
	MOV.W	R11, R9 { SUB.W	R15, R9
	MOV.W	R4, R15
	CMP.W	R9, R11 { JLO	.L114
	MOV.W	R5, R15
.L114:
	BIS.W	R15, R12
	MOV.B	#0, R11
	MOV.W	R14, R10 { SUB.W	R12, R10
	MOV.W	R4, R12
	CMP.W	R10, R14 { JLO	.L116
	MOV.W	R5, R12
.L116:
	BIS.W	R12, R11
	SUB.W	R11, R13
	MOV.W	R13, R11
	MOV.B	#63, R12
	CALL	#__mspabi_srall
	MOV.W	R12, 12(R1)
	MOV.W	R13, 14(R1)
	MOV.W	R14, 16(R1)
	MOV.W	R15, 22(R1)
	MOV.W	R7, R8
	MOV.W	R6, R9
	MOV.W	4(R1), R10
	MOV.W	6(R1), R11
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	R12, R6
	MOV.W	R13, R7
	MOV.W	R14, 4(R1)
	MOV.W	R15, 6(R1)
	MOV.W	8(R1), R8
	MOV.W	10(R1), R9
	MOV.W	18(R1), R10
	MOV.W	20(R1), R11
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	R6, R8 { SUB.W	R12, R8
	MOV.W	R4, R9
	CMP.W	R8, R6 { JLO	.L117
	MOV.W	R5, R9
.L117:
	MOV.W	R7, R12 { SUB.W	R13, R12
	MOV.B	#1, R10
	CMP.W	R12, R7 { JLO	.L118
	MOV.B	#0, R10
.L118:
	MOV.W	R12, R13 { SUB.W	R9, R13
	MOV.W	R4, R9
	CMP.W	R13, R12 { JLO	.L119
	MOV.W	R5, R9
.L119:
	BIS.W	R9, R10
	MOV.W	4(R1), R9
	SUB.W	R14, R9
	MOV.B	#1, R14
	CMP.W	R9, 4(R1) { JLO	.L120
	MOV.B	#0, R14
.L120:
	MOV.W	R9, R12 { SUB.W	R10, R12
	MOV.W	R4, R10
	CMP.W	R12, R9 { JLO	.L121
	MOV.W	R5, R10
.L121:
	BIS.W	R10, R14
	MOV.W	6(R1), R11
	SUB.W	R15, R11
	SUB.W	R14, R11
	ADD.W	12(R1), R8
	MOV.W	R4, R9
	CMP.W	12(R1), R8 { JLO	.L122
	MOV.W	R5, R9
.L122:
	ADD.W	14(R1), R13
	MOV.B	#1, R10
	CMP.W	14(R1), R13 { JLO	.L123
	MOV.B	#0, R10
.L123:
	ADD.W	R13, R9
	MOV.W	R4, R14
	CMP.W	R13, R9 { JLO	.L124
	MOV.W	R5, R14
.L124:
	BIS.W	R14, R10
	ADD.W	16(R1), R12
	MOV.B	#1, R13
	CMP.W	16(R1), R12 { JLO	.L125
	MOV.B	#0, R13
.L125:
	ADD.W	R12, R10
	MOV.W	R4, R14
	CMP.W	R12, R10 { JLO	.L126
	MOV.W	R5, R14
.L126:
	BIS.W	R14, R13
	ADD.W	22(R1), R11
	ADD.W	R13, R11
	MOV.B	#63, R12
	CALL	#__mspabi_srlll
	MOV.W	R12, R10
	MOV.W	#p521_sc_half_n+72, R9
	CMP.W	@R1, R9 { JNE	.L129
	; start of epilogue
	ADD.W	#24, R1
	BR	#__mspabi_func_epilog_7
	.size	w1432_ishigh, .-w1432_ishigh
	.section	.rodata
	.balign 2
	.type	p521_sc_half_n, @object
	.size	p521_sc_half_n, 72
p521_sc_half_n:
	.short	12804
	.short	18588
	.short	-9329
	.short	23991
	.short	9175
	.short	17614
	.short	-6948
	.short	7642
	.short	-11544
	.short	31620
	.short	164
	.short	-16410
	.short	-13515
	.short	-8297
	.short	17345
	.short	10435
	.short	-3
	.short	-1
	.short	-1
	.short	-1
	.short	-1
	.short	-1
	.short	-1
	.short	-1
	.short	-1
	.short	-1
	.short	-1
	.short	-1
	.short	-1
	.short	-1
	.short	-1
	.short	-1
	.short	255
	.short	0
	.short	0
	.short	0
	.balign 2
	.type	p521_sc_n, @object
	.size	p521_sc_n, 72
p521_sc_n:
	.short	25609
	.short	-28360
	.short	-18658
	.short	-17553
	.short	18350
	.short	-30308
	.short	-13896
	.short	15285
	.short	-23088
	.short	-2295
	.short	328
	.short	32716
	.short	-27029
	.short	-16593
	.short	-30845
	.short	20870
	.short	-6
	.short	-1
	.short	-1
	.short	-1
	.short	-1
	.short	-1
	.short	-1
	.short	-1
	.short	-1
	.short	-1
	.short	-1
	.short	-1
	.short	-1
	.short	-1
	.short	-1
	.short	-1
	.short	511
	.short	0
	.short	0
	.short	0
	.ident	"GCC: (Mitto Systems Limited - msp430-gcc 9.3.1.11) 9.3.1"
	.mspabi_attribute 4, 1
	.mspabi_attribute 6, 1
	.mspabi_attribute 8, 1
	.gnu_attribute 4, 1
