	.file	"probe_tg.c"
	.text
	.p2align 4
	.globl	w1625_tg
	.type	w1625_tg, @function
w1625_tg:
.LFB274:
	.cfi_startproc
	endbr64
	pushq	%rbx
	.cfi_def_cfa_offset 16
	.cfi_offset 3, -16
	movq	%rdi, %rcx
	subq	$96, %rsp
	.cfi_def_cfa_offset 112
	movdqu	(%rsi), %xmm3
	movq	%fs:40, %rax
	movq	%rax, 88(%rsp)
	movl	%edx, %eax
	movl	$0, 144(%rdi)
	movups	%xmm3, (%rdi)
	movdqu	16(%rsi), %xmm4
	movups	%xmm4, 16(%rdi)
	movdqu	32(%rsi), %xmm5
	movups	%xmm5, 32(%rdi)
	movdqu	48(%rsi), %xmm6
	shrl	$4, %eax
	xorl	$1, %eax
	movups	%xmm6, 48(%rdi)
	movl	%eax, (%rsp)
	movq	64(%rsi), %rax
	movl	(%rsp), %r10d
	movq	%rax, 64(%rdi)
	movdqu	72(%rsi), %xmm7
	negl	%r10d
	movups	%xmm7, 72(%rdi)
	movdqu	88(%rsi), %xmm3
	xorl	%edx, %r10d
	andl	$15, %r10d
	movups	%xmm3, 88(%rdi)
	movdqu	104(%rsi), %xmm4
	movups	%xmm4, 104(%rdi)
	movdqu	120(%rsi), %xmm5
	movups	%xmm5, 120(%rdi)
	movq	136(%rsi), %rax
	movq	%rax, 136(%rdi)
	leaq	152(%rsi), %rdi
	movl	$1, %esi
	.p2align 4,,10
	.p2align 3
.L4:
	xorl	%r8d, %r8d
	cmpl	%esi, %r10d
	sete	%r8b
	movl	%r8d, 8(%rsp)
	movslq	8(%rsp), %rax
	leaq	-1(%rax), %r11
	negq	%rax
	movq	%rax, %rdx
	xorl	%eax, %eax
	.p2align 4,,10
	.p2align 3
.L2:
	movq	(%rcx,%rax), %r9
	movq	(%rdi,%rax), %rbx
	andq	%r11, %r9
	andq	%rdx, %rbx
	orq	%rbx, %r9
	movq	%r9, (%rcx,%rax)
	addq	$8, %rax
	cmpq	$72, %rax
	jne	.L2
	movl	%r8d, 4(%rsp)
	movslq	4(%rsp), %rdx
	leaq	-1(%rdx), %r9
	negq	%rdx
	.p2align 4,,10
	.p2align 3
.L3:
	movq	(%rcx,%rax), %r8
	movq	(%rdi,%rax), %r11
	andq	%r9, %r8
	andq	%rdx, %r11
	orq	%r11, %r8
	movq	%r8, (%rcx,%rax)
	addq	$8, %rax
	cmpq	$144, %rax
	jne	.L3
	addl	$1, %esi
	addq	$152, %rdi
	cmpl	$16, %esi
	jne	.L4
	movdqa	.LC0(%rip), %xmm1
	xorl	%eax, %eax
	leaq	16(%rsp), %rdi
.L5:
	movdqu	72(%rcx,%rax), %xmm2
	movdqa	%xmm1, %xmm0
	psubq	%xmm2, %xmm0
	movaps	%xmm0, (%rdi,%rax)
	addq	$16, %rax
	cmpq	$64, %rax
	jne	.L5
	movabsq	$576460752303423484, %rax
	subq	136(%rcx), %rax
	movq	%rax, 80(%rsp)
	movl	(%rsp), %eax
	movl	%eax, 12(%rsp)
	movslq	12(%rsp), %r8
	xorl	%eax, %eax
	leaq	-1(%r8), %r9
	negq	%r8
	.p2align 4,,10
	.p2align 3
.L6:
	movq	72(%rcx,%rax), %rdx
	movq	(%rdi,%rax), %rsi
	andq	%r9, %rdx
	andq	%r8, %rsi
	orq	%rsi, %rdx
	movq	%rdx, 72(%rcx,%rax)
	addq	$8, %rax
	cmpq	$72, %rax
	jne	.L6
	movq	$0, 80(%rsp)
	pxor	%xmm0, %xmm0
	movaps	%xmm0, 16(%rsp)
	movaps	%xmm0, 32(%rsp)
	movaps	%xmm0, 48(%rsp)
	movaps	%xmm0, 64(%rsp)
	movq	88(%rsp), %rax
	subq	%fs:40, %rax
	jne	.L15
	addq	$96, %rsp
	.cfi_remember_state
	.cfi_def_cfa_offset 16
	popq	%rbx
	.cfi_def_cfa_offset 8
	ret
.L15:
	.cfi_restore_state
	call	__stack_chk_fail@PLT
	.cfi_endproc
.LFE274:
	.size	w1625_tg, .-w1625_tg
	.section	.rodata.cst16,"aM",@progbits,16
	.align 16
.LC0:
	.quad	1152921504606846972
	.quad	1152921504606846972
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
