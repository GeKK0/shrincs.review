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
	ldi	r20, 0
	ldi	r21, 0
	ldi	r30, lo8(p521_sc_n)
	ldi	r31, hi8(p521_sc_n)
	mov	r19, r1
	ldi	r22, lo8(p521_sc_n+72)
	ldi	r23, hi8(p521_sc_n+72)
	movw	r4, r22
	movw	r12, r20
	movw	r26, r20
	movw	r16, r20
	movw	r14, r20
	rjmp	.LBB0_2
.LBB0_1:                                ;   in Loop: Header=BB0_2 Depth=1
	mov	r26, r18
	clr	r27
	andi	r26, 1
	andi	r27, 0
	movw	r30, r6
	ldd	r16, Z+4
	ldd	r17, Z+5
	movw	r12, r30
	movw	r24, r22
	movw	r30, r24
	ldd	r14, Z+4
	ldd	r15, Z+5
	movw	r22, r30
	movw	r30, r12
	ldd	r12, Z+6
	ldd	r13, Z+7
	movw	r30, r22
	ldd	r22, Z+6
	ldd	r23, Z+7
	sub	r14, r16
	sbc	r15, r17
	sbc	r22, r12
	sbc	r23, r13
	movw	r30, r20
	sbci	r30, 0
	sbci	r31, 0
	movw	r16, r20
	sbci	r16, 0
	sbci	r17, 0
	sub	r14, r26
	sbc	r15, r27
	sbci	r22, 0
	sbci	r23, 0
	sbci	r30, 0
	sbci	r31, 0
	movw	r30, r6
	sbci	r16, 0
	sbci	r17, 0
	lsl	r17
	mov	r18, r19
	rol	r18
	mov	r26, r19
	mov	r27, r19
	adiw	r24, 8
	adiw	r30, 8
	movw	r22, r4
	cp	r30, r22
	cpc	r31, r23
	movw	r12, r18
	movw	r16, r20
	movw	r14, r20
	brne	.LBB0_2
	rjmp	.LBB0_4
.LBB0_2:                                ; =>This Inner Loop Header: Depth=1
	movw	r6, r30
	ld	r10, Z
	ldd	r11, Z+1
	ldd	r8, Z+2
	ldd	r9, Z+3
	add	r10, r12
	adc	r11, r13
	adc	r8, r26
	adc	r9, r27
	adc	r16, r20
	adc	r17, r21
	adc	r14, r20
	adc	r15, r21
	movw	r22, r24
	movw	r30, r24
	ld	r26, Z
	ldd	r27, Z+1
	ldd	r12, Z+2
	ldd	r13, Z+3
	ldi	r18, 1
	cp	r26, r10
	cpc	r27, r11
	cpc	r12, r8
	cpc	r13, r9
	cpc	r20, r16
	cpc	r21, r17
	cpc	r20, r14
	cpc	r21, r15
	brsh	.LBB0_3
	rjmp	.LBB0_1
.LBB0_3:                                ;   in Loop: Header=BB0_2 Depth=1
	mov	r18, r1
	rjmp	.LBB0_1
.LBB0_4:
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
.Lfunc_end0:
	.size	a2_sc_gte_n, .Lfunc_end0-a2_sc_gte_n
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
	subi	r28, 96
	sbci	r29, 0
	in	r0, 63
	cli
	out	62, r29
	out	63, r0
	out	61, r28
	movw	r26, r20
	std	Y+22, r25                       ; 2-byte Folded Spill
	std	Y+21, r24                       ; 2-byte Folded Spill
	movw	r24, r22
	movw	r18, r26
	subi	r18, 184
	sbci	r19, 255
	std	Y+20, r19                       ; 2-byte Folded Spill
	std	Y+19, r18                       ; 2-byte Folded Spill
	ldi	r18, 0
	ldi	r19, 0
	movw	r22, r28
	subi	r22, 233
	sbci	r23, 255
	movw	r2, r22
	movw	r14, r18
	movw	r12, r18
	movw	r22, r18
	movw	r16, r18
