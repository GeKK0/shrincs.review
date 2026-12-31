// msp430_gcc_9.3.1_21x25_nz_O2
// compiler: msp430-elf-gcc (Mitto Systems Limited - msp430-gcc 9.3.1.11) 9.3.1
// cmd: msp430-elf-gcc -mmcu=msp430g2553 -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/include -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/src -I/home/marian/.hermes/cache/scratch/w1373/repo/src -DSECP521R1_BUILD -DSECP256K1_BUILD -S -o - /home/marian/.hermes/cache/scratch/w1415/probe.c -O2
// source: rbitcoin-org/libsecp521r1 @ 5576d1da62415864b2046e0e208ad63f89d95258 (unmodified p521/src/field_*_impl.h via probe.c)
// rc=0
	.file	"probe.c"
.text
	.balign 2
	.global	w1415_probe_norm
	.type	w1415_probe_norm, @function
w1415_probe_norm:
; start of function
; framesize_regs:     14
; framesize_locals:   86
; framesize_outgoing: 0
; framesize:          100
; elim ap -> fp       16
; elim fp -> sp       86
; saved regs: R4 R5 R6 R7 R8 R9 R10
	; start of prologue
	PUSH	R10
	PUSH	R9
	PUSH	R8
	PUSH	R7
	PUSH	R6
	PUSH	R5
	PUSH	R4
	SUB.W	#86, R1
	; end of prologue
	MOV.W	R12, R10
	MOV.W	R1, R12
	ADD.W	#2, R12
	MOV.W	R12, @R1
	MOV.W	R12, R9
	MOV.W	R1, R4
	ADD.W	#86, R4
	MOV.W	R10, R13
