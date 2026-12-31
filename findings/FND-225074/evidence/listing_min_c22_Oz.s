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
	sbiw	r28, 32
	in	r0, 63
	cli
	out	62, r29
	out	63, r0
	out	61, r28
	ldi	r18, 0
	ldi	r19, 0
	std	Y+32, r19
	std	Y+31, r18
	std	Y+30, r19
	std	Y+29, r18
	std	Y+28, r19
	std	Y+27, r18
	std	Y+26, r19
	std	Y+25, r18
	ldi	r18, lo8(p521_sc_n)
	ldi	r19, hi8(p521_sc_n)
	movw	r8, r18
	ldi	r30, 9
	ldi	r31, 0
	movw	r18, r28
	subi	r18, 239
	sbci	r19, 255
	movw	r4, r18
	movw	r18, r28
	subi	r18, 231
	sbci	r19, 255
	movw	r2, r18
.LBB1_1:                                ; =>This Inner Loop Header: Depth=1
	cp	r30, r1
	cpc	r31, r1
	brne	.LBB1_2
	rjmp	.LBB1_3
.LBB1_2:                                ;   in Loop: Header=BB1_1 Depth=1
	movw	r10, r24
	movw	r6, r30
	movw	r30, r10
	ldd	r20, Z+6
	ldd	r21, Z+7
	ldd	r18, Z+4
	ldd	r19, Z+5
	ldd	r16, Z+2
	ldd	r17, Z+3
	ld	r14, Z
	ldd	r15, Z+1
	ldd	r24, Y+25
	ldd	r25, Y+26
	ldd	r22, Y+27
	ldd	r23, Y+28
	ldd	r26, Y+29
	ldd	r27, Y+30
	ldd	r12, Y+31
	ldd	r13, Y+32
	std	Y+16, r13
	std	Y+15, r12
	std	Y+14, r27
	std	Y+13, r26
	std	Y+12, r23
	std	Y+11, r22
	std	Y+10, r25
	std	Y+9, r24
	movw	r30, r8
	ldd	r24, Z+6
	ldd	r25, Z+7
	std	Y+8, r25
	std	Y+7, r24
	ldd	r24, Z+4
	ldd	r25, Z+5
	std	Y+6, r25
	std	Y+5, r24
	ldd	r24, Z+2
	ldd	r25, Z+3
	std	Y+4, r25
	std	Y+3, r24
	ld	r24, Z
	ldd	r25, Z+1
	std	Y+2, r25
	std	Y+1, r24
	movw	r24, r4
	movw	r22, r2
	call	p521_u64_subb
	movw	r30, r6
	movw	r24, r10
	sbiw	r30, 1
	movw	r26, r8
	adiw	r26, 8
	movw	r8, r26
	adiw	r24, 8
	rjmp	.LBB1_1
.LBB1_3:
	ldd	r18, Y+25
	ldd	r19, Y+26
	ldi	r24, 1
	ldi	r25, 0
	sub	r24, r18
	sbc	r25, r19
	adiw	r28, 32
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
	subi	r28, 124
	sbci	r29, 0
	in	r0, 63
	cli
	out	62, r29
	out	63, r0
	out	61, r28
	movw	r2, r20
	std	Y+32, r25                       ; 2-byte Folded Spill
	std	Y+31, r24                       ; 2-byte Folded Spill
	ldi	r16, 0
	ldi	r17, 0
	movw	r24, r28
	adiw	r24, 35
	std	Y+30, r25                       ; 2-byte Folded Spill
	std	Y+29, r24                       ; 2-byte Folded Spill
	ldi	r24, 9
	ldi	r25, 0
	std	Y+34, r25                       ; 2-byte Folded Spill
	std	Y+33, r24                       ; 2-byte Folded Spill
	movw	r18, r16
	movw	r20, r16
	movw	r6, r16