.LBB1_1:                                ; =>This Inner Loop Header: Depth=1
	movw	r20, r24
	movw	r30, r20
	ld	r10, Z
	ldd	r11, Z+1
	ldd	r8, Z+2
	ldd	r9, Z+3
	movw	r24, r30
	add	r10, r14
	adc	r11, r15
	adc	r8, r12
	adc	r9, r13
	adc	r22, r18
	adc	r23, r19
	adc	r16, r18
	adc	r17, r19
	movw	r30, r26
	ld	r14, Z
	ldd	r15, Z+1
	ldd	r12, Z+2
	ldd	r13, Z+3
	add	r14, r10
	adc	r15, r11
	adc	r12, r8
	adc	r13, r9
	adc	r22, r18
	adc	r23, r19
	adc	r16, r18
	adc	r17, r19
	ldd	r10, Z+6
	ldd	r11, Z+7
	ldd	r8, Z+4
	ldd	r9, Z+5
	movw	r30, r24
	ldd	r6, Z+6
	ldd	r7, Z+7
	ldd	r4, Z+4
	ldd	r5, Z+5
	movw	r24, r2
	movw	r30, r24
	std	Z+1, r15
	st	Z, r14
	std	Z+3, r13
	std	Z+2, r12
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
	add	r4, r22
	adc	r5, r23
	adc	r6, r16
	adc	r7, r17
	adc	r14, r18
	adc	r15, r19
	adc	r12, r18
	adc	r13, r19
	std	Z+5, r5
	std	Z+4, r4
	std	Z+7, r7
	std	Z+6, r6
	adiw	r24, 8
	movw	r2, r24
	movw	r24, r20
	adiw	r24, 8
	adiw	r26, 8
	ldd	r20, Y+19                       ; 2-byte Folded Reload
	ldd	r21, Y+20                       ; 2-byte Folded Reload
	cp	r26, r20
	cpc	r27, r21
	movw	r22, r18
	movw	r16, r18
	breq	.LBB1_2
	rjmp	.LBB1_1
.LBB1_2:
	ldi	r26, lo8(p521_sc_n)
	ldi	r27, hi8(p521_sc_n)
	movw	r30, r28
	adiw	r30, 23
	mov	r17, r1
	ldi	r24, lo8(p521_sc_n+72)
	ldi	r25, hi8(p521_sc_n+72)
	movw	r12, r18
	movw	r4, r18
	movw	r22, r4
	movw	r14, r4
	rjmp	.LBB1_4
.LBB1_3:                                ;   in Loop: Header=BB1_4 Depth=1
	clr	r19
	andi	r18, 1
	andi	r19, 0
	movw	r30, r26
	ldd	r22, Z+4
	ldd	r23, Z+5
	movw	r20, r30
	movw	r10, r2
	movw	r30, r10
	ldd	r14, Z+4
	ldd	r15, Z+5
	movw	r8, r30
	movw	r30, r20
	ldd	r12, Z+6
	ldd	r13, Z+7
	movw	r30, r8
	ldd	r20, Z+6
	ldd	r21, Z+7
	sub	r14, r22
	sbc	r15, r23
	sbc	r20, r12
	sbc	r21, r13
	ldi	r22, 0
	ldi	r23, 0
	movw	r4, r22
	sbci	r22, 0
	sbci	r23, 0
	movw	r30, r4
	sbci	r30, 0
	sbci	r31, 0
	sub	r14, r18
	sbc	r15, r19
	sbci	r20, 0
	sbci	r21, 0
	sbci	r22, 0
	sbci	r23, 0
	sbci	r30, 0
	sbci	r31, 0
	lsl	r31
	movw	r30, r10
	mov	r16, r17
	rol	r16
	mov	r18, r17
	mov	r19, r17
	adiw	r30, 8
	adiw	r26, 8
	movw	r20, r24
	cp	r26, r20
	cpc	r27, r21
	movw	r12, r16
	movw	r22, r4
	movw	r14, r4
	brne	.LBB1_4
	rjmp	.LBB1_6
