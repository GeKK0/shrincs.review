	.text
	.file	"ops.c"
	.globl	wadd                            # -- Begin function wadd
	.p2align	4, 0x90
	.type	wadd,@function
wadd:                                   # @wadd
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
	.size	wadd, .Lfunc_end0-wadd
	.cfi_endproc
                                        # -- End function
	.globl	wneg                            # -- Begin function wneg
	.p2align	4, 0x90
	.type	wneg,@function
wneg:                                   # @wneg
	.cfi_startproc
# %bb.0:
                                        # kill: def $edx killed $edx def $rdx
	leal	2(,%rdx,2), %eax
	cltq
	movq	%rax, %rcx
	shlq	$58, %rcx
	subq	%rax, %rcx
	movq	%rcx, %rdx
	subq	(%rsi), %rdx
	movq	%rdx, (%rdi)
	movq	%rcx, %rdx
	subq	8(%rsi), %rdx
	movq	%rdx, 8(%rdi)
	movq	%rcx, %rdx
	subq	16(%rsi), %rdx
	movq	%rdx, 16(%rdi)
	movq	%rcx, %rdx
	subq	24(%rsi), %rdx
	movq	%rdx, 24(%rdi)
	movq	%rcx, %rdx
	subq	32(%rsi), %rdx
	movq	%rdx, 32(%rdi)
	movq	%rcx, %rdx
	subq	40(%rsi), %rdx
	movq	%rdx, 40(%rdi)
	movq	%rcx, %rdx
	subq	48(%rsi), %rdx
	movq	%rdx, 48(%rdi)
	subq	56(%rsi), %rcx
	movq	%rcx, 56(%rdi)
	movq	%rax, %rcx
	shlq	$57, %rcx
	subq	%rax, %rcx
	subq	64(%rsi), %rcx
	movq	%rcx, 64(%rdi)
	xorl	%eax, %eax
	retq
.Lfunc_end1:
	.size	wneg, .Lfunc_end1-wneg
	.cfi_endproc
                                        # -- End function
	.globl	wsub                            # -- Begin function wsub
	.p2align	4, 0x90
	.type	wsub,@function
wsub:                                   # @wsub
	.cfi_startproc
# %bb.0:
                                        # kill: def $ecx killed $ecx def $rcx
	leal	2(,%rcx,2), %eax
	cltq
	movq	%rax, %rcx
	shlq	$58, %rcx
	subq	%rax, %rcx
	movq	(%rsi), %r8
	addq	%rcx, %r8
	subq	(%rdx), %r8
	movq	%r8, (%rdi)
	movq	8(%rsi), %r8
	addq	%rcx, %r8
	subq	8(%rdx), %r8
	movq	%r8, 8(%rdi)
	movq	16(%rsi), %r8
	addq	%rcx, %r8
	subq	16(%rdx), %r8
	movq	%r8, 16(%rdi)
	movq	24(%rsi), %r8
	addq	%rcx, %r8
	subq	24(%rdx), %r8
	movq	%r8, 24(%rdi)
	movq	32(%rsi), %r8
	addq	%rcx, %r8
	subq	32(%rdx), %r8
	movq	%r8, 32(%rdi)
	movq	40(%rsi), %r8
	addq	%rcx, %r8
	subq	40(%rdx), %r8
	movq	%r8, 40(%rdi)
	movq	48(%rsi), %r8
	addq	%rcx, %r8
	subq	48(%rdx), %r8
	movq	%r8, 48(%rdi)
	addq	56(%rsi), %rcx
	subq	56(%rdx), %rcx
	movq	%rcx, 56(%rdi)
	movq	%rax, %rcx
	shlq	$57, %rcx
	subq	%rax, %rcx
	addq	64(%rsi), %rcx
	subq	64(%rdx), %rcx
	movq	%rcx, 64(%rdi)
	xorl	%eax, %eax
	retq
.Lfunc_end2:
	.size	wsub, .Lfunc_end2-wsub
	.cfi_endproc
                                        # -- End function
	.globl	wmul                            # -- Begin function wmul
	.p2align	4, 0x90
	.type	wmul,@function
wmul:                                   # @wmul
	.cfi_startproc
