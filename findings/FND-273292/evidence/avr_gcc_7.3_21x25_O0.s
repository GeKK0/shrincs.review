// avr_gcc_7.3_21x25_O0
// compiler: avr-gcc (GCC) 7.3.0
// cmd: avr-gcc -mmcu=atmega328p -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/include -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/src -I/home/marian/.hermes/cache/scratch/w1373/repo/src -O0 /home/marian/.hermes/cache/scratch/w1392/probe_s.c
// source: rbitcoin-org/libsecp521r1 @ 5576d1da62415864b2046e0e208ad63f89d95258
// rc=0
p521_fe_impl_set_bytes_limit:
	push r28
	push r29
	in r28,__SP_L__
	in r29,__SP_H__
	sbiw r28,12
	in __tmp_reg__,__SREG__
	cli
	out __SP_H__,r29
	out __SREG__,__tmp_reg__
	out __SP_L__,r28
/* prologue: function */
/* frame size = 12 */
/* stack size = 14 */
.L__stack_usage = 14
	std Y+10,r25
	std Y+9,r24
	std Y+12,r23
	std Y+11,r22
	ldi r24,lo8(-1)
	ldi r25,lo8(-1)
	ldi r26,lo8(-1)
	ldi r27,lo8(1)
	std Y+1,r24
	std Y+2,r25
	std Y+3,r26
	std Y+4,r27
	ldd r24,Y+9
	ldd r25,Y+10
	ldd r18,Y+11
	ldd r19,Y+12
	movw r22,r18
	call p521_fe32_unpack_bytes
	std Y+6,__zero_reg__
	std Y+5,__zero_reg__
	rjmp .L166
.L167:
	ldd r18,Y+9
	ldd r19,Y+10
	ldd r24,Y+5
	ldd r25,Y+6
	lsl r24
	rol r25
	lsl r24
	rol r25
	add r24,r18
	adc r25,r19
	movw r30,r24
	ld r24,Z
	ldd r25,Z+1
	ldd r26,Z+2
	ldd r27,Z+3
	ldd r18,Y+1
	ldd r19,Y+2
	ldd r20,Y+3
	ldd r21,Y+4
	and r24,r18
	and r25,r19
	and r26,r20
	and r27,r21
	std Y+1,r24
	std Y+2,r25
	std Y+3,r26
	std Y+4,r27
	ldd r24,Y+5
	ldd r25,Y+6
	adiw r24,1
	std Y+6,r25
	std Y+5,r24
.L166:
	ldd r24,Y+5
	ldd r25,Y+6
	sbiw r24,20
	brlt .L167
	ldd r24,Y+11
	ldd r25,Y+12
	movw r30,r24
	ld r24,Z
	mov r25,r24
	lsr r25
	ldi r24,lo8(1)
	tst r25
	brne .L168
	ldi r24,0
.L168:
	mov r18,r24
	ldi r19,0
	ldi r21,lo8(1)
	ldd r24,Y+1
	ldd r25,Y+2
	ldd r26,Y+3
	ldd r27,Y+4
	cpi r24,-1
	sbci r25,-1
	sbci r26,-1
	sbci r27,1
	breq .L169
	ldi r21,0
.L169:
	ldd r24,Y+9
	ldd r25,Y+10
	subi r24,-80
	sbci r25,-1
	movw r30,r24
	ld r24,Z
	ldd r25,Z+1
	ldd r26,Z+2
	ldd r27,Z+3
	ldi r20,lo8(1)
	cpi r24,-1
	sbci r25,-1
	sbci r26,31
	cpc r27,__zero_reg__
	breq .L170
	ldi r20,0
.L170:
	mov r24,r21
	and r24,r20
	mov r24,r24
	ldi r25,0
	or r24,r18
	or r25,r19
	std Y+8,r25
	std Y+7,r24
	ldi r18,lo8(1)
	ldd r24,Y+7
	ldd r25,Y+8
	or r24,r25
	breq .L171
	ldi r18,0
.L171:
	mov r24,r18
	ldi r25,0
/* epilogue start */
	adiw r28,12
	in __tmp_reg__,__SREG__
	cli
	out __SP_H__,r29
	out __SREG__,__tmp_reg__
	out __SP_L__,r28
	pop r29
	pop r28
	ret
	.size	p521_fe_impl_set_bytes_limit, .-p521_fe_impl_set_bytes_limit
