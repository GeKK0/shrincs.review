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
	subi	r28, 100
	sbci	r29, 0
	in	r0, 63
	cli
	out	62, r29
	out	63, r0
	out	61, r28
	std	Y+22, r21                       ; 2-byte Folded Spill
	std	Y+21, r20                       ; 2-byte Folded Spill
	std	Y+20, r23                       ; 2-byte Folded Spill
	std	Y+19, r22                       ; 2-byte Folded Spill
	std	Y+24, r25                       ; 2-byte Folded Spill
	std	Y+23, r24                       ; 2-byte Folded Spill
	ldi	r16, 0
	ldi	r17, 0
	movw	r22, r28
	subi	r22, 231
	sbci	r23, 255
	movw	r24, r16
	movw	r12, r16
	movw	r10, r16
	; src/scalar_impl.h:258:25
	movw	r26, r24
	ldi	r20, 0
	ldi	r21, 0
.LBB85_1:                               ; =>This Inner Loop Header: Depth=1
	; src/scalar_impl.h:259:24
	movw	r18, r24
	lsl	r18
	rol	r19
	lsl	r18
	rol	r19
	lsl	r18
	rol	r19
	ldd	r30, Y+19                       ; 2-byte Folded Reload
	ldd	r31, Y+20                       ; 2-byte Folded Reload
	; src/scalar_impl.h:259:38
	add	r30, r18
	adc	r31, r19
	ld	r8, Z
	ldd	r9, Z+1
	ldd	r6, Z+2
	ldd	r7, Z+3
	; src/scalar_impl.h:0:38
	movw	r14, r30
	; src/scalar_impl.h:37:39
	add	r8, r12
	adc	r9, r13
	adc	r6, r10
	adc	r7, r11
	movw	r4, r16
	adc	r4, r20
	adc	r5, r21
	adc	r16, r20
	adc	r17, r21
	ldd	r30, Y+21                       ; 2-byte Folded Reload
	ldd	r31, Y+22                       ; 2-byte Folded Reload
	; src/scalar_impl.h:259:47
	add	r30, r18
	adc	r31, r19
	ld	r12, Z
	ldd	r13, Z+1
	ldd	r10, Z+2
	ldd	r11, Z+3
	; src/scalar_impl.h:37:61
	add	r12, r8
	adc	r13, r9
	adc	r10, r6
	adc	r11, r7
	adc	r4, r20
	adc	r5, r21
	adc	r16, r20
	adc	r17, r21
	; src/scalar_impl.h:259:47
	ldd	r8, Z+6
	ldd	r9, Z+7
	ldd	r6, Z+4
	ldd	r7, Z+5
	movw	r30, r14
	; src/scalar_impl.h:259:38
	ldd	r14, Z+6
	ldd	r15, Z+7
	ldd	r2, Z+4
	ldd	r3, Z+5
	; src/scalar_impl.h:259:24
	add	r18, r22
	adc	r19, r23
	movw	r30, r18
	; src/scalar_impl.h:39:10
	std	Z+1, r13
	st	Z, r12
	ori	r30, 2
	std	Z+1, r11
	st	Z, r10
	; src/scalar_impl.h:38:29
	add	r2, r6
	adc	r3, r7
	adc	r14, r8
	adc	r15, r9
	movw	r12, r20
	rol	r12
	rol	r13
	movw	r10, r20
	rol	r10
	rol	r11
	; src/scalar_impl.h:38:41
	add	r2, r4
	adc	r3, r5
	adc	r14, r16
	adc	r15, r17
	adc	r12, r20
	adc	r13, r21
	adc	r10, r20
	adc	r11, r21
	; src/scalar_impl.h:39:10
	movw	r30, r18
	ori	r30, 4
	std	Z+1, r3
	st	Z, r2
	ori	r18, 6
	movw	r30, r18
	std	Z+1, r15
	st	Z, r14
	; src/scalar_impl.h:258:25
	adiw	r26, 1
	; src/scalar_impl.h:258:5
	cpi	r24, 8
	cpc	r25, r1
	movw	r24, r26
	movw	r16, r20
	brsh	.LBB85_2
	rjmp	.LBB85_1
.LBB85_2:
	; src/scalar_impl.h:0:5
	movw	r4, r22
	ldi	r24, 0
	ldi	r25, 0
	movw	r2, r24
	movw	r18, r2
	movw	r22, r2
	movw	r26, r2
	movw	r20, r2
	rjmp	.LBB85_4