.LBB2_1:                                ; =>This Inner Loop Header: Depth=1
	ldd	r24, Y+33                       ; 2-byte Folded Reload
	ldd	r25, Y+34                       ; 2-byte Folded Reload
	cp	r24, r1
	cpc	r25, r1
	brne	.LBB2_2
	rjmp	.LBB2_3
.LBB2_2:                                ;   in Loop: Header=BB2_1 Depth=1
	movw	r30, r22
	ld	r14, Z
	ldd	r15, Z+1
	ldd	r12, Z+2
	ldd	r13, Z+3
	movw	r24, r30
	add	r14, r18
	adc	r15, r19
	adc	r12, r20
	adc	r13, r21
	ldi	r18, 0
	ldi	r19, 0
	movw	r4, r18
	adc	r6, r4
	adc	r7, r5
	adc	r16, r4
	adc	r17, r5
	movw	r30, r2
	ld	r18, Z
	ldd	r19, Z+1
	ldd	r20, Z+2
	ldd	r21, Z+3
	add	r18, r14
	adc	r19, r15
	adc	r20, r12
	adc	r21, r13
	adc	r6, r4
	adc	r7, r5
	adc	r16, r4
	adc	r17, r5
	ldd	r14, Z+6
	ldd	r15, Z+7
	ldd	r12, Z+4
	ldd	r13, Z+5
	movw	r30, r24
	ldd	r10, Z+6
	ldd	r11, Z+7
	ldd	r8, Z+4
	ldd	r9, Z+5
	ldd	r26, Y+29                       ; 2-byte Folded Reload
	ldd	r27, Y+30                       ; 2-byte Folded Reload
	movw	r30, r26
	std	Z+1, r19
	st	Z, r18
	std	Z+3, r21
	std	Z+2, r20
	add	r8, r12
	adc	r9, r13
	adc	r10, r14
	adc	r11, r15
	movw	r18, r4
	rol	r18
	rol	r19
	movw	r20, r4
	rol	r20
	rol	r21
	add	r8, r6
	adc	r9, r7
	adc	r10, r16
	adc	r11, r17
	adc	r18, r4
	adc	r19, r5
	adc	r20, r4
	adc	r21, r5
	std	Z+5, r9
	std	Z+4, r8
	std	Z+7, r11
	std	Z+6, r10
	movw	r24, r2
	ldd	r30, Y+33                       ; 2-byte Folded Reload
	ldd	r31, Y+34                       ; 2-byte Folded Reload
	sbiw	r30, 1
	std	Y+34, r31                       ; 2-byte Folded Spill
	std	Y+33, r30                       ; 2-byte Folded Spill
	adiw	r24, 8
	movw	r2, r24
	movw	r24, r22
	adiw	r24, 8
	movw	r22, r24
	adiw	r26, 8
	std	Y+30, r27                       ; 2-byte Folded Spill
	std	Y+29, r26                       ; 2-byte Folded Spill
	movw	r6, r4
	movw	r16, r4
	rjmp	.LBB2_1
