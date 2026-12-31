	.text
	.file	"add.c"
	.globl	w                               # -- Begin function w
	.p2align	4, 0x90
	.type	w,@function
w:                                      # @w
	.cfi_startproc
# %bb.0:
	movq	(%rsi), %rax
	addq	%rax, (%rdi)
	movq	8(%rsi), %rax
	addq	%rax, 8(%rdi)
	movq	16(%rsi), %rax
	addq	%rax, 16(%rdi)
	movq	24(%rsi), %rax
	addq	%rax, 24(%rdi)
	movq	32(%rsi), %rax
	addq	%rax, 32(%rdi)
	movq	40(%rsi), %rax
	addq	%rax, 40(%rdi)
	movq	48(%rsi), %rax
	addq	%rax, 48(%rdi)
	movq	56(%rsi), %rax
	addq	%rax, 56(%rdi)
	movq	64(%rsi), %rax
	addq	%rax, 64(%rdi)
	xorl	%eax, %eax
	retq
.Lfunc_end0:
	.size	w, .Lfunc_end0-w
	.cfi_endproc
                                        # -- End function
	.ident	"Ubuntu clang version 18.1.3 (1ubuntu1)"
	.section	".note.GNU-stack","",@progbits
	.addrsig
