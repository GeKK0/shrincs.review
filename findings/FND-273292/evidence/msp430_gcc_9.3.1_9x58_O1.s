// msp430_gcc_9.3.1_9x58_O1
// compiler: msp430-elf-gcc (Mitto Systems Limited - msp430-gcc 9.3.1.11) 9.3.1
// cmd: msp430-elf-gcc -mmcu=msp430g2553 -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/include -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/src -I/home/marian/.hermes/cache/scratch/w1373/repo/src -DUSE_FORCE_WIDEMUL_INT128_STRUCT -O1 /home/marian/.hermes/cache/scratch/w1392/probe_s.c
// source: rbitcoin-org/libsecp521r1 @ 5576d1da62415864b2046e0e208ad63f89d95258
// rc=0
p521_fe_impl_set_bytes_limit:
; start of function
; framesize_regs:     14
; framesize_locals:   72
; framesize_outgoing: 0
; framesize:          86
; elim ap -> fp       16
; elim fp -> sp       72
; saved regs: R4 R5 R6 R7 R8 R9 R10
	; start of prologue
	PUSH	R10
	PUSH	R9
	PUSH	R8
	PUSH	R7
	PUSH	R6
	PUSH	R5
	PUSH	R4
	SUB.W	#72, R1
	; end of prologue
	MOV.W	R12, R7
	MOV.W	R1, R12
	CALL	#p521_bytes_to_words
	MOV.W	R1, R13
	MOV.W	R7, R12
	CALL	#p521_fe_unpack_words
	MOV.W	@R7, R12
	AND.W	8(R7), R12
	MOV.W	2(R7), R9
	AND.W	10(R7), R9
	MOV.W	4(R7), R10
	AND.W	12(R7), R10
	MOV.W	6(R7), R11
	AND.W	14(R7), R11
	AND.W	16(R7), R12
	AND.W	18(R7), R9
	AND.W	20(R7), R10
	AND.W	22(R7), R11
	AND.W	24(R7), R12
	AND.W	26(R7), R9
	AND.W	28(R7), R10
	AND.W	30(R7), R11
	AND.W	32(R7), R12
	AND.W	34(R7), R9
	AND.W	36(R7), R10
	AND.W	38(R7), R11
	AND.W	40(R7), R12
	AND.W	42(R7), R9
	AND.W	44(R7), R10
	AND.W	46(R7), R11
	AND.W	48(R7), R12
	AND.W	50(R7), R9
	AND.W	52(R7), R10
	AND.W	54(R7), R11
	AND.W	56(R7), R12
	AND.W	58(R7), R9
	AND.W	60(R7), R10
	AND.W	62(R7), R11
	MOV.W	R12, R8
	INV.W	R8
	INV.W	R9
	INV.W	R10
	XOR.W	#1023, R11
	MOV.B	#0, R4
	MOV.B	#0, R15
	MOV.W	R12, R6
	ADD.W	#1, R6
	MOV.B	#1, R5
	CMP.W	#-1, R12 { JNE	.L4365
	MOV.B	#0, R5
