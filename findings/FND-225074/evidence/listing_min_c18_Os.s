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
.LBB1_1:                                ; =>This Inner Loop Header: Depth=1
	movw	r22, r20
	lsl	r22
	rol	r23
	lsl	r22
	rol	r23
	lsl	r22
	rol	r23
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
	add	r12, r18
	adc	r13, r19
	adc	r10, r26
	adc	r11, r27
	movw	r8, r16
	adc	r8, r24
	adc	r9, r25
	adc	r16, r24
	adc	r17, r25
	movw	r26, r14
	add	r26, r22
	adc	r27, r23
	movw	r30, r26
	ld	r6, Z
	ldd	r7, Z+1
	ldd	r4, Z+2
	ldd	r5, Z+3
	ldi	r18, 1
	cp	r6, r12
	cpc	r7, r13
	cpc	r4, r10
	cpc	r5, r11
	cpc	r24, r8
	cpc	r25, r9
	cpc	r24, r16
	cpc	r25, r17
	brlo	.LBB1_3
; %bb.2:                                ;   in Loop: Header=BB1_1 Depth=1
	mov	r18, r1
.LBB1_3:                                ;   in Loop: Header=BB1_1 Depth=1
	andi	r18, 1
	andi	r19, 0
	movw	r30, r26
	ldd	r16, Z+4
	ldd	r17, Z+5
	ldd	r26, Z+6
	ldd	r27, Z+7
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
	sub	r16, r18
	sbc	r17, r19
	sbci	r26, 0
	sbci	r27, 0
	sbci	r22, 0
	sbci	r23, 0
	sbci	r30, 0
	sbci	r31, 0
	lsl	r31
	mov	r18, r1
	rol	r18
	mov	r19, r1
	mov	r26, r1
	mov	r27, r1
	movw	r30, r20
	adiw	r30, 1
	cpi	r20, 8
	cpc	r21, r1
	movw	r20, r30
	movw	r16, r24
	brsh	.LBB1_4
	rjmp	.LBB1_1
.LBB1_4:
	ldi	r24, 1
	ldi	r25, 0
	eor	r18, r24
	eor	r19, r25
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
	movw	r18, r16
	movw	r14, r16
	movw	r10, r16
	movw	r24, r18
	ldi	r20, 0
	ldi	r21, 0
.LBB2_1:                                ; =>This Inner Loop Header: Depth=1
	movw	r26, r18
	lsl	r26
	rol	r27
	lsl	r26
	rol	r27
	lsl	r26
	rol	r27
	ldd	r30, Y+19                       ; 2-byte Folded Reload
	ldd	r31, Y+20                       ; 2-byte Folded Reload
	add	r30, r26
	adc	r31, r27
	ld	r6, Z
	ldd	r7, Z+1
	ldd	r4, Z+2
	ldd	r5, Z+3
	movw	r12, r30
	add	r6, r14
	adc	r7, r15
	adc	r4, r10
	adc	r5, r11
	movw	r2, r16
	adc	r2, r20
	adc	r3, r21
	adc	r16, r20
	adc	r17, r21
	ldd	r30, Y+21                       ; 2-byte Folded Reload
	ldd	r31, Y+22                       ; 2-byte Folded Reload
	add	r30, r26
	adc	r31, r27
	ld	r14, Z
	ldd	r15, Z+1
	ldd	r10, Z+2
	ldd	r11, Z+3
	add	r14, r6
	adc	r15, r7
	adc	r10, r4
	adc	r11, r5
	adc	r2, r20
	adc	r3, r21
	adc	r16, r20
	adc	r17, r21
	ldd	r6, Z+6
	ldd	r7, Z+7
	ldd	r4, Z+4
	ldd	r5, Z+5
	movw	r30, r12
	ldd	r8, Z+6
	ldd	r9, Z+7
	ldd	r12, Z+4
	ldd	r13, Z+5
	add	r26, r22
	adc	r27, r23
	movw	r30, r26
	std	Z+1, r15
	st	Z, r14
	ori	r30, 2
	std	Z+1, r11
	st	Z, r10
	add	r12, r4
	adc	r13, r5
	adc	r8, r6
	adc	r9, r7
	movw	r14, r20
	rol	r14
	rol	r15
	movw	r10, r20
	rol	r10
	rol	r11
	add	r12, r2
	adc	r13, r3
	adc	r8, r16
	adc	r9, r17
	adc	r14, r20
	adc	r15, r21
	adc	r10, r20
	adc	r11, r21
	movw	r30, r26
	ori	r30, 4
	std	Z+1, r13
	st	Z, r12
	ori	r26, 6
	movw	r30, r26
	std	Z+1, r9
	st	Z, r8
	adiw	r24, 1
	cpi	r18, 8
	cpc	r19, r1
	movw	r18, r24
	movw	r16, r20
	brsh	.LBB2_2
	rjmp	.LBB2_1