.LBB2_3:
	movw	r24, r28
	adiw	r24, 35
	movw	r16, r24
	call	p521_sc_gte_n
	std	Y+18, r25                       ; 2-byte Folded Spill
	std	Y+17, r24                       ; 2-byte Folded Spill
	in	r0, 63
	adiw	r28, 61
	std	Y+63, r25
	std	Y+62, r24
	sbiw	r28, 61
	out	63, r0
	in	r0, 63
	adiw	r28, 61
	ldd	r18, Y+62
	ldd	r19, Y+63
	sbiw	r28, 61
	out	63, r0
	ldi	r24, 0
	ldi	r25, 0
	movw	r2, r24
	in	r0, 63
	adiw	r28, 59
	std	Y+63, r3
	std	Y+62, r2
	sbiw	r28, 59
	out	63, r0
	in	r0, 63
	adiw	r28, 57
	std	Y+63, r3
	std	Y+62, r2
	sbiw	r28, 57
	out	63, r0
	in	r0, 63
	adiw	r28, 55
	std	Y+63, r3
	std	Y+62, r2
	sbiw	r28, 55
	out	63, r0
	in	r0, 63
	adiw	r28, 53
	std	Y+63, r3
	std	Y+62, r2
	sbiw	r28, 53
	out	63, r0
	movw	r20, r18
	lsl	r21
	sbc	r21, r21
	mov	r20, r21
	mov	r24, r21
	lsl	r24
	sbc	r24, r24
	mov	r25, r24
	movw	r22, r2
	sub	r22, r18
	sbc	r23, r19
	std	Y+30, r23                       ; 2-byte Folded Spill
	std	Y+29, r22                       ; 2-byte Folded Spill
	movw	r22, r2
	sbc	r22, r20
	sbc	r23, r21
	std	Y+28, r23                       ; 2-byte Folded Spill
	std	Y+27, r22                       ; 2-byte Folded Spill
	movw	r22, r2
	sbc	r22, r24
	sbc	r23, r25
	std	Y+26, r23                       ; 2-byte Folded Spill
	std	Y+25, r22                       ; 2-byte Folded Spill
	sbc	r2, r24
	sbc	r3, r25
	std	Y+34, r3                        ; 2-byte Folded Spill
	std	Y+33, r2                        ; 2-byte Folded Spill
	subi	r18, 1
	sbci	r19, 0
	std	Y+24, r19                       ; 2-byte Folded Spill
	std	Y+23, r18                       ; 2-byte Folded Spill
	sbci	r20, 0
	sbci	r21, 0
	std	Y+22, r21                       ; 2-byte Folded Spill
	std	Y+21, r20                       ; 2-byte Folded Spill
	movw	r18, r24
	sbci	r18, 0
	sbci	r19, 0
	std	Y+20, r19                       ; 2-byte Folded Spill
	std	Y+19, r18                       ; 2-byte Folded Spill
	sbci	r24, 0
	sbci	r25, 0
	movw	r4, r24
	ldi	r26, lo8(p521_sc_n)
	ldi	r27, hi8(p521_sc_n)
	ldi	r24, 9
	ldi	r25, 0
.LBB2_4:                                ; =>This Inner Loop Header: Depth=1
	cp	r24, r1
	cpc	r25, r1
	brne	.LBB2_5
	rjmp	.LBB2_6
