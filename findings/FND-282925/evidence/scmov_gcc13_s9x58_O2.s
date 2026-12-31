	.file	"scmov.c"
	.text
	.p2align 4
	.globl	fsc
	.type	fsc, @function
fsc:
	endbr64
	movl	%edx, -4(%rsp)
	movslq	-4(%rsp), %r8
	xorl	%eax, %eax
	leaq	-1(%r8), %r9
	negq	%r8
	.p2align 4,,10
	.p2align 3
.L2:
	movq	(%rdi,%rax), %rdx
	movq	(%rsi,%rax), %rcx
	andq	%r9, %rdx
	andq	%r8, %rcx
	orq	%rcx, %rdx
	movq	%rdx, (%rdi,%rax)
	addq	$8, %rax
	cmpq	$72, %rax
	jne	.L2
	ret
	.size	fsc, .-fsc
	.p2align 4
	.globl	gsc
	.type	gsc, @function
gsc:
	endbr64
	movl	%edx, -4(%rsp)
	movslq	-4(%rsp), %r9
	movq	%rdi, %rcx
	xorl	%eax, %eax
	movq	%rsi, %rdi
	leaq	-1(%r9), %r10
	negq	%r9
	.p2align 4,,10
	.p2align 3
.L6:
	movq	(%rcx,%rax), %rsi
	movq	(%rdi,%rax), %r8
	andq	%r10, %rsi
	andq	%r9, %r8
	orq	%r8, %rsi
	movq	%rsi, (%rcx,%rax)
	addq	$8, %rax
	cmpq	$72, %rax
	jne	.L6
	movl	%edx, -8(%rsp)
	movslq	-8(%rsp), %r8
	leaq	-1(%r8), %r9
	negq	%r8
	.p2align 4,,10
	.p2align 3
.L7:
	movq	(%rcx,%rax), %rdx
	movq	(%rdi,%rax), %rsi
	andq	%r9, %rdx
	andq	%r8, %rsi
	orq	%rsi, %rdx
	movq	%rdx, (%rcx,%rax)
	addq	$8, %rax
	cmpq	$144, %rax
	jne	.L7
	ret
	.size	gsc, .-gsc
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
