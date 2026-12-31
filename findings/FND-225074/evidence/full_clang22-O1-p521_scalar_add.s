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
	subi	r28, 96
	sbci	r29, 0
	in	r0, 63
	cli
	out	62, r29
	out	63, r0
	out	61, r28
	movw	r2, r20
	movw	r26, r22
	std	Y+20, r25                       ; 2-byte Folded Spill
	std	Y+19, r24                       ; 2-byte Folded Spill
	movw	r24, r28
	adiw	r24, 23
	movw	r20, r24
	; src/scalar_impl.h:258:5
	subi	r24, 184
	sbci	r25, 255
	std	Y+22, r25                       ; 2-byte Folded Spill
	std	Y+21, r24                       ; 2-byte Folded Spill
	ldi	r18, 0
	ldi	r19, 0
	movw	r14, r18
	movw	r12, r18
	movw	r22, r18
	movw	r16, r18
.LBB85_1:                               ; =>This Inner Loop Header: Depth=1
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
	adc	r22, r18
	adc	r23, r19
	adc	r16, r18
	adc	r17, r19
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
	adc	r22, r18
	adc	r23, r19
	adc	r16, r18
	adc	r17, r19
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
	movw	r24, r20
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
	movw	r14, r18
	rol	r14
	rol	r15
	movw	r12, r18
	rol	r12
	rol	r13
	; src/scalar_impl.h:259:9 ]
	add	r4, r22
	adc	r5, r23
	adc	r6, r16
	adc	r7, r17
	adc	r14, r18
	adc	r15, r19
	adc	r12, r18
	adc	r13, r19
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
	movw	r20, r24
	ldd	r22, Y+21                       ; 2-byte Folded Reload
	; src/scalar_impl.h:0:19
	ldd	r23, Y+22                       ; 2-byte Folded Reload
	; src/scalar_impl.h:258:5
	cp	r24, r22
	cpc	r25, r23
	movw	r22, r18
	movw	r16, r18
	breq	.LBB85_2
	rjmp	.LBB85_1
.LBB85_2:
	; src/scalar_impl.h:0:5
	ldi	r26, lo8(p521_sc_n)
	ldi	r27, hi8(p521_sc_n)
	movw	r30, r28
	adiw	r30, 23
	mov	r21, r1
	ldi	r24, lo8(p521_sc_n+72)
	ldi	r25, hi8(p521_sc_n+72)
	movw	r12, r18
	movw	r4, r18
	movw	r16, r4
	movw	r14, r4
	rjmp	.LBB85_4
.LBB85_3:                               ;   in Loop: Header=BB85_4 Depth=1
	; src/scalar_impl.h:262:16 ] ]
	clr	r19
	andi	r18, 1
	andi	r19, 0
	; src/scalar_impl.h:262:16 ]
	movw	r30, r26
	ldd	r16, Z+4
	ldd	r17, Z+5
	movw	r22, r30
	movw	r10, r2
	; src/scalar_impl.h:262:16 ]
	movw	r30, r10
	ldd	r14, Z+4
	ldd	r15, Z+5
	movw	r8, r30
	movw	r30, r22
	; src/scalar_impl.h:262:16 ]
	ldd	r12, Z+6
	ldd	r13, Z+7
	movw	r30, r8
	; src/scalar_impl.h:262:16 ]
	ldd	r22, Z+6
	ldd	r23, Z+7
	; src/scalar_impl.h:262:16 ] ]
	sub	r14, r16
	sbc	r15, r17
	sbc	r22, r12
	sbc	r23, r13
	ldi	r30, 0
	ldi	r31, 0
	movw	r4, r30
	sbci	r30, 0
	sbci	r31, 0
	movw	r16, r4
	sbci	r16, 0
	sbci	r17, 0
	; src/scalar_impl.h:262:16 ] ]
	sub	r14, r18
	sbc	r15, r19
	sbci	r22, 0
	sbci	r23, 0
	sbci	r30, 0
	sbci	r31, 0
	; src/scalar_impl.h:0:41
	movw	r30, r10
	; src/scalar_impl.h:262:16 ] ]
	sbci	r16, 0
	sbci	r17, 0
	; src/scalar_impl.h:262:16 ] ]
	lsl	r17
	mov	r20, r21
	rol	r20
	mov	r18, r21
	mov	r19, r21
	; src/scalar_impl.h:262:16 ]
	adiw	r30, 8
	adiw	r26, 8
	movw	r22, r24
	; src/scalar_impl.h:262:16 ]
	cp	r26, r22
	cpc	r27, r23
	movw	r12, r20
	; src/scalar_impl.h:0:5
	movw	r16, r4
	movw	r14, r4
	; src/scalar_impl.h:262:16 ]
	brne	.LBB85_4
	rjmp	.LBB85_6
