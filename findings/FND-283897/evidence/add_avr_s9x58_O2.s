	.file	"add.c"
__SP_H__ = 0x3e
__SP_L__ = 0x3d
__SREG__ = 0x3f
__tmp_reg__ = 0
__zero_reg__ = 1
	.text
.global	w
	.type	w, @function
w:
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
/* prologue: function */
/* frame size = 0 */
/* stack size = 12 */
.L__stack_usage = 12
	movw r30,r24
	movw r26,r22
	movw r8,r24
	ldi r24,72
	add r8,r24
	adc r9,__zero_reg__
.L2:
	ld r18,Z
	ldd r19,Z+1
	ldd r20,Z+2
	ldd r21,Z+3
	ldd r22,Z+4
	ldd r23,Z+5
	ldd r24,Z+6
	ldd r25,Z+7
	adiw r30,8
	ld r10,X
	adiw r26,1
	ld r11,X
	sbiw r26,1
	adiw r26,2
	ld r12,X
	sbiw r26,2
	adiw r26,3
	ld r13,X
	sbiw r26,3
	adiw r26,4
	ld r14,X
	sbiw r26,4
	adiw r26,5
	ld r15,X
	sbiw r26,5
	adiw r26,6
	ld r16,X
	sbiw r26,6
	adiw r26,7
	ld r17,X
	sbiw r26,7
	adiw r26,8
	movw r28,r30
	sbiw r28,8
	call __adddi3
	st Y,r18
	std Y+1,r19
	std Y+2,r20
	std Y+3,r21
	std Y+4,r22
	std Y+5,r23
	std Y+6,r24
	std Y+7,r25
	cp r30,r8
	cpc r31,r9
	brne .L2
	ldi r25,0
	ldi r24,0
/* epilogue start */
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
	.size	w, .-w
	.ident	"GCC: (GNU) 7.3.0"
