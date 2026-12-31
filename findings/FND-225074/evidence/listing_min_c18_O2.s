	.text
.set __tmp_reg__, 0
.set __zero_reg__, 1
.set __SREG__, 63
.set __SP_H__, 62
.set __SP_L__, 61
.set __EIND__, 60
.set __RAMPZ__, 59
	.file	"subb_min.c"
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
	ldi	r22, 1
	brlo	.LBB1_2
; %bb.1:
	mov	r22, r1
.LBB1_2:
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
	ldi	r22, 1
	brlo	.LBB1_4
; %bb.3:
	mov	r22, r1
.LBB1_4:
	andi	r22, 1
	andi	r23, 0
	movw	r30, r24
	ldd	r18, Z+12
	ldd	r19, Z+13
	ldd	r26, Z+14
	ldd	r27, Z+15
	sub	r18, r22
	sbc	r19, r23
	sbci	r26, 0
	sbci	r27, 0
	movw	r22, r20
	sbci	r22, 0
	sbci	r23, 0
	movw	r16, r20
	sbci	r16, 0
	sbci	r17, 0
	subi	r18, 184
	sbci	r19, 201
	sbci	r26, 181
	sbci	r27, 59
	sbci	r22, 0
	sbci	r23, 0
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
	ldi	r22, 1
	brlo	.LBB1_6
; %bb.5:
	mov	r22, r1
.LBB1_6:
	andi	r22, 1
	andi	r23, 0
	movw	r30, r24
	ldd	r18, Z+20
	ldd	r19, Z+21
	ldd	r26, Z+22
	ldd	r27, Z+23
	sub	r18, r22
	sbc	r19, r23
	sbci	r26, 0
	sbci	r27, 0
	movw	r22, r20
	sbci	r22, 0
	sbci	r23, 0
	movw	r16, r20
	sbci	r16, 0
	sbci	r17, 0
	subi	r18, 72
	sbci	r19, 1
	sbci	r26, 204
	sbci	r27, 127
	sbci	r22, 0
	sbci	r23, 0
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
	ldi	r22, 1
	brlo	.LBB1_8
; %bb.7:
	mov	r22, r1
.LBB1_8:
	andi	r22, 1
	andi	r23, 0
	movw	r30, r24
	ldd	r18, Z+28
	ldd	r19, Z+29
	ldd	r26, Z+30
	ldd	r27, Z+31
	sub	r18, r22
	sbc	r19, r23
	sbci	r26, 0
	sbci	r27, 0
	movw	r22, r20
	sbci	r22, 0
	sbci	r23, 0
	movw	r16, r20
	sbci	r16, 0
	sbci	r17, 0
	subi	r18, 131
	sbci	r19, 135
	sbci	r26, 134
	sbci	r27, 81
	sbci	r22, 0
	sbci	r23, 0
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
	ldi	r22, 1
	brlo	.LBB1_10
; %bb.9:
	mov	r22, r1
.LBB1_10:
	andi	r22, 1
	andi	r23, 0
	movw	r30, r24
	ldd	r18, Z+36
	ldd	r19, Z+37
	ldd	r26, Z+38
	ldd	r27, Z+39
	sub	r18, r22
	sbc	r19, r23
	sbci	r26, 0
	sbci	r27, 0
	movw	r22, r20
	sbci	r22, 0
	sbci	r23, 0
	movw	r16, r20
	sbci	r16, 0
	sbci	r17, 0
	subi	r18, 255
	sbci	r19, 255
	sbci	r26, 255
	sbci	r27, 255
	sbci	r22, 0
	sbci	r23, 0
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
	ldi	r22, 1
	brlo	.LBB1_12
; %bb.11:
	mov	r22, r1
.LBB1_12:
	andi	r22, 1
	andi	r23, 0
	movw	r30, r24
	ldd	r18, Z+44
	ldd	r19, Z+45
	ldd	r26, Z+46
	ldd	r27, Z+47
	sub	r18, r22
	sbc	r19, r23
	sbci	r26, 0
	sbci	r27, 0
	movw	r22, r20
	sbci	r22, 0
	sbci	r23, 0
	movw	r16, r20
	sbci	r16, 0
	sbci	r17, 0
	subi	r18, 255
	sbci	r19, 255
	sbci	r26, 255
	sbci	r27, 255
	sbci	r22, 0
	sbci	r23, 0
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
	ldi	r22, 1
	brlo	.LBB1_14
