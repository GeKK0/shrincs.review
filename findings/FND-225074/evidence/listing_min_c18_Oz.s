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
	push	r28
	push	r29
	in	r28, 61
	in	r29, 62
	sbiw	r28, 38
	in	r0, 63
	cli
	out	62, r29
	out	63, r0
	out	61, r28
	movw	r12, r24
	ldi	r24, 0
	ldi	r25, 0
	std	Y+32, r25
	std	Y+31, r24
	std	Y+30, r25
	std	Y+29, r24
	std	Y+28, r25
	std	Y+27, r24
	std	Y+26, r25
	std	Y+25, r24
	movw	r18, r28
	subi	r18, 239
	sbci	r19, 255
	movw	r6, r18
	movw	r18, r28
	subi	r18, 231
	sbci	r19, 255
	movw	r4, r18
.LBB1_1:                                ; =>This Inner Loop Header: Depth=1
	cpi	r24, 9
	cpc	r25, r1
	brlo	.LBB1_2
	rjmp	.LBB1_3
.LBB1_2:                                ;   in Loop: Header=BB1_1 Depth=1
	movw	r8, r24
	lsl	r24
	rol	r25
	lsl	r24
	rol	r25
	lsl	r24
	rol	r25
	movw	r30, r12
	add	r30, r24
	adc	r31, r25
	ldd	r20, Z+6
	ldd	r21, Z+7
	ldd	r18, Z+4
	ldd	r19, Z+5
	ldd	r16, Z+2
	ldd	r17, Z+3
	ld	r14, Z
	ldd	r15, Z+1
	ldd	r22, Y+25
	ldd	r23, Y+26
	ldd	r30, Y+27
	ldd	r31, Y+28
	ldd	r26, Y+29
	ldd	r27, Y+30
	ldd	r10, Y+31
	ldd	r11, Y+32
	std	Y+16, r11
	std	Y+15, r10
	std	Y+14, r27
	std	Y+13, r26
	std	Y+12, r31
	std	Y+11, r30
	std	Y+10, r23
	std	Y+9, r22
	movw	r30, r24
	subi	r30, lo8(-(p521_sc_n+6))
	sbci	r31, hi8(-(p521_sc_n+6))
	ld	r22, Z
	ldd	r23, Z+1
	std	Y+8, r23
	std	Y+7, r22
	movw	r30, r24
	subi	r30, lo8(-(p521_sc_n+4))
	sbci	r31, hi8(-(p521_sc_n+4))
	ld	r22, Z
	ldd	r23, Z+1
	std	Y+6, r23
	std	Y+5, r22
	movw	r30, r24
	subi	r30, lo8(-(p521_sc_n+2))
	sbci	r31, hi8(-(p521_sc_n+2))
	ld	r22, Z
	ldd	r23, Z+1
	std	Y+4, r23
	std	Y+3, r22
	subi	r24, lo8(-(p521_sc_n))
	sbci	r25, hi8(-(p521_sc_n))
	movw	r30, r24
	ld	r24, Z
	ldd	r25, Z+1
	std	Y+2, r25
	std	Y+1, r24
	movw	r24, r6
	movw	r22, r4
	call	p521_u64_subb
	movw	r24, r8
	adiw	r24, 1
	rjmp	.LBB1_1
.LBB1_3:
	ldd	r18, Y+25
	ldd	r19, Y+26
	ldi	r24, 1
	ldi	r25, 0
	sub	r24, r18
	sbc	r25, r19
	adiw	r28, 38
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
	subi	r28, 132
	sbci	r29, 0
	in	r0, 63
	cli
	out	62, r29
	out	63, r0
	out	61, r28
	std	Y+38, r21                       ; 2-byte Folded Spill
	std	Y+37, r20                       ; 2-byte Folded Spill
	std	Y+40, r25                       ; 2-byte Folded Spill
	std	Y+39, r24                       ; 2-byte Folded Spill
	ldi	r24, 0
	ldi	r25, 0
	movw	r20, r28
	subi	r20, 215
	sbci	r21, 255
	movw	r16, r24
	movw	r14, r24
	movw	r18, r24
.LBB2_1:                                ; =>This Inner Loop Header: Depth=1
	cpi	r24, 9
	cpc	r25, r1
	brlo	.LBB2_2
	rjmp	.LBB2_3