.LBB85_4:                               ; =>This Inner Loop Header: Depth=1
	; src/scalar_impl.h:0:5
	movw	r22, r30
	; src/scalar_impl.h:262:16 ]
	movw	r30, r26
	ld	r10, Z
	ldd	r11, Z+1
	ldd	r8, Z+2
	ldd	r9, Z+3
	; src/scalar_impl.h:262:16 ] ]
	add	r10, r12
	adc	r11, r13
	adc	r8, r18
	adc	r9, r19
	adc	r16, r4
	adc	r17, r5
	adc	r14, r4
	adc	r15, r5
	movw	r2, r22
	; src/scalar_impl.h:262:16 ]
	movw	r30, r22
	ld	r12, Z
	ldd	r13, Z+1
	ldd	r6, Z+2
	ldd	r7, Z+3
	ldi	r18, 1
	; src/scalar_impl.h:262:16 ] ]
	cp	r12, r10
	cpc	r13, r11
	cpc	r6, r8
	cpc	r7, r9
	cpc	r4, r16
	cpc	r5, r17
	cpc	r4, r14
	cpc	r5, r15
	brsh	.LBB85_5
	rjmp	.LBB85_3
.LBB85_5:                               ;   in Loop: Header=BB85_4 Depth=1
	; src/scalar_impl.h:0:47
	mov	r18, r1
	; src/scalar_impl.h:262:16 ] ]
	rjmp	.LBB85_3
.LBB85_6:
	; src/scalar_impl.h:0:47
	ldi	r18, 1
	ldi	r19, 0
	; src/scalar_impl.h:262:16 ]
	eor	r20, r18
	eor	r21, r19
	; src/scalar_impl.h:263:5 ]
	in	r0, 63
	adiw	r28, 33
	std	Y+63, r21
	std	Y+62, r20
	sbiw	r28, 33
	out	63, r0
	; src/scalar_impl.h:263:5 ]
	in	r0, 63
	adiw	r28, 33
	ldd	r20, Y+62
	ldd	r21, Y+63
	sbiw	r28, 33
	out	63, r0
	movw	r22, r20
	lsl	r23
	sbc	r23, r23
	mov	r22, r23
	mov	r18, r23
	lsl	r18
	sbc	r18, r18
	mov	r19, r18
	; src/scalar_impl.h:263:5 ]
	movw	r30, r4
	sub	r30, r20
	sbc	r31, r21
	; src/scalar_impl.h:0:21
	std	Y+12, r31                       ; 2-byte Folded Spill
	std	Y+11, r30                       ; 2-byte Folded Spill
	; src/scalar_impl.h:263:5 ]
	movw	r30, r4
	sbc	r30, r22
	sbc	r31, r23
	; src/scalar_impl.h:0:21
	std	Y+10, r31                       ; 2-byte Folded Spill
	std	Y+9, r30                        ; 2-byte Folded Spill
	; src/scalar_impl.h:263:5 ]
	movw	r30, r4
	sbc	r30, r18
	sbc	r31, r19
	; src/scalar_impl.h:0:21
	std	Y+8, r31                        ; 2-byte Folded Spill
	std	Y+7, r30                        ; 2-byte Folded Spill
	; src/scalar_impl.h:263:5 ]
	movw	r30, r4
	sbc	r30, r18
	sbc	r31, r19
	; src/scalar_impl.h:0:21
	std	Y+6, r31                        ; 2-byte Folded Spill
	std	Y+5, r30                        ; 2-byte Folded Spill
	subi	r20, 1
	sbci	r21, 0
	std	Y+18, r21                       ; 2-byte Folded Spill
	std	Y+17, r20                       ; 2-byte Folded Spill
	sbci	r22, 0
	sbci	r23, 0
	std	Y+16, r23                       ; 2-byte Folded Spill
	std	Y+15, r22                       ; 2-byte Folded Spill
	movw	r20, r18
	sbci	r20, 0
	sbci	r21, 0
	std	Y+4, r21                        ; 2-byte Folded Spill
	std	Y+3, r20                        ; 2-byte Folded Spill
	sbci	r18, 0
	sbci	r19, 0
	std	Y+14, r19                       ; 2-byte Folded Spill
	std	Y+13, r18                       ; 2-byte Folded Spill
	ldd	r26, Y+19                       ; 2-byte Folded Reload
	ldd	r27, Y+20                       ; 2-byte Folded Reload
	; src/scalar_impl.h:263:5 ]
	movw	r24, r26
	subi	r24, 184
	sbci	r25, 255
	std	Y+2, r25                        ; 2-byte Folded Spill
	std	Y+1, r24                        ; 2-byte Folded Spill
	ldi	r30, lo8(p521_sc_n)
	ldi	r31, hi8(p521_sc_n)
	movw	r24, r28
	adiw	r24, 23
	mov	r15, r1
	movw	r6, r4
	movw	r12, r4
	movw	r10, r4
	movw	r8, r4
	movw	r18, r4
