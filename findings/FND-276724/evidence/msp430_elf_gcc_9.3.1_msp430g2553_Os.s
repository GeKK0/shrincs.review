// msp430-elf-gcc -mmcu=msp430g2553 -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/include -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/src -I/home/marian/.hermes/cache/scratch/w1373/repo/src -S -o - probe.c -Os
// compiler: msp430-elf-gcc (Mitto Systems Limited - msp430-gcc 9.3.1.11) 9.3.1
// source: rbitcoin-org/libsecp521r1 @ 5576d1da62415864b2046e0e208ad63f89d95258, unmodified p521/src/scalar_impl.h via probe.c
	.file	"probe.c"
.text
	.balign 2
	.type	p521_u64_subb, @function
p521_u64_subb:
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
	MOV.W	R12, @R1
	MOV.W	R13, 2(R1)
	MOV.W	36(R1), R8
	MOV.W	38(R1), R9
	MOV.W	40(R1), R10
	MOV.W	42(R1), R11
	MOV.W	44(R1), R4
	MOV.W	46(R1), 12(R1)
	MOV.W	48(R1), 14(R1)
	MOV.W	50(R1), 16(R1)
	MOV.W	52(R1), R6
	MOV.W	54(R1), R5
	MOV.W	56(R1), 4(R1)
	MOV.W	58(R1), 10(R1)
	MOV.W	R8, R14 { SUB.W	R4, R14
	MOV.B	#1, R7
	CMP.W	R14, R8 { JLO	.L2
	MOV.B	#0, R7
.L2:
	MOV.W	R9, R15 { SUB.W	12(R1), R15
	MOV.B	#1, R12
	CMP.W	R15, R9 { JLO	.L3
	MOV.B	#0, R12
.L3:
	MOV.W	R15, R13 { SUB.W	R7, R13
	MOV.B	#1, R7
	CMP.W	R13, R15 { JLO	.L4
	MOV.B	#0, R7
.L4:
	BIS.W	R7, R12
	MOV.W	#0, R15 { SUB.W	R12, R15
	MOV.B	#1, R7
	CMP.W	#0, R12 { JNE	.L6
	MOV.B	#0, R7
.L6:
	MOV.W	#0, R12 { SUB.W	R7, R12
	MOV.W	R14, R7
	SUB.W	R6, R7
	MOV.W	R7, 8(R1)
	MOV.B	#1, R7
	CMP.W	8(R1), R14 { JLO	.L7
	MOV.B	#0, R7
.L7:
	MOV.W	R13, R6 { SUB.W	R5, R6
	MOV.B	#1, R14
	CMP.W	R6, R13 { JLO	.L8
	MOV.B	#0, R14
.L8:
	MOV.W	R6, R13
	SUB.W	R7, R13
	MOV.W	R13, 6(R1)
	MOV.B	#1, R13
	CMP.W	6(R1), R6 { JLO	.L9
	MOV.B	#0, R13
.L9:
	BIS.W	R13, R14
	MOV.W	R15, R7 { SUB.W	4(R1), R7
	MOV.B	#1, R13
	CMP.W	R7, R15 { JLO	.L10
	MOV.B	#0, R13
.L10:
	MOV.W	R7, R6
	SUB.W	R14, R6
	MOV.W	R6, 4(R1)
	MOV.B	#1, R14
	CMP.W	R6, R7 { JLO	.L11
	MOV.B	#0, R14
.L11:
	BIS.W	R14, R13
	SUB.W	10(R1), R12
	SUB.W	R13, R12
	MOV.W	R12, 10(R1)
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	R12, R5
	MOV.W	R13, R6
	MOV.W	R14, R7
	MOV.W	R15, 18(R1)
	MOV.W	R4, R8
	MOV.W	12(R1), R9
	MOV.W	14(R1), R10
	MOV.W	16(R1), R11
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	R5, R4 { SUB.W	R12, R4
	MOV.B	#1, R10
	CMP.W	R4, R5 { JLO	.L12
	MOV.B	#0, R10
.L12:
	MOV.W	R6, R12 { SUB.W	R13, R12
	MOV.B	#1, R13
	CMP.W	R12, R6 { JLO	.L13
	MOV.B	#0, R13
.L13:
	MOV.W	R12, R5 { SUB.W	R10, R5
	MOV.B	#1, R10
	CMP.W	R5, R12 { JLO	.L14
	MOV.B	#0, R10
.L14:
	BIS.W	R10, R13
	MOV.W	R7, R10 { SUB.W	R14, R10
	MOV.B	#1, R12
	CMP.W	R10, R7 { JLO	.L15
	MOV.B	#0, R12
.L15:
	MOV.W	R10, R6 { SUB.W	R13, R6
	MOV.B	#1, R13
	CMP.W	R6, R10 { JLO	.L16
	MOV.B	#0, R13
.L16:
	BIS.W	R13, R12
	MOV.W	18(R1), R7
	SUB.W	R15, R7
	SUB.W	R12, R7
	MOV.W	8(R1), R8
	MOV.W	6(R1), R9
	MOV.W	4(R1), R10
	MOV.W	10(R1), R11
	MOV.B	#63, R12
	CALL	#__mspabi_srall
	MOV.W	R4, R8
	ADD.W	R12, R8
	MOV.B	#1, R9
	CMP.W	R4, R8 { JLO	.L17
	MOV.B	#0, R9
.L17:
	ADD.W	R5, R13
	MOV.B	#1, R10
	CMP.W	R5, R13 { JLO	.L18
	MOV.B	#0, R10
.L18:
	ADD.W	R13, R9
	MOV.B	#1, R12
	CMP.W	R13, R9 { JLO	.L19
	MOV.B	#0, R12
.L19:
	BIS.W	R12, R10
	ADD.W	R6, R14
	MOV.B	#1, R12
	CMP.W	R6, R14 { JLO	.L20
	MOV.B	#0, R12
.L20:
	ADD.W	R14, R10
	MOV.B	#1, R13
	CMP.W	R14, R10 { JLO	.L21
	MOV.B	#0, R13
.L21:
	BIS.W	R13, R12
	ADD.W	R15, R7
	ADD.W	R12, R7
	MOV.W	R7, R11
	MOV.B	#32, R12
	CALL	#__mspabi_sllll
	BIS.W	8(R1), R12
	MOV.W	@R1, R6
	MOV.W	R12, @R6
	BIS.W	6(R1), R13
	MOV.W	R13, 2(R6)
	MOV.W	R14, 4(R6)
	MOV.W	R15, 6(R6)
	MOV.W	R7, R11
	MOV.B	#63, R12
	CALL	#__mspabi_srlll
	MOV.W	2(R1), R7
	MOV.W	R12, @R7
	MOV.W	R13, 2(R7)
	MOV.W	R14, 4(R7)
	MOV.W	R15, 6(R7)
	; start of epilogue
	ADD.W	#20, R1
	BR	#__mspabi_func_epilog_7
	.size	p521_u64_subb, .-p521_u64_subb
	.balign 2
	.type	p521_sc_gte_n, @function
p521_sc_gte_n:
; start of function
; framesize_regs:     12
; framesize_locals:   16
; framesize_outgoing: 24
; framesize:          52
; elim ap -> fp       14
; elim fp -> sp       40
; saved regs: R5 R6 R7 R8 R9 R10
	; start of prologue
	PUSH	R10
	PUSH	R9
	PUSH	R8
	PUSH	R7
	PUSH	R6
	PUSH	R5
	SUB.W	#40, R1
	; end of prologue
	MOV.W	#0, 24(R1)
	MOV.W	#0, 26(R1)
	MOV.W	#0, 28(R1)
	MOV.W	#0, 30(R1)
	MOV.W	R12, R10
	MOV.W	#p521_sc_n, R9
	MOV.W	R12, R8
	ADD.W	#72, R8
.L23:
	MOV.W	@R10, R15
	MOV.W	2(R10), R14
	MOV.W	4(R10), R13
	MOV.W	6(R10), R12
	ADD.W	#8, R10
	MOV.W	@R9, R5
	MOV.W	2(R9), R6
	MOV.W	4(R9), R7
	MOV.W	6(R9), R11
	ADD.W	#8, R9
	MOV.W	24(R1), 16(R1)
	MOV.W	26(R1), 18(R1)
	MOV.W	28(R1), 20(R1)
	MOV.W	30(R1), 22(R1)
	MOV.W	R5, 8(R1)
	MOV.W	R6, 10(R1)
	MOV.W	R7, 12(R1)
	MOV.W	R11, 14(R1)
	MOV.W	R15, @R1
	MOV.W	R14, 2(R1)
	MOV.W	R13, 4(R1)
	MOV.W	R12, 6(R1)
	MOV.W	R1, R13
	ADD.W	#24, R13
	MOV.W	R1, R12
	ADD.W	#32, R12
	CALL	#p521_u64_subb
	CMP.W	R8, R10 { JNE	.L23
	MOV.B	#1, R12
	SUB.W	24(R1), R12
	; start of epilogue
	ADD.W	#40, R1
	BR	#__mspabi_func_epilog_6
	.size	p521_sc_gte_n, .-p521_sc_gte_n
	.balign 2
	.type	p521_sc_csub_n, @function
p521_sc_csub_n:
; start of function
; framesize_regs:     14
; framesize_locals:   36
; framesize_outgoing: 24
; framesize:          74
; elim ap -> fp       16
; elim fp -> sp       60
; saved regs: R4 R5 R6 R7 R8 R9 R10
	; start of prologue
	PUSH	R10
	PUSH	R9
	PUSH	R8
	PUSH	R7
	PUSH	R6
	PUSH	R5
	PUSH	R4
	SUB.W	#60, R1
	; end of prologue
	MOV.W	R12, R8
	MOV.W	R13, R10
	MOV.W	R14, 42(R1)
	MOV.W	42(R1), R6
	MOV.W	R6, R12
	MOV.B	#15, R13
	CALL	#__mspabi_srai
	MOV.W	R12, R9
	MOV.B	#0, R11
	SUB.W	R6, R11
	MOV.W	R11, 40(R1)
	MOV.B	#1, R12
	CMP.W	#0, R6 { JNE	.L26
	MOV.B	#0, R12
.L26:
	MOV.W	#0, R14 { SUB.W	R9, R14
	MOV.B	#1, R13
	CMP.W	#0, R9 { JNE	.L27
	MOV.B	#0, R13
.L27:
	MOV.W	R14, R15
	SUB.W	R12, R15
	MOV.W	R15, 26(R1)
	MOV.B	#1, R12
	CMP.W	R15, R14 { JLO	.L28
	MOV.B	#0, R12
.L28:
	BIS.W	R12, R13
	MOV.W	#0, R14 { SUB.W	R9, R14
	MOV.B	#1, R12
	CMP.W	#0, R9 { JNE	.L29
	MOV.B	#0, R12
.L29:
	MOV.W	R14, R11
	SUB.W	R13, R11
	MOV.W	R11, 28(R1)
	MOV.B	#1, R13
	CMP.W	R11, R14 { JLO	.L30
	MOV.B	#0, R13
.L30:
	BIS.W	R13, R12
	MOV.W	#0, R13 { SUB.W	R9, R13
	SUB.W	R12, R13
	MOV.W	R13, 38(R1)
	MOV.W	#0, 44(R1)
	MOV.W	#0, 46(R1)
	MOV.W	#0, 48(R1)
	MOV.W	#0, 50(R1)
	MOV.W	#p521_sc_n, R7
	MOV.W	R10, R15
	ADD.W	#72, R15
	MOV.W	R15, 36(R1)
.L36:
	MOV.W	@R10, 24(R1)
	MOV.W	2(R10), 30(R1)
	MOV.W	4(R10), 32(R1)
	MOV.W	6(R10), 34(R1)
	ADD.W	#8, R10
	MOV.W	@R7, R15
	MOV.W	2(R7), R14
	MOV.W	4(R7), R13
	MOV.W	6(R7), R12
	ADD.W	#8, R7
	MOV.W	44(R1), 16(R1)
	MOV.W	46(R1), 18(R1)
	MOV.W	48(R1), 20(R1)
	MOV.W	50(R1), 22(R1)
	MOV.W	R15, 8(R1)
	MOV.W	R14, 10(R1)
	MOV.W	R13, 12(R1)
	MOV.W	R12, 14(R1)
	MOV.W	24(R1), @R1
	MOV.W	30(R1), 2(R1)
	MOV.W	32(R1), 4(R1)
	MOV.W	34(R1), 6(R1)
	MOV.W	R1, R13
	ADD.W	#44, R13
	MOV.W	R1, R12
	ADD.W	#52, R12
	CALL	#p521_u64_subb
	MOV.W	R6, R15
	ADD.W	#-1, R15
	MOV.B	#1, R14
	CMP.W	#0, R6 { JNE	.L31
	MOV.B	#0, R14
.L31:
	MOV.W	R9, R5
	ADD.W	#-1, R5
	MOV.B	#1, R12
	CMP.W	#0, R9 { JNE	.L32
	MOV.B	#0, R12
.L32:
	ADD.W	R5, R14
	MOV.B	#1, R13
	CMP.W	R5, R14 { JLO	.L33
	MOV.B	#0, R13
.L33:
	BIS.W	R13, R12
	MOV.B	#1, R13
	CMP.W	R9, R5 { JLO	.L34
	MOV.B	#0, R13
.L34:
	ADD.W	R5, R12
	MOV.B	#1, R4
	CMP.W	R5, R12 { JLO	.L35
	MOV.B	#0, R4
.L35:
	BIS.W	R4, R13
	MOV.W	R9, R5
	ADD.W	#-1, R5
	ADD.W	R5, R13
	AND.W	24(R1), R15
	AND.W	30(R1), R14
	AND.W	32(R1), R12
	AND.W	34(R1), R13
	MOV.W	40(R1), R4
	AND.W	52(R1), R4
	MOV.W	26(R1), R5
	AND.W	54(R1), R5
	MOV.W	28(R1), R11
	AND.W	56(R1), R11
	MOV.W	R11, 24(R1)
	MOV.W	38(R1), R11
	AND.W	58(R1), R11
	BIS.W	R4, R15
	MOV.W	R15, @R8
	BIS.W	R5, R14
	MOV.W	R14, 2(R8)
	BIS.W	24(R1), R12
	MOV.W	R12, 4(R8)
	BIS.W	R11, R13
	MOV.W	R13, 6(R8)
	ADD.W	#8, R8
	CMP.W	36(R1), R10 { JNE	.L36
	; start of epilogue
	ADD.W	#60, R1
	BR	#__mspabi_func_epilog_7
	.size	p521_sc_csub_n, .-p521_sc_csub_n
	.balign 2
	.global	w1432_subb
	.type	w1432_subb, @function
w1432_subb:
; start of function
; framesize_regs:     0
; framesize_locals:   0
; framesize_outgoing: 24
; framesize:          24
; elim ap -> fp       2
; elim fp -> sp       24
; saved regs:(none)
	; start of prologue
	SUB.W	#24, R1
	; end of prologue
	MOV.W	42(R1), 16(R1)
	MOV.W	44(R1), 18(R1)
	MOV.W	46(R1), 20(R1)
	MOV.W	48(R1), 22(R1)
	MOV.W	34(R1), 8(R1)
	MOV.W	36(R1), 10(R1)
	MOV.W	38(R1), 12(R1)
	MOV.W	40(R1), 14(R1)
	MOV.W	26(R1), @R1
	MOV.W	28(R1), 2(R1)
	MOV.W	30(R1), 4(R1)
	MOV.W	32(R1), 6(R1)
	CALL	#p521_u64_subb
	; start of epilogue
	ADD.W	#24, R1
	RET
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
; framesize_locals:   100
; framesize_outgoing: 0
; framesize:          114
; elim ap -> fp       16
; elim fp -> sp       100
; saved regs: R4 R5 R6 R7 R8 R9 R10
	; start of prologue
	PUSH	R10
	PUSH	R9
	PUSH	R8
	PUSH	R7
	PUSH	R6
	PUSH	R5
	PUSH	R4
	SUB.W	#100, R1
	; end of prologue
	MOV.W	R12, 20(R1)
	MOV.W	R13, @R1
	MOV.W	R14, 6(R1)
	MOV.W	R1, R6
	ADD.W	#28, R6
	MOV.W	R6, 4(R1)
	MOV.W	R13, R6
	ADD.W	#72, R6
	MOV.W	R6, 18(R1)
	MOV.B	#0, R12
	MOV.B	#0, R13
	MOV.B	#0, R14
	MOV.B	#0, R6
.L62:
	MOV.W	@R1, R15
	MOV.W	@R15, R8
	MOV.W	2(R15), R9
	MOV.W	4(R15), R10
	MOV.W	6(R15), R11
	ADD.W	#8, R15
	MOV.W	R15, @R1
	MOV.W	6(R1), R15
	MOV.W	@R15, 8(R1)
	MOV.W	2(R15), 12(R1)
	MOV.W	4(R15), 24(R1)
	MOV.W	6(R15), 26(R1)
	ADD.W	#8, R15
	MOV.W	R15, 6(R1)
	MOV.W	8(R1), R15
	ADD.W	R8, R15
	MOV.W	R15, 2(R1)
	MOV.B	#1, R15
	CMP.W	R8, 2(R1) { JLO	.L42
	MOV.B	#0, R15
.L42:
	MOV.W	12(R1), R5
	ADD.W	R9, R5
	MOV.B	#1, R7
	CMP.W	R9, R5 { JLO	.L43
	MOV.B	#0, R7
.L43:
	ADD.W	R5, R15
	MOV.B	#1, R4
	CMP.W	R5, R15 { JLO	.L44
	MOV.B	#0, R4
.L44:
	BIS.W	R4, R7
	ADD.W	2(R1), R12
	MOV.W	R12, 10(R1)
	MOV.B	#1, R12
	CMP.W	2(R1), 10(R1) { JLO	.L47
	MOV.B	#0, R12
.L47:
	ADD.W	R15, R13
	MOV.B	#1, R5
	CMP.W	R15, R13 { JLO	.L48
	MOV.B	#0, R5
.L48:
	ADD.W	R13, R12
	MOV.W	R12, 2(R1)
	MOV.B	#1, R12
	CMP.W	R13, 2(R1) { JLO	.L49
	MOV.B	#0, R12
.L49:
	BIS.W	R12, R5
	ADD.W	R7, R14
	MOV.B	#1, R15
	CMP.W	R7, R14 { JLO	.L50
	MOV.B	#0, R15
.L50:
	ADD.W	R14, R5
	MOV.B	#1, R12
	CMP.W	R14, R5 { JLO	.L51
	MOV.B	#0, R12
.L51:
	BIS.W	R12, R15
	ADD.W	R6, R15
	MOV.W	R15, 22(R1)
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	R12, R6
	MOV.W	R13, 14(R1)
	MOV.W	R14, 16(R1)
	MOV.W	R15, R7
	MOV.W	8(R1), R8
	MOV.W	12(R1), R9
	MOV.W	24(R1), R10
	MOV.W	26(R1), R11
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	ADD.W	R6, R12
	MOV.W	R12, 8(R1)
	MOV.B	#1, R4
	CMP.W	R6, R12 { JLO	.L52
	MOV.B	#0, R4
.L52:
	ADD.W	14(R1), R13
	MOV.B	#1, R6
	CMP.W	14(R1), R13 { JLO	.L53
	MOV.B	#0, R6
.L53:
	ADD.W	R13, R4
	MOV.B	#1, R12
	CMP.W	R13, R4 { JLO	.L54
	MOV.B	#0, R12
.L54:
	BIS.W	R12, R6
	ADD.W	16(R1), R14
	MOV.B	#1, R12
	CMP.W	16(R1), R14 { JLO	.L55
	MOV.B	#0, R12
.L55:
	ADD.W	R14, R6
	MOV.B	#1, R13
	CMP.W	R14, R6 { JLO	.L56
	MOV.B	#0, R13
.L56:
	BIS.W	R13, R12
	ADD.W	R15, R7
	ADD.W	R12, R7
	MOV.W	10(R1), R8
	MOV.W	2(R1), R9
	MOV.W	R5, R10
	MOV.W	22(R1), R11
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	8(R1), R8
	ADD.W	R12, R8
	MOV.B	#1, R9
	CMP.W	8(R1), R8 { JLO	.L57
	MOV.B	#0, R9
.L57:
	ADD.W	R4, R13
	MOV.B	#1, R10
	CMP.W	R4, R13 { JLO	.L58
	MOV.B	#0, R10
.L58:
	ADD.W	R13, R9
	MOV.B	#1, R12
	CMP.W	R13, R9 { JLO	.L59
	MOV.B	#0, R12
.L59:
	BIS.W	R12, R10
	ADD.W	R6, R14
	MOV.B	#1, R12
	CMP.W	R6, R14 { JLO	.L60
	MOV.B	#0, R12
.L60:
	ADD.W	R14, R10
	MOV.B	#1, R13
	CMP.W	R14, R10 { JLO	.L61
	MOV.B	#0, R13
.L61:
	BIS.W	R13, R12
	ADD.W	R15, R7
	ADD.W	R12, R7
	MOV.W	R7, R11
	MOV.B	#32, R12
	CALL	#__mspabi_sllll
	BIS.W	10(R1), R12
	MOV.W	4(R1), R6
	MOV.W	R12, @R6
	BIS.W	2(R1), R13
	MOV.W	R13, 2(R6)
	MOV.W	R14, 4(R6)
	MOV.W	R15, 6(R6)
	ADD.W	#8, R6
	MOV.W	R6, 4(R1)
	MOV.W	R7, R11
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	MOV.W	R15, R6
	CMP.W	@R1, 18(R1) { JNE	.L62
	MOV.W	R1, R9
	ADD.W	#28, R9
	MOV.W	R9, R12
	CALL	#p521_sc_gte_n
	MOV.W	R12, R10
	MOV.W	R12, R14
	MOV.W	R9, R13
	MOV.W	20(R1), R12
	CALL	#p521_sc_csub_n
	MOV.B	#72, R14
	MOV.B	#0, R13
	MOV.W	R9, R12
	CALL	#memset
	MOV.W	R10, R12
	; start of epilogue
	ADD.W	#100, R1
	BR	#__mspabi_func_epilog_7
	.size	w1432_sadd, .-w1432_sadd
	.balign 2
	.global	w1432_ishigh
	.type	w1432_ishigh, @function
w1432_ishigh:
; start of function
; framesize_regs:     12
; framesize_locals:   16
; framesize_outgoing: 24
; framesize:          52
; elim ap -> fp       14
; elim fp -> sp       40
; saved regs: R5 R6 R7 R8 R9 R10
	; start of prologue
	PUSH	R10
	PUSH	R9
	PUSH	R8
	PUSH	R7
	PUSH	R6
	PUSH	R5
	SUB.W	#40, R1
	; end of prologue
	MOV.W	#0, 24(R1)
	MOV.W	#0, 26(R1)
	MOV.W	#0, 28(R1)
	MOV.W	#0, 30(R1)
	MOV.W	#p521_sc_half_n, R9
	MOV.W	R12, R10
	MOV.W	R12, R8
	ADD.W	#72, R8
.L65:
	MOV.W	@R9, R15
	MOV.W	2(R9), R14
	MOV.W	4(R9), R13
	MOV.W	6(R9), R12
	ADD.W	#8, R9
	MOV.W	@R10, R5
	MOV.W	2(R10), R6
	MOV.W	4(R10), R7
	MOV.W	6(R10), R11
	ADD.W	#8, R10
	MOV.W	24(R1), 16(R1)
	MOV.W	26(R1), 18(R1)
	MOV.W	28(R1), 20(R1)
	MOV.W	30(R1), 22(R1)
	MOV.W	R5, 8(R1)
	MOV.W	R6, 10(R1)
	MOV.W	R7, 12(R1)
	MOV.W	R11, 14(R1)
	MOV.W	R15, @R1
	MOV.W	R14, 2(R1)
	MOV.W	R13, 4(R1)
	MOV.W	R12, 6(R1)
	MOV.W	R1, R13
	ADD.W	#24, R13
	MOV.W	R1, R12
	ADD.W	#32, R12
	CALL	#p521_u64_subb
	CMP.W	R8, R10 { JNE	.L65
	MOV.W	24(R1), R12
	; start of epilogue
	ADD.W	#40, R1
	BR	#__mspabi_func_epilog_6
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
