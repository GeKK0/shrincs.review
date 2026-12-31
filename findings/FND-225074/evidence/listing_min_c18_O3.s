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
	push	r12
	push	r13
	push	r14
	push	r15
	push	r16
	push	r17
	movw	r30, r24
	ldd	r22, Z+2
	ldd	r23, Z+3
	ld	r26, Z
	ldd	r27, Z+1
	ldi	r18, 100
	ldi	r30, 56
	ldi	r31, 145
	ldi	r20, 0
	ldi	r21, 0
	cpi	r26, 9
	cpc	r27, r18
	cpc	r22, r30
	cpc	r23, r31
	cpc	r20, r20
	cpc	r21, r21
	cpc	r20, r20
	cpc	r21, r21
	ldi	r22, 1
	brlo	.LBB0_2
; %bb.1:
	mov	r22, r1
.LBB0_2:
	andi	r22, 1
	andi	r23, 0
	movw	r30, r24
	ldd	r26, Z+4
	ldd	r27, Z+5
	ldd	r16, Z+6
	ldd	r17, Z+7
	sub	r26, r22
	sbc	r27, r23
	sbci	r16, 0
	sbci	r17, 0
	movw	r22, r20
	sbci	r22, 0
	sbci	r23, 0
	movw	r18, r20
	sbci	r18, 0
	sbci	r19, 0
	subi	r26, 30
	sbci	r27, 183
	sbci	r16, 111
	sbci	r17, 187
	sbci	r22, 0
	sbci	r23, 0
	sbci	r18, 0
	sbci	r19, 0
	lsl	r19
	mov	r18, r1
	rol	r18
	mov	r19, r1
	mov	r22, r1
	mov	r23, r1
	ori	r18, 174
	ori	r19, 71
	ori	r22, 156
	ori	r23, 137
	ldd	r26, Z+8
	ldd	r27, Z+9
	ldd	r16, Z+10
	ldd	r17, Z+11
	cp	r26, r18
	cpc	r27, r19
	cpc	r16, r22
	cpc	r17, r23
	cpc	r20, r20
	cpc	r21, r21
	cpc	r20, r20
	cpc	r21, r21
	ldi	r22, 1
	brlo	.LBB0_4
; %bb.3:
	mov	r22, r1
.LBB0_4:
	andi	r22, 1
	andi	r23, 0
	movw	r30, r24
	ldd	r18, Z+12
	ldd	r19, Z+13
	ldd	r26, Z+14
	ldd	r27, Z+15
	sub	r18, r22
	sbc	r19, r23
	sbci	r26, 0
	sbci	r27, 0
	movw	r22, r20
	sbci	r22, 0
	sbci	r23, 0
	movw	r16, r20
	sbci	r16, 0
	sbci	r17, 0
	subi	r18, 184
	sbci	r19, 201
	sbci	r26, 181
	sbci	r27, 59
	sbci	r22, 0
	sbci	r23, 0
	sbci	r16, 0
	sbci	r17, 0
	lsl	r17
	mov	r18, r1
	rol	r18
	mov	r19, r1
	mov	r22, r1
	mov	r23, r1
	ori	r18, 208
	ori	r19, 165
	ori	r22, 9
	ori	r23, 247
	ldd	r26, Z+16
	ldd	r27, Z+17
	ldd	r16, Z+18
	ldd	r17, Z+19
	cp	r26, r18
	cpc	r27, r19
	cpc	r16, r22
	cpc	r17, r23
	cpc	r20, r20
	cpc	r21, r21
	cpc	r20, r20
	cpc	r21, r21
	ldi	r22, 1
	brlo	.LBB0_6
; %bb.5:
	mov	r22, r1
.LBB0_6:
	andi	r22, 1
	andi	r23, 0
	movw	r30, r24
	ldd	r18, Z+20
	ldd	r19, Z+21
	ldd	r26, Z+22
	ldd	r27, Z+23
	sub	r18, r22
	sbc	r19, r23
	sbci	r26, 0
	sbci	r27, 0
	movw	r22, r20
	sbci	r22, 0
	sbci	r23, 0
	movw	r16, r20
	sbci	r16, 0
	sbci	r17, 0
	subi	r18, 72
	sbci	r19, 1
	sbci	r26, 204
	sbci	r27, 127
	sbci	r22, 0
	sbci	r23, 0
	sbci	r16, 0
	sbci	r17, 0
	lsl	r17
	mov	r22, r1
	rol	r22
	mov	r23, r1
	mov	r18, r1
	mov	r19, r1
	subi	r22, 149
	sbci	r23, 105
	sbci	r18, 208
	sbci	r19, 64
	movw	r26, r20
	sbci	r26, 255
	sbci	r27, 255
	movw	r16, r20
	sbci	r16, 255
	sbci	r17, 255
	ldd	r14, Z+24
	ldd	r15, Z+25
	ldd	r12, Z+26
	ldd	r13, Z+27
	cp	r14, r22
	cpc	r15, r23
	cpc	r12, r18
	cpc	r13, r19
	cpc	r20, r26
	cpc	r21, r27
	cpc	r20, r16
	cpc	r21, r17
	ldi	r22, 1
	brlo	.LBB0_8
; %bb.7:
	mov	r22, r1
.LBB0_8:
	andi	r22, 1
	andi	r23, 0
	movw	r30, r24
	ldd	r18, Z+28
	ldd	r19, Z+29
	ldd	r26, Z+30
	ldd	r27, Z+31
	sub	r18, r22
	sbc	r19, r23
	sbci	r26, 0
	sbci	r27, 0
	movw	r22, r20
	sbci	r22, 0
	sbci	r23, 0
	movw	r16, r20
	sbci	r16, 0
	sbci	r17, 0
	subi	r18, 131
	sbci	r19, 135
	sbci	r26, 134
	sbci	r27, 81
	sbci	r22, 0
	sbci	r23, 0
	sbci	r16, 0
	sbci	r17, 0
	lsl	r17
	mov	r18, r1
	rol	r18
	mov	r19, r1
	ori	r18, 250
	ori	r19, 255
	ldd	r22, Z+32
	ldd	r23, Z+33
	ldd	r26, Z+34
	ldd	r27, Z+35
	ldi	r30, 255
	ldi	r31, 255
	cp	r22, r18
	cpc	r23, r19
	cpc	r26, r30
	cpc	r27, r31
	cpc	r20, r20
	cpc	r21, r21
	cpc	r20, r20
	cpc	r21, r21
	ldi	r22, 1
	brlo	.LBB0_10
; %bb.9:
	mov	r22, r1
.LBB0_10:
	andi	r22, 1
	andi	r23, 0
	movw	r30, r24
	ldd	r18, Z+36
	ldd	r19, Z+37
	ldd	r26, Z+38
	ldd	r27, Z+39
	sub	r18, r22
	sbc	r19, r23
	sbci	r26, 0
	sbci	r27, 0
	movw	r22, r20
	sbci	r22, 0
	sbci	r23, 0
	movw	r16, r20
	sbci	r16, 0
	sbci	r17, 0
	subi	r18, 255
	sbci	r19, 255
	sbci	r26, 255
	sbci	r27, 255
	sbci	r22, 0
	sbci	r23, 0
	sbci	r16, 0
	sbci	r17, 0
	lsl	r17
	mov	r22, r1
	rol	r22
	mov	r23, r1
	mov	r18, r1
	mov	r19, r1
	subi	r22, 1
	sbci	r23, 0
	sbci	r18, 0
	sbci	r19, 0
	movw	r26, r20
	sbci	r26, 255
	sbci	r27, 255
	movw	r16, r20
	sbci	r16, 255
	sbci	r17, 255
	ldd	r14, Z+40
	ldd	r15, Z+41
	ldd	r12, Z+42
	ldd	r13, Z+43
	cp	r14, r22
	cpc	r15, r23
	cpc	r12, r18
	cpc	r13, r19
	cpc	r20, r26
	cpc	r21, r27
	cpc	r20, r16
	cpc	r21, r17
	ldi	r22, 1
	brlo	.LBB0_12
; %bb.11:
	mov	r22, r1
.LBB0_12:
	andi	r22, 1
	andi	r23, 0
	movw	r30, r24
	ldd	r18, Z+44
	ldd	r19, Z+45
	ldd	r26, Z+46
	ldd	r27, Z+47
	sub	r18, r22
	sbc	r19, r23
	sbci	r26, 0
	sbci	r27, 0
	movw	r22, r20
	sbci	r22, 0
	sbci	r23, 0
	movw	r16, r20
	sbci	r16, 0
	sbci	r17, 0
	subi	r18, 255
	sbci	r19, 255
	sbci	r26, 255
	sbci	r27, 255
	sbci	r22, 0
	sbci	r23, 0
	sbci	r16, 0
	sbci	r17, 0
	lsl	r17
	mov	r22, r1
	rol	r22
	mov	r23, r1
	mov	r18, r1
	mov	r19, r1
	subi	r22, 1
	sbci	r23, 0
	sbci	r18, 0
	sbci	r19, 0
	movw	r26, r20
	sbci	r26, 255
	sbci	r27, 255
	movw	r16, r20
	sbci	r16, 255
	sbci	r17, 255
	ldd	r14, Z+48
	ldd	r15, Z+49
	ldd	r12, Z+50
	ldd	r13, Z+51
	cp	r14, r22
	cpc	r15, r23
	cpc	r12, r18
	cpc	r13, r19
	cpc	r20, r26
	cpc	r21, r27
	cpc	r20, r16
	cpc	r21, r17
	ldi	r22, 1
	brlo	.LBB0_14
; %bb.13:
	mov	r22, r1
.LBB0_14:
	andi	r22, 1
	andi	r23, 0
	movw	r30, r24
	ldd	r18, Z+52
	ldd	r19, Z+53
	ldd	r26, Z+54
	ldd	r27, Z+55
	sub	r18, r22
	sbc	r19, r23
	sbci	r26, 0
	sbci	r27, 0
	movw	r22, r20
	sbci	r22, 0
	sbci	r23, 0
	movw	r16, r20
	sbci	r16, 0
	sbci	r17, 0
	subi	r18, 255
	sbci	r19, 255
	sbci	r26, 255
	sbci	r27, 255
	sbci	r22, 0
	sbci	r23, 0
	sbci	r16, 0
	sbci	r17, 0
	lsl	r17
	mov	r22, r1
	rol	r22
	mov	r23, r1
	mov	r18, r1
	mov	r19, r1
	subi	r22, 1
	sbci	r23, 0
	sbci	r18, 0
	sbci	r19, 0
	movw	r26, r20
	sbci	r26, 255
	sbci	r27, 255
	movw	r16, r20
	sbci	r16, 255
	sbci	r17, 255
	ldd	r14, Z+56
	ldd	r15, Z+57
	ldd	r12, Z+58
	ldd	r13, Z+59
	cp	r14, r22
	cpc	r15, r23
	cpc	r12, r18
	cpc	r13, r19
	cpc	r20, r26
	cpc	r21, r27
	cpc	r20, r16
	cpc	r21, r17
	ldi	r22, 1
	brlo	.LBB0_16
; %bb.15:
	mov	r22, r1
.LBB0_16:
	andi	r22, 1
	andi	r23, 0
	movw	r30, r24
	ldd	r18, Z+60
	ldd	r19, Z+61
	ldd	r26, Z+62
	ldd	r27, Z+63
	sub	r18, r22
	sbc	r19, r23
	sbci	r26, 0
	sbci	r27, 0
	movw	r22, r20
	sbci	r22, 0
	sbci	r23, 0
	movw	r30, r20
	sbci	r30, 0
	sbci	r31, 0
	subi	r18, 255
	sbci	r19, 255
	sbci	r26, 255
	sbci	r27, 255
	sbci	r22, 0
	sbci	r23, 0
	sbci	r30, 0
	sbci	r31, 0
	lsl	r31
	mov	r22, r1
	rol	r22
	mov	r23, r1
	mov	r16, r1
	mov	r17, r1
	subi	r22, 1
	sbci	r23, 254
	sbci	r16, 255
	sbci	r17, 255
	movw	r18, r20
	sbci	r18, 255
	sbci	r19, 255
	movw	r26, r20
	sbci	r26, 255
	sbci	r27, 255
	subi	r24, 192
	sbci	r25, 255
	movw	r14, r24
	movw	r30, r14
	ld	r12, Z
	ldd	r13, Z+1
	ldd	r14, Z+2
	ldd	r15, Z+3
	cp	r12, r22
	cpc	r13, r23
	cpc	r14, r16
	cpc	r15, r17
	cpc	r20, r18
	cpc	r21, r19
	cpc	r20, r26
	cpc	r21, r27
	ldi	r22, 1
	brlo	.LBB0_18
; %bb.17:
	mov	r22, r1
