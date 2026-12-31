	.file	"add.c"
.text
	.balign 2
	.global	w
	.type	w, @function
w:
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
	MOV.W	R12, R14
	ADD.W	#84, R14
.L2:
	MOV.W	@R12+, R10
	MOV.W	@R12+, R11
	MOV.W	R10, R8
	MOV.W	R11, R9
	ADD	@R13+, R8 ; cy
	ADDC	@R13+, R9
	MOV.W	R8, -4(R12)
	MOV.W	R9, -2(R12)
	CMP.W	R14, R12 { JNE	.L2
	MOV.B	#0, R12
	; start of epilogue
	BR	#__mspabi_func_epilog_3
	.size	w, .-w
	.ident	"GCC: (Mitto Systems Limited - msp430-gcc 9.3.1.11) 9.3.1"
	.mspabi_attribute 4, 1
	.mspabi_attribute 6, 1
	.mspabi_attribute 8, 1
	.gnu_attribute 4, 1
