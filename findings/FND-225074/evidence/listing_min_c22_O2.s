__tmp_reg__ = 0
__zero_reg__ = 1
__SREG__ = 63
__SP_H__ = 62
__SP_L__ = 61
__EIND__ = 60
__RAMPZ__ = 59
	.file	"subb_min.c"
	.text
	.globl	a2_sc_gte_n                     ; -- Begin function a2_sc_gte_n
	.p2align	1
	.type	a2_sc_gte_n,@function
a2_sc_gte_n:                            ; @a2_sc_gte_n
; %bb.0:
	call	p521_sc_gte_n
	ret
.Lfunc_end0:
	.size	a2_sc_gte_n, .Lfunc_end0-a2_sc_gte_n
                                        ; -- End function
	.p2align	1                               ; -- Begin function p521_sc_gte_n
	.type	p521_sc_gte_n,@function
p521_sc_gte_n:                          ; @p521_sc_gte_n
; %bb.0:
	push	r12
	push	r13
	push	r14
	push	r15
	push	r16
	push	r17
	movw	r30, r24
	ldd	r22, Z+2
	ldd	r23, Z+3
	ld	r26, Z
	ldd	r27, Z+1
	ldi	r18, 100
	ldi	r30, 56
	ldi	r31, 145
	ldi	r20, 0
	ldi	r21, 0
	cpi	r26, 9
	cpc	r27, r18
	cpc	r22, r30
	cpc	r23, r31
	cpc	r20, r20
	cpc	r21, r21
	cpc	r20, r20
	cpc	r21, r21
	ldi	r18, 1
	brlo	.LBB1_2
; %bb.1:
	mov	r18, r1
.LBB1_2:
	mov	r22, r18
	clr	r23
	andi	r22, 1
	andi	r23, 0
	movw	r30, r24
	ldd	r26, Z+4
	ldd	r27, Z+5
	ldd	r16, Z+6
	ldd	r17, Z+7
	sub	r26, r22
	sbc	r27, r23
	sbci	r16, 0
	sbci	r17, 0
	movw	r22, r20
	sbci	r22, 0
	sbci	r23, 0
	movw	r18, r20
	sbci	r18, 0
	sbci	r19, 0
	subi	r26, 30
	sbci	r27, 183
	sbci	r16, 111
	sbci	r17, 187
	sbci	r22, 0
	sbci	r23, 0
	sbci	r18, 0
	sbci	r19, 0
	lsl	r19
	mov	r18, r1
	rol	r18
	mov	r19, r1
	mov	r22, r1
	mov	r23, r1
	ori	r18, 174
	ori	r19, 71
	ori	r22, 156
	ori	r23, 137
	ldd	r26, Z+8
	ldd	r27, Z+9
	ldd	r16, Z+10
	ldd	r17, Z+11
	cp	r26, r18
	cpc	r27, r19
	cpc	r16, r22
	cpc	r17, r23
	cpc	r20, r20
	cpc	r21, r21
	cpc	r20, r20
	cpc	r21, r21
	ldi	r18, 1
	brlo	.LBB1_4
; %bb.3:
	mov	r18, r1
.LBB1_4:
	clr	r19
	andi	r18, 1
	andi	r19, 0
	movw	r30, r24
	ldd	r22, Z+12
	ldd	r23, Z+13
	ldd	r26, Z+14
	ldd	r27, Z+15
	sub	r22, r18
	sbc	r23, r19
	sbci	r26, 0
	sbci	r27, 0
	movw	r18, r20
	sbci	r18, 0
	sbci	r19, 0
	movw	r16, r20
	sbci	r16, 0
	sbci	r17, 0
	subi	r22, 184
	sbci	r23, 201
	sbci	r26, 181
	sbci	r27, 59
	sbci	r18, 0
	sbci	r19, 0
	sbci	r16, 0
	sbci	r17, 0
	lsl	r17
	mov	r18, r1
	rol	r18
	mov	r19, r1
	mov	r22, r1
	mov	r23, r1
	ori	r18, 208
	ori	r19, 165
	ori	r22, 9
	ori	r23, 247
	ldd	r26, Z+16
	ldd	r27, Z+17
	ldd	r16, Z+18
	ldd	r17, Z+19
	cp	r26, r18
	cpc	r27, r19
	cpc	r16, r22
	cpc	r17, r23
	cpc	r20, r20
	cpc	r21, r21
	cpc	r20, r20
	cpc	r21, r21
	ldi	r18, 1
	brlo	.LBB1_6
; %bb.5:
	mov	r18, r1
.LBB1_6:
	clr	r19
	andi	r18, 1
	andi	r19, 0
	movw	r30, r24
	ldd	r22, Z+20
	ldd	r23, Z+21
	ldd	r26, Z+22
	ldd	r27, Z+23
	sub	r22, r18
	sbc	r23, r19
	sbci	r26, 0
	sbci	r27, 0
	movw	r18, r20
	sbci	r18, 0
	sbci	r19, 0
	movw	r16, r20
	sbci	r16, 0
	sbci	r17, 0
	subi	r22, 72
	sbci	r23, 1
	sbci	r26, 204
	sbci	r27, 127
	sbci	r18, 0
	sbci	r19, 0
	sbci	r16, 0
	sbci	r17, 0
	lsl	r17
	mov	r22, r1
	rol	r22
	mov	r23, r1
	mov	r18, r1
	mov	r19, r1
	subi	r22, 149
	sbci	r23, 105
	sbci	r18, 208
	sbci	r19, 64
	movw	r26, r20
	sbci	r26, 255
	sbci	r27, 255
	movw	r16, r20
	sbci	r16, 255
	sbci	r17, 255
	ldd	r14, Z+24
	ldd	r15, Z+25
	ldd	r12, Z+26
	ldd	r13, Z+27
	cp	r14, r22
	cpc	r15, r23
	cpc	r12, r18
	cpc	r13, r19
	cpc	r20, r26
	cpc	r21, r27
	cpc	r20, r16
	cpc	r21, r17
	ldi	r18, 1
	brlo	.LBB1_8
; %bb.7:
	mov	r18, r1
.LBB1_8:
	clr	r19
	andi	r18, 1
	andi	r19, 0
	movw	r30, r24
	ldd	r22, Z+28
	ldd	r23, Z+29
	ldd	r26, Z+30
	ldd	r27, Z+31
	sub	r22, r18
	sbc	r23, r19
	sbci	r26, 0
	sbci	r27, 0
	movw	r18, r20
	sbci	r18, 0
	sbci	r19, 0
	movw	r16, r20
	sbci	r16, 0
	sbci	r17, 0
	subi	r22, 131
	sbci	r23, 135
	sbci	r26, 134
	sbci	r27, 81
	sbci	r18, 0
	sbci	r19, 0
	sbci	r16, 0
	sbci	r17, 0
	lsl	r17
	mov	r18, r1
	rol	r18
	mov	r19, r1
	ori	r18, 250
	ori	r19, 255
	ldd	r22, Z+32
	ldd	r23, Z+33
	ldd	r26, Z+34
	ldd	r27, Z+35
	ldi	r30, 255
	ldi	r31, 255
	cp	r22, r18
	cpc	r23, r19
	cpc	r26, r30
	cpc	r27, r31
	cpc	r20, r20
	cpc	r21, r21
	cpc	r20, r20
	cpc	r21, r21
	ldi	r18, 1
	brlo	.LBB1_10
; %bb.9:
	mov	r18, r1
.LBB1_10:
	clr	r19
	andi	r18, 1
	andi	r19, 0
	movw	r30, r24
	ldd	r22, Z+36
	ldd	r23, Z+37
	ldd	r26, Z+38
	ldd	r27, Z+39
	sub	r22, r18
	sbc	r23, r19
	sbci	r26, 0
	sbci	r27, 0
	movw	r18, r20
	sbci	r18, 0
	sbci	r19, 0
	movw	r16, r20
	sbci	r16, 0
	sbci	r17, 0
	subi	r22, 255
	sbci	r23, 255
	sbci	r26, 255
	sbci	r27, 255
	sbci	r18, 0
	sbci	r19, 0
	sbci	r16, 0
	sbci	r17, 0
	lsl	r17
	mov	r22, r1
	rol	r22
	mov	r23, r1
	mov	r18, r1
	mov	r19, r1
	subi	r22, 1
	sbci	r23, 0
	sbci	r18, 0
	sbci	r19, 0
	movw	r26, r20
	sbci	r26, 255
	sbci	r27, 255
	movw	r16, r20
	sbci	r16, 255
	sbci	r17, 255
	ldd	r14, Z+40
	ldd	r15, Z+41
	ldd	r12, Z+42
	ldd	r13, Z+43
	cp	r14, r22
	cpc	r15, r23
	cpc	r12, r18
	cpc	r13, r19
	cpc	r20, r26
	cpc	r21, r27
	cpc	r20, r16
	cpc	r21, r17
	ldi	r18, 1
	brlo	.LBB1_12
; %bb.11:
	mov	r18, r1
.LBB1_12:
	clr	r19
	andi	r18, 1
	andi	r19, 0
	movw	r30, r24
	ldd	r22, Z+44
	ldd	r23, Z+45
	ldd	r26, Z+46
	ldd	r27, Z+47
	sub	r22, r18
	sbc	r23, r19
	sbci	r26, 0
	sbci	r27, 0
	movw	r18, r20
	sbci	r18, 0
	sbci	r19, 0
	movw	r16, r20
	sbci	r16, 0
	sbci	r17, 0
	subi	r22, 255
	sbci	r23, 255
	sbci	r26, 255
	sbci	r27, 255
	sbci	r18, 0
	sbci	r19, 0
	sbci	r16, 0
	sbci	r17, 0
	lsl	r17
	mov	r22, r1
	rol	r22
	mov	r23, r1
	mov	r18, r1
	mov	r19, r1
	subi	r22, 1
	sbci	r23, 0
	sbci	r18, 0
	sbci	r19, 0
	movw	r26, r20
	sbci	r26, 255
	sbci	r27, 255
	movw	r16, r20
	sbci	r16, 255
	sbci	r17, 255
	ldd	r14, Z+48
	ldd	r15, Z+49
	ldd	r12, Z+50
	ldd	r13, Z+51
	cp	r14, r22
	cpc	r15, r23
	cpc	r12, r18
	cpc	r13, r19
	cpc	r20, r26
	cpc	r21, r27
	cpc	r20, r16
	cpc	r21, r17
	ldi	r18, 1
	brlo	.LBB1_14
; %bb.13:
	mov	r18, r1
.LBB1_14:
	clr	r19
	andi	r18, 1
	andi	r19, 0
	movw	r30, r24
	ldd	r22, Z+52
	ldd	r23, Z+53
	ldd	r26, Z+54
	ldd	r27, Z+55
	sub	r22, r18
	sbc	r23, r19
	sbci	r26, 0
	sbci	r27, 0
	movw	r18, r20
	sbci	r18, 0
	sbci	r19, 0
	movw	r16, r20
	sbci	r16, 0
	sbci	r17, 0
	subi	r22, 255
	sbci	r23, 255
	sbci	r26, 255
	sbci	r27, 255
	sbci	r18, 0
	sbci	r19, 0
	sbci	r16, 0
	sbci	r17, 0
	lsl	r17
	mov	r22, r1
	rol	r22
	mov	r23, r1
	mov	r18, r1
	mov	r19, r1
	subi	r22, 1
	sbci	r23, 0
	sbci	r18, 0
	sbci	r19, 0
	movw	r26, r20
	sbci	r26, 255
	sbci	r27, 255
	movw	r16, r20
	sbci	r16, 255
	sbci	r17, 255
	ldd	r14, Z+56
	ldd	r15, Z+57
	ldd	r12, Z+58
	ldd	r13, Z+59
	cp	r14, r22
	cpc	r15, r23
	cpc	r12, r18
	cpc	r13, r19
	cpc	r20, r26
	cpc	r21, r27
	cpc	r20, r16
	cpc	r21, r17
	ldi	r18, 1
	brlo	.LBB1_16
