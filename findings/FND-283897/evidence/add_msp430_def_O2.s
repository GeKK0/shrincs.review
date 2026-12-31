	.file	"add.c"
.text
	.balign 2
	.global	w
	.type	w, @function
w:
; start of function
; framesize_regs:     4
; framesize_locals:   0
; framesize_outgoing: 0
; framesize:          4
; elim ap -> fp       6
; elim fp -> sp       0
; saved regs: R9 R10
	; start of prologue
	PUSH	R10
	PUSH	R9
	; end of prologue
	MOV.W	R12, R11
	ADD.W	#84, R11
.L2:
	MOV.W	@R12+, R14
	MOV.W	@R12+, R15
	MOV.W	R14, R9
	MOV.W	R15, R10
	ADD	@R13+, R9 ; cy
	ADDC	@R13+, R10
	MOV.W	R9, -4(R12)
	MOV.W	R10, -2(R12)
	CMP.W	R11, R12 { JNE	.L2
	MOV.B	#0, R12
	; start of epilogue
	BR	#__mspabi_func_epilog_2
	.size	w, .-w
	.ident	"GCC: (Mitto Systems Limited - msp430-gcc 9.3.1.11) 9.3.1"
	.mspabi_attribute 4, 1
	.mspabi_attribute 6, 1
	.mspabi_attribute 8, 1
	.gnu_attribute 4, 1