; %bb.13:
	mov	r22, r1
.LBB1_14:
	andi	r22, 1
	andi	r23, 0
	movw	r30, r24
	ldd	r18, Z+52
	ldd	r19, Z+53
	ldd	r26, Z+54
	ldd	r27, Z+55
	sub	r18, r22
	sbc	r19, r23
	sbci	r26, 0
	sbci	r27, 0
	movw	r22, r20
	sbci	r22, 0
	sbci	r23, 0
	movw	r16, r20
	sbci	r16, 0
	sbci	r17, 0
	subi	r18, 255
	sbci	r19, 255
	sbci	r26, 255
	sbci	r27, 255
	sbci	r22, 0
	sbci	r23, 0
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
	ldi	r22, 1
	brlo	.LBB1_16
; %bb.15:
	mov	r22, r1
.LBB1_16:
	andi	r22, 1
	andi	r23, 0
	movw	r30, r24
	ldd	r18, Z+60
	ldd	r19, Z+61
	ldd	r26, Z+62
	ldd	r27, Z+63
	sub	r18, r22
	sbc	r19, r23
	sbci	r26, 0
	sbci	r27, 0
	movw	r22, r20
	sbci	r22, 0
	sbci	r23, 0
	movw	r30, r20
	sbci	r30, 0
	sbci	r31, 0
	subi	r18, 255
	sbci	r19, 255
	sbci	r26, 255
	sbci	r27, 255
	sbci	r22, 0
	sbci	r23, 0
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
	ldi	r22, 1
	brlo	.LBB1_18
; %bb.17:
	mov	r22, r1
.LBB1_18:
	andi	r22, 1
	andi	r23, 0
	movw	r30, r24
	ldd	r24, Z+4
	ldd	r25, Z+5
	ldd	r18, Z+6
	ldd	r19, Z+7
	sub	r24, r22
	sbc	r25, r23
	sbci	r18, 0
	sbci	r19, 0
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
	subi	r28, 100
	sbci	r29, 0
	in	r0, 63
	cli
	out	62, r29
	out	63, r0
	out	61, r28
	std	Y+24, r21                       ; 2-byte Folded Spill
	std	Y+23, r20                       ; 2-byte Folded Spill
	std	Y+20, r23                       ; 2-byte Folded Spill
	std	Y+19, r22                       ; 2-byte Folded Spill
	std	Y+22, r25                       ; 2-byte Folded Spill
	std	Y+21, r24                       ; 2-byte Folded Spill
	ldi	r24, 0
	ldi	r25, 0
	movw	r22, r28
	subi	r22, 231
	sbci	r23, 255
	movw	r20, r24
	movw	r12, r24
	movw	r10, r24
	movw	r16, r24
	movw	r26, r20