.LBB0_18:
	andi	r22, 1
	andi	r23, 0
	movw	r30, r24
	ldd	r24, Z+4
	ldd	r25, Z+5
	ldd	r18, Z+6
	ldd	r19, Z+7
	sub	r24, r22
	sbc	r25, r23
	sbci	r18, 0
	sbci	r19, 0
	movw	r24, r20
	sbci	r24, 0
	sbci	r25, 0
	sbci	r20, 0
	sbci	r21, 0
	lsl	r21
	mov	r18, r1
	rol	r18
	mov	r19, r1
	ldi	r24, 1
	ldi	r25, 0
	eor	r24, r18
	eor	r25, r19
	pop	r17
	pop	r16
	pop	r15
	pop	r14
	pop	r13
	pop	r12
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
	subi	r28, 228
	sbci	r29, 0
	in	r0, 63
	cli
	out	62, r29
	out	63, r0
	out	61, r28
	in	r0, 63
	subi	r28, 187
	sbci	r29, 255
	std	Y+63, r21                       ; 2-byte Folded Spill
	std	Y+62, r20                       ; 2-byte Folded Spill
	subi	r28, 69
	sbci	r29, 0
	out	63, r0
	movw	r18, r22
	std	Y+54, r25                       ; 2-byte Folded Spill
	std	Y+53, r24                       ; 2-byte Folded Spill
	movw	r30, r18
	ld	r24, Z
	ldd	r25, Z+1
	movw	r22, r30
	movw	r30, r20
	ld	r4, Z
	ldd	r5, Z+1
	movw	r30, r22
	ldd	r22, Z+2
	ldd	r23, Z+3
	movw	r14, r30
	movw	r30, r20
	ldd	r2, Z+2
	ldd	r3, Z+3
	ldi	r20, 0
	ldi	r21, 0
	add	r4, r24
	adc	r5, r25
	adc	r2, r22
	adc	r3, r23
	movw	r24, r20
	rol	r24
	rol	r25
	movw	r22, r20
	rol	r22
	rol	r23
	ldd	r26, Z+6
	ldd	r27, Z+7
	ldd	r16, Z+4
	ldd	r17, Z+5
	movw	r10, r30
	movw	r30, r14
	ldd	r14, Z+6
	ldd	r15, Z+7
	ldd	r12, Z+4
	ldd	r13, Z+5
	in	r0, 63
	subi	r28, 163
	sbci	r29, 255
	std	Y+63, r3
	std	Y+62, r2
	subi	r28, 93
	sbci	r29, 0
	out	63, r0
	in	r0, 63
	subi	r28, 165
	sbci	r29, 255
	std	Y+63, r5
	std	Y+62, r4
	subi	r28, 91
	sbci	r29, 0
	out	63, r0
	add	r12, r16
	adc	r13, r17
	adc	r14, r26
	adc	r15, r27
	movw	r26, r20
	rol	r26
	rol	r27
	movw	r16, r20
	rol	r16
	rol	r17
	add	r12, r24
	adc	r13, r25
	adc	r14, r22
	adc	r15, r23
	adc	r26, r20
	adc	r27, r21
	adc	r16, r20
	adc	r17, r21
	in	r0, 63
	adiw	r28, 33
	std	Y+63, r13                       ; 2-byte Folded Spill
	std	Y+62, r12                       ; 2-byte Folded Spill
	sbiw	r28, 33
	out	63, r0
	in	r0, 63
	subi	r28, 161
	sbci	r29, 255
	std	Y+63, r13
	std	Y+62, r12
	subi	r28, 95
	sbci	r29, 0
	out	63, r0
	in	r0, 63
	adiw	r28, 31
	std	Y+63, r15                       ; 2-byte Folded Spill
	std	Y+62, r14                       ; 2-byte Folded Spill
	sbiw	r28, 31
	out	63, r0
	in	r0, 63
	subi	r28, 159
	sbci	r29, 255
	std	Y+63, r15
	std	Y+62, r14
	subi	r28, 97
	sbci	r29, 0
	out	63, r0
	ldd	r24, Z+8
	ldd	r25, Z+9
	movw	r8, r30
	movw	r30, r10
	ldd	r14, Z+8
	ldd	r15, Z+9
	movw	r12, r30
	movw	r30, r8
	ldd	r22, Z+10
	ldd	r23, Z+11
	movw	r30, r12
	ldd	r12, Z+10
	ldd	r13, Z+11
	add	r14, r24
	adc	r15, r25
	adc	r12, r22
	adc	r13, r23
	movw	r24, r20
	rol	r24
	rol	r25
	movw	r22, r20
	rol	r22
	rol	r23
	add	r14, r26
	adc	r15, r27
	adc	r12, r16
	adc	r13, r17
	adc	r24, r20
	adc	r25, r21
	adc	r22, r20
	adc	r23, r21
	ldd	r26, Z+12
	ldd	r27, Z+13
	ldd	r16, Z+14
	ldd	r17, Z+15
	movw	r6, r30
	movw	r30, r8
	ldd	r10, Z+12
	ldd	r11, Z+13
	ldd	r8, Z+14
	ldd	r9, Z+15
	in	r0, 63
	subi	r28, 169
	sbci	r29, 255
	std	Y+63, r13                       ; 2-byte Folded Spill
	std	Y+62, r12                       ; 2-byte Folded Spill
	subi	r28, 87
	sbci	r29, 0
	out	63, r0
	in	r0, 63
	subi	r28, 155
	sbci	r29, 255
	std	Y+63, r13
	std	Y+62, r12
	subi	r28, 101
	sbci	r29, 0
	out	63, r0
	in	r0, 63
	subi	r28, 167
	sbci	r29, 255
	std	Y+63, r15                       ; 2-byte Folded Spill
	std	Y+62, r14                       ; 2-byte Folded Spill
	subi	r28, 89
	sbci	r29, 0
	out	63, r0
	in	r0, 63
	subi	r28, 157
	sbci	r29, 255
	std	Y+63, r15
	std	Y+62, r14
	subi	r28, 99
	sbci	r29, 0
	out	63, r0
	add	r10, r26
	adc	r11, r27
	adc	r8, r16
	adc	r9, r17
	movw	r26, r20
	rol	r26
	rol	r27
	movw	r16, r20
	rol	r16
	rol	r17
	add	r10, r24
	adc	r11, r25
	adc	r8, r22
	adc	r9, r23
	adc	r26, r20
	adc	r27, r21
	adc	r16, r20
	adc	r17, r21
	in	r0, 63
	adiw	r28, 29
	std	Y+63, r11                       ; 2-byte Folded Spill
	std	Y+62, r10                       ; 2-byte Folded Spill
	sbiw	r28, 29
	out	63, r0
	in	r0, 63
	subi	r28, 153
	sbci	r29, 255
	std	Y+63, r11
	std	Y+62, r10
	subi	r28, 103
	sbci	r29, 0
	out	63, r0
	in	r0, 63
	adiw	r28, 27
	std	Y+63, r9                        ; 2-byte Folded Spill
	std	Y+62, r8                        ; 2-byte Folded Spill
	sbiw	r28, 27
	out	63, r0
	in	r0, 63
	subi	r28, 151
	sbci	r29, 255
	std	Y+63, r9
	std	Y+62, r8
	subi	r28, 105
	sbci	r29, 0
	out	63, r0
	ldd	r24, Z+16
	ldd	r25, Z+17
	movw	r10, r30
	movw	r30, r6
	ldd	r14, Z+16
	ldd	r15, Z+17
	movw	r12, r30
	movw	r30, r10
	ldd	r22, Z+18
	ldd	r23, Z+19
	movw	r30, r12
	ldd	r12, Z+18
	ldd	r13, Z+19
	add	r14, r24
	adc	r15, r25
	adc	r12, r22
	adc	r13, r23
	movw	r24, r20
	rol	r24
	rol	r25
	movw	r22, r20
	rol	r22
	rol	r23
	add	r14, r26
	adc	r15, r27
	adc	r12, r16
	adc	r13, r17
	adc	r24, r20
	adc	r25, r21
	adc	r22, r20
	adc	r23, r21
	ldd	r26, Z+20
	ldd	r27, Z+21
	ldd	r16, Z+22
	ldd	r17, Z+23
	movw	r6, r30
	movw	r30, r10
	ldd	r10, Z+20
	ldd	r11, Z+21
	ldd	r8, Z+22
	ldd	r9, Z+23
	in	r0, 63
	subi	r28, 173
	sbci	r29, 255
	std	Y+63, r13                       ; 2-byte Folded Spill
	std	Y+62, r12                       ; 2-byte Folded Spill
	subi	r28, 83
	sbci	r29, 0
	out	63, r0
	in	r0, 63
	subi	r28, 147
	sbci	r29, 255
	std	Y+63, r13
	std	Y+62, r12
	subi	r28, 109
	sbci	r29, 0
	out	63, r0
	in	r0, 63
	subi	r28, 171
	sbci	r29, 255
	std	Y+63, r15                       ; 2-byte Folded Spill
	std	Y+62, r14                       ; 2-byte Folded Spill
	subi	r28, 85
	sbci	r29, 0
	out	63, r0
	in	r0, 63
	subi	r28, 149
	sbci	r29, 255
	std	Y+63, r15
	std	Y+62, r14
	subi	r28, 107
	sbci	r29, 0
	out	63, r0
	add	r10, r26
	adc	r11, r27
	adc	r8, r16
	adc	r9, r17
	movw	r26, r20
	rol	r26
	rol	r27
	movw	r16, r20
	rol	r16
	rol	r17
	add	r10, r24
	adc	r11, r25
	adc	r8, r22
	adc	r9, r23
	adc	r26, r20
	adc	r27, r21
	adc	r16, r20
	adc	r17, r21
	in	r0, 63
	adiw	r28, 25
	std	Y+63, r11                       ; 2-byte Folded Spill
	std	Y+62, r10                       ; 2-byte Folded Spill
	sbiw	r28, 25
	out	63, r0
	in	r0, 63
	subi	r28, 145
	sbci	r29, 255
	std	Y+63, r11
	std	Y+62, r10
	subi	r28, 111
	sbci	r29, 0
	out	63, r0
	in	r0, 63
	adiw	r28, 23
	std	Y+63, r9                        ; 2-byte Folded Spill
	std	Y+62, r8                        ; 2-byte Folded Spill
	sbiw	r28, 23
	out	63, r0
	in	r0, 63
	subi	r28, 143
	sbci	r29, 255
	std	Y+63, r9
	std	Y+62, r8
	subi	r28, 113
	sbci	r29, 0
	out	63, r0
	ldd	r24, Z+24
	ldd	r25, Z+25
	movw	r12, r30
	movw	r30, r6
	ldd	r14, Z+24
	ldd	r15, Z+25
	movw	r10, r30
	movw	r30, r12
	ldd	r22, Z+26
	ldd	r23, Z+27
	movw	r30, r10
	ldd	r10, Z+26
	ldd	r11, Z+27
	add	r14, r24
	adc	r15, r25
	adc	r10, r22
	adc	r11, r23
	movw	r24, r20
	rol	r24
	rol	r25
	movw	r22, r20
	rol	r22
	rol	r23
	add	r14, r26
	adc	r15, r27
	adc	r10, r16
	adc	r11, r17
	adc	r24, r20
	adc	r25, r21
	adc	r22, r20
	adc	r23, r21
	ldd	r26, Z+28
	ldd	r27, Z+29
	ldd	r16, Z+30
	ldd	r17, Z+31
	movw	r6, r30
	movw	r30, r12
	ldd	r12, Z+28
	ldd	r13, Z+29
	ldd	r8, Z+30
	ldd	r9, Z+31
	in	r0, 63
	subi	r28, 183
	sbci	r29, 255
	std	Y+63, r11                       ; 2-byte Folded Spill
	std	Y+62, r10                       ; 2-byte Folded Spill
	subi	r28, 73
	sbci	r29, 0
	out	63, r0
	in	r0, 63
	subi	r28, 139
	sbci	r29, 255
	std	Y+63, r11
	std	Y+62, r10
	subi	r28, 117
	sbci	r29, 0
	out	63, r0
	in	r0, 63
	subi	r28, 175
	sbci	r29, 255
	std	Y+63, r15                       ; 2-byte Folded Spill
	std	Y+62, r14                       ; 2-byte Folded Spill
	subi	r28, 81
	sbci	r29, 0
	out	63, r0
	in	r0, 63
	subi	r28, 141
	sbci	r29, 255
	std	Y+63, r15
	std	Y+62, r14
	subi	r28, 115
	sbci	r29, 0
	out	63, r0
	add	r12, r26
	adc	r13, r27
	adc	r8, r16
	adc	r9, r17
	movw	r26, r20
	rol	r26
	rol	r27
	movw	r16, r20
	rol	r16
	rol	r17
	add	r12, r24
	adc	r13, r25
	adc	r8, r22
	adc	r9, r23
	adc	r26, r20
	adc	r27, r21
	adc	r16, r20
	adc	r17, r21
	in	r0, 63
	adiw	r28, 21
	std	Y+63, r13                       ; 2-byte Folded Spill
	std	Y+62, r12                       ; 2-byte Folded Spill
	sbiw	r28, 21
	out	63, r0
	in	r0, 63
	subi	r28, 137
	sbci	r29, 255
	std	Y+63, r13
	std	Y+62, r12
	subi	r28, 119
	sbci	r29, 0
	out	63, r0
	in	r0, 63
	adiw	r28, 19
	std	Y+63, r9                        ; 2-byte Folded Spill
	std	Y+62, r8                        ; 2-byte Folded Spill
	sbiw	r28, 19
	out	63, r0
	in	r0, 63
	subi	r28, 135
	sbci	r29, 255
	std	Y+63, r9
	std	Y+62, r8
	subi	r28, 121
	sbci	r29, 0
	out	63, r0
	ldd	r24, Z+32
	ldd	r25, Z+33
	movw	r8, r30
	movw	r30, r6
	ldd	r10, Z+32
	ldd	r11, Z+33
	movw	r14, r30
	movw	r30, r8
	ldd	r22, Z+34
	ldd	r23, Z+35
	movw	r30, r14
	ldd	r12, Z+34
	ldd	r13, Z+35
	add	r10, r24
	adc	r11, r25
	adc	r12, r22
	adc	r13, r23
	movw	r24, r20
	rol	r24
	rol	r25
	movw	r22, r20
	rol	r22
	rol	r23
	add	r10, r26
	adc	r11, r27
	adc	r12, r16
	adc	r13, r17
	adc	r24, r20
	adc	r25, r21
	adc	r22, r20
	adc	r23, r21
	ldd	r26, Z+36
	ldd	r27, Z+37
	ldd	r16, Z+38
	ldd	r17, Z+39
	movw	r30, r8
	ldd	r8, Z+36
	ldd	r9, Z+37
	ldd	r6, Z+38
	ldd	r7, Z+39
	in	r0, 63
	subi	r28, 177
	sbci	r29, 255
	std	Y+63, r13                       ; 2-byte Folded Spill
	std	Y+62, r12                       ; 2-byte Folded Spill
	subi	r28, 79
	sbci	r29, 0
	out	63, r0
	in	r0, 63
	subi	r28, 131
	sbci	r29, 255
	std	Y+63, r13
	std	Y+62, r12
	subi	r28, 125
	sbci	r29, 0
	out	63, r0
	in	r0, 63
	subi	r28, 191
	sbci	r29, 255
	std	Y+63, r11                       ; 2-byte Folded Spill
	std	Y+62, r10                       ; 2-byte Folded Spill
	subi	r28, 65
	sbci	r29, 0
	out	63, r0
	in	r0, 63
	subi	r28, 133
	sbci	r29, 255
	std	Y+63, r11
	std	Y+62, r10
	subi	r28, 123
	sbci	r29, 0
	out	63, r0
	add	r8, r26
	adc	r9, r27
	adc	r6, r16
	adc	r7, r17
	movw	r26, r20
	rol	r26
	rol	r27
	movw	r16, r20
	rol	r16
	rol	r17
	add	r8, r24
	adc	r9, r25
	adc	r6, r22
	adc	r7, r23
	adc	r26, r20
	adc	r27, r21
	adc	r16, r20
	adc	r17, r21
	in	r0, 63
	adiw	r28, 17
	std	Y+63, r9                        ; 2-byte Folded Spill
	std	Y+62, r8                        ; 2-byte Folded Spill
	sbiw	r28, 17
	out	63, r0
	in	r0, 63
	subi	r28, 129
	sbci	r29, 255
	std	Y+63, r9
	std	Y+62, r8
	subi	r28, 127
	sbci	r29, 0
	out	63, r0
	in	r0, 63
	adiw	r28, 15
	std	Y+63, r7                        ; 2-byte Folded Spill
	std	Y+62, r6                        ; 2-byte Folded Spill
	sbiw	r28, 15
	out	63, r0
	in	r0, 63
	subi	r28, 127
	sbci	r29, 255
	std	Y+63, r7
	std	Y+62, r6
	subi	r28, 129
	sbci	r29, 0
	out	63, r0
	ldd	r24, Z+40
	ldd	r25, Z+41
	movw	r10, r30
	movw	r30, r14
	ldd	r12, Z+40
	ldd	r13, Z+41
	movw	r30, r10
	ldd	r22, Z+42
	ldd	r23, Z+43
	movw	r30, r14
	ldd	r8, Z+42
	ldd	r9, Z+43
	add	r12, r24
	adc	r13, r25
	adc	r8, r22
	adc	r9, r23
	movw	r24, r20
	rol	r24
	rol	r25
	movw	r22, r20
	rol	r22
	rol	r23
	add	r12, r26
	adc	r13, r27
	adc	r8, r16
	adc	r9, r17
	adc	r24, r20
	adc	r25, r21
	adc	r22, r20
	adc	r23, r21
	ldd	r26, Z+44
	ldd	r27, Z+45
	ldd	r16, Z+46
	ldd	r17, Z+47
	movw	r30, r10
	ldd	r6, Z+44
	ldd	r7, Z+45
	ldd	r10, Z+46
	ldd	r11, Z+47
	in	r0, 63
	subi	r28, 181
	sbci	r29, 255
	std	Y+63, r9                        ; 2-byte Folded Spill
	std	Y+62, r8                        ; 2-byte Folded Spill
	subi	r28, 75
	sbci	r29, 0
	out	63, r0
	in	r0, 63
	subi	r28, 123
	sbci	r29, 255
	std	Y+63, r9
	std	Y+62, r8
	subi	r28, 133
	sbci	r29, 0
	out	63, r0
	in	r0, 63
	subi	r28, 179
	sbci	r29, 255
	std	Y+63, r13                       ; 2-byte Folded Spill
	std	Y+62, r12                       ; 2-byte Folded Spill
	subi	r28, 77
	sbci	r29, 0
	out	63, r0
	in	r0, 63
	subi	r28, 125
	sbci	r29, 255
	std	Y+63, r13
	std	Y+62, r12
	subi	r28, 131
	sbci	r29, 0
	out	63, r0
	add	r6, r26
	adc	r7, r27
	adc	r10, r16
	adc	r11, r17
	movw	r26, r20
	rol	r26
	rol	r27
	movw	r16, r20
	rol	r16
	rol	r17
	add	r6, r24
	adc	r7, r25
	adc	r10, r22
	adc	r11, r23
	adc	r26, r20
	adc	r27, r21
	adc	r16, r20
	adc	r17, r21
	in	r0, 63
	adiw	r28, 13
	std	Y+63, r7                        ; 2-byte Folded Spill
	std	Y+62, r6                        ; 2-byte Folded Spill
	sbiw	r28, 13
	out	63, r0
	in	r0, 63
	subi	r28, 121
	sbci	r29, 255
	std	Y+63, r7
	std	Y+62, r6
	subi	r28, 135
	sbci	r29, 0
	out	63, r0
	in	r0, 63
	adiw	r28, 11
	std	Y+63, r11                       ; 2-byte Folded Spill
	std	Y+62, r10                       ; 2-byte Folded Spill
	sbiw	r28, 11
	out	63, r0
	in	r0, 63
	subi	r28, 119
	sbci	r29, 255
	std	Y+63, r11
	std	Y+62, r10
	subi	r28, 137
	sbci	r29, 0
	out	63, r0
	ldd	r24, Z+48
	ldd	r25, Z+49
	movw	r8, r30
	movw	r30, r14
	ldd	r10, Z+48
	ldd	r11, Z+49
	movw	r30, r8
	ldd	r22, Z+50
	ldd	r23, Z+51
	movw	r30, r14
	ldd	r12, Z+50
	ldd	r13, Z+51
	add	r10, r24
	adc	r11, r25
	adc	r12, r22
	adc	r13, r23
	movw	r24, r20
	rol	r24
	rol	r25
	movw	r22, r20
	rol	r22
	rol	r23
	add	r10, r26
	adc	r11, r27
	adc	r12, r16
	adc	r13, r17
	adc	r24, r20
	adc	r25, r21
	adc	r22, r20
	adc	r23, r21
	ldd	r26, Z+52
	ldd	r27, Z+53
	ldd	r16, Z+54
	ldd	r17, Z+55
	movw	r30, r8
	ldd	r8, Z+52
	ldd	r9, Z+53
	ldd	r6, Z+54
	ldd	r7, Z+55
	in	r0, 63
	subi	r28, 185
	sbci	r29, 255
	std	Y+63, r13                       ; 2-byte Folded Spill
	std	Y+62, r12                       ; 2-byte Folded Spill
	subi	r28, 71
	sbci	r29, 0
	out	63, r0
	in	r0, 63
	subi	r28, 115
	sbci	r29, 255
	std	Y+63, r13
	std	Y+62, r12
	subi	r28, 141
	sbci	r29, 0
	out	63, r0
	in	r0, 63
	subi	r28, 117
	sbci	r29, 255
	std	Y+63, r11
	std	Y+62, r10
	subi	r28, 139
	sbci	r29, 0
	out	63, r0
	add	r8, r26
	adc	r9, r27
	adc	r6, r16
	adc	r7, r17
	movw	r26, r20
	rol	r26
	rol	r27
	movw	r16, r20
	rol	r16
	rol	r17
	add	r8, r24
	adc	r9, r25
	adc	r6, r22
	adc	r7, r23
	adc	r26, r20
	adc	r27, r21
	adc	r16, r20
	adc	r17, r21
	in	r0, 63
	adiw	r28, 7
	std	Y+63, r9                        ; 2-byte Folded Spill
	std	Y+62, r8                        ; 2-byte Folded Spill
	sbiw	r28, 7
	out	63, r0
	in	r0, 63
	subi	r28, 113
	sbci	r29, 255
	std	Y+63, r9
	std	Y+62, r8
	subi	r28, 143
	sbci	r29, 0
	out	63, r0
	in	r0, 63
	adiw	r28, 5
	std	Y+63, r7                        ; 2-byte Folded Spill
	std	Y+62, r6                        ; 2-byte Folded Spill
	sbiw	r28, 5
	out	63, r0
	in	r0, 63
	subi	r28, 111
	sbci	r29, 255
	std	Y+63, r7
	std	Y+62, r6
	subi	r28, 145
	sbci	r29, 0
	out	63, r0
	ldd	r24, Z+56
	ldd	r25, Z+57
	movw	r8, r30
	movw	r30, r14
	ldd	r12, Z+56
	ldd	r13, Z+57
	movw	r30, r8
	ldd	r22, Z+58
	ldd	r23, Z+59
	movw	r30, r14
	ldd	r14, Z+58
	ldd	r15, Z+59
	add	r12, r24
	adc	r13, r25
	adc	r14, r22
	adc	r15, r23
	movw	r24, r20
	rol	r24
	rol	r25
	movw	r22, r20
	rol	r22
	rol	r23
	add	r12, r26
	adc	r13, r27
	adc	r14, r16
	adc	r15, r17
	adc	r24, r20
	adc	r25, r21
	adc	r22, r20
	adc	r23, r21
	ldd	r26, Z+60
	ldd	r27, Z+61
	ldd	r16, Z+62
	ldd	r17, Z+63
	movw	r30, r8
	ldd	r6, Z+60
	ldd	r7, Z+61
	ldd	r8, Z+62
	ldd	r9, Z+63
	in	r0, 63
	adiw	r28, 63
	std	Y+63, r15                       ; 2-byte Folded Spill
	std	Y+62, r14                       ; 2-byte Folded Spill
	sbiw	r28, 63
	out	63, r0
	in	r0, 63
	subi	r28, 107
	sbci	r29, 255
	std	Y+63, r15
	std	Y+62, r14
	subi	r28, 149
	sbci	r29, 0
	out	63, r0
	in	r0, 63
	subi	r28, 189
	sbci	r29, 255
	std	Y+63, r13                       ; 2-byte Folded Spill
	std	Y+62, r12                       ; 2-byte Folded Spill
	subi	r28, 67
	sbci	r29, 0
	out	63, r0
	in	r0, 63
	subi	r28, 109
	sbci	r29, 255
	std	Y+63, r13
	std	Y+62, r12
	subi	r28, 147
	sbci	r29, 0
	out	63, r0
	add	r6, r26
	adc	r7, r27
	adc	r8, r16
	adc	r9, r17
	movw	r26, r20
	rol	r26
	rol	r27
	movw	r16, r20
	rol	r16
	rol	r17
	add	r6, r24
	adc	r7, r25
	adc	r8, r22
	adc	r9, r23
	adc	r26, r20
	adc	r27, r21
	adc	r16, r20
	adc	r17, r21
	in	r0, 63
	adiw	r28, 3
	std	Y+63, r7                        ; 2-byte Folded Spill
	std	Y+62, r6                        ; 2-byte Folded Spill
	sbiw	r28, 3
	out	63, r0
	in	r0, 63
	subi	r28, 105
	sbci	r29, 255
	std	Y+63, r7
	std	Y+62, r6
	subi	r28, 151
	sbci	r29, 0
	out	63, r0
	in	r0, 63
	adiw	r28, 1
	std	Y+63, r9                        ; 2-byte Folded Spill
	std	Y+62, r8                        ; 2-byte Folded Spill
	sbiw	r28, 1
	out	63, r0
	in	r0, 63
	subi	r28, 103
	sbci	r29, 255
	std	Y+63, r9
	std	Y+62, r8
	subi	r28, 153
	sbci	r29, 0
	out	63, r0
	subi	r18, 192
	sbci	r19, 255
	movw	r30, r18
	ld	r24, Z
	ldd	r25, Z+1
	movw	r6, r30
	in	r0, 63
	subi	r28, 187
	sbci	r29, 255
	ldd	r30, Y+62                       ; 2-byte Folded Reload
	ldd	r31, Y+63                       ; 2-byte Folded Reload
	subi	r28, 69
	sbci	r29, 0
	out	63, r0
	subi	r30, 192
	sbci	r31, 255
	ld	r14, Z
	ldd	r15, Z+1
	movw	r22, r30
	movw	r30, r6
	ldd	r18, Z+2
	ldd	r19, Z+3
	movw	r30, r22
	ldd	r8, Z+2
	ldd	r9, Z+3
	add	r14, r24
	adc	r15, r25
	adc	r8, r18
	adc	r9, r19
	movw	r24, r20
	rol	r24
	rol	r25
	movw	r18, r20
	rol	r18
	rol	r19
	add	r14, r26
	adc	r15, r27
	adc	r8, r16
	adc	r9, r17
	movw	r12, r20
	adc	r24, r12
	adc	r25, r13
	adc	r18, r12
	adc	r19, r13
	ldd	r20, Z+4
	ldd	r21, Z+5
	ldd	r22, Z+6
	ldd	r23, Z+7
	movw	r30, r6
	ldd	r26, Z+4
	ldd	r27, Z+5
	ldd	r16, Z+6
	ldd	r17, Z+7
	movw	r30, r28
	subi	r30, 103
	sbci	r31, 255
	std	Y+52, r31                       ; 2-byte Folded Spill
	std	Y+51, r30                       ; 2-byte Folded Spill
	subi	r30, 192
	sbci	r31, 255
	std	Y+60, r9                        ; 2-byte Folded Spill
	std	Y+59, r8                        ; 2-byte Folded Spill
	std	Z+3, r9
	std	Z+2, r8
	add	r26, r20
	adc	r27, r21
	adc	r16, r22
	adc	r17, r23
	add	r26, r24
	adc	r27, r25
	adc	r16, r18
	adc	r17, r19
	movw	r6, r26
	std	Z+5, r27
	std	Z+4, r26
	std	Y+56, r17                       ; 2-byte Folded Spill
	std	Y+55, r16                       ; 2-byte Folded Spill
	std	Z+7, r17
	std	Z+6, r16
	std	Y+62, r15                       ; 2-byte Folded Spill
	std	Y+61, r14                       ; 2-byte Folded Spill
	in	r0, 63
	subi	r28, 101
	sbci	r29, 255
	std	Y+63, r15
	std	Y+62, r14
	subi	r28, 155
	sbci	r29, 0
	out	63, r0
	ldi	r24, 100
	ldi	r18, 56
	ldi	r19, 145
	movw	r20, r4
	cpi	r20, 9
	std	Y+58, r21                       ; 2-byte Folded Spill
	std	Y+57, r20                       ; 2-byte Folded Spill
	cpc	r21, r24
	in	r0, 63
	adiw	r28, 9
	std	Y+63, r3                        ; 2-byte Folded Spill
	std	Y+62, r2                        ; 2-byte Folded Spill
	sbiw	r28, 9
	out	63, r0
	cpc	r2, r18
	cpc	r3, r19
	cpc	r12, r12
	cpc	r13, r13
	cpc	r12, r12
	cpc	r13, r13
	ldi	r24, 1
	brlo	.LBB1_2
