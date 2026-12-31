// avr_gcc_7.3_21x25_Og
// compiler: avr-gcc (GCC) 7.3.0
// cmd: avr-gcc -mmcu=atmega328p -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/include -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/src -I/home/marian/.hermes/cache/scratch/w1373/repo/src -Og /home/marian/.hermes/cache/scratch/w1392/probe_s.c
// source: rbitcoin-org/libsecp521r1 @ 5576d1da62415864b2046e0e208ad63f89d95258
// rc=0
p521_fe_impl_set_bytes_limit:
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
/* stack size = 8 */
.L__stack_usage = 8
	movw r28,r24
	movw r16,r22
	call p521_fe32_unpack_bytes
	ldi r25,0
	ldi r24,0
	ldi r20,lo8(-1)
	ldi r21,lo8(-1)
	ldi r22,lo8(-1)
	ldi r23,lo8(1)
	rjmp .L156
.L157:
	movw r30,r24
	lsl r30
	rol r31
	lsl r30
	rol r31
	add r30,r28
	adc r31,r29
	ld r12,Z
	ldd r13,Z+1
	ldd r14,Z+2
	ldd r15,Z+3
	and r20,r12
	and r21,r13
	and r22,r14
	and r23,r15
	adiw r24,1
.L156:
	cpi r24,20
	cpc r25,__zero_reg__
	brlt .L157
	movw r30,r16
	ld r25,Z
	lsr r25
	ldi r24,lo8(1)
	brne .L158
	ldi r24,0
.L158:
	subi r28,-80
	sbci r29,-1
	ld r12,Y
	ldd r13,Y+1
	ldd r14,Y+2
	ldd r15,Y+3
	ldi r25,lo8(1)
	cpi r20,-1
	sbci r21,-1
	sbci r22,-1
	sbci r23,1
	breq .L159
	ldi r25,0
.L159:
	ldi r18,lo8(1)
	ldi r19,-1
	cp r12,r19
	cpc r13,r19
	ldi r19,31
	cpc r14,r19
	cpc r15,__zero_reg__
	breq .L160
	ldi r18,0
.L160:
	and r25,r18
	or r24,r25
	ldi r25,lo8(1)
	eor r24,r25
	ldi r25,0
/* epilogue start */
	pop r29
	pop r28
	pop r17
	pop r16
	pop r15
	pop r14
	pop r13
	pop r12
	ret
	.size	p521_fe_impl_set_bytes_limit, .-p521_fe_impl_set_bytes_limit