.LBB2_1:                                ; =>This Inner Loop Header: Depth=1
	movw	r18, r20
	lsl	r18
	rol	r19
	lsl	r18
	rol	r19
	lsl	r18
	rol	r19
	ldd	r30, Y+19                       ; 2-byte Folded Reload
	ldd	r31, Y+20                       ; 2-byte Folded Reload
	add	r30, r18
	adc	r31, r19
	ld	r6, Z
	ldd	r7, Z+1
	ldd	r4, Z+2
	ldd	r5, Z+3
	movw	r14, r30
	add	r6, r12
	adc	r7, r13
	adc	r4, r10
	adc	r5, r11
	movw	r2, r16
	adc	r2, r24
	adc	r3, r25
	adc	r16, r24
	adc	r17, r25
	ldd	r30, Y+23                       ; 2-byte Folded Reload
	ldd	r31, Y+24                       ; 2-byte Folded Reload
	add	r30, r18
	adc	r31, r19
	ld	r12, Z
	ldd	r13, Z+1
	ldd	r10, Z+2
	ldd	r11, Z+3
	add	r12, r6
	adc	r13, r7
	adc	r10, r4
	adc	r11, r5
	adc	r2, r24
	adc	r3, r25
	adc	r16, r24
	adc	r17, r25
	ldd	r6, Z+6
	ldd	r7, Z+7
	ldd	r4, Z+4
	ldd	r5, Z+5
	movw	r30, r14
	ldd	r8, Z+6
	ldd	r9, Z+7
	ldd	r14, Z+4
	ldd	r15, Z+5
	add	r18, r22
	adc	r19, r23
	movw	r30, r18
	std	Z+1, r13
	st	Z, r12
	ori	r30, 2
	std	Z+1, r11
	st	Z, r10
	add	r14, r4
	adc	r15, r5
	adc	r8, r6
	adc	r9, r7
	movw	r12, r24
	rol	r12
	rol	r13
	movw	r10, r24
	rol	r10
	rol	r11
	add	r14, r2
	adc	r15, r3
	adc	r8, r16
	adc	r9, r17
	adc	r12, r24
	adc	r13, r25
	adc	r10, r24
	adc	r11, r25
	movw	r30, r18
	ori	r30, 4
	std	Z+1, r15
	st	Z, r14
	ori	r18, 6
	movw	r30, r18
	std	Z+1, r9
	st	Z, r8
	adiw	r26, 1
	cpi	r20, 8
	cpc	r21, r1
	movw	r20, r26
	movw	r16, r24
	brsh	.LBB2_2
	rjmp	.LBB2_1
.LBB2_2:
	std	Y+24, r23                       ; 2-byte Folded Spill
	std	Y+23, r22                       ; 2-byte Folded Spill
	ldd	r18, Y+25
	ldd	r19, Y+26
	ldi	r20, 100
	ldi	r22, 56
	ldi	r23, 145
	ldd	r30, Y+27
	ldd	r31, Y+28
	cpi	r18, 9
	cpc	r19, r20
	cpc	r30, r22
	cpc	r31, r23
	cpc	r24, r24
	cpc	r25, r25
	cpc	r24, r24
	cpc	r25, r25
	ldi	r18, 1
	movw	r2, r24
	brlo	.LBB2_4
; %bb.3:
	mov	r18, r1
.LBB2_4:
	andi	r18, 1
	andi	r19, 0
	ldd	r22, Y+29
	ldd	r23, Y+30
	ldd	r30, Y+31
	ldd	r31, Y+32
	sub	r22, r18
	sbc	r23, r19
	sbci	r30, 0
	sbci	r31, 0
	movw	r18, r2
	sbci	r18, 0
	sbci	r19, 0
	movw	r26, r2
	sbci	r26, 0
	sbci	r27, 0
	subi	r22, 30
	sbci	r23, 183
	sbci	r30, 111
	sbci	r31, 187
	sbci	r18, 0
	sbci	r19, 0
	sbci	r26, 0
	sbci	r27, 0
	lsl	r27
	mov	r18, r1
	rol	r18
	mov	r19, r1
	mov	r22, r1
	mov	r23, r1
	ori	r18, 174
	ori	r19, 71
	ori	r22, 156
	ori	r23, 137
	ldd	r30, Y+33
	ldd	r31, Y+34
	ldd	r26, Y+35
	ldd	r27, Y+36
	cp	r30, r18
	cpc	r31, r19
	cpc	r26, r22
	cpc	r27, r23
	cpc	r2, r2
	cpc	r3, r3
	cpc	r2, r2
	cpc	r3, r3
	ldi	r18, 1
	ldd	r20, Y+23                       ; 2-byte Folded Reload
	ldd	r21, Y+24                       ; 2-byte Folded Reload
	brlo	.LBB2_6
; %bb.5:
	mov	r18, r1
