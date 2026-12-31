// avr-gcc -mmcu=atmega2560 -S -o - mincmov.c -O2
// compiler: avr-gcc (GCC) 7.3.0
// source: rbitcoin-org/libsecp521r1 @ 5576d1da62415864b2046e0e208ad63f89d95258, unmodified p521/src/scalar_impl.h / field_impl.h via scprobe.c (or minimal mincmov.c)
	.file	"mincmov.c"
__SP_H__ = 0x3e
__SP_L__ = 0x3d
__SREG__ = 0x3f
__RAMPZ__ = 0x3b
__tmp_reg__ = 0
__zero_reg__ = 1
	.text
.global	min_cmov
	.type	min_cmov, @function
min_cmov:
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
.L2:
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
	rjmp .L2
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
	.size	min_cmov, .-min_cmov
	.ident	"GCC: (GNU) 7.3.0"