.LBB85_7:                               ; =>This Inner Loop Header: Depth=1
	; src/scalar_impl.h:0:5
	std	Y+22, r31                       ; 2-byte Folded Spill
	std	Y+21, r30                       ; 2-byte Folded Spill
	std	Y+20, r31                       ; 2-byte Folded Spill
	std	Y+19, r30                       ; 2-byte Folded Spill
	; src/scalar_impl.h:263:5 ]
	ld	r4, Z
	ldd	r5, Z+1
	ldd	r2, Z+2
	ldd	r3, Z+3
	; src/scalar_impl.h:263:5 ] ]
	add	r4, r6
	adc	r5, r7
	adc	r2, r12
	adc	r3, r13
	adc	r10, r18
	adc	r11, r19
	adc	r8, r18
	adc	r9, r19
	movw	r16, r26
	; src/scalar_impl.h:263:5 ]
	movw	r30, r24
	ld	r6, Z
	ldd	r7, Z+1
	ldd	r22, Z+2
	ldd	r23, Z+3
	; src/scalar_impl.h:263:5 ] ]
	movw	r12, r6
	sub	r12, r4
	sbc	r13, r5
	movw	r4, r22
	sbc	r4, r2
	sbc	r5, r3
	ldi	r18, 0
	ldi	r19, 0
	sbc	r18, r10
	sbc	r19, r11
	ldi	r18, 0
	ldi	r19, 0
	sbc	r18, r8
	sbc	r19, r9
	; src/scalar_impl.h:0:61
	ldd	r20, Y+11                       ; 2-byte Folded Reload
	ldd	r21, Y+12                       ; 2-byte Folded Reload
	; src/scalar_impl.h:263:5 ]
	and	r12, r20
	and	r13, r21
	; src/scalar_impl.h:0:37
	ldd	r20, Y+17                       ; 2-byte Folded Reload
	ldd	r21, Y+18                       ; 2-byte Folded Reload
	; src/scalar_impl.h:263:5 ]
	and	r6, r20
	and	r7, r21
	; src/scalar_impl.h:263:5 ]
	or	r6, r12
	or	r7, r13
	; src/scalar_impl.h:263:5 ]
	ldd	r12, Z+6
	ldd	r13, Z+7
	ldd	r10, Z+4
	ldd	r11, Z+5
	; src/scalar_impl.h:263:5 ]
	movw	r30, r16
	std	Z+1, r7
	st	Z, r6
	ldd	r20, Y+9                        ; 2-byte Folded Reload
	ldd	r21, Y+10                       ; 2-byte Folded Reload
	; src/scalar_impl.h:263:5 ]
	and	r4, r20
	and	r5, r21
	ldd	r20, Y+15                       ; 2-byte Folded Reload
	ldd	r21, Y+16                       ; 2-byte Folded Reload
	; src/scalar_impl.h:263:5 ]
	and	r22, r20
	and	r23, r21
	; src/scalar_impl.h:263:5 ]
	or	r22, r4
	or	r23, r5
	; src/scalar_impl.h:263:5 ]
	std	Z+3, r23
	std	Z+2, r22
	movw	r26, r30
	; src/scalar_impl.h:263:5 ] ]
	lsl	r19
	sbc	r18, r18
	mov	r19, r18
	ldd	r30, Y+19                       ; 2-byte Folded Reload
	ldd	r31, Y+20                       ; 2-byte Folded Reload
	; src/scalar_impl.h:263:5 ]
	ldd	r22, Z+4
	ldd	r23, Z+5
	ldd	r20, Z+6
	ldd	r21, Z+7
	; src/scalar_impl.h:263:5 ] ]
	movw	r8, r10
	sub	r8, r22
	sbc	r9, r23
	movw	r22, r12
	sbc	r22, r20
	sbc	r23, r21
	ldi	r20, 0
	ldi	r21, 0
	sbci	r20, 0
	sbci	r21, 0
	ldi	r30, 0
	ldi	r31, 0
	movw	r6, r24
	movw	r24, r30
	sbci	r24, 0
	sbci	r25, 0
	; src/scalar_impl.h:263:5 ] ]
	add	r8, r18
	adc	r9, r19
	adc	r22, r18
	adc	r23, r19
	adc	r20, r18
	adc	r21, r19
	adc	r24, r18
	adc	r25, r19
	; src/scalar_impl.h:0:41
	ldi	r18, 0
	ldi	r19, 0
	ldd	r20, Y+7                        ; 2-byte Folded Reload
	ldd	r21, Y+8                        ; 2-byte Folded Reload
	; src/scalar_impl.h:263:5 ]
	and	r8, r20
	and	r9, r21
	ldd	r20, Y+3                        ; 2-byte Folded Reload
	ldd	r21, Y+4                        ; 2-byte Folded Reload
	; src/scalar_impl.h:263:5 ]
	and	r10, r20
	and	r11, r21
	; src/scalar_impl.h:263:5 ]
	or	r10, r8
	or	r11, r9
	movw	r30, r26
	; src/scalar_impl.h:263:5 ]
	std	Z+5, r11
	std	Z+4, r10
	ldd	r20, Y+5                        ; 2-byte Folded Reload
	ldd	r21, Y+6                        ; 2-byte Folded Reload
	; src/scalar_impl.h:263:5 ]
	and	r22, r20
	and	r23, r21
	ldd	r20, Y+13                       ; 2-byte Folded Reload
	ldd	r21, Y+14                       ; 2-byte Folded Reload
	; src/scalar_impl.h:263:5 ]
	and	r12, r20
	and	r13, r21
	; src/scalar_impl.h:263:5 ]
	or	r12, r22
	or	r13, r23
	; src/scalar_impl.h:263:5 ]
	std	Z+7, r13
	std	Z+6, r12
	; src/scalar_impl.h:263:5 ] ]
	lsl	r25
	; src/scalar_impl.h:0:16
	movw	r24, r6
	ldd	r30, Y+21                       ; 2-byte Folded Reload
	ldd	r31, Y+22                       ; 2-byte Folded Reload
	movw	r26, r16
	; src/scalar_impl.h:263:5 ] ]
	mov	r14, r15
	rol	r14
	mov	r12, r15
	mov	r13, r15
	; src/scalar_impl.h:263:5 ]
	adiw	r24, 8
	adiw	r30, 8
	adiw	r26, 8
	ldd	r20, Y+1                        ; 2-byte Folded Reload
	ldd	r21, Y+2                        ; 2-byte Folded Reload
	; src/scalar_impl.h:263:5 ]
	cp	r26, r20
	cpc	r27, r21
	movw	r6, r14
	movw	r10, r18
	movw	r8, r18
	breq	.LBB85_8
	rjmp	.LBB85_7
.LBB85_8:
	; src/scalar_impl.h:0:5
	movw	r16, r28
	subi	r16, 233
	sbci	r17, 255
	ldi	r22, 0
	ldi	r23, 0
	ldi	r20, 72
	ldi	r21, 0
	; src/scalar_impl.h:264:5 ] ]
	movw	r24, r16
	call	memset
	; src/scalar_impl.h:264:5 ] ]
	;APP
	;NO_APP
	; src/scalar_impl.h:266:5
	subi	r28, 160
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