.LBB2_6:
	andi	r18, 1
	andi	r19, 0
	ldd	r22, Y+37
	ldd	r23, Y+38
	ldd	r30, Y+39
	ldd	r31, Y+40
	sub	r22, r18
	sbc	r23, r19
	sbci	r30, 0
	sbci	r31, 0
	movw	r18, r2
	sbci	r18, 0
	sbci	r19, 0
	movw	r26, r2
	sbci	r26, 0
	sbci	r27, 0
	subi	r22, 184
	sbci	r23, 201
	sbci	r30, 181
	sbci	r31, 59
	sbci	r18, 0
	sbci	r19, 0
	sbci	r26, 0
	sbci	r27, 0
	lsl	r27
	mov	r18, r1
	rol	r18
	mov	r19, r1
	mov	r22, r1
	mov	r23, r1
	ori	r18, 208
	ori	r19, 165
	ori	r22, 9
	ori	r23, 247
	ldd	r30, Y+41
	ldd	r31, Y+42
	ldd	r26, Y+43
	ldd	r27, Y+44
	cp	r30, r18
	cpc	r31, r19
	cpc	r26, r22
	cpc	r27, r23
	cpc	r2, r2
	cpc	r3, r3
	cpc	r2, r2
	cpc	r3, r3
	ldi	r18, 1
	brlo	.LBB2_8
; %bb.7:
	mov	r18, r1
.LBB2_8:
	andi	r18, 1
	andi	r19, 0
	ldd	r22, Y+45
	ldd	r23, Y+46
	ldd	r30, Y+47
	ldd	r31, Y+48
	sub	r22, r18
	sbc	r23, r19
	sbci	r30, 0
	sbci	r31, 0
	movw	r18, r2
	sbci	r18, 0
	sbci	r19, 0
	movw	r26, r2
	sbci	r26, 0
	sbci	r27, 0
	subi	r22, 72
	sbci	r23, 1
	sbci	r30, 204
	sbci	r31, 127
	sbci	r18, 0
	sbci	r19, 0
	sbci	r26, 0
	sbci	r27, 0
	lsl	r27
	mov	r18, r1
	rol	r18
	mov	r19, r1
	mov	r22, r1
	mov	r23, r1
	subi	r18, 149
	sbci	r19, 105
	sbci	r22, 208
	sbci	r23, 64
	movw	r30, r2
	sbci	r30, 255
	sbci	r31, 255
	movw	r26, r2
	sbci	r26, 255
	sbci	r27, 255
	ldd	r16, Y+49
	ldd	r17, Y+50
	ldd	r14, Y+51
	ldd	r15, Y+52
	cp	r16, r18
	cpc	r17, r19
	cpc	r14, r22
	cpc	r15, r23
	cpc	r2, r30
	cpc	r3, r31
	cpc	r2, r26
	cpc	r3, r27
	ldi	r18, 1
	brlo	.LBB2_10
; %bb.9:
	mov	r18, r1
.LBB2_10:
	andi	r18, 1
	andi	r19, 0
	ldd	r22, Y+53
	ldd	r23, Y+54
	ldd	r30, Y+55
	ldd	r31, Y+56
	sub	r22, r18
	sbc	r23, r19
	sbci	r30, 0
	sbci	r31, 0
	movw	r18, r2
	sbci	r18, 0
	sbci	r19, 0
	movw	r26, r2
	sbci	r26, 0
	sbci	r27, 0
	subi	r22, 131
	sbci	r23, 135
	sbci	r30, 134
	sbci	r31, 81
	sbci	r18, 0
	sbci	r19, 0
	sbci	r26, 0
	sbci	r27, 0
	lsl	r27
	mov	r18, r1
	rol	r18
	mov	r19, r1
	ori	r18, 250
	ori	r19, 255
	ldd	r22, Y+57
	ldd	r23, Y+58
	ldi	r30, 255
	ldi	r31, 255
	ldd	r26, Y+59
	ldd	r27, Y+60
	cp	r22, r18
	cpc	r23, r19
	cpc	r26, r30
	cpc	r27, r31
	cpc	r2, r2
	cpc	r3, r3
	cpc	r2, r2
	cpc	r3, r3
	ldi	r18, 1
	brlo	.LBB2_12
; %bb.11:
	mov	r18, r1
