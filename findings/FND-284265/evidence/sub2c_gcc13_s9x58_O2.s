	.file	"sub2c.c"
	.text
	.p2align 4
	.globl	w
	.type	w, @function
w:
	endbr64
	movdqa	.LC0(%rip), %xmm2
	xorl	%eax, %eax
.L2:
	movdqu	(%rsi,%rax), %xmm0
	movdqu	(%rdx,%rax), %xmm1
	paddq	%xmm2, %xmm0
	psllq	$1, %xmm1
	psubq	%xmm1, %xmm0
	movups	%xmm0, (%rdi,%rax)
	addq	$16, %rax
	cmpq	$64, %rax
	jne	.L2
	movabsq	$864691128455135226, %rax
	movq	64(%rdx), %rdx
	addq	64(%rsi), %rax
	addq	%rdx, %rdx
	subq	%rdx, %rax
	movq	%rax, 64(%rdi)
	xorl	%eax, %eax
	ret
	.size	w, .-w
	.section	.rodata.cst16,"aM",@progbits,16
	.align 16
.LC0:
	.quad	1729382256910270458
	.quad	1729382256910270458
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