; %bb.1:
	mov	r24, r1
.LBB1_2:
	andi	r24, 1
	andi	r25, 0
	in	r0, 63
	adiw	r28, 33
	ldd	r18, Y+62                       ; 2-byte Folded Reload
	ldd	r19, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 33
	out	63, r0
	subi	r18, 30
	sbci	r19, 183
	in	r0, 63
	adiw	r28, 31
	ldd	r20, Y+62                       ; 2-byte Folded Reload
	ldd	r21, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 31
	out	63, r0
	sbci	r20, 111
	sbci	r21, 187
	movw	r30, r12
	sbci	r30, 0
	sbci	r31, 0
	movw	r22, r12
	sbci	r22, 0
	sbci	r23, 0
	in	r0, 63
	adiw	r28, 61
	std	Y+63, r19                       ; 2-byte Folded Spill
	std	Y+62, r18                       ; 2-byte Folded Spill
	sbiw	r28, 61
	out	63, r0
	sub	r18, r24
	sbc	r19, r25
	in	r0, 63
	subi	r28, 187
	sbci	r29, 255
	std	Y+63, r21                       ; 2-byte Folded Spill
	std	Y+62, r20                       ; 2-byte Folded Spill
	subi	r28, 69
	sbci	r29, 0
	out	63, r0
	movw	r24, r20
	sbci	r24, 0
	sbci	r25, 0
	std	Y+42, r31                       ; 2-byte Folded Spill
	std	Y+41, r30                       ; 2-byte Folded Spill
	movw	r24, r30
	sbci	r24, 0
	sbci	r25, 0
	std	Y+44, r23                       ; 2-byte Folded Spill
	std	Y+43, r22                       ; 2-byte Folded Spill
	movw	r24, r22
	sbci	r24, 0
	sbci	r25, 0
	lsl	r25
	mov	r24, r1
	rol	r24
	mov	r25, r1
	mov	r18, r1
	mov	r19, r1
	ori	r24, 174
	ori	r25, 71
	ori	r18, 156
	ori	r19, 137
	in	r0, 63
	subi	r28, 167
	sbci	r29, 255
	ldd	r20, Y+62                       ; 2-byte Folded Reload
	ldd	r21, Y+63                       ; 2-byte Folded Reload
	subi	r28, 89
	sbci	r29, 0
	out	63, r0
	cp	r20, r24
	cpc	r21, r25
	in	r0, 63
	subi	r28, 169
	sbci	r29, 255
	ldd	r24, Y+62                       ; 2-byte Folded Reload
	ldd	r25, Y+63                       ; 2-byte Folded Reload
	subi	r28, 87
	sbci	r29, 0
	out	63, r0
	cpc	r24, r18
	cpc	r25, r19
	cpc	r12, r12
	cpc	r13, r13
	cpc	r12, r12
	cpc	r13, r13
	ldi	r24, 1
	brlo	.LBB1_4
