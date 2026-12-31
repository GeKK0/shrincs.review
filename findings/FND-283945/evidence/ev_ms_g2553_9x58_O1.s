	.file	"half.c"
.text
.Ltext0:
	.balign 2
	.global	w
	.type	w, @function
w:
.LFB93:
	.file 1 "/home/marian/.hermes/cache/scratch/w1502/probe/half.c"
	.loc 1 3 20
; start of function
; framesize_regs:     14
; framesize_locals:   86
; framesize_outgoing: 0
; framesize:          100
; elim ap -> fp       16
; elim fp -> sp       86
; saved regs: R4 R5 R6 R7 R8 R9 R10
.LVL0:
	; start of prologue
	PUSH	R10
.LCFI0:
	PUSH	R9
.LCFI1:
	PUSH	R8
.LCFI2:
	PUSH	R7
.LCFI3:
	PUSH	R6
.LCFI4:
	PUSH	R5
.LCFI5:
	PUSH	R4
.LCFI6:
	SUB.W	#86, R1
.LCFI7:
	; end of prologue
	MOV.W	R12, R7
	.loc 1 3 22
.LVL1:
.LBB4:
.LBB5:
	.file 2 "/home/marian/.hermes/cache/scratch/w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58_impl.h"
	.loc 2 444 5
	.loc 2 444 14 is_stmt 0
	MOV.W	@R12, R4
	MOV.W	2(R12), 46(R1)
	MOV.W	4(R12), 58(R1)
	MOV.W	6(R12), 72(R1)
.LVL2:
	.loc 2 444 28
	MOV.W	8(R12), R10
	MOV.W	10(R12), @R1
	MOV.W	12(R12), 2(R1)
	MOV.W	14(R12), 24(R1)
.LVL3:
	.loc 2 444 42
	MOV.W	16(R12), R5
	MOV.W	18(R12), 4(R1)
	MOV.W	20(R12), 6(R1)
	MOV.W	22(R12), 26(R1)
.LVL4:
	.loc 2 444 56
	MOV.W	24(R12), 8(R1)
	MOV.W	26(R12), 10(R1)
	MOV.W	28(R12), 12(R1)
	MOV.W	30(R12), 28(R1)
.LVL5:
	.loc 2 444 70
	MOV.W	32(R12), 14(R1)
	MOV.W	34(R12), 16(R1)
	MOV.W	36(R12), 18(R1)
	MOV.W	38(R12), 44(R1)
.LVL6:
	.loc 2 445 5 is_stmt 1
	.loc 2 445 14 is_stmt 0
	MOV.W	40(R12), 20(R1)
	MOV.W	42(R12), 30(R1)
	MOV.W	44(R12), 32(R1)
	MOV.W	46(R12), 48(R1)
.LVL7:
	.loc 2 445 28
	MOV.W	48(R12), 34(R1)
	MOV.W	50(R12), 36(R1)
	MOV.W	52(R12), 38(R1)
	MOV.W	54(R12), 74(R1)
.LVL8:
	.loc 2 445 42
	MOV.W	56(R12), 40(R1)
	MOV.W	58(R12), 42(R1)
	MOV.W	60(R12), 60(R1)
	MOV.W	62(R12), 76(R1)
.LVL9:
	.loc 2 445 56
	MOV.W	64(R12), 22(R1)
	MOV.W	66(R12), 78(R1)
	MOV.W	68(R12), 80(R1)
	MOV.W	70(R12), 82(R1)
.LVL10:
	.loc 2 446 5 is_stmt 1
	.loc 2 446 26 is_stmt 0
	MOV.W	R4, R12