.LBB2_12:
	andi	r18, 1
	andi	r19, 0
	ldd	r22, Y+61
	ldd	r23, Y+62
	in	r0, 63
	adiw	r28, 1
	ldd	r30, Y+62
	ldd	r31, Y+63
	sbiw	r28, 1
	out	63, r0
	sub	r22, r18
	sbc	r23, r19
	sbci	r30, 0
	sbci	r31, 0
	movw	r18, r2
	sbci	r18, 0
	sbci	r19, 0
	movw	r26, r2
	sbci	r26, 0
	sbci	r27, 0
	subi	r22, 255
	sbci	r23, 255
	sbci	r30, 255
	sbci	r31, 255
	sbci	r18, 0
	sbci	r19, 0
	sbci	r26, 0
	sbci	r27, 0
	lsl	r27
	mov	r18, r1
	rol	r18
	mov	r19, r1
	mov	r22, r1
	mov	r23, r1
	subi	r18, 1
	sbci	r19, 0
	sbci	r22, 0
	sbci	r23, 0
	movw	r30, r2
	sbci	r30, 255
	sbci	r31, 255
	movw	r26, r2
	sbci	r26, 255
	sbci	r27, 255
	in	r0, 63
	adiw	r28, 3
	ldd	r16, Y+62
	ldd	r17, Y+63
	sbiw	r28, 3
	out	63, r0
	in	r0, 63
	adiw	r28, 5
	ldd	r14, Y+62
	ldd	r15, Y+63
	sbiw	r28, 5
	out	63, r0
	cp	r16, r18
	cpc	r17, r19
	cpc	r14, r22
	cpc	r15, r23
	cpc	r2, r30
	cpc	r3, r31
	cpc	r2, r26
	cpc	r3, r27
	ldi	r18, 1
	brlo	.LBB2_14
; %bb.13:
	mov	r18, r1
.LBB2_14:
	andi	r18, 1
	andi	r19, 0
	in	r0, 63
	adiw	r28, 7
	ldd	r22, Y+62
	ldd	r23, Y+63
	sbiw	r28, 7
	out	63, r0
	in	r0, 63
	adiw	r28, 9
	ldd	r30, Y+62
	ldd	r31, Y+63
	sbiw	r28, 9
	out	63, r0
	sub	r22, r18
	sbc	r23, r19
	sbci	r30, 0
	sbci	r31, 0
	movw	r18, r2
	sbci	r18, 0
	sbci	r19, 0
	movw	r26, r2
	sbci	r26, 0
	sbci	r27, 0
	subi	r22, 255
	sbci	r23, 255
	sbci	r30, 255
	sbci	r31, 255
	sbci	r18, 0
	sbci	r19, 0
	sbci	r26, 0
	sbci	r27, 0
	lsl	r27
	mov	r18, r1
	rol	r18
	mov	r19, r1
	mov	r22, r1
	mov	r23, r1
	subi	r18, 1
	sbci	r19, 0
	sbci	r22, 0
	sbci	r23, 0
	movw	r30, r2
	sbci	r30, 255
	sbci	r31, 255
	movw	r26, r2
	sbci	r26, 255
	sbci	r27, 255
	in	r0, 63
	adiw	r28, 11
	ldd	r16, Y+62
	ldd	r17, Y+63
	sbiw	r28, 11
	out	63, r0
	in	r0, 63
	adiw	r28, 13
	ldd	r14, Y+62
	ldd	r15, Y+63
	sbiw	r28, 13
	out	63, r0
	cp	r16, r18
	cpc	r17, r19
	cpc	r14, r22
	cpc	r15, r23
	cpc	r2, r30
	cpc	r3, r31
	cpc	r2, r26
	cpc	r3, r27
	ldi	r18, 1
	brlo	.LBB2_16
; %bb.15:
	mov	r18, r1
