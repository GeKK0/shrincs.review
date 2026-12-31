	.file	"addint.c"
__SP_H__ = 0x3e
__SP_L__ = 0x3d
__SREG__ = 0x3f
__tmp_reg__ = 0
__zero_reg__ = 1
	.text
.global	w
	.type	w, @function
w:
/* prologue: function */
/* frame size = 0 */
/* stack size = 0 */
.L__stack_usage = 0
	movw r30,r24
	ld r18,Z
	ldd r19,Z+1
	ldd r20,Z+2
	ldd r21,Z+3
	ldd r22,Z+4
	ldd r23,Z+5
	ldd r24,Z+6
	ldd r25,Z+7
	ldi r26,lo8(1)
	call __adddi3_s8
	st Z,r18
	std Z+1,r19
	std Z+2,r20
	std Z+3,r21
	std Z+4,r22
	std Z+5,r23
	std Z+6,r24
	std Z+7,r25
	ldi r25,0
	ldi r24,0
/* epilogue start */
	ret
	.size	w, .-w
	.ident	"GCC: (GNU) 7.3.0"