.LBB1_4:                                ; =>This Inner Loop Header: Depth=1
	movw	r20, r30
	movw	r30, r26
	ld	r10, Z
	ldd	r11, Z+1
	ldd	r8, Z+2
	ldd	r9, Z+3
	add	r10, r12
	adc	r11, r13
	adc	r8, r18
	adc	r9, r19
	adc	r22, r4
	adc	r23, r5
	adc	r14, r4
	adc	r15, r5
	movw	r2, r20
	movw	r30, r20
	ld	r12, Z
	ldd	r13, Z+1
	ldd	r6, Z+2
	ldd	r7, Z+3
	ldi	r18, 1
	cp	r12, r10
	cpc	r13, r11
	cpc	r6, r8
	cpc	r7, r9
	cpc	r4, r22
	cpc	r5, r23
	cpc	r4, r14
	cpc	r5, r15
	brsh	.LBB1_5
	rjmp	.LBB1_3
.LBB1_5:                                ;   in Loop: Header=BB1_4 Depth=1
	mov	r18, r1
	rjmp	.LBB1_3
.LBB1_6:
	ldi	r18, 1
	ldi	r19, 0
	eor	r16, r18
	eor	r17, r19
	in	r0, 63
	adiw	r28, 33
	std	Y+63, r17
	std	Y+62, r16
	sbiw	r28, 33
	out	63, r0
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
	movw	r30, r4
	sub	r30, r20
	sbc	r31, r21
	std	Y+12, r31                       ; 2-byte Folded Spill
	std	Y+11, r30                       ; 2-byte Folded Spill
	movw	r30, r4
	sbc	r30, r22
	sbc	r31, r23
	std	Y+10, r31                       ; 2-byte Folded Spill
	std	Y+9, r30                        ; 2-byte Folded Spill
	movw	r30, r4
	sbc	r30, r18
	sbc	r31, r19
	std	Y+8, r31                        ; 2-byte Folded Spill
	std	Y+7, r30                        ; 2-byte Folded Spill
	movw	r30, r4
	sbc	r30, r18
	sbc	r31, r19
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
	ldd	r30, Y+21                       ; 2-byte Folded Reload
	ldd	r31, Y+22                       ; 2-byte Folded Reload
	movw	r24, r30
	subi	r24, 184
	sbci	r25, 255
	std	Y+2, r25                        ; 2-byte Folded Spill
	std	Y+1, r24                        ; 2-byte Folded Spill
	ldi	r24, lo8(p521_sc_n)
	ldi	r25, hi8(p521_sc_n)
	movw	r26, r28
	adiw	r26, 23
	mov	r15, r1
	movw	r6, r4
	movw	r12, r4
	movw	r10, r4
	movw	r8, r4
	movw	r18, r4