.LVL11:
	AND.B	#1, R12
	MOV.B	#0, R13
	.loc 2 446 14
	MOV.W	R13, R8 { SUB.W	R12, R8
	MOV.B	#1, R14
	CMP.W	R12, R13 { JNE	.L2
	MOV.B	#0, R14
.L2:
	MOV.B	#0, R12
	MOV.B	#0, R15
	MOV.W	R12, R13 { SUB.W	R14, R13
	MOV.B	#1, R14
	CMP.W	R13, R12 { JLO	.L4
	MOV.B	#0, R14
.L4:
	BIS.W	R14, R15
	MOV.B	#0, R9
	MOV.B	#0, R14
	MOV.W	R9, R12 { SUB.W	R15, R12
	MOV.B	#1, R15
	CMP.W	R12, R9 { JLO	.L6
	MOV.B	#0, R15
.L6:
	BIS.W	R15, R14
	MOV.W	#0, R6 { SUB.W	R14, R6
	MOV.W	R8, 84(R1)
	MOV.W	R13, 62(R1)
.LVL12:
	.loc 2 447 5 is_stmt 1
	.loc 2 447 14 is_stmt 0
	MOV.W	R6, R11
	AND.W	#1023, R11
.LVL13:
	.loc 2 448 5 is_stmt 1
	.loc 2 448 16
	.loc 2 448 19 is_stmt 0
	MOV.W	R10, R14
	ADD.W	R8, R14
	MOV.W	R14, 50(R1)
	MOV.B	#1, R14
	CMP.W	R10, 50(R1) { JLO	.L7
.LVL14:
	MOV.B	#0, R14
.L7:
	MOV.W	@R1, R15
	ADD.W	R13, R15
	MOV.B	#1, R10
.LVL15:
	CMP.W	@R1, R15 { JLO	.L8
	MOV.B	#0, R10
.L8:
	ADD.W	R15, R14
	MOV.B	#1, R9
	CMP.W	R15, R14 { JLO	.L9
	MOV.B	#0, R9
.L9:
	BIS.W	R9, R10
	MOV.W	2(R1), R9
	ADD.W	R12, R9
	MOV.B	#1, R15
	CMP.W	2(R1), R9 { JLO	.L10
	MOV.B	#0, R15
.L10:
	ADD.W	R9, R10
	MOV.W	R10, @R1
	MOV.B	#1, R10
	CMP.W	R9, @R1 { JLO	.L11
	MOV.B	#0, R10
.L11:
	BIS.W	R10, R15
	MOV.W	24(R1), R10
	ADD.W	R11, R10
	ADD.W	R10, R15
	MOV.W	R15, 52(R1)
	MOV.W	R14, 64(R1)
.LVL16:
	.loc 2 448 27 is_stmt 1
	.loc 2 448 30 is_stmt 0
	MOV.W	R5, R14
	ADD.W	R8, R14
	MOV.W	R14, 24(R1)
	MOV.B	#1, R14
	CMP.W	R5, 24(R1) { JLO	.L12
	MOV.B	#0, R14
.L12:
	MOV.W	4(R1), R15
.LVL17:
	ADD.W	R13, R15
	MOV.B	#1, R10
	CMP.W	4(R1), R15 { JLO	.L13
	MOV.B	#0, R10
.L13:
	ADD.W	R15, R14
	MOV.B	#1, R9
	CMP.W	R15, R14 { JLO	.L14
	MOV.B	#0, R9
.L14:
	BIS.W	R9, R10
	MOV.W	6(R1), R9
	ADD.W	R12, R9
	MOV.B	#1, R15
	CMP.W	6(R1), R9 { JLO	.L15
	MOV.B	#0, R15
.L15:
	ADD.W	R9, R10
	MOV.W	R10, 2(R1)
	MOV.B	#1, R10
	CMP.W	R9, 2(R1) { JLO	.L16
	MOV.B	#0, R10
.L16:
	BIS.W	R10, R15
	MOV.W	26(R1), R10
	ADD.W	R11, R10
	ADD.W	R10, R15
	MOV.W	R15, 54(R1)
	MOV.W	R14, 66(R1)
.LVL18:
	.loc 2 448 38 is_stmt 1
	.loc 2 448 41 is_stmt 0
	MOV.W	8(R1), R14
	ADD.W	R8, R14
	MOV.W	R14, 26(R1)
	MOV.B	#1, R14
	CMP.W	8(R1), 26(R1) { JLO	.L17
	MOV.B	#0, R14
.L17:
	MOV.W	10(R1), R15
.LVL19:
	ADD.W	R13, R15
	MOV.B	#1, R10
	CMP.W	10(R1), R15 { JLO	.L18
	MOV.B	#0, R10
.L18:
	ADD.W	R15, R14
	MOV.B	#1, R9
	CMP.W	R15, R14 { JLO	.L19
	MOV.B	#0, R9
.L19:
	BIS.W	R9, R10
	MOV.W	12(R1), R9
	ADD.W	R12, R9
	MOV.B	#1, R15
	CMP.W	12(R1), R9 { JLO	.L20
	MOV.B	#0, R15
.L20:
	ADD.W	R9, R10
	MOV.W	R10, 4(R1)
	MOV.B	#1, R10
	CMP.W	R9, 4(R1) { JLO	.L21
	MOV.B	#0, R10
.L21:
	BIS.W	R10, R15
	MOV.W	28(R1), R10
	ADD.W	R11, R10
	ADD.W	R10, R15
	MOV.W	R15, 56(R1)
	MOV.W	R14, 68(R1)
.LVL20:
	.loc 2 449 5 is_stmt 1
	.loc 2 449 8 is_stmt 0
	MOV.W	14(R1), R14
	ADD.W	R8, R14
	MOV.W	R14, 28(R1)
	MOV.B	#1, R14
	CMP.W	14(R1), 28(R1) { JLO	.L22
	MOV.B	#0, R14
.L22:
	MOV.W	16(R1), R15
.LVL21:
	ADD.W	R13, R15
	MOV.B	#1, R10
	CMP.W	16(R1), R15 { JLO	.L23
	MOV.B	#0, R10
.L23:
	ADD.W	R15, R14
	MOV.B	#1, R9
	CMP.W	R15, R14 { JLO	.L24
	MOV.B	#0, R9
.L24:
	BIS.W	R9, R10
	MOV.W	18(R1), R9
	ADD.W	R12, R9
	MOV.B	#1, R15
	CMP.W	18(R1), R9 { JLO	.L25
	MOV.B	#0, R15
.L25:
	ADD.W	R9, R10
	MOV.W	R10, 6(R1)
	MOV.B	#1, R10
	CMP.W	R9, 6(R1) { JLO	.L26
	MOV.B	#0, R10
.L26:
	BIS.W	R10, R15
	MOV.W	44(R1), R10
	ADD.W	R11, R10
	ADD.W	R10, R15
	MOV.W	R15, 44(R1)
.LVL22:
	MOV.W	R14, 70(R1)
.LVL23:
	.loc 2 449 16 is_stmt 1
	.loc 2 449 19 is_stmt 0
	MOV.W	20(R1), R14
	ADD.W	R8, R14
	MOV.W	R14, 16(R1)
	MOV.B	#1, R14
	CMP.W	20(R1), 16(R1) { JLO	.L27
	MOV.B	#0, R14
.L27:
	MOV.W	30(R1), R15
.LVL24:
	ADD.W	R13, R15
	MOV.B	#1, R10
	CMP.W	30(R1), R15 { JLO	.L28
	MOV.B	#0, R10
.L28:
	ADD.W	R15, R14
	MOV.B	#1, R9
	CMP.W	R15, R14 { JLO	.L29
	MOV.B	#0, R9
.L29:
	BIS.W	R9, R10
	MOV.W	32(R1), R9
	ADD.W	R12, R9
	MOV.B	#1, R15
	CMP.W	32(R1), R9 { JLO	.L30
	MOV.B	#0, R15
.L30:
	ADD.W	R9, R10
	MOV.W	R10, 8(R1)
	MOV.B	#1, R10
	CMP.W	R9, 8(R1) { JLO	.L31
	MOV.B	#0, R10
.L31:
	BIS.W	R10, R15
	MOV.W	48(R1), R10
	ADD.W	R11, R10
	ADD.W	R10, R15
	MOV.W	R15, 30(R1)
.LVL25:
	MOV.W	R14, 48(R1)
.LVL26:
	.loc 2 449 27 is_stmt 1
	.loc 2 449 30 is_stmt 0
	MOV.W	34(R1), R14
	ADD.W	R8, R14
	MOV.W	R14, 18(R1)
	MOV.B	#1, R14
	CMP.W	34(R1), 18(R1) { JLO	.L32
	MOV.B	#0, R14
.L32:
	MOV.W	36(R1), R15
.LVL27:
	ADD.W	R13, R15
	MOV.B	#1, R10
	CMP.W	36(R1), R15 { JLO	.L33
	MOV.B	#0, R10
.L33:
	ADD.W	R15, R14
	MOV.B	#1, R9
	CMP.W	R15, R14 { JLO	.L34
	MOV.B	#0, R9
.L34:
	BIS.W	R9, R10
	MOV.W	38(R1), R9
	ADD.W	R12, R9
	MOV.B	#1, R15
	CMP.W	38(R1), R9 { JLO	.L35
	MOV.B	#0, R15
.L35:
	ADD.W	R9, R10
	MOV.W	R10, 10(R1)
	MOV.B	#1, R10
	CMP.W	R9, 10(R1) { JLO	.L36
	MOV.B	#0, R10
.L36:
	BIS.W	R10, R15
	MOV.W	74(R1), R10
	ADD.W	R11, R10
	ADD.W	R10, R15
	MOV.W	R15, 32(R1)
	MOV.W	R14, 38(R1)
.LVL28:
	.loc 2 449 38 is_stmt 1
	.loc 2 449 41 is_stmt 0
	MOV.W	40(R1), R14
	ADD.W	R8, R14
	MOV.W	R14, 20(R1)
	MOV.B	#1, R14
	CMP.W	40(R1), 20(R1) { JLO	.L37
	MOV.B	#0, R14
.L37:
	MOV.W	42(R1), R15
.LVL29:
	ADD.W	R13, R15
	MOV.B	#1, R10
	CMP.W	42(R1), R15 { JLO	.L38
	MOV.B	#0, R10
.L38:
	ADD.W	R15, R14
	MOV.B	#1, R9
	CMP.W	R15, R14 { JLO	.L39
	MOV.B	#0, R9
.L39:
	BIS.W	R9, R10
	MOV.W	60(R1), R9
	ADD.W	R12, R9
	MOV.B	#1, R15
	CMP.W	60(R1), R9 { JLO	.L40
	MOV.B	#0, R15
.L40:
	ADD.W	R9, R10
	MOV.W	R10, 12(R1)
	MOV.B	#1, R10
	CMP.W	R9, 12(R1) { JLO	.L41
	MOV.B	#0, R10
.L41:
	BIS.W	R10, R15
	MOV.W	76(R1), R10
	ADD.W	R11, R10
	ADD.W	R10, R15
	MOV.W	R15, 34(R1)
	MOV.W	R14, 40(R1)
.LVL30:
	.loc 2 450 5 is_stmt 1
	.loc 2 450 24 is_stmt 0
	MOV.W	62(R1), R10
	MOV.W	R12, R5
	AND.W	#511, R6
.LVL31:
	.loc 2 450 8
	MOV.W	22(R1), R14
	ADD.W	R8, R14
	MOV.W	R14, 22(R1)
.LVL32:
	MOV.B	#1, R15
.LVL33:
	CMP.W	84(R1), R14 { JLO	.L42
.LVL34:
	MOV.B	#0, R15
.L42:
	MOV.W	62(R1), R14
	ADD.W	78(R1), R14
	MOV.B	#1, R9
	CMP.W	R10, R14 { JLO	.L43
	MOV.B	#0, R9
.L43:
	ADD.W	R14, R15
	MOV.B	#1, R10
	CMP.W	R14, R15 { JLO	.L44
	MOV.B	#0, R10
.L44:
	BIS.W	R10, R9
	MOV.W	80(R1), R14
	ADD.W	R12, R14
	MOV.B	#1, R10
	CMP.W	R5, R14 { JLO	.L45
	MOV.B	#0, R10
.L45:
	ADD.W	R14, R9
	MOV.W	R9, 14(R1)
	MOV.B	#1, R9
	CMP.W	R14, 14(R1) { JLO	.L46
	MOV.B	#0, R9
.L46:
	BIS.W	R9, R10
	ADD.W	82(R1), R6
	ADD.W	R6, R10
	MOV.W	R10, 36(R1)
	MOV.W	R15, 42(R1)
.LVL35:
	.loc 2 451 32 is_stmt 1
	.loc 2 452 5
	.loc 2 448 8 is_stmt 0
	ADD.W	R4, R8
.LVL36:
	MOV.B	#1, R9
	CMP.W	R4, R8 { JLO	.L47
.LVL37:
	MOV.B	#0, R9
.L47:
	ADD.W	46(R1), R13
.LVL38:
	MOV.B	#1, R10
.LVL39:
	CMP.W	46(R1), R13 { JLO	.L48
	MOV.B	#0, R10
.L48:
	ADD.W	R13, R9
	MOV.B	#1, R14
	CMP.W	R13, R9 { JLO	.L49
	MOV.B	#0, R14
.L49:
	BIS.W	R14, R10
	ADD.W	58(R1), R12
	MOV.B	#1, R13
	CMP.W	58(R1), R12 { JLO	.L50
	MOV.B	#0, R13
.L50:
	ADD.W	R12, R10
	MOV.B	#1, R14
	CMP.W	R12, R10 { JLO	.L51
	MOV.B	#0, R14
.L51:
	BIS.W	R14, R13
	ADD.W	72(R1), R11
.LVL40:
	.loc 2 452 19
	ADD.W	R13, R11
	MOV.B	#1, R12
	CALL	#__mspabi_srlll
.LVL41:
	MOV.W	R12, 46(R1)
	MOV.W	R13, R6
	MOV.W	R14, R4
	MOV.W	R15, R5
	.loc 2 452 37
	MOV.W	50(R1), R8
	MOV.W	64(R1), R9
	MOV.W	@R1, R10
	MOV.W	52(R1), R11
	MOV.B	#57, R12
	CALL	#__mspabi_sllll
.LVL42:
	AND.W	#512, R15
	.loc 2 452 25
	MOV.B	#0, R14
	MOV.B	#1, R12
	CMP.W	R6, R6 { JLO	.L54
	MOV.B	#0, R12
.L54:
	BIS.W	R12, R14
	MOV.B	#0, R12
	ADD.W	R4, R14
	MOV.B	#1, R13
	CMP.W	R4, R14 { JLO	.L56
	MOV.B	#0, R13
.L56:
	BIS.W	R13, R12
	ADD.W	R15, R5
	.loc 2 452 13
	MOV.W	46(R1), @R7
	MOV.W	R6, 2(R7)
	MOV.W	R14, 4(R7)
	ADD.W	R5, R12
	MOV.W	R12, 6(R7)
	.loc 2 453 5 is_stmt 1
	.loc 2 453 37 is_stmt 0
	MOV.W	24(R1), R8
	MOV.W	66(R1), R9
	MOV.W	2(R1), R10
	MOV.W	54(R1), R11
	MOV.B	#57, R12
	CALL	#__mspabi_sllll
.LVL43:
	MOV.B	#0, R5
	MOV.W	R15, R6
	AND.W	#512, R6
	.loc 2 453 19
	MOV.W	50(R1), R8
	MOV.W	64(R1), R9
	MOV.W	@R1, R10
	MOV.W	52(R1), R11
	MOV.B	#1, R12
	CALL	#__mspabi_srlll
.LVL44:
	.loc 2 453 25
	MOV.B	#0, R10
	MOV.B	#1, R9
	CMP.W	R13, R13 { JLO	.L59
	MOV.B	#0, R9
.L59:
	BIS.W	R9, R10
	MOV.W	R14, R8
	MOV.B	#1, R9
	CMP.W	R5, R14 { JLO	.L60
	MOV.B	#0, R9
.L60:
	ADD.W	R14, R10
	MOV.B	#1, R14
	CMP.W	R8, R10 { JLO	.L61
	MOV.B	#0, R14
.L61:
	BIS.W	R14, R9
	ADD.W	R15, R6
	.loc 2 453 13
	MOV.W	R12, 8(R7)
.LVL45:
	MOV.W	R13, 10(R7)
	MOV.W	R10, 12(R7)
	ADD.W	R6, R9
	MOV.W	R9, 14(R7)
	.loc 2 454 5 is_stmt 1
	.loc 2 454 37 is_stmt 0
	MOV.W	26(R1), R8
	MOV.W	68(R1), R9
	MOV.W	4(R1), R10
	MOV.W	56(R1), R11
	MOV.B	#57, R12
	CALL	#__mspabi_sllll
.LVL46:
	MOV.B	#0, R5
	MOV.W	R15, R6
	AND.W	#512, R6
	.loc 2 454 19
	MOV.W	24(R1), R8
	MOV.W	66(R1), R9
	MOV.W	2(R1), R10
	MOV.W	54(R1), R11
	MOV.B	#1, R12
	CALL	#__mspabi_srlll
.LVL47:
	.loc 2 454 25
	MOV.B	#0, R10
	MOV.B	#1, R9
	CMP.W	R13, R13 { JLO	.L64
	MOV.B	#0, R9
.L64:
	BIS.W	R9, R10
	MOV.W	R14, R8
	MOV.B	#1, R9
	CMP.W	R5, R14 { JLO	.L65
	MOV.B	#0, R9
.L65:
	ADD.W	R14, R10
	MOV.B	#1, R14
	CMP.W	R8, R10 { JLO	.L66
	MOV.B	#0, R14
.L66:
	BIS.W	R14, R9
	ADD.W	R15, R6
	.loc 2 454 13
	MOV.W	R12, 16(R7)
	MOV.W	R13, 18(R7)
	MOV.W	R10, 20(R7)
	ADD.W	R6, R9
	MOV.W	R9, 22(R7)
	.loc 2 455 5 is_stmt 1
	.loc 2 455 37 is_stmt 0
	MOV.W	28(R1), R8
	MOV.W	70(R1), R9
	MOV.W	6(R1), R10
	MOV.W	44(R1), R11
	MOV.B	#57, R12
	CALL	#__mspabi_sllll
.LVL48:
	MOV.B	#0, R5
	MOV.W	R15, R6
	AND.W	#512, R6
	.loc 2 455 19
	MOV.W	26(R1), R8
	MOV.W	68(R1), R9
	MOV.W	4(R1), R10
	MOV.W	56(R1), R11
	MOV.B	#1, R12
	CALL	#__mspabi_srlll
.LVL49:
	.loc 2 455 25
	MOV.B	#0, R10
	MOV.B	#1, R9
	CMP.W	R13, R13 { JLO	.L69
	MOV.B	#0, R9
.L69:
	BIS.W	R9, R10
	MOV.W	R14, R8
	MOV.B	#1, R9
	CMP.W	R5, R14 { JLO	.L70
	MOV.B	#0, R9
.L70:
	ADD.W	R14, R10
	MOV.B	#1, R14
	CMP.W	R8, R10 { JLO	.L71
	MOV.B	#0, R14
.L71:
	BIS.W	R14, R9
	ADD.W	R15, R6
	.loc 2 455 13
	MOV.W	R12, 24(R7)
	MOV.W	R13, 26(R7)
	MOV.W	R10, 28(R7)
	ADD.W	R6, R9
	MOV.W	R9, 30(R7)
	.loc 2 456 5 is_stmt 1
	.loc 2 456 37 is_stmt 0
	MOV.W	16(R1), R8
	MOV.W	48(R1), R9
	MOV.W	8(R1), R10
	MOV.W	30(R1), R11
	MOV.B	#57, R12
	CALL	#__mspabi_sllll
.LVL50:
	MOV.B	#0, R5
	MOV.W	R15, R6
	AND.W	#512, R6
	.loc 2 456 19
	MOV.W	28(R1), R8
	MOV.W	70(R1), R9
	MOV.W	6(R1), R10
	MOV.W	44(R1), R11
	MOV.B	#1, R12
	CALL	#__mspabi_srlll
.LVL51:
	.loc 2 456 25
	MOV.B	#0, R10
	MOV.B	#1, R9
	CMP.W	R13, R13 { JLO	.L74
	MOV.B	#0, R9
.L74:
	BIS.W	R9, R10
	MOV.W	R14, R8
	MOV.B	#1, R9
	CMP.W	R5, R14 { JLO	.L75
	MOV.B	#0, R9
.L75:
	ADD.W	R14, R10
	MOV.B	#1, R14
	CMP.W	R8, R10 { JLO	.L76
	MOV.B	#0, R14
.L76:
	BIS.W	R14, R9
	ADD.W	R15, R6
	.loc 2 456 13
	MOV.W	R12, 32(R7)
	MOV.W	R13, 34(R7)
	MOV.W	R10, 36(R7)
	ADD.W	R6, R9
	MOV.W	R9, 38(R7)
	.loc 2 457 5 is_stmt 1
	.loc 2 457 37 is_stmt 0
	MOV.W	18(R1), R8
	MOV.W	38(R1), R9
	MOV.W	10(R1), R10
	MOV.W	32(R1), R11
	MOV.B	#57, R12
	CALL	#__mspabi_sllll
.LVL52:
	MOV.B	#0, R5
	MOV.W	R15, R6
	AND.W	#512, R6
	.loc 2 457 19
	MOV.W	16(R1), R8
	MOV.W	48(R1), R9
	MOV.W	8(R1), R10
	MOV.W	30(R1), R11
	MOV.B	#1, R12
	CALL	#__mspabi_srlll
.LVL53:
	.loc 2 457 25
	MOV.B	#0, R10
	MOV.B	#1, R9
	CMP.W	R13, R13 { JLO	.L79
	MOV.B	#0, R9
.L79:
	BIS.W	R9, R10
	MOV.W	R14, R8
	MOV.B	#1, R9
	CMP.W	R5, R14 { JLO	.L80
	MOV.B	#0, R9
.L80:
	ADD.W	R14, R10
	MOV.B	#1, R14
	CMP.W	R8, R10 { JLO	.L81
	MOV.B	#0, R14
.L81:
	BIS.W	R14, R9
	ADD.W	R15, R6
	.loc 2 457 13
	MOV.W	R12, 40(R7)
	MOV.W	R13, 42(R7)
	MOV.W	R10, 44(R7)
	ADD.W	R6, R9
	MOV.W	R9, 46(R7)
	.loc 2 458 5 is_stmt 1
	.loc 2 458 37 is_stmt 0
	MOV.W	20(R1), R8
	MOV.W	40(R1), R9
	MOV.W	12(R1), R10
	MOV.W	34(R1), R11
	MOV.B	#57, R12
	CALL	#__mspabi_sllll
.LVL54:
	MOV.B	#0, R5
	MOV.W	R15, R6
	AND.W	#512, R6
	.loc 2 458 19
	MOV.W	18(R1), R8
	MOV.W	38(R1), R9
	MOV.W	10(R1), R10
	MOV.W	32(R1), R11
	MOV.B	#1, R12
	CALL	#__mspabi_srlll
.LVL55:
	.loc 2 458 25
	MOV.B	#0, R10
	MOV.B	#1, R9
	CMP.W	R13, R13 { JLO	.L84
	MOV.B	#0, R9
.L84:
	BIS.W	R9, R10
	MOV.W	R14, R8
	MOV.B	#1, R9
	CMP.W	R5, R14 { JLO	.L85
	MOV.B	#0, R9
.L85:
	ADD.W	R14, R10
	MOV.B	#1, R14
	CMP.W	R8, R10 { JLO	.L86
	MOV.B	#0, R14
.L86:
	BIS.W	R14, R9
	ADD.W	R15, R6
	.loc 2 458 13
	MOV.W	R12, 48(R7)
	MOV.W	R13, 50(R7)
	MOV.W	R10, 52(R7)
	ADD.W	R6, R9
	MOV.W	R9, 54(R7)
	.loc 2 459 5 is_stmt 1
	.loc 2 459 37 is_stmt 0
	MOV.W	22(R1), R8
	MOV.W	42(R1), R9
	MOV.W	14(R1), R10
	MOV.W	36(R1), R11
	MOV.B	#57, R12
	CALL	#__mspabi_sllll
.LVL56:
	MOV.B	#0, R5
	MOV.W	R15, R6
	AND.W	#512, R6
	.loc 2 459 19
	MOV.W	20(R1), R8
	MOV.W	40(R1), R9
	MOV.W	12(R1), R10
	MOV.W	34(R1), R11
	MOV.B	#1, R12
	CALL	#__mspabi_srlll
.LVL57:
	.loc 2 459 25
	MOV.B	#0, R10
	MOV.B	#1, R9
	CMP.W	R13, R13 { JLO	.L89
	MOV.B	#0, R9
.L89:
	BIS.W	R9, R10
	MOV.W	R14, R8
	MOV.B	#1, R9
	CMP.W	R5, R14 { JLO	.L90
	MOV.B	#0, R9
.L90:
	ADD.W	R14, R10
	MOV.B	#1, R14
	CMP.W	R8, R10 { JLO	.L91
	MOV.B	#0, R14
.L91:
	BIS.W	R14, R9
	ADD.W	R15, R6
	.loc 2 459 13
	MOV.W	R12, 56(R7)
	MOV.W	R13, 58(R7)
	MOV.W	R10, 60(R7)
	ADD.W	R6, R9
	MOV.W	R9, 62(R7)
	.loc 2 460 5 is_stmt 1
	.loc 2 460 19 is_stmt 0
	MOV.W	22(R1), R8
	MOV.W	42(R1), R9
	MOV.W	14(R1), R10
	MOV.W	36(R1), R11
	MOV.B	#1, R12
	CALL	#__mspabi_srlll
.LVL58:
	.loc 2 460 13
	MOV.W	R12, 64(R7)
	MOV.W	R13, 66(R7)
	MOV.W	R14, 68(R7)
	MOV.W	R15, 70(R7)
.LVL59:
.LBE5:
.LBE4:
	.loc 1 3 1
	; start of epilogue
	ADD.W	#86, R1
.LCFI8:
	BR	#__mspabi_func_epilog_7
.LCFI9:
.LFE93:
	.size	w, .-w
	.section	.debug_frame,"",@progbits
.Lframe0:
	.4byte	.LECIE0-.LSCIE0
.LSCIE0:
	.4byte	0xffffffff
	.byte	0x3
	.string	""
	.uleb128 0x1
	.sleb128 -2
	.uleb128 0
	.byte	0xc
	.uleb128 0x1
	.uleb128 0x2
	.byte	0x80
	.uleb128 0x1
	.balign 4
.LECIE0:
.LSFDE0:
	.4byte	.LEFDE0-.LASFDE0
.LASFDE0:
	.4byte	.Lframe0
	.4byte	.LFB93
	.4byte	.LFE93-.LFB93
	.byte	0x4
	.4byte	.LCFI0-.LFB93
	.byte	0xe
	.uleb128 0x4
	.byte	0x8a
	.uleb128 0x2
	.byte	0x4
	.4byte	.LCFI1-.LCFI0
	.byte	0xe
	.uleb128 0x6
	.byte	0x89
	.uleb128 0x3
	.byte	0x4
	.4byte	.LCFI2-.LCFI1
	.byte	0xe
	.uleb128 0x8
	.byte	0x88
	.uleb128 0x4
	.byte	0x4
	.4byte	.LCFI3-.LCFI2
	.byte	0xe
	.uleb128 0xa
	.byte	0x87
	.uleb128 0x5
	.byte	0x4
	.4byte	.LCFI4-.LCFI3
	.byte	0xe
	.uleb128 0xc
	.byte	0x86
	.uleb128 0x6
	.byte	0x4
	.4byte	.LCFI5-.LCFI4
	.byte	0xe
	.uleb128 0xe
	.byte	0x85
	.uleb128 0x7
	.byte	0x4
	.4byte	.LCFI6-.LCFI5
	.byte	0xe
	.uleb128 0x10
	.byte	0x84
	.uleb128 0x8
	.byte	0x4
	.4byte	.LCFI7-.LCFI6
	.byte	0xe
	.uleb128 0x66
	.byte	0x4
	.4byte	.LCFI8-.LCFI7
	.byte	0xe
	.uleb128 0x10
	.byte	0x4
	.4byte	.LCFI9-.LCFI8
	.byte	0xe
	.uleb128 0x2
	.byte	0x84
	.uleb128 0x1
	.byte	0x85
	.uleb128 0
	.byte	0x11
	.uleb128 0x6
	.sleb128 -1
	.byte	0x11
	.uleb128 0x7
	.sleb128 -2
	.byte	0x11
	.uleb128 0x8
	.sleb128 -3
	.byte	0x11
	.uleb128 0x9
	.sleb128 -4
	.byte	0x11
	.uleb128 0xa
	.sleb128 -5
	.balign 4
.LEFDE0:
.text
.Letext0:
	.file 3 "/home/marian/Applications/msp430-gcc/msp430-gcc-9.3.1.11_linux64/msp430-elf/include/machine/_default_types.h"
	.file 4 "/home/marian/Applications/msp430-gcc/msp430-gcc-9.3.1.11_linux64/msp430-elf/include/sys/lock.h"
	.file 5 "/home/marian/Applications/msp430-gcc/msp430-gcc-9.3.1.11_linux64/msp430-elf/include/sys/_types.h"
	.file 6 "/home/marian/Applications/msp430-gcc/msp430-gcc-9.3.1.11_linux64/lib/gcc/msp430-elf/9.3.1/include/stddef.h"
	.file 7 "/home/marian/Applications/msp430-gcc/msp430-gcc-9.3.1.11_linux64/msp430-elf/include/sys/reent.h"
	.file 8 "/home/marian/Applications/msp430-gcc/msp430-gcc-9.3.1.11_linux64/msp430-elf/include/stdlib.h"
	.file 9 "/home/marian/Applications/msp430-gcc/msp430-gcc-9.3.1.11_linux64/msp430-elf/include/sys/_stdint.h"
	.file 10 "/home/marian/.hermes/cache/scratch/w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/util.h"
	.file 11 "/home/marian/.hermes/cache/scratch/w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field_9x58.h"
	.file 12 "/home/marian/.hermes/cache/scratch/w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/modinv64.h"
	.file 13 "/home/marian/.hermes/cache/scratch/w1492/libsecp521r1-5576d1da62415864b2046e0e208ad63f89d95258/p521/src/field.h"
	.section	.debug_info,"",@progbits
.Ldebug_info0:
	.4byte	0xc3d
	.2byte	0x4
	.4byte	.Ldebug_abbrev0
	.byte	0x4
	.uleb128 0x1
	.4byte	.LASF138
	.byte	0xc
	.4byte	.LASF139
	.4byte	.LASF140
	.4byte	.Ltext0
	.4byte	.Letext0-.Ltext0
	.4byte	.Ldebug_line0
	.uleb128 0x2
	.byte	0x2
	.byte	0x5
	.string	"int"
	.uleb128 0x3
	.byte	0x2
	.byte	0x7
	.4byte	.LASF0
	.uleb128 0x3
	.byte	0x4
	.byte	0x5
	.4byte	.LASF1
	.uleb128 0x3
	.byte	0x8
	.byte	0x5
	.4byte	.LASF2
	.uleb128 0x3
	.byte	0x8
	.byte	0x4
	.4byte	.LASF3
	.uleb128 0x3
	.byte	0x1
	.byte	0x6
	.4byte	.LASF4
	.uleb128 0x3
	.byte	0x1
	.byte	0x8
	.4byte	.LASF5
	.uleb128 0x3
	.byte	0x2
	.byte	0x5
	.4byte	.LASF6
	.uleb128 0x3
	.byte	0x2
	.byte	0x7
	.4byte	.LASF7
	.uleb128 0x3
	.byte	0x4
	.byte	0x7
	.4byte	.LASF8
	.uleb128 0x4
	.4byte	.LASF9
	.byte	0x3
	.byte	0x59
	.byte	0x18
	.4byte	0x3a
	.uleb128 0x4
	.4byte	.LASF10
	.byte	0x3
	.byte	0x5b
	.byte	0x19
	.4byte	0x83
	.uleb128 0x3
	.byte	0x8
	.byte	0x7
	.4byte	.LASF11
	.uleb128 0x4
	.4byte	.LASF12
	.byte	0x4
	.byte	0x7
	.byte	0xd
	.4byte	0x25
	.uleb128 0x4
	.4byte	.LASF13
	.byte	0x5
	.byte	0x10
	.byte	0xe
	.4byte	0x33
	.uleb128 0x4
	.4byte	.LASF14
	.byte	0x5
	.byte	0x27
	.byte	0xe
	.4byte	0x33
	.uleb128 0x5
	.4byte	.LASF15
	.byte	0x6
	.2byte	0x15e
	.byte	0x17
	.4byte	0x2c
	.uleb128 0x6
	.byte	0x4
	.byte	0x5
	.byte	0x4a
	.byte	0x3
	.4byte	0xdd
	.uleb128 0x7
	.4byte	.LASF16
	.byte	0x5
	.byte	0x4c
	.byte	0xc
	.4byte	0xae
	.uleb128 0x7
	.4byte	.LASF17
	.byte	0x5
	.byte	0x4d
	.byte	0x13
	.4byte	0xdd
	.byte	0
	.uleb128 0x8
	.4byte	0x4f
	.4byte	0xed
	.uleb128 0x9
	.4byte	0x2c
	.byte	0x3
	.byte	0
	.uleb128 0xa
	.byte	0x6
	.byte	0x5
	.byte	0x47
	.byte	0x9
	.4byte	0x111
	.uleb128 0xb
	.4byte	.LASF18
	.byte	0x5
	.byte	0x49
	.byte	0x7
	.4byte	0x25
	.byte	0
	.uleb128 0xb
	.4byte	.LASF19
	.byte	0x5
	.byte	0x4e
	.byte	0x5
	.4byte	0xbb
	.byte	0x2
	.byte	0
	.uleb128 0x4
	.4byte	.LASF20
	.byte	0x5
	.byte	0x4f
	.byte	0x3
	.4byte	0xed
	.uleb128 0x4
	.4byte	.LASF21
	.byte	0x5
	.byte	0x53
	.byte	0x1b
	.4byte	0x8a
	.uleb128 0xc
	.byte	0x2
	.uleb128 0x4
	.4byte	.LASF22
	.byte	0x7
	.byte	0x16
	.byte	0x19
	.4byte	0x64
	.uleb128 0xd
	.4byte	.LASF27
	.byte	0xe
	.byte	0x7
	.byte	0x2d
	.byte	0x8
	.4byte	0x191
	.uleb128 0xb
	.4byte	.LASF23
	.byte	0x7
	.byte	0x2f
	.byte	0x13
	.4byte	0x191
	.byte	0
	.uleb128 0xe
	.string	"_k"
	.byte	0x7
	.byte	0x30
	.byte	0x7
	.4byte	0x25
	.byte	0x2
	.uleb128 0xb
	.4byte	.LASF24
	.byte	0x7
	.byte	0x30
	.byte	0xb
	.4byte	0x25
	.byte	0x4
	.uleb128 0xb
	.4byte	.LASF25
	.byte	0x7
	.byte	0x30
	.byte	0x14
	.4byte	0x25
	.byte	0x6
	.uleb128 0xb
	.4byte	.LASF26
	.byte	0x7
	.byte	0x30
	.byte	0x1b
	.4byte	0x25
	.byte	0x8
	.uleb128 0xe
	.string	"_x"
	.byte	0x7
	.byte	0x31
	.byte	0xb
	.4byte	0x197
	.byte	0xa
	.byte	0
	.uleb128 0xf
	.byte	0x2
	.4byte	0x137
	.uleb128 0x8
	.4byte	0x12b
	.4byte	0x1a7
	.uleb128 0x9
	.4byte	0x2c
	.byte	0
	.byte	0
	.uleb128 0xd
	.4byte	.LASF28
	.byte	0x12
	.byte	0x7
	.byte	0x35
	.byte	0x8
	.4byte	0x22a
	.uleb128 0xb
	.4byte	.LASF29
	.byte	0x7
	.byte	0x37
	.byte	0x9
	.4byte	0x25
	.byte	0
	.uleb128 0xb
	.4byte	.LASF30
	.byte	0x7
	.byte	0x38
	.byte	0x9
	.4byte	0x25
	.byte	0x2
	.uleb128 0xb
	.4byte	.LASF31
	.byte	0x7
	.byte	0x39
	.byte	0x9
	.4byte	0x25
	.byte	0x4
	.uleb128 0xb
	.4byte	.LASF32
	.byte	0x7
	.byte	0x3a
	.byte	0x9
	.4byte	0x25
	.byte	0x6
	.uleb128 0xb
	.4byte	.LASF33
	.byte	0x7
	.byte	0x3b
	.byte	0x9
	.4byte	0x25
	.byte	0x8
	.uleb128 0xb
	.4byte	.LASF34
	.byte	0x7
	.byte	0x3c
	.byte	0x9
	.4byte	0x25
	.byte	0xa
	.uleb128 0xb
	.4byte	.LASF35
	.byte	0x7
	.byte	0x3d
	.byte	0x9
	.4byte	0x25
	.byte	0xc
	.uleb128 0xb
	.4byte	.LASF36
	.byte	0x7
	.byte	0x3e
	.byte	0x9
	.4byte	0x25
	.byte	0xe
	.uleb128 0xb
	.4byte	.LASF37
	.byte	0x7
	.byte	0x3f
	.byte	0x9
	.4byte	0x25
	.byte	0x10
	.byte	0
	.uleb128 0xd
	.4byte	.LASF38
	.byte	0x88
	.byte	0x7
	.byte	0x48
	.byte	0x8
	.4byte	0x26c
	.uleb128 0xb
	.4byte	.LASF39
	.byte	0x7
	.byte	0x49
	.byte	0xa
	.4byte	0x26c
	.byte	0
	.uleb128 0xb
	.4byte	.LASF40
	.byte	0x7
	.byte	0x4a
	.byte	0x9
	.4byte	0x26c
	.byte	0x40
	.uleb128 0xb
	.4byte	.LASF41
	.byte	0x7
	.byte	0x4c
	.byte	0xa
	.4byte	0x12b
	.byte	0x80
	.uleb128 0xb
	.4byte	.LASF42
	.byte	0x7
	.byte	0x4f
	.byte	0xa
	.4byte	0x12b
	.byte	0x84
	.byte	0
	.uleb128 0x8
	.4byte	0x129
	.4byte	0x27c
	.uleb128 0x9
	.4byte	0x2c
	.byte	0x1f
	.byte	0
	.uleb128 0xd
	.4byte	.LASF43
	.byte	0x46
	.byte	0x7
	.byte	0x53
	.byte	0x8
	.4byte	0x2be
	.uleb128 0xb
	.4byte	.LASF23
	.byte	0x7
	.byte	0x54
	.byte	0x12
	.4byte	0x2be
	.byte	0
	.uleb128 0xb
	.4byte	.LASF44
	.byte	0x7
	.byte	0x55
	.byte	0x6
	.4byte	0x25
	.byte	0x2
	.uleb128 0xb
	.4byte	.LASF45
	.byte	0x7
	.byte	0x56
	.byte	0x9
	.4byte	0x2c4
	.byte	0x4
	.uleb128 0xb
	.4byte	.LASF46
	.byte	0x7
	.byte	0x57
	.byte	0x20
	.4byte	0x2db
	.byte	0x44
	.byte	0
	.uleb128 0xf
	.byte	0x2
	.4byte	0x27c
	.uleb128 0x8
	.4byte	0x2d4
	.4byte	0x2d4
	.uleb128 0x9
	.4byte	0x2c
	.byte	0x1f
	.byte	0
	.uleb128 0xf
	.byte	0x2
	.4byte	0x2da
	.uleb128 0x10
	.uleb128 0xf
	.byte	0x2
	.4byte	0x22a
	.uleb128 0xd
	.4byte	.LASF47
	.byte	0x4
	.byte	0x7
	.byte	0x73
	.byte	0x8
	.4byte	0x309
	.uleb128 0xb
	.4byte	.LASF48
	.byte	0x7
	.byte	0x74
	.byte	0x11
	.4byte	0x309
	.byte	0
	.uleb128 0xb
	.4byte	.LASF49
	.byte	0x7
	.byte	0x75
	.byte	0x6
	.4byte	0x25
	.byte	0x2
	.byte	0
	.uleb128 0xf
	.byte	0x2
	.4byte	0x4f
	.uleb128 0xd
	.4byte	.LASF50
	.byte	0x12
	.byte	0x7
	.byte	0x97
	.byte	0x8
	.4byte	0x382
	.uleb128 0xe
	.string	"_p"
	.byte	0x7
	.byte	0x98
	.byte	0x12
	.4byte	0x309
	.byte	0
	.uleb128 0xe
	.string	"_r"
	.byte	0x7
	.byte	0x99
	.byte	0x7
	.4byte	0x25
	.byte	0x2
	.uleb128 0xe
	.string	"_w"
	.byte	0x7
	.byte	0x9a
	.byte	0x7
	.4byte	0x25
	.byte	0x4
	.uleb128 0xb
	.4byte	.LASF51
	.byte	0x7
	.byte	0x9b
	.byte	0x9
	.4byte	0x56
	.byte	0x6
	.uleb128 0xb
	.4byte	.LASF52
	.byte	0x7
	.byte	0x9c
	.byte	0x9
	.4byte	0x56
	.byte	0x8
	.uleb128 0xe
	.string	"_bf"
	.byte	0x7
	.byte	0x9d
	.byte	0x11
	.4byte	0x2e1
	.byte	0xa
	.uleb128 0xb
	.4byte	.LASF53
	.byte	0x7
	.byte	0x9e
	.byte	0x7
	.4byte	0x25
	.byte	0xe
	.uleb128 0xb
	.4byte	.LASF54
	.byte	0x7
	.byte	0xa0
	.byte	0x12
	.4byte	0x4e6
	.byte	0x10
	.byte	0
	.uleb128 0x11
	.4byte	0x30f
	.uleb128 0x12
	.4byte	.LASF55
	.byte	0x78
	.byte	0x7
	.2byte	0x172
	.byte	0x8
	.4byte	0x4e6
	.uleb128 0x13
	.4byte	.LASF56
	.byte	0x7
	.2byte	0x176
	.byte	0x7
	.4byte	0x25
	.byte	0
	.uleb128 0x13
	.4byte	.LASF57
	.byte	0x7
	.2byte	0x17b
	.byte	0xb
	.4byte	0x73e
	.byte	0x2
	.uleb128 0x13
	.4byte	.LASF58
	.byte	0x7
	.2byte	0x17b
	.byte	0x14
	.4byte	0x73e
	.byte	0x4
	.uleb128 0x13
	.4byte	.LASF59
	.byte	0x7
	.2byte	0x17b
	.byte	0x1e
	.4byte	0x73e
	.byte	0x6
	.uleb128 0x13
	.4byte	.LASF60
	.byte	0x7
	.2byte	0x17d
	.byte	0x8
	.4byte	0x25
	.byte	0x8
	.uleb128 0x13
	.4byte	.LASF61
	.byte	0x7
	.2byte	0x17f
	.byte	0x9
	.4byte	0x652
	.byte	0xa
	.uleb128 0x13
	.4byte	.LASF62
	.byte	0x7
	.2byte	0x181
	.byte	0x7
	.4byte	0x25
	.byte	0xc
	.uleb128 0x13
	.4byte	.LASF63
	.byte	0x7
	.2byte	0x183
	.byte	0x7
	.4byte	0x25
	.byte	0xe
	.uleb128 0x13
	.4byte	.LASF64
	.byte	0x7
	.2byte	0x184
	.byte	0x10
	.4byte	0x688
	.byte	0x10
	.uleb128 0x14
	.string	"_mp"
	.byte	0x7
	.2byte	0x186
	.byte	0x12
	.4byte	0x8a1
	.byte	0x12
	.uleb128 0x13
	.4byte	.LASF65
	.byte	0x7
	.2byte	0x188
	.byte	0x8
	.4byte	0x8b2
	.byte	0x14
	.uleb128 0x13
	.4byte	.LASF66
	.byte	0x7
	.2byte	0x18a
	.byte	0x7
	.4byte	0x25
	.byte	0x16
	.uleb128 0x13
	.4byte	.LASF67
	.byte	0x7
	.2byte	0x18d
	.byte	0x7
	.4byte	0x25
	.byte	0x18
	.uleb128 0x13
	.4byte	.LASF68
	.byte	0x7
	.2byte	0x18e
	.byte	0x9
	.4byte	0x652
	.byte	0x1a
	.uleb128 0x13
	.4byte	.LASF69
	.byte	0x7
	.2byte	0x190
	.byte	0x13
	.4byte	0x8b8
	.byte	0x1c
	.uleb128 0x13
	.4byte	.LASF70
	.byte	0x7
	.2byte	0x191
	.byte	0x10
	.4byte	0x8be
	.byte	0x1e
	.uleb128 0x13
	.4byte	.LASF71
	.byte	0x7
	.2byte	0x192
	.byte	0x9
	.4byte	0x652
	.byte	0x20
	.uleb128 0x13
	.4byte	.LASF72
	.byte	0x7
	.2byte	0x195
	.byte	0xc
	.4byte	0x8cf
	.byte	0x22
	.uleb128 0x13
	.4byte	.LASF43
	.byte	0x7
	.2byte	0x199
	.byte	0x13
	.4byte	0x2be
	.byte	0x24
	.uleb128 0x13
	.4byte	.LASF73
	.byte	0x7
	.2byte	0x19a
	.byte	0x12
	.4byte	0x27c
	.byte	0x26
	.uleb128 0x13
	.4byte	.LASF74
	.byte	0x7
	.2byte	0x19d
	.byte	0x10
	.4byte	0x6ff
	.byte	0x6c
	.uleb128 0x13
	.4byte	.LASF75
	.byte	0x7
	.2byte	0x19e
	.byte	0xb
	.4byte	0x73e
	.byte	0x72
	.uleb128 0x13
	.4byte	.LASF76
	.byte	0x7
	.2byte	0x19f
	.byte	0x17
	.4byte	0x8db
	.byte	0x74
	.uleb128 0x13
	.4byte	.LASF77
	.byte	0x7
	.2byte	0x1a0
	.byte	0x9
	.4byte	0x652
	.byte	0x76
	.byte	0
	.uleb128 0xf
	.byte	0x2
	.4byte	0x387
	.uleb128 0x11
	.4byte	0x4e6
	.uleb128 0xd
	.4byte	.LASF78
	.byte	0x3c
	.byte	0x7
	.byte	0xb3
	.byte	0x8
	.4byte	0x634
	.uleb128 0xe
	.string	"_p"
	.byte	0x7
	.byte	0xb4
	.byte	0x12
	.4byte	0x309
	.byte	0
	.uleb128 0xe
	.string	"_r"
	.byte	0x7
	.byte	0xb5
	.byte	0x7
	.4byte	0x25
	.byte	0x2
	.uleb128 0xe
	.string	"_w"
	.byte	0x7
	.byte	0xb6
	.byte	0x7
	.4byte	0x25
	.byte	0x4
	.uleb128 0xb
	.4byte	.LASF51
	.byte	0x7
	.byte	0xb7
	.byte	0x9
	.4byte	0x56
	.byte	0x6
	.uleb128 0xb
	.4byte	.LASF52
	.byte	0x7
	.byte	0xb8
	.byte	0x9
	.4byte	0x56
	.byte	0x8
	.uleb128 0xe
	.string	"_bf"
	.byte	0x7
	.byte	0xb9
	.byte	0x11
	.4byte	0x2e1
	.byte	0xa
	.uleb128 0xb
	.4byte	.LASF53
	.byte	0x7
	.byte	0xba
	.byte	0x7
	.4byte	0x25
	.byte	0xe
	.uleb128 0xb
	.4byte	.LASF54
	.byte	0x7
	.byte	0xbd
	.byte	0x12
	.4byte	0x4e6
	.byte	0x10
	.uleb128 0xb
	.4byte	.LASF79
	.byte	0x7
	.byte	0xc1
	.byte	0x8
	.4byte	0x129
	.byte	0x12
	.uleb128 0xb
	.4byte	.LASF80
	.byte	0x7
	.byte	0xc3
	.byte	0x1b
	.4byte	0x664
	.byte	0x14
	.uleb128 0xb
	.4byte	.LASF81
	.byte	0x7
	.byte	0xc5
	.byte	0x1b
	.4byte	0x68e
	.byte	0x16
	.uleb128 0xb
	.4byte	.LASF82
	.byte	0x7
	.byte	0xc8
	.byte	0xb
	.4byte	0x6b2
	.byte	0x18
	.uleb128 0xb
	.4byte	.LASF83
	.byte	0x7
	.byte	0xc9
	.byte	0x7
	.4byte	0x6cc
	.byte	0x1a
	.uleb128 0xe
	.string	"_ub"
	.byte	0x7
	.byte	0xcc
	.byte	0x11
	.4byte	0x2e1
	.byte	0x1c
	.uleb128 0xe
	.string	"_up"
	.byte	0x7
	.byte	0xcd
	.byte	0x12
	.4byte	0x309
	.byte	0x20
	.uleb128 0xe
	.string	"_ur"
	.byte	0x7
	.byte	0xce
	.byte	0x7
	.4byte	0x25
	.byte	0x22
	.uleb128 0xb
	.4byte	.LASF84
	.byte	0x7
	.byte	0xd1
	.byte	0x11
	.4byte	0x6d2
	.byte	0x24
	.uleb128 0xb
	.4byte	.LASF85
	.byte	0x7
	.byte	0xd2
	.byte	0x11
	.4byte	0x6e2
	.byte	0x27
	.uleb128 0xe
	.string	"_lb"
	.byte	0x7
	.byte	0xd5
	.byte	0x11
	.4byte	0x2e1
	.byte	0x28
	.uleb128 0xb
	.4byte	.LASF86
	.byte	0x7
	.byte	0xd8
	.byte	0x7
	.4byte	0x25
	.byte	0x2c
	.uleb128 0xb
	.4byte	.LASF87
	.byte	0x7
	.byte	0xd9
	.byte	0xa
	.4byte	0x96
	.byte	0x2e
	.uleb128 0xb
	.4byte	.LASF88
	.byte	0x7
	.byte	0xe0
	.byte	0xc
	.4byte	0x11d
	.byte	0x32
	.uleb128 0xb
	.4byte	.LASF89
	.byte	0x7
	.byte	0xe2
	.byte	0xe
	.4byte	0x111
	.byte	0x34
	.uleb128 0xb
	.4byte	.LASF90
	.byte	0x7
	.byte	0xe3
	.byte	0x9
	.4byte	0x25
	.byte	0x3a
	.byte	0
	.uleb128 0x15
	.4byte	0x25
	.4byte	0x652
	.uleb128 0x16
	.4byte	0x4e6
	.uleb128 0x16
	.4byte	0x129
	.uleb128 0x16
	.4byte	0x652
	.uleb128 0x16
	.4byte	0x25
	.byte	0
	.uleb128 0xf
	.byte	0x2
	.4byte	0x658
	.uleb128 0x3
	.byte	0x1
	.byte	0x8
	.4byte	.LASF91
	.uleb128 0x11
	.4byte	0x658
	.uleb128 0xf
	.byte	0x2
	.4byte	0x634
	.uleb128 0x15
	.4byte	0x25
	.4byte	0x688
	.uleb128 0x16
	.4byte	0x4e6
	.uleb128 0x16
	.4byte	0x129
	.uleb128 0x16
	.4byte	0x688
	.uleb128 0x16
	.4byte	0x25
	.byte	0
	.uleb128 0xf
	.byte	0x2
	.4byte	0x65f
	.uleb128 0xf
	.byte	0x2
	.4byte	0x66a
	.uleb128 0x15
	.4byte	0xa2
	.4byte	0x6b2
	.uleb128 0x16
	.4byte	0x4e6
	.uleb128 0x16
	.4byte	0x129
	.uleb128 0x16
	.4byte	0xa2
	.uleb128 0x16
	.4byte	0x25
	.byte	0
	.uleb128 0xf
	.byte	0x2
	.4byte	0x694
	.uleb128 0x15
	.4byte	0x25
	.4byte	0x6cc
	.uleb128 0x16
	.4byte	0x4e6
	.uleb128 0x16
	.4byte	0x129
	.byte	0
	.uleb128 0xf
	.byte	0x2
	.4byte	0x6b8
	.uleb128 0x8
	.4byte	0x4f
	.4byte	0x6e2
	.uleb128 0x9
	.4byte	0x2c
	.byte	0x2
	.byte	0
	.uleb128 0x8
	.4byte	0x4f
	.4byte	0x6f2
	.uleb128 0x9
	.4byte	0x2c
	.byte	0
	.byte	0
	.uleb128 0x5
	.4byte	.LASF92
	.byte	0x7
	.2byte	0x11d
	.byte	0x1a
	.4byte	0x4f1
	.uleb128 0x12
	.4byte	.LASF93
	.byte	0x6
	.byte	0x7
	.2byte	0x121
	.byte	0x8
	.4byte	0x738
	.uleb128 0x13
	.4byte	.LASF23
	.byte	0x7
	.2byte	0x123
	.byte	0x11
	.4byte	0x738
	.byte	0
	.uleb128 0x13
	.4byte	.LASF94
	.byte	0x7
	.2byte	0x124
	.byte	0x7
	.4byte	0x25
	.byte	0x2
	.uleb128 0x13
	.4byte	.LASF95
	.byte	0x7
	.2byte	0x125
	.byte	0xb
	.4byte	0x73e
	.byte	0x4
	.byte	0
	.uleb128 0xf
	.byte	0x2
	.4byte	0x6ff
	.uleb128 0xf
	.byte	0x2
	.4byte	0x6f2
	.uleb128 0x12
	.4byte	.LASF96
	.byte	0x16
	.byte	0x7
	.2byte	0x13d
	.byte	0x8
	.4byte	0x78b
	.uleb128 0x13
	.4byte	.LASF97
	.byte	0x7
	.2byte	0x13e
	.byte	0x12
	.4byte	0x78b
	.byte	0
	.uleb128 0x13
	.4byte	.LASF98
	.byte	0x7
	.2byte	0x13f
	.byte	0x12
	.4byte	0x78b
	.byte	0x6
	.uleb128 0x13
	.4byte	.LASF99
	.byte	0x7
	.2byte	0x140
	.byte	0x12
	.4byte	0x5d
	.byte	0xc
	.uleb128 0x13
	.4byte	.LASF100
	.byte	0x7
	.2byte	0x143
	.byte	0x24
	.4byte	0x83
	.byte	0xe
	.byte	0
	.uleb128 0x8
	.4byte	0x5d
	.4byte	0x79b
	.uleb128 0x9
	.4byte	0x2c
	.byte	0x2
	.byte	0
	.uleb128 0x12
	.4byte	.LASF101
	.byte	0x8
	.byte	0x7
	.2byte	0x156
	.byte	0x8
	.4byte	0x7e2
	.uleb128 0x13
	.4byte	.LASF102
	.byte	0x7
	.2byte	0x159
	.byte	0x13
	.4byte	0x191
	.byte	0
	.uleb128 0x13
	.4byte	.LASF103
	.byte	0x7
	.2byte	0x15a
	.byte	0x7
	.4byte	0x25
	.byte	0x2
	.uleb128 0x13
	.4byte	.LASF104
	.byte	0x7
	.2byte	0x15b
	.byte	0x13
	.4byte	0x191
	.byte	0x4
	.uleb128 0x13
	.4byte	.LASF105
	.byte	0x7
	.2byte	0x15c
	.byte	0x14
	.4byte	0x7e2
	.byte	0x6
	.byte	0
	.uleb128 0xf
	.byte	0x2
	.4byte	0x191
	.uleb128 0x12
	.4byte	.LASF106
	.byte	0x3c
	.byte	0x7
	.2byte	0x160
	.byte	0x8
	.4byte	0x891
	.uleb128 0x13
	.4byte	.LASF107
	.byte	0x7
	.2byte	0x163
	.byte	0x9
	.4byte	0x652
	.byte	0
	.uleb128 0x13
	.4byte	.LASF108
	.byte	0x7
	.2byte	0x164
	.byte	0xe
	.4byte	0x111
	.byte	0x2
	.uleb128 0x13
	.4byte	.LASF109
	.byte	0x7
	.2byte	0x165
	.byte	0xe
	.4byte	0x111
	.byte	0x8
	.uleb128 0x13
	.4byte	.LASF110
	.byte	0x7
	.2byte	0x166
	.byte	0xe
	.4byte	0x111
	.byte	0xe
	.uleb128 0x13
	.4byte	.LASF111
	.byte	0x7
	.2byte	0x167
	.byte	0x8
	.4byte	0x891
	.byte	0x14
	.uleb128 0x13
	.4byte	.LASF112
	.byte	0x7
	.2byte	0x168
	.byte	0x7
	.4byte	0x25
	.byte	0x1c
	.uleb128 0x13
	.4byte	.LASF113
	.byte	0x7
	.2byte	0x169
	.byte	0xe
	.4byte	0x111
	.byte	0x1e
	.uleb128 0x13
	.4byte	.LASF114
	.byte	0x7
	.2byte	0x16a
	.byte	0xe
	.4byte	0x111
	.byte	0x24
	.uleb128 0x13
	.4byte	.LASF115
	.byte	0x7
	.2byte	0x16b
	.byte	0xe
	.4byte	0x111
	.byte	0x2a
	.uleb128 0x13
	.4byte	.LASF116
	.byte	0x7
	.2byte	0x16c
	.byte	0xe
	.4byte	0x111
	.byte	0x30
	.uleb128 0x13
	.4byte	.LASF117
	.byte	0x7
	.2byte	0x16d
	.byte	0xe
	.4byte	0x111
	.byte	0x36
	.byte	0
	.uleb128 0x8
	.4byte	0x658
	.4byte	0x8a1
	.uleb128 0x9
	.4byte	0x2c
	.byte	0x7
	.byte	0
	.uleb128 0xf
	.byte	0x2
	.4byte	0x79b
	.uleb128 0x17
	.4byte	0x8b2
	.uleb128 0x16
	.4byte	0x4e6
	.byte	0
	.uleb128 0xf
	.byte	0x2
	.4byte	0x8a7
	.uleb128 0xf
	.byte	0x2
	.4byte	0x744
	.uleb128 0xf
	.byte	0x2
	.4byte	0x1a7
	.uleb128 0x17
	.4byte	0x8cf
	.uleb128 0x16
	.4byte	0x25
	.byte	0
	.uleb128 0xf
	.byte	0x2
	.4byte	0x8d5
	.uleb128 0xf
	.byte	0x2
	.4byte	0x8c4
	.uleb128 0xf
	.byte	0x2
	.4byte	0x7e8
	.uleb128 0x18
	.4byte	.LASF118
	.byte	0x7
	.2byte	0x1a3
	.byte	0x22
	.4byte	0x382
	.uleb128 0x18
	.4byte	.LASF119
	.byte	0x7
	.2byte	0x1a4
	.byte	0x22
	.4byte	0x382
	.uleb128 0x18
	.4byte	.LASF120
	.byte	0x7
	.2byte	0x1a5
	.byte	0x22
	.4byte	0x382
	.uleb128 0x18
	.4byte	.LASF121
	.byte	0x7
	.2byte	0x2fd
	.byte	0x17
	.4byte	0x4e6
	.uleb128 0x18
	.4byte	.LASF122
	.byte	0x7
	.2byte	0x2fe
	.byte	0x1e
	.4byte	0x4ec
	.uleb128 0xf
	.byte	0x2
	.4byte	0x928
	.uleb128 0x19
	.uleb128 0x1a
	.4byte	.LASF123
	.byte	0x8
	.byte	0x5f
	.byte	0xe
	.4byte	0x652
	.uleb128 0x4
	.4byte	.LASF124
	.byte	0x9
	.byte	0x25
	.byte	0x13
	.4byte	0x6b
	.uleb128 0x4
	.4byte	.LASF125
	.byte	0x9
	.byte	0x26
	.byte	0x14
	.4byte	0x77
	.uleb128 0xa
	.byte	0x4
	.byte	0xa
	.byte	0x63
	.byte	0x9
	.4byte	0x970
	.uleb128 0xe
	.string	"fn"
	.byte	0xa
	.byte	0x64
	.byte	0xc
	.4byte	0x980
	.byte	0
	.uleb128 0xb
	.4byte	.LASF126
	.byte	0xa
	.byte	0x65
	.byte	0x11
	.4byte	0x922
	.byte	0x2
	.byte	0
	.uleb128 0x17
	.4byte	0x980
	.uleb128 0x16
	.4byte	0x688
	.uleb128 0x16
	.4byte	0x129
	.byte	0
	.uleb128 0xf
	.byte	0x2
	.4byte	0x970
	.uleb128 0x4
	.4byte	.LASF127
	.byte	0xa
	.byte	0x66
	.byte	0x3
	.4byte	0x94d
	.uleb128 0x11
	.4byte	0x986
	.uleb128 0x1b
	.4byte	.LASF128
	.byte	0xa
	.byte	0x7c
	.byte	0x21
	.4byte	0x992
	.uleb128 0x1b
	.4byte	.LASF129
	.byte	0xa
	.byte	0x81
	.byte	0x21
	.4byte	0x992
	.uleb128 0xa
	.byte	0x48
	.byte	0xb
	.byte	0x10
	.byte	0x9
	.4byte	0x9c4
	.uleb128 0xe
	.string	"n"
	.byte	0xb
	.byte	0x11
	.byte	0xe
	.4byte	0x9c4
	.byte	0
	.byte	0
	.uleb128 0x8
	.4byte	0x941
	.4byte	0x9d4
	.uleb128 0x9
	.4byte	0x2c
	.byte	0x8
	.byte	0
	.uleb128 0x4
	.4byte	.LASF130
	.byte	0xb
	.byte	0x13
	.byte	0x3
	.4byte	0x9af
	.uleb128 0x11
	.4byte	0x9d4
	.uleb128 0x1c
	.4byte	.LASF135
	.byte	0xd
	.byte	0x2f
	.byte	0x16
	.4byte	0x9e0
	.byte	0x48
	.byte	0x1
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.uleb128 0xa
	.byte	0x48
	.byte	0xc
	.byte	0x14
	.byte	0x9
	.4byte	0xa4f
	.uleb128 0xe
	.string	"v"
	.byte	0xc
	.byte	0x15
	.byte	0xd
	.4byte	0xa4f
	.byte	0
	.byte	0
	.uleb128 0x8
	.4byte	0x935
	.4byte	0xa5f
	.uleb128 0x9
	.4byte	0x2c
	.byte	0x8
	.byte	0
	.uleb128 0x4
	.4byte	.LASF131
	.byte	0xc
	.byte	0x16
	.byte	0x3
	.4byte	0xa3a
	.uleb128 0xa
	.byte	0x50
	.byte	0xc
	.byte	0x18
	.byte	0x9
	.4byte	0xa8f
	.uleb128 0xb
	.4byte	.LASF132
	.byte	0xc
	.byte	0x1b
	.byte	0x1c
	.4byte	0xa5f
	.byte	0
	.uleb128 0xb
	.4byte	.LASF133
	.byte	0xc
	.byte	0x1e
	.byte	0xe
	.4byte	0x941
	.byte	0x48
	.byte	0
	.uleb128 0x4
	.4byte	.LASF134
	.byte	0xc
	.byte	0x1f
	.byte	0x3
	.4byte	0xa6b
	.uleb128 0x11
	.4byte	0xa8f
	.uleb128 0x1d
	.4byte	.LASF136
	.byte	0x2
	.2byte	0x191
	.byte	0x24
	.4byte	0xa9b
	.byte	0x50
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0x3f
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0x3f
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0x3f
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0x3f
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0x3f
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0x3f
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0x3f
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0x3f
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0x1
	.byte	0
	.byte	0
	.byte	0
	.byte	0
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0xff
	.byte	0x3f
	.uleb128 0x1e
	.string	"w"
	.byte	0x1
	.byte	0x3
	.byte	0x6
	.4byte	.LFB93
	.4byte	.LFE93-.LFB93
	.uleb128 0x1
	.byte	0x9c
	.4byte	0xb9e
	.uleb128 0x1f
	.string	"r"
	.byte	0x1
	.byte	0x3
	.byte	0x11
	.4byte	0xb9e
	.4byte	.LLST0
	.uleb128 0x20
	.4byte	0xba4
	.4byte	.LBB4
	.4byte	.LBE4-.LBB4
	.byte	0x1
	.byte	0x3
	.byte	0x16
	.uleb128 0x21
	.4byte	0xbae
	.4byte	.LLST1
	.uleb128 0x22
	.4byte	0xbb9
	.4byte	.LLST2
	.uleb128 0x22
	.4byte	0xbc5
	.4byte	.LLST3
	.uleb128 0x22
	.4byte	0xbd1
	.4byte	.LLST4
	.uleb128 0x22
	.4byte	0xbdd
	.4byte	.LLST5
	.uleb128 0x22
	.4byte	0xbe9
	.4byte	.LLST6
	.uleb128 0x22
	.4byte	0xbf5
	.4byte	.LLST7
	.uleb128 0x22
	.4byte	0xc01
	.4byte	.LLST8
	.uleb128 0x22
	.4byte	0xc0d
	.4byte	.LLST9
	.uleb128 0x22
	.4byte	0xc19
	.4byte	.LLST10
	.uleb128 0x22
	.4byte	0xc25
	.4byte	.LLST11
	.uleb128 0x22
	.4byte	0xc32
	.4byte	.LLST12
	.byte	0
	.byte	0
	.uleb128 0xf
	.byte	0x2
	.4byte	0x9d4
	.uleb128 0x23
	.4byte	.LASF141
	.byte	0x2
	.2byte	0x1bb
	.byte	0xd
	.byte	0x1
	.uleb128 0x24
	.string	"r"
	.byte	0x2
	.2byte	0x1bb
	.byte	0x28
	.4byte	0xb9e
	.uleb128 0x25
	.string	"t0"
	.byte	0x2
	.2byte	0x1bc
	.byte	0xe
	.4byte	0x941
	.uleb128 0x25
	.string	"t1"
	.byte	0x2
	.2byte	0x1bc
	.byte	0x1c
	.4byte	0x941
	.uleb128 0x25
	.string	"t2"
	.byte	0x2
	.2byte	0x1bc
	.byte	0x2a
	.4byte	0x941
	.uleb128 0x25
	.string	"t3"
	.byte	0x2
	.2byte	0x1bc
	.byte	0x38
	.4byte	0x941
	.uleb128 0x25
	.string	"t4"
	.byte	0x2
	.2byte	0x1bc
	.byte	0x46
	.4byte	0x941
	.uleb128 0x25
	.string	"t5"
	.byte	0x2
	.2byte	0x1bd
	.byte	0xe
	.4byte	0x941
	.uleb128 0x25
	.string	"t6"
	.byte	0x2
	.2byte	0x1bd
	.byte	0x1c
	.4byte	0x941
	.uleb128 0x25
	.string	"t7"
	.byte	0x2
	.2byte	0x1bd
	.byte	0x2a
	.4byte	0x941
	.uleb128 0x25
	.string	"t8"
	.byte	0x2
	.2byte	0x1bd
	.byte	0x38
	.4byte	0x941
	.uleb128 0x26
	.4byte	.LASF137
	.byte	0x2
	.2byte	0x1be
	.byte	0xe
	.4byte	0x941
	.uleb128 0x25
	.string	"one"
	.byte	0x2
	.2byte	0x1bf
	.byte	0xe
	.4byte	0x941
	.byte	0
	.byte	0
	.section	.debug_abbrev,"",@progbits
.Ldebug_abbrev0:
	.uleb128 0x1
	.uleb128 0x11
	.byte	0x1
	.uleb128 0x25
	.uleb128 0xe
	.uleb128 0x13
	.uleb128 0xb
	.uleb128 0x3
	.uleb128 0xe
	.uleb128 0x1b
	.uleb128 0xe
	.uleb128 0x11
	.uleb128 0x1
	.uleb128 0x12
	.uleb128 0x6
	.uleb128 0x10
	.uleb128 0x17
	.byte	0
	.byte	0
	.uleb128 0x2
	.uleb128 0x24
	.byte	0
	.uleb128 0xb
	.uleb128 0xb
	.uleb128 0x3e
	.uleb128 0xb
	.uleb128 0x3
	.uleb128 0x8
	.byte	0
	.byte	0
	.uleb128 0x3
	.uleb128 0x24
	.byte	0
	.uleb128 0xb
	.uleb128 0xb
	.uleb128 0x3e
	.uleb128 0xb
	.uleb128 0x3
	.uleb128 0xe
	.byte	0
	.byte	0
	.uleb128 0x4
	.uleb128 0x16
	.byte	0
	.uleb128 0x3
	.uleb128 0xe
	.uleb128 0x3a
	.uleb128 0xb
	.uleb128 0x3b
	.uleb128 0xb
	.uleb128 0x39
	.uleb128 0xb
	.uleb128 0x49
	.uleb128 0x13
	.byte	0
	.byte	0
	.uleb128 0x5
	.uleb128 0x16
	.byte	0
	.uleb128 0x3
	.uleb128 0xe
	.uleb128 0x3a
	.uleb128 0xb
	.uleb128 0x3b
	.uleb128 0x5
	.uleb128 0x39
	.uleb128 0xb
	.uleb128 0x49
	.uleb128 0x13
	.byte	0
	.byte	0
	.uleb128 0x6
	.uleb128 0x17
	.byte	0x1
	.uleb128 0xb
	.uleb128 0xb
	.uleb128 0x3a
	.uleb128 0xb
	.uleb128 0x3b
	.uleb128 0xb
	.uleb128 0x39
	.uleb128 0xb
	.uleb128 0x1
	.uleb128 0x13
	.byte	0
	.byte	0
	.uleb128 0x7
	.uleb128 0xd
	.byte	0
	.uleb128 0x3
	.uleb128 0xe
	.uleb128 0x3a
	.uleb128 0xb
	.uleb128 0x3b
	.uleb128 0xb
	.uleb128 0x39
	.uleb128 0xb
	.uleb128 0x49
	.uleb128 0x13
	.byte	0
	.byte	0
	.uleb128 0x8
	.uleb128 0x1
	.byte	0x1
	.uleb128 0x49
	.uleb128 0x13
	.uleb128 0x1
	.uleb128 0x13
	.byte	0
	.byte	0
	.uleb128 0x9
	.uleb128 0x21
	.byte	0
	.uleb128 0x49
	.uleb128 0x13
	.uleb128 0x2f
	.uleb128 0xb
	.byte	0
	.byte	0
	.uleb128 0xa
	.uleb128 0x13
	.byte	0x1
	.uleb128 0xb
	.uleb128 0xb
	.uleb128 0x3a
	.uleb128 0xb
	.uleb128 0x3b
	.uleb128 0xb
	.uleb128 0x39
	.uleb128 0xb
	.uleb128 0x1
	.uleb128 0x13
	.byte	0
	.byte	0
	.uleb128 0xb
	.uleb128 0xd
	.byte	0
	.uleb128 0x3
	.uleb128 0xe
	.uleb128 0x3a
	.uleb128 0xb
	.uleb128 0x3b
	.uleb128 0xb
	.uleb128 0x39
	.uleb128 0xb
	.uleb128 0x49
	.uleb128 0x13
	.uleb128 0x38
	.uleb128 0xb
	.byte	0
	.byte	0
	.uleb128 0xc
	.uleb128 0xf
	.byte	0
	.uleb128 0xb
	.uleb128 0xb
	.byte	0
	.byte	0
	.uleb128 0xd
	.uleb128 0x13
	.byte	0x1
	.uleb128 0x3
	.uleb128 0xe
	.uleb128 0xb
	.uleb128 0xb
	.uleb128 0x3a
	.uleb128 0xb
	.uleb128 0x3b
	.uleb128 0xb
	.uleb128 0x39
	.uleb128 0xb
	.uleb128 0x1
	.uleb128 0x13
	.byte	0
	.byte	0
	.uleb128 0xe
	.uleb128 0xd
	.byte	0
	.uleb128 0x3
	.uleb128 0x8
	.uleb128 0x3a
	.uleb128 0xb
	.uleb128 0x3b
	.uleb128 0xb
	.uleb128 0x39
	.uleb128 0xb
	.uleb128 0x49
	.uleb128 0x13
	.uleb128 0x38
	.uleb128 0xb
	.byte	0
	.byte	0
	.uleb128 0xf
	.uleb128 0xf
	.byte	0
	.uleb128 0xb
	.uleb128 0xb
	.uleb128 0x49
	.uleb128 0x13
	.byte	0
	.byte	0
	.uleb128 0x10
	.uleb128 0x15
	.byte	0
	.uleb128 0x27
	.uleb128 0x19
	.byte	0
	.byte	0
	.uleb128 0x11
	.uleb128 0x26
	.byte	0
	.uleb128 0x49
	.uleb128 0x13
	.byte	0
	.byte	0
	.uleb128 0x12
	.uleb128 0x13
	.byte	0x1
	.uleb128 0x3
	.uleb128 0xe
	.uleb128 0xb
	.uleb128 0xb
	.uleb128 0x3a
	.uleb128 0xb
	.uleb128 0x3b
	.uleb128 0x5
	.uleb128 0x39
	.uleb128 0xb
	.uleb128 0x1
	.uleb128 0x13
	.byte	0
	.byte	0
	.uleb128 0x13
	.uleb128 0xd
	.byte	0
	.uleb128 0x3
	.uleb128 0xe
	.uleb128 0x3a
	.uleb128 0xb
	.uleb128 0x3b
	.uleb128 0x5
	.uleb128 0x39
	.uleb128 0xb
	.uleb128 0x49
	.uleb128 0x13
	.uleb128 0x38
	.uleb128 0xb
	.byte	0
	.byte	0
	.uleb128 0x14
	.uleb128 0xd
	.byte	0
	.uleb128 0x3
	.uleb128 0x8
	.uleb128 0x3a
	.uleb128 0xb
	.uleb128 0x3b
	.uleb128 0x5
	.uleb128 0x39
	.uleb128 0xb
	.uleb128 0x49
	.uleb128 0x13
	.uleb128 0x38
	.uleb128 0xb
	.byte	0
	.byte	0
	.uleb128 0x15
	.uleb128 0x15
	.byte	0x1
	.uleb128 0x27
	.uleb128 0x19
	.uleb128 0x49
	.uleb128 0x13
	.uleb128 0x1
	.uleb128 0x13
	.byte	0
	.byte	0
	.uleb128 0x16
	.uleb128 0x5
	.byte	0
	.uleb128 0x49
	.uleb128 0x13
	.byte	0
	.byte	0
	.uleb128 0x17
	.uleb128 0x15
	.byte	0x1
	.uleb128 0x27
	.uleb128 0x19
	.uleb128 0x1
	.uleb128 0x13
	.byte	0
	.byte	0
	.uleb128 0x18
	.uleb128 0x34
	.byte	0
	.uleb128 0x3
	.uleb128 0xe
	.uleb128 0x3a
	.uleb128 0xb
	.uleb128 0x3b
	.uleb128 0x5
	.uleb128 0x39
	.uleb128 0xb
	.uleb128 0x49
	.uleb128 0x13
	.uleb128 0x3f
	.uleb128 0x19
	.uleb128 0x3c
	.uleb128 0x19
	.byte	0
	.byte	0
	.uleb128 0x19
	.uleb128 0x26
	.byte	0
	.byte	0
	.byte	0
	.uleb128 0x1a
	.uleb128 0x34
	.byte	0
	.uleb128 0x3
	.uleb128 0xe
	.uleb128 0x3a
	.uleb128 0xb
	.uleb128 0x3b
	.uleb128 0xb
	.uleb128 0x39
	.uleb128 0xb
	.uleb128 0x49
	.uleb128 0x13
	.uleb128 0x3f
	.uleb128 0x19
	.uleb128 0x3c
	.uleb128 0x19
	.byte	0
	.byte	0
	.uleb128 0x1b
	.uleb128 0x34
	.byte	0
	.uleb128 0x3
	.uleb128 0xe
	.uleb128 0x3a
	.uleb128 0xb
	.uleb128 0x3b
	.uleb128 0xb
	.uleb128 0x39
	.uleb128 0xb
	.uleb128 0x49
	.uleb128 0x13
	.byte	0
	.byte	0
	.uleb128 0x1c
	.uleb128 0x34
	.byte	0
	.uleb128 0x3
	.uleb128 0xe
	.uleb128 0x3a
	.uleb128 0xb
	.uleb128 0x3b
	.uleb128 0xb
	.uleb128 0x39
	.uleb128 0xb
	.uleb128 0x49
	.uleb128 0x13
	.uleb128 0x1c
	.uleb128 0xa
	.byte	0
	.byte	0
	.uleb128 0x1d
	.uleb128 0x34
	.byte	0
	.uleb128 0x3
	.uleb128 0xe
	.uleb128 0x3a
	.uleb128 0xb
	.uleb128 0x3b
	.uleb128 0x5
	.uleb128 0x39
	.uleb128 0xb
	.uleb128 0x49
	.uleb128 0x13
	.uleb128 0x1c
	.uleb128 0xa
	.byte	0
	.byte	0
	.uleb128 0x1e
	.uleb128 0x2e
	.byte	0x1
	.uleb128 0x3f
	.uleb128 0x19
	.uleb128 0x3
	.uleb128 0x8
	.uleb128 0x3a
	.uleb128 0xb
	.uleb128 0x3b
	.uleb128 0xb
	.uleb128 0x39
	.uleb128 0xb
	.uleb128 0x27
	.uleb128 0x19
	.uleb128 0x11
	.uleb128 0x1
	.uleb128 0x12
	.uleb128 0x6
	.uleb128 0x40
	.uleb128 0x18
	.uleb128 0x2116
	.uleb128 0x19
	.uleb128 0x1
	.uleb128 0x13
	.byte	0
	.byte	0
	.uleb128 0x1f
	.uleb128 0x5
	.byte	0
	.uleb128 0x3
	.uleb128 0x8
	.uleb128 0x3a
	.uleb128 0xb
	.uleb128 0x3b
	.uleb128 0xb
	.uleb128 0x39
	.uleb128 0xb
	.uleb128 0x49
	.uleb128 0x13
	.uleb128 0x2
	.uleb128 0x17
	.byte	0
	.byte	0
	.uleb128 0x20
	.uleb128 0x1d
	.byte	0x1
	.uleb128 0x31
	.uleb128 0x13
	.uleb128 0x11
	.uleb128 0x1
	.uleb128 0x12
	.uleb128 0x6
	.uleb128 0x58
	.uleb128 0xb
	.uleb128 0x59
	.uleb128 0xb
	.uleb128 0x57
	.uleb128 0xb
	.byte	0
	.byte	0
	.uleb128 0x21
	.uleb128 0x5
	.byte	0
	.uleb128 0x31
	.uleb128 0x13
	.uleb128 0x2
	.uleb128 0x17
	.byte	0
	.byte	0
	.uleb128 0x22
	.uleb128 0x34
	.byte	0
	.uleb128 0x31
	.uleb128 0x13
	.uleb128 0x2
	.uleb128 0x17
	.byte	0
	.byte	0
	.uleb128 0x23
	.uleb128 0x2e
	.byte	0x1
	.uleb128 0x3
	.uleb128 0xe
	.uleb128 0x3a
	.uleb128 0xb
	.uleb128 0x3b
	.uleb128 0x5
	.uleb128 0x39
	.uleb128 0xb
	.uleb128 0x27
	.uleb128 0x19
	.uleb128 0x20
	.uleb128 0xb
	.byte	0
	.byte	0
	.uleb128 0x24
	.uleb128 0x5
	.byte	0
	.uleb128 0x3
	.uleb128 0x8
	.uleb128 0x3a
	.uleb128 0xb
	.uleb128 0x3b
	.uleb128 0x5
	.uleb128 0x39
	.uleb128 0xb
	.uleb128 0x49
	.uleb128 0x13
	.byte	0
	.byte	0
	.uleb128 0x25
	.uleb128 0x34
	.byte	0
	.uleb128 0x3
	.uleb128 0x8
	.uleb128 0x3a
	.uleb128 0xb
	.uleb128 0x3b
	.uleb128 0x5
	.uleb128 0x39
	.uleb128 0xb
	.uleb128 0x49
	.uleb128 0x13
	.byte	0
	.byte	0
	.uleb128 0x26
	.uleb128 0x34
	.byte	0
	.uleb128 0x3
	.uleb128 0xe
	.uleb128 0x3a
	.uleb128 0xb
	.uleb128 0x3b
	.uleb128 0x5
	.uleb128 0x39
	.uleb128 0xb
	.uleb128 0x49
	.uleb128 0x13
	.byte	0
	.byte	0
	.byte	0
	.section	.debug_loc,"",@progbits
.Ldebug_loc0:
.LLST0:
	.4byte	.LVL0-.Ltext0
	.4byte	.LVL11-.Ltext0
	.2byte	0x1
	.byte	0x5c
	.4byte	.LVL11-.Ltext0
	.4byte	.LFE93-.Ltext0
	.2byte	0x1
	.byte	0x57
	.4byte	0
	.4byte	0
.LLST1:
	.4byte	.LVL1-.Ltext0
	.4byte	.LVL11-.Ltext0
	.2byte	0x1
	.byte	0x5c
	.4byte	.LVL11-.Ltext0
	.4byte	.LVL59-.Ltext0
	.2byte	0x1
	.byte	0x57
	.4byte	0
	.4byte	0
.LLST2:
	.4byte	.LVL2-.Ltext0
	.4byte	.LVL11-.Ltext0
	.2byte	0xf
	.byte	0x54
	.byte	0x93
	.uleb128 0x2
	.byte	0x7c
	.sleb128 2
	.byte	0x93
	.uleb128 0x2
	.byte	0x7c
	.sleb128 4
	.byte	0x93
	.uleb128 0x2
	.byte	0x7c
	.sleb128 6
	.byte	0x93
	.uleb128 0x2
	.4byte	.LVL11-.Ltext0
	.4byte	.LVL13-.Ltext0
	.2byte	0xf
	.byte	0x54
	.byte	0x93
	.uleb128 0x2
	.byte	0x77
	.sleb128 2
	.byte	0x93
	.uleb128 0x2
	.byte	0x77
	.sleb128 4
	.byte	0x93
	.uleb128 0x2
	.byte	0x77
	.sleb128 6
	.byte	0x93
	.uleb128 0x2
	.4byte	0
	.4byte	0
.LLST3:
	.4byte	.LVL3-.Ltext0
	.4byte	.LVL15-.Ltext0
	.2byte	0x11
	.byte	0x5a
	.byte	0x93
	.uleb128 0x2
	.byte	0x71
	.sleb128 0
	.byte	0x93
	.uleb128 0x2
	.byte	0x91
	.sleb128 -100
	.byte	0x93
	.uleb128 0x2
	.byte	0x91
	.sleb128 -78
	.byte	0x93
	.uleb128 0x2
	.4byte	.LVL16-.Ltext0
	.4byte	.LVL17-.Ltext0
	.2byte	0xf
	.byte	0x91
	.sleb128 -52
	.byte	0x93
	.uleb128 0x2
	.byte	0x91
	.sleb128 -38
	.byte	0x93
	.uleb128 0x2
	.byte	0x71
	.sleb128 0
	.byte	0x93
	.uleb128 0x2
	.byte	0x5f
	.byte	0x93
	.uleb128 0x2
	.4byte	.LVL17-.Ltext0
	.4byte	.LVL45-.Ltext0
	.2byte	0x10
	.byte	0x91
	.sleb128 -52
	.byte	0x93
	.uleb128 0x2
	.byte	0x91
	.sleb128 -38
	.byte	0x93
	.uleb128 0x2
	.byte	0x71
	.sleb128 0
	.byte	0x93
	.uleb128 0x2
	.byte	0x91
	.sleb128 -50
	.byte	0x93
	.uleb128 0x2
	.4byte	0
	.4byte	0
.LLST4:
	.4byte	.LVL4-.Ltext0
	.4byte	.LVL18-.Ltext0
	.2byte	0x12
	.byte	0x55
	.byte	0x93
	.uleb128 0x2
	.byte	0x91
	.sleb128 -98
	.byte	0x93
	.uleb128 0x2
	.byte	0x91
	.sleb128 -96
	.byte	0x93
	.uleb128 0x2
	.byte	0x91
	.sleb128 -76
	.byte	0x93
	.uleb128 0x2
	.4byte	.LVL18-.Ltext0
	.4byte	.LVL19-.Ltext0
	.2byte	0x11
	.byte	0x91
	.sleb128 -78
	.byte	0x93
	.uleb128 0x2
	.byte	0x91
	.sleb128 -36
	.byte	0x93
	.uleb128 0x2
	.byte	0x91
	.sleb128 -100
	.byte	0x93
	.uleb128 0x2
	.byte	0x5f
	.byte	0x93
	.uleb128 0x2
	.4byte	.LVL19-.Ltext0
	.4byte	.LVL45-.Ltext0
	.2byte	0x12
	.byte	0x91
	.sleb128 -78
	.byte	0x93
	.uleb128 0x2
	.byte	0x91
	.sleb128 -36
	.byte	0x93
	.uleb128 0x2
	.byte	0x91
	.sleb128 -100
	.byte	0x93
	.uleb128 0x2
	.byte	0x91
	.sleb128 -48
	.byte	0x93
	.uleb128 0x2
	.4byte	0
	.4byte	0
.LLST5:
	.4byte	.LVL5-.Ltext0
	.4byte	.LVL20-.Ltext0
	.2byte	0x14
	.byte	0x91
	.sleb128 -94
	.byte	0x93
	.uleb128 0x2
	.byte	0x91
	.sleb128 -92
	.byte	0x93
	.uleb128 0x2
	.byte	0x91
	.sleb128 -90
	.byte	0x93
	.uleb128 0x2
	.byte	0x91
	.sleb128 -74
	.byte	0x93
	.uleb128 0x2
	.4byte	.LVL20-.Ltext0
	.4byte	.LVL21-.Ltext0
	.2byte	0x11
	.byte	0x91
	.sleb128 -76
	.byte	0x93
	.uleb128 0x2
	.byte	0x91
	.sleb128 -34
	.byte	0x93
	.uleb128 0x2
	.byte	0x91
	.sleb128 -98
	.byte	0x93
	.uleb128 0x2
	.byte	0x5f
	.byte	0x93
	.uleb128 0x2
	.4byte	.LVL21-.Ltext0
	.4byte	.LVL45-.Ltext0
	.2byte	0x12
	.byte	0x91
	.sleb128 -76
	.byte	0x93
	.uleb128 0x2
	.byte	0x91
	.sleb128 -34
	.byte	0x93
	.uleb128 0x2
	.byte	0x91
	.sleb128 -98
	.byte	0x93
	.uleb128 0x2
	.byte	0x91
	.sleb128 -46
	.byte	0x93
	.uleb128 0x2
	.4byte	0
	.4byte	0
.LLST6:
	.4byte	.LVL6-.Ltext0
	.4byte	.LVL22-.Ltext0
	.2byte	0x13
	.byte	0x91
	.sleb128 -88
	.byte	0x93
	.uleb128 0x2
	.byte	0x91
	.sleb128 -86
	.byte	0x93
	.uleb128 0x2
	.byte	0x91
	.sleb128 -84
	.byte	0x93
	.uleb128 0x2
	.byte	0x91
	.sleb128 -58
	.byte	0x93
	.uleb128 0x2
	.4byte	.LVL23-.Ltext0
	.4byte	.LVL24-.Ltext0
	.2byte	0x11
	.byte	0x91
	.sleb128 -74
	.byte	0x93
	.uleb128 0x2
	.byte	0x91
	.sleb128 -32
	.byte	0x93
	.uleb128 0x2
	.byte	0x91
	.sleb128 -96
	.byte	0x93
	.uleb128 0x2
	.byte	0x5f
	.byte	0x93
	.uleb128 0x2
	.4byte	.LVL24-.Ltext0
	.4byte	.LVL45-.Ltext0
	.2byte	0x12
	.byte	0x91
	.sleb128 -74
	.byte	0x93
	.uleb128 0x2
	.byte	0x91
	.sleb128 -32
	.byte	0x93
	.uleb128 0x2
	.byte	0x91
	.sleb128 -96
	.byte	0x93
	.uleb128 0x2
	.byte	0x91
	.sleb128 -58
	.byte	0x93
	.uleb128 0x2
	.4byte	0
	.4byte	0
.LLST7:
	.4byte	.LVL7-.Ltext0
	.4byte	.LVL25-.Ltext0
	.2byte	0x13
	.byte	0x91
	.sleb128 -82
	.byte	0x93
	.uleb128 0x2
	.byte	0x91
	.sleb128 -72
	.byte	0x93
	.uleb128 0x2
	.byte	0x91
	.sleb128 -70
	.byte	0x93
	.uleb128 0x2
	.byte	0x91
	.sleb128 -54
	.byte	0x93
	.uleb128 0x2
	.4byte	.LVL26-.Ltext0
	.4byte	.LVL27-.Ltext0
	.2byte	0x11
	.byte	0x91
	.sleb128 -86
	.byte	0x93
	.uleb128 0x2
	.byte	0x91
	.sleb128 -54
	.byte	0x93
	.uleb128 0x2
	.byte	0x91
	.sleb128 -94
	.byte	0x93
	.uleb128 0x2
	.byte	0x5f
	.byte	0x93
	.uleb128 0x2
	.4byte	.LVL27-.Ltext0
	.4byte	.LVL45-.Ltext0
	.2byte	0x13
	.byte	0x91
	.sleb128 -86
	.byte	0x93
	.uleb128 0x2
	.byte	0x91
	.sleb128 -54
	.byte	0x93
	.uleb128 0x2
	.byte	0x91
	.sleb128 -94
	.byte	0x93
	.uleb128 0x2
	.byte	0x91
	.sleb128 -72
	.byte	0x93
	.uleb128 0x2
	.4byte	0
	.4byte	0
.LLST8:
	.4byte	.LVL8-.Ltext0
	.4byte	.LVL28-.Ltext0
	.2byte	0x12
	.byte	0x91
	.sleb128 -68
	.byte	0x93
	.uleb128 0x2
	.byte	0x91
	.sleb128 -66
	.byte	0x93
	.uleb128 0x2
	.byte	0x91
	.sleb128 -64
	.byte	0x93
	.uleb128 0x2
	.byte	0x91
	.sleb128 -28
	.byte	0x93
	.uleb128 0x2
	.4byte	.LVL28-.Ltext0
	.4byte	.LVL29-.Ltext0
	.2byte	0x11
	.byte	0x91
	.sleb128 -84
	.byte	0x93
	.uleb128 0x2
	.byte	0x91
	.sleb128 -64
	.byte	0x93
	.uleb128 0x2
	.byte	0x91
	.sleb128 -92
	.byte	0x93
	.uleb128 0x2
	.byte	0x5f
	.byte	0x93
	.uleb128 0x2
	.4byte	.LVL29-.Ltext0
	.4byte	.LVL45-.Ltext0
	.2byte	0x13
	.byte	0x91
	.sleb128 -84
	.byte	0x93
	.uleb128 0x2
	.byte	0x91
	.sleb128 -64
	.byte	0x93
	.uleb128 0x2
	.byte	0x91
	.sleb128 -92
	.byte	0x93
	.uleb128 0x2
	.byte	0x91
	.sleb128 -70
	.byte	0x93
	.uleb128 0x2
	.4byte	0
	.4byte	0
.LLST9:
	.4byte	.LVL9-.Ltext0
	.4byte	.LVL30-.Ltext0
	.2byte	0x10
	.byte	0x91
	.sleb128 -62
	.byte	0x93
	.uleb128 0x2
	.byte	0x91
	.sleb128 -60
	.byte	0x93
	.uleb128 0x2
	.byte	0x91
	.sleb128 -42
	.byte	0x93
	.uleb128 0x2
	.byte	0x91
	.sleb128 -26
	.byte	0x93
	.uleb128 0x2
	.4byte	.LVL30-.Ltext0
	.4byte	.LVL33-.Ltext0
	.2byte	0x11
	.byte	0x91
	.sleb128 -82
	.byte	0x93
	.uleb128 0x2
	.byte	0x91
	.sleb128 -62
	.byte	0x93
	.uleb128 0x2
	.byte	0x91
	.sleb128 -90
	.byte	0x93
	.uleb128 0x2
	.byte	0x5f
	.byte	0x93
	.uleb128 0x2
	.4byte	.LVL33-.Ltext0
	.4byte	.LVL45-.Ltext0
	.2byte	0x13
	.byte	0x91
	.sleb128 -82
	.byte	0x93
	.uleb128 0x2
	.byte	0x91
	.sleb128 -62
	.byte	0x93
	.uleb128 0x2
	.byte	0x91
	.sleb128 -90
	.byte	0x93
	.uleb128 0x2
	.byte	0x91
	.sleb128 -68
	.byte	0x93
	.uleb128 0x2
	.4byte	0
	.4byte	0
.LLST10:
	.4byte	.LVL10-.Ltext0
	.4byte	.LVL32-.Ltext0
	.2byte	0x11
	.byte	0x91
	.sleb128 -80
	.byte	0x93
	.uleb128 0x2
	.byte	0x91
	.sleb128 -24
	.byte	0x93
	.uleb128 0x2
	.byte	0x91
	.sleb128 -22
	.byte	0x93
	.uleb128 0x2
	.byte	0x91
	.sleb128 -20
	.byte	0x93
	.uleb128 0x2
	.4byte	.LVL35-.Ltext0
	.4byte	.LVL37-.Ltext0
	.2byte	0x11
	.byte	0x91
	.sleb128 -80
	.byte	0x93
	.uleb128 0x2
	.byte	0x91
	.sleb128 -60
	.byte	0x93
	.uleb128 0x2
	.byte	0x91
	.sleb128 -88
	.byte	0x93
	.uleb128 0x2
	.byte	0x5a
	.byte	0x93
	.uleb128 0x2
	.4byte	.LVL37-.Ltext0
	.4byte	.LVL39-.Ltext0
	.2byte	0x10
	.byte	0x91
	.sleb128 -80
	.byte	0x93
	.uleb128 0x2
	.byte	0x5f
	.byte	0x93
	.uleb128 0x2
	.byte	0x91
	.sleb128 -88
	.byte	0x93
	.uleb128 0x2
	.byte	0x5a
	.byte	0x93
	.uleb128 0x2
	.4byte	.LVL39-.Ltext0
	.4byte	.LVL41-1-.Ltext0
	.2byte	0x12
	.byte	0x91
	.sleb128 -80
	.byte	0x93
	.uleb128 0x2
	.byte	0x5f
	.byte	0x93
	.uleb128 0x2
	.byte	0x91
	.sleb128 -88
	.byte	0x93
	.uleb128 0x2
	.byte	0x91
	.sleb128 -66
	.byte	0x93
	.uleb128 0x2
	.4byte	.LVL41-1-.Ltext0
	.4byte	.LVL45-.Ltext0
	.2byte	0x13
	.byte	0x91
	.sleb128 -80
	.byte	0x93
	.uleb128 0x2
	.byte	0x91
	.sleb128 -60
	.byte	0x93
	.uleb128 0x2
	.byte	0x91
	.sleb128 -88
	.byte	0x93
	.uleb128 0x2
	.byte	0x91
	.sleb128 -66
	.byte	0x93
	.uleb128 0x2
	.4byte	0
	.4byte	0
.LLST11:
	.4byte	.LVL12-.Ltext0
	.4byte	.LVL14-.Ltext0
	.2byte	0xe
	.byte	0x91
	.sleb128 -18
	.byte	0x93
	.uleb128 0x2
	.byte	0x91
	.sleb128 -40
	.byte	0x93
	.uleb128 0x2
	.byte	0x5c
	.byte	0x93
	.uleb128 0x2
	.byte	0x56
	.byte	0x93
	.uleb128 0x2
	.4byte	.LVL14-.Ltext0
	.4byte	.LVL31-.Ltext0
	.2byte	0xc
	.byte	0x58
	.byte	0x93
	.uleb128 0x2
	.byte	0x5d
	.byte	0x93
	.uleb128 0x2
	.byte	0x5c
	.byte	0x93
	.uleb128 0x2
	.byte	0x56
	.byte	0x93
	.uleb128 0x2
	.4byte	0
	.4byte	0
.LLST12:
	.4byte	.LVL13-.Ltext0
	.4byte	.LVL14-.Ltext0
	.2byte	0xe
	.byte	0x91
	.sleb128 -18
	.byte	0x93
	.uleb128 0x2
	.byte	0x91
	.sleb128 -40
	.byte	0x93
	.uleb128 0x2
	.byte	0x5c
	.byte	0x93
	.uleb128 0x2
	.byte	0x5b
	.byte	0x93
	.uleb128 0x2
	.4byte	.LVL14-.Ltext0
	.4byte	.LVL34-.Ltext0
	.2byte	0xc
	.byte	0x58
	.byte	0x93
	.uleb128 0x2
	.byte	0x5d
	.byte	0x93
	.uleb128 0x2
	.byte	0x5c
	.byte	0x93
	.uleb128 0x2
	.byte	0x5b
	.byte	0x93
	.uleb128 0x2
	.4byte	.LVL34-.Ltext0
	.4byte	.LVL36-.Ltext0
	.2byte	0xc
	.byte	0x58
	.byte	0x93
	.uleb128 0x2
	.byte	0x5d
	.byte	0x93
	.uleb128 0x2
	.byte	0x55
	.byte	0x93
	.uleb128 0x2
	.byte	0x5b
	.byte	0x93
	.uleb128 0x2
	.4byte	.LVL36-.Ltext0
	.4byte	.LVL38-.Ltext0
	.2byte	0xd
	.byte	0x91
	.sleb128 -18
	.byte	0x93
	.uleb128 0x2
	.byte	0x5d
	.byte	0x93
	.uleb128 0x2
	.byte	0x55
	.byte	0x93
	.uleb128 0x2
	.byte	0x5b
	.byte	0x93
	.uleb128 0x2
	.4byte	.LVL38-.Ltext0
	.4byte	.LVL40-.Ltext0
	.2byte	0xe
	.byte	0x91
	.sleb128 -18
	.byte	0x93
	.uleb128 0x2
	.byte	0x91
	.sleb128 -40
	.byte	0x93
	.uleb128 0x2
	.byte	0x55
	.byte	0x93
	.uleb128 0x2
	.byte	0x5b
	.byte	0x93
	.uleb128 0x2
	.4byte	0
	.4byte	0
	.section	.debug_aranges,"",@progbits
	.4byte	0x1c
	.2byte	0x2
	.4byte	.Ldebug_info0
	.byte	0x4
	.byte	0
	.2byte	0
	.2byte	0
	.4byte	.Ltext0
	.4byte	.Letext0-.Ltext0
	.4byte	0
	.4byte	0
	.section	.debug_line,"",@progbits
.Ldebug_line0:
	.section	.debug_str,"MS",@progbits,1
.LASF40:
	.string	"_dso_handle"
.LASF49:
	.string	"_size"
.LASF96:
	.string	"_rand48"
.LASF61:
	.string	"_emergency"
.LASF125:
	.string	"uint64_t"
.LASF54:
	.string	"_data"
.LASF116:
	.string	"_wcrtomb_state"
.LASF117:
	.string	"_wcsrtombs_state"
.LASF11:
	.string	"long long unsigned int"
.LASF53:
	.string	"_lbfsize"
.LASF9:
	.string	"__int64_t"
.LASF114:
	.string	"_mbrtowc_state"
.LASF109:
	.string	"_wctomb_state"
.LASF29:
	.string	"__tm_sec"
.LASF2:
	.string	"long long int"
.LASF4:
	.string	"signed char"
.LASF141:
	.string	"p521_fe_impl_half"
.LASF84:
	.string	"_ubuf"
.LASF48:
	.string	"_base"
.LASF139:
	.string	"/home/marian/.hermes/cache/scratch/w1502/probe/half.c"
.LASF75:
	.string	"__sf"
.LASF38:
	.string	"_on_exit_args"
.LASF79:
	.string	"_cookie"
.LASF74:
	.string	"__sglue"
.LASF1:
	.string	"long int"
.LASF101:
	.string	"_mprec"
.LASF51:
	.string	"_flags"
.LASF42:
	.string	"_is_cxa"
.LASF57:
	.string	"_stdin"
.LASF132:
	.string	"modulus"
.LASF86:
	.string	"_blksize"
.LASF68:
	.string	"_cvtbuf"
.LASF87:
	.string	"_offset"
.LASF115:
	.string	"_mbsrtowcs_state"
.LASF113:
	.string	"_mbrlen_state"
.LASF39:
	.string	"_fnargs"
.LASF45:
	.string	"_fns"
.LASF25:
	.string	"_sign"
.LASF21:
	.string	"_flock_t"
.LASF59:
	.string	"_stderr"
.LASF27:
	.string	"_Bigint"
.LASF66:
	.string	"_gamma_signgam"
.LASF80:
	.string	"_read"
.LASF103:
	.string	"_result_k"
.LASF28:
	.string	"__tm"
.LASF46:
	.string	"_on_exit_args_ptr"
.LASF0:
	.string	"unsigned int"
.LASF17:
	.string	"__wchb"
.LASF58:
	.string	"_stdout"
.LASF67:
	.string	"_cvtlen"
.LASF8:
	.string	"long unsigned int"
.LASF50:
	.string	"__sFILE_fake"
.LASF94:
	.string	"_niobs"
.LASF126:
	.string	"data"
.LASF7:
	.string	"short unsigned int"
.LASF73:
	.string	"_atexit0"
.LASF77:
	.string	"_signal_buf"
.LASF71:
	.string	"_asctime_buf"
.LASF102:
	.string	"_result"
.LASF16:
	.string	"__wch"
.LASF140:
	.string	"/home/marian/.hermes/cache/scratch/w1502"
.LASF127:
	.string	"secp256k1_callback"
.LASF15:
	.string	"wint_t"
.LASF88:
	.string	"_lock"
.LASF136:
	.string	"p521_const_modinfo_fe"
.LASF90:
	.string	"_flags2"
.LASF130:
	.string	"p521_fe"
.LASF81:
	.string	"_write"
.LASF34:
	.string	"__tm_year"
.LASF76:
	.string	"_misc"
.LASF3:
	.string	"long double"
.LASF118:
	.string	"__sf_fake_stdin"
.LASF133:
	.string	"modulus_inv62"
.LASF119:
	.string	"__sf_fake_stdout"
.LASF33:
	.string	"__tm_mon"
.LASF43:
	.string	"_atexit"
.LASF123:
	.string	"suboptarg"
.LASF62:
	.string	"__sdidinit"
.LASF13:
	.string	"_off_t"
.LASF10:
	.string	"__uint64_t"
.LASF105:
	.string	"_freelist"
.LASF12:
	.string	"_LOCK_RECURSIVE_T"
.LASF135:
	.string	"p521_fe_one"
.LASF5:
	.string	"unsigned char"
.LASF95:
	.string	"_iobs"
.LASF129:
	.string	"default_error_callback"
.LASF6:
	.string	"short int"
.LASF36:
	.string	"__tm_yday"
.LASF47:
	.string	"__sbuf"
.LASF92:
	.string	"__FILE"
.LASF20:
	.string	"_mbstate_t"
.LASF78:
	.string	"__sFILE"
.LASF89:
	.string	"_mbstate"
.LASF100:
	.string	"_rand_next"
.LASF108:
	.string	"_mblen_state"
.LASF60:
	.string	"_inc"
.LASF44:
	.string	"_ind"
.LASF64:
	.string	"_current_locale"
.LASF65:
	.string	"__cleanup"
.LASF24:
	.string	"_maxwds"
.LASF55:
	.string	"_reent"
.LASF97:
	.string	"_seed"
.LASF18:
	.string	"__count"
.LASF19:
	.string	"__value"
.LASF31:
	.string	"__tm_hour"
.LASF82:
	.string	"_seek"
.LASF121:
	.string	"_impure_ptr"
.LASF14:
	.string	"_fpos_t"
.LASF56:
	.string	"_errno"
.LASF91:
	.string	"char"
.LASF30:
	.string	"__tm_min"
.LASF98:
	.string	"_mult"
.LASF23:
	.string	"_next"
.LASF107:
	.string	"_strtok_last"
.LASF41:
	.string	"_fntypes"
.LASF106:
	.string	"_misc_reent"
.LASF99:
	.string	"_add"
.LASF22:
	.string	"__ULong"
.LASF112:
	.string	"_getdate_err"
.LASF134:
	.string	"p521_modinv64_modinfo"
.LASF122:
	.string	"_global_impure_ptr"
.LASF63:
	.string	"_current_category"
.LASF137:
	.string	"mask"
.LASF52:
	.string	"_file"
.LASF26:
	.string	"_wds"
.LASF35:
	.string	"__tm_wday"
.LASF93:
	.string	"_glue"
.LASF128:
	.string	"default_illegal_callback"
.LASF111:
	.string	"_l64a_buf"
.LASF72:
	.string	"_sig_func"
.LASF138:
	.string	"GNU C17 9.3.1 -mmcu=msp430g2553 -mcpu=msp430 -g -O1"
.LASF85:
	.string	"_nbuf"
.LASF37:
	.string	"__tm_isdst"
.LASF70:
	.string	"_localtime_buf"
.LASF83:
	.string	"_close"
.LASF120:
	.string	"__sf_fake_stderr"
.LASF69:
	.string	"_r48"
.LASF124:
	.string	"int64_t"
.LASF110:
	.string	"_mbtowc_state"
.LASF104:
	.string	"_p5s"
.LASF131:
	.string	"p521_modinv64_signed62"
.LASF32:
	.string	"__tm_mday"
	.ident	"GCC: (Mitto Systems Limited - msp430-gcc 9.3.1.11) 9.3.1"
	.mspabi_attribute 4, 1
	.mspabi_attribute 6, 1
	.mspabi_attribute 8, 1
	.gnu_attribute 4, 1