.LBB2_2:
	movw	r24, r28
	adiw	r24, 25
	std	Y+22, r25                       ; 2-byte Folded Spill
	std	Y+21, r24                       ; 2-byte Folded Spill
	call	p521_sc_gte_n
	std	Y+4, r25                        ; 2-byte Folded Spill
	std	Y+3, r24                        ; 2-byte Folded Spill
	in	r0, 63
	adiw	r28, 37
	std	Y+63, r25
	std	Y+62, r24
	sbiw	r28, 37
	out	63, r0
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
	sbc	r22, r22
	mov	r23, r22
	ldi	r26, 0
	ldi	r27, 0
	movw	r24, r26
	sub	r24, r18
	sbc	r25, r19
	std	Y+14, r25                       ; 2-byte Folded Spill
	std	Y+13, r24                       ; 2-byte Folded Spill
	movw	r24, r26
	sbc	r24, r20
	sbc	r25, r21
	std	Y+12, r25                       ; 2-byte Folded Spill
	std	Y+11, r24                       ; 2-byte Folded Spill
	movw	r24, r26
	sbc	r24, r22
	sbc	r25, r23
	std	Y+10, r25                       ; 2-byte Folded Spill
	std	Y+9, r24                        ; 2-byte Folded Spill
	movw	r24, r26
	sbc	r24, r22
	sbc	r25, r23
	std	Y+8, r25                        ; 2-byte Folded Spill
	std	Y+7, r24                        ; 2-byte Folded Spill
	subi	r18, 1
	sbci	r19, 0
	std	Y+20, r19                       ; 2-byte Folded Spill
	std	Y+19, r18                       ; 2-byte Folded Spill
	sbci	r20, 0
	sbci	r21, 0
	std	Y+18, r21                       ; 2-byte Folded Spill
	std	Y+17, r20                       ; 2-byte Folded Spill
	movw	r24, r22
	sbci	r24, 0
	sbci	r25, 0
	std	Y+6, r25                        ; 2-byte Folded Spill
	std	Y+5, r24                        ; 2-byte Folded Spill
	sbci	r22, 0
	sbci	r23, 0
	std	Y+16, r23                       ; 2-byte Folded Spill
	std	Y+15, r22                       ; 2-byte Folded Spill
	movw	r22, r26
	movw	r24, r22
