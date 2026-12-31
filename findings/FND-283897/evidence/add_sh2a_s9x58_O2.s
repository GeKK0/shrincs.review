	.file	"add.c"
	.text
	.text
	.align 1
	.align 2
	.global	_w
	.type	_w, @function
_w:
	mov	#9,r1
	.align 2
.L2:
	mov.l	@r4+,r2
	mov.l	@r4+,r3
	clrt
	mov.l	@r5+,r6
	mov.l	@r5+,r7
	mov	r4,r0
	add	#-8,r0
	addc	r7,r3
	addc	r6,r2
	mov.l	r3,@(4,r0)
	dt	r1
	bf.s	.L2
	mov.l	r2,@r0
	rts	
	mov	#0,r0
	.size	_w, .-_w
	.ident	"GCC: (GCC 13.2.0-3ubuntu1 Debian 8ubuntu1) 13.2.0"