; %bb.15:
	mov	r18, r1
.LBB1_16:
	clr	r19
	andi	r18, 1
	andi	r19, 0
	movw	r30, r24
	ldd	r22, Z+60
	ldd	r23, Z+61
	ldd	r26, Z+62
	ldd	r27, Z+63
	sub	r22, r18
	sbc	r23, r19
	sbci	r26, 0
	sbci	r27, 0
	movw	r18, r20
	sbci	r18, 0
	sbci	r19, 0
	movw	r30, r20
	sbci	r30, 0
	sbci	r31, 0
	subi	r22, 255
	sbci	r23, 255
	sbci	r26, 255
	sbci	r27, 255
	sbci	r18, 0
	sbci	r19, 0
	sbci	r30, 0
	sbci	r31, 0
	lsl	r31
	mov	r22, r1
	rol	r22
	mov	r23, r1
	mov	r16, r1
	mov	r17, r1
	subi	r22, 1
	sbci	r23, 254
	sbci	r16, 255
	sbci	r17, 255
	movw	r18, r20
	sbci	r18, 255
	sbci	r19, 255
	movw	r26, r20
	sbci	r26, 255
	sbci	r27, 255
	subi	r24, 192
	sbci	r25, 255
	movw	r14, r24
	movw	r30, r14
	ld	r12, Z
	ldd	r13, Z+1
	ldd	r14, Z+2
	ldd	r15, Z+3
	cp	r12, r22
	cpc	r13, r23
	cpc	r14, r16
	cpc	r15, r17
	cpc	r20, r18
	cpc	r21, r19
	cpc	r20, r26
	cpc	r21, r27
	ldi	r18, 1
	brlo	.LBB1_18
; %bb.17:
	mov	r18, r1
.LBB1_18:
	clr	r19
	andi	r18, 1
	andi	r19, 0
	movw	r30, r24
	ldd	r24, Z+4
	ldd	r25, Z+5
	ldd	r22, Z+6
	ldd	r23, Z+7
	sub	r24, r18
	sbc	r25, r19
	sbci	r22, 0
	sbci	r23, 0
	movw	r24, r20
	sbci	r24, 0
	sbci	r25, 0
	sbci	r20, 0
	sbci	r21, 0
	lsl	r21
	mov	r18, r1
	rol	r18
	mov	r19, r1
	ldi	r24, 1
	ldi	r25, 0
	eor	r24, r18
	eor	r25, r19
	pop	r17
	pop	r16
	pop	r15
	pop	r14
	pop	r13
	pop	r12
	ret
.Lfunc_end1:
	.size	p521_sc_gte_n, .Lfunc_end1-p521_sc_gte_n
                                        ; -- End function
	.globl	a2_scalar_add                   ; -- Begin function a2_scalar_add
	.p2align	1
	.type	a2_scalar_add,@function
a2_scalar_add:                          ; @a2_scalar_add
; %bb.0:
	push	r2
	push	r3
	push	r4
	push	r5
	push	r6
	push	r7
	push	r8
	push	r9
	push	r10
	push	r11
	push	r12
	push	r13
	push	r14
	push	r15
	push	r16
	push	r17
	push	r28
	push	r29
	in	r28, 61
	in	r29, 62
	subi	r28, 214
	sbci	r29, 0
	in	r0, 63
	cli
	out	62, r29
	out	63, r0
	out	61, r28
	movw	r26, r22
	in	r0, 63
	adiw	r28, 45
	std	Y+63, r25                       ; 2-byte Folded Spill
	std	Y+62, r24                       ; 2-byte Folded Spill
	sbiw	r28, 45
	out	63, r0
	movw	r2, r20
	subi	r20, 184
	sbci	r21, 255
	in	r0, 63
	subi	r28, 179
	sbci	r29, 255
	std	Y+63, r21                       ; 2-byte Folded Spill
	std	Y+62, r20                       ; 2-byte Folded Spill
	subi	r28, 77
	sbci	r29, 0
	out	63, r0
	ldi	r22, 0
	ldi	r23, 0
	movw	r18, r28
	subi	r18, 115
	sbci	r19, 255
	in	r0, 63
	adiw	r28, 49
	std	Y+63, r19                       ; 2-byte Folded Spill
	std	Y+62, r18                       ; 2-byte Folded Spill
	sbiw	r28, 49
	out	63, r0
	movw	r14, r22
	movw	r12, r22
	movw	r20, r22
	movw	r16, r22
.LBB2_1:                                ; =>This Inner Loop Header: Depth=1
	movw	r6, r26
	movw	r30, r6
	ld	r10, Z
	ldd	r11, Z+1
	ldd	r8, Z+2
	ldd	r9, Z+3
	add	r10, r14
	adc	r11, r15
	adc	r8, r12
	adc	r9, r13
	adc	r20, r22
	adc	r21, r23
	adc	r16, r22
	adc	r17, r23
	movw	r30, r2
	ld	r14, Z
	ldd	r15, Z+1
	ldd	r12, Z+2
	ldd	r13, Z+3
	add	r14, r10
	adc	r15, r11
	adc	r12, r8
	adc	r13, r9
	adc	r20, r22
	adc	r21, r23
	adc	r16, r22
	adc	r17, r23
	ldd	r10, Z+6
	ldd	r11, Z+7
	ldd	r8, Z+4
	ldd	r9, Z+5
	movw	r30, r6
	ldd	r6, Z+6
	ldd	r7, Z+7
	ldd	r4, Z+4
	ldd	r5, Z+5
	movw	r24, r18
	movw	r30, r24
	std	Z+1, r15
	st	Z, r14
	std	Z+3, r13
	std	Z+2, r12
	add	r4, r8
	adc	r5, r9
	adc	r6, r10
	adc	r7, r11
	movw	r14, r22
	rol	r14
	rol	r15
	movw	r12, r22
	rol	r12
	rol	r13
	add	r4, r20
	adc	r5, r21
	adc	r6, r16
	adc	r7, r17
	adc	r14, r22
	adc	r15, r23
	adc	r12, r22
	adc	r13, r23
	std	Z+5, r5
	std	Z+4, r4
	std	Z+7, r7
	std	Z+6, r6
	adiw	r24, 8
	movw	r18, r24
	adiw	r26, 8
	movw	r24, r2
	adiw	r24, 8
	movw	r2, r24
	movw	r20, r24
	in	r0, 63
	subi	r28, 179
	sbci	r29, 255
	ldd	r24, Y+62                       ; 2-byte Folded Reload
	ldd	r25, Y+63                       ; 2-byte Folded Reload
	subi	r28, 77
	sbci	r29, 0
	out	63, r0
	cp	r20, r24
	cpc	r21, r25
	movw	r20, r22
	movw	r16, r22
	breq	.LBB2_2
	rjmp	.LBB2_1
.LBB2_2:
	in	r0, 63
	subi	r28, 177
	sbci	r29, 255
	ldd	r20, Y+62
	ldd	r21, Y+63
	subi	r28, 79
	sbci	r29, 0
	out	63, r0
	ldi	r24, 100
	ldi	r18, 56
	ldi	r19, 145
	in	r0, 63
	subi	r28, 175
	sbci	r29, 255
	ldd	r30, Y+62
	ldd	r31, Y+63
	subi	r28, 81
	sbci	r29, 0
	out	63, r0
	cpi	r20, 9
	in	r0, 63
	adiw	r28, 43
	std	Y+63, r21                       ; 2-byte Folded Spill
	std	Y+62, r20                       ; 2-byte Folded Spill
	sbiw	r28, 43
	out	63, r0
	cpc	r21, r24
	in	r0, 63
	adiw	r28, 47
	std	Y+63, r31                       ; 2-byte Folded Spill
	std	Y+62, r30                       ; 2-byte Folded Spill
	sbiw	r28, 47
	out	63, r0
	cpc	r30, r18
	cpc	r31, r19
	cpc	r22, r22
	cpc	r23, r23
	cpc	r22, r22
	cpc	r23, r23
	ldi	r24, 1
	brlo	.LBB2_4
; %bb.3:
	mov	r24, r1
.LBB2_4:
	clr	r25
	andi	r24, 1
	andi	r25, 0
	in	r0, 63
	subi	r28, 173
	sbci	r29, 255
	ldd	r18, Y+62
	ldd	r19, Y+63
	subi	r28, 83
	sbci	r29, 0
	out	63, r0
	in	r0, 63
	subi	r28, 171
	sbci	r29, 255
	ldd	r20, Y+62
	ldd	r21, Y+63
	subi	r28, 85
	sbci	r29, 0
	out	63, r0
	in	r0, 63
	adiw	r28, 13
	std	Y+63, r19                       ; 2-byte Folded Spill
	std	Y+62, r18                       ; 2-byte Folded Spill
	sbiw	r28, 13
	out	63, r0
	subi	r18, 30
	sbci	r19, 183
	in	r0, 63
	adiw	r28, 11
	std	Y+63, r21                       ; 2-byte Folded Spill
	std	Y+62, r20                       ; 2-byte Folded Spill
	sbiw	r28, 11
	out	63, r0
	sbci	r20, 111
	sbci	r21, 187
	movw	r26, r22
	sbci	r26, 0
	sbci	r27, 0
	movw	r30, r22
	sbci	r30, 0
	sbci	r31, 0
	in	r0, 63
	subi	r28, 179
	sbci	r29, 255
	std	Y+63, r19                       ; 2-byte Folded Spill
	std	Y+62, r18                       ; 2-byte Folded Spill
	subi	r28, 77
	sbci	r29, 0
	out	63, r0
	sub	r18, r24
	sbc	r19, r25
	in	r0, 63
	subi	r28, 181
	sbci	r29, 255
	std	Y+63, r21                       ; 2-byte Folded Spill
	std	Y+62, r20                       ; 2-byte Folded Spill
	subi	r28, 75
	sbci	r29, 0
	out	63, r0
	movw	r24, r20
	sbci	r24, 0
	sbci	r25, 0
	std	Y+40, r27                       ; 2-byte Folded Spill
	std	Y+39, r26                       ; 2-byte Folded Spill
	movw	r24, r26
	sbci	r24, 0
	sbci	r25, 0
	std	Y+42, r31                       ; 2-byte Folded Spill
	std	Y+41, r30                       ; 2-byte Folded Spill
	movw	r24, r30
	sbci	r24, 0
	sbci	r25, 0
	lsl	r25
	mov	r24, r1
	rol	r24
	mov	r25, r1
	mov	r18, r1
	mov	r19, r1
	ori	r24, 174
	ori	r25, 71
	ori	r18, 156
	ori	r19, 137
	in	r0, 63
	subi	r28, 169
	sbci	r29, 255
	ldd	r20, Y+62
	ldd	r21, Y+63
	subi	r28, 87
	sbci	r29, 0
	out	63, r0
	in	r0, 63
	subi	r28, 167
	sbci	r29, 255
	ldd	r30, Y+62
	ldd	r31, Y+63
	subi	r28, 89
	sbci	r29, 0
	out	63, r0
	in	r0, 63
	adiw	r28, 21
	std	Y+63, r21                       ; 2-byte Folded Spill
	std	Y+62, r20                       ; 2-byte Folded Spill
	sbiw	r28, 21
	out	63, r0
	cp	r20, r24
	cpc	r21, r25
	in	r0, 63
	adiw	r28, 19
	std	Y+63, r31                       ; 2-byte Folded Spill
	std	Y+62, r30                       ; 2-byte Folded Spill
	sbiw	r28, 19
	out	63, r0
	cpc	r30, r18
	cpc	r31, r19
	cpc	r22, r22
	cpc	r23, r23
	cpc	r22, r22
	cpc	r23, r23
	ldi	r24, 1
	brlo	.LBB2_6