.LBB85_3:                               ;   in Loop: Header=BB85_4 Depth=1
	; src/scalar_impl.h:66:41
	andi	r22, 1
	andi	r23, 0
	; src/scalar_impl.h:78:40
	movw	r24, r26
	ori	r24, 4
	movw	r30, r24
	ld	r24, Z
	ldd	r25, Z+1
	ori	r26, 6
	movw	r30, r26
	ld	r20, Z
	ldd	r21, Z+1
	; src/scalar_impl.h:78:46
	movw	r30, r16
	subi	r30, lo8(-(p521_sc_n+4))
	sbci	r31, hi8(-(p521_sc_n+4))
	ld	r26, Z
	ldd	r27, Z+1
	subi	r16, lo8(-(p521_sc_n+6))
	sbci	r17, hi8(-(p521_sc_n+6))
	movw	r30, r16
	ld	r16, Z
	ldd	r17, Z+1
	; src/scalar_impl.h:66:29
	sub	r24, r26
	sbc	r25, r27
	sbc	r20, r16
	sbc	r21, r17
	movw	r30, r2
	sbci	r30, 0
	sbci	r31, 0
	movw	r26, r2
	sbci	r26, 0
	sbci	r27, 0
	; src/scalar_impl.h:66:41
	sub	r24, r22
	sbc	r25, r23
	sbci	r20, 0
	sbci	r21, 0
	sbci	r30, 0
	sbci	r31, 0
	sbci	r26, 0
	sbci	r27, 0
	; src/scalar_impl.h:68:16
	lsl	r27
	mov	r22, r1
	rol	r22
	mov	r23, r1
	mov	r26, r1
	mov	r27, r1
	; src/scalar_impl.h:76:25
	movw	r24, r18
	adiw	r24, 1
	; src/scalar_impl.h:76:5
	cpi	r18, 8
	cpc	r19, r1
	movw	r18, r24
	; src/scalar_impl.h:0:5
	movw	r20, r2
	; src/scalar_impl.h:76:5
	brlo	.LBB85_4
	rjmp	.LBB85_6
.LBB85_4:                               ; =>This Inner Loop Header: Depth=1
	; src/scalar_impl.h:0:5
	movw	r6, r2
	; src/scalar_impl.h:78:40
	movw	r16, r18
	lsl	r16
	rol	r17
	lsl	r16
	rol	r17
	lsl	r16
	rol	r17
	; src/scalar_impl.h:78:46
	movw	r30, r16
	subi	r30, lo8(-(p521_sc_n))
	sbci	r31, hi8(-(p521_sc_n))
	ld	r24, Z
	ldd	r25, Z+1
	movw	r30, r16
	subi	r30, lo8(-(p521_sc_n+2))
	sbci	r31, hi8(-(p521_sc_n+2))
	ld	r14, Z
	ldd	r15, Z+1
	; src/scalar_impl.h:65:61
	add	r24, r22
	adc	r25, r23
	adc	r14, r26
	adc	r15, r27
	movw	r12, r20
	adc	r12, r6
	adc	r13, r7
	adc	r20, r6
	adc	r21, r7
	movw	r26, r4
	; src/scalar_impl.h:78:40
	add	r26, r16
	adc	r27, r17
	movw	r30, r26
	ld	r10, Z
	ldd	r11, Z+1
	movw	r22, r26
	ori	r22, 2
	movw	r30, r22
	ld	r8, Z
	ldd	r9, Z+1
	ldi	r22, 1
	; src/scalar_impl.h:66:47
	cp	r10, r24
	cpc	r11, r25
	cpc	r8, r14
	cpc	r9, r15
	cpc	r6, r12
	cpc	r7, r13
	cpc	r6, r20
	cpc	r7, r21
	brsh	.LBB85_5
	rjmp	.LBB85_3
.LBB85_5:                               ;   in Loop: Header=BB85_4 Depth=1
	; src/scalar_impl.h:0:47
	mov	r22, r1
	rjmp	.LBB85_3
