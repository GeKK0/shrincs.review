	.file	"add.c"
	.text
	.p2align 4
	.globl	w
	.type	w, @function
w:
	endbr64
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L2:
	movq	(%rsi,%rax), %rdx
	addq	%rdx, (%rdi,%rax)
	addq	$8, %rax
	cmpq	$72, %rax
	jne	.L2
	xorl	%eax, %eax
	ret
	.size	w, .-w
	.ident	"GCC: (Ubuntu 13.3.0-6ubuntu2~24.04.2) 13.3.0"
	.section	.note.GNU-stack,"",@progbits
	.section	.note.gnu.property,"a"
	.align 8
	.long	1f - 0f
	.long	4f - 1f
	.long	5
0:
	.string	"GNU"
1:
	.align 8
	.long	0xc0000002
	.long	3f - 2f
2:
	.long	0x3
3:
	.align 8
4:
