// avr-gcc -mmcu=atmega2560 -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/include -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/src -I/home/marian/.hermes/cache/scratch/w1373/repo/src -S -o - scprobe.c -O2
// compiler: avr-gcc (GCC) 7.3.0
// source: rbitcoin-org/libsecp521r1 @ 5576d1da62415864b2046e0e208ad63f89d95258, unmodified p521/src/scalar_impl.h / field_impl.h via scprobe.c (or minimal mincmov.c)
	.file	"scprobe.c"
__SP_H__ = 0x3e
__SP_L__ = 0x3d
__SREG__ = 0x3f
__RAMPZ__ = 0x3b
__tmp_reg__ = 0
__zero_reg__ = 1
	.text
.global	w1432_siszero
	.type	w1432_siszero, @function
w1432_siszero:
	push r8
	push r9
	push r10
	push r11
	push r12
	push r13
	push r14
	push r15
	push r16
	push r28
	push r29
	rcall .
	rcall .
	push __zero_reg__
	push __zero_reg__
	in r28,__SP_L__
	in r29,__SP_H__
/* prologue: function */
/* frame size = 8 */
/* stack size = 19 */
.L__stack_usage = 19
	movw r30,r24
	movw r18,r24
	subi r18,-72
	sbci r19,-1
	mov r8,__zero_reg__
	mov r9,__zero_reg__
	mov r10,__zero_reg__
	mov r11,__zero_reg__
	mov r12,__zero_reg__
	mov r13,__zero_reg__
	mov r14,__zero_reg__
	mov r15,__zero_reg__
.L2:
	ld r27,Z
	ldd r26,Z+1
	ldd r23,Z+2
	ldd r22,Z+3
	ldd r21,Z+4
	ldd r20,Z+5
	ldd r24,Z+6
	ldd r25,Z+7
	adiw r30,8
	or r27,r8
	or r26,r9
	or r23,r10
	or r22,r11
	or r21,r12
	or r20,r13
	or r24,r14
	or r25,r15
	mov r8,r27
	mov r9,r26
	mov r10,r23
	mov r11,r22
	mov r12,r21
	mov r13,r20
	movw r14,r24
	cp r18,r30
	cpc r19,r31
	brne .L2
	movw r18,r8
	movw r20,r10
	movw r22,r12
	ldi r16,lo8(32)
	call __lshrdi3
	std Y+1,r18
	std Y+2,r19
	std Y+3,r20
	std Y+4,r21
	ldd r24,Y+1
	ldd r25,Y+2
	ldd r26,Y+3
	ldd r27,Y+4
	or r8,r24
	or r9,r25
	or r10,r26
	or r11,r27
	ldi r24,lo8(1)
	ldi r25,0
	or r8,r9
	or r8,r10
	or r8,r11
	breq .L3
	ldi r25,0
	ldi r24,0
.L3:
/* epilogue start */
	adiw r28,8
	in __tmp_reg__,__SREG__
	cli
	out __SP_H__,r29
	out __SREG__,__tmp_reg__
	out __SP_L__,r28
	pop r29
	pop r28
	pop r16
	pop r15
	pop r14
	pop r13
	pop r12
	pop r11
	pop r10
	pop r9
	pop r8
	ret
	.size	w1432_siszero, .-w1432_siszero
.global	w1432_feequal
	.type	w1432_feequal, @function
w1432_feequal:
	push r2
	push r3
	push r4
	push r5
	push r6
	push r7
	push r8
	push r9
	push r10
	push r11
	push r12
	push r13
	push r14
	push r15
	push r16
	push r17
	push r28
	push r29
	in r28,__SP_L__
	in r29,__SP_H__
	subi r28,-88
	sbc r29,__zero_reg__
	in __tmp_reg__,__SREG__
	cli
	out __SP_H__,r29
	out __SREG__,__tmp_reg__
	out __SP_L__,r28
/* prologue: function */
/* frame size = 168 */
/* stack size = 186 */
.L__stack_usage = 186
	mov r13,r22
	mov r12,r23
	movw r26,r24
	movw r18,r28
	subi r18,-85
	sbci r19,-1
	movw r14,r28
	ldi r20,-91
	add r14,r20
	adc r15,__zero_reg__
	movw r30,r18
	ldi r21,lo8(-4)
	mov r8,r21
	clr r9
	dec r9
	mov r10,r9
	ldi r21,lo8(7)
	mov r11,r21
.L10:
	ld r20,X+
	ld r21,X+
	ld r22,X+
	ld r23,X+
	movw r4,r8
	movw r6,r10
	sub r4,r20
	sbc r5,r21
	sbc r6,r22
	sbc r7,r23
	movw r22,r6
	movw r20,r4
	st Z+,r20
	st Z+,r21
	st Z+,r22
	st Z+,r23
	cp r30,r14
	cpc r31,r15
	brne .L10
	subi r24,-80
	sbci r25,-1
	movw r26,r24
	ld r20,X+
	ld r21,X+
	ld r22,X+
	ld r23,X
	ldi r24,lo8(-4)
	ldi r25,lo8(-1)
	ldi r26,lo8(127)
	ldi r27,0
	sub r24,r20
	sbc r25,r21
	sbc r26,r22
	sbc r27,r23
	st Z,r24
	std Z+1,r25
	std Z+2,r26
	std Z+3,r27
	mov r26,r13
	mov r27,r12
	movw r14,r18
	ldi r30,84
	add r14,r30
	adc r15,__zero_reg__
	movw r6,r18
.L11:
	movw r30,r6
	ld r20,Z+
	ld r21,Z+
	ld r22,Z+
	ld r23,Z+
	movw r6,r30
	ld r8,X+
	ld r9,X+
	ld r10,X+
	ld r11,X+
	movw r24,r30
	sbiw r24,4
	add r20,r8
	adc r21,r9
	adc r22,r10
	adc r23,r11
	movw r30,r24
	st Z,r20
	std Z+1,r21
	std Z+2,r22
	std Z+3,r23
	cp r6,r14
	cpc r7,r15
	brne .L11
	movw r16,r28
	subi r16,-1
	sbci r17,-1
	movw r2,r16
	movw r24,r16
.L12:
	movw r26,r18
	ld r12,X+
	ld r13,X+
	ld r14,X+
	ld r15,X+
	movw r18,r26
	movw r30,r24
	st Z+,r12
	st Z+,r13
	st Z+,r14
	st Z+,r15
	movw r24,r30
	cp r26,r6
	cpc r27,r7
	brne .L12
	adiw r28,81-60
	ldd r4,Y+60
	ldd r5,Y+61
	ldd r6,Y+62
	ldd r7,Y+63
	sbiw r28,81-60
	movw r26,r6
	movw r24,r4
	andi r26,31
	clr r27
	adiw r28,81-60
	std Y+60,r24
	std Y+61,r25
	std Y+62,r26
	std Y+63,r27
	sbiw r28,81-60
	ldi r25,21
	1:
	lsr r7
	ror r6
	ror r5
	ror r4
	dec r25
	brne 1b
	ldd r24,Y+1
	ldd r25,Y+2
	ldd r26,Y+3
	ldd r27,Y+4
	add r4,r24
	adc r5,r25
	adc r6,r26
	adc r7,r27
	std Y+1,r4
	std Y+2,r5
	std Y+3,r6
	std Y+4,r7
	movw r18,r16
	subi r18,-80
	sbci r19,-1
	clr r8
	dec r8
	mov r9,r8
	mov r10,r8
	clr r11
	inc r11
	mov r12,__zero_reg__
	mov r13,__zero_reg__
	movw r14,r12
	rjmp .L14
.L30:
	movw r26,r2
	ld r4,X+
	ld r5,X+
	ld r6,X+
	ld r7,X
.L14:
	movw r26,r2
	ldi r24,25
	1:
	lsr r7
	ror r6
	ror r5
	ror r4
	dec r24
	brne 1b
	adiw r26,4
	ld r20,X+
	ld r21,X+
	ld r22,X+
	ld r23,X
	sbiw r26,4+3
	add r4,r20
	adc r5,r21
	adc r6,r22
	adc r7,r23
	movw r30,r2
	std Z+4,r4
	std Z+5,r5
	std Z+6,r6
	std Z+7,r7
	ldi r31,4
	add r2,r31
	adc r3,__zero_reg__
	ld r24,X+
	ld r25,X+
	ld __tmp_reg__,X+
	ld r27,X
	mov r26,__tmp_reg__
	andi r27,1
	movw r22,r2
	subi r22,4
	sbc r23,__zero_reg__
	movw r30,r22
	st Z,r24
	std Z+1,r25
	std Z+2,r26
	std Z+3,r27
	or r12,r24
	or r13,r25
	or r14,r26
	or r15,r27
	and r8,r24
	and r9,r25
	and r10,r26
	and r11,r27
	cp r2,r18
	cpc r3,r19
	brne .L30
	adiw r28,81-60
	ldd r4,Y+60
	ldd r5,Y+61
	ldd r6,Y+62
	ldd r7,Y+63
	sbiw r28,81-60
	ldi r24,lo8(84)
	movw r30,r16
	0:
	st Z+,__zero_reg__
	dec r24
	brne 0b
	ldi r24,lo8(1)
	ldi r31,-1
	cp r8,r31
	cpc r9,r31
	cpc r10,r31
	ldi r31,1
	cpc r11,r31
	breq .L15
	ldi r24,0
.L15:
	ldi r25,lo8(1)
	ldi r18,-1
	cp r4,r18
	cpc r5,r18
	ldi r18,31
	cpc r6,r18
	cpc r7,__zero_reg__
	breq .L16
	ldi r25,0
.L16:
	and r24,r25
	or r12,r4
	or r13,r5
	or r14,r6
	or r15,r7
	ldi r25,lo8(1)
	or r12,r13
	or r12,r14
	or r12,r15
	breq .L17
	ldi r25,0
.L17:
	or r24,r25
	ldi r25,0
/* epilogue start */
	subi r28,88
	sbci r29,-1
	in __tmp_reg__,__SREG__
	cli
	out __SP_H__,r29
	out __SREG__,__tmp_reg__
	out __SP_L__,r28
	pop r29
	pop r28
	pop r17
	pop r16
	pop r15
	pop r14
	pop r13
	pop r12
	pop r11
	pop r10
	pop r9
	pop r8
	pop r7
	pop r6
	pop r5
	pop r4
	pop r3
	pop r2
	ret
	.size	w1432_feequal, .-w1432_feequal
.global	w1432_scmov
	.type	w1432_scmov, @function
w1432_scmov:
	push r2
	push r3
	push r4
	push r5
	push r6
	push r7
	push r8
	push r9
	push r10
	push r11
	push r12
	push r13
	push r14
	push r15
	push r16
	push r17
	push r28
	push r29
	in r28,__SP_L__
	in r29,__SP_H__
	sbiw r28,15
	in __tmp_reg__,__SREG__
	cli
	out __SP_H__,r29
	out __SREG__,__tmp_reg__
	out __SP_L__,r28
/* prologue: function */
/* frame size = 15 */
/* stack size = 33 */
.L__stack_usage = 33
	mov r7,r24
	mov r8,r25
	mov r9,r22
	mov r27,r23
	std Y+2,r21
	std Y+1,r20
	ldd r30,Y+1
	ldd r31,Y+2
	mov r6,r31
	lsl r6
	sbc r6,r6
	movw r18,r30
	mov r20,r6
	mov r21,r6
	mov r22,r6
	mov r23,r6
	mov r24,r6
	mov r25,r6
	ldi r26,lo8(-1)
	call __adddi3_s8
	movw r10,r18
	movw r12,r20
	movw r14,r22
	std Y+5,r24
	std Y+6,r25
	movw r18,r30
	mov r20,r6
	mov r21,r6
	mov r22,r6
	mov r23,r6
	mov r24,r6
	mov r25,r6
	call __negdi2
	std Y+7,r18
	std Y+8,r19
	std Y+9,r20
	std Y+10,r21
	std Y+11,r22
	std Y+12,r23
	std Y+13,r24
	std Y+14,r25
	mov r30,r7
	mov r31,r8
	mov r16,r9
	mov r17,r27
	movw r24,r30
	subi r24,-72
	sbci r25,-1
	std Y+4,r25
	std Y+3,r24
	std Y+15,r15
.L32:
	ld r23,Z
	ldd r22,Z+1
	ldd r21,Z+2
	ldd r20,Z+3
	ldd r19,Z+4
	ldd r18,Z+5
	ldd r25,Z+6
	ldd r24,Z+7
	adiw r30,8
	movw r26,r16
	ld r2,X
	adiw r26,1
	ld r3,X
	sbiw r26,1
	adiw r26,2
	ld r4,X
	sbiw r26,2
	adiw r26,3
	ld r5,X
	sbiw r26,3
	adiw r26,4
	ld r6,X
	sbiw r26,4
	adiw r26,5
	ld r7,X
	sbiw r26,5
	adiw r26,6
	ld r8,X
	sbiw r26,6
	adiw r26,7
	ld r9,X
	subi r16,-8
	sbci r17,-1
	movw r26,r30
	sbiw r26,8
	and r23,r10
	and r22,r11
	and r21,r12
	and r20,r13
	and r19,r14
	ldd r15,Y+15
	and r18,r15
	ldd r15,Y+5
	and r25,r15
	ldd r15,Y+6
	and r24,r15
	ldd r15,Y+7
	and r2,r15
	ldd r15,Y+8
	and r3,r15
	ldd r15,Y+9
	and r4,r15
	ldd r15,Y+10
	and r5,r15
	ldd r15,Y+11
	and r6,r15
	ldd r15,Y+12
	and r7,r15
	ldd r15,Y+13
	and r8,r15
	ldd r15,Y+14
	and r9,r15
	or r23,r2
	st X,r23
	or r22,r3
	adiw r26,1
	st X,r22
	sbiw r26,1
	or r21,r4
	adiw r26,2
	st X,r21
	sbiw r26,2
	or r20,r5
	adiw r26,3
	st X,r20
	sbiw r26,3
	or r19,r6
	adiw r26,4
	st X,r19
	sbiw r26,4
	or r18,r7
	adiw r26,5
	st X,r18
	sbiw r26,5
	or r25,r8
	adiw r26,6
	st X,r25
	sbiw r26,6
	or r24,r9
	adiw r26,7
	st X,r24
	ldd r24,Y+3
	ldd r25,Y+4
	cp r30,r24
	cpc r31,r25
	breq .+2
	rjmp .L32
/* epilogue start */
	adiw r28,15
	in __tmp_reg__,__SREG__
	cli
	out __SP_H__,r29
	out __SREG__,__tmp_reg__
	out __SP_L__,r28
	pop r29
	pop r28
	pop r17
	pop r16
	pop r15
	pop r14
	pop r13
	pop r12
	pop r11
	pop r10
	pop r9
	pop r8
	pop r7
	pop r6
	pop r5
	pop r4
	pop r3
	pop r2
	ret
	.size	w1432_scmov, .-w1432_scmov
.global	w1432_memczero
	.type	w1432_memczero, @function
w1432_memczero:
	push r28
	push r29
	push __zero_reg__
	push __zero_reg__
	in r28,__SP_L__
	in r29,__SP_H__
/* prologue: function */
/* frame size = 2 */
/* stack size = 4 */
.L__stack_usage = 4
	movw r30,r24
	std Y+2,r21
	std Y+1,r20
	ldd r24,Y+1
	ldd r25,Y+2
	cp r22,__zero_reg__
	cpc r23,__zero_reg__
	breq .L34
	ldi r25,lo8(-1)
	add r25,r24
	add r22,r30
	adc r23,r31
.L36:
	ld r24,Z
	and r24,r25
	st Z+,r24
	cp r30,r22
	cpc r31,r23
	brne .L36
.L34:
/* epilogue start */
	pop __tmp_reg__
	pop __tmp_reg__
	pop r29
	pop r28
	ret
	.size	w1432_memczero, .-w1432_memczero
.global	w1432_ok
	.type	w1432_ok, @function
w1432_ok:
	push r8
	push r9
	push r10
	push r11
	push r12
	push r13
	push r14
	push r15
	push r16
	push r17
	push r28
	push r29
	rcall .
	rcall .
	push __zero_reg__
	push __zero_reg__
	in r28,__SP_L__
	in r29,__SP_H__
/* prologue: function */
/* frame size = 8 */
/* stack size = 20 */
.L__stack_usage = 20
	or r24,r22
	or r25,r23
	ldi r26,lo8(1)
	or r24,r25
	breq .L42
	ldi r26,0
.L42:
	movw r30,r20
	subi r20,-72
	sbci r21,-1
	mov r8,__zero_reg__
	mov r9,__zero_reg__
	mov r10,__zero_reg__
	mov r11,__zero_reg__
	mov r12,__zero_reg__
	mov r13,__zero_reg__
	mov r14,__zero_reg__
	mov r15,__zero_reg__
.L43:
	ld r17,Z
	ldd r27,Z+1
	ldd r23,Z+2
	ldd r24,Z+3
	ldd r22,Z+4
	ldd r19,Z+5
	ldd r18,Z+6
	ldd r25,Z+7
	adiw r30,8
	or r17,r8
	std Y+1,r17
	or r27,r9
	or r23,r10
	or r24,r11
	or r22,r12
	or r19,r13
	or r18,r14
	or r25,r15
	mov r8,r17
	mov r9,r27
	mov r10,r23
	mov r11,r24
	mov r12,r22
	mov r13,r19
	mov r14,r18
	mov r15,r25
	cp r20,r30
	cpc r21,r31
	brne .L43
	movw r18,r8
	movw r20,r10
	mov r23,r13
	mov r24,r14
	ldi r16,lo8(32)
	call __lshrdi3
	std Y+1,r18
	std Y+2,r19
	std Y+3,r20
	std Y+4,r21
	ldd r18,Y+1
	ldd r19,Y+2
	ldd r20,Y+3
	ldd r21,Y+4
	or r8,r18
	or r9,r19
	or r10,r20
	or r11,r21
	ldi r24,lo8(1)
	or r8,r9
	or r8,r10
	or r8,r11
	brne .L44
	ldi r24,0
.L44:
	and r24,r26
	ldi r25,0
/* epilogue start */
	adiw r28,8
	in __tmp_reg__,__SREG__
	cli
	out __SP_H__,r29
	out __SREG__,__tmp_reg__
	out __SP_L__,r28
	pop r29
	pop r28
	pop r17
	pop r16
	pop r15
	pop r14
	pop r13
	pop r12
	pop r11
	pop r10
	pop r9
	pop r8
	ret
	.size	w1432_ok, .-w1432_ok
.global	w1432_r_eq
	.type	w1432_r_eq, @function
w1432_r_eq:
/* prologue: function */
/* frame size = 0 */
/* stack size = 0 */
.L__stack_usage = 0
	movw r30,r24
	movw r26,r22
	movw r20,r24
	subi r20,-66
	sbci r21,-1
	ldi r18,0
.L50:
	ld r25,Z+
	ld r24,X+
	eor r25,r24
	or r18,r25
	cp r30,r20
	cpc r31,r21
	brne .L50
	ldi r24,lo8(1)
	ldi r25,0
	tst r18
	breq .L51
	ldi r25,0
	ldi r24,0
.L51:
/* epilogue start */
	ret
	.size	w1432_r_eq, .-w1432_r_eq
	.ident	"GCC: (GNU) 7.3.0"
