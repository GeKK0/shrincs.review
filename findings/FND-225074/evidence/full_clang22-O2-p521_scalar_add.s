p521_scalar_add:                        ; @p521_scalar_add
	; src/scalar_impl.h:252:0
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
	subi	r28, 78
	sbci	r29, 0
	in	r0, 63
	cli
	out	62, r29
	out	63, r0
	out	61, r28
	movw	r2, r20
	movw	r26, r22
	std	Y+2, r25                        ; 2-byte Folded Spill
	std	Y+1, r24                        ; 2-byte Folded Spill
	movw	r24, r28
	adiw	r24, 7
	; src/scalar_impl.h:258:5
	movw	r18, r24
	subi	r18, 184
	sbci	r19, 255
	std	Y+6, r19                        ; 2-byte Folded Spill
	std	Y+5, r18                        ; 2-byte Folded Spill
	ldi	r16, 0
	ldi	r17, 0
	std	Y+4, r25                        ; 2-byte Folded Spill
	std	Y+3, r24                        ; 2-byte Folded Spill
	movw	r18, r24
	movw	r14, r16
	movw	r12, r16
	movw	r20, r16
	movw	r22, r16
.LBB84_1:                               ; =>This Inner Loop Header: Depth=1
	; src/scalar_impl.h:259:38
	movw	r6, r26
	movw	r30, r6
	ld	r10, Z
	ldd	r11, Z+1
	ldd	r8, Z+2
	ldd	r9, Z+3
	; src/scalar_impl.h:259:9 ]
	add	r10, r14
	adc	r11, r15
	adc	r8, r12
	adc	r9, r13
	adc	r20, r16
	adc	r21, r17
	adc	r22, r16
	adc	r23, r17
	; src/scalar_impl.h:259:47
	movw	r30, r2
	ld	r14, Z
	ldd	r15, Z+1
	ldd	r12, Z+2
	ldd	r13, Z+3
	; src/scalar_impl.h:259:9 ]
	add	r14, r10
	adc	r15, r11
	adc	r12, r8
	adc	r13, r9
	adc	r20, r16
	adc	r21, r17
	adc	r22, r16
	adc	r23, r17
	; src/scalar_impl.h:259:47
	ldd	r10, Z+6
	ldd	r11, Z+7
	ldd	r8, Z+4
	ldd	r9, Z+5
	movw	r30, r6
	; src/scalar_impl.h:259:38
	ldd	r6, Z+6
	ldd	r7, Z+7
	ldd	r4, Z+4
	ldd	r5, Z+5
	movw	r24, r18
	; src/scalar_impl.h:259:9 ]
	movw	r30, r24
	std	Z+1, r15
	st	Z, r14
	std	Z+3, r13
	std	Z+2, r12
	; src/scalar_impl.h:259:9 ]
	add	r4, r8
	adc	r5, r9
	adc	r6, r10
	adc	r7, r11
	movw	r14, r16
	rol	r14
	rol	r15
	movw	r12, r16
	rol	r12
	rol	r13
	; src/scalar_impl.h:259:9 ]
	add	r4, r20
	adc	r5, r21
	adc	r6, r22
	adc	r7, r23
	adc	r14, r16
	adc	r15, r17
	adc	r12, r16
	adc	r13, r17
	; src/scalar_impl.h:259:9 ]
	std	Z+5, r5
	std	Z+4, r4
	std	Z+7, r7
	std	Z+6, r6
	movw	r30, r2
	; src/scalar_impl.h:258:19
	adiw	r30, 8
	movw	r2, r30
	adiw	r26, 8
	adiw	r24, 8
	movw	r18, r24
	ldd	r20, Y+5                        ; 2-byte Folded Reload
	; src/scalar_impl.h:0:19
	ldd	r21, Y+6                        ; 2-byte Folded Reload
	; src/scalar_impl.h:258:5
	cp	r24, r20
	cpc	r25, r21
	movw	r20, r16
	movw	r22, r16
	breq	.LBB84_2
	rjmp	.LBB84_1
