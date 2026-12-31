	.file	"scmov.c"
.text
	.balign 2
	.type	p521_fe_storage_cmov, @function
p521_fe_storage_cmov:
; start of function
; framesize_regs:     28
; framesize_locals:   18
; framesize_outgoing: 0
; framesize:          46
; elim ap -> fp       32
; elim fp -> sp       18
; saved regs: R4 R5 R6 R7 R8 R9 R10
	; start of prologue
	PUSHM.A	#7, R10
	SUBA	#18, R1
	; end of prologue
	MOVA	R12, R10
	MOVA	R13, R8
	MOV.W	R14, 16(R1)
	MOV.W	16(R1), R14
	MOV.W	R14, R12
	RPT	#15 { RRAX.W	R12
	MOV.W	R14, R13
	ADD.W	#-1, R13
	MOV.W	R13, 12(R1)
	MOV.B	#1, R15
	CMP.W	#0, R14 { JNE	.L2
	MOV.B	#0, R15
.L2:
	MOV.W	R12, R13
	ADD.W	#-1, R13
	MOV.B	#1, R9
	CMP.W	#0, R12 { JNE	.L3
	MOV.B	#0, R9
.L3:
	ADD.W	R13, R15
	MOV.W	R15, @R1
	MOV.B	#1, R15
	CMP.W	R13, @R1 { JLO	.L4
	MOV.B	#0, R15
.L4:
	BIS.W	R15, R9
	MOV.B	#1, R15
	CMP.W	R12, R13 { JLO	.L5
	MOV.B	#0, R15
.L5:
	ADD.W	R13, R9
	MOV.W	R9, 2(R1)
	MOV.B	#1, R9
	CMP.W	R13, 2(R1) { JLO	.L6
	MOV.B	#0, R9
.L6:
	BIS.W	R9, R15
	ADD.W	R13, R15
	MOV.W	R15, 8(R1)
	MOV.B	#0, R13
	SUB.W	R14, R13
	MOV.W	R13, 14(R1)
	MOV.B	#1, R13
	CMP.W	#0, R14 { JNE	.L7
	MOV.B	#0, R13
.L7:
	MOV.W	#0, R15 { SUB.W	R12, R15
	MOV.B	#1, R14
	CMP.W	#0, R12 { JNE	.L8
	MOV.B	#0, R14
.L8:
	MOV.W	R15, R4 { SUB.W	R13, R4
	MOV.B	#1, R13
	CMP.W	R4, R15 { JLO	.L9
	MOV.B	#0, R13
.L9:
	BIS.W	R13, R14
	MOV.W	#0, R15 { SUB.W	R12, R15
	MOV.B	#1, R13
	CMP.W	#0, R12 { JNE	.L10
	MOV.B	#0, R13
.L10:
	MOV.W	R15, R5 { SUB.W	R14, R5
	MOV.B	#1, R14
	CMP.W	R5, R15 { JLO	.L11
	MOV.B	#0, R14
.L11:
	BIS.W	R14, R13
	MOV.W	#0, R6 { SUB.W	R12, R6
	SUB.W	R13, R6
	MOV.W	R6, 10(R1)
	MOVA	R10, R12
	MOVA	R8, R6
	MOVA	R10, R13
	ADDA	#72, R13
	MOVA	R13, 4(R1)
.L12:
	MOV.W	@R12, R7
	MOV.W	2(R12), R9
	MOV.W	4(R12), R11
	MOV.W	6(R12), R14
	ADDA	#8, R12
	MOV.W	@R6, R8
	MOV.W	2(R6), R10
	MOV.W	4(R6), R15
	MOV.W	6(R6), R13
	ADDA	#8, R6
	AND.W	12(R1), R7
	AND.W	@R1, R9
	AND.W	2(R1), R11
	AND.W	8(R1), R14
	AND.W	14(R1), R8
	AND.W	R4, R10
	AND.W	R5, R15
	AND.W	10(R1), R13
	BIS.W	R8, R7
	MOV.W	R7, -8(R12)
	BIS.W	R10, R9
	MOV.W	R9, -6(R12)
	BIS.W	R15, R11
	MOV.W	R11, -4(R12)
	BIS.W	R13, R14
	MOV.W	R14, -2(R12)
	CMPX.A	4(R1), R12 { JNE	.L12
	; start of epilogue
	ADDA	#18, R1
	POPM.A	#7, r10
	RETA
	.size	p521_fe_storage_cmov, .-p521_fe_storage_cmov
	.balign 2
	.global	fsc
	.type	fsc, @function
fsc:
; start of function
; framesize_regs:     0
; framesize_locals:   0
; framesize_outgoing: 0
; framesize:          0
; elim ap -> fp       4
; elim fp -> sp       0
; saved regs:(none)
	; start of prologue
	; end of prologue
	CALLA	#p521_fe_storage_cmov
	; start of epilogue
	RETA
	.size	fsc, .-fsc
	.balign 2
	.global	gsc
	.type	gsc, @function
gsc:
; start of function
; framesize_regs:     16
; framesize_locals:   0
; framesize_outgoing: 0
; framesize:          16
; elim ap -> fp       20
; elim fp -> sp       0
; saved regs: R6 R8 R9 R10
	; start of prologue
	PUSHM.A	#3, R10
	PUSHM.A	#1, R6
	; end of prologue
	MOVA	R12, R10
	MOVA	R13, R6
	MOV.W	R14, R9
	MOVA	#p521_fe_storage_cmov, R8
	CALLA	R8
	MOV.W	R9, R14
	MOVA	R6, R13
	ADDA	#72, R13
	MOVA	R10, R12
	ADDA	#72, R12
	CALLA	R8
	; start of epilogue
	POPM.A	#1, r6
	POPM.A	#3, r10
	RETA
	.size	gsc, .-gsc
	.ident	"GCC: (Mitto Systems Limited - msp430-gcc 9.3.1.11) 9.3.1"
	.mspabi_attribute 4, 2
	.mspabi_attribute 6, 2
	.mspabi_attribute 8, 2
	.gnu_attribute 4, 1
