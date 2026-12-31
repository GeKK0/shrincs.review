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
.LBB1_1:                                ; =>This Inner Loop Header: Depth=1
	movw	r20, r30
	ld	r10, Z
	ldd	r11, Z+1
	ldd	r8, Z+2
	ldd	r9, Z+3
	add	r10, r12
	adc	r11, r13
	adc	r8, r26
	adc	r9, r27
	adc	r16, r22
	adc	r17, r23
	adc	r14, r22
	adc	r15, r23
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
	cpc	r22, r16
	cpc	r23, r17
	cpc	r22, r14
	cpc	r23, r15
	brlo	.LBB1_3
; %bb.2:                                ;   in Loop: Header=BB1_1 Depth=1
	mov	r18, r1
.LBB1_3:                                ;   in Loop: Header=BB1_1 Depth=1
	mov	r26, r18
	clr	r27
	andi	r26, 1
	andi	r27, 0
	movw	r10, r20
	movw	r30, r10
	ldd	r16, Z+4
	ldd	r17, Z+5
	movw	r20, r30
	movw	r30, r24
	ldd	r14, Z+4
	ldd	r15, Z+5
	movw	r8, r30
	movw	r30, r20
	ldd	r12, Z+6
	ldd	r13, Z+7
	movw	r30, r8
	ldd	r20, Z+6
	ldd	r21, Z+7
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
	sub	r14, r26
	sbc	r15, r27
	sbci	r20, 0
	sbci	r21, 0
	sbci	r30, 0
	sbci	r31, 0
	movw	r30, r10
	sbci	r16, 0
	sbci	r17, 0
	lsl	r17
	mov	r18, r19
	rol	r18
	mov	r26, r19
	mov	r27, r19
	adiw	r30, 8
	adiw	r24, 8
	movw	r20, r6
	cp	r24, r20
	cpc	r25, r21
	movw	r12, r18
	movw	r16, r22
	movw	r14, r22
	breq	.LBB1_4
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
	subi	r28, 98
	sbci	r29, 0
	in	r0, 63
	cli
	out	62, r29
	out	63, r0
	out	61, r28
	movw	r26, r22
	std	Y+2, r25                        ; 2-byte Folded Spill
	std	Y+1, r24                        ; 2-byte Folded Spill
	movw	r16, r20
	subi	r20, 184
	sbci	r21, 255
	std	Y+24, r21                       ; 2-byte Folded Spill
	std	Y+23, r20                       ; 2-byte Folded Spill
	ldi	r22, 0
	ldi	r23, 0
	movw	r18, r28
	subi	r18, 231
	sbci	r19, 255
	movw	r14, r22
	movw	r12, r22
	movw	r20, r22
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
	ldi	r30, 0
	ldi	r31, 0
	movw	r2, r30
	adc	r20, r2
	adc	r21, r3
	adc	r22, r2
	adc	r23, r3
	movw	r30, r16
	ld	r14, Z
	ldd	r15, Z+1
	ldd	r12, Z+2
	ldd	r13, Z+3
	add	r14, r10
	adc	r15, r11
	adc	r12, r8
	adc	r13, r9
	adc	r20, r2
	adc	r21, r3
	adc	r22, r2
	adc	r23, r3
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
	movw	r14, r2
	rol	r14
	rol	r15
	movw	r12, r2
	rol	r12
	rol	r13
	add	r4, r20
	adc	r5, r21
	adc	r6, r22
	adc	r7, r23
	adc	r14, r2
	adc	r15, r3
	adc	r12, r2
	adc	r13, r3
	std	Z+5, r5
	std	Z+4, r4
	std	Z+7, r7
	std	Z+6, r6
	adiw	r24, 8
	movw	r18, r24
	adiw	r26, 8
	movw	r24, r16
	adiw	r24, 8
	movw	r16, r24
	movw	r20, r24
	ldd	r24, Y+23                       ; 2-byte Folded Reload
	ldd	r25, Y+24                       ; 2-byte Folded Reload
	cp	r20, r24
	cpc	r21, r25
	movw	r20, r2
	movw	r22, r2
	breq	.LBB2_2
	rjmp	.LBB2_1