; %bb.5:
	mov	r24, r1
.LBB2_6:
	clr	r25
	andi	r24, 1
	andi	r25, 0
	in	r0, 63
	subi	r28, 165
	sbci	r29, 255
	ldd	r18, Y+62
	ldd	r19, Y+63
	subi	r28, 91
	sbci	r29, 0
	out	63, r0
	in	r0, 63
	subi	r28, 163
	sbci	r29, 255
	ldd	r20, Y+62
	ldd	r21, Y+63
	subi	r28, 93
	sbci	r29, 0
	out	63, r0
	in	r0, 63
	adiw	r28, 9
	std	Y+63, r19                       ; 2-byte Folded Spill
	std	Y+62, r18                       ; 2-byte Folded Spill
	sbiw	r28, 9
	out	63, r0
	subi	r18, 184
	sbci	r19, 201
	in	r0, 63
	adiw	r28, 7
	std	Y+63, r21                       ; 2-byte Folded Spill
	std	Y+62, r20                       ; 2-byte Folded Spill
	sbiw	r28, 7
	out	63, r0
	sbci	r20, 181
	sbci	r21, 59
	movw	r26, r22
	sbci	r26, 0
	sbci	r27, 0
	movw	r30, r22
	sbci	r30, 0
	sbci	r31, 0
	in	r0, 63
	subi	r28, 183
	sbci	r29, 255
	std	Y+63, r19                       ; 2-byte Folded Spill
	std	Y+62, r18                       ; 2-byte Folded Spill
	subi	r28, 73
	sbci	r29, 0
	out	63, r0
	sub	r18, r24
	sbc	r19, r25
	in	r0, 63
	subi	r28, 185
	sbci	r29, 255
	std	Y+63, r21                       ; 2-byte Folded Spill
	std	Y+62, r20                       ; 2-byte Folded Spill
	subi	r28, 71
	sbci	r29, 0
	out	63, r0
	movw	r24, r20
	sbci	r24, 0
	sbci	r25, 0
	std	Y+34, r27                       ; 2-byte Folded Spill
	std	Y+33, r26                       ; 2-byte Folded Spill
	movw	r24, r26
	sbci	r24, 0
	sbci	r25, 0
	std	Y+38, r31                       ; 2-byte Folded Spill
	std	Y+37, r30                       ; 2-byte Folded Spill
	movw	r24, r30
	sbci	r24, 0
	sbci	r25, 0
	lsl	r25
	mov	r24, r1
	rol	r24
	mov	r25, r1
	mov	r18, r1
	mov	r19, r1
	ori	r24, 208
	ori	r25, 165
	ori	r18, 9
	ori	r19, 247
	in	r0, 63
	subi	r28, 161
	sbci	r29, 255
	ldd	r20, Y+62
	ldd	r21, Y+63
	subi	r28, 95
	sbci	r29, 0
	out	63, r0
	in	r0, 63
	subi	r28, 159
	sbci	r29, 255
	ldd	r30, Y+62
	ldd	r31, Y+63
	subi	r28, 97
	sbci	r29, 0
	out	63, r0
	in	r0, 63
	adiw	r28, 39
	std	Y+63, r21                       ; 2-byte Folded Spill
	std	Y+62, r20                       ; 2-byte Folded Spill
	sbiw	r28, 39
	out	63, r0
	cp	r20, r24
	cpc	r21, r25
	in	r0, 63
	adiw	r28, 41
	std	Y+63, r31                       ; 2-byte Folded Spill
	std	Y+62, r30                       ; 2-byte Folded Spill
	sbiw	r28, 41
	out	63, r0
	cpc	r30, r18
	cpc	r31, r19
	cpc	r22, r22
	cpc	r23, r23
	cpc	r22, r22
	cpc	r23, r23
	ldi	r24, 1
	brlo	.LBB2_8
; %bb.7:
	mov	r24, r1
.LBB2_8:
	clr	r25
	andi	r24, 1
	andi	r25, 0
	in	r0, 63
	subi	r28, 157
	sbci	r29, 255
	ldd	r18, Y+62
	ldd	r19, Y+63
	subi	r28, 99
	sbci	r29, 0
	out	63, r0
	in	r0, 63
	subi	r28, 155
	sbci	r29, 255
	ldd	r20, Y+62
	ldd	r21, Y+63
	subi	r28, 101
	sbci	r29, 0
	out	63, r0
	in	r0, 63
	adiw	r28, 5
	std	Y+63, r19                       ; 2-byte Folded Spill
	std	Y+62, r18                       ; 2-byte Folded Spill
	sbiw	r28, 5
	out	63, r0
	subi	r18, 72
	sbci	r19, 1
	in	r0, 63
	adiw	r28, 3
	std	Y+63, r21                       ; 2-byte Folded Spill
	std	Y+62, r20                       ; 2-byte Folded Spill
	sbiw	r28, 3
	out	63, r0
	sbci	r20, 204
	sbci	r21, 127
	movw	r26, r22
	sbci	r26, 0
	sbci	r27, 0
	movw	r30, r22
	sbci	r30, 0
	sbci	r31, 0
	in	r0, 63
	subi	r28, 189
	sbci	r29, 255
	std	Y+63, r19                       ; 2-byte Folded Spill
	std	Y+62, r18                       ; 2-byte Folded Spill
	subi	r28, 67
	sbci	r29, 0
	out	63, r0
	sub	r18, r24
	sbc	r19, r25
	in	r0, 63
	subi	r28, 187
	sbci	r29, 255
	std	Y+63, r21                       ; 2-byte Folded Spill
	std	Y+62, r20                       ; 2-byte Folded Spill
	subi	r28, 69
	sbci	r29, 0
	out	63, r0
	movw	r24, r20
	sbci	r24, 0
	sbci	r25, 0
	std	Y+28, r27                       ; 2-byte Folded Spill
	std	Y+27, r26                       ; 2-byte Folded Spill
	movw	r24, r26
	sbci	r24, 0
	sbci	r25, 0
	std	Y+30, r31                       ; 2-byte Folded Spill
	std	Y+29, r30                       ; 2-byte Folded Spill
	movw	r24, r30
	sbci	r24, 0
	sbci	r25, 0
	lsl	r25
	mov	r18, r1
	rol	r18
	mov	r19, r1
	mov	r24, r1
	mov	r25, r1
	subi	r18, 149
	sbci	r19, 105
	sbci	r24, 208
	sbci	r25, 64
	movw	r20, r22
	sbci	r20, 255
	sbci	r21, 255
	movw	r30, r22
	sbci	r30, 255
	sbci	r31, 255
	in	r0, 63
	subi	r28, 153
	sbci	r29, 255
	ldd	r26, Y+62
	ldd	r27, Y+63
	subi	r28, 103
	sbci	r29, 0
	out	63, r0
	in	r0, 63
	subi	r28, 151
	sbci	r29, 255
	ldd	r16, Y+62
	ldd	r17, Y+63
	subi	r28, 105
	sbci	r29, 0
	out	63, r0
	in	r0, 63
	adiw	r28, 35
	std	Y+63, r27                       ; 2-byte Folded Spill
	std	Y+62, r26                       ; 2-byte Folded Spill
	sbiw	r28, 35
	out	63, r0
	cp	r26, r18
	cpc	r27, r19
	in	r0, 63
	adiw	r28, 37
	std	Y+63, r17                       ; 2-byte Folded Spill
	std	Y+62, r16                       ; 2-byte Folded Spill
	sbiw	r28, 37
	out	63, r0
	cpc	r16, r24
	cpc	r17, r25
	cpc	r22, r20
	cpc	r23, r21
	cpc	r22, r30
	cpc	r23, r31
	ldi	r24, 1
	brlo	.LBB2_10
; %bb.9:
	mov	r24, r1
.LBB2_10:
	clr	r25
	andi	r24, 1
	andi	r25, 0
	in	r0, 63
	subi	r28, 149
	sbci	r29, 255
	ldd	r18, Y+62
	ldd	r19, Y+63
	subi	r28, 107
	sbci	r29, 0
	out	63, r0
	in	r0, 63
	subi	r28, 147
	sbci	r29, 255
	ldd	r20, Y+62
	ldd	r21, Y+63
	subi	r28, 109
	sbci	r29, 0
	out	63, r0
	in	r0, 63
	adiw	r28, 1
	std	Y+63, r19                       ; 2-byte Folded Spill
	std	Y+62, r18                       ; 2-byte Folded Spill
	sbiw	r28, 1
	out	63, r0
	subi	r18, 131
	sbci	r19, 135
	std	Y+62, r21                       ; 2-byte Folded Spill
	std	Y+61, r20                       ; 2-byte Folded Spill
	sbci	r20, 134
	sbci	r21, 81
	movw	r26, r22
	sbci	r26, 0
	sbci	r27, 0
	movw	r30, r22
	sbci	r30, 0
	sbci	r31, 0
	in	r0, 63
	subi	r28, 191
	sbci	r29, 255
	std	Y+63, r19                       ; 2-byte Folded Spill
	std	Y+62, r18                       ; 2-byte Folded Spill
	subi	r28, 65
	sbci	r29, 0
	out	63, r0
	sub	r18, r24
	sbc	r19, r25
	in	r0, 63
	adiw	r28, 63
	std	Y+63, r21                       ; 2-byte Folded Spill
	std	Y+62, r20                       ; 2-byte Folded Spill
	sbiw	r28, 63
	out	63, r0
	movw	r24, r20
	sbci	r24, 0
	sbci	r25, 0
	std	Y+24, r27                       ; 2-byte Folded Spill
	std	Y+23, r26                       ; 2-byte Folded Spill
	movw	r24, r26
	sbci	r24, 0
	sbci	r25, 0
	std	Y+26, r31                       ; 2-byte Folded Spill
	std	Y+25, r30                       ; 2-byte Folded Spill
	movw	r24, r30
	sbci	r24, 0
	sbci	r25, 0
	lsl	r25
	mov	r24, r1
	rol	r24
	mov	r25, r1
	ori	r24, 250
	ori	r25, 255
	in	r0, 63
	subi	r28, 145
	sbci	r29, 255
	ldd	r20, Y+62
	ldd	r21, Y+63
	subi	r28, 111
	sbci	r29, 0
	out	63, r0
	ldi	r18, 255
	ldi	r19, 255
	in	r0, 63
	subi	r28, 143
	sbci	r29, 255
	ldd	r30, Y+62
	ldd	r31, Y+63
	subi	r28, 113
	sbci	r29, 0
	out	63, r0
	in	r0, 63
	adiw	r28, 31
	std	Y+63, r21                       ; 2-byte Folded Spill
	std	Y+62, r20                       ; 2-byte Folded Spill
	sbiw	r28, 31
	out	63, r0
	cp	r20, r24
	cpc	r21, r25
	in	r0, 63
	adiw	r28, 33
	std	Y+63, r31                       ; 2-byte Folded Spill
	std	Y+62, r30                       ; 2-byte Folded Spill
	sbiw	r28, 33
	out	63, r0
	cpc	r30, r18
	cpc	r31, r19
	cpc	r22, r22
	cpc	r23, r23
	cpc	r22, r22
	cpc	r23, r23
	ldi	r24, 1
	brlo	.LBB2_12
