// avr_gcc_7.3_21x25_Os
// compiler: avr-gcc (GCC) 7.3.0
// cmd: avr-gcc -mmcu=atmega328p -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/include -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/src -I/home/marian/.hermes/cache/scratch/w1373/repo/src -Os /home/marian/.hermes/cache/scratch/w1392/probe_s.c
// source: rbitcoin-org/libsecp521r1 @ 5576d1da62415864b2046e0e208ad63f89d95258
// rc=0
p521_fe_impl_set_bytes_limit:
	push r16
	push r17
	push r28
	push r29
/* prologue: function */
/* frame size = 0 */
/* stack size = 4 */
.L__stack_usage = 4
	movw r16,r24
	movw r28,r22
	call p521_fe32_unpack_bytes
	movw r30,r16
	movw r26,r16
	subi r26,-80
	sbci r27,-1
	ldi r20,lo8(-1)
	ldi r21,lo8(-1)
	ldi r22,lo8(-1)
	ldi r23,lo8(1)
.L167:
	ld r16,Z+
	ld r17,Z+
	ld r18,Z+
	ld r19,Z+
	and r20,r16
	and r21,r17
	and r22,r18
	and r23,r19
	cp r26,r30
	cpc r27,r31
	brne .L167
	ldi r24,lo8(1)
	ld r16,X+
	ld r17,X+
	ld r18,X+
	ld r19,X
	cpi r16,-1
	sbci r17,-1
	sbci r18,31
	cpc r19,__zero_reg__
	breq .L168
	ldi r24,0
.L168:
	ldi r25,lo8(1)
	cpi r20,-1
	sbci r21,-1
	sbci r22,-1
	sbci r23,1
	breq .L169
	ldi r25,0
.L169:
	and r24,r25
	ld r25,Y
	lsr r25
	ldi r18,lo8(1)
	brne .L170
	ldi r18,0
.L170:
	or r24,r18
	ldi r25,lo8(1)
	eor r24,r25
	ldi r25,0
/* epilogue start */
	pop r29
	pop r28
	pop r17
	pop r16
	ret
	.size	p521_fe_impl_set_bytes_limit, .-p521_fe_impl_set_bytes_limit