.LBB85_6:
	ldi	r24, 1
	ldi	r25, 0
	; src/scalar_impl.h:80:12
	eor	r22, r24
	eor	r23, r25
	; src/scalar_impl.h:91:18
	in	r0, 63
	adiw	r28, 37
	std	Y+63, r23
	std	Y+62, r22
	sbiw	r28, 37
	out	63, r0
	; src/scalar_impl.h:92:32
	in	r0, 63
	adiw	r28, 37
	ldd	r18, Y+62
	ldd	r19, Y+63
	sbiw	r28, 37
	out	63, r0
	movw	r20, r18
	lsl	r21
	sbc	r21, r21
	mov	r20, r21
	mov	r24, r21
	lsl	r24
	sbc	r24, r24
	mov	r25, r24
	; src/scalar_impl.h:92:21
	movw	r22, r2
	sub	r22, r18
	sbc	r23, r19
	; src/scalar_impl.h:0:21
	std	Y+16, r23                       ; 2-byte Folded Spill
	std	Y+15, r22                       ; 2-byte Folded Spill
	; src/scalar_impl.h:92:21
	movw	r22, r2
	sbc	r22, r20
	sbc	r23, r21
	; src/scalar_impl.h:0:21
	std	Y+14, r23                       ; 2-byte Folded Spill
	std	Y+13, r22                       ; 2-byte Folded Spill
	; src/scalar_impl.h:92:21
	movw	r22, r2
	sbc	r22, r24
	sbc	r23, r25
	; src/scalar_impl.h:0:21
	std	Y+12, r23                       ; 2-byte Folded Spill
	std	Y+11, r22                       ; 2-byte Folded Spill
	; src/scalar_impl.h:92:21
	movw	r22, r2
	sbc	r22, r24
	sbc	r23, r25
	; src/scalar_impl.h:0:21
	std	Y+10, r23                       ; 2-byte Folded Spill
	std	Y+9, r22                        ; 2-byte Folded Spill
	subi	r18, 1
	sbci	r19, 0
	std	Y+22, r19                       ; 2-byte Folded Spill
	std	Y+21, r18                       ; 2-byte Folded Spill
	sbci	r20, 0
	sbci	r21, 0
	std	Y+20, r21                       ; 2-byte Folded Spill
	std	Y+19, r20                       ; 2-byte Folded Spill
	movw	r18, r24
	sbci	r18, 0
	sbci	r19, 0
	std	Y+8, r19                        ; 2-byte Folded Spill
	std	Y+7, r18                        ; 2-byte Folded Spill
	sbci	r24, 0
	sbci	r25, 0
	std	Y+18, r25                       ; 2-byte Folded Spill
	std	Y+17, r24                       ; 2-byte Folded Spill
	movw	r16, r2
	movw	r24, r2
	; src/scalar_impl.h:96:25
	movw	r26, r16
	; src/scalar_impl.h:0:25
	std	Y+6, r5                         ; 2-byte Folded Spill
	std	Y+5, r4                         ; 2-byte Folded Spill