.LBB84_2:
	; src/scalar_impl.h:262:16 ]
	ldd	r20, Y+7
	ldd	r21, Y+8
	ldi	r19, 100
	ldi	r22, 56
	ldi	r23, 145
	ldd	r30, Y+9
	ldd	r31, Y+10
	; src/scalar_impl.h:262:16 ] ]
	cpi	r20, 9
	cpc	r21, r19
	cpc	r30, r22
	cpc	r31, r23
	cpc	r16, r16
	cpc	r17, r17
	cpc	r16, r16
	cpc	r17, r17
	ldi	r19, 1
	brlo	.LBB84_4
; %bb.3:
	; src/scalar_impl.h:0:47
	mov	r19, r1
.LBB84_4:
	; src/scalar_impl.h:262:16 ] ]
	mov	r20, r19
	clr	r21
	andi	r20, 1
	andi	r21, 0
	; src/scalar_impl.h:262:16 ]
	ldd	r22, Y+11
	ldd	r23, Y+12
	ldd	r30, Y+13
	ldd	r31, Y+14
	; src/scalar_impl.h:262:16 ] ]
	sub	r22, r20
	sbc	r23, r21
	sbci	r30, 0
	sbci	r31, 0
	movw	r20, r16
	sbci	r20, 0
	sbci	r21, 0
	movw	r26, r16
	sbci	r26, 0
	sbci	r27, 0
	; src/scalar_impl.h:262:16 ] ]
	subi	r22, 30
	sbci	r23, 183
	sbci	r30, 111
	sbci	r31, 187
	sbci	r20, 0
	sbci	r21, 0
	sbci	r26, 0
	sbci	r27, 0
	; src/scalar_impl.h:262:16 ] ]
	lsl	r27
	mov	r20, r1
	rol	r20
	mov	r21, r1
	mov	r22, r1
	mov	r23, r1
	; src/scalar_impl.h:262:16 ] ]
	ori	r20, 174
	ori	r21, 71
	ori	r22, 156
	ori	r23, 137
	; src/scalar_impl.h:262:16 ]
	ldd	r30, Y+15
	ldd	r31, Y+16
	ldd	r26, Y+17
	ldd	r27, Y+18
	; src/scalar_impl.h:262:16 ] ]
	cp	r30, r20
	cpc	r31, r21
	cpc	r26, r22
	cpc	r27, r23
	cpc	r16, r16
	cpc	r17, r17
	cpc	r16, r16
	cpc	r17, r17
	ldi	r19, 1
	brlo	.LBB84_6
; %bb.5:
	; src/scalar_impl.h:0:47
	mov	r19, r1
.LBB84_6:
	; src/scalar_impl.h:262:16 ] ]
	mov	r20, r19
	clr	r21
	andi	r20, 1
	andi	r21, 0
	; src/scalar_impl.h:262:16 ]
	ldd	r22, Y+19
	ldd	r23, Y+20
	ldd	r30, Y+21
	ldd	r31, Y+22
	; src/scalar_impl.h:262:16 ] ]
	sub	r22, r20
	sbc	r23, r21
	sbci	r30, 0
	sbci	r31, 0
	movw	r20, r16
	sbci	r20, 0
	sbci	r21, 0
	movw	r26, r16
	sbci	r26, 0
	sbci	r27, 0
	; src/scalar_impl.h:262:16 ] ]
	subi	r22, 184
	sbci	r23, 201
	sbci	r30, 181
	sbci	r31, 59
	sbci	r20, 0
	sbci	r21, 0
	sbci	r26, 0
	sbci	r27, 0
	; src/scalar_impl.h:262:16 ] ]
	lsl	r27
	mov	r20, r1
	rol	r20
	mov	r21, r1
	mov	r22, r1
	mov	r23, r1
	; src/scalar_impl.h:262:16 ] ]
	ori	r20, 208
	ori	r21, 165
	ori	r22, 9
	ori	r23, 247
	; src/scalar_impl.h:262:16 ]
	ldd	r30, Y+23
	ldd	r31, Y+24
	ldd	r26, Y+25
	ldd	r27, Y+26
	; src/scalar_impl.h:262:16 ] ]
	cp	r30, r20
	cpc	r31, r21
	cpc	r26, r22
	cpc	r27, r23
	cpc	r16, r16
	cpc	r17, r17
	cpc	r16, r16
	cpc	r17, r17
	ldi	r19, 1
	brlo	.LBB84_8