; %bb.11:
	mov	r24, r1
.LBB2_12:
	clr	r25
	andi	r24, 1
	andi	r25, 0
	in	r0, 63
	subi	r28, 141
	sbci	r29, 255
	ldd	r18, Y+62
	ldd	r19, Y+63
	subi	r28, 115
	sbci	r29, 0
	out	63, r0
	in	r0, 63
	subi	r28, 139
	sbci	r29, 255
	ldd	r20, Y+62
	ldd	r21, Y+63
	subi	r28, 117
	sbci	r29, 0
	out	63, r0
	std	Y+60, r19                       ; 2-byte Folded Spill
	std	Y+59, r18                       ; 2-byte Folded Spill
	subi	r18, 255
	sbci	r19, 255
	std	Y+58, r21                       ; 2-byte Folded Spill
	std	Y+57, r20                       ; 2-byte Folded Spill
	sbci	r20, 255
	sbci	r21, 255
	movw	r26, r22
	sbci	r26, 0
	sbci	r27, 0
	movw	r30, r22
	sbci	r30, 0
	sbci	r31, 0
	in	r0, 63
	adiw	r28, 59
	std	Y+63, r19                       ; 2-byte Folded Spill
	std	Y+62, r18                       ; 2-byte Folded Spill
	sbiw	r28, 59
	out	63, r0
	sub	r18, r24
	sbc	r19, r25
	in	r0, 63
	adiw	r28, 61
	std	Y+63, r21                       ; 2-byte Folded Spill
	std	Y+62, r20                       ; 2-byte Folded Spill
	sbiw	r28, 61
	out	63, r0
	movw	r24, r20
	sbci	r24, 0
	sbci	r25, 0
	std	Y+20, r27                       ; 2-byte Folded Spill
	std	Y+19, r26                       ; 2-byte Folded Spill
	movw	r24, r26
	sbci	r24, 0
	sbci	r25, 0
	std	Y+22, r31                       ; 2-byte Folded Spill
	std	Y+21, r30                       ; 2-byte Folded Spill
	movw	r24, r30
	sbci	r24, 0
	sbci	r25, 0
	lsl	r25
	mov	r18, r1
	rol	r18
	mov	r19, r1
	mov	r24, r1
	mov	r25, r1
	subi	r18, 1
	sbci	r19, 0
	sbci	r24, 0
	sbci	r25, 0
	movw	r20, r22
	sbci	r20, 255
	sbci	r21, 255
	movw	r30, r22
	sbci	r30, 255
	sbci	r31, 255
	in	r0, 63
	subi	r28, 137
	sbci	r29, 255
	ldd	r26, Y+62
	ldd	r27, Y+63
	subi	r28, 119
	sbci	r29, 0
	out	63, r0
	in	r0, 63
	subi	r28, 135
	sbci	r29, 255
	ldd	r16, Y+62
	ldd	r17, Y+63
	subi	r28, 121
	sbci	r29, 0
	out	63, r0
	in	r0, 63
	adiw	r28, 27
	std	Y+63, r27                       ; 2-byte Folded Spill
	std	Y+62, r26                       ; 2-byte Folded Spill
	sbiw	r28, 27
	out	63, r0
	cp	r26, r18
	cpc	r27, r19
	in	r0, 63
	adiw	r28, 29
	std	Y+63, r17                       ; 2-byte Folded Spill
	std	Y+62, r16                       ; 2-byte Folded Spill
	sbiw	r28, 29
	out	63, r0
	cpc	r16, r24
	cpc	r17, r25
	cpc	r22, r20
	cpc	r23, r21
	cpc	r22, r30
	cpc	r23, r31
	ldi	r24, 1
	brlo	.LBB2_14
; %bb.13:
	mov	r24, r1
.LBB2_14:
	clr	r25
	andi	r24, 1
	andi	r25, 0
	in	r0, 63
	subi	r28, 133
	sbci	r29, 255
	ldd	r18, Y+62
	ldd	r19, Y+63
	subi	r28, 123
	sbci	r29, 0
	out	63, r0
	in	r0, 63
	subi	r28, 131
	sbci	r29, 255
	ldd	r20, Y+62
	ldd	r21, Y+63
	subi	r28, 125
	sbci	r29, 0
	out	63, r0
	std	Y+56, r19                       ; 2-byte Folded Spill
	std	Y+55, r18                       ; 2-byte Folded Spill
	subi	r18, 255
	sbci	r19, 255
	std	Y+54, r21                       ; 2-byte Folded Spill
	std	Y+53, r20                       ; 2-byte Folded Spill
	sbci	r20, 255
	sbci	r21, 255
	movw	r26, r22
	sbci	r26, 0
	sbci	r27, 0
	movw	r30, r22
	sbci	r30, 0
	sbci	r31, 0
	in	r0, 63
	adiw	r28, 57
	std	Y+63, r19                       ; 2-byte Folded Spill
	std	Y+62, r18                       ; 2-byte Folded Spill
	sbiw	r28, 57
	out	63, r0
	sub	r18, r24
	sbc	r19, r25
	in	r0, 63
	adiw	r28, 55
	std	Y+63, r21                       ; 2-byte Folded Spill
	std	Y+62, r20                       ; 2-byte Folded Spill
	sbiw	r28, 55
	out	63, r0
	movw	r24, r20
	sbci	r24, 0
	sbci	r25, 0
	std	Y+16, r27                       ; 2-byte Folded Spill
	std	Y+15, r26                       ; 2-byte Folded Spill
	movw	r24, r26
	sbci	r24, 0
	sbci	r25, 0
	std	Y+18, r31                       ; 2-byte Folded Spill
	std	Y+17, r30                       ; 2-byte Folded Spill
	movw	r24, r30
	sbci	r24, 0
	sbci	r25, 0
	lsl	r25
	mov	r18, r1
	rol	r18
	mov	r19, r1
	mov	r24, r1
	mov	r25, r1
	subi	r18, 1
	sbci	r19, 0
	sbci	r24, 0
	sbci	r25, 0
	movw	r20, r22
	sbci	r20, 255
	sbci	r21, 255
	movw	r30, r22
	sbci	r30, 255
	sbci	r31, 255
	in	r0, 63
	subi	r28, 129
	sbci	r29, 255
	ldd	r26, Y+62
	ldd	r27, Y+63
	subi	r28, 127
	sbci	r29, 0
	out	63, r0
	in	r0, 63
	subi	r28, 127
	sbci	r29, 255
	ldd	r16, Y+62
	ldd	r17, Y+63
	subi	r28, 129
	sbci	r29, 0
	out	63, r0
	in	r0, 63
	adiw	r28, 23
	std	Y+63, r27                       ; 2-byte Folded Spill
	std	Y+62, r26                       ; 2-byte Folded Spill
	sbiw	r28, 23
	out	63, r0
	cp	r26, r18
	cpc	r27, r19
	in	r0, 63
	adiw	r28, 25
	std	Y+63, r17                       ; 2-byte Folded Spill
	std	Y+62, r16                       ; 2-byte Folded Spill
	sbiw	r28, 25
	out	63, r0
	cpc	r16, r24
	cpc	r17, r25
	cpc	r22, r20
	cpc	r23, r21
	cpc	r22, r30
	cpc	r23, r31
	ldi	r24, 1
	brlo	.LBB2_16
; %bb.15:
	mov	r24, r1
.LBB2_16:
	clr	r25
	andi	r24, 1
	andi	r25, 0
	in	r0, 63
	subi	r28, 125
	sbci	r29, 255
	ldd	r18, Y+62
	ldd	r19, Y+63
	subi	r28, 131
	sbci	r29, 0
	out	63, r0
	in	r0, 63
	subi	r28, 123
	sbci	r29, 255
	ldd	r20, Y+62
	ldd	r21, Y+63
	subi	r28, 133
	sbci	r29, 0
	out	63, r0
	std	Y+46, r19                       ; 2-byte Folded Spill
	std	Y+45, r18                       ; 2-byte Folded Spill
	subi	r18, 255
	sbci	r19, 255
	std	Y+44, r21                       ; 2-byte Folded Spill
	std	Y+43, r20                       ; 2-byte Folded Spill
	sbci	r20, 255
	sbci	r21, 255
	movw	r26, r22
	sbci	r26, 0
	sbci	r27, 0
	movw	r30, r22
	sbci	r30, 0
	sbci	r31, 0
	in	r0, 63
	adiw	r28, 51
	std	Y+63, r19                       ; 2-byte Folded Spill
	std	Y+62, r18                       ; 2-byte Folded Spill
	sbiw	r28, 51
	out	63, r0
	sub	r18, r24
	sbc	r19, r25
	in	r0, 63
	adiw	r28, 53
	std	Y+63, r21                       ; 2-byte Folded Spill
	std	Y+62, r20                       ; 2-byte Folded Spill
	sbiw	r28, 53
	out	63, r0
	movw	r24, r20
	sbci	r24, 0
	sbci	r25, 0
	std	Y+12, r27                       ; 2-byte Folded Spill
	std	Y+11, r26                       ; 2-byte Folded Spill
	movw	r24, r26
	sbci	r24, 0
	sbci	r25, 0
	std	Y+14, r31                       ; 2-byte Folded Spill
	std	Y+13, r30                       ; 2-byte Folded Spill
	movw	r24, r30
	sbci	r24, 0
	sbci	r25, 0
	lsl	r25
	mov	r18, r1
	rol	r18
	mov	r19, r1
	mov	r24, r1
	mov	r25, r1
	subi	r18, 1
	sbci	r19, 0
	sbci	r24, 0
	sbci	r25, 0
	movw	r20, r22
	sbci	r20, 255
	sbci	r21, 255
	movw	r16, r22
	sbci	r16, 255
	sbci	r17, 255
	in	r0, 63
	subi	r28, 121
	sbci	r29, 255
	ldd	r30, Y+62
	ldd	r31, Y+63
	subi	r28, 135
	sbci	r29, 0
	out	63, r0
	in	r0, 63
	subi	r28, 119
	sbci	r29, 255
	ldd	r26, Y+62
	ldd	r27, Y+63
	subi	r28, 137
	sbci	r29, 0
	out	63, r0
	in	r0, 63
	adiw	r28, 15
	std	Y+63, r31                       ; 2-byte Folded Spill
	std	Y+62, r30                       ; 2-byte Folded Spill
	sbiw	r28, 15
	out	63, r0
	cp	r30, r18
	cpc	r31, r19
	in	r0, 63
	adiw	r28, 17
	std	Y+63, r27                       ; 2-byte Folded Spill
	std	Y+62, r26                       ; 2-byte Folded Spill
	sbiw	r28, 17
	out	63, r0
	cpc	r26, r24
	cpc	r27, r25
	cpc	r22, r20
	cpc	r23, r21
	cpc	r22, r16
	cpc	r23, r17
	ldi	r24, 1
	brlo	.LBB2_18
