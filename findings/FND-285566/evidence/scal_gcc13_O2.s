	.file	"scal.c"
	.text
	.p2align 4
	.globl	wcmov
	.type	wcmov, @function
wcmov:
.LFB144:
	.cfi_startproc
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
	xorl	%eax, %eax
	ret
	.cfi_endproc
.LFE144:
	.size	wcmov, .-wcmov
	.p2align 4
	.globl	whigh
	.type	whigh, @function
whigh:
.LFB145:
	.cfi_startproc
	endbr64
	movq	%rdi, %rcx
	xorl	%edx, %edx
	leaq	p521_sc_half_n(%rip), %r8
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L6:
	movq	(%r8,%rdx), %rsi
	xorl	%edi, %edi
	subq	(%rcx,%rdx), %rsi
	sbbq	$0, %rdi
	cmpq	%rax, %rsi
	sbbq	$0, %rdi
	addq	$8, %rdx
	movq	%rdi, %rax
	shrq	$63, %rax
	cmpq	$72, %rdx
	jne	.L6
	ret
	.cfi_endproc
.LFE145:
	.size	whigh, .-whigh
	.p2align 4
	.globl	wzero
	.type	wzero, @function
wzero:
.LFB146:
	.cfi_startproc
	endbr64
	leaq	72(%rdi), %rdx
	xorl	%eax, %eax
.L9:
	orq	(%rdi), %rax
	addq	$24, %rdi
	orq	-16(%rdi), %rax
	orq	-8(%rdi), %rax
	cmpq	%rdi, %rdx
	jne	.L9
	movq	%rax, %rdx
	shrq	$32, %rdx
	orl	%eax, %edx
	sete	%al
	movzbl	%al, %eax
	ret
	.cfi_endproc
.LFE146:
	.size	wzero, .-wzero
	.p2align 4
	.globl	wneg
	.type	wneg, @function
wneg:
.LFB147:
	.cfi_startproc
	endbr64
	movq	%rdi, %r9
	movq	%rsi, %rdx
	movq	%rsi, %rdi
	xorl	%eax, %eax
	leaq	72(%rsi), %rcx
.L14:
	orq	(%rdx), %rax
	addq	$24, %rdx
	orq	-16(%rdx), %rax
	orq	-8(%rdx), %rax
	cmpq	%rdx, %rcx
	jne	.L14
	movq	%rax, %rdx
	leaq	p521_sc_n(%rip), %r10
	shrq	$32, %rdx
	orl	%eax, %edx
	setne	%al
	xorl	%ecx, %ecx
	xorl	%esi, %esi
	movzbl	%al, %eax
	movl	%eax, -12(%rsp)
	movslq	-12(%rsp), %r8
	negq	%r8
	.p2align 4,,10
	.p2align 3
.L15:
	movq	(%r10,%rcx), %rax
	xorl	%edx, %edx
	subq	(%rdi,%rcx), %rax
	sbbq	$0, %rdx
	subq	%rsi, %rax
	sbbq	$0, %rdx
	andq	%r8, %rax
	movq	%rax, (%r9,%rcx)
	movq	%rdx, %rsi
	addq	$8, %rcx
	shrq	$63, %rsi
	cmpq	$72, %rcx
	jne	.L15
	xorl	%eax, %eax
	ret
	.cfi_endproc
.LFE147:
	.size	wneg, .-wneg
	.section	.rodata
	.align 32
	.type	p521_sc_half_n, @object
	.size	p521_sc_half_n, 72
p521_sc_half_n:
	.quad	6753107574710350340
	.quad	2151283406721131479
	.quad	-4619003661374926104
	.quad	2937265881934711605
	.quad	-3
	.quad	-1
	.quad	-1
	.quad	-1
	.quad	255
	.align 32
	.type	p521_sc_n, @object
	.size	p521_sc_n, 72
p521_sc_n:
	.quad	-4940528924288850935
	.quad	4302566813442262958
	.quad	9208736750959699408
	.quad	5874531763869423211
	.quad	-6
	.quad	-1
	.quad	-1
	.quad	-1
	.quad	511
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