.LBB2_5:                                ;   in Loop: Header=BB2_4 Depth=1
	movw	r6, r16
	movw	r30, r6
	ldd	r10, Z+6
	ldd	r11, Z+7
	ldd	r8, Z+4
	ldd	r9, Z+5
	ldd	r16, Z+2
	ldd	r17, Z+3
	ld	r14, Z
	ldd	r15, Z+1
	movw	r2, r24
	in	r0, 63
	adiw	r28, 53
	ldd	r24, Y+62
	ldd	r25, Y+63
	sbiw	r28, 53
	out	63, r0
	in	r0, 63
	adiw	r28, 55
	ldd	r18, Y+62
	ldd	r19, Y+63
	sbiw	r28, 55
	out	63, r0
	in	r0, 63
	adiw	r28, 57
	ldd	r20, Y+62
	ldd	r21, Y+63
	sbiw	r28, 57
	out	63, r0
	in	r0, 63
	adiw	r28, 59
	ldd	r22, Y+62
	ldd	r23, Y+63
	sbiw	r28, 59
	out	63, r0
	std	Y+16, r23
	std	Y+15, r22
	std	Y+14, r21
	std	Y+13, r20
	std	Y+12, r19
	std	Y+11, r18
	std	Y+10, r25
	std	Y+9, r24
	movw	r30, r26
	ldd	r24, Z+6
	ldd	r25, Z+7
	std	Y+8, r25
	std	Y+7, r24
	ldd	r24, Z+4
	ldd	r25, Z+5
	std	Y+6, r25
	std	Y+5, r24
	ldd	r24, Z+2
	ldd	r25, Z+3
	std	Y+4, r25
	std	Y+3, r24
	ld	r24, Z
	ldd	r25, Z+1
	std	Y+2, r25
	std	Y+1, r24
	movw	r24, r28
	subi	r24, 149
	sbci	r25, 255
	movw	r22, r28
	subi	r22, 141
	sbci	r23, 255
	movw	r18, r8
	movw	r20, r10
	movw	r12, r26
	call	p521_u64_subb
	ldd	r24, Y+19                       ; 2-byte Folded Reload
	ldd	r25, Y+20                       ; 2-byte Folded Reload
	and	r8, r24
	and	r9, r25
	in	r0, 63
	adiw	r28, 49
	ldd	r24, Y+62
	ldd	r25, Y+63
	sbiw	r28, 49
	out	63, r0
	ldd	r18, Y+25                       ; 2-byte Folded Reload
	ldd	r19, Y+26                       ; 2-byte Folded Reload
	and	r24, r18
	and	r25, r19
	or	r24, r8
	or	r25, r9
	in	r0, 63
	adiw	r28, 47
	ldd	r18, Y+62
	ldd	r19, Y+63
	sbiw	r28, 47
	out	63, r0
	in	r0, 63
	adiw	r28, 45
	ldd	r20, Y+62
	ldd	r21, Y+63
	sbiw	r28, 45
	out	63, r0
	in	r0, 63
	adiw	r28, 51
	ldd	r22, Y+62
	ldd	r23, Y+63
	sbiw	r28, 51
	out	63, r0
	ldd	r26, Y+31                       ; 2-byte Folded Reload
	ldd	r27, Y+32                       ; 2-byte Folded Reload
	movw	r30, r26
	std	Z+5, r25
	std	Z+4, r24
	movw	r24, r4
	and	r10, r24
	and	r11, r25
	ldd	r24, Y+33                       ; 2-byte Folded Reload
	ldd	r25, Y+34                       ; 2-byte Folded Reload
	and	r22, r24
	and	r23, r25
	or	r22, r10
	or	r23, r11
	std	Z+7, r23
	std	Z+6, r22
	ldd	r24, Y+23                       ; 2-byte Folded Reload
	ldd	r25, Y+24                       ; 2-byte Folded Reload
	and	r14, r24
	and	r15, r25
	ldd	r24, Y+29                       ; 2-byte Folded Reload
	ldd	r25, Y+30                       ; 2-byte Folded Reload
	and	r20, r24
	and	r21, r25
	or	r20, r14
	or	r21, r15
	std	Z+1, r21
	st	Z, r20
	ldd	r24, Y+21                       ; 2-byte Folded Reload
	ldd	r25, Y+22                       ; 2-byte Folded Reload
	and	r16, r24
	and	r17, r25
	ldd	r24, Y+27                       ; 2-byte Folded Reload
	ldd	r25, Y+28                       ; 2-byte Folded Reload
	and	r18, r24
	and	r19, r25
	movw	r24, r2
	or	r18, r16
	or	r19, r17
	std	Z+3, r19
	std	Z+2, r18
	sbiw	r24, 1
	adiw	r26, 8
	std	Y+32, r27                       ; 2-byte Folded Spill
	std	Y+31, r26                       ; 2-byte Folded Spill
	movw	r26, r12
	adiw	r26, 8
	movw	r30, r6
	adiw	r30, 8
	movw	r16, r30
	rjmp	.LBB2_4
.LBB2_6:
	movw	r16, r28
	subi	r16, 221
	sbci	r17, 255
	ldi	r22, 0
	ldi	r23, 0
	ldi	r20, 72
	ldi	r21, 0
	movw	r24, r16
	call	memset
	;APP
	;NO_APP
	ldd	r24, Y+17                       ; 2-byte Folded Reload
	ldd	r25, Y+18                       ; 2-byte Folded Reload
	subi	r28, 132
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
	ldd	r30, Y+21
	ldd	r31, Y+22
	ldd	r12, Y+29
	ldd	r13, Y+30
	ldd	r10, Y+23
	ldd	r11, Y+24
	ldd	r8, Y+31
	ldd	r9, Y+32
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