; %bb.7:
	; src/scalar_impl.h:0:47
	mov	r19, r1
.LBB84_8:
	; src/scalar_impl.h:262:16 ] ]
	mov	r20, r19
	clr	r21
	andi	r20, 1
	andi	r21, 0
	; src/scalar_impl.h:262:16 ]
	ldd	r22, Y+27
	ldd	r23, Y+28
	ldd	r30, Y+29
	ldd	r31, Y+30
	; src/scalar_impl.h:262:16 ] ]
	sub	r22, r20
	sbc	r23, r21
	sbci	r30, 0
	sbci	r31, 0
	movw	r20, r16
	sbci	r20, 0
	sbci	r21, 0
	movw	r26, r16
	sbci	r26, 0
	sbci	r27, 0
	; src/scalar_impl.h:262:16 ] ]
	subi	r22, 72
	sbci	r23, 1
	sbci	r30, 204
	sbci	r31, 127
	sbci	r20, 0
	sbci	r21, 0
	sbci	r26, 0
	sbci	r27, 0
	; src/scalar_impl.h:262:16 ] ]
	lsl	r27
	mov	r20, r1
	rol	r20
	mov	r21, r1
	mov	r22, r1
	mov	r23, r1
	; src/scalar_impl.h:262:16 ] ]
	subi	r20, 149
	sbci	r21, 105
	sbci	r22, 208
	sbci	r23, 64
	movw	r30, r16
	sbci	r30, 255
	sbci	r31, 255
	movw	r26, r16
	sbci	r26, 255
	sbci	r27, 255
	; src/scalar_impl.h:262:16 ]
	ldd	r14, Y+31
	ldd	r15, Y+32
	ldd	r12, Y+33
	ldd	r13, Y+34
	; src/scalar_impl.h:262:16 ] ]
	cp	r14, r20
	cpc	r15, r21
	cpc	r12, r22
	cpc	r13, r23
	cpc	r16, r30
	cpc	r17, r31
	cpc	r16, r26
	cpc	r17, r27
	ldi	r19, 1
	brlo	.LBB84_10
; %bb.9:
	; src/scalar_impl.h:0:47
	mov	r19, r1
.LBB84_10:
	; src/scalar_impl.h:262:16 ] ]
	mov	r20, r19
	clr	r21
	andi	r20, 1
	andi	r21, 0
	; src/scalar_impl.h:262:16 ]
	ldd	r22, Y+35
	ldd	r23, Y+36
	ldd	r30, Y+37
	ldd	r31, Y+38
	; src/scalar_impl.h:262:16 ] ]
	sub	r22, r20
	sbc	r23, r21
	sbci	r30, 0
	sbci	r31, 0
	movw	r20, r16
	sbci	r20, 0
	sbci	r21, 0
	movw	r26, r16
	sbci	r26, 0
	sbci	r27, 0
	; src/scalar_impl.h:262:16 ] ]
	subi	r22, 131
	sbci	r23, 135
	sbci	r30, 134
	sbci	r31, 81
	sbci	r20, 0
	sbci	r21, 0
	sbci	r26, 0
	sbci	r27, 0
	; src/scalar_impl.h:262:16 ] ]
	lsl	r27
	mov	r20, r1
	rol	r20
	mov	r21, r1
	; src/scalar_impl.h:262:16 ] ]
	ori	r20, 250
	ori	r21, 255
	; src/scalar_impl.h:262:16 ]
	ldd	r22, Y+39
	ldd	r23, Y+40
	ldi	r30, 255
	; src/scalar_impl.h:0:40
	ldi	r31, 255
	; src/scalar_impl.h:262:16 ]
	ldd	r26, Y+41
	ldd	r27, Y+42
	; src/scalar_impl.h:262:16 ] ]
	cp	r22, r20
	cpc	r23, r21
	cpc	r26, r30
	cpc	r27, r31
	cpc	r16, r16
	cpc	r17, r17
	cpc	r16, r16
	cpc	r17, r17
	ldi	r19, 1
	brlo	.LBB84_12