.LBB2_16:
	andi	r18, 1
	andi	r19, 0
	in	r0, 63
	adiw	r28, 15
	ldd	r22, Y+62
	ldd	r23, Y+63
	sbiw	r28, 15
	out	63, r0
	in	r0, 63
	adiw	r28, 17
	ldd	r30, Y+62
	ldd	r31, Y+63
	sbiw	r28, 17
	out	63, r0
	sub	r22, r18
	sbc	r23, r19
	sbci	r30, 0
	sbci	r31, 0
	movw	r18, r2
	sbci	r18, 0
	sbci	r19, 0
	movw	r26, r2
	sbci	r26, 0
	sbci	r27, 0
	subi	r22, 255
	sbci	r23, 255
	sbci	r30, 255
	sbci	r31, 255
	sbci	r18, 0
	sbci	r19, 0
	sbci	r26, 0
	sbci	r27, 0
	lsl	r27
	mov	r18, r1
	rol	r18
	mov	r19, r1
	mov	r22, r1
	mov	r23, r1
	subi	r18, 1
	sbci	r19, 0
	sbci	r22, 0
	sbci	r23, 0
	movw	r30, r2
	sbci	r30, 255
	sbci	r31, 255
	movw	r26, r2
	sbci	r26, 255
	sbci	r27, 255
	in	r0, 63
	adiw	r28, 19
	ldd	r16, Y+62
	ldd	r17, Y+63
	sbiw	r28, 19
	out	63, r0
	in	r0, 63
	adiw	r28, 21
	ldd	r14, Y+62
	ldd	r15, Y+63
	sbiw	r28, 21
	out	63, r0
	cp	r16, r18
	cpc	r17, r19
	cpc	r14, r22
	cpc	r15, r23
	cpc	r2, r30
	cpc	r3, r31
	cpc	r2, r26
	cpc	r3, r27
	ldi	r18, 1
	brlo	.LBB2_18
; %bb.17:
	mov	r18, r1
.LBB2_18:
	andi	r18, 1
	andi	r19, 0
	in	r0, 63
	adiw	r28, 23
	ldd	r22, Y+62
	ldd	r23, Y+63
	sbiw	r28, 23
	out	63, r0
	in	r0, 63
	adiw	r28, 25
	ldd	r30, Y+62
	ldd	r31, Y+63
	sbiw	r28, 25
	out	63, r0
	sub	r22, r18
	sbc	r23, r19
	sbci	r30, 0
	sbci	r31, 0
	movw	r18, r2
	sbci	r18, 0
	sbci	r19, 0
	movw	r26, r2
	sbci	r26, 0
	sbci	r27, 0
	subi	r22, 255
	sbci	r23, 255
	sbci	r30, 255
	sbci	r31, 255
	sbci	r18, 0
	sbci	r19, 0
	sbci	r26, 0
	sbci	r27, 0
	lsl	r27
	mov	r22, r1
	rol	r22
	mov	r23, r1
	mov	r24, r1
	mov	r25, r1
	subi	r22, 1
	sbci	r23, 254
	sbci	r24, 255
	sbci	r25, 255
	movw	r26, r2
	sbci	r26, 255
	sbci	r27, 255
	movw	r16, r2
	sbci	r16, 255
	sbci	r17, 255
	movw	r18, r20
	subi	r18, 192
	sbci	r19, 255
	movw	r30, r18
	ldd	r14, Z+2
	ldd	r15, Z+3
	in	r0, 63
	adiw	r28, 27
	ldd	r30, Y+62
	ldd	r31, Y+63
	sbiw	r28, 27
	out	63, r0
	cp	r30, r22
	cpc	r31, r23
	cpc	r14, r24
	cpc	r15, r25
	cpc	r2, r26
	cpc	r3, r27
	cpc	r2, r16
	cpc	r3, r17
	ldi	r22, 1
	brlo	.LBB2_20
; %bb.19:
	mov	r22, r1