.LBB2_2:
	movw	r24, r28
	adiw	r24, 25
	movw	r16, r24
	call	p521_sc_gte_n
	std	Y+4, r25                        ; 2-byte Folded Spill
	std	Y+3, r24                        ; 2-byte Folded Spill
	in	r0, 63
	adiw	r28, 35
	std	Y+63, r25
	std	Y+62, r24
	sbiw	r28, 35
	out	63, r0
	in	r0, 63
	adiw	r28, 35
	ldd	r18, Y+62
	ldd	r19, Y+63
	sbiw	r28, 35
	out	63, r0
	movw	r22, r18
	lsl	r23
	sbc	r23, r23
	mov	r22, r23
	mov	r24, r23
	lsl	r24
	sbc	r20, r20
	mov	r21, r20
	ldi	r24, 0
	ldi	r25, 0
	movw	r6, r24
	sub	r24, r18
	sbc	r25, r19
	std	Y+18, r25                       ; 2-byte Folded Spill
	std	Y+17, r24                       ; 2-byte Folded Spill
	movw	r24, r6
	sbc	r24, r22
	sbc	r25, r23
	std	Y+16, r25                       ; 2-byte Folded Spill
	std	Y+15, r24                       ; 2-byte Folded Spill
	movw	r24, r6
	sbc	r24, r20
	sbc	r25, r21
	std	Y+14, r25                       ; 2-byte Folded Spill
	std	Y+13, r24                       ; 2-byte Folded Spill
	movw	r24, r6
	sbc	r24, r20
	sbc	r25, r21
	std	Y+12, r25                       ; 2-byte Folded Spill
	std	Y+11, r24                       ; 2-byte Folded Spill
	subi	r18, 1
	sbci	r19, 0
	std	Y+22, r19                       ; 2-byte Folded Spill
	std	Y+21, r18                       ; 2-byte Folded Spill
	sbci	r22, 0
	sbci	r23, 0
	std	Y+20, r23                       ; 2-byte Folded Spill
	std	Y+19, r22                       ; 2-byte Folded Spill
	movw	r24, r20
	sbci	r24, 0
	sbci	r25, 0
	std	Y+10, r25                       ; 2-byte Folded Spill
	std	Y+9, r24                        ; 2-byte Folded Spill
	sbci	r20, 0
	sbci	r21, 0
	std	Y+6, r21                        ; 2-byte Folded Spill
	std	Y+5, r20                        ; 2-byte Folded Spill
	ldd	r24, Y+1                        ; 2-byte Folded Reload
	ldd	r25, Y+2                        ; 2-byte Folded Reload
	movw	r18, r24
	subi	r18, 184
	sbci	r19, 255
	std	Y+8, r19                        ; 2-byte Folded Spill
	std	Y+7, r18                        ; 2-byte Folded Spill
	ldi	r30, lo8(p521_sc_n)
	ldi	r31, hi8(p521_sc_n)
	mov	r13, r1
	movw	r4, r6
	movw	r10, r6
	movw	r8, r6
	ldi	r22, 0
	ldi	r23, 0