; %bb.11:
	; src/scalar_impl.h:0:47
	mov	r19, r1
.LBB84_12:
	; src/scalar_impl.h:262:16 ] ]
	mov	r20, r19
	clr	r21
	andi	r20, 1
	andi	r21, 0
	; src/scalar_impl.h:262:16 ]
	ldd	r22, Y+43
	ldd	r23, Y+44
	ldd	r30, Y+45
	ldd	r31, Y+46
	; src/scalar_impl.h:262:16 ] ]
	sub	r22, r20
	sbc	r23, r21
	sbci	r30, 0
	sbci	r31, 0
	movw	r20, r16
	sbci	r20, 0
	sbci	r21, 0
	movw	r26, r16
	sbci	r26, 0
	sbci	r27, 0
	; src/scalar_impl.h:262:16 ] ]
	subi	r22, 255
	sbci	r23, 255
	sbci	r30, 255
	sbci	r31, 255
	sbci	r20, 0
	sbci	r21, 0
	sbci	r26, 0
	sbci	r27, 0
	; src/scalar_impl.h:262:16 ] ]
	lsl	r27
	mov	r20, r1
	rol	r20
	mov	r21, r1
	mov	r22, r1
	mov	r23, r1
	; src/scalar_impl.h:262:16 ] ]
	subi	r20, 1
	sbci	r21, 0
	sbci	r22, 0
	sbci	r23, 0
	movw	r30, r16
	sbci	r30, 255
	sbci	r31, 255
	movw	r26, r16
	sbci	r26, 255
	sbci	r27, 255
	; src/scalar_impl.h:262:16 ]
	ldd	r14, Y+47
	ldd	r15, Y+48
	ldd	r12, Y+49
	ldd	r13, Y+50
	; src/scalar_impl.h:262:16 ] ]
	cp	r14, r20
	cpc	r15, r21
	cpc	r12, r22
	cpc	r13, r23
	cpc	r16, r30
	cpc	r17, r31
	cpc	r16, r26
	cpc	r17, r27
	ldi	r19, 1
	brlo	.LBB84_14
; %bb.13:
	; src/scalar_impl.h:0:47
	mov	r19, r1
.LBB84_14:
	; src/scalar_impl.h:262:16 ] ]
	mov	r20, r19
	clr	r21
	andi	r20, 1
	andi	r21, 0
	; src/scalar_impl.h:262:16 ]
	ldd	r22, Y+51
	ldd	r23, Y+52
	ldd	r30, Y+53
	ldd	r31, Y+54
	; src/scalar_impl.h:262:16 ] ]
	sub	r22, r20
	sbc	r23, r21
	sbci	r30, 0
	sbci	r31, 0
	movw	r20, r16
	sbci	r20, 0
	sbci	r21, 0
	movw	r26, r16
	sbci	r26, 0
	sbci	r27, 0
	; src/scalar_impl.h:262:16 ] ]
	subi	r22, 255
	sbci	r23, 255
	sbci	r30, 255
	sbci	r31, 255
	sbci	r20, 0
	sbci	r21, 0
	sbci	r26, 0
	sbci	r27, 0
	; src/scalar_impl.h:262:16 ] ]
	lsl	r27
	mov	r20, r1
	rol	r20
	mov	r21, r1
	mov	r22, r1
	mov	r23, r1
	; src/scalar_impl.h:262:16 ] ]
	subi	r20, 1
	sbci	r21, 0
	sbci	r22, 0
	sbci	r23, 0
	movw	r30, r16
	sbci	r30, 255
	sbci	r31, 255
	movw	r26, r16
	sbci	r26, 255
	sbci	r27, 255
	; src/scalar_impl.h:262:16 ]
	ldd	r14, Y+55
	ldd	r15, Y+56
	ldd	r12, Y+57
	ldd	r13, Y+58
	; src/scalar_impl.h:262:16 ] ]
	cp	r14, r20
	cpc	r15, r21
	cpc	r12, r22
	cpc	r13, r23
	cpc	r16, r30
	cpc	r17, r31
	cpc	r16, r26
	cpc	r17, r27
	ldi	r19, 1
	brlo	.LBB84_16
