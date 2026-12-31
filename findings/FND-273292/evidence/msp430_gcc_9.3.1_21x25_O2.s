// msp430_gcc_9.3.1_21x25_O2
// compiler: msp430-elf-gcc (Mitto Systems Limited - msp430-gcc 9.3.1.11) 9.3.1
// cmd: msp430-elf-gcc -mmcu=msp430g2553 -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/include -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/src -I/home/marian/.hermes/cache/scratch/w1373/repo/src -O2 /home/marian/.hermes/cache/scratch/w1392/probe_s.c
// source: rbitcoin-org/libsecp521r1 @ 5576d1da62415864b2046e0e208ad63f89d95258
// rc=0
p521_fe_impl_set_bytes_limit:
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
	MOV.W	R13, R10
	CALL	#p521_fe32_unpack_bytes
	MOV.W	R7, R14
	MOV.W	R7, R8
	ADD.W	#80, R8
	MOV.W	#-1, R15
	MOV.W	#511, R11
.L411:
	MOV.W	@R14, R9
	MOV.W	2(R14), R13
	ADD.W	#4, R14
	AND.W	R9, R15
	AND.W	R13, R11
	CMP.W	R14, R8 { JNE	.L411
	MOV.W	80(R7), R13
	XOR.W	#-1, R13
	MOV.W	82(R7), R12
	XOR.W	#31, R12
	BIS.W	R12, R13
	MOV.W	R13, R12
	ADD.W	#-1, R12
	BIC.W	R13, R12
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
	INV.W	R15
	XOR.W	#511, R11
	BIS.W	R11, R15
	MOV.W	R15, R12
	ADD.W	#-1, R12
	BIC.W	R15, R12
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
	MOV.B	@R10, R14
	CLRC { RRC.W	R14
	MOV.W	#0, R13 { SUB.W	R14, R13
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
	XOR.B	#1, R12
	AND.B	#1, R12
	; start of epilogue
	BR	#__mspabi_func_epilog_4
	.size	p521_fe_impl_set_bytes_limit, .-p521_fe_impl_set_bytes_limit