.LBB2_20:
	andi	r22, 1
	andi	r23, 0
	movw	r30, r18
	ldd	r24, Z+4
	ldd	r25, Z+5
	ldd	r18, Z+6
	ldd	r19, Z+7
	sub	r24, r22
	sbc	r25, r23
	sbci	r18, 0
	sbci	r19, 0
	movw	r24, r2
	sbci	r24, 0
	sbci	r25, 0
	movw	r24, r2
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
	std	Y+4, r19                        ; 2-byte Folded Spill
	std	Y+3, r18                        ; 2-byte Folded Spill
	in	r0, 63
	adiw	r28, 37
	std	Y+63, r19
	std	Y+62, r18
	sbiw	r28, 37
	out	63, r0
	in	r0, 63
	adiw	r28, 37
	ldd	r18, Y+62
	ldd	r19, Y+63
	sbiw	r28, 37
	out	63, r0
	movw	r22, r18
	lsl	r23
	sbc	r23, r23
	mov	r22, r23
	mov	r24, r23
	lsl	r24
	sbc	r24, r24
	mov	r25, r24
	movw	r30, r2
	sub	r30, r18
	sbc	r31, r19
	std	Y+14, r31                       ; 2-byte Folded Spill
	std	Y+13, r30                       ; 2-byte Folded Spill
	movw	r30, r2
	sbc	r30, r22
	sbc	r31, r23
	std	Y+12, r31                       ; 2-byte Folded Spill
	std	Y+11, r30                       ; 2-byte Folded Spill
	movw	r30, r2
	sbc	r30, r24
	sbc	r31, r25
	std	Y+10, r31                       ; 2-byte Folded Spill
	std	Y+9, r30                        ; 2-byte Folded Spill
	movw	r30, r2
	sbc	r30, r24
	sbc	r31, r25
	std	Y+8, r31                        ; 2-byte Folded Spill
	std	Y+7, r30                        ; 2-byte Folded Spill
	subi	r18, 1
	sbci	r19, 0
	std	Y+20, r19                       ; 2-byte Folded Spill
	std	Y+19, r18                       ; 2-byte Folded Spill
	sbci	r22, 0
	sbci	r23, 0
	std	Y+18, r23                       ; 2-byte Folded Spill
	std	Y+17, r22                       ; 2-byte Folded Spill
	movw	r18, r24
	sbci	r18, 0
	sbci	r19, 0
	std	Y+6, r19                        ; 2-byte Folded Spill
	std	Y+5, r18                        ; 2-byte Folded Spill
	sbci	r24, 0
	sbci	r25, 0
	std	Y+16, r25                       ; 2-byte Folded Spill
	std	Y+15, r24                       ; 2-byte Folded Spill
	movw	r16, r2
	movw	r26, r2
	movw	r24, r16
