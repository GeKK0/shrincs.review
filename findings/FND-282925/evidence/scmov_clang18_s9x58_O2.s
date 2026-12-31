	.text
	.file	"scmov.c"
	.globl	fsc                             # -- Begin function fsc
	.p2align	4, 0x90
	.type	fsc,@function
fsc:                                    # @fsc
	.cfi_startproc
# %bb.0:
	movl	%edx, -4(%rsp)
	movslq	-4(%rsp), %rax
	leaq	-1(%rax), %rcx
	negq	%rax
	movq	(%rdi), %rdx
	andq	%rcx, %rdx
	movq	(%rsi), %r8
	andq	%rax, %r8
	orq	%rdx, %r8
	movq	%r8, (%rdi)
	movq	8(%rdi), %rdx
	andq	%rcx, %rdx
	movq	8(%rsi), %r8
	andq	%rax, %r8
	orq	%rdx, %r8
	movq	%r8, 8(%rdi)
	movq	16(%rdi), %rdx
	andq	%rcx, %rdx
	movq	16(%rsi), %r8
	andq	%rax, %r8
	orq	%rdx, %r8
	movq	%r8, 16(%rdi)
	movq	24(%rdi), %rdx
	andq	%rcx, %rdx
	movq	24(%rsi), %r8
	andq	%rax, %r8
	orq	%rdx, %r8
	movq	%r8, 24(%rdi)
	movq	32(%rdi), %rdx
	andq	%rcx, %rdx
	movq	32(%rsi), %r8
	andq	%rax, %r8
	orq	%rdx, %r8
	movq	%r8, 32(%rdi)
	movq	40(%rdi), %rdx
	andq	%rcx, %rdx
	movq	40(%rsi), %r8
	andq	%rax, %r8
	orq	%rdx, %r8
	movq	%r8, 40(%rdi)
	movq	48(%rdi), %rdx
	andq	%rcx, %rdx
	movq	48(%rsi), %r8
	andq	%rax, %r8
	orq	%rdx, %r8
	movq	%r8, 48(%rdi)
	movq	56(%rdi), %rdx
	andq	%rcx, %rdx
	movq	56(%rsi), %r8
	andq	%rax, %r8
	orq	%rdx, %r8
	movq	%r8, 56(%rdi)
	andq	64(%rdi), %rcx
	andq	64(%rsi), %rax
	orq	%rcx, %rax
	movq	%rax, 64(%rdi)
	retq
.Lfunc_end0:
	.size	fsc, .Lfunc_end0-fsc
	.cfi_endproc
                                        # -- End function
	.globl	gsc                             # -- Begin function gsc
	.p2align	4, 0x90
	.type	gsc,@function
gsc:                                    # @gsc
	.cfi_startproc
# %bb.0:
	movl	%edx, -8(%rsp)
	movslq	-8(%rsp), %rax
	leaq	-1(%rax), %rcx
	negq	%rax
	movq	(%rdi), %r8
	andq	%rcx, %r8
	movq	(%rsi), %r9
	andq	%rax, %r9
	orq	%r8, %r9
	movq	%r9, (%rdi)
	movq	8(%rdi), %r8
	andq	%rcx, %r8
	movq	8(%rsi), %r9
	andq	%rax, %r9
	orq	%r8, %r9
	movq	%r9, 8(%rdi)
	movq	16(%rdi), %r8
	andq	%rcx, %r8
	movq	16(%rsi), %r9
	andq	%rax, %r9
	orq	%r8, %r9
	movq	%r9, 16(%rdi)
	movq	24(%rdi), %r8
	andq	%rcx, %r8
	movq	24(%rsi), %r9
	andq	%rax, %r9
	orq	%r8, %r9
	movq	%r9, 24(%rdi)
	movq	32(%rdi), %r8
	andq	%rcx, %r8
	movq	32(%rsi), %r9
	andq	%rax, %r9
	orq	%r8, %r9
	movq	%r9, 32(%rdi)
	movq	40(%rdi), %r8
	andq	%rcx, %r8
	movq	40(%rsi), %r9
	andq	%rax, %r9
	orq	%r8, %r9
	movq	%r9, 40(%rdi)
	movq	48(%rdi), %r8
	andq	%rcx, %r8
	movq	48(%rsi), %r9
	andq	%rax, %r9
	orq	%r8, %r9
	movq	%r9, 48(%rdi)
	movq	56(%rdi), %r8
	andq	%rcx, %r8
	movq	56(%rsi), %r9
	andq	%rax, %r9
	orq	%r8, %r9
	movq	%r9, 56(%rdi)
	andq	64(%rdi), %rcx
	andq	64(%rsi), %rax
	orq	%rcx, %rax
	movq	%rax, 64(%rdi)
	movl	%edx, -4(%rsp)
	movslq	-4(%rsp), %rax
	leaq	-1(%rax), %rcx
	negq	%rax
	movq	72(%rdi), %rdx
	andq	%rcx, %rdx
	movq	72(%rsi), %r8
	andq	%rax, %r8
	orq	%rdx, %r8
	movq	%r8, 72(%rdi)
	movq	80(%rdi), %rdx
	andq	%rcx, %rdx
	movq	80(%rsi), %r8
	andq	%rax, %r8
	orq	%rdx, %r8
	movq	%r8, 80(%rdi)
	movq	88(%rdi), %rdx
	andq	%rcx, %rdx
	movq	88(%rsi), %r8
	andq	%rax, %r8
	orq	%rdx, %r8
	movq	%r8, 88(%rdi)
	movq	96(%rdi), %rdx
	andq	%rcx, %rdx
	movq	96(%rsi), %r8
	andq	%rax, %r8
	orq	%rdx, %r8
	movq	%r8, 96(%rdi)
	movq	104(%rdi), %rdx
	andq	%rcx, %rdx
	movq	104(%rsi), %r8
	andq	%rax, %r8
	orq	%rdx, %r8
	movq	%r8, 104(%rdi)
	movq	112(%rdi), %rdx
	andq	%rcx, %rdx
	movq	112(%rsi), %r8
	andq	%rax, %r8
	orq	%rdx, %r8
	movq	%r8, 112(%rdi)
	movq	120(%rdi), %rdx
	andq	%rcx, %rdx
	movq	120(%rsi), %r8
	andq	%rax, %r8
	orq	%rdx, %r8
	movq	%r8, 120(%rdi)
	movq	128(%rdi), %rdx
	andq	%rcx, %rdx
	movq	128(%rsi), %r8
	andq	%rax, %r8
	orq	%rdx, %r8
	movq	%r8, 128(%rdi)
	andq	136(%rdi), %rcx
	andq	136(%rsi), %rax
	orq	%rcx, %rax
	movq	%rax, 136(%rdi)
	retq
.Lfunc_end1:
	.size	gsc, .Lfunc_end1-gsc
	.cfi_endproc
                                        # -- End function
	.ident	"Ubuntu clang version 18.1.3 (1ubuntu1)"
	.section	".note.GNU-stack","",@progbits
	.addrsig