.LBB2_3:                                ; =>This Inner Loop Header: Depth=1
	movw	r16, r22
	lsl	r16
	rol	r17
	lsl	r16
	rol	r17
	lsl	r16
	rol	r17
	ldd	r20, Y+21                       ; 2-byte Folded Reload
	ldd	r21, Y+22                       ; 2-byte Folded Reload
	add	r20, r16
	adc	r21, r17
	movw	r30, r20
	ld	r12, Z
	ldd	r13, Z+1
	movw	r18, r20
	ori	r18, 2
	movw	r30, r18
	ld	r8, Z
	ldd	r9, Z+1
	movw	r10, r26
	add	r10, r12
	adc	r11, r13
	movw	r4, r8
	adc	r4, r26
	adc	r5, r27
	movw	r18, r26
	movw	r2, r24
	ldi	r24, 0
	ldi	r25, 0
	movw	r14, r24
	adc	r18, r14
	adc	r19, r15
	adc	r26, r14
	adc	r27, r15
	movw	r30, r16
	subi	r30, lo8(-(p521_sc_n))
	sbci	r31, hi8(-(p521_sc_n))
	ld	r24, Z
	ldd	r25, Z+1
	movw	r30, r16
	subi	r30, lo8(-(p521_sc_n+2))
	sbci	r31, hi8(-(p521_sc_n+2))
	ld	r6, Z
	ldd	r7, Z+1
	sub	r10, r24
	sbc	r11, r25
	sbc	r4, r6
	sbc	r5, r7
	sbci	r18, 0
	sbci	r19, 0
	sbci	r26, 0
	sbci	r27, 0
	ldd	r24, Y+13                       ; 2-byte Folded Reload
	ldd	r25, Y+14                       ; 2-byte Folded Reload
	and	r10, r24
	and	r11, r25
	ldd	r24, Y+19                       ; 2-byte Folded Reload
	ldd	r25, Y+20                       ; 2-byte Folded Reload
	and	r12, r24
	and	r13, r25
	or	r12, r10
	or	r13, r11
	movw	r24, r20
	ori	r24, 6
	movw	r30, r24
	ld	r10, Z
	ldd	r11, Z+1
	ori	r20, 4
	movw	r30, r20
	ld	r6, Z
	ldd	r7, Z+1
	ldd	r30, Y+23                       ; 2-byte Folded Reload
	ldd	r31, Y+24                       ; 2-byte Folded Reload
	add	r30, r16
	adc	r31, r17
	std	Z+1, r13
	st	Z, r12
	ldd	r24, Y+11                       ; 2-byte Folded Reload
	ldd	r25, Y+12                       ; 2-byte Folded Reload
	and	r4, r24
	and	r5, r25
	ldd	r24, Y+17                       ; 2-byte Folded Reload
	ldd	r25, Y+18                       ; 2-byte Folded Reload
	and	r8, r24
	and	r9, r25
	or	r8, r4
	or	r9, r5
	std	Z+3, r9
	std	Z+2, r8
	movw	r12, r30
	movw	r30, r16
	subi	r30, lo8(-(p521_sc_n+4))
	sbci	r31, hi8(-(p521_sc_n+4))
	ld	r24, Z
	ldd	r25, Z+1
	subi	r16, lo8(-(p521_sc_n+6))
	sbci	r17, hi8(-(p521_sc_n+6))
	movw	r30, r16
	ld	r18, Z
	ldd	r19, Z+1
	movw	r20, r6
	sub	r20, r24
	sbc	r21, r25
	movw	r24, r10
	sbc	r24, r18
	sbc	r25, r19
	movw	r18, r14
	sbci	r18, 0
	sbci	r19, 0
	movw	r16, r14
	sbci	r16, 0
	sbci	r17, 0
	lsl	r27
	sbc	r30, r30
	mov	r31, r30
	add	r20, r30
	adc	r21, r31
	adc	r24, r30
	adc	r25, r31
	adc	r18, r30
	adc	r19, r31
	adc	r16, r30
	adc	r17, r31
	ldd	r18, Y+9                        ; 2-byte Folded Reload
	ldd	r19, Y+10                       ; 2-byte Folded Reload
	and	r20, r18
	and	r21, r19
	ldd	r18, Y+5                        ; 2-byte Folded Reload
	ldd	r19, Y+6                        ; 2-byte Folded Reload
	and	r6, r18
	and	r7, r19
	or	r6, r20
	or	r7, r21
	movw	r30, r12
	std	Z+5, r7
	std	Z+4, r6
	ldd	r18, Y+7                        ; 2-byte Folded Reload
	ldd	r19, Y+8                        ; 2-byte Folded Reload
	and	r24, r18
	and	r25, r19
	ldd	r18, Y+15                       ; 2-byte Folded Reload
	ldd	r19, Y+16                       ; 2-byte Folded Reload
	and	r10, r18
	and	r11, r19
	or	r10, r24
	or	r11, r25
	movw	r24, r2
	std	Z+7, r11
	std	Z+6, r10
	lsl	r17
	sbc	r26, r26
	mov	r27, r26
	adiw	r24, 1
	cpi	r22, 8
	cpc	r23, r1
	movw	r22, r24
	brsh	.LBB2_4
	rjmp	.LBB2_3
.LBB2_4:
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