.L4365:
	MOV.W	R4, R13 { SUB.W	R9, R13
	MOV.B	#1, R14
	CMP.W	R13, R4 { JLO	.L4366
	MOV.B	#0, R14
.L4366:
	MOV.W	R13, R12 { SUB.W	R5, R12
	MOV.B	#1, R5
	CMP.W	R12, R13 { JLO	.L4367
	MOV.B	#0, R5
.L4367:
	BIS.W	R5, R14
	MOV.W	R15, R5 { SUB.W	R10, R5
	MOV.B	#1, R13
	CMP.W	R5, R15 { JLO	.L4368
	MOV.B	#0, R13
.L4368:
	MOV.W	R5, R15 { SUB.W	R14, R15
	MOV.B	#1, R14
	CMP.W	R15, R5 { JLO	.L4369
	MOV.B	#0, R14
.L4369:
	BIS.W	R14, R13
	MOV.W	#0, R14 { SUB.W	R11, R14
	SUB.W	R13, R14
	BIS.W	R6, R8
	BIS.W	R12, R9
	BIS.W	R15, R10
	BIS.W	R14, R11
	INV.W	R8
	INV.W	R9
	INV.W	R10
	INV.W	R11
	MOV.B	#63, R12
	CALL	#__mspabi_srlll
	MOV.W	R12, R6
	MOV.W	64(R7), R8
	XOR.W	#-1, R8
	MOV.W	66(R7), R5
	XOR.W	#-1, R5
	MOV.W	68(R7), R15
	XOR.W	#-1, R15
	MOV.W	70(R7), R14
	XOR.W	#511, R14
	MOV.B	#0, R12
	MOV.B	#0, R10
	MOV.W	R12, R7 { SUB.W	R8, R7
	MOV.B	#1, R11
	CMP.W	R8, R12 { JNE	.L4370
	MOV.B	#0, R11
.L4370:
	MOV.W	R12, R4 { SUB.W	R5, R4
	MOV.B	#1, R13
	CMP.W	R4, R12 { JLO	.L4371
	MOV.B	#0, R13
.L4371:
	MOV.W	R4, R9 { SUB.W	R11, R9
	MOV.B	#1, R12
	CMP.W	R9, R4 { JLO	.L4372
	MOV.B	#0, R12
.L4372:
	BIS.W	R12, R13
	MOV.W	R10, R4 { SUB.W	R15, R4
	MOV.B	#1, R12
	CMP.W	R4, R10 { JLO	.L4373
	MOV.B	#0, R12
.L4373:
	MOV.W	R4, R10 { SUB.W	R13, R10
	MOV.B	#1, R13
	CMP.W	R10, R4 { JLO	.L4374
	MOV.B	#0, R13
.L4374:
	BIS.W	R13, R12
	MOV.W	#0, R11 { SUB.W	R14, R11
	SUB.W	R12, R11
	BIS.W	R7, R8
	BIS.W	R5, R9
	BIS.W	R15, R10
	BIS.W	R14, R11
	INV.W	R8
	INV.W	R9
	INV.W	R10
	INV.W	R11
	MOV.B	#63, R12
	CALL	#__mspabi_srlll
	MOV.B	R12, R7
	AND.B	R6, R7
	MOV.W	64(R1), R8
	MOV.W	66(R1), R9
	MOV.W	68(R1), R10
	MOV.W	70(R1), R11
	MOV.B	#9, R12
	CALL	#__mspabi_srlll
	MOV.B	#0, R10
	MOV.B	#0, R4
	MOV.W	R10, R8 { SUB.W	R12, R8
	MOV.B	#1, R5
	CMP.W	R12, R10 { JNE	.L4375
	MOV.B	#0, R5
.L4375:
	MOV.W	R10, R6 { SUB.W	R13, R6
	MOV.B	#1, R11
	CMP.W	R6, R10 { JLO	.L4376
	MOV.B	#0, R11
.L4376:
	MOV.W	R6, R9 { SUB.W	R5, R9
	MOV.B	#1, R10
	CMP.W	R9, R6 { JLO	.L4377
	MOV.B	#0, R10
.L4377:
	BIS.W	R10, R11
	MOV.W	R4, R5 { SUB.W	R14, R5
	MOV.B	#1, R6
	CMP.W	R5, R4 { JLO	.L4378
	MOV.B	#0, R6
.L4378:
	MOV.W	R5, R10 { SUB.W	R11, R10
	MOV.B	#1, R4
	CMP.W	R10, R5 { JLO	.L4379
	MOV.B	#0, R4
.L4379:
	BIS.W	R4, R6
	MOV.W	#0, R11 { SUB.W	R15, R11
	SUB.W	R6, R11
	BIS.W	R12, R8
	BIS.W	R13, R9
	BIS.W	R14, R10
	BIS.W	R15, R11
	MOV.B	#63, R12
	CALL	#__mspabi_srlll
	BIS.B	R12, R7
	MOV.W	R1, R10
	MOV.B	#72, R14
	MOV.B	#0, R13
	MOV.W	R1, R12
	CALL	#memset
	XOR.B	#1, R7
	MOV.B	R7, R12
	; start of epilogue
	ADD.W	#72, R1
	BR	#__mspabi_func_epilog_7
	.size	p521_fe_impl_set_bytes_limit, .-p521_fe_impl_set_bytes_limit
