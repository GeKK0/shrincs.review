	.text
	.global _start
_start:	mova #0x9ff0, r1
	calla #cmain
1:	jmp 1b
	.global sys_exit
sys_exit: call #0x181
	reta
	.global sys_write
sys_write: call #0x185
	reta
