p521_sc_gte_n:                          ; @p521_sc_gte_n
	; src/scalar_impl.h:73:0
; %bb.0:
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
	movw	r14, r24
	ldi	r24, 0
	ldi	r25, 0
	movw	r20, r24
	movw	r18, r24
	movw	r26, r24
	movw	r16, r24
.LBB184_1:                              ; =>This Inner Loop Header: Depth=1
	; src/scalar_impl.h:78:40
	movw	r22, r20
	lsl	r22
	rol	r23
	lsl	r22
	rol	r23
	lsl	r22
	rol	r23
	; src/scalar_impl.h:78:46
	movw	r30, r22
	subi	r30, lo8(-(p521_sc_n))
	sbci	r31, hi8(-(p521_sc_n))
	ld	r12, Z
	ldd	r13, Z+1
	movw	r30, r22
	subi	r30, lo8(-(p521_sc_n+2))
	sbci	r31, hi8(-(p521_sc_n+2))
	ld	r10, Z
	ldd	r11, Z+1
	; src/scalar_impl.h:65:61
	add	r12, r18
	adc	r13, r19
	adc	r10, r26
	adc	r11, r27
	movw	r8, r16
	adc	r8, r24
	adc	r9, r25
	adc	r16, r24
	adc	r17, r25
	; src/scalar_impl.h:78:40
	movw	r26, r14
	add	r26, r22
	adc	r27, r23
	movw	r30, r26
	ld	r6, Z
	ldd	r7, Z+1
	ldd	r4, Z+2
	ldd	r5, Z+3
	ldi	r18, 1
	; src/scalar_impl.h:66:47
	cp	r6, r12
	cpc	r7, r13
	cpc	r4, r10
	cpc	r5, r11
	cpc	r24, r8
	cpc	r25, r9
	cpc	r24, r16
	cpc	r25, r17
	brlo	.LBB184_3
; %bb.2:                                ;   in Loop: Header=BB184_1 Depth=1
	; src/scalar_impl.h:0:47
	mov	r18, r1
.LBB184_3:                              ;   in Loop: Header=BB184_1 Depth=1
	; src/scalar_impl.h:66:41
	andi	r18, 1
	andi	r19, 0
	; src/scalar_impl.h:78:40
	movw	r30, r26
	ldd	r16, Z+4
	ldd	r17, Z+5
	ldd	r26, Z+6
	ldd	r27, Z+7
	; src/scalar_impl.h:78:46
	movw	r30, r22
	subi	r30, lo8(-(p521_sc_n+4))
	sbci	r31, hi8(-(p521_sc_n+4))
	ld	r12, Z
	ldd	r13, Z+1
	subi	r22, lo8(-(p521_sc_n+6))
	sbci	r23, hi8(-(p521_sc_n+6))
	movw	r30, r22
	ld	r22, Z
	ldd	r23, Z+1
	; src/scalar_impl.h:66:29
	sub	r16, r12
	sbc	r17, r13
	sbc	r26, r22
	sbc	r27, r23
	movw	r22, r24
	sbci	r22, 0
	sbci	r23, 0
	movw	r30, r24
	sbci	r30, 0
	sbci	r31, 0
	; src/scalar_impl.h:66:41
	sub	r16, r18
	sbc	r17, r19
	sbci	r26, 0
	sbci	r27, 0
	sbci	r22, 0
	sbci	r23, 0
	sbci	r30, 0
	sbci	r31, 0
	; src/scalar_impl.h:68:16
	lsl	r31
	mov	r18, r1
	rol	r18
	mov	r19, r1
	mov	r26, r1
	mov	r27, r1
	; src/scalar_impl.h:76:25
	movw	r30, r20
	adiw	r30, 1
	; src/scalar_impl.h:76:5
	cpi	r20, 8
	cpc	r21, r1
	movw	r20, r30
	; src/scalar_impl.h:0:5
	movw	r16, r24
	; src/scalar_impl.h:76:5
	brsh	.LBB184_4
	rjmp	.LBB184_1
.LBB184_4:
	; src/scalar_impl.h:0:5
	ldi	r24, 1
	ldi	r25, 0
	; src/scalar_impl.h:80:12
	eor	r18, r24
	eor	r19, r25
	; src/scalar_impl.h:80:5
	movw	r24, r18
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
	ret