.LBB2_2:                                ;   in Loop: Header=BB2_1 Depth=1
	movw	r26, r24
	lsl	r26
	rol	r27
	lsl	r26
	rol	r27
	lsl	r26
	rol	r27
	movw	r30, r22
	add	r30, r26
	adc	r31, r27
	ld	r8, Z
	ldd	r9, Z+1
	ldd	r6, Z+2
	ldd	r7, Z+3
	movw	r12, r30
	add	r8, r16
	adc	r9, r17
	adc	r6, r14
	adc	r7, r15
	movw	r4, r18
	ldi	r30, 0
	ldi	r31, 0
	movw	r10, r30
	adc	r4, r10
	adc	r5, r11
	adc	r18, r10
	adc	r19, r11
	ldd	r30, Y+37                       ; 2-byte Folded Reload
	ldd	r31, Y+38                       ; 2-byte Folded Reload
	add	r30, r26
	adc	r31, r27
	ld	r16, Z
	ldd	r17, Z+1
	ldd	r14, Z+2
	ldd	r15, Z+3
	add	r16, r8
	adc	r17, r9
	adc	r14, r6
	adc	r15, r7
	adc	r4, r10
	adc	r5, r11
	adc	r18, r10
	adc	r19, r11
	ldd	r8, Z+6
	ldd	r9, Z+7
	ldd	r6, Z+4
	ldd	r7, Z+5
	movw	r30, r12
	ldd	r12, Z+6
	ldd	r13, Z+7
	ldd	r2, Z+4
	ldd	r3, Z+5
	add	r26, r20
	adc	r27, r21
	movw	r30, r26
	std	Z+1, r17
	st	Z, r16
	ori	r30, 2
	std	Z+1, r15
	st	Z, r14
	add	r2, r6
	adc	r3, r7
	adc	r12, r8
	adc	r13, r9
	movw	r16, r10
	rol	r16
	rol	r17
	movw	r14, r10
	rol	r14
	rol	r15
	add	r2, r4
	adc	r3, r5
	adc	r12, r18
	adc	r13, r19
	adc	r16, r10
	adc	r17, r11
	adc	r14, r10
	adc	r15, r11
	movw	r30, r26
	ori	r30, 4
	std	Z+1, r3
	st	Z, r2
	ori	r26, 6
	movw	r30, r26
	std	Z+1, r13
	st	Z, r12
	adiw	r24, 1
	movw	r18, r10
	rjmp	.LBB2_1
.LBB2_3:
	movw	r24, r28
	adiw	r24, 41
	std	Y+38, r25                       ; 2-byte Folded Spill
	std	Y+37, r24                       ; 2-byte Folded Spill
	call	p521_sc_gte_n
	std	Y+24, r25                       ; 2-byte Folded Spill
	std	Y+23, r24                       ; 2-byte Folded Spill
	in	r0, 63
	subi	r28, 187
	sbci	r29, 255
	std	Y+63, r25
	std	Y+62, r24
	subi	r28, 69
	sbci	r29, 0
	out	63, r0
	in	r0, 63
	subi	r28, 187
	sbci	r29, 255
	ldd	r20, Y+62
	ldd	r21, Y+63
	subi	r28, 69
	sbci	r29, 0
	out	63, r0
	ldi	r24, 0
	ldi	r25, 0
	movw	r18, r24
	in	r0, 63
	subi	r28, 191
	sbci	r29, 255
	std	Y+63, r19
	std	Y+62, r18
	subi	r28, 65
	sbci	r29, 0
	out	63, r0
	in	r0, 63
	adiw	r28, 63
	std	Y+63, r19
	std	Y+62, r18
	sbiw	r28, 63
	out	63, r0
	in	r0, 63
	adiw	r28, 61
	std	Y+63, r19
	std	Y+62, r18
	sbiw	r28, 61
	out	63, r0
	in	r0, 63
	adiw	r28, 59
	std	Y+63, r19
	std	Y+62, r18
	sbiw	r28, 59
	out	63, r0
	movw	r22, r20
	lsl	r23
	sbc	r23, r23
	mov	r22, r23
	mov	r24, r23
	lsl	r24
	movw	r24, r18
	sbc	r18, r18
	mov	r19, r18
	movw	r30, r24
	sub	r30, r20
	sbc	r31, r21
	std	Y+34, r31                       ; 2-byte Folded Spill
	std	Y+33, r30                       ; 2-byte Folded Spill
	movw	r30, r24
	sbc	r30, r22
	sbc	r31, r23
	std	Y+32, r31                       ; 2-byte Folded Spill
	std	Y+31, r30                       ; 2-byte Folded Spill
	movw	r30, r24
	sbc	r30, r18
	sbc	r31, r19
	std	Y+30, r31                       ; 2-byte Folded Spill
	std	Y+29, r30                       ; 2-byte Folded Spill
	movw	r30, r24
	sbc	r30, r18
	sbc	r31, r19
	std	Y+28, r31                       ; 2-byte Folded Spill
	std	Y+27, r30                       ; 2-byte Folded Spill
	subi	r20, 1
	sbci	r21, 0
	std	Y+36, r21                       ; 2-byte Folded Spill
	std	Y+35, r20                       ; 2-byte Folded Spill
	sbci	r22, 0
	sbci	r23, 0
	std	Y+26, r23                       ; 2-byte Folded Spill
	std	Y+25, r22                       ; 2-byte Folded Spill
	movw	r20, r18
	sbci	r20, 0
	sbci	r21, 0
	movw	r2, r20
	sbci	r18, 0
	sbci	r19, 0
	movw	r10, r18