.LBB2_21:                               ; =>This Inner Loop Header: Depth=1
	movw	r18, r16
	lsl	r18
	rol	r19
	lsl	r18
	rol	r19
	lsl	r18
	rol	r19
	movw	r22, r20
	add	r22, r18
	adc	r23, r19
	movw	r30, r22
	ld	r14, Z
	ldd	r15, Z+1
	ori	r30, 2
	ld	r10, Z
	ldd	r11, Z+1
	movw	r12, r26
	add	r12, r14
	adc	r13, r15
	movw	r6, r10
	adc	r6, r26
	adc	r7, r27
	movw	r20, r26
	adc	r20, r2
	adc	r21, r3
	adc	r26, r2
	adc	r27, r3
	movw	r4, r24
	movw	r30, r18
	subi	r30, lo8(-(p521_sc_n))
	sbci	r31, hi8(-(p521_sc_n))
	ld	r24, Z
	ldd	r25, Z+1
	movw	r30, r18
	subi	r30, lo8(-(p521_sc_n+2))
	sbci	r31, hi8(-(p521_sc_n+2))
	ld	r8, Z
	ldd	r9, Z+1
	sub	r12, r24
	sbc	r13, r25
	sbc	r6, r8
	sbc	r7, r9
	sbci	r20, 0
	sbci	r21, 0
	sbci	r26, 0
	sbci	r27, 0
	ldd	r24, Y+13                       ; 2-byte Folded Reload
	ldd	r25, Y+14                       ; 2-byte Folded Reload
	and	r12, r24
	and	r13, r25
	ldd	r24, Y+19                       ; 2-byte Folded Reload
	ldd	r25, Y+20                       ; 2-byte Folded Reload
	and	r14, r24
	and	r15, r25
	or	r14, r12
	or	r15, r13
	movw	r24, r22
	ori	r24, 6
	movw	r30, r24
	ld	r12, Z
	ldd	r13, Z+1
	ori	r22, 4
	movw	r30, r22
	ld	r8, Z
	ldd	r9, Z+1
	ldd	r24, Y+21                       ; 2-byte Folded Reload
	ldd	r25, Y+22                       ; 2-byte Folded Reload
	add	r24, r18
	adc	r25, r19
	movw	r30, r24
	std	Z+1, r15
	st	Z, r14
	ldd	r24, Y+11                       ; 2-byte Folded Reload
	ldd	r25, Y+12                       ; 2-byte Folded Reload
	and	r6, r24
	and	r7, r25
	ldd	r24, Y+17                       ; 2-byte Folded Reload
	ldd	r25, Y+18                       ; 2-byte Folded Reload
	and	r10, r24
	and	r11, r25
	or	r10, r6
	or	r11, r7
	std	Z+3, r11
	std	Z+2, r10
	movw	r14, r30
	movw	r24, r18
	subi	r24, lo8(-(p521_sc_n+4))
	sbci	r25, hi8(-(p521_sc_n+4))
	movw	r30, r24
	ld	r24, Z
	ldd	r25, Z+1
	subi	r18, lo8(-(p521_sc_n+6))
	sbci	r19, hi8(-(p521_sc_n+6))
	movw	r30, r18
	ld	r18, Z
	ldd	r19, Z+1
	movw	r20, r8
	sub	r20, r24
	sbc	r21, r25
	movw	r24, r12
	sbc	r24, r18
	sbc	r25, r19
	movw	r22, r2
	sbci	r22, 0
	sbci	r23, 0
	movw	r18, r2
	sbci	r18, 0
	sbci	r19, 0
	lsl	r27
	sbc	r30, r30
	mov	r31, r30
	add	r20, r30
	adc	r21, r31
	adc	r24, r30
	adc	r25, r31
	adc	r22, r30
	adc	r23, r31
	adc	r18, r30
	adc	r19, r31
	ldd	r22, Y+9                        ; 2-byte Folded Reload
	ldd	r23, Y+10                       ; 2-byte Folded Reload
	and	r20, r22
	and	r21, r23
	ldd	r22, Y+5                        ; 2-byte Folded Reload
	ldd	r23, Y+6                        ; 2-byte Folded Reload
	and	r8, r22
	and	r9, r23
	or	r8, r20
	or	r9, r21
	ldd	r20, Y+23                       ; 2-byte Folded Reload
	ldd	r21, Y+24                       ; 2-byte Folded Reload
	movw	r30, r14
	std	Z+5, r9
	std	Z+4, r8
	ldd	r22, Y+7                        ; 2-byte Folded Reload
	ldd	r23, Y+8                        ; 2-byte Folded Reload
	and	r24, r22
	and	r25, r23
	ldd	r22, Y+15                       ; 2-byte Folded Reload
	ldd	r23, Y+16                       ; 2-byte Folded Reload
	and	r12, r22
	and	r13, r23
	or	r12, r24
	or	r13, r25
	movw	r24, r4
	std	Z+7, r13
	std	Z+6, r12
	lsl	r19
	sbc	r26, r26
	mov	r27, r26
	adiw	r24, 1
	cpi	r16, 8
	cpc	r17, r1
	movw	r16, r24
	brsh	.LBB2_22
	rjmp	.LBB2_21
.LBB2_22:
	movw	r16, r28
	subi	r16, 231
	sbci	r17, 255
	ldi	r22, 0
	ldi	r23, 0
	ldi	r20, 72
	ldi	r21, 0
	movw	r24, r16
	call	memset
	;APP
	;NO_APP
	ldd	r24, Y+3                        ; 2-byte Folded Reload
	ldd	r25, Y+4                        ; 2-byte Folded Reload
	subi	r28, 156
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
	; Declaring this symbol tells the CRT that it should
	;copy all variables from program memory to RAM on startup
	.globl	__do_copy_data
	.type	p521_sc_n,@object               ; @p521_sc_n
	.section	.rodata,"a",@progbits
	.p2align	3, 0x0
p521_sc_n:
	.quad	-4940528924288850935            ; 0xbb6fb71e91386409
	.quad	4302566813442262958             ; 0x3bb5c9b8899c47ae
	.quad	9208736750959699408             ; 0x7fcc0148f709a5d0
	.quad	5874531763869423211             ; 0x51868783bf2f966b
	.quad	-6                              ; 0xfffffffffffffffa
	.quad	-1                              ; 0xffffffffffffffff
	.quad	-1                              ; 0xffffffffffffffff
	.quad	-1                              ; 0xffffffffffffffff
	.quad	511                             ; 0x1ff
	.size	p521_sc_n, 72

	.addrsig