; %bb.17:
	mov	r24, r1
.LBB2_18:
	clr	r25
	andi	r24, 1
	andi	r25, 0
	in	r0, 63
	subi	r28, 117
	sbci	r29, 255
	ldd	r18, Y+62
	ldd	r19, Y+63
	subi	r28, 139
	sbci	r29, 0
	out	63, r0
	in	r0, 63
	subi	r28, 115
	sbci	r29, 255
	ldd	r30, Y+62
	ldd	r31, Y+63
	subi	r28, 141
	sbci	r29, 0
	out	63, r0
	std	Y+36, r19                       ; 2-byte Folded Spill
	std	Y+35, r18                       ; 2-byte Folded Spill
	movw	r20, r18
	subi	r20, 255
	sbci	r21, 255
	std	Y+32, r31                       ; 2-byte Folded Spill
	std	Y+31, r30                       ; 2-byte Folded Spill
	sbci	r30, 255
	sbci	r31, 255
	movw	r26, r22
	sbci	r26, 0
	sbci	r27, 0
	movw	r18, r22
	sbci	r18, 0
	sbci	r19, 0
	movw	r10, r20
	sub	r20, r24
	sbc	r21, r25
	movw	r4, r30
	movw	r24, r30
	sbci	r24, 0
	sbci	r25, 0
	std	Y+10, r27                       ; 2-byte Folded Spill
	std	Y+9, r26                        ; 2-byte Folded Spill
	movw	r24, r26
	sbci	r24, 0
	sbci	r25, 0
	movw	r6, r18
	movw	r24, r18
	sbci	r24, 0
	sbci	r25, 0
	lsl	r25
	mov	r16, r1
	rol	r16
	mov	r17, r1
	mov	r24, r1
	mov	r25, r1
	subi	r16, 1
	sbci	r17, 254
	sbci	r24, 255
	sbci	r25, 255
	movw	r26, r22
	sbci	r26, 255
	sbci	r27, 255
	movw	r18, r22
	sbci	r18, 255
	sbci	r19, 255
	in	r0, 63
	adiw	r28, 49
	ldd	r20, Y+62                       ; 2-byte Folded Reload
	ldd	r21, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 49
	out	63, r0
	subi	r20, 192
	sbci	r21, 255
	movw	r30, r20
	ldd	r12, Z+2
	ldd	r13, Z+3
	in	r0, 63
	subi	r28, 113
	sbci	r29, 255
	ldd	r30, Y+62
	ldd	r31, Y+63
	subi	r28, 143
	sbci	r29, 0
	out	63, r0
	movw	r2, r30
	cp	r30, r16
	cpc	r31, r17
	movw	r8, r12
	cpc	r12, r24
	cpc	r13, r25
	cpc	r22, r26
	cpc	r23, r27
	cpc	r22, r18
	cpc	r23, r19
	ldi	r24, 1
	brlo	.LBB2_20
; %bb.19:
	mov	r24, r1