; %bb.3:
	mov	r24, r1
.LBB1_4:
	andi	r24, 1
	andi	r25, 0
	in	r0, 63
	adiw	r28, 29
	ldd	r18, Y+62                       ; 2-byte Folded Reload
	ldd	r19, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 29
	out	63, r0
	subi	r18, 184
	sbci	r19, 201
	in	r0, 63
	adiw	r28, 27
	ldd	r20, Y+62                       ; 2-byte Folded Reload
	ldd	r21, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 27
	out	63, r0
	sbci	r20, 181
	sbci	r21, 59
	movw	r30, r12
	sbci	r30, 0
	sbci	r31, 0
	movw	r22, r12
	sbci	r22, 0
	sbci	r23, 0
	in	r0, 63
	adiw	r28, 59
	std	Y+63, r19                       ; 2-byte Folded Spill
	std	Y+62, r18                       ; 2-byte Folded Spill
	sbiw	r28, 59
	out	63, r0
	sub	r18, r24
	sbc	r19, r25
	in	r0, 63
	adiw	r28, 57
	std	Y+63, r21                       ; 2-byte Folded Spill
	std	Y+62, r20                       ; 2-byte Folded Spill
	sbiw	r28, 57
	out	63, r0
	movw	r24, r20
	sbci	r24, 0
	sbci	r25, 0
	std	Y+38, r31                       ; 2-byte Folded Spill
	std	Y+37, r30                       ; 2-byte Folded Spill
	movw	r24, r30
	sbci	r24, 0
	sbci	r25, 0
	std	Y+40, r23                       ; 2-byte Folded Spill
	std	Y+39, r22                       ; 2-byte Folded Spill
	movw	r24, r22
	sbci	r24, 0
	sbci	r25, 0
	lsl	r25
	mov	r24, r1
	rol	r24
	mov	r25, r1
	mov	r18, r1
	mov	r19, r1
	ori	r24, 208
	ori	r25, 165
	ori	r18, 9
	ori	r19, 247
	in	r0, 63
	subi	r28, 171
	sbci	r29, 255
	ldd	r20, Y+62                       ; 2-byte Folded Reload
	ldd	r21, Y+63                       ; 2-byte Folded Reload
	subi	r28, 85
	sbci	r29, 0
	out	63, r0
	cp	r20, r24
	cpc	r21, r25
	in	r0, 63
	subi	r28, 173
	sbci	r29, 255
	ldd	r24, Y+62                       ; 2-byte Folded Reload
	ldd	r25, Y+63                       ; 2-byte Folded Reload
	subi	r28, 83
	sbci	r29, 0
	out	63, r0
	cpc	r24, r18
	cpc	r25, r19
	cpc	r12, r12
	cpc	r13, r13
	cpc	r12, r12
	cpc	r13, r13
	ldi	r24, 1
	brlo	.LBB1_6
; %bb.5:
	mov	r24, r1
.LBB1_6:
	andi	r24, 1
	andi	r25, 0
	in	r0, 63
	adiw	r28, 25
	ldd	r18, Y+62                       ; 2-byte Folded Reload
	ldd	r19, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 25
	out	63, r0
	subi	r18, 72
	sbci	r19, 1
	in	r0, 63
	adiw	r28, 23
	ldd	r20, Y+62                       ; 2-byte Folded Reload
	ldd	r21, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 23
	out	63, r0
	sbci	r20, 204
	sbci	r21, 127
	movw	r30, r12
	sbci	r30, 0
	sbci	r31, 0
	movw	r22, r12
	sbci	r22, 0
	sbci	r23, 0
	in	r0, 63
	adiw	r28, 55
	std	Y+63, r19                       ; 2-byte Folded Spill
	std	Y+62, r18                       ; 2-byte Folded Spill
	sbiw	r28, 55
	out	63, r0
	sub	r18, r24
	sbc	r19, r25
	in	r0, 63
	adiw	r28, 53
	std	Y+63, r21                       ; 2-byte Folded Spill
	std	Y+62, r20                       ; 2-byte Folded Spill
	sbiw	r28, 53
	out	63, r0
	movw	r24, r20
	sbci	r24, 0
	sbci	r25, 0
	std	Y+34, r31                       ; 2-byte Folded Spill
	std	Y+33, r30                       ; 2-byte Folded Spill
	movw	r24, r30
	sbci	r24, 0
	sbci	r25, 0
	std	Y+36, r23                       ; 2-byte Folded Spill
	std	Y+35, r22                       ; 2-byte Folded Spill
	movw	r24, r22
	sbci	r24, 0
	sbci	r25, 0
	lsl	r25
	mov	r24, r1
	rol	r24
	mov	r25, r1
	mov	r18, r1
	mov	r19, r1
	subi	r24, 149
	sbci	r25, 105
	sbci	r18, 208
	sbci	r19, 64
	movw	r20, r12
	sbci	r20, 255
	sbci	r21, 255
	movw	r22, r12
	sbci	r22, 255
	sbci	r23, 255
	in	r0, 63
	subi	r28, 175
	sbci	r29, 255
	ldd	r30, Y+62                       ; 2-byte Folded Reload
	ldd	r31, Y+63                       ; 2-byte Folded Reload
	subi	r28, 81
	sbci	r29, 0
	out	63, r0
	cp	r30, r24
	cpc	r31, r25
	in	r0, 63
	subi	r28, 183
	sbci	r29, 255
	ldd	r24, Y+62                       ; 2-byte Folded Reload
	ldd	r25, Y+63                       ; 2-byte Folded Reload
	subi	r28, 73
	sbci	r29, 0
	out	63, r0
	cpc	r24, r18
	cpc	r25, r19
	cpc	r12, r20
	cpc	r13, r21
	cpc	r12, r22
	cpc	r13, r23
	ldi	r24, 1
	brlo	.LBB1_8
; %bb.7:
	mov	r24, r1
.LBB1_8:
	andi	r24, 1
	andi	r25, 0
	in	r0, 63
	adiw	r28, 21
	ldd	r20, Y+62                       ; 2-byte Folded Reload
	ldd	r21, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 21
	out	63, r0
	subi	r20, 131
	sbci	r21, 135
	in	r0, 63
	adiw	r28, 19
	ldd	r18, Y+62                       ; 2-byte Folded Reload
	ldd	r19, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 19
	out	63, r0
	sbci	r18, 134
	sbci	r19, 81
	movw	r30, r12
	sbci	r30, 0
	sbci	r31, 0
	movw	r22, r12
	sbci	r22, 0
	sbci	r23, 0
	in	r0, 63
	adiw	r28, 51
	std	Y+63, r21                       ; 2-byte Folded Spill
	std	Y+62, r20                       ; 2-byte Folded Spill
	sbiw	r28, 51
	out	63, r0
	sub	r20, r24
	sbc	r21, r25
	in	r0, 63
	adiw	r28, 49
	std	Y+63, r19                       ; 2-byte Folded Spill
	std	Y+62, r18                       ; 2-byte Folded Spill
	sbiw	r28, 49
	out	63, r0
	movw	r24, r18
	sbci	r24, 0
	sbci	r25, 0
	std	Y+30, r31                       ; 2-byte Folded Spill
	std	Y+29, r30                       ; 2-byte Folded Spill
	movw	r24, r30
	sbci	r24, 0
	sbci	r25, 0
	std	Y+32, r23                       ; 2-byte Folded Spill
	std	Y+31, r22                       ; 2-byte Folded Spill
	movw	r24, r22
	sbci	r24, 0
	sbci	r25, 0
	lsl	r25
	mov	r24, r1
	rol	r24
	mov	r25, r1
	ori	r24, 250
	ori	r25, 255
	ldi	r20, 255
	ldi	r21, 255
	in	r0, 63
	subi	r28, 191
	sbci	r29, 255
	ldd	r18, Y+62                       ; 2-byte Folded Reload
	ldd	r19, Y+63                       ; 2-byte Folded Reload
	subi	r28, 65
	sbci	r29, 0
	out	63, r0
	cp	r18, r24
	cpc	r19, r25
	in	r0, 63
	subi	r28, 177
	sbci	r29, 255
	ldd	r24, Y+62                       ; 2-byte Folded Reload
	ldd	r25, Y+63                       ; 2-byte Folded Reload
	subi	r28, 79
	sbci	r29, 0
	out	63, r0
	cpc	r24, r20
	cpc	r25, r21
	cpc	r12, r12
	cpc	r13, r13
	cpc	r12, r12
	cpc	r13, r13
	ldi	r24, 1
	brlo	.LBB1_10
