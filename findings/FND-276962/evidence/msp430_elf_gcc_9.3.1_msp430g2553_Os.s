// msp430-elf-gcc -mmcu=msp430g2553 -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/include -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/src -I/home/marian/.hermes/cache/scratch/w1373/repo/src -S -o - scprobe.c -Os
// compiler: msp430-elf-gcc (Mitto Systems Limited - msp430-gcc 9.3.1.11) 9.3.1
// source: rbitcoin-org/libsecp521r1 @ 5576d1da62415864b2046e0e208ad63f89d95258, unmodified p521/src/scalar_impl.h / field_impl.h via scprobe.c (or minimal mincmov.c)
	.file	"scprobe.c"
.text
	.balign 2
	.global	w1432_siszero
	.type	w1432_siszero, @function
w1432_siszero:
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
	MOV.W	R12, R13
	ADD.W	#72, R13
	MOV.B	#0, R8
	MOV.B	#0, R9
	MOV.B	#0, R10
	MOV.B	#0, R11
.L2:
	MOV.W	@R12, R6
	MOV.W	2(R12), R7
	MOV.W	4(R12), R15
	MOV.W	6(R12), R14
	ADD.W	#8, R12
	BIS.W	R6, R8
	BIS.W	R7, R9
	BIS.W	R15, R10
	BIS.W	R14, R11
	CMP.W	R12, R13 { JNE	.L2
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	BIS.W	R12, R8
	BIS.W	R13, R9
	BIS.W	R8, R9
	MOV.W	R9, R12
	ADD.W	#-1, R12
	BIC.W	R9, R12
	MOV.B	#15, R13
	CALL	#__mspabi_srli
	; start of epilogue
	BR	#__mspabi_func_epilog_5
	.size	w1432_siszero, .-w1432_siszero
	.balign 2
	.global	w1432_feequal
	.type	w1432_feequal, @function
w1432_feequal:
; start of function
; framesize_regs:     14
; framesize_locals:   170
; framesize_outgoing: 0
; framesize:          184
; elim ap -> fp       16
; elim fp -> sp       170
; saved regs: R4 R5 R6 R7 R8 R9 R10
	; start of prologue
	PUSH	R10
	PUSH	R9
	PUSH	R8
	PUSH	R7
	PUSH	R6
	PUSH	R5
	PUSH	R4
	SUB.W	#170, R1
	; end of prologue
	MOV.W	R12, R15
	MOV.W	R1, R14
	ADD.W	#2, R14
	MOV.W	R12, R9
	ADD.W	#80, R9
	MOV.W	R14, R10
.L5:
	MOV.W	#-4, R7
	MOV.W	#2047, R8
	SUB	@R15+, R7 { SUBC	@R15+, R8
	MOV.W	R7, @R10
	MOV.W	R8, 2(R10)
	ADD.W	#4, R10
	CMP.W	R9, R15 { JNE	.L5
	MOV.W	#-4, R8
	MOV.B	#127, R9
	SUB	80(R12), R8 { SUBC	82(R12), R9
	MOV.W	R8, 82(R1)
	MOV.W	R9, 84(R1)
	MOV.W	R13, R15
	ADD.W	#84, R15
	MOV.W	R14, R12
.L6:
	MOV.W	@R12+, R10
	MOV.W	@R12+, R11
	MOV.W	R10, R7
	MOV.W	R11, R8
	ADD	@R13+, R7 ; cy
	ADDC	@R13+, R8
	MOV.W	R7, -4(R12)
	MOV.W	R8, -2(R12)
	CMP.W	R15, R13 { JNE	.L6
	MOV.W	R1, R10
	ADD.W	#86, R10
	MOV.W	R14, R13
	ADD.W	#84, R13
	MOV.W	R10, R12
	MOV.W	R10, R5
.L7:
	MOV.W	@R14+, @R12
	MOV.W	@R14+, 2(R12)
	ADD.W	#4, R12
	CMP.W	R13, R14 { JNE	.L7
	MOV.W	168(R1), R13
	MOV.W	R13, R8
	AND.B	#31, R8
	MOV.W	R8, 168(R1)
	MOV.W	166(R1), R12
	MOV.B	#21, R14
	CALL	#__mspabi_srll
	MOV.W	R12, R14
	MOV.W	R13, R15
	ADD	86(R1), R14 ; cy
	ADDC	88(R1), R15
	MOV.W	R14, 86(R1)
	MOV.W	R15, 88(R1)
	MOV.W	R10, R7
	ADD.W	#80, R7
	MOV.W	R7, @R1
	MOV.W	#-1, R8
	MOV.W	#511, R6
	MOV.B	#0, R9
	MOV.B	#0, R7
.L8:
	MOV.W	R10, R4
	ADD.W	#4, R10
	MOV.W	@R4, R12
	MOV.W	2(R4), R13
	MOV.B	#25, R14
	CALL	#__mspabi_srll
	MOV.W	R12, R14
	MOV.W	R13, R15
	ADD	4(R4), R14 ; cy
	ADDC	6(R4), R15
	MOV.W	R14, @R10
	MOV.W	R15, 2(R10)
	MOV.W	-4(R10), R13
	MOV.W	-2(R10), R12
	AND.W	#511, R12
	MOV.W	R12, -2(R10)
	BIS.W	R13, R9
	BIS.W	R12, R7
	AND.W	R13, R8
	AND.W	R12, R6
	CMP.W	@R1, R10 { JNE	.L8
	MOV.W	166(R1), R4
	MOV.W	168(R1), R10
	MOV.B	#84, R14
	MOV.B	#0, R13
	MOV.W	R5, R12
	CALL	#memset
	INV.W	R8
	XOR.W	#511, R6
	BIS.W	R8, R6
	MOV.W	R6, R12
	ADD.W	#-1, R12
	BIC.W	R6, R12
	MOV.B	#15, R13
	CALL	#__mspabi_srli
	MOV.W	R12, R8
	MOV.W	R4, R13
	INV.W	R13
	MOV.W	R10, R12
	XOR.W	#31, R12
	BIS.W	R12, R13
	MOV.W	R13, R12
	ADD.W	#-1, R12
	BIC.W	R13, R12
	MOV.B	#15, R13
	CALL	#__mspabi_srli
	AND.B	R12, R8
	BIS.W	R4, R9
	BIS.W	R10, R7
	BIS.W	R7, R9
	MOV.W	R9, R12
	ADD.W	#-1, R12
	BIC.W	R9, R12
	MOV.B	#15, R13
	CALL	#__mspabi_srli
	BIS.B	R8, R12
	AND	#0xff, R12
	; start of epilogue
	ADD.W	#170, R1
	BR	#__mspabi_func_epilog_7
	.size	w1432_feequal, .-w1432_feequal
	.balign 2
	.global	w1432_scmov
	.type	w1432_scmov, @function
w1432_scmov:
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
	CMP.W	#0, R8 { JNE	.L14
	MOV.B	#0, R15
.L14:
	MOV.W	R12, R13
	ADD.W	#-1, R13
	MOV.B	#1, R14
	CMP.W	#0, R12 { JNE	.L15
	MOV.B	#0, R14
.L15:
	ADD.W	R13, R15
	MOV.B	#1, R7
	CMP.W	R13, R15 { JLO	.L16
	MOV.B	#0, R7
.L16:
	BIS.W	R7, R14
	MOV.B	#1, R7
	CMP.W	R12, R13 { JLO	.L17
	MOV.B	#0, R7
.L17:
	ADD.W	R13, R14
	MOV.B	#1, R6
	CMP.W	R13, R14 { JLO	.L18
	MOV.B	#0, R6
.L18:
	BIS.W	R6, R7
	ADD.W	R13, R7
	MOV.W	R7, 6(R1)
	MOV.B	#0, R13
	SUB.W	R8, R13
	MOV.W	R13, 12(R1)
	MOV.B	#1, R13
	CMP.W	#0, R8 { JNE	.L19
	MOV.B	#0, R13
.L19:
	MOV.W	#0, R7 { SUB.W	R12, R7
	MOV.B	#1, R8
	CMP.W	#0, R12 { JNE	.L20
	MOV.B	#0, R8
.L20:
	MOV.W	R7, R6
	SUB.W	R13, R6
	MOV.W	R6, @R1
	MOV.B	#1, R13
	CMP.W	R6, R7 { JLO	.L21
	MOV.B	#0, R13
.L21:
	BIS.W	R13, R8
	MOV.W	#0, R7 { SUB.W	R12, R7
	MOV.B	#1, R13
	CMP.W	#0, R12 { JNE	.L22
	MOV.B	#0, R13
.L22:
	MOV.W	R7, R6
	SUB.W	R8, R6
	MOV.W	R6, 2(R1)
	MOV.B	#1, R8
	CMP.W	R6, R7 { JLO	.L23
	MOV.B	#0, R8
.L23:
	BIS.W	R8, R13
	MOV.W	#0, R8 { SUB.W	R12, R8
	SUB.W	R13, R8
	MOV.W	R8, 8(R1)
	MOV.W	R9, R12
	MOV.W	R10, R13
	MOV.W	R9, R10
	ADD.W	#72, R10
	MOV.W	R10, 4(R1)
.L24:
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
	CMP.W	4(R1), R12 { JNE	.L24
	; start of epilogue
	ADD.W	#16, R1
	BR	#__mspabi_func_epilog_7
	.size	w1432_scmov, .-w1432_scmov
	.balign 2
	.global	w1432_memczero
	.type	w1432_memczero, @function
w1432_memczero:
; start of function
; framesize_regs:     0
; framesize_locals:   2
; framesize_outgoing: 0
; framesize:          2
; elim ap -> fp       2
; elim fp -> sp       2
; saved regs:(none)
	; start of prologue
	SUB.W	#2, R1
	; end of prologue
	MOV.W	R14, @R1
	MOV.W	@R1, R14
	AND	#0xff, R14
	ADD.W	R12, R13
.L27:
	CMP.W	R12, R13 { JNE	.L28
	; start of epilogue
	ADD.W	#2, R1
	RET
.L28:
	MOV.B	R14, R15
	ADD.B	#-1, R15
	AND.B	R15, @R12
	ADD.W	#1, R12
	BR	#.L27
	.size	w1432_memczero, .-w1432_memczero
	.balign 2
	.global	w1432_ok
	.type	w1432_ok, @function
w1432_ok:
; start of function
; framesize_regs:     12
; framesize_locals:   0
; framesize_outgoing: 0
; framesize:          12
; elim ap -> fp       14
; elim fp -> sp       0
; saved regs: R5 R6 R7 R8 R9 R10
	; start of prologue
	PUSH	R10
	PUSH	R9
	PUSH	R8
	PUSH	R7
	PUSH	R6
	PUSH	R5
	; end of prologue
	MOV.W	R12, R7
	BIS.W	R13, R7
	MOV.W	R14, R12
	ADD.W	#72, R12
	MOV.B	#0, R8
	MOV.B	#0, R9
	MOV.B	#0, R10
	MOV.B	#0, R11
.L30:
	MOV.W	@R14, R5
	MOV.W	2(R14), R6
	MOV.W	4(R14), R15
	MOV.W	6(R14), R13
	ADD.W	#8, R14
	BIS.W	R5, R8
	BIS.W	R6, R9
	BIS.W	R15, R10
	BIS.W	R13, R11
	CMP.W	R14, R12 { JNE	.L30
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	BIS.W	R12, R8
	BIS.W	R13, R9
	BIS.W	R8, R9
	MOV.W	R9, R12
	ADD.W	#-1, R12
	BIC.W	R9, R12
	MOV.B	#15, R13
	CALL	#__mspabi_srli
	BIS.W	R12, R7
	MOV.W	R7, R12
	ADD.W	#-1, R12
	BIC.W	R7, R12
	MOV.B	#15, R13
	CALL	#__mspabi_srli
	; start of epilogue
	BR	#__mspabi_func_epilog_6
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
	MOV.W	R12, R15
	ADD.W	#66, R15
	MOV.B	#0, R12
.L33:
	MOV.B	@R14+, R11
	XOR.B	@R13+, R11
	BIS.B	R11, R12
	AND	#0xff, R12
	CMP.W	R15, R14 { JNE	.L33
	ADD.W	#-1, R12
	MOV.B	#15, R13
	CALL	#__mspabi_srli
	; start of epilogue
	RET
	.size	w1432_r_eq, .-w1432_r_eq
	.ident	"GCC: (Mitto Systems Limited - msp430-gcc 9.3.1.11) 9.3.1"
	.mspabi_attribute 4, 1
	.mspabi_attribute 6, 1
	.mspabi_attribute 8, 1
	.gnu_attribute 4, 1