.LBB2_4:                                ; =>This Inner Loop Header: Depth=1
	cpi	r24, 9
	cpc	r25, r1
	brlo	.LBB2_5
	rjmp	.LBB2_6
.LBB2_5:                                ;   in Loop: Header=BB2_4 Depth=1
	movw	r4, r24
	lsl	r4
	rol	r5
	lsl	r4
	rol	r5
	lsl	r4
	rol	r5
	movw	r12, r24
	ldd	r24, Y+37                       ; 2-byte Folded Reload
	ldd	r25, Y+38                       ; 2-byte Folded Reload
	add	r24, r4
	adc	r25, r5
	movw	r30, r24
	ld	r14, Z
	ldd	r15, Z+1
	movw	r18, r24
	ori	r18, 6
	movw	r30, r18
	ld	r8, Z
	ldd	r9, Z+1
	movw	r18, r24
	ori	r18, 4
	movw	r30, r18
	ld	r6, Z
	ldd	r7, Z+1
	ori	r24, 2
	movw	r30, r24
	ld	r16, Z
	ldd	r17, Z+1
	in	r0, 63
	adiw	r28, 59
	ldd	r24, Y+62
	ldd	r25, Y+63
	sbiw	r28, 59
	out	63, r0
	in	r0, 63
	adiw	r28, 61
	ldd	r18, Y+62
	ldd	r19, Y+63
	sbiw	r28, 61
	out	63, r0
	in	r0, 63
	adiw	r28, 63
	ldd	r20, Y+62
	ldd	r21, Y+63
	sbiw	r28, 63
	out	63, r0
	in	r0, 63
	subi	r28, 191
	sbci	r29, 255
	ldd	r22, Y+62
	ldd	r23, Y+63
	subi	r28, 65
	sbci	r29, 0
	out	63, r0
	std	Y+16, r23
	std	Y+15, r22
	std	Y+14, r21
	std	Y+13, r20
	std	Y+12, r19
	std	Y+11, r18
	std	Y+10, r25
	std	Y+9, r24
	movw	r24, r4
	subi	r24, lo8(-(p521_sc_n+6))
	sbci	r25, hi8(-(p521_sc_n+6))
	movw	r30, r24
	ld	r24, Z
	ldd	r25, Z+1
	std	Y+8, r25
	std	Y+7, r24
	movw	r24, r4
	subi	r24, lo8(-(p521_sc_n+4))
	sbci	r25, hi8(-(p521_sc_n+4))
	movw	r30, r24
	ld	r24, Z
	ldd	r25, Z+1
	std	Y+6, r25
	std	Y+5, r24
	movw	r24, r4
	subi	r24, lo8(-(p521_sc_n+2))
	sbci	r25, hi8(-(p521_sc_n+2))
	movw	r30, r24
	ld	r24, Z
	ldd	r25, Z+1
	std	Y+4, r25
	std	Y+3, r24
	movw	r24, r4
	subi	r24, lo8(-(p521_sc_n))
	sbci	r25, hi8(-(p521_sc_n))
	movw	r30, r24
	ld	r24, Z
	ldd	r25, Z+1
	std	Y+2, r25
	std	Y+1, r24
	movw	r24, r28
	subi	r24, 143
	sbci	r25, 255
	movw	r22, r28
	subi	r22, 135
	sbci	r23, 255
	movw	r18, r6
	movw	r20, r8
	call	p521_u64_subb
	movw	r24, r2
	and	r6, r24
	and	r7, r25
	in	r0, 63
	adiw	r28, 55
	ldd	r24, Y+62
	ldd	r25, Y+63
	sbiw	r28, 55
	out	63, r0
	ldd	r18, Y+29                       ; 2-byte Folded Reload
	ldd	r19, Y+30                       ; 2-byte Folded Reload
	and	r24, r18
	and	r25, r19
	or	r24, r6
	or	r25, r7
	ldd	r18, Y+39                       ; 2-byte Folded Reload
	ldd	r19, Y+40                       ; 2-byte Folded Reload
	add	r4, r18
	adc	r5, r19
	in	r0, 63
	adiw	r28, 53
	ldd	r18, Y+62
	ldd	r19, Y+63
	sbiw	r28, 53
	out	63, r0
	in	r0, 63
	adiw	r28, 51
	ldd	r20, Y+62
	ldd	r21, Y+63
	sbiw	r28, 51
	out	63, r0
	in	r0, 63
	adiw	r28, 57
	ldd	r22, Y+62
	ldd	r23, Y+63
	sbiw	r28, 57
	out	63, r0
	movw	r30, r4
	std	Z+5, r25
	std	Z+4, r24
	movw	r24, r12
	movw	r26, r10
	and	r8, r26
	and	r9, r27
	ldd	r26, Y+27                       ; 2-byte Folded Reload
	ldd	r27, Y+28                       ; 2-byte Folded Reload
	and	r22, r26
	and	r23, r27
	or	r22, r8
	or	r23, r9
	std	Z+7, r23
	std	Z+6, r22
	ldd	r22, Y+35                       ; 2-byte Folded Reload
	ldd	r23, Y+36                       ; 2-byte Folded Reload
	and	r14, r22
	and	r15, r23
	ldd	r22, Y+33                       ; 2-byte Folded Reload
	ldd	r23, Y+34                       ; 2-byte Folded Reload
	and	r20, r22
	and	r21, r23
	or	r20, r14
	or	r21, r15
	std	Z+1, r21
	st	Z, r20
	ldd	r20, Y+25                       ; 2-byte Folded Reload
	ldd	r21, Y+26                       ; 2-byte Folded Reload
	and	r16, r20
	and	r17, r21
	ldd	r20, Y+31                       ; 2-byte Folded Reload
	ldd	r21, Y+32                       ; 2-byte Folded Reload
	and	r18, r20
	and	r19, r21
	or	r18, r16
	or	r19, r17
	std	Z+3, r19
	std	Z+2, r18
	adiw	r24, 1
	rjmp	.LBB2_4