; %bb.9:
	mov	r24, r1
.LBB1_10:
	andi	r24, 1
	andi	r25, 0
	in	r0, 63
	adiw	r28, 17
	ldd	r22, Y+62                       ; 2-byte Folded Reload
	ldd	r23, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 17
	out	63, r0
	subi	r22, 255
	sbci	r23, 255
	in	r0, 63
	adiw	r28, 15
	ldd	r18, Y+62                       ; 2-byte Folded Reload
	ldd	r19, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 15
	out	63, r0
	sbci	r18, 255
	sbci	r19, 255
	movw	r30, r12
	sbci	r30, 0
	sbci	r31, 0
	movw	r20, r12
	sbci	r20, 0
	sbci	r21, 0
	in	r0, 63
	adiw	r28, 47
	std	Y+63, r23                       ; 2-byte Folded Spill
	std	Y+62, r22                       ; 2-byte Folded Spill
	sbiw	r28, 47
	out	63, r0
	sub	r22, r24
	sbc	r23, r25
	in	r0, 63
	adiw	r28, 45
	std	Y+63, r19                       ; 2-byte Folded Spill
	std	Y+62, r18                       ; 2-byte Folded Spill
	sbiw	r28, 45
	out	63, r0
	movw	r24, r18
	sbci	r24, 0
	sbci	r25, 0
	std	Y+26, r31                       ; 2-byte Folded Spill
	std	Y+25, r30                       ; 2-byte Folded Spill
	movw	r24, r30
	sbci	r24, 0
	sbci	r25, 0
	std	Y+28, r21                       ; 2-byte Folded Spill
	std	Y+27, r20                       ; 2-byte Folded Spill
	movw	r24, r20
	sbci	r24, 0
	sbci	r25, 0
	lsl	r25
	mov	r24, r1
	rol	r24
	mov	r25, r1
	mov	r22, r1
	mov	r23, r1
	subi	r24, 1
	sbci	r25, 0
	sbci	r22, 0
	sbci	r23, 0
	movw	r30, r12
	sbci	r30, 255
	sbci	r31, 255
	movw	r26, r12
	sbci	r26, 255
	sbci	r27, 255
	in	r0, 63
	subi	r28, 179
	sbci	r29, 255
	ldd	r18, Y+62                       ; 2-byte Folded Reload
	ldd	r19, Y+63                       ; 2-byte Folded Reload
	subi	r28, 77
	sbci	r29, 0
	out	63, r0
	cp	r18, r24
	cpc	r19, r25
	in	r0, 63
	subi	r28, 181
	sbci	r29, 255
	ldd	r24, Y+62                       ; 2-byte Folded Reload
	ldd	r25, Y+63                       ; 2-byte Folded Reload
	subi	r28, 75
	sbci	r29, 0
	out	63, r0
	cpc	r24, r22
	cpc	r25, r23
	cpc	r12, r30
	cpc	r13, r31
	cpc	r12, r26
	cpc	r13, r27
	ldi	r22, 1
	brlo	.LBB1_12
; %bb.11:
	mov	r22, r1
.LBB1_12:
	andi	r22, 1
	andi	r23, 0
	in	r0, 63
	adiw	r28, 13
	ldd	r30, Y+62                       ; 2-byte Folded Reload
	ldd	r31, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 13
	out	63, r0
	subi	r30, 255
	sbci	r31, 255
	in	r0, 63
	adiw	r28, 11
	ldd	r18, Y+62                       ; 2-byte Folded Reload
	ldd	r19, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 11
	out	63, r0
	sbci	r18, 255
	sbci	r19, 255
	movw	r20, r12
	sbci	r20, 0
	sbci	r21, 0
	movw	r24, r12
	sbci	r24, 0
	sbci	r25, 0
	in	r0, 63
	adiw	r28, 43
	std	Y+63, r31                       ; 2-byte Folded Spill
	std	Y+62, r30                       ; 2-byte Folded Spill
	sbiw	r28, 43
	out	63, r0
	sub	r30, r22
	sbc	r31, r23
	in	r0, 63
	adiw	r28, 41
	std	Y+63, r19                       ; 2-byte Folded Spill
	std	Y+62, r18                       ; 2-byte Folded Spill
	sbiw	r28, 41
	out	63, r0
	movw	r22, r18
	sbci	r22, 0
	sbci	r23, 0
	std	Y+24, r21                       ; 2-byte Folded Spill
	std	Y+23, r20                       ; 2-byte Folded Spill
	movw	r22, r20
	sbci	r22, 0
	sbci	r23, 0
	movw	r22, r24
	sbci	r22, 0
	sbci	r23, 0
	lsl	r23
	mov	r22, r1
	rol	r22
	mov	r23, r1
	mov	r30, r1
	mov	r31, r1
	subi	r22, 1
	sbci	r23, 0
	sbci	r30, 0
	sbci	r31, 0
	movw	r26, r12
	sbci	r26, 255
	sbci	r27, 255
	movw	r8, r12
	movw	r16, r8
	sbci	r16, 255
	sbci	r17, 255
	cp	r10, r22
	cpc	r11, r23
	in	r0, 63
	subi	r28, 185
	sbci	r29, 255
	ldd	r18, Y+62                       ; 2-byte Folded Reload
	ldd	r19, Y+63                       ; 2-byte Folded Reload
	subi	r28, 71
	sbci	r29, 0
	out	63, r0
	cpc	r18, r30
	cpc	r19, r31
	cpc	r8, r26
	cpc	r9, r27
	cpc	r8, r16
	cpc	r9, r17
	movw	r22, r8
	ldi	r30, 1
	brlo	.LBB1_14
; %bb.13:
	mov	r30, r1
.LBB1_14:
	andi	r30, 1
	andi	r31, 0
	in	r0, 63
	adiw	r28, 7
	ldd	r26, Y+62                       ; 2-byte Folded Reload
	ldd	r27, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 7
	out	63, r0
	subi	r26, 255
	sbci	r27, 255
	in	r0, 63
	adiw	r28, 5
	ldd	r18, Y+62                       ; 2-byte Folded Reload
	ldd	r19, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 5
	out	63, r0
	sbci	r18, 255
	sbci	r19, 255
	movw	r20, r22
	sbci	r20, 0
	sbci	r21, 0
	sbci	r22, 0
	sbci	r23, 0
	in	r0, 63
	adiw	r28, 37
	std	Y+63, r27                       ; 2-byte Folded Spill
	std	Y+62, r26                       ; 2-byte Folded Spill
	sbiw	r28, 37
	out	63, r0
	sub	r26, r30
	sbc	r27, r31
	in	r0, 63
	adiw	r28, 39
	std	Y+63, r19                       ; 2-byte Folded Spill
	std	Y+62, r18                       ; 2-byte Folded Spill
	sbiw	r28, 39
	out	63, r0
	movw	r30, r18
	sbci	r30, 0
	sbci	r31, 0
	movw	r4, r20
	movw	r30, r20
	sbci	r30, 0
	sbci	r31, 0
	movw	r30, r22
	sbci	r30, 0
	sbci	r31, 0
	lsl	r31
	mov	r30, r1
	rol	r30
	mov	r31, r1
	mov	r26, r1
	mov	r27, r1
	subi	r30, 1
	sbci	r31, 0
	sbci	r26, 0
	sbci	r27, 0
	movw	r16, r8
	sbci	r16, 255
	sbci	r17, 255
	movw	r18, r8
	sbci	r18, 255
	sbci	r19, 255
	in	r0, 63
	subi	r28, 189
	sbci	r29, 255
	ldd	r20, Y+62                       ; 2-byte Folded Reload
	ldd	r21, Y+63                       ; 2-byte Folded Reload
	subi	r28, 67
	sbci	r29, 0
	out	63, r0
	cp	r20, r30
	cpc	r21, r31
	in	r0, 63
	adiw	r28, 63
	ldd	r20, Y+62                       ; 2-byte Folded Reload
	ldd	r21, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 63
	out	63, r0
	cpc	r20, r26
	cpc	r21, r27
	cpc	r8, r16
	cpc	r9, r17
	movw	r30, r8
	cpc	r30, r18
	cpc	r31, r19
	ldi	r26, 1
	brlo	.LBB1_16
; %bb.15:
	mov	r26, r1
.LBB1_16:
	movw	r2, r10
	andi	r26, 1
	andi	r27, 0
	in	r0, 63
	adiw	r28, 3
	ldd	r18, Y+62                       ; 2-byte Folded Reload
	ldd	r19, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 3
	out	63, r0
	subi	r18, 255
	sbci	r19, 255
	in	r0, 63
	adiw	r28, 1
	ldd	r20, Y+62                       ; 2-byte Folded Reload
	ldd	r21, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 1
	out	63, r0
	sbci	r20, 255
	sbci	r21, 255
	movw	r16, r30
	sbci	r16, 0
	sbci	r17, 0
	sbci	r30, 0
	sbci	r31, 0
	in	r0, 63
	adiw	r28, 35
	std	Y+63, r19                       ; 2-byte Folded Spill
	std	Y+62, r18                       ; 2-byte Folded Spill
	sbiw	r28, 35
	out	63, r0
	sub	r18, r26
	sbc	r19, r27
	movw	r14, r20
	movw	r18, r20
	sbci	r18, 0
	sbci	r19, 0
	std	Y+22, r17                       ; 2-byte Folded Spill
	std	Y+21, r16                       ; 2-byte Folded Spill
	movw	r18, r16
	sbci	r18, 0
	sbci	r19, 0
	movw	r18, r30
	sbci	r18, 0
	sbci	r19, 0
	lsl	r19
	mov	r18, r1
	rol	r18
	mov	r19, r1
	mov	r26, r1
	mov	r27, r1
	subi	r18, 1
	sbci	r19, 254
	sbci	r26, 255
	sbci	r27, 255
	movw	r16, r8
	sbci	r16, 255
	sbci	r17, 255
	movw	r20, r8
	sbci	r20, 255
	sbci	r21, 255
	ldd	r10, Y+61                       ; 2-byte Folded Reload
	ldd	r11, Y+62                       ; 2-byte Folded Reload
	cp	r10, r18
	cpc	r11, r19
	ldd	r18, Y+59                       ; 2-byte Folded Reload
	ldd	r19, Y+60                       ; 2-byte Folded Reload
	cpc	r18, r26
	cpc	r19, r27
	cpc	r8, r16
	cpc	r9, r17
	cpc	r8, r20
	cpc	r9, r21
	ldi	r20, 1
	brlo	.LBB1_18
; %bb.17:
	mov	r20, r1