.L2:
	MOV.W	@R13+, @R12
	MOV.W	@R13+, 2(R12)
	ADD.W	#4, R12
	CMP.W	R4, R12 { JNE	.L2
	MOV.W	84(R1), R13
	MOV.W	R13, R14
	AND.B	#31, R14
	MOV.W	R14, 84(R1)
	MOV.W	82(R1), R12
	MOV.B	#21, R14
	CALL	#__mspabi_srll
	ADD	2(R1), R12 ; cy
	ADDC	4(R1), R13
	MOV.W	R12, 2(R1)
	MOV.W	R13, 4(R1)
	MOV.B	#82, R5
	ADD.W	R1, R5
	MOV.W	R1, R6
	ADD.W	#2, R6
	MOV.W	#-1, R8
	MOV.W	#511, R7
	BR	#.L4
.L11:
	MOV.W	@R6, R12
	MOV.W	2(R6), R13
.L4:
	MOV.B	#25, R14
	CALL	#__mspabi_srll
	MOV.W	R12, R14
	MOV.W	R13, R15
	ADD	4(R6), R14 ; cy
	ADDC	6(R6), R15
	MOV.W	R14, 4(R6)
	MOV.W	R15, 6(R6)
	MOV.W	@R6, R13
	MOV.W	2(R6), R12
	AND.W	#511, R12
	MOV.W	R12, 2(R6)
	ADD.W	#4, R6
	AND.W	R13, R8
	AND.W	R12, R7
	CMP.W	R5, R6 { JNE	.L11
	MOV.W	82(R1), R13
	INV.W	R13
	MOV.W	84(R1), R12
	XOR.W	#31, R12
	BIS.W	R12, R13
	MOV.W	R13, R6
	ADD.W	#-1, R6
	BIC.W	R13, R6
	MOV.W	R6, R12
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
	INV.W	R8
	XOR.W	#511, R7
	BIS.W	R7, R8
	MOV.W	R8, R6
	ADD.W	#-1, R6
	BIC.W	R8, R6
	CLRC { RRC.W	R6
	CLRC { RRC.W	R6
	CLRC { RRC.W	R6
	CLRC { RRC.W	R6
	CLRC { RRC.W	R6
	CLRC { RRC.W	R6
	CLRC { RRC.W	R6
	CLRC { RRC.W	R6
	CLRC { RRC.W	R6
	CLRC { RRC.W	R6
	CLRC { RRC.W	R6
	CLRC { RRC.W	R6
	CLRC { RRC.W	R6
	CLRC { RRC.W	R6
	CLRC { RRC.W	R6
	AND.B	R12, R6
	CLR	R7
	MOV.W	82(R1), R12
	MOV.W	84(R1), R13
	MOV.B	#21, R14
	CALL	#__mspabi_srll
	MOV.W	R12, R14
	BIS.W	R6, R14
	MOV.W	R13, R15
	MOV.W	R14, R12
	ADD	2(R1), R12 ; cy
	MOV.W	4(R1), R13
	ADDC	R15, R13
	MOV.W	R12, 2(R1)
	MOV.W	R13, 4(R1)
	MOV.W	R1, R8
	ADD.W	#2, R8
	MOV.B	#25, R6
	MOV.B	#0, R7
	BR	#.L6
.L12:
	MOV.W	@R8, R12
	MOV.W	2(R8), R13
.L6:
	MOV.W	R6, R14
	CALL	#__mspabi_srll
	MOV.W	R12, R14
	MOV.W	R13, R15
	ADD	4(R8), R14 ; cy
	ADDC	6(R8), R15
	MOV.W	R14, 4(R8)
	MOV.W	R15, 6(R8)
	AND.W	#511, 2(R8)
	ADD.W	#4, R8
	CMP.W	R5, R8 { JNE	.L12
	AND.W	#31, 84(R1)
.L7:
	MOV.W	@R9+, @R10
	MOV.W	@R9+, 2(R10)
	ADD.W	#4, R10
	CMP.W	R4, R9 { JNE	.L7
	MOV.B	#84, R14
	MOV.B	#0, R13
	MOV.W	R1, R12
	ADD.W	#2, R12
	CALL	#memset
	MOV.W	@R1, R15
	; start of epilogue
	ADD.W	#86, R1
	BR	#__mspabi_func_epilog_7
	.size	w1415_probe_norm, .-w1415_probe_norm
	.balign 2
	.global	w1415_probe_nz
	.type	w1415_probe_nz, @function
w1415_probe_nz:
; start of function
; framesize_regs:     14
; framesize_locals:   86
; framesize_outgoing: 0
; framesize:          100
; elim ap -> fp       16
; elim fp -> sp       86
; saved regs: R4 R5 R6 R7 R8 R9 R10
	; start of prologue
	PUSH	R10
	PUSH	R9
	PUSH	R8
	PUSH	R7
	PUSH	R6
	PUSH	R5
	PUSH	R4
	SUB.W	#86, R1
	; end of prologue
	MOV.W	R1, R13
	ADD.W	#2, R13
	MOV.W	R13, @R1
	MOV.W	R13, R7
	MOV.W	R1, R4
	ADD.W	#86, R4
.L14:
	MOV.W	@R12+, @R13
	MOV.W	@R12+, 2(R13)
	ADD.W	#4, R13
	CMP.W	R4, R13 { JNE	.L14
	MOV.W	84(R1), R13
	MOV.W	R13, R14
	AND.B	#31, R14
	MOV.W	R14, 84(R1)
	MOV.W	82(R1), R12
	MOV.B	#21, R14
	CALL	#__mspabi_srll
	ADD	2(R1), R12 ; cy
	ADDC	4(R1), R13
	MOV.W	R12, 2(R1)
	MOV.W	R13, 4(R1)
	MOV.B	#82, R4
	ADD.W	R1, R4
	MOV.W	#-1, R9
	MOV.W	#511, R5
	MOV.B	#0, R10
	MOV.B	#0, R8
	BR	#.L16
.L18:
	MOV.W	@R7, R12
	MOV.W	2(R7), R13
.L16:
	MOV.B	#25, R14
	CALL	#__mspabi_srll
	MOV.W	R12, R14
	MOV.W	R13, R15
	ADD	4(R7), R14 ; cy
	ADDC	6(R7), R15
	MOV.W	R14, 4(R7)
	MOV.W	R15, 6(R7)
	MOV.W	@R7, R13
	MOV.W	2(R7), R12
	AND.W	#511, R12
	MOV.W	R12, 2(R7)
	ADD.W	#4, R7
	BIS.W	R13, R10
	BIS.W	R12, R8
	AND.W	R13, R9
	AND.W	R12, R5
	CMP.W	R4, R7 { JNE	.L18
	MOV.W	82(R1), R6
	MOV.W	84(R1), R7
	MOV.B	#84, R14
	MOV.B	#0, R13
	MOV.W	R1, R12
	ADD.W	#2, R12
	CALL	#memset
	MOV.W	@R1, R15
	INV.W	R9
	XOR.W	#511, R5
	BIS.W	R5, R9
	MOV.W	R9, R12
	ADD.W	#-1, R12
	BIC.W	R9, R12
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
	MOV.W	R6, R14
	INV.W	R14
	MOV.W	R7, R12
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
	BIS.W	R6, R10
	BIS.W	R7, R8
	BIS.W	R8, R10
	MOV.W	R10, R13
	ADD.W	#-1, R13
	BIC.W	R10, R13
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
	ADD.W	#86, R1
	BR	#__mspabi_func_epilog_7
	.size	w1415_probe_nz, .-w1415_probe_nz
	.ident	"GCC: (Mitto Systems Limited - msp430-gcc 9.3.1.11) 9.3.1"
	.mspabi_attribute 4, 1
	.mspabi_attribute 6, 1
	.mspabi_attribute 8, 1
	.gnu_attribute 4, 1
