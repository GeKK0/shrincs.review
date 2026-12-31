	.file	"w1542_probe.c"
	.text
	.p2align 4
	.globl	wscmov
	.type	wscmov, @function
wscmov:
.LFB188:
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
.LFE188:
	.size	wscmov, .-wscmov
	.p2align 4
	.globl	wfecmov
	.type	wfecmov, @function
wfecmov:
.LFB189:
	.cfi_startproc
	endbr64
	movl	%edx, -4(%rsp)
	movslq	-4(%rsp), %r8
	xorl	%eax, %eax
	leaq	-1(%r8), %r9
	negq	%r8
	.p2align 4,,10
	.p2align 3
.L6:
	movq	(%rdi,%rax), %rdx
	movq	(%rsi,%rax), %rcx
	andq	%r9, %rdx
	andq	%r8, %rcx
	orq	%rcx, %rdx
	movq	%rdx, (%rdi,%rax)
	addq	$8, %rax
	cmpq	$72, %rax
	jne	.L6
	xorl	%eax, %eax
	ret
	.cfi_endproc
.LFE189:
	.size	wfecmov, .-wfecmov
	.p2align 4
	.globl	wneg
	.type	wneg, @function
wneg:
.LFB190:
	.cfi_startproc
	endbr64
	leal	2(%rdx,%rdx), %eax
	movslq	%eax, %rdx
	salq	$58, %rax
	subq	%rdx, %rax
	movq	%rax, %xmm0
	xorl	%eax, %eax
	punpcklqdq	%xmm0, %xmm0
.L9:
	movdqu	(%rsi,%rax), %xmm2
	movdqa	%xmm0, %xmm1
	psubq	%xmm2, %xmm1
	movups	%xmm1, (%rdi,%rax)
	addq	$16, %rax
	cmpq	$64, %rax
	jne	.L9
	movq	%rdx, %rax
	salq	$57, %rax
	subq	%rdx, %rax
	subq	64(%rsi), %rax
	movq	%rax, 64(%rdi)
	xorl	%eax, %eax
	ret
	.cfi_endproc
.LFE190:
	.size	wneg, .-wneg
	.p2align 4
	.globl	wsub2
	.type	wsub2, @function
wsub2:
.LFB191:
	.cfi_startproc
	endbr64
	movdqa	.LC0(%rip), %xmm2
	xorl	%eax, %eax
.L12:
	movdqu	(%rsi,%rax), %xmm0
	movdqu	(%rdx,%rax), %xmm1
	paddq	%xmm2, %xmm0
	psllq	$1, %xmm1
	psubq	%xmm1, %xmm0
	movups	%xmm0, (%rdi,%rax)
	addq	$16, %rax
	cmpq	$64, %rax
	jne	.L12
	movabsq	$864691128455135226, %rax
	movq	64(%rdx), %rdx
	addq	64(%rsi), %rax
	addq	%rdx, %rdx
	subq	%rdx, %rax
	movq	%rax, 64(%rdi)
	xorl	%eax, %eax
	ret
	.cfi_endproc
.LFE191:
	.size	wsub2, .-wsub2
	.p2align 4
	.globl	wnormweak
	.type	wnormweak, @function
wnormweak:
.LFB192:
	.cfi_startproc
	endbr64
	pushq	%r12
	.cfi_def_cfa_offset 16
	.cfi_offset 12, -16
	movq	%rdi, %rax
	pushq	%rbp
	.cfi_def_cfa_offset 24
	.cfi_offset 6, -24
	pushq	%rbx
	.cfi_def_cfa_offset 32
	.cfi_offset 3, -32
	movq	64(%rdi), %rcx
	movabsq	$144115188075855871, %rbx
	andq	%rcx, %rbx
	shrq	$57, %rcx
	addq	(%rdi), %rcx
	movq	%rcx, %r10
	shrq	$58, %r10
	addq	8(%rdi), %r10
	movq	%r10, %r9
	shrq	$58, %r9
	addq	16(%rdi), %r9
	movq	%r9, %r8
	shrq	$58, %r8
	addq	24(%rdi), %r8
	movq	%r8, %rdi
	shrq	$58, %rdi
	addq	32(%rax), %rdi
	movq	%rdi, %rsi
	shrq	$58, %rsi
	addq	40(%rax), %rsi
	movq	%rsi, %r12
	shrq	$58, %r12
	addq	48(%rax), %r12
	movq	%r12, %rdx
	shrq	$58, %rdx
	addq	56(%rax), %rdx
	movq	%rdx, %rbp
	movabsq	$288230376151711743, %rdx
	andq	%rdx, %rcx
	andq	%rdx, %r10
	andq	%rdx, %r9
	andq	%rdx, %r8
	movq	%rcx, (%rax)
	movq	%r12, %rcx
	andq	%rdx, %rdi
	andq	%rdx, %rsi
	andq	%rdx, %rcx
	andq	%rbp, %rdx
	movq	%r10, 8(%rax)
	movq	%rdx, 56(%rax)
	movq	%rbp, %rdx
	shrq	$58, %rdx
	movq	%r9, 16(%rax)
	addq	%rbx, %rdx
	movq	%r8, 24(%rax)
	movq	%rdi, 32(%rax)
	movq	%rsi, 40(%rax)
	movq	%rcx, 48(%rax)
	movq	%rdx, 64(%rax)
	xorl	%eax, %eax
	popq	%rbx
	.cfi_def_cfa_offset 24
	popq	%rbp
	.cfi_def_cfa_offset 16
	popq	%r12
	.cfi_def_cfa_offset 8
	ret
	.cfi_endproc
.LFE192:
	.size	wnormweak, .-wnormweak
	.p2align 4
	.globl	wmulint
	.type	wmulint, @function
wmulint:
.LFB193:
	.cfi_startproc
	endbr64
	movslq	%esi, %rsi
	leaq	72(%rdi), %rdx
	.p2align 4,,10
	.p2align 3
.L17:
	movq	(%rdi), %rax
	addq	$8, %rdi
	imulq	%rsi, %rax
	movq	%rax, -8(%rdi)
	cmpq	%rdx, %rdi
	jne	.L17
	xorl	%eax, %eax
	ret
	.cfi_endproc
.LFE193:
	.size	wmulint, .-wmulint
	.p2align 4
	.globl	wiszero
	.type	wiszero, @function
wiszero:
.LFB194:
	.cfi_startproc
	endbr64
	movq	(%rdi), %rax
	orq	8(%rdi), %rax
	orq	16(%rdi), %rax
	orq	24(%rdi), %rax
	orq	32(%rdi), %rax
	orq	40(%rdi), %rax
	orq	48(%rdi), %rax
	orq	56(%rdi), %rax
	orq	64(%rdi), %rax
	sete	%al
	movzbl	%al, %eax
	ret
	.cfi_endproc
.LFE194:
	.size	wiszero, .-wiszero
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
