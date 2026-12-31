	.file	"ops.c"
	.text
	.p2align 4
	.globl	wadd
	.type	wadd, @function
wadd:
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
	.size	wadd, .-wadd
	.p2align 4
	.globl	wneg
	.type	wneg, @function
wneg:
	endbr64
	leal	2(%rdx,%rdx), %eax
	movslq	%eax, %rdx
	salq	$58, %rax
	subq	%rdx, %rax
	movq	%rax, %xmm0
	xorl	%eax, %eax
	punpcklqdq	%xmm0, %xmm0
.L6:
	movdqu	(%rsi,%rax), %xmm2
	movdqa	%xmm0, %xmm1
	psubq	%xmm2, %xmm1
	movups	%xmm1, (%rdi,%rax)
	addq	$16, %rax
	cmpq	$64, %rax
	jne	.L6
	movq	%rdx, %rax
	salq	$57, %rax
	subq	%rdx, %rax
	subq	64(%rsi), %rax
	movq	%rax, 64(%rdi)
	xorl	%eax, %eax
	ret
	.size	wneg, .-wneg
	.p2align 4
	.globl	wsub
	.type	wsub, @function
wsub:
	endbr64
	leal	2(%rcx,%rcx), %eax
	movslq	%eax, %rcx
	salq	$58, %rax
	subq	%rcx, %rax
	movq	%rax, %xmm1
	xorl	%eax, %eax
	punpcklqdq	%xmm1, %xmm1
.L9:
	movdqu	(%rsi,%rax), %xmm0
	movdqu	(%rdx,%rax), %xmm2
	paddq	%xmm1, %xmm0
	psubq	%xmm2, %xmm0
	movups	%xmm0, (%rdi,%rax)
	addq	$16, %rax
	cmpq	$64, %rax
	jne	.L9
	movq	64(%rsi), %rax
	subq	64(%rdx), %rax
	movq	%rcx, %rdx
	salq	$57, %rdx
	subq	%rcx, %rdx
	addq	%rdx, %rax
	movq	%rax, 64(%rdi)
	xorl	%eax, %eax
	ret
	.size	wsub, .-wsub
	.p2align 4
	.globl	wmul
	.type	wmul, @function
wmul:
	endbr64
	movslq	%esi, %rsi
	leaq	72(%rdi), %rdx
	.p2align 4,,10
	.p2align 3
.L12:
	movq	(%rdi), %rax
	addq	$8, %rdi
	imulq	%rsi, %rax
	movq	%rax, -8(%rdi)
	cmpq	%rdx, %rdi
	jne	.L12
	xorl	%eax, %eax
	ret
	.size	wmul, .-wmul
	.p2align 4
	.globl	whalf
	.type	whalf, @function
whalf:
	endbr64
	movq	(%rdi), %rax
	movdqu	56(%rdi), %xmm5
	movabsq	$288230376151711743, %rdx
	movdqu	24(%rdi), %xmm2
	movdqa	.LC1(%rip), %xmm6
	andl	$1, %eax
	movdqu	32(%rdi), %xmm3
	movdqu	48(%rdi), %xmm4
	negq	%rax
	movdqu	(%rdi), %xmm7
	movq	%rax, %xmm1
	andq	%rax, %rdx
	xorl	%eax, %eax
	punpcklqdq	%xmm1, %xmm1
	pand	.LC0(%rip), %xmm1
	movq	%rdx, %xmm0
	punpcklqdq	%xmm0, %xmm0
	paddq	%xmm1, %xmm5
	movdqu	16(%rdi), %xmm1
	paddq	%xmm0, %xmm2
	psllq	$57, %xmm2
	paddq	%xmm0, %xmm3
	paddq	%xmm0, %xmm4
	paddq	%xmm0, %xmm1
	psrlq	$1, %xmm3
	pand	%xmm6, %xmm2
	psrlq	$1, %xmm1
	psrlq	$1, %xmm4
	paddq	%xmm1, %xmm2
	movdqu	40(%rdi), %xmm1
	paddq	%xmm0, %xmm1
	psllq	$57, %xmm1
	pand	%xmm6, %xmm1
	paddq	%xmm3, %xmm1
	movdqa	%xmm5, %xmm3
	psllq	$57, %xmm3
	psrldq	$8, %xmm5
	movups	%xmm1, 32(%rdi)
	pand	%xmm6, %xmm3
	psrlq	$1, %xmm5
	paddq	%xmm3, %xmm4
	movdqu	8(%rdi), %xmm3
	movq	%xmm5, 64(%rdi)
	movups	%xmm2, 16(%rdi)
	paddq	%xmm0, %xmm3
	paddq	%xmm7, %xmm0
	movups	%xmm4, 48(%rdi)
	psllq	$57, %xmm3
	psrlq	$1, %xmm0
	pand	%xmm6, %xmm3
	paddq	%xmm3, %xmm0
	movups	%xmm0, (%rdi)
	ret
	.size	whalf, .-whalf
	.section	.rodata.cst16,"aM",@progbits,16
	.align 16
.LC0:
	.quad	288230376151711743
	.quad	144115188075855871
	.align 16
.LC1:
	.quad	144115188075855872
	.quad	144115188075855872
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
