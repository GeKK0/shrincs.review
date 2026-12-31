	.file	"addint.c"
	.text
	.text
	.align 1
	.align 2
	.global	_w
	.type	_w, @function
_w:
	mov.l	@(4,r4),r1
	mov	#1,r7
	mov.l	@r4,r2
	clrt
	mov	#0,r3
	addc	r7,r1
	addc	r3,r2
	mov.l	r1,@(4,r4)
	mov.l	r2,@r4
	rts	
	mov	#0,r0
	.size	_w, .-_w
	.ident	"GCC: (GCC 13.2.0-3ubuntu1 Debian 8ubuntu1) 13.2.0"