.LBB2_6:
	movw	r16, r28
	subi	r16, 215
	sbci	r17, 255
	ldi	r22, 0
	ldi	r23, 0
	ldi	r20, 72
	ldi	r21, 0
	movw	r24, r16
	call	memset
	;APP
	;NO_APP
	ldd	r24, Y+23                       ; 2-byte Folded Reload
	ldd	r25, Y+24                       ; 2-byte Folded Reload
	subi	r28, 124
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
	.p2align	1                               ; -- Begin function p521_u64_subb
	.type	p521_u64_subb,@function
p521_u64_subb:                          ; @p521_u64_subb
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
	movw	r2, r22
	ldd	r30, Y+29
	ldd	r31, Y+30
	ldd	r12, Y+21
	ldd	r13, Y+22
	ldd	r10, Y+31
	ldd	r11, Y+32
	ldd	r8, Y+23
	ldd	r9, Y+24
	ldd	r6, Y+33
	ldd	r7, Y+34
	ldi	r22, 0
	ldi	r23, 0
	ldd	r4, Y+35
	ldd	r5, Y+36
	add	r12, r30
	adc	r13, r31
	adc	r8, r10
	adc	r9, r11
	adc	r6, r22
	adc	r7, r23
	adc	r4, r22
	adc	r5, r23
	sub	r14, r12
	sbc	r15, r13
	sbc	r16, r8
	sbc	r17, r9
	movw	r30, r22
	sbc	r30, r6
	sbc	r31, r7
	movw	r12, r22
	sbc	r12, r4
	sbc	r13, r5
	movw	r30, r24
	std	Z+3, r17
	std	Z+2, r16
	std	Z+1, r15
	st	Z, r14
	lsl	r13
	sbc	r16, r16
	mov	r17, r16
	ldd	r24, Y+25
	ldd	r25, Y+26
	ldd	r14, Y+27
	ldd	r15, Y+28
	sub	r18, r24
	sbc	r19, r25
	sbc	r20, r14
	sbc	r21, r15
	movw	r26, r22
	sbci	r26, 0
	sbci	r27, 0
	movw	r24, r22
	sbci	r24, 0
	sbci	r25, 0
	add	r18, r16
	adc	r19, r17
	adc	r20, r16
	adc	r21, r17
	adc	r26, r16
	adc	r27, r17
	adc	r24, r16
	adc	r25, r17
	std	Z+7, r21
	std	Z+6, r20
	std	Z+5, r19
	std	Z+4, r18
	movw	r30, r2
	std	Z+5, r23
	std	Z+4, r22
	std	Z+7, r23
	std	Z+6, r22
	lsl	r25
	mov	r24, r1
	rol	r24
	mov	r25, r1
	mov	r18, r1
	mov	r19, r1
	std	Z+1, r25
	st	Z, r24
	std	Z+3, r19
	std	Z+2, r18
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
.Lfunc_end3:
	.size	p521_u64_subb, .Lfunc_end3-p521_u64_subb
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