.LBB85_7:                               ; =>This Inner Loop Header: Depth=1
	; src/scalar_impl.h:97:23
	movw	r18, r16
	lsl	r18
	rol	r19
	lsl	r18
	rol	r19
	lsl	r18
	rol	r19
	ldd	r22, Y+5                        ; 2-byte Folded Reload
	ldd	r23, Y+6                        ; 2-byte Folded Reload
	add	r22, r18
	adc	r23, r19
	movw	r4, r26
	movw	r30, r22
	ld	r14, Z
	ldd	r15, Z+1
	movw	r20, r22
	ori	r20, 2
	movw	r30, r20
	ld	r10, Z
	ldd	r11, Z+1
	; src/scalar_impl.h:65:61
	movw	r12, r24
	add	r12, r14
	adc	r13, r15
	movw	r6, r10
	adc	r6, r24
	adc	r7, r25
	movw	r20, r24
	adc	r20, r2
	adc	r21, r3
	adc	r24, r2
	adc	r25, r3
	; src/scalar_impl.h:99:43
	movw	r30, r18
	subi	r30, lo8(-(p521_sc_n))
	sbci	r31, hi8(-(p521_sc_n))
	ld	r26, Z
	ldd	r27, Z+1
	movw	r30, r18
	subi	r30, lo8(-(p521_sc_n+2))
	sbci	r31, hi8(-(p521_sc_n+2))
	ld	r8, Z
	ldd	r9, Z+1
	; src/scalar_impl.h:65:61
	sub	r12, r26
	sbc	r13, r27
	sbc	r6, r8
	sbc	r7, r9
	sbci	r20, 0
	sbci	r21, 0
	sbci	r24, 0
	sbci	r25, 0
	; src/scalar_impl.h:0:61
	ldd	r20, Y+15                       ; 2-byte Folded Reload
	ldd	r21, Y+16                       ; 2-byte Folded Reload
	; src/scalar_impl.h:100:37
	and	r12, r20
	and	r13, r21
	ldd	r20, Y+21                       ; 2-byte Folded Reload
	ldd	r21, Y+22                       ; 2-byte Folded Reload
	; src/scalar_impl.h:100:20
	and	r14, r20
	and	r15, r21
	; src/scalar_impl.h:100:29
	or	r14, r12
	or	r15, r13
	; src/scalar_impl.h:97:23
	movw	r20, r22
	ori	r20, 6
	movw	r30, r20
	ld	r12, Z
	ldd	r13, Z+1
	ori	r22, 4
	movw	r30, r22
	ld	r8, Z
	ldd	r9, Z+1
	; src/scalar_impl.h:0:23
	ldd	r30, Y+23                       ; 2-byte Folded Reload
	ldd	r31, Y+24                       ; 2-byte Folded Reload
	; src/scalar_impl.h:100:9
	add	r30, r18
	adc	r31, r19
	; src/scalar_impl.h:100:14
	std	Z+1, r15
	st	Z, r14
	ldd	r20, Y+13                       ; 2-byte Folded Reload
	ldd	r21, Y+14                       ; 2-byte Folded Reload
	; src/scalar_impl.h:100:37
	and	r6, r20
	and	r7, r21
	ldd	r20, Y+19                       ; 2-byte Folded Reload
	ldd	r21, Y+20                       ; 2-byte Folded Reload
	; src/scalar_impl.h:100:20
	and	r10, r20
	and	r11, r21
	; src/scalar_impl.h:100:29
	or	r10, r6
	or	r11, r7
	; src/scalar_impl.h:100:14
	std	Z+3, r11
	std	Z+2, r10
	movw	r14, r30
	; src/scalar_impl.h:99:43
	movw	r30, r18
	subi	r30, lo8(-(p521_sc_n+4))
	sbci	r31, hi8(-(p521_sc_n+4))
	ld	r20, Z
	ldd	r21, Z+1
	subi	r18, lo8(-(p521_sc_n+6))
	sbci	r19, hi8(-(p521_sc_n+6))
	movw	r30, r18
	ld	r18, Z
	ldd	r19, Z+1
	; src/scalar_impl.h:66:29
	movw	r22, r8
	sub	r22, r20
	sbc	r23, r21
	movw	r20, r12
	sbc	r20, r18
	sbc	r21, r19
	movw	r30, r2
	sbci	r30, 0
	sbci	r31, 0
	movw	r18, r2
	sbci	r18, 0
	sbci	r19, 0
	; src/scalar_impl.h:66:47
	lsl	r25
	sbc	r24, r24
	mov	r25, r24
	; src/scalar_impl.h:66:41
	add	r22, r24
	adc	r23, r25
	adc	r20, r24
	adc	r21, r25
	adc	r30, r24
	adc	r31, r25
	; src/scalar_impl.h:0:41
	movw	r26, r4
	; src/scalar_impl.h:66:41
	adc	r18, r24
	adc	r19, r25
	; src/scalar_impl.h:0:41
	ldd	r24, Y+11                       ; 2-byte Folded Reload
	ldd	r25, Y+12                       ; 2-byte Folded Reload
	; src/scalar_impl.h:100:37
	and	r22, r24
	and	r23, r25
	ldd	r24, Y+7                        ; 2-byte Folded Reload
	ldd	r25, Y+8                        ; 2-byte Folded Reload
	; src/scalar_impl.h:100:20
	and	r8, r24
	and	r9, r25
	; src/scalar_impl.h:100:29
	or	r8, r22
	or	r9, r23
	movw	r30, r14
	; src/scalar_impl.h:100:14
	std	Z+5, r9
	std	Z+4, r8
	ldd	r24, Y+9                        ; 2-byte Folded Reload
	ldd	r25, Y+10                       ; 2-byte Folded Reload
	; src/scalar_impl.h:100:37
	and	r20, r24
	and	r21, r25
	ldd	r24, Y+17                       ; 2-byte Folded Reload
	ldd	r25, Y+18                       ; 2-byte Folded Reload
	; src/scalar_impl.h:100:20
	and	r12, r24
	and	r13, r25
	; src/scalar_impl.h:100:29
	or	r12, r20
	or	r13, r21
	; src/scalar_impl.h:100:14
	std	Z+7, r13
	std	Z+6, r12
	; src/scalar_impl.h:68:16
	lsl	r19
	sbc	r24, r24
	mov	r25, r24
	; src/scalar_impl.h:96:25
	adiw	r26, 1
	; src/scalar_impl.h:96:5
	cpi	r16, 8
	cpc	r17, r1
	movw	r16, r26
	brsh	.LBB85_8
	rjmp	.LBB85_7
.LBB85_8:
	; src/scalar_impl.h:0:5
	movw	r16, r28
	subi	r16, 231
	sbci	r17, 255
	ldi	r22, 0
	ldi	r23, 0
	ldi	r20, 72
	ldi	r21, 0
	; src/util.h:254:5
	movw	r24, r16
	call	memset
	; src/util.h:255:5
	;APP
	;NO_APP
	; src/scalar_impl.h:266:5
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