.LBB1_7:                                ; =>This Inner Loop Header: Depth=1
	std	Y+22, r31                       ; 2-byte Folded Spill
	std	Y+21, r30                       ; 2-byte Folded Spill
	movw	r30, r24
	std	Y+20, r31                       ; 2-byte Folded Spill
	std	Y+19, r30                       ; 2-byte Folded Spill
	ld	r4, Z
	ldd	r5, Z+1
	ldd	r2, Z+2
	ldd	r3, Z+3
	add	r4, r6
	adc	r5, r7
	adc	r2, r12
	adc	r3, r13
	adc	r10, r18
	adc	r11, r19
	adc	r8, r18
	adc	r9, r19
	movw	r30, r26
	ld	r6, Z
	ldd	r7, Z+1
	ldd	r22, Z+2
	ldd	r23, Z+3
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
	ldd	r20, Y+11                       ; 2-byte Folded Reload
	ldd	r21, Y+12                       ; 2-byte Folded Reload
	and	r12, r20
	and	r13, r21
	ldd	r20, Y+17                       ; 2-byte Folded Reload
	ldd	r21, Y+18                       ; 2-byte Folded Reload
	and	r6, r20
	and	r7, r21
	or	r6, r12
	or	r7, r13
	ldd	r12, Z+6
	ldd	r13, Z+7
	ldd	r10, Z+4
	ldd	r11, Z+5
	ldd	r30, Y+21                       ; 2-byte Folded Reload
	ldd	r31, Y+22                       ; 2-byte Folded Reload
	std	Z+1, r7
	st	Z, r6
	ldd	r20, Y+9                        ; 2-byte Folded Reload
	ldd	r21, Y+10                       ; 2-byte Folded Reload
	and	r4, r20
	and	r5, r21
	ldd	r20, Y+15                       ; 2-byte Folded Reload
	ldd	r21, Y+16                       ; 2-byte Folded Reload
	and	r22, r20
	and	r23, r21
	or	r22, r4
	or	r23, r5
	std	Z+3, r23
	std	Z+2, r22
	movw	r6, r30
	lsl	r19
	sbc	r18, r18
	mov	r19, r18
	ldd	r30, Y+19                       ; 2-byte Folded Reload
	ldd	r31, Y+20                       ; 2-byte Folded Reload
	ldd	r22, Z+4
	ldd	r23, Z+5
	ldd	r20, Z+6
	ldd	r21, Z+7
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
	movw	r4, r24
	movw	r24, r30
	sbci	r24, 0
	sbci	r25, 0
	add	r8, r18
	adc	r9, r19
	adc	r22, r18
	adc	r23, r19
	adc	r20, r18
	adc	r21, r19
	adc	r24, r18
	adc	r25, r19
	ldi	r18, 0
	ldi	r19, 0
	ldd	r20, Y+7                        ; 2-byte Folded Reload
	ldd	r21, Y+8                        ; 2-byte Folded Reload
	and	r8, r20
	and	r9, r21
	ldd	r20, Y+3                        ; 2-byte Folded Reload
	ldd	r21, Y+4                        ; 2-byte Folded Reload
	and	r10, r20
	and	r11, r21
	or	r10, r8
	or	r11, r9
	movw	r30, r6
	std	Z+5, r11
	std	Z+4, r10
	ldd	r20, Y+5                        ; 2-byte Folded Reload
	ldd	r21, Y+6                        ; 2-byte Folded Reload
	and	r22, r20
	and	r23, r21
	ldd	r20, Y+13                       ; 2-byte Folded Reload
	ldd	r21, Y+14                       ; 2-byte Folded Reload
	and	r12, r20
	and	r13, r21
	or	r12, r22
	or	r13, r23
	std	Z+7, r13
	std	Z+6, r12
	lsl	r25
	movw	r24, r4
	ldd	r30, Y+21                       ; 2-byte Folded Reload
	ldd	r31, Y+22                       ; 2-byte Folded Reload
	mov	r14, r15
	rol	r14
	mov	r12, r15
	mov	r13, r15
	adiw	r26, 8
	adiw	r24, 8
	adiw	r30, 8
	ldd	r20, Y+1                        ; 2-byte Folded Reload
	ldd	r21, Y+2                        ; 2-byte Folded Reload
	cp	r30, r20
	cpc	r31, r21
	movw	r6, r14
	movw	r10, r18
	movw	r8, r18
	breq	.LBB1_8
	rjmp	.LBB1_7
.LBB1_8:
	movw	r24, r28
	adiw	r24, 23
	ldi	r22, 0
	ldi	r23, 0
	ldi	r20, 72
	ldi	r21, 0
	movw	r14, r24
	call	memset
	;APP
	;NO_APP
	movw	r24, r16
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
.Lfunc_end1:
	.size	a2_scalar_add, .Lfunc_end1-a2_scalar_add
                                        ; -- End function
	; Declaring this symbol tells the CRT that it should
	;copy all variables from program memory to RAM on startup
	.globl	__do_copy_data
	.type	p521_sc_n,@object               ; @p521_sc_n
	.section	.rodata,"a",@progbits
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

	.ident	"clang version 22.1.8"
	.section	".note.GNU-stack","",@progbits
	.addrsig