# %bb.0:
	movslq	%esi, %rax
	movq	(%rdi), %rcx
	imulq	%rax, %rcx
	movq	%rcx, (%rdi)
	movq	8(%rdi), %rcx
	imulq	%rax, %rcx
	movq	%rcx, 8(%rdi)
	movq	16(%rdi), %rcx
	imulq	%rax, %rcx
	movq	%rcx, 16(%rdi)
	movq	24(%rdi), %rcx
	imulq	%rax, %rcx
	movq	%rcx, 24(%rdi)
	movq	32(%rdi), %rcx
	imulq	%rax, %rcx
	movq	%rcx, 32(%rdi)
	movq	40(%rdi), %rcx
	imulq	%rax, %rcx
	movq	%rcx, 40(%rdi)
	movq	48(%rdi), %rcx
	imulq	%rax, %rcx
	movq	%rcx, 48(%rdi)
	movq	56(%rdi), %rcx
	imulq	%rax, %rcx
	movq	%rcx, 56(%rdi)
	imulq	64(%rdi), %rax
	movq	%rax, 64(%rdi)
	xorl	%eax, %eax
	retq
.Lfunc_end3:
	.size	wmul, .Lfunc_end3-wmul
	.cfi_endproc
                                        # -- End function
	.globl	whalf                           # -- Begin function whalf
	.p2align	4, 0x90
	.type	whalf,@function
whalf:                                  # @whalf
	.cfi_startproc
# %bb.0:
	pushq	%r14
	.cfi_def_cfa_offset 16
	pushq	%rbx
	.cfi_def_cfa_offset 24
	.cfi_offset %rbx, -24
	.cfi_offset %r14, -16
	movq	(%rdi), %r11
	movl	%r11d, %r14d
	andl	$1, %r14d
	negq	%r14
	movabsq	$288230376151711743, %rax       # imm = 0x3FFFFFFFFFFFFFF
	andq	%r14, %rax
	addq	%rax, %r11
	movq	8(%rdi), %rbx
	addq	%rax, %rbx
	movq	16(%rdi), %r10
	addq	%rax, %r10
	movq	24(%rdi), %r9
	addq	%rax, %r9
	movq	32(%rdi), %r8
	addq	%rax, %r8
	movq	40(%rdi), %rsi
	addq	%rax, %rsi
	movq	48(%rdi), %rdx
	addq	%rax, %rdx
	addq	56(%rdi), %rax
	movabsq	$144115188075855872, %rcx       # imm = 0x200000000000000
	decq	%rcx
	andq	%r14, %rcx
	addq	64(%rdi), %rcx
	shrq	%r11
	movl	%ebx, %r14d
	andl	$1, %r14d
	shlq	$57, %r14
	addq	%r11, %r14
	movq	%r14, (%rdi)
	shrq	%rbx
	movl	%r10d, %r11d
	andl	$1, %r11d
	shlq	$57, %r11
	addq	%rbx, %r11
	movq	%r11, 8(%rdi)
	shrq	%r10
	movl	%r9d, %r11d
	andl	$1, %r11d
	shlq	$57, %r11
	addq	%r10, %r11
	movq	%r11, 16(%rdi)
	shrq	%r9
	movl	%r8d, %r10d
	andl	$1, %r10d
	shlq	$57, %r10
	addq	%r9, %r10
	movq	%r10, 24(%rdi)
	shrq	%r8
	movl	%esi, %r9d
	andl	$1, %r9d
	shlq	$57, %r9
	addq	%r8, %r9
	movq	%r9, 32(%rdi)
	shrq	%rsi
	movl	%edx, %r8d
	andl	$1, %r8d
	shlq	$57, %r8
	addq	%rsi, %r8
	movq	%r8, 40(%rdi)
	shrq	%rdx
	movl	%eax, %esi
	andl	$1, %esi
	shlq	$57, %rsi
	addq	%rdx, %rsi
	movq	%rsi, 48(%rdi)
	shrq	%rax
	movl	%ecx, %edx
	andl	$1, %edx
	shlq	$57, %rdx
	addq	%rax, %rdx
	movq	%rdx, 56(%rdi)
	shrq	%rcx
	movq	%rcx, 64(%rdi)
	xorl	%eax, %eax
	popq	%rbx
	.cfi_def_cfa_offset 16
	popq	%r14
	.cfi_def_cfa_offset 8
	retq
.Lfunc_end4:
	.size	whalf, .Lfunc_end4-whalf
	.cfi_endproc
                                        # -- End function
	.ident	"Ubuntu clang version 18.1.3 (1ubuntu1)"
	.section	".note.GNU-stack","",@progbits
	.addrsig
