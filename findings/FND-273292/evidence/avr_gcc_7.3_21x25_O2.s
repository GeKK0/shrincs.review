// avr_gcc_7.3_21x25_O2
// compiler: avr-gcc (GCC) 7.3.0
// cmd: avr-gcc -mmcu=atmega328p -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/include -I/home/marian/.hermes/cache/scratch/w1373/repo/p521/src -I/home/marian/.hermes/cache/scratch/w1373/repo/src -O2 /home/marian/.hermes/cache/scratch/w1392/probe_s.c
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
	movw r18,r16
	subi r18,-80
	sbci r19,-1
	ldi r24,lo8(-1)
	ldi r25,lo8(-1)
	ldi r26,lo8(-1)
	ldi r27,lo8(1)
.L202:
	ld r20,Z+
	ld r21,Z+
	ld r22,Z+
	ld r23,Z+
	and r24,r20
	and r25,r21
	and r26,r22
	and r27,r23
	cp r18,r30
	cpc r19,r31
	brne .L202
	ldi r20,lo8(1)
	movw r30,r18
	ld r16,Z
	ldd r17,Z+1
	ldd r18,Z+2
	ldd r19,Z+3
	cpi r16,-1
	sbci r17,-1
	sbci r18,31
	cpc r19,__zero_reg__
	breq .L203
	ldi r20,0
.L203:
	ldi r18,lo8(1)
	cpi r24,-1
	sbci r25,-1
	sbci r26,-1
	sbci r27,1
	breq .L204
	ldi r18,0
.L204:
	mov r24,r20
	and r24,r18
	ld r25,Y
	lsr r25
	ldi r20,lo8(1)
	brne .L205
	ldi r20,0
.L205:
	or r24,r20
	ldi r20,lo8(1)
	eor r24,r20
	ldi r25,0
/* epilogue start */
	pop r29
	pop r28
	pop r17
	pop r16
	ret
	.size	p521_fe_impl_set_bytes_limit, .-p521_fe_impl_set_bytes_limit