.LBB2_20:
	clr	r25
	andi	r24, 1
	andi	r25, 0
	movw	r30, r20
	ldd	r20, Z+4
	ldd	r21, Z+5
	ldd	r14, Z+6
	ldd	r15, Z+7
	movw	r18, r20
	movw	r26, r20
	sub	r18, r24
	sbc	r19, r25
	movw	r24, r14
	sbci	r24, 0
	sbci	r25, 0
	movw	r24, r22
	sbci	r24, 0
	sbci	r25, 0
	movw	r24, r22
	sbci	r24, 0
	sbci	r25, 0
	lsl	r25
	mov	r24, r1
	rol	r24
	mov	r25, r1
	ldi	r18, 1
	ldi	r19, 0
	eor	r18, r24
	eor	r19, r25
	std	Y+52, r19                       ; 2-byte Folded Spill
	std	Y+51, r18                       ; 2-byte Folded Spill
	in	r0, 63
	subi	r28, 105
	sbci	r29, 255
	std	Y+63, r19
	std	Y+62, r18
	subi	r28, 151
	sbci	r29, 0
	out	63, r0
	in	r0, 63
	adiw	r28, 43
	ldd	r24, Y+62                       ; 2-byte Folded Reload
	ldd	r25, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 43
	out	63, r0
	subi	r24, 9
	sbci	r25, 100
	std	Y+50, r25                       ; 2-byte Folded Spill
	std	Y+49, r24                       ; 2-byte Folded Spill
	in	r0, 63
	adiw	r28, 47
	ldd	r24, Y+62                       ; 2-byte Folded Reload
	ldd	r25, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 47
	out	63, r0
	sbci	r24, 56
	sbci	r25, 145
	std	Y+48, r25                       ; 2-byte Folded Spill
	std	Y+47, r24                       ; 2-byte Folded Spill
	movw	r24, r22
	sbci	r24, 0
	sbci	r25, 0
	movw	r24, r22
	sbci	r24, 0
	sbci	r25, 0
	lsl	r25
	sbc	r24, r24
	mov	r25, r24
	in	r0, 63
	subi	r28, 179
	sbci	r29, 255
	ldd	r18, Y+62                       ; 2-byte Folded Reload
	ldd	r19, Y+63                       ; 2-byte Folded Reload
	subi	r28, 77
	sbci	r29, 0
	out	63, r0
	add	r18, r24
	adc	r19, r25
	in	r0, 63
	subi	r28, 179
	sbci	r29, 255
	std	Y+63, r19                       ; 2-byte Folded Spill
	std	Y+62, r18                       ; 2-byte Folded Spill
	subi	r28, 77
	sbci	r29, 0
	out	63, r0
	in	r0, 63
	subi	r28, 181
	sbci	r29, 255
	ldd	r18, Y+62                       ; 2-byte Folded Reload
	ldd	r19, Y+63                       ; 2-byte Folded Reload
	subi	r28, 75
	sbci	r29, 0
	out	63, r0
	adc	r18, r24
	adc	r19, r25
	in	r0, 63
	subi	r28, 181
	sbci	r29, 255
	std	Y+63, r19                       ; 2-byte Folded Spill
	std	Y+62, r18                       ; 2-byte Folded Spill
	subi	r28, 75
	sbci	r29, 0
	out	63, r0
	ldd	r18, Y+39                       ; 2-byte Folded Reload
	ldd	r19, Y+40                       ; 2-byte Folded Reload
	adc	r18, r24
	adc	r19, r25
	ldd	r18, Y+41                       ; 2-byte Folded Reload
	ldd	r19, Y+42                       ; 2-byte Folded Reload
	adc	r18, r24
	adc	r19, r25
	lsl	r19
	sbc	r20, r20
	mov	r21, r20
	in	r0, 63
	adiw	r28, 21
	ldd	r18, Y+62                       ; 2-byte Folded Reload
	ldd	r19, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 21
	out	63, r0
	add	r18, r20
	adc	r19, r21
	in	r0, 63
	adiw	r28, 19
	ldd	r30, Y+62                       ; 2-byte Folded Reload
	ldd	r31, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 19
	out	63, r0
	adc	r30, r20
	adc	r31, r21
	movw	r24, r20
	adc	r24, r22
	adc	r25, r23
	adc	r20, r22
	adc	r21, r23
	subi	r18, 174
	sbci	r19, 71
	std	Y+42, r19                       ; 2-byte Folded Spill
	std	Y+41, r18                       ; 2-byte Folded Spill
	sbci	r30, 156
	sbci	r31, 137
	std	Y+40, r31                       ; 2-byte Folded Spill
	std	Y+39, r30                       ; 2-byte Folded Spill
	sbci	r24, 0
	sbci	r25, 0
	sbci	r20, 0
	sbci	r21, 0
	lsl	r21
	sbc	r24, r24
	mov	r25, r24
	in	r0, 63
	subi	r28, 183
	sbci	r29, 255
	ldd	r18, Y+62                       ; 2-byte Folded Reload
	ldd	r19, Y+63                       ; 2-byte Folded Reload
	subi	r28, 73
	sbci	r29, 0
	out	63, r0
	add	r18, r24
	adc	r19, r25
	in	r0, 63
	subi	r28, 183
	sbci	r29, 255
	std	Y+63, r19                       ; 2-byte Folded Spill
	std	Y+62, r18                       ; 2-byte Folded Spill
	subi	r28, 73
	sbci	r29, 0
	out	63, r0
	in	r0, 63
	subi	r28, 185
	sbci	r29, 255
	ldd	r18, Y+62                       ; 2-byte Folded Reload
	ldd	r19, Y+63                       ; 2-byte Folded Reload
	subi	r28, 71
	sbci	r29, 0
	out	63, r0
	adc	r18, r24
	adc	r19, r25
	in	r0, 63
	subi	r28, 185
	sbci	r29, 255
	std	Y+63, r19                       ; 2-byte Folded Spill
	std	Y+62, r18                       ; 2-byte Folded Spill
	subi	r28, 71
	sbci	r29, 0
	out	63, r0
	ldd	r18, Y+33                       ; 2-byte Folded Reload
	ldd	r19, Y+34                       ; 2-byte Folded Reload
	adc	r18, r24
	adc	r19, r25
	ldd	r18, Y+37                       ; 2-byte Folded Reload
	ldd	r19, Y+38                       ; 2-byte Folded Reload
	adc	r18, r24
	adc	r19, r25
	lsl	r19
	sbc	r20, r20
	mov	r21, r20
	in	r0, 63
	adiw	r28, 39
	ldd	r18, Y+62                       ; 2-byte Folded Reload
	ldd	r19, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 39
	out	63, r0
	add	r18, r20
	adc	r19, r21
	in	r0, 63
	adiw	r28, 41
	ldd	r30, Y+62                       ; 2-byte Folded Reload
	ldd	r31, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 41
	out	63, r0
	adc	r30, r20
	adc	r31, r21
	movw	r24, r20
	adc	r24, r22
	adc	r25, r23
	adc	r20, r22
	adc	r21, r23
	subi	r18, 208
	sbci	r19, 165
	std	Y+38, r19                       ; 2-byte Folded Spill
	std	Y+37, r18                       ; 2-byte Folded Spill
	sbci	r30, 9
	sbci	r31, 247
	std	Y+34, r31                       ; 2-byte Folded Spill
	std	Y+33, r30                       ; 2-byte Folded Spill
	sbci	r24, 0
	sbci	r25, 0
	sbci	r20, 0
	sbci	r21, 0
	lsl	r21
	sbc	r24, r24
	mov	r25, r24
	in	r0, 63
	subi	r28, 189
	sbci	r29, 255
	ldd	r18, Y+62                       ; 2-byte Folded Reload
	ldd	r19, Y+63                       ; 2-byte Folded Reload
	subi	r28, 67
	sbci	r29, 0
	out	63, r0
	add	r18, r24
	adc	r19, r25
	in	r0, 63
	subi	r28, 189
	sbci	r29, 255
	std	Y+63, r19                       ; 2-byte Folded Spill
	std	Y+62, r18                       ; 2-byte Folded Spill
	subi	r28, 67
	sbci	r29, 0
	out	63, r0
	in	r0, 63
	subi	r28, 187
	sbci	r29, 255
	ldd	r18, Y+62                       ; 2-byte Folded Reload
	ldd	r19, Y+63                       ; 2-byte Folded Reload
	subi	r28, 69
	sbci	r29, 0
	out	63, r0
	adc	r18, r24
	adc	r19, r25
	in	r0, 63
	subi	r28, 187
	sbci	r29, 255
	std	Y+63, r19                       ; 2-byte Folded Spill
	std	Y+62, r18                       ; 2-byte Folded Spill
	subi	r28, 69
	sbci	r29, 0
	out	63, r0
	ldd	r18, Y+27                       ; 2-byte Folded Reload
	ldd	r19, Y+28                       ; 2-byte Folded Reload
	adc	r18, r24
	adc	r19, r25
	ldd	r18, Y+29                       ; 2-byte Folded Reload
	ldd	r19, Y+30                       ; 2-byte Folded Reload
	adc	r18, r24
	adc	r19, r25
	lsl	r19
	sbc	r24, r24
	mov	r25, r24
	in	r0, 63
	adiw	r28, 35
	ldd	r20, Y+62                       ; 2-byte Folded Reload
	ldd	r21, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 35
	out	63, r0
	add	r20, r24
	adc	r21, r25
	in	r0, 63
	adiw	r28, 37
	ldd	r30, Y+62                       ; 2-byte Folded Reload
	ldd	r31, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 37
	out	63, r0
	adc	r30, r24
	adc	r31, r25
	movw	r18, r24
	adc	r18, r22
	adc	r19, r23
	adc	r24, r22
	adc	r25, r23
	subi	r20, 107
	sbci	r21, 150
	std	Y+30, r21                       ; 2-byte Folded Spill
	std	Y+29, r20                       ; 2-byte Folded Spill
	sbci	r30, 47
	sbci	r31, 191
	std	Y+28, r31                       ; 2-byte Folded Spill
	std	Y+27, r30                       ; 2-byte Folded Spill
	sbci	r18, 0
	sbci	r19, 0
	sbci	r24, 0
	sbci	r25, 0
	lsl	r25
	sbc	r24, r24
	mov	r25, r24
	in	r0, 63
	subi	r28, 191
	sbci	r29, 255
	ldd	r18, Y+62                       ; 2-byte Folded Reload
	ldd	r19, Y+63                       ; 2-byte Folded Reload
	subi	r28, 65
	sbci	r29, 0
	out	63, r0
	add	r18, r24
	adc	r19, r25
	in	r0, 63
	subi	r28, 191
	sbci	r29, 255
	std	Y+63, r19                       ; 2-byte Folded Spill
	std	Y+62, r18                       ; 2-byte Folded Spill
	subi	r28, 65
	sbci	r29, 0
	out	63, r0
	in	r0, 63
	adiw	r28, 63
	ldd	r18, Y+62                       ; 2-byte Folded Reload
	ldd	r19, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 63
	out	63, r0
	adc	r18, r24
	adc	r19, r25
	in	r0, 63
	adiw	r28, 63
	std	Y+63, r19                       ; 2-byte Folded Spill
	std	Y+62, r18                       ; 2-byte Folded Spill
	sbiw	r28, 63
	out	63, r0
	ldd	r18, Y+23                       ; 2-byte Folded Reload
	ldd	r19, Y+24                       ; 2-byte Folded Reload
	adc	r18, r24
	adc	r19, r25
	ldd	r18, Y+25                       ; 2-byte Folded Reload
	ldd	r19, Y+26                       ; 2-byte Folded Reload
	adc	r18, r24
	adc	r19, r25
	lsl	r19
	sbc	r24, r24
	mov	r25, r24
	in	r0, 63
	adiw	r28, 31
	ldd	r20, Y+62                       ; 2-byte Folded Reload
	ldd	r21, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 31
	out	63, r0
	add	r20, r24
	adc	r21, r25
	in	r0, 63
	adiw	r28, 33
	ldd	r30, Y+62                       ; 2-byte Folded Reload
	ldd	r31, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 33
	out	63, r0
	adc	r30, r24
	adc	r31, r25
	movw	r18, r24
	adc	r18, r22
	adc	r19, r23
	adc	r24, r22
	adc	r25, r23
	subi	r20, 250
	sbci	r21, 255
	std	Y+26, r21                       ; 2-byte Folded Spill
	std	Y+25, r20                       ; 2-byte Folded Spill
	sbci	r30, 255
	sbci	r31, 255
	std	Y+24, r31                       ; 2-byte Folded Spill
	std	Y+23, r30                       ; 2-byte Folded Spill
	sbci	r18, 0
	sbci	r19, 0
	sbci	r24, 0
	sbci	r25, 0
	lsl	r25
	sbc	r24, r24
	mov	r25, r24
	in	r0, 63
	adiw	r28, 59
	ldd	r18, Y+62                       ; 2-byte Folded Reload
	ldd	r19, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 59
	out	63, r0
	add	r18, r24
	adc	r19, r25
	in	r0, 63
	adiw	r28, 59
	std	Y+63, r19                       ; 2-byte Folded Spill
	std	Y+62, r18                       ; 2-byte Folded Spill
	sbiw	r28, 59
	out	63, r0
	in	r0, 63
	adiw	r28, 61
	ldd	r18, Y+62                       ; 2-byte Folded Reload
	ldd	r19, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 61
	out	63, r0
	adc	r18, r24
	adc	r19, r25
	in	r0, 63
	adiw	r28, 61
	std	Y+63, r19                       ; 2-byte Folded Spill
	std	Y+62, r18                       ; 2-byte Folded Spill
	sbiw	r28, 61
	out	63, r0
	ldd	r18, Y+19                       ; 2-byte Folded Reload
	ldd	r19, Y+20                       ; 2-byte Folded Reload
	adc	r18, r24
	adc	r19, r25
	ldd	r18, Y+21                       ; 2-byte Folded Reload
	ldd	r19, Y+22                       ; 2-byte Folded Reload
	adc	r18, r24
	adc	r19, r25
	lsl	r19
	sbc	r24, r24
	mov	r25, r24
	in	r0, 63
	adiw	r28, 27
	ldd	r20, Y+62                       ; 2-byte Folded Reload
	ldd	r21, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 27
	out	63, r0
	add	r20, r24
	adc	r21, r25
	in	r0, 63
	adiw	r28, 29
	ldd	r30, Y+62                       ; 2-byte Folded Reload
	ldd	r31, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 29
	out	63, r0
	adc	r30, r24
	adc	r31, r25
	movw	r18, r24
	adc	r18, r22
	adc	r19, r23
	adc	r24, r22
	adc	r25, r23
	subi	r20, 255
	sbci	r21, 255
	std	Y+22, r21                       ; 2-byte Folded Spill
	std	Y+21, r20                       ; 2-byte Folded Spill
	sbci	r30, 255
	sbci	r31, 255
	std	Y+20, r31                       ; 2-byte Folded Spill
	std	Y+19, r30                       ; 2-byte Folded Spill
	sbci	r18, 0
	sbci	r19, 0
	sbci	r24, 0
	sbci	r25, 0
	lsl	r25
	sbc	r24, r24
	mov	r25, r24
	in	r0, 63
	adiw	r28, 57
	ldd	r18, Y+62                       ; 2-byte Folded Reload
	ldd	r19, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 57
	out	63, r0
	add	r18, r24
	adc	r19, r25
	in	r0, 63
	adiw	r28, 57
	std	Y+63, r19                       ; 2-byte Folded Spill
	std	Y+62, r18                       ; 2-byte Folded Spill
	sbiw	r28, 57
	out	63, r0
	in	r0, 63
	adiw	r28, 55
	ldd	r18, Y+62                       ; 2-byte Folded Reload
	ldd	r19, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 55
	out	63, r0
	adc	r18, r24
	adc	r19, r25
	in	r0, 63
	adiw	r28, 55
	std	Y+63, r19                       ; 2-byte Folded Spill
	std	Y+62, r18                       ; 2-byte Folded Spill
	sbiw	r28, 55
	out	63, r0
	ldd	r18, Y+15                       ; 2-byte Folded Reload
	ldd	r19, Y+16                       ; 2-byte Folded Reload
	adc	r18, r24
	adc	r19, r25
	ldd	r18, Y+17                       ; 2-byte Folded Reload
	ldd	r19, Y+18                       ; 2-byte Folded Reload
	adc	r18, r24
	adc	r19, r25
	lsl	r19
	sbc	r24, r24
	mov	r25, r24
	in	r0, 63
	adiw	r28, 23
	ldd	r20, Y+62                       ; 2-byte Folded Reload
	ldd	r21, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 23
	out	63, r0
	add	r20, r24
	adc	r21, r25
	in	r0, 63
	adiw	r28, 25
	ldd	r30, Y+62                       ; 2-byte Folded Reload
	ldd	r31, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 25
	out	63, r0
	adc	r30, r24
	adc	r31, r25
	movw	r18, r24
	adc	r18, r22
	adc	r19, r23
	adc	r24, r22
	adc	r25, r23
	subi	r20, 255
	sbci	r21, 255
	std	Y+18, r21                       ; 2-byte Folded Spill
	std	Y+17, r20                       ; 2-byte Folded Spill
	sbci	r30, 255
	sbci	r31, 255
	std	Y+16, r31                       ; 2-byte Folded Spill
	std	Y+15, r30                       ; 2-byte Folded Spill
	sbci	r18, 0
	sbci	r19, 0
	sbci	r24, 0
	sbci	r25, 0
	lsl	r25
	sbc	r24, r24
	mov	r25, r24
	in	r0, 63
	adiw	r28, 51
	ldd	r18, Y+62                       ; 2-byte Folded Reload
	ldd	r19, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 51
	out	63, r0
	add	r18, r24
	adc	r19, r25
	in	r0, 63
	adiw	r28, 51
	std	Y+63, r19                       ; 2-byte Folded Spill
	std	Y+62, r18                       ; 2-byte Folded Spill
	sbiw	r28, 51
	out	63, r0
	in	r0, 63
	adiw	r28, 53
	ldd	r18, Y+62                       ; 2-byte Folded Reload
	ldd	r19, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 53
	out	63, r0
	adc	r18, r24
	adc	r19, r25
	in	r0, 63
	adiw	r28, 53
	std	Y+63, r19                       ; 2-byte Folded Spill
	std	Y+62, r18                       ; 2-byte Folded Spill
	sbiw	r28, 53
	out	63, r0
	ldd	r18, Y+11                       ; 2-byte Folded Reload
	ldd	r19, Y+12                       ; 2-byte Folded Reload
	adc	r18, r24
	adc	r19, r25
	ldd	r18, Y+13                       ; 2-byte Folded Reload
	ldd	r19, Y+14                       ; 2-byte Folded Reload
	adc	r18, r24
	adc	r19, r25
	lsl	r19
	sbc	r24, r24
	mov	r25, r24
	in	r0, 63
	adiw	r28, 15
	ldd	r20, Y+62                       ; 2-byte Folded Reload
	ldd	r21, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 15
	out	63, r0
	add	r20, r24
	adc	r21, r25
	in	r0, 63
	adiw	r28, 17
	ldd	r30, Y+62                       ; 2-byte Folded Reload
	ldd	r31, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 17
	out	63, r0
	adc	r30, r24
	adc	r31, r25
	movw	r18, r24
	adc	r18, r22
	adc	r19, r23
	adc	r24, r22
	adc	r25, r23
	subi	r20, 255
	sbci	r21, 255
	std	Y+14, r21                       ; 2-byte Folded Spill
	std	Y+13, r20                       ; 2-byte Folded Spill
	sbci	r30, 255
	sbci	r31, 255
	std	Y+12, r31                       ; 2-byte Folded Spill
	std	Y+11, r30                       ; 2-byte Folded Spill
	sbci	r18, 0
	sbci	r19, 0
	sbci	r24, 0
	sbci	r25, 0
	lsl	r25
	sbc	r24, r24
	mov	r25, r24
	add	r10, r24
	adc	r11, r25
	std	Y+8, r11                        ; 2-byte Folded Spill
	std	Y+7, r10                        ; 2-byte Folded Spill
	adc	r4, r24
	adc	r5, r25
	std	Y+6, r5                         ; 2-byte Folded Spill
	std	Y+5, r4                         ; 2-byte Folded Spill
	ldd	r18, Y+9                        ; 2-byte Folded Reload
	ldd	r19, Y+10                       ; 2-byte Folded Reload
	adc	r18, r24
	adc	r19, r25
	adc	r6, r24
	adc	r7, r25
	lsl	r7
	sbc	r20, r20
	mov	r21, r20
	movw	r16, r2
	add	r16, r20
	adc	r17, r21
	movw	r18, r8
	adc	r18, r20
	adc	r19, r21
	movw	r30, r20
	adc	r30, r22
	adc	r31, r23
	adc	r20, r22
	adc	r21, r23
	subi	r16, 255
	sbci	r17, 1
	sbci	r18, 0
	sbci	r19, 0
	sbci	r30, 0
	sbci	r31, 0
	sbci	r20, 0
	sbci	r21, 0
	lsl	r21
	sbc	r30, r30
	mov	r31, r30
	movw	r4, r30
	add	r4, r26
	adc	r5, r27
	movw	r6, r26
	adc	r30, r14
	adc	r31, r15
	in	r0, 63
	subi	r28, 105
	sbci	r29, 255
	ldd	r24, Y+62
	ldd	r25, Y+63
	subi	r28, 151
	sbci	r29, 0
	out	63, r0
	movw	r20, r24
	lsl	r21
	sbc	r21, r21
	mov	r20, r21
	mov	r26, r21
	lsl	r26
	sbc	r26, r26
	mov	r27, r26
	movw	r12, r22
	sub	r12, r24
	sbc	r13, r25
	std	Y+10, r13                       ; 2-byte Folded Spill
	std	Y+9, r12                        ; 2-byte Folded Spill
	movw	r12, r22
	sbc	r12, r20
	sbc	r13, r21
	std	Y+2, r13                        ; 2-byte Folded Spill
	std	Y+1, r12                        ; 2-byte Folded Spill
	movw	r12, r22
	sbc	r12, r26
	sbc	r13, r27
	movw	r10, r22
	sbc	r10, r26
	sbc	r11, r27
	and	r30, r10
	and	r31, r11
	subi	r24, 1
	sbci	r25, 0
	std	Y+4, r25                        ; 2-byte Folded Spill
	std	Y+3, r24                        ; 2-byte Folded Spill
	sbci	r20, 0
	sbci	r21, 0
	movw	r24, r20
	movw	r20, r26
	sbci	r20, 0
	sbci	r21, 0
	sbci	r26, 0
	sbci	r27, 0
	and	r14, r26
	and	r15, r27
	or	r14, r30
	or	r15, r31
	in	r0, 63
	adiw	r28, 45
	ldd	r30, Y+62                       ; 2-byte Folded Reload
	ldd	r31, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 45
	out	63, r0
	subi	r30, 192
	sbci	r31, 255
	std	Z+7, r15
	std	Z+6, r14
	and	r4, r12
	and	r5, r13
	and	r6, r20
	and	r7, r21
	or	r6, r4
	or	r7, r5
	std	Z+5, r7
	std	Z+4, r6
	ldd	r14, Y+1                        ; 2-byte Folded Reload
	ldd	r15, Y+2                        ; 2-byte Folded Reload
	and	r18, r14
	and	r19, r15
	movw	r4, r24
	and	r8, r4
	and	r9, r5
	or	r8, r18
	or	r9, r19
	std	Z+3, r9
	std	Z+2, r8
	ldd	r6, Y+9                         ; 2-byte Folded Reload
	ldd	r7, Y+10                        ; 2-byte Folded Reload
	and	r16, r6
	and	r17, r7
	ldd	r8, Y+3                         ; 2-byte Folded Reload
	ldd	r9, Y+4                         ; 2-byte Folded Reload
	and	r2, r8
	and	r3, r9
	or	r2, r16
	or	r3, r17
	std	Z+1, r3
	st	Z, r2
	ldd	r18, Y+5                        ; 2-byte Folded Reload
	ldd	r19, Y+6                        ; 2-byte Folded Reload
	and	r18, r10
	and	r19, r11
	ldd	r24, Y+31                       ; 2-byte Folded Reload
	ldd	r25, Y+32                       ; 2-byte Folded Reload
	and	r24, r26
	and	r25, r27
	or	r24, r18
	or	r25, r19
	in	r0, 63
	adiw	r28, 45
	ldd	r30, Y+62                       ; 2-byte Folded Reload
	ldd	r31, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 45
	out	63, r0
	std	Z+63, r25
	std	Z+62, r24
	ldd	r18, Y+7                        ; 2-byte Folded Reload
	ldd	r19, Y+8                        ; 2-byte Folded Reload
	movw	r2, r12
	and	r18, r2
	and	r19, r3
	ldd	r24, Y+35                       ; 2-byte Folded Reload
	ldd	r25, Y+36                       ; 2-byte Folded Reload
	and	r24, r20
	and	r25, r21
	or	r24, r18
	or	r25, r19
	std	Z+61, r25
	std	Z+60, r24
	movw	r12, r14
	ldd	r14, Y+11                       ; 2-byte Folded Reload
	ldd	r15, Y+12                       ; 2-byte Folded Reload
	and	r14, r12
	and	r15, r13
	movw	r18, r4
	in	r0, 63
	adiw	r28, 17
	ldd	r24, Y+62                       ; 2-byte Folded Reload
	ldd	r25, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 17
	out	63, r0
	and	r24, r18
	and	r25, r19
	or	r24, r14
	or	r25, r15
	std	Z+59, r25
	std	Z+58, r24
	movw	r14, r6
	ldd	r6, Y+13                        ; 2-byte Folded Reload
	ldd	r7, Y+14                        ; 2-byte Folded Reload
	and	r6, r14
	and	r7, r15
	in	r0, 63
	adiw	r28, 15
	ldd	r24, Y+62                       ; 2-byte Folded Reload
	ldd	r25, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 15
	out	63, r0
	and	r24, r8
	and	r25, r9
	movw	r16, r8
	or	r24, r6
	or	r25, r7
	std	Z+57, r25
	std	Z+56, r24
	in	r0, 63
	adiw	r28, 53
	ldd	r6, Y+62                        ; 2-byte Folded Reload
	ldd	r7, Y+63                        ; 2-byte Folded Reload
	sbiw	r28, 53
	out	63, r0
	and	r6, r10
	and	r7, r11
	ldd	r24, Y+43                       ; 2-byte Folded Reload
	ldd	r25, Y+44                       ; 2-byte Folded Reload
	and	r24, r26
	and	r25, r27
	or	r24, r6
	or	r25, r7
	std	Z+55, r25
	std	Z+54, r24
	in	r0, 63
	adiw	r28, 51
	ldd	r4, Y+62                        ; 2-byte Folded Reload
	ldd	r5, Y+63                        ; 2-byte Folded Reload
	sbiw	r28, 51
	out	63, r0
	and	r4, r2
	and	r5, r3
	movw	r8, r2
	ldd	r24, Y+45                       ; 2-byte Folded Reload
	ldd	r25, Y+46                       ; 2-byte Folded Reload
	and	r24, r20
	and	r25, r21
	movw	r6, r20
	or	r24, r4
	or	r25, r5
	std	Z+53, r25
	std	Z+52, r24
	ldd	r4, Y+15                        ; 2-byte Folded Reload
	ldd	r5, Y+16                        ; 2-byte Folded Reload
	and	r4, r12
	and	r5, r13
	in	r0, 63
	adiw	r28, 25
	ldd	r24, Y+62                       ; 2-byte Folded Reload
	ldd	r25, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 25
	out	63, r0
	and	r24, r18
	and	r25, r19
	movw	r20, r18
	or	r24, r4
	or	r25, r5
	std	Z+51, r25
	std	Z+50, r24
	ldd	r18, Y+17                       ; 2-byte Folded Reload
	ldd	r19, Y+18                       ; 2-byte Folded Reload
	and	r18, r14
	and	r19, r15
	in	r0, 63
	adiw	r28, 23
	ldd	r24, Y+62                       ; 2-byte Folded Reload
	ldd	r25, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 23
	out	63, r0
	and	r24, r16
	and	r25, r17
	or	r24, r18
	or	r25, r19
	std	Z+49, r25
	std	Z+48, r24
	in	r0, 63
	adiw	r28, 55
	ldd	r18, Y+62                       ; 2-byte Folded Reload
	ldd	r19, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 55
	out	63, r0
	and	r18, r10
	and	r19, r11
	ldd	r24, Y+53                       ; 2-byte Folded Reload
	ldd	r25, Y+54                       ; 2-byte Folded Reload
	and	r24, r26
	and	r25, r27
	or	r24, r18
	or	r25, r19
	std	Z+47, r25
	std	Z+46, r24
	in	r0, 63
	adiw	r28, 57
	ldd	r18, Y+62                       ; 2-byte Folded Reload
	ldd	r19, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 57
	out	63, r0
	and	r18, r8
	and	r19, r9
	ldd	r24, Y+55                       ; 2-byte Folded Reload
	ldd	r25, Y+56                       ; 2-byte Folded Reload
	and	r24, r6
	and	r25, r7
	or	r24, r18
	or	r25, r19
	std	Z+45, r25
	std	Z+44, r24
	ldd	r18, Y+19                       ; 2-byte Folded Reload
	ldd	r19, Y+20                       ; 2-byte Folded Reload
	and	r18, r12
	and	r19, r13
	in	r0, 63
	adiw	r28, 29
	ldd	r24, Y+62                       ; 2-byte Folded Reload
	ldd	r25, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 29
	out	63, r0
	and	r24, r20
	and	r25, r21
	or	r24, r18
	or	r25, r19
	std	Z+43, r25
	std	Z+42, r24
	ldd	r18, Y+21                       ; 2-byte Folded Reload
	ldd	r19, Y+22                       ; 2-byte Folded Reload
	and	r18, r14
	and	r19, r15
	in	r0, 63
	adiw	r28, 27
	ldd	r24, Y+62                       ; 2-byte Folded Reload
	ldd	r25, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 27
	out	63, r0
	and	r24, r16
	and	r25, r17
	or	r24, r18
	or	r25, r19
	std	Z+41, r25
	std	Z+40, r24
	in	r0, 63
	adiw	r28, 61
	ldd	r18, Y+62                       ; 2-byte Folded Reload
	ldd	r19, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 61
	out	63, r0
	and	r18, r10
	and	r19, r11
	ldd	r24, Y+57                       ; 2-byte Folded Reload
	ldd	r25, Y+58                       ; 2-byte Folded Reload
	and	r24, r26
	and	r25, r27
	or	r24, r18
	or	r25, r19
	std	Z+39, r25
	std	Z+38, r24
	in	r0, 63
	adiw	r28, 59
	ldd	r18, Y+62                       ; 2-byte Folded Reload
	ldd	r19, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 59
	out	63, r0
	and	r18, r8
	and	r19, r9
	ldd	r24, Y+59                       ; 2-byte Folded Reload
	ldd	r25, Y+60                       ; 2-byte Folded Reload
	and	r24, r6
	and	r25, r7
	or	r24, r18
	or	r25, r19
	std	Z+37, r25
	std	Z+36, r24
	ldd	r18, Y+23                       ; 2-byte Folded Reload
	ldd	r19, Y+24                       ; 2-byte Folded Reload
	and	r18, r12
	and	r19, r13
	in	r0, 63
	adiw	r28, 33
	ldd	r24, Y+62                       ; 2-byte Folded Reload
	ldd	r25, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 33
	out	63, r0
	and	r24, r20
	and	r25, r21
	or	r24, r18
	or	r25, r19
	std	Z+35, r25
	std	Z+34, r24
	ldd	r18, Y+25                       ; 2-byte Folded Reload
	ldd	r19, Y+26                       ; 2-byte Folded Reload
	and	r18, r14
	and	r19, r15
	in	r0, 63
	adiw	r28, 31
	ldd	r24, Y+62                       ; 2-byte Folded Reload
	ldd	r25, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 31
	out	63, r0
	and	r24, r16
	and	r25, r17
	or	r24, r18
	or	r25, r19
	std	Z+33, r25
	std	Z+32, r24
	in	r0, 63
	adiw	r28, 63
	ldd	r18, Y+62                       ; 2-byte Folded Reload
	ldd	r19, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 63
	out	63, r0
	and	r18, r10
	and	r19, r11
	ldd	r24, Y+61                       ; 2-byte Folded Reload
	ldd	r25, Y+62                       ; 2-byte Folded Reload
	and	r24, r26
	and	r25, r27
	or	r24, r18
	or	r25, r19
	std	Z+31, r25
	std	Z+30, r24
	in	r0, 63
	subi	r28, 191
	sbci	r29, 255
	ldd	r18, Y+62                       ; 2-byte Folded Reload
	ldd	r19, Y+63                       ; 2-byte Folded Reload
	subi	r28, 65
	sbci	r29, 0
	out	63, r0
	and	r18, r8
	and	r19, r9
	in	r0, 63
	adiw	r28, 1
	ldd	r24, Y+62                       ; 2-byte Folded Reload
	ldd	r25, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 1
	out	63, r0
	and	r24, r6
	and	r25, r7
	or	r24, r18
	or	r25, r19
	std	Z+29, r25
	std	Z+28, r24
	ldd	r18, Y+27                       ; 2-byte Folded Reload
	ldd	r19, Y+28                       ; 2-byte Folded Reload
	and	r18, r12
	and	r19, r13
	in	r0, 63
	adiw	r28, 37
	ldd	r24, Y+62                       ; 2-byte Folded Reload
	ldd	r25, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 37
	out	63, r0
	and	r24, r20
	and	r25, r21
	or	r24, r18
	or	r25, r19
	std	Z+27, r25
	std	Z+26, r24
	ldd	r18, Y+29                       ; 2-byte Folded Reload
	ldd	r19, Y+30                       ; 2-byte Folded Reload
	and	r18, r14
	and	r19, r15
	in	r0, 63
	adiw	r28, 35
	ldd	r24, Y+62                       ; 2-byte Folded Reload
	ldd	r25, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 35
	out	63, r0
	and	r24, r16
	and	r25, r17
	or	r24, r18
	or	r25, r19
	std	Z+25, r25
	std	Z+24, r24
	in	r0, 63
	subi	r28, 187
	sbci	r29, 255
	ldd	r18, Y+62                       ; 2-byte Folded Reload
	ldd	r19, Y+63                       ; 2-byte Folded Reload
	subi	r28, 69
	sbci	r29, 0
	out	63, r0
	and	r18, r10
	and	r19, r11
	in	r0, 63
	adiw	r28, 3
	ldd	r24, Y+62                       ; 2-byte Folded Reload
	ldd	r25, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 3
	out	63, r0
	and	r24, r26
	and	r25, r27
	or	r24, r18
	or	r25, r19
	std	Z+23, r25
	std	Z+22, r24
	in	r0, 63
	subi	r28, 189
	sbci	r29, 255
	ldd	r18, Y+62                       ; 2-byte Folded Reload
	ldd	r19, Y+63                       ; 2-byte Folded Reload
	subi	r28, 67
	sbci	r29, 0
	out	63, r0
	and	r18, r8
	and	r19, r9
	in	r0, 63
	adiw	r28, 5
	ldd	r24, Y+62                       ; 2-byte Folded Reload
	ldd	r25, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 5
	out	63, r0
	and	r24, r6
	and	r25, r7
	or	r24, r18
	or	r25, r19
	std	Z+21, r25
	std	Z+20, r24
	ldd	r18, Y+33                       ; 2-byte Folded Reload
	ldd	r19, Y+34                       ; 2-byte Folded Reload
	and	r18, r12
	and	r19, r13
	in	r0, 63
	adiw	r28, 41
	ldd	r24, Y+62                       ; 2-byte Folded Reload
	ldd	r25, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 41
	out	63, r0
	and	r24, r20
	and	r25, r21
	or	r24, r18
	or	r25, r19
	std	Z+19, r25
	std	Z+18, r24
	ldd	r18, Y+37                       ; 2-byte Folded Reload
	ldd	r19, Y+38                       ; 2-byte Folded Reload
	and	r18, r14
	and	r19, r15
	in	r0, 63
	adiw	r28, 39
	ldd	r24, Y+62                       ; 2-byte Folded Reload
	ldd	r25, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 39
	out	63, r0
	and	r24, r16
	and	r25, r17
	or	r24, r18
	or	r25, r19
	std	Z+17, r25
	std	Z+16, r24
	in	r0, 63
	subi	r28, 185
	sbci	r29, 255
	ldd	r18, Y+62                       ; 2-byte Folded Reload
	ldd	r19, Y+63                       ; 2-byte Folded Reload
	subi	r28, 71
	sbci	r29, 0
	out	63, r0
	and	r18, r10
	and	r19, r11
	in	r0, 63
	adiw	r28, 7
	ldd	r24, Y+62                       ; 2-byte Folded Reload
	ldd	r25, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 7
	out	63, r0
	and	r24, r26
	and	r25, r27
	or	r24, r18
	or	r25, r19
	std	Z+15, r25
	std	Z+14, r24
	in	r0, 63
	subi	r28, 183
	sbci	r29, 255
	ldd	r18, Y+62                       ; 2-byte Folded Reload
	ldd	r19, Y+63                       ; 2-byte Folded Reload
	subi	r28, 73
	sbci	r29, 0
	out	63, r0
	and	r18, r8
	and	r19, r9
	in	r0, 63
	adiw	r28, 9
	ldd	r24, Y+62                       ; 2-byte Folded Reload
	ldd	r25, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 9
	out	63, r0
	and	r24, r6
	and	r25, r7
	or	r24, r18
	or	r25, r19
	std	Z+13, r25
	std	Z+12, r24
	ldd	r24, Y+39                       ; 2-byte Folded Reload
	ldd	r25, Y+40                       ; 2-byte Folded Reload
	and	r24, r12
	and	r25, r13
	in	r0, 63
	adiw	r28, 19
	ldd	r18, Y+62                       ; 2-byte Folded Reload
	ldd	r19, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 19
	out	63, r0
	and	r18, r20
	and	r19, r21
	or	r18, r24
	or	r19, r25
	std	Z+11, r19
	std	Z+10, r18
	ldd	r24, Y+41                       ; 2-byte Folded Reload
	ldd	r25, Y+42                       ; 2-byte Folded Reload
	and	r24, r14
	and	r25, r15
	in	r0, 63
	adiw	r28, 21
	ldd	r18, Y+62                       ; 2-byte Folded Reload
	ldd	r19, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 21
	out	63, r0
	and	r18, r16
	and	r19, r17
	or	r18, r24
	or	r19, r25
	std	Z+9, r19
	std	Z+8, r18
	in	r0, 63
	subi	r28, 181
	sbci	r29, 255
	ldd	r24, Y+62                       ; 2-byte Folded Reload
	ldd	r25, Y+63                       ; 2-byte Folded Reload
	subi	r28, 75
	sbci	r29, 0
	out	63, r0
	and	r10, r24
	and	r11, r25
	in	r0, 63
	adiw	r28, 11
	ldd	r24, Y+62                       ; 2-byte Folded Reload
	ldd	r25, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 11
	out	63, r0
	and	r26, r24
	and	r27, r25
	or	r26, r10
	or	r27, r11
	std	Z+7, r27
	std	Z+6, r26
	in	r0, 63
	subi	r28, 179
	sbci	r29, 255
	ldd	r24, Y+62                       ; 2-byte Folded Reload
	ldd	r25, Y+63                       ; 2-byte Folded Reload
	subi	r28, 77
	sbci	r29, 0
	out	63, r0
	movw	r26, r8
	and	r26, r24
	and	r27, r25
	in	r0, 63
	adiw	r28, 13
	ldd	r24, Y+62                       ; 2-byte Folded Reload
	ldd	r25, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 13
	out	63, r0
	movw	r18, r6
	and	r18, r24
	and	r19, r25
	or	r18, r26
	or	r19, r27
	std	Z+5, r19
	std	Z+4, r18
	ldd	r24, Y+47                       ; 2-byte Folded Reload
	ldd	r25, Y+48                       ; 2-byte Folded Reload
	movw	r18, r12
	and	r18, r24
	and	r19, r25
	in	r0, 63
	adiw	r28, 47
	ldd	r24, Y+62                       ; 2-byte Folded Reload
	ldd	r25, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 47
	out	63, r0
	and	r20, r24
	and	r21, r25
	or	r20, r18
	or	r21, r19
	std	Z+3, r21
	std	Z+2, r20
	ldd	r24, Y+49                       ; 2-byte Folded Reload
	ldd	r25, Y+50                       ; 2-byte Folded Reload
	movw	r20, r14
	and	r20, r24
	and	r21, r25
	in	r0, 63
	adiw	r28, 43
	ldd	r24, Y+62                       ; 2-byte Folded Reload
	ldd	r25, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 43
	out	63, r0
	movw	r18, r16
	and	r18, r24
	and	r19, r25
	or	r18, r20
	or	r19, r21
	std	Z+1, r19
	st	Z, r18
	ldi	r20, 72
	ldi	r21, 0
	in	r0, 63
	adiw	r28, 49
	ldd	r16, Y+62                       ; 2-byte Folded Reload
	ldd	r17, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 49
	out	63, r0
	movw	r24, r16
	call	memset
	;APP
	;NO_APP
	ldd	r24, Y+51                       ; 2-byte Folded Reload
	ldd	r25, Y+52                       ; 2-byte Folded Reload
	subi	r28, 42
	sbci	r29, 255
	in	r0, 63
	cli
	out	62, r29
	out	63, r0
	out	61, r28
	pop	r29
	pop	r28
	pop	r17
	pop	r16
	pop	r15
	pop	r14
	pop	r13
	pop	r12
	pop	r11
	pop	r10
	pop	r9
	pop	r8
	pop	r7
	pop	r6
	pop	r5
	pop	r4
	pop	r3
	pop	r2
	ret
.Lfunc_end2:
	.size	a2_scalar_add, .Lfunc_end2-a2_scalar_add
                                        ; -- End function
	.ident	"clang version 22.1.8"
	.section	".note.GNU-stack","",@progbits
	.addrsig
