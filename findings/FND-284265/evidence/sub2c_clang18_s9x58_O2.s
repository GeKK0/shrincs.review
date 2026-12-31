	.text
	.file	"sub2c.c"
	.globl	w                               # -- Begin function w
	.p2align	4, 0x90
	.type	w,@function
w:                                      # @w
	.cfi_startproc
# %bb.0:
	movabsq	$1729382256910270458, %rax      # imm = 0x17FFFFFFFFFFFFFA
	movq	(%rsi), %rcx
	addq	%rax, %rcx
	movq	(%rdx), %r8
	addq	%r8, %r8
	subq	%r8, %rcx
	movq	%rcx, (%rdi)
	movq	8(%rsi), %rcx
	addq	%rax, %rcx
	movq	8(%rdx), %r8
	addq	%r8, %r8
	subq	%r8, %rcx
	movq	%rcx, 8(%rdi)
	movq	16(%rsi), %rcx
	addq	%rax, %rcx
	movq	16(%rdx), %r8
	addq	%r8, %r8
	subq	%r8, %rcx
	movq	%rcx, 16(%rdi)
	movq	24(%rsi), %rcx
	addq	%rax, %rcx
	movq	24(%rdx), %r8
	addq	%r8, %r8
	subq	%r8, %rcx
	movq	%rcx, 24(%rdi)
	movq	32(%rsi), %rcx
	addq	%rax, %rcx
	movq	32(%rdx), %r8
	addq	%r8, %r8
	subq	%r8, %rcx
	movq	%rcx, 32(%rdi)
	movq	40(%rsi), %rcx
	addq	%rax, %rcx
	movq	40(%rdx), %r8
	addq	%r8, %r8
	subq	%r8, %rcx
	movq	%rcx, 40(%rdi)
	movq	48(%rsi), %rcx
	addq	%rax, %rcx
	movq	48(%rdx), %r8
	addq	%r8, %r8
	subq	%r8, %rcx
	movq	%rcx, 48(%rdi)
	addq	56(%rsi), %rax
	movq	56(%rdx), %rcx
	addq	%rcx, %rcx
	subq	%rcx, %rax
	movq	%rax, 56(%rdi)
	movq	64(%rsi), %rax
	movq	64(%rdx), %rcx
	addq	%rcx, %rcx
	subq	%rcx, %rax
	movabsq	$864691128455135226, %rcx       # imm = 0xBFFFFFFFFFFFFFA
	addq	%rax, %rcx
	movq	%rcx, 64(%rdi)
	xorl	%eax, %eax
	retq
.Lfunc_end0:
	.size	w, .Lfunc_end0-w
	.cfi_endproc
                                        # -- End function
	.ident	"Ubuntu clang version 18.1.3 (1ubuntu1)"
	.section	".note.GNU-stack","",@progbits
	.addrsig