.LBB2_3:                                ; =>This Inner Loop Header: Depth=1
	std	Y+24, r31                       ; 2-byte Folded Spill
	std	Y+23, r30                       ; 2-byte Folded Spill
	ld	r2, Z
	ldd	r3, Z+1
	ldd	r14, Z+2
	ldd	r15, Z+3
	movw	r20, r30
	add	r2, r4
	adc	r3, r5
	adc	r14, r10
	adc	r15, r11
	adc	r8, r22
	adc	r9, r23
	adc	r6, r22
	adc	r7, r23
	movw	r26, r16
	movw	r30, r26
	ld	r4, Z
	ldd	r5, Z+1
	ldd	r18, Z+2
	ldd	r19, Z+3
	movw	r10, r4
	sub	r10, r2
	sbc	r11, r3
	movw	r2, r18
	sbc	r2, r14
	sbc	r3, r15
	movw	r16, r22
	sbc	r16, r8
	sbc	r17, r9
	movw	r16, r22
	sbc	r16, r6
	sbc	r17, r7
	ldd	r14, Y+17                       ; 2-byte Folded Reload
	ldd	r15, Y+18                       ; 2-byte Folded Reload
	and	r10, r14
	and	r11, r15
	ldd	r14, Y+21                       ; 2-byte Folded Reload
	ldd	r15, Y+22                       ; 2-byte Folded Reload
	and	r4, r14
	and	r5, r15
	or	r4, r10
	or	r5, r11
	ldd	r10, Z+6
	ldd	r11, Z+7
	ldd	r14, Z+4
	ldd	r15, Z+5
	movw	r30, r24
	std	Z+1, r5
	st	Z, r4
	movw	r4, r30
	ldd	r30, Y+15                       ; 2-byte Folded Reload
	ldd	r31, Y+16                       ; 2-byte Folded Reload
	and	r2, r30
	and	r3, r31
	ldd	r30, Y+19                       ; 2-byte Folded Reload
	ldd	r31, Y+20                       ; 2-byte Folded Reload
	and	r18, r30
	and	r19, r31
	or	r18, r2
	or	r19, r3
	movw	r30, r4
	std	Z+3, r19
	std	Z+2, r18
	lsl	r17
	sbc	r18, r18
	mov	r19, r18
	movw	r30, r20
	ldd	r6, Z+4
	ldd	r7, Z+5
	ldd	r16, Z+6
	ldd	r17, Z+7
	movw	r8, r14
	sub	r8, r6
	sbc	r9, r7
	movw	r6, r10
	sbc	r6, r16
	sbc	r7, r17
	movw	r16, r22
	sbci	r16, 0
	sbci	r17, 0
	movw	r20, r22
	sbci	r20, 0
	sbci	r21, 0
	add	r8, r18
	adc	r9, r19
	adc	r6, r18
	adc	r7, r19
	adc	r16, r18
	adc	r17, r19
	adc	r20, r18
	adc	r21, r19
	ldd	r18, Y+13                       ; 2-byte Folded Reload
	ldd	r19, Y+14                       ; 2-byte Folded Reload
	and	r8, r18
	and	r9, r19
	ldd	r18, Y+9                        ; 2-byte Folded Reload
	ldd	r19, Y+10                       ; 2-byte Folded Reload
	and	r14, r18
	and	r15, r19
	or	r14, r8
	or	r15, r9
	movw	r30, r4
	std	Z+5, r15
	std	Z+4, r14
	ldd	r18, Y+11                       ; 2-byte Folded Reload
	ldd	r19, Y+12                       ; 2-byte Folded Reload
	and	r6, r18
	and	r7, r19
	ldd	r18, Y+5                        ; 2-byte Folded Reload
	ldd	r19, Y+6                        ; 2-byte Folded Reload
	and	r10, r18
	and	r11, r19
	or	r10, r6
	or	r11, r7
	std	Z+7, r11
	std	Z+6, r10
	lsl	r21
	ldd	r30, Y+23                       ; 2-byte Folded Reload
	ldd	r31, Y+24                       ; 2-byte Folded Reload
	mov	r12, r13
	rol	r12
	mov	r10, r13
	mov	r11, r13
	adiw	r26, 8
	movw	r16, r26
	adiw	r30, 8
	adiw	r24, 8
	ldd	r18, Y+7                        ; 2-byte Folded Reload
	ldd	r19, Y+8                        ; 2-byte Folded Reload
	cp	r24, r18
	cpc	r25, r19
	movw	r4, r12
	movw	r8, r22
	movw	r6, r22
	breq	.LBB2_4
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
	subi	r28, 158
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