; %bb.15:
	; src/scalar_impl.h:0:47
	mov	r19, r1
.LBB84_16:
	; src/scalar_impl.h:262:16 ] ]
	mov	r20, r19
	clr	r21
	andi	r20, 1
	andi	r21, 0
	; src/scalar_impl.h:262:16 ]
	ldd	r22, Y+59
	ldd	r23, Y+60
	ldd	r30, Y+61
	ldd	r31, Y+62
	; src/scalar_impl.h:262:16 ] ]
	sub	r22, r20
	sbc	r23, r21
	sbci	r30, 0
	sbci	r31, 0
	movw	r20, r16
	sbci	r20, 0
	sbci	r21, 0
	movw	r26, r16
	sbci	r26, 0
	sbci	r27, 0
	; src/scalar_impl.h:262:16 ] ]
	subi	r22, 255
	sbci	r23, 255
	sbci	r30, 255
	sbci	r31, 255
	sbci	r20, 0
	sbci	r21, 0
	sbci	r26, 0
	sbci	r27, 0
	; src/scalar_impl.h:262:16 ] ]
	lsl	r27
	mov	r20, r1
	rol	r20
	mov	r21, r1
	mov	r22, r1
	mov	r23, r1
	; src/scalar_impl.h:262:16 ] ]
	subi	r20, 1
	sbci	r21, 0
	sbci	r22, 0
	sbci	r23, 0
	movw	r30, r16
	sbci	r30, 255
	sbci	r31, 255
	movw	r26, r16
	sbci	r26, 255
	sbci	r27, 255
	; src/scalar_impl.h:262:16 ]
	in	r0, 63
	adiw	r28, 1
	ldd	r14, Y+62
	ldd	r15, Y+63
	sbiw	r28, 1
	out	63, r0
	in	r0, 63
	adiw	r28, 3
	ldd	r12, Y+62
	ldd	r13, Y+63
	sbiw	r28, 3
	out	63, r0
	; src/scalar_impl.h:262:16 ] ]
	cp	r14, r20
	cpc	r15, r21
	cpc	r12, r22
	cpc	r13, r23
	cpc	r16, r30
	cpc	r17, r31
	cpc	r16, r26
	cpc	r17, r27
	ldi	r19, 1
	brlo	.LBB84_18
; %bb.17:
	; src/scalar_impl.h:0:47
	mov	r19, r1