.LBB1_18:
	andi	r20, 1
	andi	r21, 0
	movw	r12, r6
	movw	r18, r12
	sub	r18, r20
	sbc	r19, r21
	ldd	r18, Y+55                       ; 2-byte Folded Reload
	ldd	r19, Y+56                       ; 2-byte Folded Reload
	sbci	r18, 0
	sbci	r19, 0
	movw	r18, r8
	sbci	r18, 0
	sbci	r19, 0
	movw	r18, r8
	sbci	r18, 0
	sbci	r19, 0
	lsl	r19
	mov	r18, r1
	rol	r18
	mov	r19, r1
	ldi	r20, 1
	ldi	r21, 0
	eor	r20, r18
	eor	r21, r19
	std	Y+50, r21                       ; 2-byte Folded Spill
	std	Y+49, r20                       ; 2-byte Folded Spill
	in	r0, 63
	subi	r28, 91
	sbci	r29, 255
	std	Y+63, r21
	std	Y+62, r20
	subi	r28, 165
	sbci	r29, 0
	out	63, r0
	ldd	r18, Y+57                       ; 2-byte Folded Reload
	ldd	r19, Y+58                       ; 2-byte Folded Reload
	subi	r18, 9
	sbci	r19, 100
	std	Y+48, r19                       ; 2-byte Folded Spill
	std	Y+47, r18                       ; 2-byte Folded Spill
	in	r0, 63
	adiw	r28, 9
	ldd	r18, Y+62                       ; 2-byte Folded Reload
	ldd	r19, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 9
	out	63, r0
	sbci	r18, 56
	sbci	r19, 145
	std	Y+46, r19                       ; 2-byte Folded Spill
	std	Y+45, r18                       ; 2-byte Folded Spill
	movw	r18, r8
	sbci	r18, 0
	sbci	r19, 0
	movw	r18, r8
	sbci	r18, 0
	sbci	r19, 0
	lsl	r19
	sbc	r18, r18
	mov	r19, r18
	in	r0, 63
	adiw	r28, 61
	ldd	r20, Y+62                       ; 2-byte Folded Reload
	ldd	r21, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 61
	out	63, r0
	add	r20, r18
	adc	r21, r19
	in	r0, 63
	adiw	r28, 61
	std	Y+63, r21                       ; 2-byte Folded Spill
	std	Y+62, r20                       ; 2-byte Folded Spill
	sbiw	r28, 61
	out	63, r0
	in	r0, 63
	subi	r28, 187
	sbci	r29, 255
	ldd	r20, Y+62                       ; 2-byte Folded Reload
	ldd	r21, Y+63                       ; 2-byte Folded Reload
	subi	r28, 69
	sbci	r29, 0
	out	63, r0
	adc	r20, r18
	adc	r21, r19
	in	r0, 63
	subi	r28, 187
	sbci	r29, 255
	std	Y+63, r21                       ; 2-byte Folded Spill
	std	Y+62, r20                       ; 2-byte Folded Spill
	subi	r28, 69
	sbci	r29, 0
	out	63, r0
	ldd	r20, Y+41                       ; 2-byte Folded Reload
	ldd	r21, Y+42                       ; 2-byte Folded Reload
	adc	r20, r18
	adc	r21, r19
	ldd	r20, Y+43                       ; 2-byte Folded Reload
	ldd	r21, Y+44                       ; 2-byte Folded Reload
	adc	r20, r18
	adc	r21, r19
	lsl	r21
	sbc	r26, r26
	mov	r27, r26
	in	r0, 63
	subi	r28, 167
	sbci	r29, 255
	ldd	r20, Y+62                       ; 2-byte Folded Reload
	ldd	r21, Y+63                       ; 2-byte Folded Reload
	subi	r28, 89
	sbci	r29, 0
	out	63, r0
	add	r20, r26
	adc	r21, r27
	in	r0, 63
	subi	r28, 169
	sbci	r29, 255
	ldd	r16, Y+62                       ; 2-byte Folded Reload
	ldd	r17, Y+63                       ; 2-byte Folded Reload
	subi	r28, 87
	sbci	r29, 0
	out	63, r0
	adc	r16, r26
	adc	r17, r27
	movw	r18, r26
	adc	r18, r8
	adc	r19, r9
	adc	r26, r8
	adc	r27, r9
	subi	r20, 174
	sbci	r21, 71
	std	Y+44, r21                       ; 2-byte Folded Spill
	std	Y+43, r20                       ; 2-byte Folded Spill
	sbci	r16, 156
	sbci	r17, 137
	std	Y+42, r17                       ; 2-byte Folded Spill
	std	Y+41, r16                       ; 2-byte Folded Spill
	sbci	r18, 0
	sbci	r19, 0
	sbci	r26, 0
	sbci	r27, 0
	lsl	r27
	sbc	r18, r18
	mov	r19, r18
	in	r0, 63
	adiw	r28, 59
	ldd	r20, Y+62                       ; 2-byte Folded Reload
	ldd	r21, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 59
	out	63, r0
	add	r20, r18
	adc	r21, r19
	in	r0, 63
	adiw	r28, 59
	std	Y+63, r21                       ; 2-byte Folded Spill
	std	Y+62, r20                       ; 2-byte Folded Spill
	sbiw	r28, 59
	out	63, r0
	in	r0, 63
	adiw	r28, 57
	ldd	r20, Y+62                       ; 2-byte Folded Reload
	ldd	r21, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 57
	out	63, r0
	adc	r20, r18
	adc	r21, r19
	in	r0, 63
	adiw	r28, 57
	std	Y+63, r21                       ; 2-byte Folded Spill
	std	Y+62, r20                       ; 2-byte Folded Spill
	sbiw	r28, 57
	out	63, r0
	ldd	r20, Y+37                       ; 2-byte Folded Reload
	ldd	r21, Y+38                       ; 2-byte Folded Reload
	adc	r20, r18
	adc	r21, r19
	ldd	r20, Y+39                       ; 2-byte Folded Reload
	ldd	r21, Y+40                       ; 2-byte Folded Reload
	adc	r20, r18
	adc	r21, r19
	lsl	r21
	sbc	r26, r26
	mov	r27, r26
	in	r0, 63
	subi	r28, 171
	sbci	r29, 255
	ldd	r20, Y+62                       ; 2-byte Folded Reload
	ldd	r21, Y+63                       ; 2-byte Folded Reload
	subi	r28, 85
	sbci	r29, 0
	out	63, r0
	add	r20, r26
	adc	r21, r27
	in	r0, 63
	subi	r28, 173
	sbci	r29, 255
	ldd	r16, Y+62                       ; 2-byte Folded Reload
	ldd	r17, Y+63                       ; 2-byte Folded Reload
	subi	r28, 83
	sbci	r29, 0
	out	63, r0
	adc	r16, r26
	adc	r17, r27
	movw	r18, r26
	adc	r18, r8
	adc	r19, r9
	adc	r26, r8
	adc	r27, r9
	subi	r20, 208
	sbci	r21, 165
	std	Y+40, r21                       ; 2-byte Folded Spill
	std	Y+39, r20                       ; 2-byte Folded Spill
	sbci	r16, 9
	sbci	r17, 247
	std	Y+38, r17                       ; 2-byte Folded Spill
	std	Y+37, r16                       ; 2-byte Folded Spill
	sbci	r18, 0
	sbci	r19, 0
	sbci	r26, 0
	sbci	r27, 0
	lsl	r27
	sbc	r18, r18
	mov	r19, r18
	in	r0, 63
	adiw	r28, 55
	ldd	r20, Y+62                       ; 2-byte Folded Reload
	ldd	r21, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 55
	out	63, r0
	add	r20, r18
	adc	r21, r19
	in	r0, 63
	adiw	r28, 55
	std	Y+63, r21                       ; 2-byte Folded Spill
	std	Y+62, r20                       ; 2-byte Folded Spill
	sbiw	r28, 55
	out	63, r0
	in	r0, 63
	adiw	r28, 53
	ldd	r20, Y+62                       ; 2-byte Folded Reload
	ldd	r21, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 53
	out	63, r0
	adc	r20, r18
	adc	r21, r19
	in	r0, 63
	adiw	r28, 53
	std	Y+63, r21                       ; 2-byte Folded Spill
	std	Y+62, r20                       ; 2-byte Folded Spill
	sbiw	r28, 53
	out	63, r0
	ldd	r20, Y+33                       ; 2-byte Folded Reload
	ldd	r21, Y+34                       ; 2-byte Folded Reload
	adc	r20, r18
	adc	r21, r19
	ldd	r20, Y+35                       ; 2-byte Folded Reload
	ldd	r21, Y+36                       ; 2-byte Folded Reload
	adc	r20, r18
	adc	r21, r19
	lsl	r21
	sbc	r26, r26
	mov	r27, r26
	in	r0, 63
	subi	r28, 175
	sbci	r29, 255
	ldd	r20, Y+62                       ; 2-byte Folded Reload
	ldd	r21, Y+63                       ; 2-byte Folded Reload
	subi	r28, 81
	sbci	r29, 0
	out	63, r0
	add	r20, r26
	adc	r21, r27
	in	r0, 63
	subi	r28, 183
	sbci	r29, 255
	ldd	r16, Y+62                       ; 2-byte Folded Reload
	ldd	r17, Y+63                       ; 2-byte Folded Reload
	subi	r28, 73
	sbci	r29, 0
	out	63, r0
	adc	r16, r26
	adc	r17, r27
	movw	r18, r26
	adc	r18, r8
	adc	r19, r9
	adc	r26, r8
	adc	r27, r9
	subi	r20, 107
	sbci	r21, 150
	std	Y+36, r21                       ; 2-byte Folded Spill
	std	Y+35, r20                       ; 2-byte Folded Spill
	sbci	r16, 47
	sbci	r17, 191
	std	Y+34, r17                       ; 2-byte Folded Spill
	std	Y+33, r16                       ; 2-byte Folded Spill
	sbci	r18, 0
	sbci	r19, 0
	sbci	r26, 0
	sbci	r27, 0
	lsl	r27
	sbc	r18, r18
	mov	r19, r18
	in	r0, 63
	adiw	r28, 51
	ldd	r20, Y+62                       ; 2-byte Folded Reload
	ldd	r21, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 51
	out	63, r0
	add	r20, r18
	adc	r21, r19
	in	r0, 63
	adiw	r28, 51
	std	Y+63, r21                       ; 2-byte Folded Spill
	std	Y+62, r20                       ; 2-byte Folded Spill
	sbiw	r28, 51
	out	63, r0
	in	r0, 63
	adiw	r28, 49
	ldd	r20, Y+62                       ; 2-byte Folded Reload
	ldd	r21, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 49
	out	63, r0
	adc	r20, r18
	adc	r21, r19
	in	r0, 63
	adiw	r28, 49
	std	Y+63, r21                       ; 2-byte Folded Spill
	std	Y+62, r20                       ; 2-byte Folded Spill
	sbiw	r28, 49
	out	63, r0
	ldd	r20, Y+29                       ; 2-byte Folded Reload
	ldd	r21, Y+30                       ; 2-byte Folded Reload
	adc	r20, r18
	adc	r21, r19
	ldd	r20, Y+31                       ; 2-byte Folded Reload
	ldd	r21, Y+32                       ; 2-byte Folded Reload
	adc	r20, r18
	adc	r21, r19
	lsl	r21
	sbc	r18, r18
	mov	r19, r18
	in	r0, 63
	subi	r28, 191
	sbci	r29, 255
	ldd	r26, Y+62                       ; 2-byte Folded Reload
	ldd	r27, Y+63                       ; 2-byte Folded Reload
	subi	r28, 65
	sbci	r29, 0
	out	63, r0
	add	r26, r18
	adc	r27, r19
	in	r0, 63
	subi	r28, 177
	sbci	r29, 255
	ldd	r16, Y+62                       ; 2-byte Folded Reload
	ldd	r17, Y+63                       ; 2-byte Folded Reload
	subi	r28, 79
	sbci	r29, 0
	out	63, r0
	adc	r16, r18
	adc	r17, r19
	movw	r20, r18
	adc	r20, r8
	adc	r21, r9
	adc	r18, r8
	adc	r19, r9
	subi	r26, 250
	sbci	r27, 255
	std	Y+32, r27                       ; 2-byte Folded Spill
	std	Y+31, r26                       ; 2-byte Folded Spill
	sbci	r16, 255
	sbci	r17, 255
	std	Y+30, r17                       ; 2-byte Folded Spill
	std	Y+29, r16                       ; 2-byte Folded Spill
	sbci	r20, 0
	sbci	r21, 0
	sbci	r18, 0
	sbci	r19, 0
	lsl	r19
	sbc	r18, r18
	mov	r19, r18
	in	r0, 63
	adiw	r28, 47
	ldd	r20, Y+62                       ; 2-byte Folded Reload
	ldd	r21, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 47
	out	63, r0
	add	r20, r18
	adc	r21, r19
	in	r0, 63
	adiw	r28, 47
	std	Y+63, r21                       ; 2-byte Folded Spill
	std	Y+62, r20                       ; 2-byte Folded Spill
	sbiw	r28, 47
	out	63, r0
	in	r0, 63
	adiw	r28, 45
	ldd	r20, Y+62                       ; 2-byte Folded Reload
	ldd	r21, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 45
	out	63, r0
	adc	r20, r18
	adc	r21, r19
	in	r0, 63
	adiw	r28, 45
	std	Y+63, r21                       ; 2-byte Folded Spill
	std	Y+62, r20                       ; 2-byte Folded Spill
	sbiw	r28, 45
	out	63, r0
	ldd	r20, Y+25                       ; 2-byte Folded Reload
	ldd	r21, Y+26                       ; 2-byte Folded Reload
	adc	r20, r18
	adc	r21, r19
	ldd	r20, Y+27                       ; 2-byte Folded Reload
	ldd	r21, Y+28                       ; 2-byte Folded Reload
	adc	r20, r18
	adc	r21, r19
	lsl	r21
	sbc	r18, r18
	mov	r19, r18
	in	r0, 63
	subi	r28, 179
	sbci	r29, 255
	ldd	r26, Y+62                       ; 2-byte Folded Reload
	ldd	r27, Y+63                       ; 2-byte Folded Reload
	subi	r28, 77
	sbci	r29, 0
	out	63, r0
	add	r26, r18
	adc	r27, r19
	in	r0, 63
	subi	r28, 181
	sbci	r29, 255
	ldd	r16, Y+62                       ; 2-byte Folded Reload
	ldd	r17, Y+63                       ; 2-byte Folded Reload
	subi	r28, 75
	sbci	r29, 0
	out	63, r0
	adc	r16, r18
	adc	r17, r19
	movw	r20, r18
	adc	r20, r8
	adc	r21, r9
	adc	r18, r8
	adc	r19, r9
	subi	r26, 255
	sbci	r27, 255
	std	Y+28, r27                       ; 2-byte Folded Spill
	std	Y+27, r26                       ; 2-byte Folded Spill
	sbci	r16, 255
	sbci	r17, 255
	std	Y+26, r17                       ; 2-byte Folded Spill
	std	Y+25, r16                       ; 2-byte Folded Spill
	sbci	r20, 0
	sbci	r21, 0
	sbci	r18, 0
	sbci	r19, 0
	lsl	r19
	sbc	r18, r18
	mov	r19, r18
	in	r0, 63
	adiw	r28, 43
	ldd	r20, Y+62                       ; 2-byte Folded Reload
	ldd	r21, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 43
	out	63, r0
	add	r20, r18
	adc	r21, r19
	in	r0, 63
	adiw	r28, 43
	std	Y+63, r21                       ; 2-byte Folded Spill
	std	Y+62, r20                       ; 2-byte Folded Spill
	sbiw	r28, 43
	out	63, r0
	in	r0, 63
	adiw	r28, 41
	ldd	r20, Y+62                       ; 2-byte Folded Reload
	ldd	r21, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 41
	out	63, r0
	adc	r20, r18
	adc	r21, r19
	in	r0, 63
	adiw	r28, 41
	std	Y+63, r21                       ; 2-byte Folded Spill
	std	Y+62, r20                       ; 2-byte Folded Spill
	sbiw	r28, 41
	out	63, r0
	ldd	r20, Y+23                       ; 2-byte Folded Reload
	ldd	r21, Y+24                       ; 2-byte Folded Reload
	adc	r20, r18
	adc	r21, r19
	adc	r24, r18
	adc	r25, r19
	lsl	r25
	sbc	r24, r24
	mov	r25, r24
	std	Y+20, r3                        ; 2-byte Folded Spill
	std	Y+19, r2                        ; 2-byte Folded Spill
	movw	r20, r2
	add	r20, r24
	adc	r21, r25
	in	r0, 63
	subi	r28, 185
	sbci	r29, 255
	ldd	r26, Y+62                       ; 2-byte Folded Reload
	ldd	r27, Y+63                       ; 2-byte Folded Reload
	subi	r28, 71
	sbci	r29, 0
	out	63, r0
	adc	r26, r24
	adc	r27, r25
	movw	r18, r24
	adc	r18, r8
	adc	r19, r9
	adc	r24, r8
	adc	r25, r9
	subi	r20, 255
	sbci	r21, 255
	std	Y+24, r21                       ; 2-byte Folded Spill
	std	Y+23, r20                       ; 2-byte Folded Spill
	sbci	r26, 255
	sbci	r27, 255
	std	Y+18, r27                       ; 2-byte Folded Spill
	std	Y+17, r26                       ; 2-byte Folded Spill
	sbci	r18, 0
	sbci	r19, 0
	sbci	r24, 0
	sbci	r25, 0
	lsl	r25
	sbc	r24, r24
	mov	r25, r24
	in	r0, 63
	adiw	r28, 37
	ldd	r18, Y+62                       ; 2-byte Folded Reload
	ldd	r19, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 37
	out	63, r0
	add	r18, r24
	adc	r19, r25
	in	r0, 63
	adiw	r28, 37
	std	Y+63, r19                       ; 2-byte Folded Spill
	std	Y+62, r18                       ; 2-byte Folded Spill
	sbiw	r28, 37
	out	63, r0
	in	r0, 63
	adiw	r28, 39
	ldd	r18, Y+62                       ; 2-byte Folded Reload
	ldd	r19, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 39
	out	63, r0
	adc	r18, r24
	adc	r19, r25
	in	r0, 63
	adiw	r28, 39
	std	Y+63, r19                       ; 2-byte Folded Spill
	std	Y+62, r18                       ; 2-byte Folded Spill
	sbiw	r28, 39
	out	63, r0
	adc	r4, r24
	adc	r5, r25
	adc	r22, r24
	adc	r23, r25
	lsl	r23
	sbc	r24, r24
	mov	r25, r24
	in	r0, 63
	subi	r28, 189
	sbci	r29, 255
	ldd	r20, Y+62                       ; 2-byte Folded Reload
	ldd	r21, Y+63                       ; 2-byte Folded Reload
	subi	r28, 67
	sbci	r29, 0
	out	63, r0
	add	r20, r24
	adc	r21, r25
	in	r0, 63
	adiw	r28, 63
	ldd	r22, Y+62                       ; 2-byte Folded Reload
	ldd	r23, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 63
	out	63, r0
	adc	r22, r24
	adc	r23, r25
	movw	r18, r24
	adc	r18, r8
	adc	r19, r9
	adc	r24, r8
	adc	r25, r9
	subi	r20, 255
	sbci	r21, 255
	std	Y+16, r21                       ; 2-byte Folded Spill
	std	Y+15, r20                       ; 2-byte Folded Spill
	sbci	r22, 255
	sbci	r23, 255
	std	Y+14, r23                       ; 2-byte Folded Spill
	std	Y+13, r22                       ; 2-byte Folded Spill
	sbci	r18, 0
	sbci	r19, 0
	sbci	r24, 0
	sbci	r25, 0
	lsl	r25
	sbc	r24, r24
	mov	r25, r24
	in	r0, 63
	adiw	r28, 35
	ldd	r18, Y+62                       ; 2-byte Folded Reload
	ldd	r19, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 35
	out	63, r0
	add	r18, r24
	adc	r19, r25
	in	r0, 63
	adiw	r28, 35
	std	Y+63, r19                       ; 2-byte Folded Spill
	std	Y+62, r18                       ; 2-byte Folded Spill
	sbiw	r28, 35
	out	63, r0
	adc	r14, r24
	adc	r15, r25
	std	Y+12, r15                       ; 2-byte Folded Spill
	std	Y+11, r14                       ; 2-byte Folded Spill
	ldd	r18, Y+21                       ; 2-byte Folded Reload
	ldd	r19, Y+22                       ; 2-byte Folded Reload
	adc	r18, r24
	adc	r19, r25
	adc	r30, r24
	adc	r31, r25
	lsl	r31
	sbc	r20, r20
	mov	r21, r20
	ldd	r14, Y+61                       ; 2-byte Folded Reload
	ldd	r15, Y+62                       ; 2-byte Folded Reload
	movw	r26, r14
	add	r26, r20
	adc	r27, r21
	ldd	r16, Y+59                       ; 2-byte Folded Reload
	ldd	r17, Y+60                       ; 2-byte Folded Reload
	movw	r18, r16
	adc	r18, r20
	adc	r19, r21
	movw	r22, r20
	adc	r22, r8
	adc	r23, r9
	adc	r20, r8
	adc	r21, r9
	subi	r26, 255
	sbci	r27, 1
	sbci	r18, 0
	sbci	r19, 0
	sbci	r22, 0
	sbci	r23, 0
	sbci	r20, 0
	sbci	r21, 0
	lsl	r21
	sbc	r30, r30
	mov	r31, r30
	movw	r6, r30
	add	r6, r12
	adc	r7, r13
	ldd	r10, Y+55                       ; 2-byte Folded Reload
	ldd	r11, Y+56                       ; 2-byte Folded Reload
	adc	r30, r10
	adc	r31, r11
	movw	r2, r8
	in	r0, 63
	subi	r28, 91
	sbci	r29, 255
	ldd	r24, Y+62
	ldd	r25, Y+63
	subi	r28, 165
	sbci	r29, 0
	out	63, r0
	movw	r20, r24
	lsl	r21
	sbc	r21, r21
	mov	r20, r21
	mov	r22, r21
	movw	r4, r20
	lsl	r22
	sbc	r20, r20
	mov	r21, r20
	movw	r22, r2
	sub	r22, r24
	sbc	r23, r25
	std	Y+22, r23                       ; 2-byte Folded Spill
	std	Y+21, r22                       ; 2-byte Folded Spill
	movw	r22, r4
	sbc	r8, r22
	sbc	r9, r23
	std	Y+8, r9                         ; 2-byte Folded Spill
	std	Y+7, r8                         ; 2-byte Folded Spill
	movw	r4, r2
	sbc	r4, r20
	sbc	r5, r21
	movw	r8, r2
	sbc	r8, r20
	sbc	r9, r21
	and	r30, r8
	and	r31, r9
	subi	r24, 1
	sbci	r25, 0
	std	Y+10, r25                       ; 2-byte Folded Spill
	std	Y+9, r24                        ; 2-byte Folded Spill
	sbci	r22, 0
	sbci	r23, 0
	movw	r2, r22
	movw	r22, r20
	sbci	r22, 0
	sbci	r23, 0
	sbci	r20, 0
	sbci	r21, 0
	and	r10, r20
	and	r11, r21
	or	r10, r30
	or	r11, r31
	movw	r24, r10
	ldd	r10, Y+53                       ; 2-byte Folded Reload
	ldd	r11, Y+54                       ; 2-byte Folded Reload
	movw	r30, r10
	subi	r30, 192
	sbci	r31, 255
	std	Z+7, r25
	std	Z+6, r24
	and	r6, r4
	and	r7, r5
	and	r12, r22
	and	r13, r23
	or	r12, r6
	or	r13, r7
	std	Z+5, r13
	std	Z+4, r12
	ldd	r12, Y+7                        ; 2-byte Folded Reload
	ldd	r13, Y+8                        ; 2-byte Folded Reload
	and	r18, r12
	and	r19, r13
	and	r16, r2
	and	r17, r3
	or	r16, r18
	or	r17, r19
	std	Z+3, r17
	std	Z+2, r16
	ldd	r16, Y+21                       ; 2-byte Folded Reload
	ldd	r17, Y+22                       ; 2-byte Folded Reload
	and	r26, r16
	and	r27, r17
	ldd	r18, Y+9                        ; 2-byte Folded Reload
	ldd	r19, Y+10                       ; 2-byte Folded Reload
	and	r14, r18
	and	r15, r19
	or	r14, r26
	or	r15, r27
	std	Z+1, r15
	st	Z, r14
	ldd	r30, Y+11                       ; 2-byte Folded Reload
	ldd	r31, Y+12                       ; 2-byte Folded Reload
	and	r30, r8
	and	r31, r9
	in	r0, 63
	adiw	r28, 1
	ldd	r24, Y+62                       ; 2-byte Folded Reload
	ldd	r25, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 1
	out	63, r0
	and	r24, r20
	and	r25, r21
	or	r24, r30
	or	r25, r31
	movw	r30, r10
	std	Z+63, r25
	std	Z+62, r24
	in	r0, 63
	adiw	r28, 35
	ldd	r26, Y+62                       ; 2-byte Folded Reload
	ldd	r27, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 35
	out	63, r0
	and	r26, r4
	and	r27, r5
	in	r0, 63
	adiw	r28, 3
	ldd	r24, Y+62                       ; 2-byte Folded Reload
	ldd	r25, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 3
	out	63, r0
	and	r24, r22
	and	r25, r23
	or	r24, r26
	or	r25, r27
	std	Z+61, r25
	std	Z+60, r24
	movw	r14, r12
	ldd	r26, Y+13                       ; 2-byte Folded Reload
	ldd	r27, Y+14                       ; 2-byte Folded Reload
	and	r26, r14
	and	r27, r15
	in	r0, 63
	adiw	r28, 63
	ldd	r24, Y+62                       ; 2-byte Folded Reload
	ldd	r25, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 63
	out	63, r0
	and	r24, r2
	and	r25, r3
	movw	r10, r2
	or	r24, r26
	or	r25, r27
	std	Z+59, r25
	std	Z+58, r24
	ldd	r12, Y+15                       ; 2-byte Folded Reload
	ldd	r13, Y+16                       ; 2-byte Folded Reload
	and	r12, r16
	and	r13, r17
	in	r0, 63
	subi	r28, 189
	sbci	r29, 255
	ldd	r24, Y+62                       ; 2-byte Folded Reload
	ldd	r25, Y+63                       ; 2-byte Folded Reload
	subi	r28, 67
	sbci	r29, 0
	out	63, r0
	and	r24, r18
	and	r25, r19
	movw	r26, r18
	or	r24, r12
	or	r25, r13
	std	Z+57, r25
	std	Z+56, r24
	in	r0, 63
	adiw	r28, 39
	ldd	r18, Y+62                       ; 2-byte Folded Reload
	ldd	r19, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 39
	out	63, r0
	and	r18, r8
	and	r19, r9
	in	r0, 63
	adiw	r28, 5
	ldd	r24, Y+62                       ; 2-byte Folded Reload
	ldd	r25, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 5
	out	63, r0
	and	r24, r20
	and	r25, r21
	or	r24, r18
	or	r25, r19
	std	Z+55, r25
	std	Z+54, r24
	in	r0, 63
	adiw	r28, 37
	ldd	r18, Y+62                       ; 2-byte Folded Reload
	ldd	r19, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 37
	out	63, r0
	and	r18, r4
	and	r19, r5
	in	r0, 63
	adiw	r28, 7
	ldd	r24, Y+62                       ; 2-byte Folded Reload
	ldd	r25, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 7
	out	63, r0
	and	r24, r22
	and	r25, r23
	or	r24, r18
	or	r25, r19
	std	Z+53, r25
	std	Z+52, r24
	ldd	r18, Y+17                       ; 2-byte Folded Reload
	ldd	r19, Y+18                       ; 2-byte Folded Reload
	and	r18, r14
	and	r19, r15
	in	r0, 63
	subi	r28, 185
	sbci	r29, 255
	ldd	r24, Y+62                       ; 2-byte Folded Reload
	ldd	r25, Y+63                       ; 2-byte Folded Reload
	subi	r28, 71
	sbci	r29, 0
	out	63, r0
	and	r24, r10
	and	r25, r11
	or	r24, r18
	or	r25, r19
	std	Z+51, r25
	std	Z+50, r24
	ldd	r18, Y+23                       ; 2-byte Folded Reload
	ldd	r19, Y+24                       ; 2-byte Folded Reload
	and	r18, r16
	and	r19, r17
	ldd	r24, Y+19                       ; 2-byte Folded Reload
	ldd	r25, Y+20                       ; 2-byte Folded Reload
	and	r24, r26
	and	r25, r27
	or	r24, r18
	or	r25, r19
	std	Z+49, r25
	std	Z+48, r24
	in	r0, 63
	adiw	r28, 41
	ldd	r18, Y+62                       ; 2-byte Folded Reload
	ldd	r19, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 41
	out	63, r0
	and	r18, r8
	and	r19, r9
	in	r0, 63
	adiw	r28, 11
	ldd	r24, Y+62                       ; 2-byte Folded Reload
	ldd	r25, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 11
	out	63, r0
	and	r24, r20
	and	r25, r21
	or	r24, r18
	or	r25, r19
	std	Z+47, r25
	std	Z+46, r24
	in	r0, 63
	adiw	r28, 43
	ldd	r18, Y+62                       ; 2-byte Folded Reload
	ldd	r19, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 43
	out	63, r0
	and	r18, r4
	and	r19, r5
	in	r0, 63
	adiw	r28, 13
	ldd	r24, Y+62                       ; 2-byte Folded Reload
	ldd	r25, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 13
	out	63, r0
	and	r24, r22
	and	r25, r23
	movw	r12, r22
	or	r24, r18
	or	r25, r19
	std	Z+45, r25
	std	Z+44, r24
	ldd	r18, Y+25                       ; 2-byte Folded Reload
	ldd	r19, Y+26                       ; 2-byte Folded Reload
	and	r18, r14
	and	r19, r15
	in	r0, 63
	subi	r28, 181
	sbci	r29, 255
	ldd	r24, Y+62                       ; 2-byte Folded Reload
	ldd	r25, Y+63                       ; 2-byte Folded Reload
	subi	r28, 75
	sbci	r29, 0
	out	63, r0
	and	r24, r10
	and	r25, r11
	or	r24, r18
	or	r25, r19
	std	Z+43, r25
	std	Z+42, r24
	ldd	r18, Y+27                       ; 2-byte Folded Reload
	ldd	r19, Y+28                       ; 2-byte Folded Reload
	and	r18, r16
	and	r19, r17
	in	r0, 63
	subi	r28, 179
	sbci	r29, 255
	ldd	r24, Y+62                       ; 2-byte Folded Reload
	ldd	r25, Y+63                       ; 2-byte Folded Reload
	subi	r28, 77
	sbci	r29, 0
	out	63, r0
	and	r24, r26
	and	r25, r27
	or	r24, r18
	or	r25, r19
	std	Z+41, r25
	std	Z+40, r24
	in	r0, 63
	adiw	r28, 45
	ldd	r18, Y+62                       ; 2-byte Folded Reload
	ldd	r19, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 45
	out	63, r0
	and	r18, r8
	and	r19, r9
	in	r0, 63
	adiw	r28, 15
	ldd	r24, Y+62                       ; 2-byte Folded Reload
	ldd	r25, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 15
	out	63, r0
	and	r24, r20
	and	r25, r21
	or	r24, r18
	or	r25, r19
	std	Z+39, r25
	std	Z+38, r24
	in	r0, 63
	adiw	r28, 47
	ldd	r18, Y+62                       ; 2-byte Folded Reload
	ldd	r19, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 47
	out	63, r0
	and	r18, r4
	and	r19, r5
	in	r0, 63
	adiw	r28, 17
	ldd	r24, Y+62                       ; 2-byte Folded Reload
	ldd	r25, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 17
	out	63, r0
	and	r24, r12
	and	r25, r13
	or	r24, r18
	or	r25, r19
	std	Z+37, r25
	std	Z+36, r24
	ldd	r18, Y+29                       ; 2-byte Folded Reload
	ldd	r19, Y+30                       ; 2-byte Folded Reload
	and	r18, r14
	and	r19, r15
	in	r0, 63
	subi	r28, 177
	sbci	r29, 255
	ldd	r24, Y+62                       ; 2-byte Folded Reload
	ldd	r25, Y+63                       ; 2-byte Folded Reload
	subi	r28, 79
	sbci	r29, 0
	out	63, r0
	and	r24, r10
	and	r25, r11
	or	r24, r18
	or	r25, r19
	std	Z+35, r25
	std	Z+34, r24
	ldd	r24, Y+31                       ; 2-byte Folded Reload
	ldd	r25, Y+32                       ; 2-byte Folded Reload
	and	r24, r16
	and	r25, r17
	in	r0, 63
	subi	r28, 191
	sbci	r29, 255
	ldd	r2, Y+62                        ; 2-byte Folded Reload
	ldd	r3, Y+63                        ; 2-byte Folded Reload
	subi	r28, 65
	sbci	r29, 0
	out	63, r0
	and	r2, r26
	and	r3, r27
	or	r2, r24
	or	r3, r25
	std	Z+33, r3
	std	Z+32, r2
	in	r0, 63
	adiw	r28, 49
	ldd	r18, Y+62                       ; 2-byte Folded Reload
	ldd	r19, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 49
	out	63, r0
	and	r18, r8
	and	r19, r9
	in	r0, 63
	adiw	r28, 19
	ldd	r24, Y+62                       ; 2-byte Folded Reload
	ldd	r25, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 19
	out	63, r0
	and	r24, r20
	and	r25, r21
	or	r24, r18
	or	r25, r19
	std	Z+31, r25
	std	Z+30, r24
	in	r0, 63
	adiw	r28, 51
	ldd	r18, Y+62                       ; 2-byte Folded Reload
	ldd	r19, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 51
	out	63, r0
	and	r18, r4
	and	r19, r5
	in	r0, 63
	adiw	r28, 21
	ldd	r24, Y+62                       ; 2-byte Folded Reload
	ldd	r25, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 21
	out	63, r0
	and	r24, r12
	and	r25, r13
	or	r24, r18
	or	r25, r19
	std	Z+29, r25
	std	Z+28, r24
	ldd	r24, Y+33                       ; 2-byte Folded Reload
	ldd	r25, Y+34                       ; 2-byte Folded Reload
	and	r24, r14
	and	r25, r15
	in	r0, 63
	subi	r28, 183
	sbci	r29, 255
	ldd	r2, Y+62                        ; 2-byte Folded Reload
	ldd	r3, Y+63                        ; 2-byte Folded Reload
	subi	r28, 73
	sbci	r29, 0
	out	63, r0
	and	r2, r10
	and	r3, r11
	or	r2, r24
	or	r3, r25
	std	Z+27, r3
	std	Z+26, r2
	ldd	r18, Y+35                       ; 2-byte Folded Reload
	ldd	r19, Y+36                       ; 2-byte Folded Reload
	and	r18, r16
	and	r19, r17
	in	r0, 63
	subi	r28, 175
	sbci	r29, 255
	ldd	r24, Y+62                       ; 2-byte Folded Reload
	ldd	r25, Y+63                       ; 2-byte Folded Reload
	subi	r28, 81
	sbci	r29, 0
	out	63, r0
	and	r24, r26
	and	r25, r27
	or	r24, r18
	or	r25, r19
	std	Z+25, r25
	std	Z+24, r24
	in	r0, 63
	adiw	r28, 53
	ldd	r18, Y+62                       ; 2-byte Folded Reload
	ldd	r19, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 53
	out	63, r0
	and	r18, r8
	and	r19, r9
	in	r0, 63
	adiw	r28, 23
	ldd	r24, Y+62                       ; 2-byte Folded Reload
	ldd	r25, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 23
	out	63, r0
	and	r24, r20
	and	r25, r21
	or	r24, r18
	or	r25, r19
	std	Z+23, r25
	std	Z+22, r24
	in	r0, 63
	adiw	r28, 55
	ldd	r18, Y+62                       ; 2-byte Folded Reload
	ldd	r19, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 55
	out	63, r0
	and	r18, r4
	and	r19, r5
	in	r0, 63
	adiw	r28, 25
	ldd	r24, Y+62                       ; 2-byte Folded Reload
	ldd	r25, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 25
	out	63, r0
	and	r24, r12
	and	r25, r13
	or	r24, r18
	or	r25, r19
	std	Z+21, r25
	std	Z+20, r24
	ldd	r18, Y+37                       ; 2-byte Folded Reload
	ldd	r19, Y+38                       ; 2-byte Folded Reload
	and	r18, r14
	and	r19, r15
	in	r0, 63
	subi	r28, 173
	sbci	r29, 255
	ldd	r24, Y+62                       ; 2-byte Folded Reload
	ldd	r25, Y+63                       ; 2-byte Folded Reload
	subi	r28, 83
	sbci	r29, 0
	out	63, r0
	movw	r22, r10
	and	r24, r22
	and	r25, r23
	or	r24, r18
	or	r25, r19
	std	Z+19, r25
	std	Z+18, r24
	ldd	r18, Y+39                       ; 2-byte Folded Reload
	ldd	r19, Y+40                       ; 2-byte Folded Reload
	and	r18, r16
	and	r19, r17
	in	r0, 63
	subi	r28, 171
	sbci	r29, 255
	ldd	r24, Y+62                       ; 2-byte Folded Reload
	ldd	r25, Y+63                       ; 2-byte Folded Reload
	subi	r28, 85
	sbci	r29, 0
	out	63, r0
	and	r24, r26
	and	r25, r27
	or	r24, r18
	or	r25, r19
	std	Z+17, r25
	std	Z+16, r24
	in	r0, 63
	adiw	r28, 57
	ldd	r18, Y+62                       ; 2-byte Folded Reload
	ldd	r19, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 57
	out	63, r0
	and	r18, r8
	and	r19, r9
	in	r0, 63
	adiw	r28, 27
	ldd	r24, Y+62                       ; 2-byte Folded Reload
	ldd	r25, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 27
	out	63, r0
	and	r24, r20
	and	r25, r21
	or	r24, r18
	or	r25, r19
	std	Z+15, r25
	std	Z+14, r24
	in	r0, 63
	adiw	r28, 59
	ldd	r18, Y+62                       ; 2-byte Folded Reload
	ldd	r19, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 59
	out	63, r0
	and	r18, r4
	and	r19, r5
	in	r0, 63
	adiw	r28, 29
	ldd	r24, Y+62                       ; 2-byte Folded Reload
	ldd	r25, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 29
	out	63, r0
	and	r24, r12
	and	r25, r13
	or	r24, r18
	or	r25, r19
	std	Z+13, r25
	std	Z+12, r24
	ldd	r18, Y+41                       ; 2-byte Folded Reload
	ldd	r19, Y+42                       ; 2-byte Folded Reload
	and	r18, r14
	and	r19, r15
	in	r0, 63
	subi	r28, 169
	sbci	r29, 255
	ldd	r24, Y+62                       ; 2-byte Folded Reload
	ldd	r25, Y+63                       ; 2-byte Folded Reload
	subi	r28, 87
	sbci	r29, 0
	out	63, r0
	and	r24, r22
	and	r25, r23
	or	r24, r18
	or	r25, r19
	std	Z+11, r25
	std	Z+10, r24
	ldd	r18, Y+43                       ; 2-byte Folded Reload
	ldd	r19, Y+44                       ; 2-byte Folded Reload
	and	r18, r16
	and	r19, r17
	in	r0, 63
	subi	r28, 167
	sbci	r29, 255
	ldd	r24, Y+62                       ; 2-byte Folded Reload
	ldd	r25, Y+63                       ; 2-byte Folded Reload
	subi	r28, 89
	sbci	r29, 0
	out	63, r0
	and	r24, r26
	and	r25, r27
	or	r24, r18
	or	r25, r19
	std	Z+9, r25
	std	Z+8, r24
	in	r0, 63
	subi	r28, 187
	sbci	r29, 255
	ldd	r24, Y+62                       ; 2-byte Folded Reload
	ldd	r25, Y+63                       ; 2-byte Folded Reload
	subi	r28, 69
	sbci	r29, 0
	out	63, r0
	and	r8, r24
	and	r9, r25
	in	r0, 63
	adiw	r28, 31
	ldd	r24, Y+62                       ; 2-byte Folded Reload
	ldd	r25, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 31
	out	63, r0
	and	r20, r24
	and	r21, r25
	or	r20, r8
	or	r21, r9
	std	Z+7, r21
	std	Z+6, r20
	in	r0, 63
	adiw	r28, 61
	ldd	r24, Y+62                       ; 2-byte Folded Reload
	ldd	r25, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 61
	out	63, r0
	and	r4, r24
	and	r5, r25
	in	r0, 63
	adiw	r28, 33
	ldd	r24, Y+62                       ; 2-byte Folded Reload
	ldd	r25, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 33
	out	63, r0
	movw	r18, r12
	and	r18, r24
	and	r19, r25
	or	r18, r4
	or	r19, r5
	std	Z+5, r19
	std	Z+4, r18
	ldd	r24, Y+45                       ; 2-byte Folded Reload
	ldd	r25, Y+46                       ; 2-byte Folded Reload
	movw	r18, r14
	and	r18, r24
	and	r19, r25
	in	r0, 63
	adiw	r28, 9
	ldd	r24, Y+62                       ; 2-byte Folded Reload
	ldd	r25, Y+63                       ; 2-byte Folded Reload
	sbiw	r28, 9
	out	63, r0
	movw	r20, r22
	and	r20, r24
	and	r21, r25
	or	r20, r18
	or	r21, r19
	std	Z+3, r21
	std	Z+2, r20
	ldd	r24, Y+47                       ; 2-byte Folded Reload
	ldd	r25, Y+48                       ; 2-byte Folded Reload
	movw	r20, r16
	and	r20, r24
	and	r21, r25
	ldd	r24, Y+57                       ; 2-byte Folded Reload
	ldd	r25, Y+58                       ; 2-byte Folded Reload
	movw	r18, r26
	and	r18, r24
	and	r19, r25
	or	r18, r20
	or	r19, r21
	std	Z+1, r19
	st	Z, r18
	ldi	r20, 72
	ldi	r21, 0
	ldd	r16, Y+51                       ; 2-byte Folded Reload
	ldd	r17, Y+52                       ; 2-byte Folded Reload
	movw	r24, r16
	ldi	r22, 0
	ldi	r23, 0
	call	memset
	;APP
	;NO_APP
	ldd	r24, Y+49                       ; 2-byte Folded Reload
	ldd	r25, Y+50                       ; 2-byte Folded Reload
	subi	r28, 28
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
	.addrsig
