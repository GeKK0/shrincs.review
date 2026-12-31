p521_sc_gte_n:                          ; @p521_sc_gte_n
	; src/scalar_impl.h:73:0
; %bb.0:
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
	; src/scalar_impl.h:76:5
	movw	r18, r24
	subi	r18, 184
	sbci	r19, 255
	movw	r6, r18
	ldi	r22, 0
	ldi	r23, 0
	ldi	r30, lo8(p521_sc_n)
	ldi	r31, hi8(p521_sc_n)
	mov	r19, r1
	movw	r12, r22
	movw	r26, r22
	movw	r16, r22
	movw	r14, r22
.LBB184_1:                              ; =>This Inner Loop Header: Depth=1
	; src/scalar_impl.h:0:5
	movw	r20, r30
	; src/scalar_impl.h:78:46
	ld	r10, Z
	ldd	r11, Z+1
	ldd	r8, Z+2
	ldd	r9, Z+3
	; src/scalar_impl.h:78:9 ]
	add	r10, r12
	adc	r11, r13
	adc	r8, r26
	adc	r9, r27
	adc	r16, r22
	adc	r17, r23
	adc	r14, r22
	adc	r15, r23
	; src/scalar_impl.h:78:40
	movw	r30, r24
	ld	r26, Z
	ldd	r27, Z+1
	ldd	r12, Z+2
	ldd	r13, Z+3
	ldi	r18, 1
	; src/scalar_impl.h:78:9 ]
	cp	r26, r10
	cpc	r27, r11
	cpc	r12, r8
	cpc	r13, r9
	cpc	r22, r16
	cpc	r23, r17
	cpc	r22, r14
	cpc	r23, r15
	brlo	.LBB184_3
; %bb.2:                                ;   in Loop: Header=BB184_1 Depth=1
	; src/scalar_impl.h:0:47
	mov	r18, r1
.LBB184_3:                              ;   in Loop: Header=BB184_1 Depth=1
	; src/scalar_impl.h:78:9 ]
	mov	r26, r18
	clr	r27
	andi	r26, 1
	andi	r27, 0
	movw	r10, r20
	; src/scalar_impl.h:78:46
	movw	r30, r10
	ldd	r16, Z+4
	ldd	r17, Z+5
	movw	r20, r30
	; src/scalar_impl.h:78:40
	movw	r30, r24
	ldd	r14, Z+4
	ldd	r15, Z+5
	movw	r8, r30
	movw	r30, r20
	; src/scalar_impl.h:78:46
	ldd	r12, Z+6
	ldd	r13, Z+7
	movw	r30, r8
	; src/scalar_impl.h:78:40
	ldd	r20, Z+6
	ldd	r21, Z+7
	; src/scalar_impl.h:78:9 ]
	sub	r14, r16
	sbc	r15, r17
	sbc	r20, r12
	sbc	r21, r13
	movw	r30, r22
	sbci	r30, 0
	sbci	r31, 0
	movw	r16, r22
	sbci	r16, 0
	sbci	r17, 0
	; src/scalar_impl.h:78:9 ]
	sub	r14, r26
	sbc	r15, r27
	sbci	r20, 0
	sbci	r21, 0
	sbci	r30, 0
	sbci	r31, 0
	; src/scalar_impl.h:0:41
	movw	r30, r10
	; src/scalar_impl.h:78:9 ]
	sbci	r16, 0
	sbci	r17, 0
	; src/scalar_impl.h:78:9 ]
	lsl	r17
	mov	r18, r19
	rol	r18
	mov	r26, r19
	mov	r27, r19
	; src/scalar_impl.h:76:19
	adiw	r30, 8
	adiw	r24, 8
	movw	r20, r6
	; src/scalar_impl.h:76:5
	cp	r24, r20
	cpc	r25, r21
	movw	r12, r18
	; src/scalar_impl.h:0:5
	movw	r16, r22
	movw	r14, r22
	; src/scalar_impl.h:76:5
	breq	.LBB184_4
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
	ret