.LBB84_18:
	; src/scalar_impl.h:262:16 ] ]
	mov	r20, r19
	clr	r21
	andi	r20, 1
	andi	r21, 0
	; src/scalar_impl.h:262:16 ]
	in	r0, 63
	adiw	r28, 5
	ldd	r22, Y+62
	ldd	r23, Y+63
	sbiw	r28, 5
	out	63, r0
	in	r0, 63
	adiw	r28, 7
	ldd	r30, Y+62
	ldd	r31, Y+63
	sbiw	r28, 7
	out	63, r0
	; src/scalar_impl.h:262:16 ] ]
	sub	r22, r20
	sbc	r23, r21
	sbci	r30, 0
	sbci	r31, 0
	movw	r20, r16
	sbci	r20, 0
	sbci	r21, 0
	movw	r26, r16
	sbci	r26, 0
	sbci	r27, 0
	; src/scalar_impl.h:262:16 ] ]
	subi	r22, 255
	sbci	r23, 255
	sbci	r30, 255
	sbci	r31, 255
	sbci	r20, 0
	sbci	r21, 0
	sbci	r26, 0
	sbci	r27, 0
	; src/scalar_impl.h:262:16 ] ]
	lsl	r27
	mov	r22, r1
	rol	r22
	mov	r23, r1
	mov	r24, r1
	mov	r25, r1
	; src/scalar_impl.h:262:16 ] ]
	subi	r22, 1
	sbci	r23, 254
	sbci	r24, 255
	sbci	r25, 255
	movw	r26, r16
	sbci	r26, 255
	sbci	r27, 255
	movw	r18, r16
	sbci	r18, 255
	sbci	r19, 255
	; src/scalar_impl.h:0:61
	ldd	r20, Y+3                        ; 2-byte Folded Reload
	ldd	r21, Y+4                        ; 2-byte Folded Reload
	; src/scalar_impl.h:262:16 ]
	subi	r20, 192
	sbci	r21, 255
	movw	r30, r20
	ldd	r14, Z+2
	ldd	r15, Z+3
	in	r0, 63
	adiw	r28, 9
	ldd	r30, Y+62
	ldd	r31, Y+63
	sbiw	r28, 9
	out	63, r0
	; src/scalar_impl.h:262:16 ] ]
	cp	r30, r22
	cpc	r31, r23
	cpc	r14, r24
	cpc	r15, r25
	cpc	r16, r26
	cpc	r17, r27
	cpc	r16, r18
	cpc	r17, r19
	ldi	r24, 1
	brlo	.LBB84_20
; %bb.19:
	; src/scalar_impl.h:0:47
	mov	r24, r1
.LBB84_20:
	; src/scalar_impl.h:262:16 ] ]
	clr	r25
	andi	r24, 1
	andi	r25, 0
	; src/scalar_impl.h:262:16 ]
	movw	r30, r20
	ldd	r18, Z+4
	ldd	r19, Z+5
	ldd	r20, Z+6
	ldd	r21, Z+7
	; src/scalar_impl.h:262:16 ] ]
	sub	r18, r24
	sbc	r19, r25
	sbci	r20, 0
	sbci	r21, 0
	movw	r24, r16
	sbci	r24, 0
	sbci	r25, 0
	movw	r24, r16
	sbci	r24, 0
	sbci	r25, 0
	; src/scalar_impl.h:262:16 ] ]
	lsl	r25
	mov	r24, r1
	rol	r24
	mov	r25, r1
	; src/scalar_impl.h:0:16
	ldi	r20, 1
	ldi	r21, 0
	; src/scalar_impl.h:262:16 ]
	eor	r20, r24
	eor	r21, r25
	; src/scalar_impl.h:0:12
	ldd	r24, Y+1                        ; 2-byte Folded Reload
	ldd	r25, Y+2                        ; 2-byte Folded Reload
	ldd	r14, Y+3                        ; 2-byte Folded Reload
	ldd	r15, Y+4                        ; 2-byte Folded Reload
	; src/scalar_impl.h:263:5
	movw	r22, r14
	call	p521_sc_csub_n
	; src/scalar_impl.h:0:5
	ldi	r20, 72
	ldi	r21, 0
	; src/scalar_impl.h:264:5 ] ]
	movw	r24, r14
	movw	r22, r16
	call	memset
	; src/scalar_impl.h:264:5 ] ]
	;APP
	;NO_APP
	; src/scalar_impl.h:266:5
	subi	r28, 178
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
