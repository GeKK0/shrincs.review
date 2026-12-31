// msp430-elf-gcc -mmcu=msp430g2553 -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/include -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/src -I/home/marian/.hermes/cache/scratch/w1373/repo/src -S -o - scprobe.c -O2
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
	MOV.W	R12, R6
	ADD.W	#72, R6
	MOV.B	#0, R8
	MOV.B	#0, R9
	MOV.B	#0, R10
	MOV.B	#0, R11
.L2:
	MOV.W	@R12, R7
	MOV.W	2(R12), R15
	MOV.W	4(R12), R14
	MOV.W	6(R12), R13
	ADD.W	#8, R12
	BIS.W	R7, R8
	BIS.W	R15, R9
	BIS.W	R14, R10
	BIS.W	R13, R11
	CMP.W	R12, R6 { JNE	.L2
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
	BR	#__mspabi_func_epilog_5
	.size	w1432_siszero, .-w1432_siszero
	.balign 2
	.global	w1432_feequal
	.type	w1432_feequal, @function
w1432_feequal:
; start of function
; framesize_regs:     14
; framesize_locals:   172
; framesize_outgoing: 0
; framesize:          186
; elim ap -> fp       16
; elim fp -> sp       172
; saved regs: R4 R5 R6 R7 R8 R9 R10
	; start of prologue
	PUSH	R10
	PUSH	R9
	PUSH	R8
	PUSH	R7
	PUSH	R6
	PUSH	R5
	PUSH	R4
	SUB.W	#172, R1
	; end of prologue
	MOV.W	R12, R10
	MOV.W	R1, R15
	ADD.W	#4, R15
	MOV.W	R1, R9
	ADD.W	#84, R9
	MOV.W	R15, R14
.L6:
	MOV.W	#-4, R7
	MOV.W	#2047, R8
	SUB	@R10+, R7 { SUBC	@R10+, R8
	MOV.W	R7, @R14
	MOV.W	R8, 2(R14)
	ADD.W	#4, R14
	CMP.W	R9, R14 { JNE	.L6
	MOV.W	#-4, R8
	MOV.B	#127, R9
	SUB	80(R12), R8 { SUBC	82(R12), R9
	MOV.W	R8, 84(R1)
	MOV.W	R9, 86(R1)
	MOV.W	R15, R14
	ADD.W	#84, R14
	MOV.W	R15, R12
.L7:
	MOV.W	@R12+, R10
	MOV.W	@R12+, R11
	MOV.W	R10, R7
	MOV.W	R11, R8
	ADD	@R13+, R7 ; cy
	ADDC	@R13+, R8
	MOV.W	R7, -4(R12)
	MOV.W	R8, -2(R12)
	CMP.W	R14, R12 { JNE	.L7
	MOV.W	R1, R8
	ADD.W	#88, R8
	MOV.W	R8, @R1
	MOV.W	R8, R4
	MOV.W	R8, R12
.L8:
	MOV.W	@R15+, @R12
	MOV.W	@R15+, 2(R12)
	ADD.W	#4, R12
	CMP.W	R14, R15 { JNE	.L8
	MOV.W	170(R1), R13
	MOV.W	R13, R9
	AND.B	#31, R9
	MOV.W	R9, 170(R1)
	MOV.W	168(R1), R12
	MOV.B	#21, R14
	CALL	#__mspabi_srll
	ADD	88(R1), R12 ; cy
	ADDC	90(R1), R13
	MOV.W	R12, 88(R1)
	MOV.W	R13, 90(R1)
	MOV.B	#168, R10
	ADD.W	R1, R10
	MOV.W	R10, 2(R1)
	MOV.W	#-1, R9
	MOV.W	#511, R5
	MOV.B	#0, R10
	MOV.B	#0, R8
	MOV.B	#25, R6
	BR	#.L10
.L14:
	MOV.W	@R4, R12
	MOV.W	2(R4), R13
.L10:
	MOV.W	R6, R14
	CALL	#__mspabi_srll
	MOV.W	R12, R14
	MOV.W	R13, R15
	ADD	4(R4), R14 ; cy
	ADDC	6(R4), R15
	MOV.W	R14, 4(R4)
	MOV.W	R15, 6(R4)
	MOV.W	@R4, R13
	MOV.W	2(R4), R12
	AND.W	#511, R12
	MOV.W	R12, 2(R4)
	ADD.W	#4, R4
	BIS.W	R13, R10
	BIS.W	R12, R8
	AND.W	R13, R9
	AND.W	R12, R5
	CMP.W	2(R1), R4 { JNE	.L14
	MOV.W	168(R1), R6
	MOV.W	170(R1), R7
	MOV.B	#84, R14
	MOV.B	#0, R13
	MOV.W	R1, R12
	ADD.W	#88, R12
	CALL	#memset
	MOV.W	@R1, R11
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
	ADD.W	#172, R1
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
	MOV.W	R14, 14(R1)
	MOV.W	14(R1), R10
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
	MOV.W	R10, R14
	ADD.W	#-1, R14
	MOV.W	R14, 10(R1)
	MOV.B	#1, R9
	CMP.W	#0, R10 { JNE	.L16
	MOV.B	#0, R9
.L16:
	MOV.W	R15, R14
	ADD.W	#-1, R14
	MOV.B	#1, R8
	CMP.W	#0, R15 { JNE	.L17
	MOV.B	#0, R8
.L17:
	ADD.W	R14, R9
	MOV.W	R9, @R1
	MOV.B	#1, R9
	CMP.W	R14, @R1 { JLO	.L18
	MOV.B	#0, R9
.L18:
	BIS.W	R9, R8
	MOV.B	#1, R9
	CMP.W	R15, R14 { JLO	.L19
	MOV.B	#0, R9
.L19:
	ADD.W	R14, R8
	MOV.W	R8, 2(R1)
	MOV.B	#1, R8
	CMP.W	R14, 2(R1) { JLO	.L20
	MOV.B	#0, R8
.L20:
	BIS.W	R8, R9
	ADD.W	R14, R9
	MOV.W	R9, 6(R1)
	MOV.B	#0, R14
	SUB.W	R10, R14
	MOV.W	R14, 12(R1)
	MOV.B	#1, R9
	CMP.W	#0, R10 { JNE	.L21
	MOV.B	#0, R9
.L21:
	MOV.W	#0, R14 { SUB.W	R15, R14
	MOV.B	#1, R10
	CMP.W	#0, R15 { JNE	.L22
	MOV.B	#0, R10
.L22:
	MOV.W	R14, R5 { SUB.W	R9, R5
	MOV.B	#1, R15
	CMP.W	R5, R14 { JLO	.L23
	MOV.B	#0, R15
.L23:
	BIS.W	R15, R10
	MOV.B	#1, R15
	CMP.W	#0, R14 { JNE	.L24
	MOV.B	#0, R15
.L24:
	MOV.W	R14, R4 { SUB.W	R10, R4
	MOV.B	#1, R10
	CMP.W	R4, R14 { JLO	.L25
	MOV.B	#0, R10
.L25:
	BIS.W	R10, R15
	SUB.W	R15, R14
	MOV.W	R14, 8(R1)
	MOV.W	R12, R14
	ADD.W	#72, R14
	MOV.W	R14, 4(R1)
.L26:
	MOV.W	@R12, R11
	MOV.W	2(R12), R7
	MOV.W	4(R12), R9
	MOV.W	6(R12), R15
	ADD.W	#8, R12
	MOV.W	@R13, R6
	MOV.W	2(R13), R8
	MOV.W	4(R13), R10
	MOV.W	6(R13), R14
	ADD.W	#8, R13
	AND.W	10(R1), R11
	AND.W	@R1, R7
	AND.W	2(R1), R9
	AND.W	6(R1), R15
	AND.W	12(R1), R6
	AND.W	R5, R8
	AND.W	R4, R10
	AND.W	8(R1), R14
	BIS.W	R6, R11
	MOV.W	R11, -8(R12)
	BIS.W	R8, R7
	MOV.W	R7, -6(R12)
	BIS.W	R10, R9
	MOV.W	R9, -4(R12)
	BIS.W	R14, R15
	MOV.W	R15, -2(R12)
	CMP.W	4(R1), R12 { JNE	.L26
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
	CMP.W	#0, R13 { JEQ	.L28
	ADD.B	#-1, R14
	SXT	R14
	ADD.W	R12, R13
.L30:
	AND.B	R14, @R12
	ADD.W	#1, R12
	CMP.W	R13, R12 { JNE	.L30
.L28:
	; start of epilogue
	ADD.W	#2, R1
	RET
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
	BIS.W	R13, R12
	MOV.W	R12, R7
	ADD.W	#-1, R7
	BIC.W	R12, R7
	CLRC { RRC.W	R7
	CLRC { RRC.W	R7
	CLRC { RRC.W	R7
	CLRC { RRC.W	R7
	CLRC { RRC.W	R7
	CLRC { RRC.W	R7
	CLRC { RRC.W	R7
	CLRC { RRC.W	R7
	CLRC { RRC.W	R7
	CLRC { RRC.W	R7
	CLRC { RRC.W	R7
	CLRC { RRC.W	R7
	CLRC { RRC.W	R7
	CLRC { RRC.W	R7
	CLRC { RRC.W	R7
	MOV.W	R14, R5
	ADD.W	#72, R5
	MOV.B	#0, R8
	MOV.B	#0, R9
	MOV.B	#0, R10
	MOV.B	#0, R11
.L34:
	MOV.W	@R14, R6
	MOV.W	2(R14), R15
	MOV.W	4(R14), R13
	MOV.W	6(R14), R12
	ADD.W	#8, R14
	BIS.W	R6, R8
	BIS.W	R15, R9
	BIS.W	R13, R10
	BIS.W	R12, R11
	CMP.W	R14, R5 { JNE	.L34
	MOV.B	#32, R12
	CALL	#__mspabi_srlll
	BIS.W	R12, R8
	BIS.W	R13, R9
	BIS.W	R8, R9
	MOV.W	#0, R12 { SUB.W	R9, R12
	BIS.W	R12, R9
	MOV.W	R9, R12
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
	AND.W	R7, R12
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
	MOV.W	R12, R15
	MOV.W	R12, R11
	ADD.W	#66, R11
	MOV.B	#0, R14
.L37:
	MOV.B	@R15+, R12
	XOR.B	@R13+, R12
	BIS.B	R12, R14
	AND	#0xff, R14
	CMP.W	R11, R15 { JNE	.L37
	MOV.W	R14, R12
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
	.size	w1432_r_eq, .-w1432_r_eq
	.ident	"GCC: (Mitto Systems Limited - msp430-gcc 9.3.1.11) 9.3.1"
	.mspabi_attribute 4, 1
	.mspabi_attribute 6, 1
	.mspabi_attribute 8, 1
	.gnu_attribute 4, 1
